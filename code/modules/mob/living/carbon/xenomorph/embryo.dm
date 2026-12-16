/obj/item/alien_embryo
	name = "alien embryo"
	desc = "All slimy and yucky."
	icon = 'icons/Xeno/castes/larva.dmi'
	icon_state = "Embryo"
	var/grinder_datum = /datum/reagent/consumable/larvajelly //good ol cookin
	var/grinder_amount = 5
	var/mob/living/affected_mob
	///The stage of the bursts, with worsening effects.
	var/stage = 0
	///How developed the embryo is, if it ages up highly enough it has a chance to burst.
	var/counter = 0
	///How long before the larva is kicked out, * SSobj wait
	var/larva_autoburst_countdown = 20
	///How long will the embryo's growth rate be increased
	var/boost_timer = 0
	var/hivenumber = XENO_HIVE_NORMAL
	var/admin = FALSE
	var/target_hole = HOLE_MOUTH
	var/mob/living/carbon/xenomorph/larva/new_xeno = null
	var/psypoint_reward = 0
	var/biomass_reward = 0
	var/hive_target_bonus = FALSE
	var/first_reward_claimed = FALSE


/obj/item/alien_embryo/Initialize(mapload)
	. = ..()
	if(!isliving(loc))
		return
	if(isxeno(loc))
		var/mob/living/carbon/xenomorph/xeno_loc = loc
		if(xeno_loc.xeno_caste.tier == XENO_TIER_MINION || xeno_loc.xeno_caste.caste_type_path == /datum/xeno_caste/larva || xeno_loc.xeno_caste.caste_type_path == /datum/xeno_caste/puppet || xeno_loc.xeno_caste.caste_type_path == /datum/xeno_caste/spiderling)
			return INITIALIZE_HINT_QDEL //letting these be larva farms makes it too easy to get larva.
	affected_mob = loc
	ADD_TRAIT(affected_mob, TRAIT_XENO_HOST(hivenumber), src)
	affected_mob.status_flags |= XENO_HOST
	log_combat(affected_mob, null, "been infected with an embryo")
	START_PROCESSING(SSobj, src)
	var/mob/living/C = affected_mob
	C.med_hud_set_status()


/obj/item/alien_embryo/Destroy()
	if(affected_mob)
		REMOVE_TRAIT(affected_mob, TRAIT_XENO_HOST(hivenumber), src)
		log_combat(affected_mob, null, "had their embryo removed")
		var/anyleft = FALSE
		for(var/obj/item/alien_embryo/remainingembryo in affected_mob)
			if(!QDELETED(remainingembryo))
				anyleft = TRUE
				break
		if(!anyleft)
			for(var/mob/living/carbon/xenomorph/larva/remaininglarva in affected_mob)
				if(!QDELETED(remaininglarva))
					anyleft = TRUE
					break
		if(!anyleft)
			affected_mob.status_flags &= ~(XENO_HOST)
		var/mob/living/C = affected_mob
		C.med_hud_set_status()
		STOP_PROCESSING(SSobj, src)
		affected_mob = null
	return ..()


/obj/item/alien_embryo/process()
	if(!affected_mob)
		qdel(src)
		return PROCESS_KILL

	if(affected_mob.stat == DEAD && stage < 3) //No more corpsefucking for infinite larva, thanks
		return FALSE

	if(loc != affected_mob)
		REMOVE_TRAIT(affected_mob, TRAIT_XENO_HOST(hivenumber), src)
		var/anyleft = FALSE
		for(var/obj/item/alien_embryo/remainingembryo in affected_mob)
			if(!QDELETED(remainingembryo))
				anyleft = TRUE
				break
		if(!anyleft)
			for(var/mob/living/carbon/xenomorph/larva/remaininglarva in affected_mob)
				if(!QDELETED(remaininglarva))
					anyleft = TRUE
					break
		if(!anyleft)
			affected_mob.status_flags &= ~(XENO_HOST)
		var/mob/living/C = affected_mob
		C.med_hud_set_status()
		affected_mob = null
		return PROCESS_KILL

	if(HAS_TRAIT(affected_mob, TRAIT_STASIS))
		return //If they are in cryo, bag or cell, the embryo won't grow.

	process_growth()

	/*
///Kills larva when host goes DNR
/obj/item/alien_embryo/proc/on_host_dnr(datum/source)
	SIGNAL_HANDLER
	qdel(src)
	*/

