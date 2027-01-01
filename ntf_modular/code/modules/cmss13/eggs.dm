// Eggs that can be carried and planted, and Carriers that store them.
// Ported from CM-SS13's egg_item.dm and castes/Carrier.dm (AGPL v3).

#define EGG_PLANT_COST 30
#define EGG_PLANT_TIME (3.5 SECONDS)
#define EGG_PLANT_TIME_DRONE (2.5 SECONDS)
#define EGG_PLANT_TIME_CARRIER (1 SECONDS)
#define EGG_PLANT_TIME_HUMAN (5 SECONDS)
/// Chance for each stored egg to survive the death of its Carrier
#define EGG_DROP_CHANCE 75

/obj/item/xeno_egg
	name = "egg"
	desc = "Some sort of egg."
	icon = 'ntf_modular/icons/cmss13/eggs.dmi'
	icon_state = "egg_item"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/cmss13/egg_lefthand.dmi',
		slot_r_hand_str = 'ntf_modular/icons/cmss13/egg_righthand.dmi',
	)
	worn_icon_state = "xeno_egg"
	w_class = WEIGHT_CLASS_GIGANTIC
	item_flags = NOBLUDGEON
	throw_range = 1
	layer = MOB_LAYER
	var/hivenumber = XENO_HIVE_NORMAL

/obj/item/xeno_egg/Initialize(mapload, _hivenumber)
	. = ..()
	if(_hivenumber)
		hivenumber = _hivenumber
	pixel_x = rand(-3, 3)
	pixel_y = rand(-3, 3)
	var/datum/hive_status/hive = GLOB.hive_datums[hivenumber]
	if(hive?.color)
		color = hive.color
	if(hive?.prefix)
		name = "[hive.prefix][name]"

/obj/item/xeno_egg/get_xeno_hivenumber()
	return hivenumber

/obj/item/xeno_egg/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("It has to be planted on our weeds to grow. An egg morpher can take the child inside.")

/obj/item/xeno_egg/fire_act(burn_level)
	visible_message(span_warning("[src] shrivels up in the fire!"))
	qdel(src)

/obj/item/xeno_egg/ex_act(severity)
	qdel(src)

/obj/item/xeno_egg/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if((xeno_attacker.status_flags & INCORPOREAL) || xeno_attacker.handcuffed)
		return FALSE
	if(!issamexenohive(xeno_attacker))
		xeno_attacker.do_attack_animation(src, ATTACK_EFFECT_SMASH)
		xeno_attacker.visible_message(span_xenowarning("[xeno_attacker] crushes [src]!"), span_xenowarning("We crush [src]."))
		playsound(src, 'sound/effects/alien/egg_burst.ogg', 30)
		qdel(src)
		return TRUE
	switch(xeno_attacker.xeno_caste.can_hold_eggs)
		if(CAN_HOLD_ONE_HAND)
			attack_hand(xeno_attacker)
		if(CAN_HOLD_TWO_HANDS)
			if(xeno_attacker.r_hand || xeno_attacker.l_hand)
				xeno_attacker.balloon_alert(xeno_attacker, "need both hands!")
				return FALSE
			attack_hand(xeno_attacker)
		else
			xeno_attacker.balloon_alert(xeno_attacker, "we can't carry eggs")
	return FALSE

/obj/item/xeno_egg/attack_self(mob/user)
	. = ..()
	if(isxenocarrier(user))
		var/mob/living/carbon/xenomorph/carrier/carrier = user
		carrier.store_egg(src)
	else if(isliving(user))
		plant(user, get_turf(user))

/obj/item/xeno_egg/afterattack(atom/target, mob/user, has_proximity, click_parameters)
	. = ..()
	if(!isliving(user) || istype(target, /obj/item/xeno_egg) || istype(target, /obj/structure/xeno/cm/egg_morpher))
		return
	var/turf/target_turf = get_turf(target)
	if(!target_turf)
		return
	if(!has_proximity)
		if(!isxeno(user))
			return
		var/mob/living/carbon/xenomorph/planter = user
		if(target_turf.z != planter.z || get_dist(planter, target_turf) > planter.get_egg_planting_range() || !line_of_sight(planter, target_turf))
			return
	plant(user, target_turf)

