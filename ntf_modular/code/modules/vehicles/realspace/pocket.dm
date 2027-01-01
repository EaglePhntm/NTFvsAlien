/*
 * A truck which is bigger on the inside than on the outside.
 *
 * On the map it's 2 wide and 3 long, like the ordinary Roadmaster. Inside it has the same layout as that one's interior,
 * which is 3 wide and 7 long. So there's more than one place to stand on each of its tiles, all of them on fake z levels of
 * their own. Rows are counted from the back and columns from the left:
 *
 *	row     0 1 2 | 3   4   5 | 6
 *	tile      0   |     1     | 2		Rows 0 to 3 are the seats, 4 is a partition with a curtain in the middle, 5 is
 *										the cab, and 6 is the dashboard with the engine under it
 *	column    0   | 1 2
 *	tile      0   |  1
 *
 * Places next to each other are always on the same tile or on ones next to each other. Going to another place on the same
 * tile doesn't move anything on the map, and everything else is an ordinary step.
 *
 * Outside it's the sprite of the ordinary Roadmaster, cut up into its walls and wheels and in the same place on its tiles,
 * so that nobody can tell which kind it is until they look inside.
 *
 * What the inside looks like is in pocket_view.dm, and shots and explosions are in pocket_combat.dm.
 */

/// How many rows there are inside, and on each tile of the vehicle. The front tiles only have the last one.
#define REALSPACE_POCKET_ROWS 7
#define REALSPACE_TILE_ROWS 3
#define REALSPACE_POCKET_COLUMNS 3
/// The row with the partition, which can only be crossed in the middle
#define REALSPACE_PARTITION_ROW 4
/// The first place on each tile counts as deck 1, and the others from here on: two for each row
#define REALSPACE_FIRST_PLACE 10

/// How much cargo it takes to slow the vehicle down as far as it goes
#define REALSPACE_FULL_LOAD 60
/// How much longer a fully loaded vehicle takes for each tile
#define REALSPACE_LOAD_SLOWDOWN 0.6

/datum/realspace_vehicle/pocket
	name = "TransCO 'Roadmaster' Logistics Truck"
	length = 3
	width = 2
	mass = 3
	decks = 2 // not really, but it has things which aren't on the ordinary level
	hide_interior = TRUE
	solid_darkness = TRUE // what's outside isn't where it seems to be from in here, and doesn't move along with the inside
	step_delays = list(0.6 SECONDS, 0.35 SECONDS, 0.25 SECONDS)
	/// step_delays without any cargo
	var/list/empty_delays
	/// People slowed down by how cramped it is
	var/list/cramped = list()
	/// Things which are about to take a step in here = the deck that takes them to
	var/list/headed = list()

/datum/realspace_vehicle/pocket/New(turf/corner, facing = SOUTH)
	empty_delays = step_delays.Copy()
	. = ..()
	for(var/turf/spot AS in footprint)
		for(var/atom/movable/thing AS in spot)
			if(is_aboard(thing))
				update_plane(thing)

/datum/realspace_vehicle/pocket/Destroy(force)
	built = FALSE
	deltimer(peek_timer)
	peek_timer = null
	for(var/mob/living/peeker AS in peekers.Copy())
		remove_peeker(peeker)
	for(var/turf/spot AS in footprint)
		for(var/atom/movable/thing AS in spot)
			release(thing)
	return ..()

/datum/realspace_vehicle/pocket/build_blueprint()
	for(var/forward in 0 to 2)
		for(var/right in 0 to 1)
			add_slot(/obj/structure/realspace/frame/roadmaster, forward, right)
			add_slot(/obj/structure/realspace/part/wheel/roadmaster, forward, right)
		add_slot(/obj/structure/realspace/wall/roadmaster, forward, 0, 90)
		add_slot(/obj/structure/realspace/wall/roadmaster, forward, 1, -90)
	for(var/right in 0 to 1)
		add_slot(/obj/structure/realspace/wall/windshield/roadmaster, 2, right)
		add_slot(/obj/structure/realspace/part/headlight/built_in, 2, right)
	add_slot(/obj/structure/realspace/wall/roadmaster, 0, 0, 180)
	add_slot(/obj/structure/realspace/wall/door/roadmaster, 0, 1, 180)
	for(var/row in 0 to 3)
		add_place(/obj/structure/realspace/seat/bench, row, 0)
		add_place(/obj/structure/realspace/seat/bench, row, 2)
	add_place(/obj/structure/realspace/part/cab_curtain, REALSPACE_PARTITION_ROW, 1)
	add_place(/obj/structure/realspace/seat/driver/tankette, 5, 0)
	add_place(/obj/structure/realspace/seat/tankette/passenger, 5, 2)
	add_place(/obj/structure/realspace/part/camera_console/map_table, 6, 1)
	add_place(/obj/structure/realspace/part/engine, 6, 0)
	add_place(/obj/structure/realspace/part/alternator, 6, 0)
	add_place(/obj/structure/realspace/part/battery, 6, 0)
	add_place(/obj/structure/realspace/part/gearbox, 6, 2)
	add_place(/obj/structure/realspace/part/fuel_tank, 6, 2)
	add_slot(/obj/structure/realspace/part/camera/built_in/hidden, 0, 0, 180)
	add_slot(/obj/structure/realspace/part/camera/built_in/hidden/wide, 2, 0, 90)
	add_slot(/obj/structure/realspace/part/camera/built_in/hidden/wide, 2, 1, -90)

