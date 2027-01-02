/// One mounting point of a vehicle. It outlives the piece in it, so a destroyed piece can be rebuilt or replaced.
/datum/realspace_slot
	/// Type of piece which goes here
	var/obj/structure/realspace/path
	/// Tiles from the back of the vehicle
	var/forward = 0
	/// Tiles from the left of the vehicle
	var/right = 0
	/// Angle of the piece relative to the vehicle, counter-clockwise
	var/angle = 0
	/// What's mounted here at the moment
	var/obj/structure/realspace/piece
	/// For extras which the vehicle doesn't come with
	var/optional = FALSE
	/// Which deck it's on, 0 for both
	var/deck = 0

/datum/realspace_slot/New(path, forward, right, angle, optional, deck)
	src.deck = deck
	src.optional = optional
	src.path = path
	src.forward = forward
	src.right = right
	src.angle = angle

/// Whether a kind of piece goes here. One camera can be swapped for another.
/datum/realspace_slot/proc/fits(other_path)
	if(ispath(path, /obj/structure/realspace/part/camera))
		return ispath(other_path, /obj/structure/realspace/part/camera)
	return path == other_path

/datum/realspace_slot/Destroy()
	piece = null
	return ..()

/**
 * Holds a realspace vehicle together.
 *
 * Every piece sits in a slot given in the vehicle's own coordinates (forward from the back, right from the left side),
 * so any facing can be worked out from the slot alone and nothing accumulates rounding errors.
 */
/datum/realspace_vehicle
	var/name = "vehicle"
	/// Size in tiles, front to back
	var/length = 2
	/// Size in tiles, side to side
	var/width = 2
	/// Direction the front points in
	var/dir = SOUTH
	/// How far from the middle of their tile the cameras on the sides are, in pixels
	var/camera_offset = 12
	/// The same for the front and back, where the sprite may end well short of the edge
	var/camera_end_offset = 12
	/// Heavier vehicles hit harder, and shove lighter ones aside
	var/mass = 2
	/// All mounting points, filled or not
	var/list/datum/realspace_slot/slots = list()
	/// How many wheels it's meant to have
	var/wheel_slots = 0
	/// Everything mounted at the moment = the slot it's in
	var/list/pieces = list()
	/// Turfs the vehicle stands on = the frame there
	var/list/footprint = list()
	/// Things the vehicle has rolled over = the invisibility they had before
	var/list/underneath = list()
	/// People who are about to go underneath, so don't count as being in the way
	var/list/flattened = list()
	/// People inside, who see through the roof
	var/list/mob/living/riders = list()
	/// For hulls too small to cover the people inside: outsiders can't see into a tile unless its walls are open
	var/hide_interior = FALSE
	/// To outsiders the hull is a single thing to click on. What they're pointing at decides which piece that is.
	var/merged_hull = FALSE
	/// People and things hidden from outsiders = the invisibility they had before
	var/list/concealed = list()
	/// Pieces which look different from the inside = the picture of them which riders see
	var/list/interior_images = list()

	/// Things hidden from outsiders = a blank picture. Riders of other vehicles could see them otherwise.
	var/list/blanks = list()
	/// Set once all the pieces are on
	var/built = FALSE

	/// Current speed band, 0 is standing still
	var/speed = 0
	/// Time per tile for each speed band
	var/list/step_delays = list(0.5 SECONDS, 0.3 SECONDS, 0.2 SECONDS)
	/// Damage done to obstacles for each speed band, before mass
	var/list/ram_damages = list(30, 70, 130)
	/// Damage done to a standing person for each speed band
	var/list/strike_damages = list(10, 25, 45)
	/// Steps taken since the last change of speed band
	var/momentum = 0
	var/reversing = FALSE
	/// Chance to knock a struck person aside instead of ahead
	var/deflect_chance = 35
	/// Direction the driver is holding
	var/input_dir = NONE
	var/last_input = 0
	/// Timer of the next drive_tick()
	var/drive_timer
	/// Set while a step is being resolved, so two vehicles pushing each other can't recurse
	var/busy = FALSE
	/// When on_shuttle_moved() last ran
	var/last_shuttle_move = 0
	/// Sound of shifting up
	var/rev_sound = 'sound/vehicles/carrev.ogg'
	COOLDOWN_DECLARE(rev_cooldown)
	COOLDOWN_DECLARE(crash_cooldown)

