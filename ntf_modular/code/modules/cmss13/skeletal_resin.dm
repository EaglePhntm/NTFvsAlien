/**
 * Skeletal resin: old, molted hive walls and doors that nothing can break. For mappers, xenos can't build it.
 * Based on CM-SS13's bone resin, code/game/turfs/walls/wall_types.dm and code/modules/cm_aliens/XenoStructures.dm (AGPL v3).
 */
/turf/closed/wall/indestructible/skeletal_resin
	name = "skeletal resin"
	desc = "A wall made of molted old resin. This place is more alive than you are."
	icon = 'ntf_modular/icons/cmss13/joined_bone_resin.dmi'
	icon_state = "bone_resin-0"
	base_icon_state = "bone_resin"
	walltype = "bone_resin"
	smoothing_flags = SMOOTH_BITMASK
	smoothing_groups = list(SMOOTH_GROUP_XENO_STRUCTURES)
	canSmoothWith = list(SMOOTH_GROUP_XENO_STRUCTURES)

/// Skeletal resin that larvae can dig through, up to two tiles of it
/turf/closed/wall/indestructible/skeletal_resin/burrowable
	/// How long it takes them
	var/burrow_time = 2 SECONDS

/turf/closed/wall/indestructible/skeletal_resin/burrowable/examine(mob/user)
	. = ..()
	if(isxeno(user))
		. += span_xenonotice("A larva could burrow through to the other side.")

/turf/closed/wall/indestructible/skeletal_resin/burrowable/attack_larva(mob/living/carbon/xenomorph/larva/larva)
	var/turf/destination = get_burrow_exit(larva)
	if(!destination)
		return ..()
	balloon_alert(larva, "burrowing...")
	if(!do_after(larva, burrow_time, NONE, src, BUSY_ICON_GENERIC))
		return
	larva.forceMove(destination)

/// The open turf a larva would come out on if it dug straight ahead, or null if there isn't one close enough
/turf/closed/wall/indestructible/skeletal_resin/burrowable/proc/get_burrow_exit(mob/living/carbon/xenomorph/larva/larva)
	var/turf/current = get_turf(larva)
	var/direction = get_dir(current, src)
	for(var/i in 1 to 3)
		current = get_step(current, direction)
		if(isopenturf(current))
			return current
		if(!istype(current, /turf/closed/wall/indestructible/skeletal_resin/burrowable))
			return

/// Only opens for its hive, can't be broken, and closes on any host standing in it
/obj/structure/mineral_door/resin/skeletal
	name = "skeletal resin door"
	desc = "A door made of molted old resin. Nothing you have could break it."
	icon = 'ntf_modular/icons/cmss13/skeletal_door.dmi'
	icon_state = "skeletal-door-0"
	base_icon_state = "skeletal-door"
	resistance_flags = RESIST_ALL
	/// Damage to hosts caught in it
	var/crush_damage = 15

/obj/structure/mineral_door/resin/skeletal/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!issamexenohive(xeno_attacker))
		return ..()
	if(!isturf(xeno_attacker.loc) || xeno_attacker.handcuffed)
		return FALSE
	try_toggle_state(xeno_attacker) // Whatever their intent, as they can't tear it down.
	return TRUE

/obj/structure/mineral_door/resin/skeletal/ex_act(severity)
	return

/obj/structure/mineral_door/resin/skeletal/fire_act(burn_level)
	return

// It stands on its own.
/obj/structure/mineral_door/resin/skeletal/check_resin_support()
	return

/obj/structure/mineral_door/resin/skeletal/do_close()
	if(!open) // We got closed in the meantime.
		return
	var/list/mob/living/carbon/human/caught = list()
	for(var/mob/living/occupant in loc)
		if(occupant.stat == DEAD)
			continue
		if(!ishuman(occupant) || issamexenohive(occupant))
			closetimer = addtimer(CALLBACK(src, PROC_REF(do_close)), close_delay, TIMER_UNIQUE | TIMER_OVERRIDE | TIMER_STOPPABLE)
			return
		caught += occupant
	toggle_state()
	for(var/mob/living/carbon/human/victim AS in caught)
		visible_message(span_danger("[src] crushes [victim]!"))
		victim.apply_damage(crush_damage, BRUTE, blocked = MELEE)
		victim.Knockdown(2 SECONDS)
