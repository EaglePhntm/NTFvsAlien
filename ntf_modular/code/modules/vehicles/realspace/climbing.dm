/*
 * Climbing onto what's in the bays beside the cabin, by walking against that side for a while.
 *
 * Like everything in there, whoever is up there is really still on the same tile, and is only drawn on top of the bay. They
 * can walk along it, and get down by walking away from it.
 */
/datum/realspace_vehicle
	/// People up in a bay = list(side, pixels to the right, pixels up)
	var/list/perched = list()
	/// People who are climbing up right now = which side they're going for
	var/list/climbing = list()

/// Which bay somebody would climb into by walking that way, or 0
/datum/realspace_vehicle/proc/get_climb_side(mob/living/climber, direction)
	var/obj/structure/realspace/frame/floor = footprint[climber.loc]
	if(!floor?.slot)
		return 0
	for(var/side in list(1, -1))
		if(turn(dir, -90 * side) == direction && is_bay_place(floor.slot.forward, floor.slot.right + side))
			return side
	return 0

/// Takes care of a step by somebody who is climbing, or wants to. Returns whether that's all there is to it.
/datum/realspace_vehicle/proc/try_climb_step(mob/living/climber, direction)
	if(!(bay_parts || left_bay_parts) || climber.buckled || !isnull(underneath[climber]))
		return FALSE
	var/side = get_climb_side(climber, direction)
	if(climbing[climber])
		return climbing[climber] == side // anything else interrupts it
	var/list/perch = perched[climber]
	if(!perch)
		if(!side || climber.do_actions || climber.mob_size >= MOB_SIZE_BIG)
			return FALSE
		INVOKE_ASYNC(src, PROC_REF(climb_up), climber, side)
		return TRUE
	if(side == perch[1])
		return TRUE
	if(!side)
		return FALSE
	climb_down(climber)
	return TRUE

/datum/realspace_vehicle/proc/can_go_on_climbing(mob/living/climber, obj/structure/realspace/frame/floor)
	return !QDELETED(src) && climbing[climber] && !QDELETED(floor) && climber.loc == floor.loc && !climber.buckled && !climber.incapacitated()

/datum/realspace_vehicle/proc/climb_up(mob/living/climber, side)
	var/obj/structure/realspace/frame/floor = footprint[climber.loc]
	climbing[climber] = side
	climber.setDir(turn(dir, -90 * side))
	climber.balloon_alert(climber, "climbing up...")
	// The vehicle can move in the meantime, so it's the tile aboard that counts
	var/done = do_after(climber, REALSPACE_BAY_CLIMB_TIME, TRUE, null, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_go_on_climbing), climber, floor), ignore_turf_checks = TRUE)
	var/still_here = done && can_go_on_climbing(climber, floor)
	climbing -= climber
	if(!still_here)
		return
	perched[climber] = list(side, 0, 0)
	RegisterSignal(climber, COMSIG_LIVING_SET_LYING_ANGLE, PROC_REF(on_perched_fall))
	place_perched(climber, 0.3 SECONDS)
	if(hide_interior) // the bay isn't there for anybody outside, even if they can look in
		update_concealment(climber, TRUE)

/// Draws them on top of the bay
/datum/realspace_vehicle/proc/place_perched(mob/living/climber, time = 0)
	var/list/perch = perched[climber]
	var/list/bay_step = get_bay_step(perch[1])
	var/reach = round(get_bay_depth(perch[1]) * 0.75)
	var/right = bay_step[1] * reach
	var/up = min(bay_step[2] * reach + REALSPACE_BAY_CLIMB_HEIGHT, 26) // or their head would be in the ceiling
	animate(climber, pixel_w = climber.pixel_w + right - perch[2], pixel_z = climber.pixel_z + up - perch[3], time = time, flags = ANIMATION_PARALLEL)
	if(climber.client)
		animate(climber.client, pixel_w = right, pixel_z = up, time = time, flags = ANIMATION_END_NOW)
	perch[2] = right
	perch[3] = up
	climber.layer = REALSPACE_BAY_LAYER + 0.05

/datum/realspace_vehicle/proc/climb_down(mob/living/climber)
	climbing -= climber
	var/list/perch = perched[climber]
	if(!perch)
		return
	perched -= climber
	UnregisterSignal(climber, COMSIG_LIVING_SET_LYING_ANGLE)
	if(QDELETED(climber))
		return
	animate(climber, pixel_w = climber.pixel_w - perch[2], pixel_z = climber.pixel_z - perch[3], time = footprint[climber.loc] ? 0.3 SECONDS : 0, flags = ANIMATION_PARALLEL)
	if(climber.client)
		animate(climber.client, pixel_w = 0, pixel_z = 0, time = footprint[climber.loc] ? 0.3 SECONDS : 0, flags = ANIMATION_END_NOW)
	climber.layer = climber.get_fake_z_ground_layer()
	if(hide_interior && footprint[climber.loc])
		update_concealment(climber, is_sealed(climber.loc))

/// They were knocked down, and roll back into the cabin
/datum/realspace_vehicle/proc/on_perched_fall(mob/living/source)
	SIGNAL_HANDLER
	climb_down(source)

/// The bays are drawn somewhere else when the vehicle faces another way
/datum/realspace_vehicle/proc/place_all_perched()
	for(var/mob/living/climber AS in perched)
		place_perched(climber)