/// Builds the vehicle with the south-west corner of its footprint on the given turf
/datum/realspace_vehicle/New(turf/corner, facing = SOUTH)
	. = ..()
	GLOB.realspace_vehicles += src
	dir = facing
	if(hide_interior)
		GLOB.realspace_hidden_vehicles += src
	build_blueprint()
	for(var/datum/realspace_slot/slot AS in slots)
		if(slot.optional)
			continue
		var/turf/spot = slot_turf(slot, corner)
		if(!spot)
			continue
		install(new slot.path(spot), slot, spot)
	// Fixtures are under the floor. Anybody and anything loose is treated as already aboard.
	for(var/turf/spot AS in footprint)
		for(var/atom/movable/thing AS in spot)
			if(is_piece(thing))
				continue
			for(var/mob/living/person AS in get_people(thing))
				add_rider(person)
			if(!isliving(thing) && thing.anchored && can_be_covered(thing))
				cover(thing)
		refresh_concealment(spot)
	fill_up()
	built = TRUE
	refresh_decks()
	systems_changed()

/// Puts in what a new vehicle comes with
/datum/realspace_vehicle/proc/fill_up()
	for(var/obj/structure/realspace/part/fuel_tank/tank AS in get_pieces(/obj/structure/realspace/part/fuel_tank))
		tank.reagents.add_reagent(/datum/reagent/fuel, tank.capacity)
	for(var/obj/structure/realspace/part/battery/battery AS in get_pieces(/obj/structure/realspace/part/battery))
		battery.cell = new /obj/item/cell/high(battery)
		battery.update_appearance()

/datum/realspace_vehicle/Destroy(force)
	built = FALSE
	stop_engine()
	STOP_PROCESSING(SSobj, src)
	deltimer(deck_refresh)
	deltimer(lookout_timer)
	deltimer(heat_timer)
	heat_timer = null
	idle_sound?.hull = null
	drive_sound?.hull = null
	QDEL_NULL(idle_sound)
	QDEL_NULL(drive_sound)
	GLOB.realspace_hidden_vehicles -= src
	GLOB.realspace_vehicles -= src
	deltimer(drive_timer)
	drive_timer = null
	for(var/atom/movable/thing AS in underneath.Copy())
		uncover(thing)
	for(var/mob/living/rider AS in riders.Copy())
		remove_rider(rider)
	for(var/atom/movable/thing AS in upstairs.Copy()) // crates and the like
		forget_deck(thing)
	for(var/atom/movable/thing AS in concealed.Copy())
		reveal(thing)
	for(var/obj/structure/realspace/seat/seat in pieces)
		seat.unbuckle_all_mobs(TRUE)
	for(var/datum/realspace_slot/slot AS in slots)
		var/obj/structure/realspace/piece = slot.piece
		slot.piece = null
		if(!piece)
			continue
		piece.vehicle = null
		piece.slot = null
		if(!QDELETED(piece))
			qdel(piece)
	QDEL_LIST(slots)
	pieces.Cut()
	set_footprint(list())
	interior_images.Cut()
	return ..()

/// Fills in the slots. Frames have to come first.
/datum/realspace_vehicle/proc/build_blueprint()
	return

/datum/realspace_vehicle/proc/add_slot(path, forward, right, angle = 0, optional = FALSE, deck = 0)
	slots += new /datum/realspace_slot(path, forward, right, angle, optional, deck)
	if(ispath(path, /obj/structure/realspace/part/cockpit_floor))
		cockpit_tiles["[forward],[right]"] = TRUE
	if(ispath(path, /obj/structure/realspace/part/battery))
		needs_battery = TRUE
	if(ispath(path, /obj/structure/realspace/part/wheel))
		wheel_slots++

