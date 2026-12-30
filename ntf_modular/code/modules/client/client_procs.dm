/client/proc/ask_reclone(state_change = TRUE)
	if(SSticker.mode.round_type_flags2 & MODE_2_DISALLOW_RECLONE)
		to_chat(src, span_warning("Recloning is disabled."))
		return
	var/mob/living/carbon/human/hmob
	if(ishuman(mob))
		hmob = mob
	else if(istype(mob, /mob/dead/observer))
		var/mob/dead/observer/ghost = mob
		hmob = ghost.can_reenter_corpse?.resolve()
	if(!ishuman(hmob))
		to_chat(src, span_warning("You need a re-enterable human body to use the recloning menu."))
		return
	if(hmob.stat != DEAD && !CHECK_BITFIELD(hmob.restrained_flags, RESTRAINED_XENO_NEST))
		to_chat(src, span_warning("You must be dead or nested to use the recloning menu."))
		return
	var/area/the_area = get_area(hmob)
	var/the_cost = 300
	var/embryo_present = FALSE
	for(var/obj/item/alien_embryo/embryos in hmob.contents)
		if(embryos.stage < 3)
			continue
		embryo_present = TRUE
		break
	for(var/mob/living/carbon/xenomorph/larva/larba in hmob.contents)
		embryo_present = TRUE
		break
	if(state_change) //not ghosting popup but force.
		reclone_start_time = world.time
		reclone_time = SSticker.mode.respawn_time
		if(the_area.ceiling >= CEILING_UNDERGROUND || embryo_present || hmob.getCloneLoss() >= 40)
			reclone_time /= 2
		var/All[] = SSticker.mode.count_humans_and_xenos(null, COUNT_CULT_TOWARDS_XENOS | COUNT_GREENOS_TOWARDS_MARINES | COUNT_IGNORE_ALIVE_SSD)
		var/AllMarines[] = All[1]
		var/AllXenos[] = All[2]
		if(AllMarines < AllXenos * XENO_MARINE_RATIO)
			reclone_time /= 2
		if(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
			reclone_time *= 0.1
			reclone_time = max(reclone_time, 1 MINUTES)
		else
			reclone_time = max(reclone_time, 8 MINUTES) //absolute minimum time.
	if(ishuman(hmob)) //if person is dnr they get half cost
		var/mob/living/carbon/human/hum = hmob
		if(hum.dead_ticks > GLOB.time_before_dnr || SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
			the_cost /= 2
	var/reclone_time_remaining = max((reclone_start_time + reclone_time) - world.time, 0)
	var/the_question = "You can now reclone for [the_cost]c cost, All your equipment will be with you if you do. If you choose to stay, you can pop this up again by using the 'ghost' verb from your body, whether you are alive and nested or dead-dead. You can still freely ghost around and return to your body."
	if(reclone_time_remaining)
		the_question = "A new body is growing, You will be able to reclone in [DisplayTimeText(reclone_time_remaining)], keeping your equipment, You can choose to stay for now or ghost and re-enter your body freely... You can pop this up again by using the 'ghost' verb."
	to_chat(src, span_notice(replacetext(the_question, "'ghost' verb", "'[span_bold("ghost")]' verb")))
	var/choice = tgui_input_list(src, the_question, "Recloning", list("Reclone", "Recalculate", "Ghost","Stay in body"), "Stay in body")
	switch(choice)
		if("Reclone")
			reclone_time_remaining = max((reclone_start_time + reclone_time) - world.time, 0)
			if(reclone_time_remaining)
				to_chat(src, span_warning("You need to wait [DisplayTimeText(reclone_time_remaining)]."))
				return

			if(QDELETED(hmob) || !ishuman(hmob) || (hmob.stat != DEAD && !CHECK_BITFIELD(hmob.restrained_flags, RESTRAINED_XENO_NEST)))
				to_chat(src, span_warning("Your body is no longer eligible for recloning."))
				return

			if(!length(GLOB.reclone_tp_spots))
				to_chat(src, span_warning("No teleport spots found, report this to an admin!"))
				return

			if(istype(mob, /mob/dead/observer))
				var/mob/dead/observer/ghost = mob
				if(ghost.can_reenter_corpse?.resolve() != hmob || !ghost.reenter_corpse())
					return

			var/mob/living/doppleganger = new hmob.type(hmob.loc)
			prefs.copy_to(doppleganger)
			doppleganger.name = hmob.name

			//transfer our larba and shit to body
			for(var/obj/item/alien_embryo/embryos in hmob.contents)
				embryos.forceMove(doppleganger)
				embryos.affected_mob = doppleganger
				doppleganger.status_flags |= XENO_HOST
				REMOVE_TRAIT(hmob, TRAIT_XENO_HOST(embryos.hivenumber), embryos)
				ADD_TRAIT(hmob, TRAIT_XENO_HOST(embryos.hivenumber), embryos)
			for(var/mob/living/carbon/xenomorph/larva/larba in hmob.contents)
				larba.forceMove(doppleganger)
				doppleganger.status_flags |= XENO_HOST

			hmob.status_flags &= ~XENO_HOST
			doppleganger.med_hud_set_status()
			hmob.med_hud_set_status()

			for(var/obj/item/clothing/cloth in hmob.contents) //duplicate outfit, only clothes tho and unremovable.
				var/obj/item/clothing/lecloth = new cloth.type(doppleganger.loc)
				doppleganger.equip_to_appropriate_slot(lecloth, TRUE)
				ADD_TRAIT(lecloth, TRAIT_NODROP, "doppleganger_item")
				lecloth.item_flags |= DELONDROP
				if(isturf(lecloth.loc))
					stack_trace("Failed to equip [logdetails(lecloth)] to doppelganger [logdetails(doppleganger)]")
					qdel(lecloth)

			//replace nested with doppleganger
			if(istype(hmob.buckled, /obj/structure/bed/nest/wall))

				var/obj/structure/bed/nest/wall/applicable_nest = new(get_turf(doppleganger))
				applicable_nest.dir = hmob.dir
				if(!applicable_nest.buckle_mob(doppleganger, src))
					qdel(applicable_nest)
			else
				for(var/obj/structure/bed/nest/preexisting_nest in get_turf(doppleganger))
					preexisting_nest.buckle_mob(doppleganger, TRUE, FALSE)
			hmob.leave_cybernetics_in(doppleganger)
			var/turf/thespot = pick(GLOB.latejoinsurvivor) //gl
			switch(hmob.get_true_faction())
				if(FACTION_CULT)
					thespot = pick(GLOB.latejoincult)
				if(FACTION_SOM)
					thespot = pick(GLOB.latejoinsom)
				if(FACTION_VSD)
					thespot = pick(GLOB.latejoinsurvivor)
				if(FACTION_MOTHELLIAN)
					thespot = pick(GLOB.latejoinmoff)
				if(FACTION_NANOTRASEN,FACTION_TERRAGOV)
					thespot = pick(GLOB.reclone_tp_spots)
				else
					thespot = pick(GLOB.latejoinsurvivor)
			doppleganger.death(FALSE, "shudders for a moment and goes limp, something beeps at the back of their neck momentarily.")
			reclone_start_time = null
			reclone_time = null
			charge_supply_budget(hmob.get_true_faction(), the_cost, "[hmob.real_name] Recloned", "N-UI") //cost
			if(ishuman(doppleganger))
				var/mob/living/carbon/human/hdop = doppleganger
				hdop.set_undefibbable()
			if(iscarbon(hmob))
				var/mob/living/carbon/cmob = hmob
				if(ishuman(cmob) && cmob.faction)
					for(var/mob/living/carbon/human/human AS in GLOB.alive_human_list)
						if(factions_are_mutually_allied(human.faction, cmob.faction))
							to_chat(human, span_green("(N-UI) Medical Alert: '[cmob]' have been recloned."))
				cmob.revive()
				cmob.set_nutrition(0)
				cmob.AdjustSleeping(1 MINUTES)
				to_chat(cmob, span_warning("You feel weak, your body strange, you are in a new yourself again it seems. How did you get here..? Who took your body here?"))
			for(var/obj/item/weapon/weppy in doppleganger.loc?.contents) //grab dropped weapons if any at doppleganger loc
				weppy.forceMove(thespot.loc)
			hmob.forceMove(thespot.loc)
		if("Ghost")
			if(mob == hmob)
				var/mob/dead/observer/ghost = hmob.ghostize(TRUE, TRUE) //aghost
				log_admin("[key_name(ghost)] nest-ghosted at [AREACOORD(ghost)].")
		if("Stay in body")
			return
		if("Recalculate") //gives an option to re-set timer if circumstances change
			if(QDELETED(hmob) || !ishuman(hmob))
				to_chat(src, span_warning("Your body is no longer available for recloning."))
				return
			var/theoritical_reclone_time
			var/theoritical_reclone_start_time
			var/area/recalc_area = get_area(hmob)
			var/theoritical_cost = 300
			var/theoritical_embryo_present = FALSE
			for(var/obj/item/alien_embryo/embryos in hmob.contents)
				if(embryos.stage < 3)
					continue
				theoritical_embryo_present = TRUE
				break
			for(var/mob/living/carbon/xenomorph/larva/larba in hmob.contents)
				theoritical_embryo_present = TRUE
				break
			theoritical_reclone_start_time = world.time
			theoritical_reclone_time = SSticker.mode.respawn_time
			if(recalc_area.ceiling >= CEILING_UNDERGROUND || theoritical_embryo_present || hmob.getCloneLoss() >= 40)
				theoritical_reclone_time /= 2
			var/All[] = SSticker.mode.count_humans_and_xenos(null, COUNT_CULT_TOWARDS_XENOS | COUNT_GREENOS_TOWARDS_MARINES | COUNT_IGNORE_ALIVE_SSD)
			var/AllMarines[] = All[1]
			var/AllXenos[] = All[2]
			if(AllMarines < AllXenos * XENO_MARINE_RATIO)
				theoritical_reclone_time /= 2
			if(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
				theoritical_reclone_time *= 0.1
				theoritical_reclone_time = max(theoritical_reclone_time, 1 MINUTES)
			else
				theoritical_reclone_time = max(theoritical_reclone_time, 8 MINUTES) //absolute minimum time.
			if(ishuman(hmob)) //if person is dnr they get half cost
				var/mob/living/carbon/human/hum = hmob
				if(hum.dead_ticks > GLOB.time_before_dnr || SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES)
					theoritical_cost /= 2
			var/theoritical_reclone_time_remaining = max((theoritical_reclone_start_time + theoritical_reclone_time) - world.time, 0)
			reclone_time_remaining = max((reclone_start_time + reclone_time) - world.time, 0)
			var/recalc_question = "Your new reclone timer would be re-set to [DisplayTimeText(theoritical_reclone_time_remaining)] (Old: [DisplayTimeText(reclone_time_remaining)]) and points cost would be [theoritical_cost] (Old: [the_cost]) considering the current circumstances, Do you accept this?"
			var/recalc_choice = tgui_input_list(src, recalc_question, "Recalculate Reclone", list("Accept", "Do Not"), "Do Not")
			switch(recalc_choice)
				if("Accept")
					INVOKE_ASYNC(src, TYPE_PROC_REF(/client, ask_reclone))
				if("Do Not")
					INVOKE_ASYNC(src, TYPE_PROC_REF(/client, ask_reclone), FALSE)
			return