/// Adds a slot for something in one of the places inside
/datum/realspace_vehicle/pocket/proc/add_place(path, row, column)
	add_slot(path, get_row_forward(row), get_column_right(column), deck = get_place_deck(row, column))

/obj/effect/spawner/realspace_vehicle/pocket
	name = "bigger on the inside Roadmaster spawner"
	icon = 'ntf_modular/icons/obj/vehicles/transport_truck.dmi'
	icon_state = "truck_enclosed"
	vehicle_type = /datum/realspace_vehicle/pocket

// ---- Where things are ----

/// The tile a row is on, counted from the back
/datum/realspace_vehicle/pocket/proc/get_row_forward(row)
	return round(row / REALSPACE_TILE_ROWS)

/// The tile a column is on, counted from the left
/datum/realspace_vehicle/pocket/proc/get_column_right(column)
	return column > 0 ? 1 : 0

/// The deck for a place, on the tile it's on
/datum/realspace_vehicle/pocket/proc/get_place_deck(row, column)
	var/number = (row % REALSPACE_TILE_ROWS) * 2 + (column == 2)
	return number ? REALSPACE_FIRST_PLACE + number : 1

/// The row and column of a deck on one of our tiles
/datum/realspace_vehicle/pocket/proc/get_deck_place(turf/spot, deck)
	var/datum/realspace_slot/slot = astype(footprint[spot], /obj/structure/realspace/frame)?.slot
	if(!slot)
		return null
	var/number = max(deck - REALSPACE_FIRST_PLACE, 0)
	return list(min(slot.forward * REALSPACE_TILE_ROWS + round(number / 2), REALSPACE_POCKET_ROWS - 1), slot.right + (slot.right ? number % 2 : 0))

/// The row and column something aboard is in
/datum/realspace_vehicle/pocket/proc/get_place(atom/movable/thing)
	var/datum/realspace_slot/slot = pieces[thing]
	if(slot) // in the middle of a turn the tile it's on can still count as another one
		var/number = max(slot.deck - REALSPACE_FIRST_PLACE, 0)
		return list(slot.forward * REALSPACE_TILE_ROWS + round(number / 2), slot.right + (slot.right ? number % 2 : 0))
	return get_deck_place(thing.loc, get_deck(thing))

/// The rows on a tile, starting with the one that a hole in its side leads to
/datum/realspace_vehicle/pocket/proc/get_tile_rows(forward)
	switch(forward)
		if(0)
			return list(1, 0, 2)
		if(1)
			return list(3, 5)
	return list(REALSPACE_POCKET_ROWS - 1)

/datum/realspace_vehicle/pocket/proc/get_tile_columns(right)
	return right ? list(1, 2) : list(0)

/// Whether there's a wall instead of a place to stand
/datum/realspace_vehicle/pocket/proc/is_solid(row, column)
	return row == REALSPACE_PARTITION_ROW && column != 1

/// Between the seats and the wall it's a tight fit
/datum/realspace_vehicle/pocket/proc/is_cramped(atom/movable/thing)
	var/list/place = get_place(thing)
	return place && place[1] < REALSPACE_PARTITION_ROW && place[2] != 1

/datum/realspace_vehicle/pocket/proc/get_side_direction(to_left)
	return turn(dir, to_left ? 90 : -90)

/// How far from the back and the left a turf is, in tiles of the vehicle. Null if there's nothing left to measure from.
/datum/realspace_vehicle/pocket/proc/get_local(turf/spot)
	var/turf/known = get_known_turf()
	if(!known)
		return null
	var/obj/structure/realspace/frame/anchor = footprint[known]
	var/list/offset = world_to_local(spot.x - known.x, spot.y - known.y)
	return list(anchor.slot.forward + offset[1], anchor.slot.right + offset[2])

/**
 * The rows and columns something takes up, as first row, last row, first column and last column. Outside they carry on
 * past the hull on every side.
 */
/datum/realspace_vehicle/pocket/proc/get_extent(atom/thing)
	while(ismovable(thing) && ismovable(thing.loc))
		thing = thing.loc
	var/datum/realspace_slot/slot
	if(ismovable(thing))
		slot = pieces[thing]
		if(slot ? slot.deck : is_aboard(thing))
			var/list/place = get_place(thing)
			if(place)
				return list(place[1], place[1], place[2], place[2])
	var/list/local = get_local(get_turf(thing))
	var/forward = local[1]
	var/right = local[2]
	. = list(forward * REALSPACE_TILE_ROWS, forward * REALSPACE_TILE_ROWS + REALSPACE_TILE_ROWS - 1, right, right)
	if(forward < 0)
		.[1] = forward
		.[2] = forward
	else if(forward > 1)
		.[1] = forward + REALSPACE_POCKET_ROWS - length
		.[2] = .[1]
	if(right > 0)
		.[3] = right > 1 ? right + 1 : 1
		.[4] = right + 1
	if(!ispath(slot?.path, /obj/structure/realspace/wall))
		return
	switch(SIMPLIFY_DEGREES(slot.angle))
		if(90, 270)
			.[3] = right ? 2 : 0
			.[4] = .[3]
		if(180)
			.[2] = .[1]