// ---- Geometry ----

/// How far east of the footprint's south-west corner a slot is
/datum/realspace_vehicle/proc/offset_x(datum/realspace_slot/slot, facing = dir)
	switch(facing)
		if(NORTH)
			return slot.right
		if(SOUTH)
			return width - 1 - slot.right
		if(EAST)
			return slot.forward
	return length - 1 - slot.forward

/// How far north of the footprint's south-west corner a slot is
/datum/realspace_vehicle/proc/offset_y(datum/realspace_slot/slot, facing = dir)
	switch(facing)
		if(NORTH)
			return slot.forward
		if(SOUTH)
			return length - 1 - slot.forward
		if(EAST)
			return width - 1 - slot.right
	return slot.right

/// A turf whose place in the vehicle is certain. A frame which is just coming off is still in the footprint, but doesn't count.
/datum/realspace_vehicle/proc/get_known_turf()
	for(var/turf/spot AS in footprint)
		var/obj/structure/realspace/frame/frame = footprint[spot]
		if(frame?.slot)
			return spot

/// The turf a slot is on. Works from a frame that is actually standing somewhere unless given a corner.
/datum/realspace_vehicle/proc/slot_turf(datum/realspace_slot/slot, turf/corner)
	if(corner)
		return locate(corner.x + offset_x(slot), corner.y + offset_y(slot), corner.z)
	var/turf/known = get_known_turf()
	if(!known)
		return null
	var/obj/structure/realspace/frame/anchor = footprint[known]
	return locate(known.x - offset_x(anchor.slot) + offset_x(slot), known.y - offset_y(anchor.slot) + offset_y(slot), known.z)

/// Recalculates which turfs the vehicle stands on
/datum/realspace_vehicle/proc/rebuild_footprint()
	var/list/new_footprint = list()
	for(var/obj/structure/realspace/frame/frame in pieces)
		if(isturf(frame.loc))
			new_footprint[frame.loc] = frame
	set_footprint(new_footprint)

/// Signals of the turfs under the vehicle which it listens to on behalf of its pieces
GLOBAL_LIST_INIT(realspace_turf_signals, list(COMSIG_ATOM_EXIT, COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXITED, COMSIG_ATOM_INITIALIZED_ON, COMSIG_TURF_CHECK_COVERED))

/// Every vehicle which hides its interior
GLOBAL_LIST_EMPTY(realspace_hidden_vehicles)

/// Changes which turfs the vehicle stands on. Turfs it was already on are left alone, which is most of them for a step.
/datum/realspace_vehicle/proc/set_footprint(list/new_footprint)
	for(var/turf/spot AS in footprint)
		if(!new_footprint[spot])
			UnregisterSignal(spot, GLOB.realspace_turf_signals)
	for(var/turf/spot AS in new_footprint)
		if(footprint[spot])
			continue
		RegisterSignal(spot, COMSIG_ATOM_EXIT, PROC_REF(on_turf_exit))
		RegisterSignal(spot, COMSIG_ATOM_ENTERED, PROC_REF(on_turf_entered))
		RegisterSignal(spot, COMSIG_ATOM_EXITED, PROC_REF(on_turf_exited))
		RegisterSignal(spot, COMSIG_ATOM_INITIALIZED_ON, PROC_REF(on_turf_spawned))
		RegisterSignal(spot, COMSIG_TURF_CHECK_COVERED, PROC_REF(on_turf_check_covered))
	footprint = new_footprint

/// Somebody or something tries to leave a tile, the walls on it get a say
/datum/realspace_vehicle/proc/on_turf_exit(turf/source, atom/movable/mover, direction, list/knownblockers)
	SIGNAL_HANDLER
	for(var/obj/structure/realspace/wall/wall in source)
		if(wall.vehicle != src || !shares_fake_z(wall, mover))
			continue
		. = wall.on_try_exit(source, mover, direction, knownblockers)
		if(.)
			return