/obj/item/alien_embryo/proc/process_growth()
	if(affected_mob.stat == DEAD && stage < 3) //No more corpsefucking for infinite larva, thanks
		return FALSE

	if(ishuman(affected_mob) && !(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES))
		if(affected_mob.getCloneLoss() >= 30 || HAS_TRAIT(affected_mob, TRAIT_PSY_DRAINED)) //I guess they remain dormant
			return FALSE

	hive_target_bonus = hive_target_bonus || HAS_TRAIT(affected_mob, TRAIT_HIVE_TARGET)

	var/psych_points_output = EMBRYO_PSY_POINTS_REWARD_MIN + ((HIGH_PLAYER_POP - SSmonitor.maximum_connected_players_count) / HIGH_PLAYER_POP * (EMBRYO_PSY_POINTS_REWARD_MAX - EMBRYO_PSY_POINTS_REWARD_MIN))
	psych_points_output = clamp(psych_points_output, EMBRYO_PSY_POINTS_REWARD_MIN, EMBRYO_PSY_POINTS_REWARD_MAX)

	var/embryos_in_host = 0
	for(var/obj/item/alien_embryo/embryo in affected_mob.contents)
		if(embryo.affected_mob == affected_mob)
			embryos_in_host++
	var/current_psypoint_reward = psych_points_output * EMBRYO_REWARD_IMMEDIATE_FRACTION / embryos_in_host
	var/current_biomass_reward =  MUTATION_BIOMASS_PER_EMBRYO_TICK * EMBRYO_REWARD_IMMEDIATE_FRACTION / embryos_in_host
	if(!affected_mob.client || (affected_mob.client.inactivity > AFK_TIMER))
		current_psypoint_reward *= 0.1
		current_biomass_reward *= 0.1
	if(isnestedhost(affected_mob))
		current_psypoint_reward *= 5
		current_biomass_reward *= 5

	GLOB.round_statistics.strategic_psypoints_from_embryos += current_psypoint_reward
	GLOB.round_statistics.biomass_from_embryos += current_biomass_reward
	if(hive_target_bonus)
		GLOB.round_statistics.strategic_psypoints_from_hive_target_rewards += current_psypoint_reward
		GLOB.round_statistics.biomass_from_hive_target_rewards += current_biomass_reward
		SSpoints.add_strategic_psy_points(hivenumber, current_psypoint_reward*2)
		SSpoints.add_tactical_psy_points(hivenumber, current_psypoint_reward*0.5)
		SSpoints.add_biomass_points(hivenumber, current_biomass_reward*2)
	else
		SSpoints.add_strategic_psy_points(hivenumber, current_psypoint_reward)
		SSpoints.add_tactical_psy_points(hivenumber, current_psypoint_reward*0.25)
		SSpoints.add_biomass_points(hivenumber, current_biomass_reward)

	psypoint_reward += current_psypoint_reward * EMBRYO_REWARD_DELAYED_MULTIPLIER
	biomass_reward += current_psypoint_reward * EMBRYO_REWARD_DELAYED_MULTIPLIER
	if(!first_reward_claimed)
		first_reward_claimed = TRUE
		GLOB.round_statistics.total_embryos_rewarding++

	if(stage <= 4)
		counter += 2.5 //Free burst time in ~7/8 min.

	if(affected_mob.reagents.get_reagent_amount(/datum/reagent/consumable/larvajelly))
		counter += 2.5 //Doubles larval growth progress. Burst time in ~4 min

	if(affected_mob.reagents.get_reagent_amount(/datum/reagent/medicine/larvaway))
		counter -= 1 //Halves larval growth progress, for some tradeoffs. Larval toxin purges this

	if(boost_timer)
		counter += 2.5 //Doubles larval growth progress. Burst time in ~4 min.
		adjust_boost_timer(-1)

	if(stage < 5 && counter >= 120)
		counter = 0
		stage++
		log_combat(affected_mob, null, "had their embryo advance to stage [stage]")
		var/mob/living/carbon/C = affected_mob
		C.med_hud_set_status()
		affected_mob.adjust_jitter(stage * 5)
	var/flags = SEXPREF_ALL
	if(affected_mob.client)
		flags = affected_mob?.client.prefs.sex_pref_flags

	switch(stage)
		if(2)
			if(prob(2))
				if(flags & SEXPREF_FACEHUGGER_LEWD)
					to_chat(affected_mob, span_warning("[pick("You feel something in your [target_hole].", "You feel something in your [target_hole].")]."))
				else
					to_chat(affected_mob, span_warning("[pick("Your chest hurts a little bit", "Your stomach hurts")]."))
		if(3)
			if(prob(2))
				if(flags & SEXPREF_FACEHUGGER_LEWD)
					to_chat(affected_mob, span_warning("[pick("You feel something move inside your [target_hole].", "You feel something move in your [target_hole].")]."))
				else
					to_chat(affected_mob, span_warning("[pick("Your throat feels sore", "Mucous runs down the back of your throat")]."))
			else if(prob(1))
				if(flags & SEXPREF_FACEHUGGER_LEWD)
					to_chat(affected_mob, span_warning("Your [target_hole] aches a little."))
				else
					to_chat(affected_mob, span_warning("Your muscles ache."))
			else if(prob(2) && (affected_mob.client && !(flags & SEXPREF_FACEHUGGER_LEWD)))
				affected_mob.emote("[pick("sneeze", "cough")]")
		if(4)
			if(prob(1))
				if(!affected_mob.IsParalyzed())
					affected_mob.visible_message(span_danger("\The [affected_mob] starts shaking uncontrollably!"), \
												span_danger("You start shaking uncontrollably!"))
					affected_mob.jitter(105)
			if(prob(2))
				if(!affected_mob.client || flags & SEXPREF_FACEHUGGER_LEWD)
					to_chat(affected_mob, span_warning("[pick("You feel something squirming inside your [target_hole]!.", "It becomes a bit difficult to breathe.")]."))
				else
					to_chat(affected_mob, span_warning("[pick("Your chest hurts badly", "It becomes difficult to breathe", "Your heart starts beating rapidly, and each beat is painful")]."))
		if(5)
			var/mob/living/carbon/xenomorph/larva/waiting_larva = locate() in affected_mob
			if(!waiting_larva)
				become_larva()
		if(6)
			larva_autoburst_countdown--
			if(larva_autoburst_countdown < 1)
				if(istype(new_xeno) && (!QDELING(new_xeno)) && (new_xeno.loc == affected_mob))
					new_xeno.initiate_burst(affected_mob, src)
				else
					qdel(src)


