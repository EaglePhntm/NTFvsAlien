// Lets the pilot of a Tadpole, or of anything that lands like one, look at the levels above and below for a place to land.

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship
	var/datum/action/innate/landing_level/up/level_up
	var/datum/action/innate/landing_level/down/level_down

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/Destroy()
	QDEL_NULL(level_up)
	QDEL_NULL(level_down)
	return ..()

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/give_actions(mob/living/user)
	. = ..()
	if(!user || fly_state != SHUTTLE_IN_ATMOSPHERE)
		return
	level_up ||= new
	level_down ||= new
	for(var/datum/action/innate/landing_level/level_action in list(level_up, level_down))
		level_action.target = user
		level_action.give_action(user)
		actions += level_action

/// The level that far above the camera, if it's part of the same map. Null if there's none.
/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/proc/level_beside(direction)
	var/turf/here = get_turf(eyeobj)
	var/turf/there = here && (direction == UP ? GET_TURF_ABOVE(here) : GET_TURF_BELOW(here))
	if(!there || SSmapping.level_has_any_trait(there.z, locked_traits) || is_ground_level(there.z) != is_ground_level(here.z))
		return null
	return there

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/proc/change_level(direction, mob/user)
	var/turf/there = level_beside(direction)
	if(!there)
		to_chat(user, span_warning("There's nothing [direction == UP ? "above" : "below"] this level."))
		return FALSE
	z_lock |= there.z
	var/mob/camera/aiEye/remote/shuttle_docker/eye = eyeobj
	eye.nvg_vision_possible = !!check_hovering_spot(there) // Cannot see in caves.
	eye.setLoc(there)
	user.update_sight()
	to_chat(user, span_notice("You're looking at [SSmapping.get_level(there.z).name]."))
	return TRUE

/datum/action/innate/landing_level
	action_icon = 'icons/mob/screen_ai.dmi'
	var/direction

/datum/action/innate/landing_level/up
	name = "Level Up"
	action_icon_state = "up"
	direction = UP

/datum/action/innate/landing_level/down
	name = "Level Down"
	action_icon_state = "down"
	direction = DOWN

/datum/action/innate/landing_level/Activate()
	var/mob/living/pilot = target
	var/mob/camera/aiEye/remote/eye = isliving(pilot) ? pilot.remote_control : null
	var/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/console = istype(eye) ? eye.origin : null
	if(istype(console))
		console.change_level(direction, pilot)