/// Somebody came aboard
/datum/realspace_vehicle/proc/on_turf_entered(turf/source, atom/movable/arrived, atom/old_loc)
	SIGNAL_HANDLER
	if(!is_aboard(arrived))
		return
	sort_onto_deck(arrived, old_loc)
	settle_deck(arrived, source)
	if(hide_interior)
		update_concealment(arrived, is_sealed(source))
	for(var/mob/living/person AS in get_people(arrived))
		add_rider(person)
		refresh_sight(person)
		update_seat_button(person)

/// Something was created in here, which doesn't count as entering
/datum/realspace_vehicle/proc/on_turf_spawned(turf/source, atom/movable/created)
	SIGNAL_HANDLER
	if(!istype(created, /obj/structure/realspace))
		on_turf_entered(source, created)

/// Somebody went to another tile, or left
/datum/realspace_vehicle/proc/on_turf_exited(turf/source, atom/movable/gone)
	SIGNAL_HANDLER
	if(footprint[gone.loc])
		return
	reveal(gone)
	var/fell = upstairs[gone] && gone != stepping_off && isturf(gone.loc) && get_dist(source, gone) <= 1
	forget_deck(gone)
	if(fell && isliving(gone))
		var/mob/living/victim = gone
		victim.fake_z_fall(REALSPACE_ROOF_HEIGHT, REALSPACE_FALL_DAMAGE, name)
	if(deck_blanks[gone])
		refresh_decks()
	for(var/mob/living/person AS in get_people(gone))
		// They may only have climbed into a mech which is in here with them
		if((person in riders) && !footprint[get_turf(person)])
			remove_rider(person)

/// Somebody themselves, or whoever is in something like a mech
/datum/realspace_vehicle/proc/get_people(atom/movable/thing)
	if(isliving(thing))
		return list(thing)
	. = list()
	for(var/mob/living/person in thing.contents)
		. += person

/// The floor keeps people out of water
/datum/realspace_vehicle/proc/on_turf_check_covered(turf/source)
	SIGNAL_HANDLER
	return TURF_COVERED

/// A shuttle has carried the vehicle off. Called for every piece, once all of them are in their new places.
/datum/realspace_vehicle/proc/on_shuttle_moved(rotation)
	if(last_shuttle_move == world.time)
		return
	last_shuttle_move = world.time
	speed = 0
	rebuild_footprint()
	if(!rotation)
		return
	dir = turn(dir, -rotation)
	for(var/datum/realspace_slot/slot AS in slots)
		slot.piece?.setDir(turn(dir, slot.angle))

/// Whether this is a mounted part of this vehicle, as opposed to something in or under it
/datum/realspace_vehicle/proc/is_piece(atom/movable/thing)
	return !isnull(pieces[thing])

/// Pieces of a type on a turf, or anywhere on the vehicle
/datum/realspace_vehicle/proc/get_pieces(path, turf/spot)
	. = list()
	for(var/obj/structure/realspace/piece AS in pieces)
		if(istype(piece, path) && (!spot || piece.loc == spot))
			. += piece

// ---- Putting on and taking off pieces ----

/// Puts a piece in a slot
/datum/realspace_vehicle/proc/install(obj/structure/realspace/piece, datum/realspace_slot/slot, turf/spot)
	if(piece.loc != spot)
		piece.forceMove(spot)
	piece.vehicle = src
	piece.slot = slot
	slot.piece = piece
	pieces[piece] = slot
	piece.add_nosubmerge_trait(REF(src)) // or shots would pass over it while it's on a trench
	if(decks > 1)
		piece.set_fake_z(get_level(slot.deck))
	piece.anchored = TRUE
	piece.setDir(turn(dir, slot.angle))
	piece.on_mounted()
	piece.update_clickable()
	if(istype(piece, /obj/structure/realspace/frame))
		rebuild_footprint()
	piece.update_appearance()
	refresh_concealment(spot)
	refresh_decks()
	systems_changed()

