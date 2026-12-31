/**
 * What drives the wildlife: the creature AI of CEV-Eris, on a movement loop of our own.
 * Original: superior_animal.dm, ai.dm and life.dm in code/modules/mob/living/carbon/superior_animal/ (AGPL v3).
 * From Eris: they wake up once anyone comes near, go for whoever is closest, keep after someone they can't see as long as
 * they're near, go for exosuits, and call their own kind.
 * Eris leaves the walking to BYOND's walk_to(). Here every step is its own, so they get around things, follow around corners
 * and bite the moment they catch up instead of on their next thought.
 */
/// How close somebody has to come to wake them, seen or not. Slightly more than they can see.
#define WILDLIFE_WAKE_RANGE 10
/// Time between two bites, the same as in Eris
#define WILDLIFE_BITE_DELAY (2 SECONDS)
/// How long they keep going for someone who got out of sight and out of reach
#define WILDLIFE_MEMORY (5 SECONDS)
/// Turns Eris's walking delays into ours: its average creature, at 4, keeps up with somebody of ours who runs without armor
#define WILDLIFE_PACE ((MOB_RUN_MOVE_MOD) / 4)
/// How long they try to get to something they aren't hunting
#define WILDLIFE_ERRAND_TIME (10 SECONDS)

/// Wakes the wildlife near players. The idle NPC pool looks too rarely for that, and doesn't look at all where nobody was.
SUBSYSTEM_DEF(wildlife)
	name = "Wildlife"
	wait = 1 SECONDS
	flags = SS_NO_INIT
	priority = FIRE_PRIORITY_NPC
	runlevels = RUNLEVEL_GAME|RUNLEVEL_POSTGAME
	var/list/currentrun = list()

/datum/controller/subsystem/wildlife/stat_entry(msg)
	msg = "Creatures:[length(GLOB.eris_wildlife)]"
	return ..()

/datum/controller/subsystem/wildlife/fire(resumed = FALSE)
	if(!resumed)
		currentrun = GLOB.eris_wildlife.Copy()
	while(length(currentrun))
		var/mob/living/simple_animal/hostile/eris/creature = currentrun[length(currentrun)]
		currentrun.len--
		if(!QDELETED(creature) && creature.should_wake())
			creature.toggle_ai(AI_ON)
			creature.handle_automated_action()
		if(MC_TICK_CHECK)
			return

/mob/living/simple_animal/hostile/eris
	/// Where it's walking, and how close it wants to get
	var/datum/weakref/heading_for
	var/heading_distance = 1
	/// Time each step takes
	var/step_delay = 3
	var/step_timer
	COOLDOWN_DECLARE(next_step)
	COOLDOWN_DECLARE(bite_cooldown)
	/// Runs while it stays where it is, for whatever reason
	COOLDOWN_DECLARE(standing_still)
	/// Runs while it remembers a target it can't see, or trusts another's word on where they are
	COOLDOWN_DECLARE(told_of_target)
	/// Runs until it gives up on getting to something it isn't hunting
	COOLDOWN_DECLARE(errand)

// ***************************************
// *********** Noticing people
// ***************************************
/// Whether it sleeps and there's a player near enough to change that
/mob/living/simple_animal/hostile/eris/proc/should_wake()
	if(AIStatus == AI_ON || AIStatus == AI_OFF || stat == DEAD || client || !isturf(loc))
		return FALSE
	for(var/mob/living/visitor AS in SSmobs.clients_by_zlevel[z])
		if(visitor.stat != DEAD && visitor.faction != faction && get_dist(src, visitor) <= WILDLIFE_WAKE_RANGE)
			return TRUE
	return FALSE

/mob/living/simple_animal/hostile/eris/ListTargets()
	. = list()
	for(var/mob/living/someone in hearers(vision_range, targets_from))
		if(someone != src)
			. += someone
	for(var/obj/vehicle/sealed/mecha/exosuit AS in GLOB.mechas_list)
		if(exosuit.z == z && length(exosuit.occupants) && line_of_sight(src, exosuit, vision_range))
			. += exosuit

// An exosuit is as good as whoever sits in it
/mob/living/simple_animal/hostile/eris/CanAttack(atom/the_target)
	if(ismecha(the_target))
		var/obj/vehicle/sealed/mecha/exosuit = the_target
		for(var/mob/living/pilot in exosuit.occupants)
			if(..(pilot))
				return TRUE
		return FALSE
	if(isliving(the_target))
		var/mob/living/someone = the_target
		if(someone.status_flags & INCORPOREAL)
			return FALSE
	return ..()