//We look for a candidate. If found, we spawn the candidate as a larva.
//Order of priority is bursted individual (if xeno is enabled), then random candidate, and then it's up for grabs and spawns braindead.
/obj/item/alien_embryo/proc/become_larva()
	if(!affected_mob)
		return

	var/area/mob_area = get_area(affected_mob)
	if(is_centcom_level(affected_mob.z) && !istype(mob_area, /area/deathmatch) && !admin)
		return

	var/mob/picked

	//If the bursted person themselves has Xeno enabled, they get the honor of first dibs on the new larva.
	if(affected_mob.client?.prefs && (affected_mob.client.prefs.be_special & (BE_ALIEN|BE_ALIEN_UNREVIVABLE)) && !is_banned_from(affected_mob.ckey, ROLE_XENOMORPH))
		picked = get_alien_candidate()

	//Spawn the larva.

	new_xeno = new(affected_mob)

	new_xeno.transfer_to_hive(hivenumber)
	new_xeno.update_icons()

	//If we have a candidate, transfer it over.
	if(picked)
		picked.mind.transfer_to(new_xeno, TRUE)
		to_chat(new_xeno, span_xenoannounce("We are a xenomorph larva inside a host! Move to squirm out of it!"))
		new_xeno << sound('sound/effects/alien/new_larva.ogg')

	stage = 6