/// Takes a piece out of its slot. The piece is left where it is.
/datum/realspace_vehicle/proc/detach(obj/structure/realspace/piece)
	var/datum/realspace_slot/slot = piece.slot
	for(var/datum/realspace_station/station AS in get_stations())
		station.remove_hull_glow(piece)
	piece.vehicle = null
	piece.slot = null
	piece.set_fake_z(FAKE_Z_GROUND)
	pieces -= piece
	REMOVE_TRAIT(piece, TRAIT_NOSUBMERGE, REF(src))
	piece.update_clickable()
	if(!slot)
		return
	slot.piece = null
	remove_interior_image(piece)
	reveal(piece)
	refresh_decks()
	refresh_concealment(piece.loc)
	if(istype(piece, /obj/structure/realspace/frame))
		frame_lost(piece, slot)
	systems_changed()

/// Without its frame a tile of the vehicle falls apart, and so does anything only connected through it
/datum/realspace_vehicle/proc/frame_lost(obj/structure/realspace/frame/lost, datum/realspace_slot/lost_slot)
	rebuild_footprint()
	speed = 0
	for(var/datum/realspace_slot/slot AS in slots)
		if(slot.piece && slot.forward == lost_slot.forward && slot.right == lost_slot.right)
			slot.piece.lose_support()
	for(var/atom/movable/thing AS in underneath.Copy())
		if(!footprint[thing.loc])
			uncover(thing)
	for(var/mob/living/rider AS in riders.Copy())
		if(!footprint[get_turf(rider)])
			remove_rider(rider)
	for(var/atom/movable/thing AS in upstairs.Copy())
		if(!footprint[get_turf(thing)])
			forget_deck(thing)
	for(var/atom/movable/thing AS in concealed.Copy())
		if(!footprint[thing.loc])
			reveal(thing)
	if(!length(footprint))
		if(!QDELETED(src))
			qdel(src)
		return
	// Whatever is no longer joined to the first remaining frame collapses as well. Each collapse comes back through here.
	var/turf/start = footprint[1]
	var/list/joined = list(start)
	for(var/i = 1; i <= length(joined); i++)
		for(var/direction in GLOB.cardinals)
			var/turf/neighbour = get_step(joined[i], direction)
			if(neighbour && footprint[neighbour])
				joined |= neighbour
	for(var/turf/spot AS in footprint)
		if(!(spot in joined))
			qdel(footprint[spot])
			return

/// Empty slots somebody standing here could work on
/datum/realspace_vehicle/proc/get_empty_slots(turf/spot, path)
	. = list()
	for(var/datum/realspace_slot/slot AS in slots)
		if(slot.piece || (path && !slot.fits(path)))
			continue
		var/turf/slot_spot = slot_turf(slot)
		if(!slot_spot || get_dist(slot_spot, spot) > 1)
			continue
		if(ispath(slot.path, /obj/structure/realspace/frame))
			if(footprint[slot_spot] || !joins_footprint(slot_spot) || get_obstruction(slot_spot))
				continue
		else if(!footprint[slot_spot])
			continue
		. += slot

/// Whether a turf is directly next to the vehicle
/datum/realspace_vehicle/proc/joins_footprint(turf/spot)
	for(var/direction in GLOB.cardinals)
		var/turf/neighbour = get_step(spot, direction)
		if(neighbour && footprint[neighbour])
			return TRUE
	return FALSE

