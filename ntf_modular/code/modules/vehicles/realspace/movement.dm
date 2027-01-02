/*
 * Moving happens in two halves. First every turf the vehicle is about to cover is cleared: things there are rammed,
 * shoved or run down, and if any of them holds, nothing moves. Only then is the whole vehicle put down in its new place.
 * Because no turf is ever covered without having been cleared, nothing outside can end up in the cabin, whichever
 * direction the vehicle moves or turns in.
 */

/// Moves the vehicle one tile in a cardinal direction, at the given speed band
/datum/realspace_vehicle/proc/try_step(direction, impact = 1)
	if(busy == world.time || !length(footprint))
		return FALSE
	busy = world.time
	. = do_step(direction, impact)
	flattened.Cut()
	busy = FALSE

/datum/realspace_vehicle/proc/do_step(direction, impact)
	var/list/destinations = list()
	for(var/turf/spot AS in footprint)
		var/turf/next = get_step(spot, direction)
		if(!next)
			speed = 0
			return FALSE
		destinations[spot] = next
	return move_to(destinations, dir, impact, direction)

/// Turns the vehicle on the spot. Vehicles which aren't square swing around their middle.
/datum/realspace_vehicle/proc/try_turn(new_dir)
	if(busy == world.time || !length(footprint) || !(new_dir in GLOB.cardinals))
		return FALSE
	if(new_dir == dir)
		return TRUE
	busy = world.time
	. = do_turn(new_dir)
	flattened.Cut()
	busy = FALSE

/datum/realspace_vehicle/proc/do_turn(new_dir)
	var/turf/known = footprint[1]
	var/obj/structure/realspace/frame/anchor = footprint[known]
	var/corner_x = known.x - offset_x(anchor.slot)
	var/corner_y = known.y - offset_y(anchor.slot)
	// Half the difference between the sides, rounded away from zero so that turning back undoes it.
	if(!(new_dir & dir) && !(new_dir & REVERSE_DIR(dir)))
		var/difference = (dir & (NORTH|SOUTH)) ? width - length : length - width
		var/shift = SIGN(difference) * CEILING(abs(difference) / 2, 1)
		corner_x += shift
		corner_y -= shift
	var/list/destinations = list()
	for(var/turf/spot AS in footprint)
		var/obj/structure/realspace/frame/frame = footprint[spot]
		var/turf/next = locate(corner_x + offset_x(frame.slot, new_dir), corner_y + offset_y(frame.slot, new_dir), known.z)
		if(!next)
			return FALSE
		destinations[spot] = next
	return move_to(destinations, new_dir, 1)

/// Clears the way and moves. push_dir is left out when turning, things are then pushed away from the middle.
/datum/realspace_vehicle/proc/move_to(list/destinations, new_dir, impact, push_dir)
	if(!clear_intrusions())
		speed = 0
		return FALSE
	var/list/old_footprint = footprint
	var/list/reserved = footprint.Copy()
	var/list/incoming = list()
	for(var/turf/spot AS in destinations)
		var/turf/next = destinations[spot]
		reserved[next] = TRUE
		if(!footprint[next])
			incoming += next
	var/result = clear_path(incoming, reserved, impact, push_dir)
	// Ramming something can cost us a frame, or the whole vehicle
	if(QDELETED(src) || footprint != old_footprint)
		return FALSE
	switch(result)
		if(REALSPACE_PATH_BLOCKED)
			crash(impact)
			return FALSE
		if(REALSPACE_PATH_SMASHED)
			speed = min(speed, max(impact - 1, 1))
	// Breaking something can leave something else in its place, such as a girder or somebody out of a locker.
	for(var/turf/next AS in incoming)
		if(get_obstruction(next))
			speed = min(speed, 1)
			return FALSE
	relocate(destinations, incoming, new_dir, impact, push_dir)
	return TRUE