/// How far apart two things are inside, in rows or columns, whichever is more
/datum/realspace_vehicle/pocket/proc/get_gap(atom/one, atom/other)
	var/list/first = get_extent(one)
	var/list/second = get_extent(other)
	return max(first[1] - second[2], second[1] - first[2], first[3] - second[4], second[3] - first[4], 0)

/// The deck something will be on once it steps onto one of our tiles
/datum/realspace_vehicle/pocket/proc/get_arrival_deck(atom/movable/mover, turf/spot, turf/from = mover.loc)
	if(headed[mover])
		return headed[mover]
	if(footprint[from])
		return get_deck(mover) || 1
	var/datum/realspace_slot/slot = astype(footprint[spot], /obj/structure/realspace/frame)?.slot
	if(!slot || !isturf(from) || get_dist(from, spot) > 1)
		return get_default_deck(spot)
	var/right = get_local(from)[2]
	if(right >= 0 && right <= 1) // from the front or back, where it leads to the middle
		return get_place_deck(slot.forward ? REALSPACE_POCKET_ROWS - 1 : 0, slot.right)
	var/column = right < 0 ? 0 : 2
	var/list/rows = get_tile_rows(slot.forward)
	for(var/row in rows)
		if(!get_obstacle(mover, spot, get_place_deck(row, column)))
			return get_place_deck(row, column)
	return get_place_deck(rows[1], column)

/// Where things end up which got onto a tile in no particular way
/datum/realspace_vehicle/pocket/proc/get_default_deck(turf/spot)
	var/list/local = get_local(spot)
	return local[1] == 1 ? get_place_deck(5, local[2]) : 1

/// Whether something can walk past what's standing on one of our tiles, because it's in another place
/datum/realspace_vehicle/pocket/proc/passes_by(atom/movable/obstacle, atom/movable/mover)
	var/deck = get_deck(obstacle)
	return deck && deck != get_arrival_deck(mover, obstacle.loc)

/// Whether there's another person in the way between the seats and the wall, where there's only room for one
/datum/realspace_vehicle/pocket/proc/is_cramped_by(mob/living/obstacle, mob/living/mover)
	return isliving(obstacle) && isliving(mover) && obstacle != mover && !(mover.pass_flags & PASS_MOB) && isnull(underneath[obstacle]) && is_cramped(obstacle)

/// Whatever is in the way in a place
/datum/realspace_vehicle/pocket/proc/get_obstacle(atom/movable/mover, turf/spot, deck)
	for(var/atom/movable/obstacle AS in spot)
		if(obstacle == mover || is_piece(obstacle) || (obstacle in mover.buckled_mobs) || !isnull(underneath[obstacle]) || get_deck(obstacle) != deck)
			continue
		if((!obstacle.density && !is_cramped_by(obstacle, mover)) || (obstacle.atom_flags & ON_BORDER) || (obstacle.status_flags & INCORPOREAL))
			continue
		return obstacle

// ---- Walking around ----

/// The place in a cardinal direction from something, as its row and column. Null if that's outside.
/datum/realspace_vehicle/pocket/proc/get_next_place(atom/movable/thing, direction)
	var/list/place = get_place(thing)
	if(!place)
		return null
	var/list/offset = world_to_local(!!(direction & EAST) - !!(direction & WEST), !!(direction & NORTH) - !!(direction & SOUTH))
	var/row = place[1] + offset[1]
	var/column = place[2] + offset[2]
	if(row < 0 || row >= REALSPACE_POCKET_ROWS || column < 0 || column >= REALSPACE_POCKET_COLUMNS)
		return null
	return list(row, column)

/// Whether the partition or the dashboard is in the way. With the cab torn open there's nothing left to stop anybody at the dashboard.
/datum/realspace_vehicle/pocket/proc/is_blocked(atom/movable/mover, list/place)
	if(is_solid(place[1], place[2]))
		return TRUE
	if(place[1] != REALSPACE_POCKET_ROWS - 1 || get_place(mover)[1] == place[1])
		return FALSE
	for(var/obj/structure/realspace/wall/windshield/glass in get_step(mover, dir))
		if(glass.vehicle == src && glass.density)
			return TRUE
	return FALSE

/// Goes to another place on the same tile. Returns whether it got there.
/datum/realspace_vehicle/pocket/proc/shift_place(atom/movable/mover, list/place, direction)
	if(mover.anchored)
		return FALSE
	var/new_deck = get_place_deck(place[1], place[2])
	if(isvehicle(mover) && place[2] != 1)
		mover.balloon_alert_to_viewers("too big!")
		return FALSE
	if(!(mover.atom_flags & DIRLOCK))
		mover.setDir(direction)
	var/old_deck = get_deck(mover)
	var/atom/movable/obstacle = get_obstacle(mover, mover.loc, new_deck)
	if(obstacle)
		if(obstacle != mover.pulling && !can_swap(mover, obstacle))
			if(!obstacle.density && !mover.throwing)
				mover.balloon_alert(mover, "no room!")
			mover.Bump(obstacle)
			return FALSE
		set_deck(obstacle, old_deck, get_slide_time(mover))
	set_deck(mover, new_deck, get_slide_time(mover))
	for(var/mob/living/passenger AS in mover.buckled_mobs)
		set_deck(passenger, new_deck, get_slide_time(mover))
	mover.last_move = direction
	mover.last_move_time = world.time
	if(!mover.throwing)
		for(var/obj/thing in mover.loc)
			if(!is_piece(thing) && isnull(underneath[thing]) && get_deck(thing) == new_deck)
				thing.fake_z_stepped_on(mover)
	return TRUE