/// Rebuilds one missing piece out of metal sheets
/datum/realspace_vehicle/proc/try_rebuild(obj/item/stack/sheet/sheets, mob/living/user)
	if(speed)
		user.balloon_alert(user, "it's moving!")
		return
	if(user.do_actions)
		user.balloon_alert(user, "busy!")
		return
	var/list/choices = list()
	for(var/datum/realspace_slot/slot AS in get_empty_slots(get_turf(user)))
		if(istype(sheets, initial(slot.path.rebuild_material)))
			choices["[initial(slot.path.name)] ([initial(slot.path.rebuild_amount)] sheets) #[length(choices) + 1]"] = slot
	if(!length(choices))
		user.balloon_alert(user, "nothing to rebuild with this")
		return
	var/choice = choices[1]
	if(length(choices) > 1)
		choice = tgui_input_list(user, "What do you want to rebuild?", name, choices)
		if(!choice)
			return
	var/datum/realspace_slot/slot = choices[choice]
	if(sheets.get_amount() < initial(slot.path.rebuild_amount))
		user.balloon_alert(user, "need [initial(slot.path.rebuild_amount)] sheets")
		return
	user.balloon_alert_to_viewers("rebuilding...")
	var/work_time = initial(slot.path.rebuild_time)
	if(user.skills.getRating(SKILL_ENGINEER) < SKILL_ENGINEER_ENGI)
		work_time *= 2
	if(!do_after(user, work_time, TRUE, user, BUSY_ICON_BUILD) || QDELETED(src) || speed)
		return
	rebuild_slot(slot, sheets, user)

/// Finishes rebuilding: checks the slot is still open and pays for the piece
/datum/realspace_vehicle/proc/rebuild_slot(datum/realspace_slot/slot, obj/item/stack/sheet/sheets, mob/living/user)
	if(!(slot in get_empty_slots(get_turf(user))) || QDELETED(sheets) || !sheets.use(initial(slot.path.rebuild_amount)))
		user.balloon_alert(user, "can't rebuild it")
		return FALSE
	var/turf/spot = slot_turf(slot)
	install(new slot.path(spot), slot, spot)
	playsound(spot, 'sound/items/deconstruct.ogg', 25, TRUE)
	if(ispath(slot.path, /obj/structure/realspace/frame))
		for(var/atom/movable/thing AS in spot)
			if(can_be_covered(thing))
				cover(thing)
	return TRUE

// ---- People aboard ----

/// Whether a thing standing in the footprint goes along with the vehicle
/datum/realspace_vehicle/proc/is_aboard(atom/movable/thing)
	if(!footprint[thing.loc] || !isnull(underneath[thing]) || is_piece(thing))
		return FALSE
	return can_be_covered(thing)

/// Whether a thing is solid enough to be aboard or underneath at all
/datum/realspace_vehicle/proc/can_be_covered(atom/movable/thing)
	if(is_piece(thing) || (thing.status_flags & INCORPOREAL))
		return FALSE
	if(isliving(thing))
		return TRUE
	if(!isobj(thing) || iseffect(thing))
		return FALSE
	return !istype(thing, /obj/alien/weeds) && !istype(thing, /obj/fire)

/// Everybody inside
/datum/realspace_vehicle/proc/get_occupants()
	. = list()
	for(var/turf/spot AS in footprint)
		for(var/mob/living/occupant in spot)
			if(is_aboard(occupant))
				. += occupant

/datum/realspace_vehicle/proc/get_driver()
	for(var/obj/structure/realspace/seat/driver/seat in get_pieces(/obj/structure/realspace/seat/driver))
		if(LAZYLEN(seat.buckled_mobs))
			return seat.buckled_mobs[1]

/datum/realspace_vehicle/proc/add_rider(mob/living/rider)
	if((rider in riders) || QDELETED(rider))
		return
	riders += rider
	ADD_TRAIT(rider, TRAIT_REALSPACE_RIDER, REF(src))
	rider.add_nosubmerge_trait(REF(src)) // they're on our floor, not in the water or trench below it
	RegisterSignal(rider, COMSIG_MOB_LOGIN, PROC_REF(on_rider_login))
	RegisterSignal(rider, COMSIG_QDELETING, PROC_REF(remove_rider))
	if(hide_interior)
		RegisterSignal(rider, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(on_rider_sight))
		on_rider_sight(rider)
	on_rider_login(rider)

