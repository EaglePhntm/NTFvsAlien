/mob/living/carbon/xenomorph/Destroy()
	var/mob/living/carbon/human/user = eaten_mob
	if(istype(user))
		user.handle_unhaul()
	. = ..()

/mob/living/carbon/xenomorph/Paralyze(amount, updating, ignore_canstun)
	. = ..()
	var/mob/living/carbon/human/user = eaten_mob
	if(istype(user))
		user.handle_unhaul()

/mob/living/carbon/xenomorph/Knockdown(amount, ignore_canstun)
	. = ..()
	var/mob/living/carbon/human/user = eaten_mob
	if(istype(user))
		user.handle_unhaul()

/mob/living/carbon/xenomorph/knockback(source, distance, speed, dir, knockback_force)
	. = ..()
	var/mob/living/carbon/human/user = eaten_mob
	if(istype(user))
		user.handle_unhaul()

/mob/living/carbon/xenomorph/death(gibbing, deathmessage, silent)
	var/mob/living/carbon/human/user = eaten_mob
	if(istype(user))
		user.handle_unhaul()
	eject_victim()
	if(GetComponent(/datum/component/ai_controller) && xeno_caste.tier != XENO_TIER_MINION)
		gibbing = TRUE
		remove_component(/datum/component/ai_controller) //incase, cleanup.
	. = ..()

/mob/living/carbon/xenomorph/on_crit()
	var/mob/living/carbon/human/user = eaten_mob
	if(istype(user))
		user.handle_unhaul()
	. = ..()

/mob/living/carbon/human/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if(HAS_TRAIT(src, TRAIT_HAULED))
		to_chat(xeno_attacker, span_warning("[src] is being hauled, we cannot do anything to them."))
		return
	. = ..()

#define XENO_GRAB_DISALLOWMENT_LIST list(/obj/item/explosive, /obj/item/weapon, /obj/item/clothing, /obj/item/storage, /obj/item/tool)

/obj/item/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if(!(SSticker.mode.round_type_flags & MODE_XENO_GRAB_DEAD_ALLOWED)) //imma just use dead grab cause its usually gonna be hand to hand with this
		if(is_type_in_list(src, XENO_GRAB_DISALLOWMENT_LIST))
			to_chat(xeno_attacker, span_xenonotice("<i>(War mode)</i> We have no reason to grab that."))
			return FALSE
	. = ..()

/mob/living/carbon/xenomorph/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if(xeno_attacker == src)
		for(var/mob/living/under_me in loc)
			if(issamexenohive(under_me))
				continue
			UnarmedAttack(under_me)
			break
	. = ..()

/mob/living/carbon/xenomorph/larva/Life(seconds_per_tick, times_fired)
	. = ..()
	if(afk_status != MOB_AGHOSTED && afk_status != MOB_CONNECTED)
		if(loc_weeds_type)
			burrow()
		/* todo figure out how to make it path
		else
			var/obj/structure/xeno/silo/picked_silo
			for(var/obj/structure/xeno/silo/silo in GLOB.xeno_resin_silos_by_hive[hivenumber])
				if(silo.z != z)
					continue
				picked_silo = silo
				break
			walk_to(src, picked_silo, 0, xeno_caste.speed)
		*/
