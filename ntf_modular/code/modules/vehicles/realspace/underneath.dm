/*
 * Things the vehicle drives over stay where they are and go underneath it: they're hidden, and aren't carried along or
 * reachable from the cabin. They come out again once the vehicle has moved off them.
 */

/// Drives onto something
/datum/realspace_vehicle/proc/roll_over(atom/movable/thing)
	if(istype(thing, /obj/item/explosive/mine))
		var/obj/item/explosive/mine/mine = thing
		if(mine.armed && !mine.triggered && !is_friendly_mine(mine))
			INVOKE_ASYNC(mine, TYPE_PROC_REF(/obj/item/explosive/mine, trigger_explosion))
			return
	else if(istype(thing, /obj/item/clothing/mask/facehugger))
		var/obj/item/clothing/mask/facehugger/hugger = thing
		if(hugger.stat != DEAD)
			hugger.kill_hugger()
	else if(istype(thing, /obj/alien/egg) || istype(thing, /obj/structure/xeno/trap))
		var/obj/crushed = thing
		crushed.take_damage(get_ram_damage(1), BRUTE, MELEE, FALSE, null, 0, get_driver())
	if(!QDELETED(thing) && footprint[thing.loc])
		cover(thing)

/datum/realspace_vehicle/proc/is_friendly_mine(obj/item/explosive/mine/mine)
	var/mob/living/driver = get_driver()
	if(!driver)
		return FALSE
	return mine.faction ? factions_are_allied(mine.faction, driver.faction) : (driver.get_iff_signal() & mine.iff_signal)

/// Puts something underneath
/datum/realspace_vehicle/proc/cover(atom/movable/thing)
	if(!isnull(underneath[thing]))
		return
	if(thing in riders)
		remove_rider(thing)
	reveal(thing)
	underneath[thing] = thing.invisibility
	RegisterSignal(thing, COMSIG_MOVABLE_MOVED, PROC_REF(on_covered_moved))
	RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(uncover))
	if(thing.layer > REALSPACE_FLOOR_LAYER)
		thing.invisibility = INVISIBILITY_MAXIMUM
	if(!isliving(thing))
		return
	var/mob/living/victim = thing
	victim.stop_pulling()
	victim.pulledby?.stop_pulling()
	ADD_TRAIT(victim, TRAIT_FLOORED, REALSPACE_UNDER_TRAIT)
	ADD_TRAIT(victim, TRAIT_IMMOBILE, REALSPACE_UNDER_TRAIT)
	ADD_TRAIT(victim, TRAIT_HANDS_BLOCKED, REALSPACE_UNDER_TRAIT)
	RegisterSignal(victim, COMSIG_LIVING_DO_RESIST, PROC_REF(on_covered_resist))

/// Lets something back out from underneath
/datum/realspace_vehicle/proc/uncover(atom/movable/thing)
	SIGNAL_HANDLER
	if(isnull(underneath[thing]))
		return
	if(thing.invisibility == INVISIBILITY_MAXIMUM)
		thing.invisibility = underneath[thing]
	underneath -= thing
	UnregisterSignal(thing, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	if(isliving(thing))
		UnregisterSignal(thing, COMSIG_LIVING_DO_RESIST)
		REMOVE_TRAIT(thing, TRAIT_FLOORED, REALSPACE_UNDER_TRAIT)
		REMOVE_TRAIT(thing, TRAIT_IMMOBILE, REALSPACE_UNDER_TRAIT)
		REMOVE_TRAIT(thing, TRAIT_HANDS_BLOCKED, REALSPACE_UNDER_TRAIT)

/datum/realspace_vehicle/proc/on_covered_moved(atom/movable/source)
	SIGNAL_HANDLER
	// If this is a shuttle moving the vehicle may still be on its way, so look again when that's done
	addtimer(CALLBACK(src, PROC_REF(check_covered), source), 1, TIMER_UNIQUE)

/datum/realspace_vehicle/proc/check_covered(atom/movable/thing)
	if(!footprint[thing.loc])
		uncover(thing)

/// Hurts everybody the vehicle is driving over. They take it again for every tile it covers on top of them.
/datum/realspace_vehicle/proc/crush_underneath(impact)
	if(!length(underneath))
		return
	var/mob/living/driver = get_driver()
	for(var/mob/living/victim in underneath.Copy())
		if(victim.stat == DEAD)
			continue
		var/damage = 15 + 5 * impact
		if(victim.mob_size <= MOB_SIZE_SMALL)
			damage *= 4
		to_chat(victim, span_userdanger("\The [name] rolls over you!"))
		play_hull_noise(victim, 'sound/effects/bang.ogg', 30)
		if(driver)
			log_combat(driver, victim, "ran over", src)
		victim.apply_damage(damage, BRUTE, BODY_ZONE_CHEST, MELEE, updating_health = TRUE, attacker = driver)

/// Something under us has become solid, such as a closing shutter. It has to be broken before we can move.
/datum/realspace_vehicle/proc/clear_intrusions()
	. = TRUE
	for(var/obj/intruder in underneath.Copy())
		if(!intruder.density)
			continue
		intruder.invisibility = underneath[intruder]
		crash_sound(intruder)
		intruder.take_damage(get_ram_damage(length(ram_damages)), BRUTE, MELEE, FALSE, null, 0, get_driver())
		if(!QDELETED(intruder) && intruder.density)
			. = FALSE

/datum/realspace_vehicle/proc/on_covered_resist(mob/living/source)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(crawl_out), source)

/// Somebody underneath tries to get out on their own
/datum/realspace_vehicle/proc/crawl_out(mob/living/victim)
	if(speed || victim.do_actions)
		return
	to_chat(victim, span_notice("You start crawling out from under \the [name]..."))
	if(!do_after(victim, 3 SECONDS, FALSE, victim, BUSY_ICON_GENERIC) || QDELETED(src) || speed || isnull(underneath[victim]))
		return
	var/turf/exit = get_exit_turf(victim.loc)
	if(!exit)
		to_chat(victim, span_warning("There is no way out!"))
		return
	victim.forceMove(exit)
	uncover(victim)

/// Closest free turf next to the vehicle
/datum/realspace_vehicle/proc/get_exit_turf(turf/start)
	var/best_distance = INFINITY
	for(var/turf/spot AS in footprint)
		for(var/direction in GLOB.cardinals)
			var/turf/candidate = get_step(spot, direction)
			if(!candidate || footprint[candidate] || get_obstruction(candidate))
				continue
			var/distance = get_dist_euclidian(start, candidate)
			if(distance < best_distance)
				best_distance = distance
				. = candidate

/// Somebody outside reaches under the vehicle and drags out a person, or failing that a thing
/datum/realspace_vehicle/proc/pull_out(mob/living/user)
	if(footprint[user.loc] || !isturf(user.loc) || user.do_actions)
		return
	if(speed)
		user.balloon_alert(user, "it's moving!")
		return
	var/atom/movable/found
	for(var/atom/movable/thing AS in underneath)
		if(thing.anchored || get_dist(user, thing) > 1)
			continue
		if(isliving(thing))
			found = thing
			break
		found ||= thing
	if(!found)
		user.balloon_alert(user, "nothing underneath")
		return
	user.visible_message(span_notice("[user] reaches under \the [name]."), span_notice("You start pulling [found] out from under \the [name]."))
	if(!do_after(user, 2 SECONDS, TRUE, user, BUSY_ICON_GENERIC) || QDELETED(src) || speed || isnull(underneath[found]))
		return
	found.forceMove(user.loc)
	uncover(found)