/// Puts everything down in its new place. The way has to be clear already.
/datum/realspace_vehicle/proc/relocate(list/destinations, list/incoming, new_dir, impact, push_dir)
	var/list/hurrying = push_dir ? walk_riders(push_dir) : list()
	var/list/cargo = list()
	var/list/new_footprint = list()
	for(var/turf/spot AS in footprint)
		new_footprint[destinations[spot]] = footprint[spot]
		for(var/atom/movable/thing AS in spot)
			if(pieces[thing] || !isnull(underneath[thing]) || !can_be_covered(thing))
				continue
			cargo[thing] = destinations[spot]
			if(hide_interior && isnull(concealed[thing]))
				update_concealment(thing, is_sealed(spot))
			// Somebody created in here never came in through a door
			for(var/mob/living/person AS in get_people(thing))
				if(!HAS_TRAIT(person, TRAIT_REALSPACE_RIDER))
					add_rider(person)
	var/new_glide = dir == new_dir ? get_glide_size() : REALSPACE_JUMP_GLIDE_SIZE // turning can't be glided, so all of it jumps at once
	for(var/obj/structure/realspace/piece AS in pieces)
		var/turf/destination = destinations[piece.loc]
		// There are a lot of pieces, and for most of them nobody needs to know that they moved. Moved() is mostly there
		// to tell others, so only go through it if somebody is listening or the piece gives off light.
		if(piece._listen_lookup?[COMSIG_MOVABLE_MOVED] || length(piece.hybrid_light_sources) || length(piece.static_light_sources))
			carry(piece, destination, new_glide)
			for(var/datum/dynamic_light_source/light AS in piece.hybrid_light_sources)
				light.mask_holder.glide_size = new_glide
			continue
		piece.glide_size = new_glide
		piece.loc = destination
	for(var/atom/movable/thing AS in cargo)
		// Nobody can keep hold of something on the other side of the hull
		if(thing.pulling && isnull(cargo[thing.pulling]))
			thing.stop_pulling()
		if(thing.pulledby && isnull(cargo[thing.pulledby]))
			thing.pulledby.stop_pulling()
		carry(thing, cargo[thing], hurrying[thing] ? ICON_SIZE_ALL / get_first_half() * GLOB.glide_size_multiplier : new_glide)
	if(dir != new_dir)
		var/old_dir = dir
		var/list/old_middle = get_middle()
		dir = new_dir
		for(var/datum/realspace_slot/slot AS in slots)
			slot.piece?.setDir(turn(dir, slot.angle))
		set_footprint(new_footprint)
		refresh_all_sight() // looks people up in the footprint
		place_all_perched()
		shake_off_roof(REALSPACE_STUMBLE_CHANCE)
		for(var/datum/realspace_station/station AS in get_stations())
			station.update_camera_eye()
		swing(old_dir, old_middle)
	else
		set_footprint(new_footprint)
	for(var/obj/structure/realspace/part/camera_console/console AS in watched_consoles)
		console.update_picture()
	for(var/atom/movable/thing AS in underneath.Copy())
		if(!footprint[thing.loc])
			uncover(thing)
	for(var/turf/spot AS in incoming)
		for(var/atom/movable/thing AS in spot)
			if(!pieces[thing] && isnull(cargo[thing]) && can_be_covered(thing))
				roll_over(thing)
				if(QDELETED(src))
					return
	crush_underneath(impact)

/// How many pixels everything has to glide per tick to get to the next tile just as the next step is due.
/// The usual macro doesn't go slow enough, which makes things rush to the next tile and wait there.
/datum/realspace_vehicle/proc/get_glide_size()
	return min(ICON_SIZE_ALL / get_step_ticks() * GLOB.glide_size_multiplier, MAX_GLIDE_SIZE)

/// Moves one thing along with the vehicle. It hasn't moved relative to the floor it's on, so the turfs don't get told.
/datum/realspace_vehicle/proc/carry(atom/movable/thing, turf/destination, new_glide)
	var/turf/origin = thing.loc
	if(origin == destination)
		return
	if(thing.glide_size != new_glide)
		thing.set_glide_size(new_glide)
	thing.abstract_move(destination)
	if(origin.loc != destination.loc)
		var/area/old_area = origin.loc
		var/area/new_area = destination.loc
		old_area.Exited(thing, get_dir(origin, destination))
		new_area.Entered(thing, origin)

// ---- What's in the way ----

/// Whether something on this turf would end up inside the vehicle if it moved there now
/datum/realspace_vehicle/proc/get_obstruction(turf/spot)
	if(spot.density || is_drop(spot))
		return spot
	for(var/atom/movable/thing AS in spot)
		if(is_piece(thing) || (thing.status_flags & INCORPOREAL))
			continue
		if(isliving(thing))
			var/mob/living/person = thing
			if(!person.lying_angle && !flattened[person])
				return person
			continue
		if(!isobj(thing))
			continue
		var/obj/structure/realspace/piece = thing
		if(thing.density || (istype(piece) && piece.vehicle))
			return thing

/// Vehicles refuse to drive off an edge or into lava
/datum/realspace_vehicle/proc/is_drop(turf/spot)
	return isspaceturf(spot) || isopenspaceturf(spot) || istype(spot, /turf/open/liquid/lava)

