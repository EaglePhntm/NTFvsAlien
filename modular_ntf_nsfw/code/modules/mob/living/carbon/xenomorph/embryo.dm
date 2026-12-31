// Puts back what hosts get told while an embryo grows and is born, going by their preferences. The rest of it is in the base.

/obj/item/alien_embryo/show_symptoms()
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

/mob/living/carbon/xenomorph/larva/show_burst_start(mob/living/victim, obj/item/alien_embryo/embryo)
	var/flags = SEXPREF_ALL
	if(victim.client)
		flags = victim?.client.prefs.sex_pref_flags
	if((!embryo || embryo.target_hole == HOLE_MOUTH) && (flags & SEXPREF_FACEHUGGER_LEWD))
		playsound(victim, 'modular_skyrat/sound/weapons/gagging.ogg', 15, TRUE)
	else
		victim.emote_burstscream()
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		victim.visible_message("<span class='danger'>\The [victim] starts shaking uncontrollably!</span>", \
									"<span class='danger'>You feel something wiggling in your [embryo?.target_hole]!</span>")
	else
		victim.visible_message(span_danger("\The [victim] starts shaking uncontrollably!"), \
									span_danger("You feel something ripping up your insides!"))

/mob/living/carbon/xenomorph/larva/show_burst(mob/living/victim, obj/item/alien_embryo/embryo)
	var/flags = SEXPREF_ALL
	if(victim?.client)
		flags = victim.client.prefs.sex_pref_flags
	if(flags & SEXPREF_FACEHUGGER_LEWD)
		victim.visible_message("<span class='danger'>The Larva forces its way out of [victim]'s [embryo?.target_hole]!</span>")
	else
		victim.visible_message("<span class='danger'>The Larva bursts out of [victim]!</span>")