/// Whether two people change places instead of bumping into each other
/datum/realspace_vehicle/pocket/proc/can_swap(mob/living/mover, mob/living/other)
	if(!isliving(mover) || !isliving(other) || mover.throwing || other.buckled || other.anchored || other.pulledby)
		return FALSE
	return mover.a_intent == INTENT_HELP && (other.a_intent == INTENT_HELP || other.stat)

/// How long it looks like it takes
/datum/realspace_vehicle/pocket/proc/get_slide_time(atom/movable/mover)
	return mover.throwing ? 1 : clamp(ICON_SIZE_ALL / max(mover.glide_size, 1) * world.tick_lag, 1, 10)

/// Whoever is holding on to something pulls it along into the place they just left
/datum/realspace_vehicle/pocket/proc/drag_along(atom/movable/puller, turf/old_loc, old_deck)
	var/atom/movable/dragged = puller.pulling
	if(!dragged || dragged.anchored || (!is_aboard(dragged) && !is_aboard(puller)))
		return
	if(get_dist(puller, dragged) <= 1 && get_gap(puller, dragged) <= 1)
		return
	if(dragged.loc != old_loc)
		if(old_deck && footprint[old_loc])
			headed[dragged] = old_deck
		dragged.moving_from_pull = puller
		dragged.Move(old_loc, get_dir(dragged, old_loc))
		dragged.moving_from_pull = null
		headed -= dragged
	if(old_deck && is_aboard(dragged) && dragged.loc == old_loc && get_deck(dragged) != old_deck)
		set_deck(dragged, old_deck, get_slide_time(puller))
	if(get_dist(puller, dragged) > 1 || get_gap(puller, dragged) > 1)
		puller.stop_pulling()

/atom/movable/Move(atom/newloc, direction, glide_size_override)
	var/datum/realspace_vehicle/pocket/room = length(GLOB.fake_z_rooms) && GLOB.fake_z_rooms[loc]
	if(!room || !newloc || !room.is_aboard(src) || room.headed[src])
		return ..()
	var/turf/old_loc = loc
	if(throwing && thrown_to_room == room) // the usual way of finding the next step only knows about tiles
		direction = room.get_direction_to(src, thrown_to_place)
		if(!direction)
			return TRUE
		newloc = get_step(src, direction)
	var/turf/target = get_turf(newloc)
	direction ||= get_dir(src, target)
	if(!direction || get_dist(src, target) > 1)
		return ..()
	if(ISDIAGONALDIR(direction))
		var/side = direction & ~(room.dir|REVERSE_DIR(room.dir))
		var/ahead = direction & ~side
		. = Move(get_step(src, side), side, glide_size_override)
		if(isturf(loc) && !QDELETED(src) && Move(get_step(src, ahead), ahead, glide_size_override))
			. = TRUE
		return
	var/old_deck = room.get_deck(src)
	var/list/place = room.get_next_place(src, direction)
	if(place && room.is_blocked(src, place))
		if(!(atom_flags & DIRLOCK))
			setDir(direction)
		return FALSE
	if(!place) // on the way out
		. = ..()
	else if(room.get_row_forward(place[1]) == room.get_local(loc)[1] && room.get_column_right(place[2]) == room.get_local(loc)[2])
		if(glide_size_override)
			set_glide_size(glide_size_override)
		. = room.shift_place(src, place, direction)
	else
		room.headed[src] = room.get_place_deck(place[1], place[2])
		. = ..()
		room.headed -= src
	if(pulling && !QDELETED(room) && (loc != old_loc || room.get_deck(src) != old_deck))
		room.drag_along(src, old_loc, old_deck)

/datum/realspace_vehicle/pocket/set_deck(atom/movable/thing, new_deck, slide_time = 0)
	if(new_deck == get_deck(thing))
		update_cramp(thing)
		return
	var/list/old_place = get_place(thing)
	forget_deck(thing)
	if(new_deck > 1)
		upstairs[thing] = new_deck
		thing.set_fake_z(get_level(new_deck))
		if(!(thing in riders))
			RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(forget_deck))
	update_cramp(thing)
	update_plane(thing)
	update_concealment(thing, is_sealed(thing.loc))
	refresh_hole(thing.loc)
	var/list/new_place = get_place(thing)
	if(slide_time && old_place && new_place)
		slide(thing, new_place[1] - old_place[1], new_place[2] - old_place[2], slide_time)
	for(var/mob/living/person AS in get_people(thing))
		sliding = slide_time
		refresh_sight(person)
		sliding = 0