/// Clears all the given turfs. Everything in the way gets hit, even if something else has already stopped us.
/datum/realspace_vehicle/proc/clear_path(list/incoming, list/reserved, impact, push_dir)
	. = REALSPACE_PATH_CLEAR
	for(var/turf/spot AS in incoming)
		if(is_drop(spot))
			return REALSPACE_PATH_BLOCKED
	var/list/struck = list()
	for(var/turf/spot AS in incoming)
		var/direction = push_dir || get_outward_dir(spot)
		var/turf/behind = get_step(spot, REVERSE_DIR(direction))
		var/obj/structure/realspace/frame/contact = footprint[behind] || footprint[footprint[1]]
		. = max(., clear_turf(spot, reserved, impact, direction, contact, struck))
		if(QDELETED(src))
			return REALSPACE_PATH_BLOCKED

/// Direction from the middle of the vehicle towards a turf outside it
/datum/realspace_vehicle/proc/get_outward_dir(turf/spot)
	var/x_sum = 0
	var/y_sum = 0
	for(var/turf/own AS in footprint)
		x_sum += own.x
		y_sum += own.y
	var/dx = spot.x - x_sum / length(footprint)
	var/dy = spot.y - y_sum / length(footprint)
	if(abs(dx) > abs(dy))
		return dx > 0 ? EAST : WEST
	return dy > 0 ? NORTH : SOUTH

/datum/realspace_vehicle/proc/clear_turf(turf/spot, list/reserved, impact, direction, obj/structure/realspace/frame/contact, list/struck)
	. = REALSPACE_PATH_CLEAR
	if(spot.density)
		return ram_turf(spot, impact, direction, contact)
	// Other vehicles go first. Whoever is inside is part of that collision, not something to be hit separately.
	for(var/obj/structure/realspace/piece in spot)
		var/datum/realspace_vehicle/other = piece.vehicle
		if(!other)
			continue
		if(!struck[other])
			struck[other] = ram_vehicle(other, spot, impact, direction, contact) + 1
		. = struck[other] - 1
		if(. == REALSPACE_PATH_BLOCKED)
			return
		break
	for(var/atom/movable/thing AS in spot)
		// Things can be deleted or moved by what happens to the ones before them
		if(QDELETED(thing) || struck[thing] || (thing.status_flags & INCORPOREAL) || !(thing in spot))
			continue
		struck[thing] = TRUE
		if(isliving(thing))
			. = max(., clear_mob(thing, reserved, impact, direction, contact))
			continue
		if(isobj(thing) && thing.density)
			. = max(., clear_object(thing, reserved, impact, direction, contact))

/datum/realspace_vehicle/proc/get_ram_damage(impact)
	return ram_damages[clamp(impact, 1, length(ram_damages))] * mass

/// Damages a wall we drove into
/datum/realspace_vehicle/proc/ram_turf(turf/spot, impact, direction, obj/structure/realspace/frame/contact)
	var/damage = get_ram_damage(impact)
	crash_sound(spot)
	recoil(contact, direction, damage)
	var/turf/closed/wall/wall = spot
	if(istype(wall) && !(wall.resistance_flags & INDESTRUCTIBLE))
		wall.take_damage(damage, BRUTE, MELEE, 0, get_driver())
	// Turfs are replaced in place, so this looks at whatever is there now
	return spot.density ? REALSPACE_PATH_BLOCKED : REALSPACE_PATH_SMASHED

/// Rams, and if possible shoves, a solid object
/datum/realspace_vehicle/proc/clear_object(obj/obstacle, list/reserved, impact, direction, obj/structure/realspace/frame/contact)
	var/pushable = !obstacle.anchored && obstacle.get_move_resist() < INFINITY
	// At a crawl loose things are nudged along unharmed
	if(pushable && impact <= 1 && shove(obstacle, reserved, list(direction)))
		return REALSPACE_PATH_CLEAR
	var/damage = get_ram_damage(impact)
	crash_sound(obstacle)
	// Something flimsy doesn't hit back harder than it could take
	recoil(contact, direction, (obstacle.resistance_flags & INDESTRUCTIBLE) ? damage : min(damage, obstacle.obj_integrity))
	obstacle.take_damage(damage, BRUTE, MELEE, FALSE, REVERSE_DIR(direction), 0, get_driver())
	if(QDELETED(obstacle) || !obstacle.density)
		return REALSPACE_PATH_SMASHED
	if(pushable && shove(obstacle, reserved, list(direction, turn(direction, 90), turn(direction, -90))))
		return REALSPACE_PATH_CLEAR
	return REALSPACE_PATH_BLOCKED

/// Hits another realspace vehicle, and pushes it along if it isn't heavier and has room
/datum/realspace_vehicle/proc/ram_vehicle(datum/realspace_vehicle/other, turf/spot, impact, direction, obj/structure/realspace/frame/contact)
	var/damage = get_ram_damage(impact)
	crash_sound(spot)
	recoil(contact, direction, damage)
	other.absorb_hit(other.footprint[spot], REVERSE_DIR(direction), damage)
	if(QDELETED(other))
		return REALSPACE_PATH_SMASHED
	if(other.mass <= mass && other.try_step(direction, 1))
		return REALSPACE_PATH_CLEAR
	return REALSPACE_PATH_BLOCKED