/mob/living/carbon/xenomorph/larva
	var/burst_timer = null

/mob/living/carbon/xenomorph/larva/proc/initiate_burst(mob/living/victim, obj/item/alien_embryo/embryo)
	if(timeleft(burst_timer))
		return
	burst_timer = null

	if(loc != victim)
		return

	to_chat(src, span_danger("We start slithering out of [victim]!"))
	var/flags = SEXPREF_ALL
	if(victim.client)
		flags = victim?.client.prefs.sex_pref_flags
	if((!embryo || embryo.target_hole == HOLE_MOUTH) && (flags & SEXPREF_FACEHUGGER_LEWD))
		playsound(victim, 'modular_skyrat/sound/weapons/gagging.ogg', 15, TRUE)
	else
		victim.emote_burstscream()
	victim.Paralyze(15 SECONDS)
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		victim.visible_message("<span class='danger'>\The [victim] starts shaking uncontrollably!</span>", \
									"<span class='danger'>You feel something wiggling in your [embryo?.target_hole]!</span>")
	else
		victim.visible_message(span_danger("\The [victim] starts shaking uncontrollably!"), \
									span_danger("You feel something ripping up your insides!"))
	victim.jitter(150)

	burst_timer = addtimer(CALLBACK(src, PROC_REF(burst), victim, embryo), 3 SECONDS, TIMER_STOPPABLE)