/// They're at half their speed where it's tight
/datum/realspace_vehicle/pocket/proc/update_cramp(mob/living/person)
	if(!isliving(person))
		return
	if(!footprint[person.loc] || !isnull(underneath[person]) || !is_cramped(person))
		uncramp(person)
		return
	if(cramped[person])
		return
	cramped[person] = TRUE
	person.add_movespeed_modifier(MOVESPEED_ID_REALSPACE_CRAMPED, TRUE, 0, NONE, TRUE, max(person.cached_multiplicative_slowdown, 1))

/datum/realspace_vehicle/pocket/proc/uncramp(mob/living/person)
	if(!cramped[person])
		return
	cramped -= person
	person.remove_movespeed_modifier(MOVESPEED_ID_REALSPACE_CRAMPED)

/datum/realspace_vehicle/pocket/get_level(deck)
	if(!deck)
		return FAKE_Z_ANY
	return deck > REALSPACE_FIRST_PLACE ? FAKE_Z_BESIDE + deck - REALSPACE_FIRST_PLACE : FAKE_Z_GROUND

// None of the decks here are above each other, so there's nothing to hide from anybody
/datum/realspace_vehicle/pocket/is_upstairs(atom/movable/thing)
	return FALSE

/datum/realspace_vehicle/pocket/refresh_decks()
	return

// ---- Getting in and out ----

/datum/realspace_vehicle/pocket/set_footprint(list/new_footprint)
	var/first = !length(GLOB.fake_z_rooms)
	for(var/turf/spot AS in footprint)
		if(!new_footprint[spot] && GLOB.fake_z_rooms[spot] == src)
			GLOB.fake_z_rooms -= spot
	. = ..()
	for(var/turf/spot AS in footprint)
		GLOB.fake_z_rooms[spot] = src
	if(first != !length(GLOB.fake_z_rooms))
		toggle_realspace_planes()

/datum/realspace_vehicle/pocket/on_turf_entered(turf/source, atom/movable/arrived, atom/old_loc)
	if(!is_aboard(arrived))
		return
	var/atom/movable/holder = ismovable(old_loc) ? old_loc : null
	while(ismovable(holder?.loc))
		holder = holder.loc
	var/from_inside = holder && footprint[holder.loc]
	var/arrival_deck = headed[arrived] || (from_inside ? (get_deck(holder) || get_default_deck(source)) : (isturf(old_loc) && !footprint[old_loc] ? get_arrival_deck(arrived, source, old_loc) : (upstairs[arrived] || get_default_deck(source))))
	settling = arrived
	..()
	var/list/place = get_deck_place(source, arrival_deck)
	if(place) // it may have been put on another tile, which doesn't have that place
		if(is_solid(place[1], place[2]))
			place = get_deck_place(source, get_default_deck(source))
		set_deck(arrived, get_place_deck(place[1], place[2]))
	settling = null
	sliding = isturf(old_loc) && get_dist(old_loc, source) <= 1 ? get_slide_time(arrived) : 0
	if(sliding && !footprint[old_loc])
		glide_through_wall(arrived, get_place(arrived), 1)
	for(var/mob/living/person AS in get_people(arrived))
		refresh_sight(person)
	sliding = 0
	update_plane(arrived)
	refresh_hole(source)
	if(ismob(old_loc)) // dropping something puts it back on the usual plane afterwards
		addtimer(CALLBACK(src, PROC_REF(update_plane), arrived), 1)

/datum/realspace_vehicle/pocket/on_turf_spawned(turf/source, atom/movable/created)
	. = ..()
	// There are no walls between the places on a tile, so it fills all of them
	if(istype(created, /obj/fire) || istype(created, /obj/effect/particle_effect/smoke))
		created.set_fake_z(FAKE_Z_ANY)
		addtimer(CALLBACK(src, PROC_REF(show_everywhere), created), 1)

/**
 * Most places are drawn somewhere else than where they are, so getting in or out there takes them a bit further than a step.
 * Where the tailgate is they're in the same spot.
 */
/datum/realspace_vehicle/pocket/proc/glide_through_wall(atom/movable/thing, list/place, inwards)
	var/list/shift = place && get_drawn_shift(place[1], place[2])
	if(shift && (shift[1] || shift[2]))
		slide(thing, shift[1] * inwards, shift[2] * inwards, sliding)

/datum/realspace_vehicle/pocket/on_turf_exited(turf/source, atom/movable/gone)
	var/list/old_place = isnull(underneath[gone]) && can_be_covered(gone) ? get_deck_place(source, get_deck(gone)) : null
	sliding = isturf(gone.loc) && get_dist(gone, source) <= 1 ? get_slide_time(gone) : 0
	. = ..()
	if(!footprint[gone.loc])
		restore_plane(gone)
		if(sliding)
			glide_through_wall(gone, old_place, -1)
		slides -= gone
		if(isliving(gone))
			uncramp(gone)
	refresh_hole(source)

/// Somebody came or went behind a big hole, which can uncover whoever is behind them
/datum/realspace_vehicle/pocket/proc/refresh_hole(turf/spot)
	if(length(get_shown_decks(spot)))
		refresh_concealment(spot)