/// How far from themselves this xeno can plant eggs
/mob/living/carbon/xenomorph/proc/get_egg_planting_range()
	return 1

/// Whether the egg can go here. Only our own hive can plant it, which includes humans who joined it.
/obj/item/xeno_egg/proc/can_plant(mob/living/planter, turf/target_turf, silent = FALSE)
	if(!issamexenohive(planter))
		return FALSE
	var/obj/alien/weeds/weeds = locate() in target_turf
	if(!weeds || QDESTROYING(weeds) || weeds.hivenumber != hivenumber)
		if(!silent)
			planter.balloon_alert(planter, "needs our weeds!")
		return FALSE
	if(isxeno(planter))
		var/mob/living/carbon/xenomorph/xeno_planter = planter
		if(xeno_planter.plasma_stored < EGG_PLANT_COST)
			if(!silent)
				planter.balloon_alert(planter, "need [EGG_PLANT_COST - xeno_planter.plasma_stored] more plasma")
			return FALSE
	return target_turf.check_alien_construction(planter, silent, /obj/alien/egg/hugger)

/obj/item/xeno_egg/proc/plant(mob/living/planter, turf/target_turf)
	if(planter.do_actions || !can_plant(planter, target_turf))
		return FALSE
	var/plant_time = EGG_PLANT_TIME
	if(!isxeno(planter))
		plant_time = EGG_PLANT_TIME_HUMAN
	else if(isxenocarrier(planter))
		plant_time = EGG_PLANT_TIME_CARRIER
	else if(istype(planter, /mob/living/carbon/xenomorph/drone))
		plant_time = EGG_PLANT_TIME_DRONE
	planter.visible_message(span_xenonotice("[planter] starts planting [src]."), span_xenonotice("We start planting [src]."), null, 5)
	if(!do_after(planter, plant_time, NONE, target_turf, BUSY_ICON_BUILD) || QDELETED(src) || !can_plant(planter, target_turf))
		return FALSE
	var/obj/alien/egg/hugger/new_egg = new(target_turf, hivenumber)
	if(isxeno(planter))
		var/mob/living/carbon/xenomorph/xeno_planter = planter
		xeno_planter.use_plasma(EGG_PLANT_COST)
		xeno_planter.on_egg_planted(new_egg)
	playsound(target_turf, 'sound/effects/splat.ogg', 15, 1, SHORT_SOUND_RANGE)
	planter.record_traps_created()
	qdel(src)
	return TRUE

/// Lets mutations change the egg we just planted
/mob/living/carbon/xenomorph/proc/on_egg_planted(obj/alien/egg/hugger/new_egg)
	return

// ***************************************
// *********** Carriers
// ***************************************
/mob/living/carbon/xenomorph/carrier
	/// How many eggs we carry on our back
	var/eggs = 0
	var/eggs_max = 8
	/// Shows the eggs on our back
	var/mutable_appearance/egg_overlay

/mob/living/carbon/xenomorph/carrier/get_status_tab_items()
	. = ..()
	if(is_cm_hive_allowed())
		. += "Stored Eggs: [eggs] / [eggs_max]"

/mob/living/carbon/xenomorph/carrier/update_icons(state_change = TRUE)
	. = ..()
	if(egg_overlay)
		overlays -= egg_overlay
		egg_overlay = null
	if(!eggs)
		return
	var/sac_state = "eggsac_[eggs > 8 ? 3 : (eggs > 4 ? 2 : 1)]"
	if(stat == DEAD)
		sac_state += " Knocked Down"
	else if(lying_angle)
		sac_state += (resting || IsSleeping()) && !IsParalyzed() && !IsUnconscious() && health > 0 ? " Sleeping" : " Knocked Down"
	egg_overlay = mutable_appearance('ntf_modular/icons/cmss13/eggsac.dmi', sac_state)
	overlays += egg_overlay

/mob/living/carbon/xenomorph/carrier/proc/set_eggs(new_amount)
	eggs = clamp(new_amount, 0, eggs_max)
	update_icons()

