/*
 * Walking around in a vehicle which is moving.
 *
 * Clients glide things towards their new tile, but if something moves on in the same direction before it got there, it
 * jumps to the end of that tile first. Sideways and back it carries on from where it was. So people don't walk whenever
 * they like while the vehicle moves, their steps are taken together with its own: one to the side makes a diagonal, one to
 * the back cancels out, and one to the front is split into two halves at twice the speed.
 */
/datum/realspace_vehicle
	/// People walking around in here = list(direction, when they last asked, whether they've already taken a step)
	var/list/walkers = list()

/client/Move(atom/newloc, direction, glide_size_override)
	if(direction && isliving(mob) && HAS_TRAIT(mob, TRAIT_REALSPACE_RIDER) && walk_in_realspace_vehicle(direction))
		return FALSE
	return ..()

/// Leaves a step to the vehicle, if it's one that needs to be timed. Anything unusual is left to the normal code.
/client/proc/walk_in_realspace_vehicle(direction)
	var/mob/living/walker = mob
	if(!walker.canmove || walker.stat || walker.buckled || walker.pulledby || walker.notransform || walker.control_object || walker.remote_control)
		return FALSE
	if(walker.shifting || walker.is_shifted || walker.IsConfused())
		return FALSE
	var/obj/structure/realspace/frame/floor = locate() in walker.loc
	if(!floor?.vehicle?.try_climb_step(walker, direction) && !floor?.vehicle?.queue_walk(walker, direction))
		return FALSE
	next_move_dir_add = NONE
	next_move_dir_sub = NONE
	return TRUE

/datum/realspace_vehicle/proc/queue_walk(mob/living/walker, direction)
	if(!speed || !drive_timer || !footprint[walker.loc] || !isnull(underneath[walker]))
		return FALSE
	if(!footprint[get_step(walker, direction)])
		if(get_deck(walker) == REALSPACE_ROOF_DECK)
			return FALSE // off the edge they go
		// Walking against the hull does nothing. If there's a way out they're free to take it.
		for(var/obj/structure/realspace/wall/wall in walker.loc)
			if(wall.vehicle == src && wall.density && (wall.dir & direction) && shares_fake_z(wall, walker))
				walker.setDir(wall.dir)
				return TRUE
		return FALSE
	var/list/request = walkers[walker]
	if(!request || world.time - request[2] > 2 * world.tick_lag)
		request = list(direction, world.time, FALSE) // a new key press, which counts even if it's let go right away
		walkers[walker] = request
	request[1] = direction
	request[2] = world.time
	return TRUE

/// Has everybody who wants to take a step, just before the vehicle moves. Returns who has to go twice as fast for now.
/datum/realspace_vehicle/proc/walk_riders(push_dir)
	. = list()
	for(var/mob/living/walker AS in walkers.Copy())
		var/list/request = walkers[walker]
		var/client/user = walker.client
		if(QDELETED(walker) || !footprint[walker.loc] || !walker.canmove || walker.buckled || walker.pulledby || (request[3] && world.time - request[2] > 2 * world.tick_lag))
			walkers -= walker
			continue
		if(user?.move_delay > world.time)
			continue
		request[3] = TRUE
		var/direction = request[1]
		var/aside = direction & ~push_dir
		var/turf/beside = get_step(walker, aside)
		if(aside && footprint[beside] && walker.Move(beside, aside))
			user?.move_delay = world.time + walker.cached_multiplicative_slowdown
			continue
		if(!(direction & push_dir) || lane_change || !can_walk_to(walker, push_dir))
			continue
		user?.move_delay = world.time + walker.cached_multiplicative_slowdown
		.[walker] = TRUE
		if(walker.pulling)
			.[walker.pulling] = TRUE
		addtimer(CALLBACK(src, PROC_REF(finish_walk), walker, push_dir), get_first_half() * world.tick_lag)

/// The second half of a step towards the front
/datum/realspace_vehicle/proc/finish_walk(mob/living/walker, direction)
	if(QDELETED(walker) || !footprint[walker.loc] || walker.buckled || !walker.canmove || !can_walk_to(walker, direction))
		return
	walker.Move(get_step(walker, direction), direction, ICON_SIZE_ALL / max(get_step_ticks() - get_first_half(), 1) * GLOB.glide_size_multiplier)

/datum/realspace_vehicle/proc/can_walk_to(mob/living/walker, direction)
	var/turf/target = get_step(walker, direction)
	if(!footprint[target])
		return FALSE
	for(var/atom/movable/thing AS in target)
		if(thing.density && thing != walker && shares_fake_z(thing, walker) && !(thing.atom_flags & ON_BORDER))
			return FALSE
	for(var/obj/structure/realspace/wall/wall in walker.loc.contents + target.contents)
		if(wall.density && wall.dir == (wall.loc == target ? REVERSE_DIR(direction) : direction) && shares_fake_z(wall, walker))
			return FALSE
	return TRUE

/// How many ticks it takes the vehicle to move one tile
/datum/realspace_vehicle/proc/get_step_ticks()
	return max(round(step_delays[clamp(speed, 1, length(step_delays))] / world.tick_lag, 1), 1)

/datum/realspace_vehicle/proc/get_first_half()
	return max(round(get_step_ticks() / 2), 1)