/// The tailgate is only as wide as the aisle, as long as there's any of it left
/datum/realspace_vehicle/pocket/on_turf_exit(turf/source, atom/movable/mover, direction, list/knownblockers)
	if(is_aboard(mover) && (direction & REVERSE_DIR(dir)) && !footprint[get_step(source, REVERSE_DIR(dir))])
		var/list/place = get_place(mover)
		if(place && place[2] == 2)
			for(var/obj/structure/realspace/wall/door/door in source)
				if(door.vehicle == src && door.dir == REVERSE_DIR(dir))
					return COMPONENT_ATOM_BLOCK_EXIT
	return ..()

/datum/realspace_vehicle/pocket/cover(atom/movable/thing)
	. = ..()
	release(thing)

/datum/realspace_vehicle/pocket/install(obj/structure/realspace/piece, datum/realspace_slot/slot, turf/spot)
	. = ..()
	update_plane(piece)
	update_engine_bay()

/datum/realspace_vehicle/pocket/detach(obj/structure/realspace/piece)
	. = ..()
	restore_plane(piece)
	set_covered_by_dashboard(piece, FALSE)
	update_engine_bay()

/// What's under the dashboard can only be seen and reached while that's off, or gone
/datum/realspace_vehicle/pocket/proc/update_engine_bay()
	var/list/closed = list(FALSE, FALSE)
	for(var/obj/structure/realspace/wall/windshield/roadmaster/glass in pieces)
		closed[glass.slot.right + 1] = !glass.panel_open
	for(var/obj/structure/realspace/part/part in pieces)
		if(part.slot.deck && part.slot.forward == length - 1 && !istype(part, /obj/structure/realspace/part/camera_console))
			set_covered_by_dashboard(part, closed[part.slot.right + 1])

/datum/realspace_vehicle/pocket/proc/set_covered_by_dashboard(obj/structure/realspace/part/part, covered)
	if(!istype(part))
		return
	part.alpha = covered ? 0 : 255
	part.mouse_opacity = covered ? MOUSE_OPACITY_TRANSPARENT : initial(part.mouse_opacity)

/datum/realspace_vehicle/pocket/frame_lost(obj/structure/realspace/frame/lost, datum/realspace_slot/lost_slot)
	var/list/old_footprint = footprint.Copy()
	. = ..()
	for(var/turf/spot AS in old_footprint)
		if(footprint[spot])
			continue
		for(var/atom/movable/thing AS in spot)
			release(thing)
	if(!QDELETED(src))
		check_peekers()

/// Puts something back into the ordinary world, wherever it is now
/datum/realspace_vehicle/pocket/proc/release(atom/movable/thing)
	forget_deck(thing)
	uncramp(thing)
	restore_plane(thing)

/datum/realspace_vehicle/pocket/remove_rider(mob/living/rider)
	. = ..()
	uncramp(rider)
	refresh_view(rider)
	if(built && !QDELETED(rider))
		check_peekers()

/// Steps from one place to another on the same tile don't have to wait for the vehicle to move
/datum/realspace_vehicle/pocket/queue_walk(mob/living/walker, direction)
	if(!speed || !drive_timer || !footprint[walker.loc] || !isnull(underneath[walker]))
		return ..()
	var/side = direction & ~(dir|REVERSE_DIR(dir))
	var/list/here = get_local(walker.loc)
	var/blocked = 0
	for(var/part in list(side, direction & ~side))
		var/list/place = part && get_next_place(walker, part)
		if(!place)
			continue
		if(is_blocked(walker, place))
			blocked |= part
			continue
		if(get_row_forward(place[1]) != here[1] || get_column_right(place[2]) != here[2])
			continue
		walkers -= walker
		var/client/user = walker.client
		if(user && user.move_delay > world.time)
			return TRUE
		walker.Move(get_step(walker, part), part)
		user?.move_delay = world.time + walker.cached_multiplicative_slowdown
		return TRUE
	if(blocked)
		walker.setDir(blocked)
	direction &= ~blocked
	return direction ? ..(walker, direction) : TRUE

/datum/realspace_vehicle/pocket/can_walk_to(mob/living/walker, direction)
	var/list/place = get_next_place(walker, direction)
	if(!place || is_blocked(walker, place))
		return FALSE
	var/turf/target = get_step(walker, direction)
	return !!footprint[target] && !get_obstacle(walker, target, get_place_deck(place[1], place[2]))

// ---- Cargo ----

/// Everything loose next to the walls
/datum/realspace_vehicle/pocket/proc/get_cargo(turf/spot)
	. = list()
	for(var/turf/tile AS in (spot ? list(spot) : footprint))
		for(var/obj/thing in tile)
			if(!is_piece(thing) && is_aboard(thing) && get_deck(thing) && is_cramped(thing))
				. += thing

/// A loaded vehicle takes longer to get going, and drives slower
/datum/realspace_vehicle/pocket/proc/update_load()
	var/load = 0
	for(var/obj/thing AS in get_cargo())
		if(isitem(thing))
			var/obj/item/item = thing
			load += item.w_class
			continue
		load += 8
		for(var/obj/item/item in thing)
			load += item.w_class
	var/factor = 1 + REALSPACE_LOAD_SLOWDOWN * min(load / REALSPACE_FULL_LOAD, 1)
	for(var/i in 1 to length(empty_delays))
		step_delays[i] = empty_delays[i] * factor

/datum/realspace_vehicle/pocket/drive_tick()
	update_load()
	return ..()

