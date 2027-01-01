// Xenos can get up to the level above by themselves. Some castes leap, and the rest climb walls.

/// How far ahead of them a leaping xeno can land
#define LEAP_REACH 3
/// How long it takes to crouch for a leap, and how long they're down after landing
#define LEAP_WINDUP (1 SECONDS)
#define LEAP_KNOCKDOWN (1 SECONDS)
#define WALL_CLIMB_TIME (5 SECONDS)

/// Castes that leap
/proc/get_leaping_castes()
	var/static/list/castes = typecacheof(list(
		/datum/xeno_caste/drone,
		/datum/xeno_caste/sentinel,
		/datum/xeno_caste/carrier,
		/datum/xeno_caste/wraith,
		/datum/xeno_caste/defiler,
		/datum/xeno_caste/praetorian,
		/datum/xeno_caste/widow,
		/datum/xeno_caste/warlock,
		/datum/xeno_caste/chimera,
		/datum/xeno_caste/king,
		/datum/xeno_caste/dragon,
		/datum/xeno_caste/shrike,
		/datum/xeno_caste/runner,
		/datum/xeno_caste/hunter,
		/datum/xeno_caste/warrior,
		/datum/xeno_caste/ravager,
	))
	return castes

/datum/xeno_caste/New()
	. = ..()
	if(islist(actions) && is_type_in_typecache(src, get_leaping_castes()))
		actions += /datum/action/ability/xeno_action/z_leap

// ***************************************
// *********** Leap Up
// ***************************************
/datum/action/ability/xeno_action/z_leap
	name = "Leap Up"
	action_icon = 'icons/Xeno/actions/runner.dmi'
	action_icon_state = "pounce"
	desc = "Leap to the level above, if there's open air over us and something to land on within three tiles in front of us. We need a moment to get up again after we land."
	ability_cost = 50
	cooldown_duration = 15 SECONDS
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_Z_LEAP,
	)

/datum/action/ability/xeno_action/z_leap/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(!isturf(owner.loc) || owner.buckled || owner.anchored || HAS_TRAIT(owner, TRAIT_IMMOBILE))
		if(!silent)
			owner.balloon_alert(owner, "can't leap now")
		return FALSE

/// Where we would land, or null. Tells us why not.
/datum/action/ability/xeno_action/z_leap/proc/find_landing()
	var/turf/above = GET_TURF_ABOVE(get_turf(owner))
	if(!above)
		owner.balloon_alert(owner, "nothing above")
		return null
	if(!isopenspaceturf(above))
		owner.balloon_alert(owner, "something's in the way above")
		return null
	var/turf/current = above
	for(var/i in 1 to LEAP_REACH)
		var/turf/next = get_step(current, owner.dir)
		if(!next || isspaceturf(next) || is_blocked_turf(next) || LinkBlocked(current, next, PASS_LOW_STRUCTURE))
			break
		if(!isopenspaceturf(next))
			return next
		current = next
	owner.balloon_alert(owner, "nothing to land on there")
	return null

/datum/action/ability/xeno_action/z_leap/action_activate()
	if(!find_landing())
		return fail_activate()
	owner.visible_message(span_xenowarning("\The [owner] crouches and looks up!"), span_xenonotice("We get ready to leap."))
	if(!do_after(owner, LEAP_WINDUP, NONE, null, BUSY_ICON_GENERIC) || QDELETED(src) || !can_use_action())
		return fail_activate()
	var/turf/landing = find_landing()
	if(!landing)
		return fail_activate()
	owner.visible_message(span_xenowarning("\The [owner] leaps up out of sight!"), span_xenonotice("We leap up!"))
	playsound(owner, 'sound/effects/alien/behemoth/roll.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)
	owner.stop_pulling()
	owner.zMove(target = landing, z_move_flags = ZMOVE_CHECK_PULLEDBY)
	xeno_owner.Knockdown(LEAP_KNOCKDOWN, TRUE)
	playsound(landing, 'sound/weapons/thudswoosh.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)
	owner.visible_message(span_xenowarning("\The [owner] lands on all fours!"), span_xenonotice("We land on all fours."))
	succeed_activate()
	add_cooldown()

// ***************************************
// *********** Climbing
// ***************************************
/mob/living/carbon/xenomorph/UnarmedAttack(atom/A, has_proximity, modifiers)
	if(a_intent == INTENT_GRAB && isclosedturf(A) && GET_TURF_ABOVE(get_turf(src)) && can_climb_walls())
		climb_wall(A)
		return
	return ..()

/// Castes that can leap up have no need to climb
/mob/living/carbon/xenomorph/proc/can_climb_walls()
	if(actions_by_path[/datum/action/ability/xeno_action/z_leap] || isclosedturf(loc) || lying_angle || handcuffed)
		return FALSE
	return !(status_flags & INCORPOREAL) && !HAS_TRAIT(src, TRAIT_HANDS_BLOCKED) && !HAS_TRAIT(src, TRAIT_IMMOBILE)

/// Climbs a wall next to us, to stand on top of it
/mob/living/carbon/xenomorph/proc/climb_wall(turf/closed/wall)
	if(do_actions || !find_wall_top(wall))
		return FALSE
	visible_message(span_xenowarning("\The [src] starts to climb [wall]!"), span_xenonotice("We start to climb [wall]."))
	if(!do_after(src, WALL_CLIMB_TIME, NONE, wall, BUSY_ICON_GENERIC) || !can_climb_walls() || !Adjacent(wall))
		return FALSE
	var/turf/top = find_wall_top(wall)
	if(!top)
		return FALSE
	visible_message(span_xenowarning("\The [src] climbs over the top of [wall]."), span_xenonotice("We climb up."))
	stop_pulling()
	zMove(target = top, z_move_flags = ZMOVE_CHECK_PULLEDBY)
	return TRUE

/// What's on top of a wall, if we can get there from here. Tells us why not.
/mob/living/carbon/xenomorph/proc/find_wall_top(turf/closed/wall)
	if(!isclosedturf(wall))
		return null
	var/turf/above = GET_TURF_ABOVE(get_turf(src))
	var/turf/top = GET_TURF_ABOVE(wall)
	if(!above || !top)
		balloon_alert(src, "nothing above")
		return null
	if(!isopenspaceturf(above))
		balloon_alert(src, "something's in the way above")
		return null
	if(isspaceturf(top) || isopenspaceturf(top) || is_blocked_turf(top) || LinkBlocked(above, top, PASS_LOW_STRUCTURE))
		balloon_alert(src, "nothing to climb onto")
		return null
	return top

#undef LEAP_REACH
#undef LEAP_WINDUP
#undef LEAP_KNOCKDOWN
#undef WALL_CLIMB_TIME