// Whoever is closest, give or take a tile
/mob/living/simple_animal/hostile/eris/PickTarget(list/options)
	var/shortest = INFINITY
	for(var/atom/option AS in options)
		shortest = min(shortest, get_dist(src, option))
	var/list/closest = list()
	for(var/atom/option AS in options)
		if(get_dist(src, option) <= shortest + 1)
			closest += option
	return length(closest) ? pick(closest) : null

/mob/living/simple_animal/hostile/eris/GiveTarget(new_target)
	// Looking around without seeing anyone doesn't make it forget who it's after
	if(!new_target && target && !COOLDOWN_FINISHED(src, told_of_target) && CanAttack(target))
		return
	. = ..()
	if(!target)
		return
	COOLDOWN_START(src, told_of_target, WILDLIFE_MEMORY)
	if(AIStatus == AI_ON)
		approach_target(TRUE)

/// Takes a target from another of its kind. Told where to go, it keeps going for a while without seeing them itself.
/mob/living/simple_animal/hostile/eris/proc/receive_target(atom/enemy)
	if(target || stat == DEAD || client || AIStatus == AI_OFF || !isturf(loc) || !CanAttack(enemy))
		return FALSE
	toggle_ai(AI_ON)
	GiveTarget(enemy)
	return TRUE

/// Called after losing health to anything, while still alive. Wakes it up and has it look for whoever did that.
/mob/living/simple_animal/hostile/eris/proc/on_hurt(amount)
	if(ckey || AIStatus == AI_OFF)
		return
	if(AIStatus != AI_ON)
		toggle_ai(AI_ON)
		FindTarget()
	else if(!target || prob(40)) // Sometimes it goes for someone closer
		FindTarget()

// ***************************************
// *********** Going after them
// ***************************************
/mob/living/simple_animal/hostile/eris/MoveToTarget(list/possible_targets)
	if(!target)
		return FALSE // It may still be on its way to something else
	var/turf/target_turf = get_turf(target)
	if(QDELETED(target) || target_turf?.z != z || !CanAttack(target))
		LoseTarget()
		return FALSE
	stop_automated_movement = TRUE
	var/in_sight = (target in possible_targets)
	if(in_sight)
		COOLDOWN_START(src, told_of_target, WILDLIFE_MEMORY)
	else if(get_dist(src, target) > vision_range && COOLDOWN_FINISHED(src, told_of_target))
		LoseTarget()
		return FALSE
	if(!isturf(target.loc))
		if(FindHidden())
			return TRUE
		LoseTarget()
		return FALSE
	if(in_sight && ranged && ranged_cooldown <= world.time && !Adjacent(target) && can_shoot_down(target))
		OpenFire(target)
		if(QDELETED(src) || stat == DEAD || !target)
			return FALSE
	approach_target(in_sight)
	if(Adjacent(target))
		MeleeAction()
	return TRUE

/// Goes up to its target, or as close as it likes to be when it shoots
/mob/living/simple_animal/hostile/eris/proc/approach_target(in_sight)
	Goto(target, move_to_delay, (in_sight && ranged && can_shoot_down(target)) ? minimum_distance : 1)

/// Whether what we shoot hurts this one. Toxins don't do a thing to xenos.
/mob/living/simple_animal/hostile/eris/proc/can_shoot_down(atom/enemy)
	if(!ammotype || !isxeno(enemy))
		return TRUE
	var/datum/ammo/shot_type = ammotype
	return !(shot_type::damage_type in list(TOX, CLONE, OXY))

/mob/living/simple_animal/hostile/eris/MeleeAction(patience = TRUE)
	if(!COOLDOWN_FINISHED(src, bite_cooldown) || incapacitated())
		return
	COOLDOWN_START(src, bite_cooldown, WILDLIFE_BITE_DELAY)
	face_atom(target)
	if(patience)
		GainPatience()
	AttackingTarget()

/mob/living/simple_animal/hostile/eris/LoseTarget()
	. = ..()
	stop_walking()