/mob/living/carbon/xenomorph/larva/proc/burst(mob/living/victim, obj/item/alien_embryo/embryo)
	if(timeleft(burst_timer))
		deltimer(burst_timer)
	burst_timer = null
	if(QDELETED(victim))
		return

	if(istype(victim.loc, /obj/vehicle/sealed))
		var/obj/vehicle/sealed/armored/veh = victim.loc
		forceMove(veh.exit_location(src))
	else
		forceMove(get_turf(victim)) //moved to the turf directly so we don't get stuck inside a cryopod or another mob container.
	playsound(src, pick('sound/voice/alien/chestburst.ogg','sound/voice/alien/chestburst2.ogg'), 10)
	var/flags = SEXPREF_ALL
	if(victim?.client)
		flags = victim.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		victim.visible_message("<span class='danger'>The Larva forces its way out of [victim]'s [embryo?.target_hole]!</span>")
	else
		victim.visible_message("<span class='danger'>The Larva bursts out of [victim]!</span>")
	GLOB.round_statistics.total_larva_burst++
	SSblackbox.record_feedback("tally", "round_statistics", 1, "total_larva_burst")
	if(istype(embryo))
		GLOB.round_statistics.strategic_psypoints_from_births += embryo.psypoint_reward
		GLOB.round_statistics.biomass_from_births += embryo.biomass_reward
		if(embryo.hive_target_bonus)
			GLOB.round_statistics.strategic_psypoints_from_hive_target_rewards += embryo.psypoint_reward
			GLOB.round_statistics.biomass_from_hive_target_rewards += embryo.biomass_reward
			SSpoints.add_strategic_psy_points(embryo.hivenumber, embryo.psypoint_reward*2)
			SSpoints.add_tactical_psy_points(embryo.hivenumber, embryo.psypoint_reward*0.5)
			SSpoints.add_biomass_points(embryo.hivenumber, embryo.biomass_reward*2)
		else
			SSpoints.add_strategic_psy_points(embryo.hivenumber, embryo.psypoint_reward)
			SSpoints.add_tactical_psy_points(embryo.hivenumber, embryo.psypoint_reward*0.25)
			SSpoints.add_biomass_points(embryo.hivenumber, embryo.biomass_reward)
	REMOVE_TRAIT(victim, TRAIT_XENO_HOST(embryo.hivenumber), embryo)
	QDEL_NULL(embryo)

	var/anyleft = FALSE
	for(var/obj/item/alien_embryo/remainingembryo in victim)
		if(!QDELETED(remainingembryo))
			anyleft = TRUE
			break
	if(!anyleft)
		for(var/mob/living/carbon/xenomorph/larva/remaininglarva in victim)
			if(!QDELETED(remaininglarva))
				anyleft = TRUE
				break
	if(!anyleft)
		victim.status_flags &= ~(XENO_HOST)
	victim.med_hud_set_status()

	log_combat(src, null, "was born as a larva.")
	log_game("[key_name(src)] was born as a larva at [AREACOORD(src)].")
	if(ismonkey(victim))
		var/mob/living/carbon/human/monkey = victim
		if(prob(66)) //1/3 chance
			monkey.death()
			log_game("Marking [logdetails(monkey)] as undefibbable because it is giving birth as a monkey.")
			monkey.set_undefibbable()
			monkey.take_overall_damage(100, CLONE, MELEE)
			monkey.take_overall_damage(40, BRUTE, MELEE)
		else
			monkey.take_overall_damage(140, BRUTE, MELEE)
		monkey.take_overall_damage(20, BURN, MELEE)
	if(ishuman(victim) && !(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES))
		var/mob/living/carbon/human/human_victim = victim
		if(isxenohybrid(human_victim))
			var/clone_damage = CHECK_BITFIELD(victim.restrained_flags, RESTRAINED_XENO_NEST) ? 30 : 45 //would refrain from multiples but still less than everyone else
			victim.adjustCloneLoss(clone_damage)
			if(!victim.client || flags & SEXPREF_FACEHUGGER_LEWD)
				victim.visible_message(span_warning("[victim]'s hybrid body strains, but adapts to the larva's birth."))
			else
				victim.visible_message(span_warning("[victim]'s hybrid body strains, but resists some of the the trauma."))
		else
			if(victim.getCloneLoss() < 30)
				victim.adjustCloneLoss(45)
			if(!(CHECK_BITFIELD(victim.restrained_flags, RESTRAINED_XENO_NEST)) || issynth(victim)) //synth dont have cloneloss so only option is to outright kill them.
				//victim.death(FALSE)
				victim.adjustCloneLoss(75) //more if not nested
			if(flags & SEXPREF_FACEHUGGER_LEWD)
				victim.visible_message(span_warning("[victim]'s body and hole are devastated by the birth."))
			else
				victim.visible_message(span_warning("[victim]'s body is too devastated for any more use."))

	if(((locate(/obj/structure/bed/nest) in loc) || loc_weeds_type) && !mind)
		var/suitablesilo = FALSE
		for(var/obj/silo in GLOB.xeno_resin_silos_by_hive[hivenumber])
			if(silo.z == z)
				suitablesilo = TRUE
				break
		if(suitablesilo)
			addtimer(CALLBACK(src, PROC_REF(burrow)), 4 SECONDS)


/mob/living/proc/emote_burstscream()
	return


/mob/living/carbon/human/emote_burstscream()
	if(species.species_flags & NO_PAIN)
		return
	emote("burstscream")


///Adjusts the growth acceleration timer
/obj/item/alien_embryo/proc/adjust_boost_timer(amount, capped = 0, override_time = FALSE)
	if(override_time)
		boost_timer = max(amount, 0)
	else
		boost_timer = max(boost_timer + amount, 0)

	if(capped > 0)
		boost_timer = min(boost_timer, capped)
	return