/datum/realspace_vehicle/proc/remove_rider(mob/living/rider)
	SIGNAL_HANDLER
	climb_down(rider)
	for(var/datum/realspace_station/station AS in get_stations())
		if(rider == station.heat_viewer)
			station.clear_heat_images()
	riders -= rider
	update_seat_button(rider)
	REMOVE_TRAIT(rider, TRAIT_REALSPACE_RIDER, REF(src))
	// Once they have arrived. Any sooner and the turfs they leave and enter would both move them up or down.
	if(!QDELETED(rider))
		addtimer(CALLBACK(rider, TYPE_PROC_REF(/mob/living, leave_realspace_floor), REF(src)), 1)
	UnregisterSignal(rider, list(COMSIG_MOB_LOGIN, COMSIG_QDELETING, COMSIG_MOB_UPDATE_SIGHT))
	if(rider.see_invisible == INVISIBILITY_REALSPACE_INTERIOR)
		rider.set_invis_see(initial(rider.see_invisible))
		if(!QDELETED(rider))
			rider.update_sight()
	clear_sight(rider)
	hide_decks_from(rider)
	forget_deck(rider)
	if(!rider.client)
		return
	for(var/frame in interior_images)
		rider.client.images -= interior_images[frame]
	for(var/frame in cabin_glow)
		rider.client.images -= cabin_glow[frame]
	for(var/frame in cabin_shade)
		rider.client.images -= cabin_shade[frame]
	for(var/datum/realspace_vehicle/other AS in GLOB.realspace_hidden_vehicles)
		for(var/thing in other.blanks)
			rider.client.images -= other.blanks[thing]

/mob/living/proc/leave_realspace_floor(vehicle_ref)
	if(!HAS_TRAIT_FROM(src, TRAIT_REALSPACE_RIDER, vehicle_ref))
		REMOVE_TRAIT(src, TRAIT_NOSUBMERGE, vehicle_ref)

/datum/realspace_vehicle/proc/on_rider_login(mob/living/rider)
	SIGNAL_HANDLER
	if(!rider.client)
		return
	if(!sees_outside(rider))
		for(var/frame in interior_images)
			rider.client.images |= interior_images[frame]
		for(var/frame in cabin_glow)
			rider.client.images |= cabin_glow[frame]
		for(var/frame in cabin_shade)
			rider.client.images |= cabin_shade[frame]
	var/datum/realspace_station/station = get_station(rider)
	station?.update_camera_eye()
	if(station?.zoomed_out)
		station.refresh_zoom()
	station?.refresh_hull_glow()
	refresh_decks()
	if(hide_interior)
		for(var/datum/realspace_vehicle/other AS in GLOB.realspace_hidden_vehicles - src)
			for(var/thing in other.blanks)
				rider.client.images |= other.blanks[thing]
	refresh_sight(rider)

/// Lets riders see the inside, whatever else their eyes, goggles and so on are doing
/datum/realspace_vehicle/proc/on_rider_sight(mob/living/rider)
	SIGNAL_HANDLER
	if(rider.see_invisible < INVISIBILITY_REALSPACE_INTERIOR && !sees_outside(rider))
		rider.set_invis_see(INVISIBILITY_REALSPACE_INTERIOR)

/// Makes riders see a piece the way it looks from the inside. Nobody else needs anything sent to them.
/datum/realspace_vehicle/proc/update_interior_image(obj/structure/realspace/piece)
	for(var/datum/realspace_station/station AS in get_stations())
		if(station.hull_viewer)
			station.update_hull_glow(piece)
	if((!piece.has_interior_look && !get_bay_side(piece)) || !is_piece(piece))
		return
	var/image/inside = interior_images[piece]
	if(inside)
		piece.style_interior_image(inside)
		return
	inside = image(piece.icon, piece)
	inside.plane = piece.plane
	inside.override = TRUE
	piece.style_interior_image(inside)
	interior_images[piece] = inside
	for(var/mob/living/rider AS in riders)
		if(!sees_outside(rider))
			rider.client?.images |= inside