// ***************************************
// *********** Walking
// ***************************************
/mob/living/simple_animal/hostile/eris/Goto(atom/destination, delay, minimum_distance)
	if(QDELETED(destination) || stat == DEAD || client)
		return
	if(target && destination != target && destination != target.loc)
		return // It has better things to do
	approaching_target = (destination == target)
	var/datum/weakref/new_heading = WEAKREF(destination)
	if(new_heading != heading_for)
		COOLDOWN_START(src, errand, WILDLIFE_ERRAND_TIME)
	heading_for = new_heading
	heading_distance = minimum_distance
	step_delay = delay * WILDLIFE_PACE
	if(!step_timer)
		step_timer = addtimer(CALLBACK(src, PROC_REF(keep_walking)), max(COOLDOWN_TIMELEFT(src, next_step), world.tick_lag), TIMER_STOPPABLE, SSpathfinder)

/// Stays where it is, and forgets where it was going
/mob/living/simple_animal/hostile/eris/proc/stop_walking()
	heading_for = null
	if(step_timer)
		deltimer(step_timer, SSpathfinder)
		step_timer = null

/// Takes a step, bites if that's close enough, and goes on with the next
/mob/living/simple_animal/hostile/eris/proc/keep_walking()
	step_timer = null
	var/atom/destination = heading_for?.resolve()
	var/turf/goal = get_turf(destination)
	if(!goal || goal.z != z || stat == DEAD || client || AIStatus == AI_OFF || !isturf(loc))
		stop_walking()
		return
	var/hunting = (destination == target)
	if(!hunting && (get_dist(src, goal) <= heading_distance || COOLDOWN_FINISHED(src, errand)))
		stop_walking()
		return
	var/delay = step_delay
	if(canmove && !anchored && COOLDOWN_FINISHED(src, standing_still))
		var/turf/next = find_next_step(goal, hunting)
		if(next)
			var/direction = get_dir(src, next)
			if(ISDIAGONALDIR(direction))
				delay *= DIAG_MOVEMENT_ADDED_DELAY_MULTIPLIER // It takes everyone longer
			Move(next, direction, DELAY_TO_GLIDE_SIZE(delay))
	if(QDELETED(src) || stat == DEAD)
		return
	if(hunting && target && isturf(target.loc) && Adjacent(target))
		MeleeAction()
		if(QDELETED(src) || stat == DEAD || !heading_for)
			return
	COOLDOWN_START(src, next_step, delay)
	if(!step_timer)
		step_timer = addtimer(CALLBACK(src, PROC_REF(keep_walking)), delay, TIMER_STOPPABLE, SSpathfinder)

/// Returns where to put its feet next, or null if it's fine where it is
/mob/living/simple_animal/hostile/eris/proc/find_next_step(turf/destination, hunting)
	var/distance = get_dist(src, destination)
	if(hunting && ranged && !isnull(retreat_distance) && distance <= retreat_distance && can_shoot_down(target))
		return get_step_away(src, destination, retreat_distance + 1)
	if(distance > heading_distance)
		// Without a way around, it goes straight for them and breaks what it runs into
		return find_way(destination, heading_distance) || get_step_towards(src, destination)
	if(distance == 1 && heading_distance == 1 && !Adjacent(destination)) // Right around a corner
		return find_way(destination, 0)
	return null

/// The next step of a way around things. BYOND takes anything that isn't dense, like a roach, straight through walls.
/mob/living/simple_animal/hostile/eris/proc/find_way(turf/destination, distance)
	var/was_dense = density
	density = TRUE
	. = get_step_to(src, destination, distance)
	density = was_dense

// Wanders with a proper stride instead of jumping from tile to tile
/mob/living/simple_animal/hostile/eris/handle_automated_movement()
	if(heading_for)
		return
	set_glide_size(DELAY_TO_GLIDE_SIZE(0.5 SECONDS))
	return ..()

// ***************************************
// *********** Fighting each other
// ***************************************
// Animals had no answer to another animal's teeth, so they could go at each other forever without a scratch
/mob/living/simple_animal/attack_animal(mob/living/simple_animal/attacker)
	if(!istype(attacker) || !attacker.melee_damage || (status_flags & GODMODE))
		return ..()
	attacker.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
	if(attacker.attack_sound)
		playsound(loc, attacker.attack_sound, 25, TRUE)
	visible_message(span_danger("[attacker] [attacker.attacktext] [src]!"), null, null, 5)
	apply_damage(attacker.melee_damage, attacker.melee_damage_type, blocked = MELEE, updating_health = TRUE, attacker = attacker)
	return TRUE

#undef WILDLIFE_WAKE_RANGE
#undef WILDLIFE_BITE_DELAY
#undef WILDLIFE_MEMORY
#undef WILDLIFE_PACE
#undef WILDLIFE_ERRAND_TIME