/obj/item/weapon/gun/able_to_fire(mob/user)
	. = ..()
	if(!. || !user || w_class < WEIGHT_CLASS_BULKY || !length(GLOB.fake_z_rooms))
		return
	var/datum/realspace_vehicle/pocket/room = GLOB.fake_z_rooms[user.loc]
	if(room?.is_aboard(user) && room.is_cramped(user))
		user.balloon_alert(user, "no room to aim this!")
		return FALSE

// ---- Hull ----

/obj/structure/realspace/frame/roadmaster
	name = "truck bed"
	desc = "The floor and canopy of a truck. If this goes, so does everything standing on it."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_damaged.dmi'
	icon_state = "frame_0_0"
	sliced = TRUE
	interior_state = "floor_0_0"

/obj/structure/realspace/frame/roadmaster/style_interior_image(image/inside)
	. = ..()
	style_roadmaster_inside(inside, "floor_[get_slice()]")

/// Each of these pictures is five tiles across, with everything there is to see of the inside on that side of the tile
/obj/structure/realspace/proc/style_roadmaster_inside(image/inside, state)
	inside.icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_inside.dmi'
	inside.icon_state = state
	inside.dir = vehicle ? vehicle.dir : NORTH
	// Otherwise something this big counts as being in front of everything further up
	inside.layer = BACKGROUND_LAYER + inside.layer
	inside.pixel_x = -64 - initial(pixel_x)
	inside.pixel_y = -64 - initial(pixel_y)
	inside.appearance_flags |= RESET_TRANSFORM // it doesn't turn around the same point as the outside

/obj/structure/realspace/wall/roadmaster
	name = "truck side"
	desc = "The lightly armoured side of a logistics truck."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull_damaged.dmi'
	icon_state = "hull_left_0_0"
	sliced = TRUE
	has_interior_look = TRUE
	interior_state = "left_0"
	pixel_x = -16 // the pictures are twice the size of a tile, so that they can stick out
	pixel_y = -16

/obj/structure/realspace/wall/roadmaster/style_interior_image(image/inside)
	. = ..()
	if(slot)
		var/side = get_side_name()
		style_roadmaster_inside(inside, "[side]_[side == "back" ? slot.right : slot.forward]")

/obj/structure/realspace/wall/windshield/roadmaster
	name = "truck cab"
	desc = "The front of a logistics truck."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull_damaged.dmi'
	icon_state = "hull_front_2_0"
	sliced = TRUE
	has_interior_look = TRUE
	interior_state = "front_0"
	pixel_x = -16
	pixel_y = -16
	/// Whether the dashboard is off
	var/panel_open = FALSE

/// The shutter is on the inside, so that nothing gives it away
/obj/structure/realspace/wall/windshield/roadmaster/set_shuttered(new_shuttered)
	. = ..()
	color = null
	update_appearance()

/obj/structure/realspace/wall/windshield/roadmaster/style_interior_image(image/inside)
	. = ..()
	if(!slot)
		return
	style_roadmaster_inside(inside, "front_[slot.right][panel_open ? "_open" : (shuttered ? "_shut" : "")]")

/obj/structure/realspace/wall/windshield/roadmaster/examine(mob/user)
	. = ..()
	if(vehicle?.is_aboard(user))
		. += span_notice("The dashboard can be [panel_open ? "put back" : "taken off"] with alt-click. The engine, gearbox, fuel tank and battery are under it.")

/// Takes the dashboard off to get at what's under it
/obj/structure/realspace/wall/windshield/roadmaster/AltClick(mob/user)
	if(!vehicle?.is_aboard(user) || !isliving(user) || user.incapacitated() || !user.CanReach(src))
		return ..()
	for(var/obj/structure/realspace/wall/windshield/roadmaster/glass in vehicle.pieces)
		if(glass != src)
			glass.panel_open = !panel_open
			glass.update_appearance()
	panel_open = !panel_open
	balloon_alert(user, panel_open ? "dashboard off" : "dashboard back on")
	playsound(src, 'sound/items/crowbar.ogg', 25, TRUE)
	update_appearance()
	astype(vehicle, /datum/realspace_vehicle/pocket)?.update_engine_bay()

/obj/structure/realspace/wall/door/roadmaster
	name = "truck tailgate"
	desc = "The way into the back of a logistics truck. It locks from the inside."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull_damaged.dmi'
	icon_state = "hull_back_0_1"
	sliced = TRUE
	has_interior_look = TRUE
	interior_state = "back_1"
	pixel_x = -16
	pixel_y = -16

/obj/structure/realspace/wall/door/roadmaster/style_interior_image(image/inside)
	. = ..()
	style_roadmaster_inside(inside, density ? "back_1" : "back_1_open")

/obj/structure/realspace/part/wheel/roadmaster
	name = "truck wheel"
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull_damaged.dmi'
	icon_state = "wheel_loose"
	layer = REALSPACE_WALL_LAYER + 0.001
	has_interior_look = TRUE
	interior_state = "" // it's under the floor
	pixel_x = -16
	pixel_y = -16

/obj/structure/realspace/part/wheel/roadmaster/get_side_name()
	return slot.right ? "right" : "left"