/datum/realspace_vehicle/proc/remove_interior_image(obj/structure/realspace/piece)
	var/image/inside = interior_images[piece]
	if(!inside)
		return
	interior_images -= piece
	for(var/mob/living/rider AS in riders)
		rider.client?.images -= inside

// ---- Hiding the inside ----

/// Whether every wall around a tile is there and shut
/datum/realspace_vehicle/proc/is_sealed(turf/spot)
	var/obj/structure/realspace/frame/frame = footprint[spot]
	if(!frame?.slot) // it can be on its way out
		return FALSE
	for(var/datum/realspace_slot/slot AS in slots)
		if(slot.forward != frame.slot.forward || slot.right != frame.slot.right || !ispath(slot.path, /obj/structure/realspace/wall))
			continue
		if(slot.deck == 2) // nobody can look in up there
			continue
		if(!slot.piece?.density || slot.piece.broken)
			return FALSE
	return TRUE

/// Whether there's a hole in the walls around a tile. An open hatch isn't one: it only shows who is in it, not the machinery.
/datum/realspace_vehicle/proc/is_holed(turf/spot)
	var/obj/structure/realspace/frame/frame = footprint[spot]
	if(!frame?.slot)
		return TRUE
	for(var/datum/realspace_slot/slot AS in slots)
		if(slot.forward != frame.slot.forward || slot.right != frame.slot.right || slot.deck == 2 || !ispath(slot.path, /obj/structure/realspace/wall))
			continue
		if(!slot.piece || slot.piece.broken)
			return TRUE
	return FALSE

/// Hides or shows everything on a tile, for when one of its walls has changed
/datum/realspace_vehicle/proc/refresh_concealment(turf/spot)
	if(!hide_interior || !footprint[spot])
		return
	var/sealed = is_sealed(spot)
	var/holed = is_holed(spot)
	for(var/atom/movable/thing AS in spot)
		if(is_piece(thing))
			var/obj/structure/realspace/piece = thing
			if(!piece.outside)
				update_concealment(piece, !holed)
		else if(is_aboard(thing))
			update_concealment(thing, sealed)
	if(built)
		update_cabin_shade()

/datum/realspace_vehicle/proc/update_concealment(atom/movable/thing, sealed)
	if(stowed[thing] || perched[thing]) // it's drawn in the bay, which isn't there for anybody outside
		sealed = TRUE
	var/deck = get_deck(thing)
	if(deck == REALSPACE_ROOF_DECK || (!sealed && deck != 2))
		reveal(thing)
		return
	if(!isnull(concealed[thing]))
		hide_status_icons(thing) // they may have been given to somebody only just now
		return
	concealed[thing] = thing.invisibility
	thing.invisibility = max(thing.invisibility, INVISIBILITY_REALSPACE_INTERIOR)
	hide_status_icons(thing)
	// Being able to see this kind of invisibility isn't tied to one vehicle, so the crews of the others get a blank
	var/image/blank = image(null, thing)
	blank.override = TRUE
	blank.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	blanks[thing] = blank
	for(var/datum/realspace_vehicle/other AS in GLOB.realspace_hidden_vehicles - src)
		for(var/mob/living/rider AS in other.riders)
			rider.client?.images |= blank

/// Shows something to everybody again
/datum/realspace_vehicle/proc/reveal(atom/movable/thing)
	SIGNAL_HANDLER
	if(isnull(concealed[thing]))
		return
	if(thing.invisibility == INVISIBILITY_REALSPACE_INTERIOR)
		thing.invisibility = concealed[thing]
	concealed -= thing
	show_status_icons(thing)
	var/image/blank = blanks[thing]
	blanks -= thing
	for(var/datum/realspace_vehicle/other AS in GLOB.realspace_hidden_vehicles - src)
		for(var/mob/living/rider AS in other.riders)
			rider.client?.images -= blank