/// Puts an egg on our back. Returns TRUE if it fit.
/mob/living/carbon/xenomorph/carrier/proc/store_egg(obj/item/xeno_egg/egg)
	if(!issamexenohive(egg))
		balloon_alert(src, "that egg is tainted!")
		return FALSE
	if(eggs >= eggs_max)
		balloon_alert(src, "no room for more eggs!")
		return FALSE
	if(egg.loc == src)
		temporarilyRemoveItemFromInventory(egg)
	qdel(egg)
	set_eggs(eggs + 1)
	to_chat(src, span_xenonotice("We store the egg for safekeeping. Now sheltering: [eggs] / [eggs_max]."))
	return TRUE

/mob/living/carbon/xenomorph/carrier/on_death()
	. = ..()
	if(!eggs)
		return
	var/dropped = FALSE
	var/turf/drop_turf = get_turf(src)
	for(var/i in 1 to eggs)
		if(drop_turf && prob(EGG_DROP_CHANCE))
			new /obj/item/xeno_egg(drop_turf, hivenumber)
			dropped = TRUE
	set_eggs(0)
	if(dropped)
		xeno_message("[src] has dropped some precious eggs!", "xenoannounce", 3, hivenumber)

/datum/xeno_caste/carrier/New()
	. = ..()
	actions += /datum/action/ability/activable/xeno/use_egg

/datum/action/ability/activable/xeno/use_egg
	name = "Use Egg"
	action_icon = 'ntf_modular/icons/cmss13/eggs.dmi'
	action_icon_state = "retrieve_egg"
	desc = "Take an egg from our back, or plant the one we hold. Use it on eggs on the ground to store them, or on an egg morpher to fill it."
	target_flags = ABILITY_TURF_TARGET
	keybind_flags = ABILITY_KEYBIND_USE_ABILITY
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_USE_EGG,
	)

/datum/action/ability/activable/xeno/use_egg/use_ability(atom/target)
	var/mob/living/carbon/xenomorph/carrier/carrier = owner
	if(istype(target, /obj/structure/xeno/cm/egg_morpher) && carrier.Adjacent(target))
		fill_morpher(carrier, target)
		return
	if(istype(target, /obj/item/xeno_egg) && isturf(target.loc) && carrier.Adjacent(target))
		for(var/obj/item/xeno_egg/egg in target.loc)
			if(!carrier.store_egg(egg))
				break
		return
	var/obj/item/held_item = carrier.get_active_held_item()
	if(istype(held_item, /obj/item/xeno_egg))
		held_item.afterattack(target, carrier, carrier.Adjacent(target))
		return
	if(held_item)
		carrier.balloon_alert(carrier, "need an empty hand!")
		return
	if(!carrier.eggs)
		carrier.balloon_alert(carrier, "no eggs!")
		return
	var/obj/item/xeno_egg/new_egg = new(get_turf(carrier), carrier.get_xeno_hivenumber())
	if(!carrier.put_in_active_hand(new_egg))
		qdel(new_egg)
		return
	carrier.set_eggs(carrier.eggs - 1)
	to_chat(carrier, span_xenonotice("We take one of the eggs from our back. Now sheltering: [carrier.eggs] / [carrier.eggs_max]."))

/datum/action/ability/activable/xeno/use_egg/proc/fill_morpher(mob/living/carbon/xenomorph/carrier/carrier, obj/structure/xeno/cm/egg_morpher/morpher)
	if(!carrier.eggs)
		carrier.balloon_alert(carrier, "no eggs!")
		return
	while(carrier.eggs && do_after(carrier, 1 SECONDS, NONE, morpher, BUSY_ICON_BUILD))
		if(!carrier.eggs || !morpher.store_egg(carrier))
			return
		carrier.set_eggs(carrier.eggs - 1)

#undef EGG_PLANT_COST
#undef EGG_PLANT_TIME
#undef EGG_PLANT_TIME_DRONE
#undef EGG_PLANT_TIME_CARRIER
#undef EGG_PLANT_TIME_HUMAN
#undef EGG_DROP_CHANCE