/obj/structure/realspace/part/wheel/roadmaster/update_icon_state()
	. = ..()
	if(slot)
		icon_state = "wheel_[get_side_name()]_[get_slice()]"
		return
	icon = initial(icon)
	icon_state = "wheel_loose"

/obj/structure/realspace/part/wheel/roadmaster/setDir(newdir)
	. = ..()
	pixel_x = initial(pixel_x)
	pixel_y = initial(pixel_y)

// ---- Furniture ----

/// Two seats next to each other, but there's only room for one person
/obj/structure/realspace/seat/bench
	name = "double seat"
	desc = "Two seats side by side against the wall. It's so cramped here that only one person fits."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_hull.dmi'
	icon_state = "bench"
	damaged_icon = null
	pixel_x = -16
	pixel_y = -16

/obj/structure/realspace/seat/bench/setDir(newdir)
	. = ..()
	pixel_x = initial(pixel_x)
	pixel_y = initial(pixel_y)

/// Has the periscope over it. There's nothing to steer with.
/obj/structure/realspace/seat/tankette/passenger
	name = "passenger seat"
	desc = "The seat next to the driver, with a periscope over it."

/obj/structure/realspace/seat/tankette/passenger/update_overlays()
	. = ..()
	. += mutable_appearance('ntf_modular/icons/obj/vehicles/realspace_roadmaster_inside_parts.dmi', "periscope", layer + 0.01)

/obj/structure/realspace/part/cab_curtain
	name = "curtain"
	desc = "Keeps the light in the cab out of the back. With it open you can see through to the other side."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_inside_parts.dmi'
	icon_state = "curtain"
	damaged_icon = null
	layer = ABOVE_MOB_LAYER
	max_integrity = 40
	rebuild_material = /obj/item/stack/sheet/mineral/plastic
	rebuild_amount = 4
	var/drawn = TRUE

/obj/structure/realspace/part/cab_curtain/update_icon_state()
	. = ..()
	icon_state = drawn ? "curtain" : "curtain_open"

/obj/structure/realspace/part/cab_curtain/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	drawn = !drawn
	layer = drawn ? ABOVE_MOB_LAYER : OBJ_LAYER
	playsound(src, pick('sound/effects/medcurtain1.ogg', 'sound/effects/medcurtain2.ogg'), 15, TRUE)
	update_appearance()
	vehicle?.refresh_all_sight()
	return TRUE

/// The map table between the two halves of the dashboard
/obj/structure/realspace/part/camera_console/map_table
	icon = 'ntf_modular/icons/obj/vehicles/realspace_roadmaster_inside_parts.dmi'
	icon_state = "map"

/// Too well hidden to see from outside
/obj/structure/realspace/part/camera/built_in/hidden
	name = "hidden vehicle camera"

/obj/structure/realspace/part/camera/built_in/hidden/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)

/obj/structure/realspace/part/camera/built_in/hidden/wide
	view_range = 5
	field_of_view = 170

// ---- Throwing ----

/atom/movable
	/// Row and column this is being thrown to, if the target is in a vehicle like that
	var/list/thrown_to_place
	var/datum/realspace_vehicle/pocket/thrown_to_room

/atom/movable/throw_at(atom/target, range, speed = 5, thrower, spin, flying = FALSE, targetted_throw = TRUE)
	thrown_to_place = null
	thrown_to_room = null
	if(length(GLOB.fake_z_rooms) && ismovable(target))
		var/datum/realspace_vehicle/pocket/room = GLOB.fake_z_rooms[target.loc]
		if(room?.get_deck(target) && (room.is_piece(target) || room.is_aboard(target)))
			thrown_to_place = room.get_place(target)
			thrown_to_room = room
	return ..()

/// It only counted tiles on the map, so it may have to go on for a few more places
/atom/movable/stop_throw(flying = FALSE, original_layer)
	if(thrown_to_place)
		var/datum/realspace_vehicle/pocket/room = thrown_to_room
		if(throwing && !QDELETED(src) && !QDELETED(room) && GLOB.fake_z_rooms[loc] == room)
			for(var/i in 1 to REALSPACE_TILE_ROWS + 1)
				var/direction = room.is_aboard(src) && room.get_direction_to(src, thrown_to_place)
				if(!direction || !Move(get_step(src, direction), direction))
					break
		thrown_to_place = null
		thrown_to_room = null
	return ..()

/// Which way to go inside to get to a place, or 0 if that's here
/datum/realspace_vehicle/pocket/proc/get_direction_to(atom/movable/thing, list/goal)
	var/list/place = get_place(thing)
	if(!place)
		return 0
	var/ahead = SIGN(goal[1] - place[1])
	var/aside = SIGN(goal[2] - place[2])
	// The only way past the partition is in the middle
	if((place[1] - REALSPACE_PARTITION_ROW) * (goal[1] - REALSPACE_PARTITION_ROW) < 0 && place[2] != 1)
		return get_side_direction(place[2] == 2)
	if(aside && !is_solid(place[1], place[2] + aside) && (!ahead || !((place[1] - REALSPACE_PARTITION_ROW) * (goal[1] - REALSPACE_PARTITION_ROW) < 0)))
		return get_side_direction(aside < 0)
	if(ahead)
		return ahead > 0 ? dir : REVERSE_DIR(dir)
	return 0