/**
 * Hits somebody in the way.
 *
 * At a crawl people are pushed along. Faster than that they are hurt, knocked over and thrown ahead or aside, and if
 * there is no room for that they go under the wheels, as does anybody who is already lying down.
 */
/datum/realspace_vehicle/proc/clear_mob(mob/living/victim, list/reserved, impact, direction, obj/structure/realspace/frame/contact)
	victim.buckled?.unbuckle_mob(victim, TRUE)
	if(victim.stat == DEAD || victim.lying_angle)
		flattened[victim] = TRUE
		return REALSPACE_PATH_CLEAR
	var/list/directions = list(direction, turn(direction, 90), turn(direction, -90))
	if(impact <= 1 && shove(victim, reserved, directions))
		return REALSPACE_PATH_CLEAR
	var/mob/living/driver = get_driver()
	if(driver)
		log_combat(driver, victim, "ran into", src, "at speed [impact]")
	victim.visible_message(span_danger("[victim] is hit by \the [name]!"), span_userdanger("You are hit by \the [name]!"))
	play_hull_noise(victim, 'sound/effects/bang.ogg', 40)
	victim.apply_damage(strike_damages[clamp(impact, 1, length(strike_damages))], BRUTE, BODY_ZONE_CHEST, MELEE, updating_health = TRUE, attacker = driver)
	if(QDELETED(victim))
		return REALSPACE_PATH_CLEAR
	// Too big to go under. They are pushed back, or they stop us.
	if(victim.anchored || victim.get_move_resist() == INFINITY || (victim.mob_size >= MOB_SIZE_BIG && victim.stat != DEAD))
		recoil(contact, direction, get_ram_damage(impact))
		if(!victim.anchored && shove(victim, reserved, directions))
			return REALSPACE_PATH_CLEAR
		return REALSPACE_PATH_BLOCKED
	victim.Knockdown(impact SECONDS)
	if(victim.mob_size > MOB_SIZE_SMALL)
		if(prob(deflect_chance))
			directions = list(directions[2], directions[3], direction)
		if(impact > 1 && shove(victim, reserved, directions))
			return REALSPACE_PATH_CLEAR
	flattened[victim] = TRUE
	return REALSPACE_PATH_CLEAR

/// Tries to move something out of the way, to a turf the vehicle isn't about to use itself
/datum/realspace_vehicle/proc/shove(atom/movable/thing, list/reserved, list/directions)
	for(var/direction in directions)
		var/turf/destination = get_step(thing, direction)
		if(!destination || reserved[destination])
			continue
		thing.set_glide_size(DELAY_TO_GLIDE_SIZE(step_delays[clamp(speed, 1, length(step_delays))]))
		if(thing.Move(destination, direction))
			return TRUE
		if(QDELETED(thing))
			return TRUE
	return FALSE

// ---- What it does to us ----

/// Damage to our own hull from hitting something
/datum/realspace_vehicle/proc/recoil(obj/structure/realspace/frame/contact, direction, damage)
	absorb_hit(contact, direction, damage * REALSPACE_RECOIL)

/// Damages the wall on one side of a frame. The frame takes some of it, or all of it if there is no wall left.
/datum/realspace_vehicle/proc/absorb_hit(obj/structure/realspace/frame/contact, side, damage)
	if(QDELETED(contact))
		return
	for(var/obj/structure/realspace/wall/wall AS in get_pieces(/obj/structure/realspace/wall, contact.loc))
		if(wall.dir != side || wall.raised)
			continue
		wall.take_damage(damage * 0.8, BRUTE, null, FALSE)
		damage *= 0.2
		break
	contact.take_damage(damage, BRUTE, null, FALSE)

/// We hit something that held. Whoever isn't sitting down is thrown to the floor.
/datum/realspace_vehicle/proc/crash(impact)
	speed = 0
	if(impact < 2)
		return
	shake_off_roof(60)
	if(impact < 3)
		return
	for(var/mob/living/occupant AS in get_occupants())
		if(occupant.buckled)
			continue
		occupant.Knockdown(2 SECONDS)
		occupant.apply_damage(10, BRUTE, BODY_ZONE_CHEST, MELEE, updating_health = TRUE)
		to_chat(occupant, span_userdanger("The crash throws you to the floor!"))

/datum/realspace_vehicle/proc/crash_sound(atom/source)
	if(!COOLDOWN_FINISHED(src, crash_cooldown))
		return
	COOLDOWN_START(src, crash_cooldown, 1 SECONDS)
	play_hull_noise(source, 'sound/vehicles/car_crash.ogg', 40)
