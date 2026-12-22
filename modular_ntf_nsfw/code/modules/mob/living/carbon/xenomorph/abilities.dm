// Adult xenomorph abilities. Compiled only with the NSFW module.

#define NTF_RESIN_NEST_ADVANCED "tendril propagation nest"
#define NTF_RESIN_NEST_SENTIENT "sentient tendril propagation nest"

/////////////////////////////////
// Impregnate
/////////////////////////////////

/datum/action/ability/activable/xeno/impregnate
	name = "Impregnate"
	action_icon = 'ntf_modular/icons/Xeno/actions.dmi'
	action_icon_state = "impregnate"
	desc = "Infect your victim with a young one without a facehugger. This will burn them a bit due to acidic release."
	cooldown_duration = 30 SECONDS
	use_state_flags = ABILITY_USE_STAGGERED
	ability_cost = 50
	target_flags = ABILITY_HUMAN_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_IMPREGNATE,
	)

/datum/action/ability/activable/xeno/impregnate/can_use_ability(atom/A, silent, override_flags)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/carbon/xenomorph/X = owner
	if(!can_implant_embryo(A))
		to_chat(owner, span_warning("This host is already full of young ones."))
		return FALSE
	if(owner.do_actions) //can't use if busy
		return FALSE
	if(!owner.Adjacent(A)) //checks if owner next to target
		return FALSE
	if(!ishuman(A) && !isxeno(A))
		to_chat(owner, span_warning("This one wouldn't be able to bear a young one."))
		return FALSE
	if(X.is_on_fire())
		if(!silent)
			to_chat(X, span_warning("We're too busy being on fire to do this!"))
		return FALSE
	if(X.status_flags & INCORPOREAL)
		to_chat(X, span_warning("We can't do that while incorporeal."))
	if(A.gender == X.gender && X.client?.prefs?.xenogender != 4)
		to_chat(X, span_xenonotice("We can't get anywhere [A.gender == FEMALE ? "clam mashing." : "sword fighting."]."))
		return FALSE
	log_combat(X, A, "started to use their impregnate ability on")
	X.visible_message(span_danger("[X] starts to fuck [A]!"), \
	span_danger("We start to fuck [A]!"), null, 5)

/datum/action/ability/activable/xeno/impregnate/use_ability(mob/living/A)
	var/channel = SSsounds.random_available_channel()
	var/mob/living/carbon/xenomorph/X = owner
	if(ishuman(A))
		var/mob/living/carbon/human/victim = A
		X.face_atom(victim)
		X.do_jitter_animation()
		A.do_jitter_animation()
		to_chat(owner, span_warning("We will cum in 7 seconds! Do not walk away until it is done."))
		playsound(X, 'modular_ntf_nsfw/sound/effects/alien_plapping.ogg', 40, channel = channel)
		if(!do_after(X, 7 SECONDS, FALSE, victim, BUSY_ICON_DANGER, extra_checks = CALLBACK(owner, TYPE_PROC_REF(/mob, break_do_after_checks), list("health" = X.health))))
			to_chat(owner, span_warning("We stop fucking \the [victim]. [victim.gender == FEMALE ? "They probably were loose anyways." : "They were probably small anyways."]"))
			X.stop_sound_channel(channel)
			return fail_activate()
		owner.visible_message(span_warning("[X] fucks [victim]!"), span_warning("We fuck [victim]!"), span_warning("You hear slapping."), 5, victim)
		if(victim.stat == CONSCIOUS)
			to_chat(victim, span_warning("[X] fucks you!"))
		if(X.client?.prefs?.xenogender > 2)
			X.impregify(victim, HOLE_VAGINA, damagemult = 3)
		else
			X.xenoimpregify(victim)
		add_cooldown()
		succeed_activate()
	if(isxeno(A))
		var/mob/living/carbon/xenomorph/victim = A
		X.face_atom(A)
		X.do_jitter_animation()
		A.do_jitter_animation()
		to_chat(X, span_warning("We will cum in 7 seconds! Do not walk away until it is done."))
		playsound(X, 'modular_ntf_nsfw/sound/effects/alien_plapping.ogg', 40, channel = channel)
		if(!do_after(X, 7 SECONDS, FALSE, victim, BUSY_ICON_DANGER, extra_checks = CALLBACK(X, TYPE_PROC_REF(/mob, break_do_after_checks), list("health" = X.health))))
			to_chat(X, span_warning("We stop fucking \the [victim]. [victim.gender == FEMALE ? "They probably were loose anyways." : "They were probably small anyways."]"))
			X.stop_sound_channel(channel)
			return fail_activate()
		X.visible_message(span_warning("[X] fucks [victim]!"), span_warning("We fuck [victim]!"), span_warning("You hear slapping."), 5, victim)
		if(victim.stat == CONSCIOUS)
			to_chat(victim, span_warning("[X] fucks you!"))
			victim.emote("moan")
		if(victim.gender == FEMALE)
			victim.xenoimpregify(X)
		if(X.gender == FEMALE)
			X.xenoimpregify(victim)
		succeed_activate()

/////////////////////////////////
// Impregnate - Queen Variation - Harm intent = Lethal, Help = Gentle
/////////////////////////////////

/datum/action/ability/activable/xeno/impregnatequeen
	name = "Royal Treatment"
	action_icon = 'ntf_modular/icons/Xeno/actions.dmi'
	action_icon_state = "impregnate"
	desc = "Directly use your ovipositor to lay one or more larva directly within a host. This is especially harmful, and only grows moreso with each larva inserted, and leaves permanent internal damage on the host with each excess larva.; This method can easily kill a host, so be careful!"
	cooldown_duration = 2.5 SECONDS
	use_state_flags = ABILITY_USE_STAGGERED
	ability_cost = 200
	gamemode_flags = ABILITY_NUCLEARWAR
	target_flags = ABILITY_HUMAN_TARGET
	var/lethaldamage
	var/damagescaledivisor = 2.5 //The divisor that the damage form uses
	var/damageperlarva = 20 //The base damage per larva. Is divided by damagescaledivider, then timesd by the amount of larvae present in the host past 6 larva
	var/list/helpintenttext = list("caringly fuck", "carefully impregnate", "regally rail", "tantrically mate")
	var/list/harmintenttext = list("roughly rut", "roughly rail", "harshly slam", "dangerously seed", "overly stuff")
	var/list/damagetypes = list(BRUTE,BURN,TOX)
	var/sexverb
	var/larvalbunch = 3 //How many can the Queen lay at once?
	var/chancebunch = 25 //How often on a prob() will this occur...
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_IMPREGNATE,
	)

/datum/action/ability/activable/xeno/impregnatequeen/can_use_ability(mob/living/A, silent, override_flags)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/carbon/xenomorph/X = owner
	var/mob/living/victim = A
	var/implanted_embryos = 0
	for(var/obj/item/alien_embryo/implanted in A.contents)
		implanted_embryos++
	for(var/mob/living/carbon/xenomorph/larva/implanted in A.contents)
		implanted_embryos++
	if(implanted_embryos >= MAX_LARVA_PREGNANCIES)
		if(X.a_intent == INTENT_HARM)
			to_chat(X, span_warning("This host is already full of young ones... But you ignore it against your better judgement! Gripping the host tight, you continue..."))
			lethaldamage = TRUE //Yep.
		else
			to_chat(X, span_warning("This host is already full of young ones, and you don't want to hurt them! You feel if you were more HARMFUL, you might be able to fit a few more larva inside though..."))
			lethaldamage = FALSE //Nup.
			return FALSE
	switch(X.a_intent)
		if(INTENT_HARM)
			sexverb = pick(harmintenttext)
		if(INTENT_HELP)
			sexverb = pick(helpintenttext)
	if(owner.do_actions) //can't use if busy
		return FALSE
	if(!owner.Adjacent(A)) //checks if owner next to target
		return FALSE
	if(isxeno(A))
		to_chat(owner, span_danger("They can't bear our larva, we must find a host instead."))
		return FALSE
	if(!ishuman(A))
		to_chat(owner, span_warning("This one wouldn't be able to bear a young one."))
		return FALSE
	if(A.stat == DEAD)
		to_chat(owner, span_warning("Why would we sully our loins mating with the dead? Get a lesser being to do it for us..."))
		return FALSE
	if(implanted_embryos >= (MAX_LARVA_PREGNANCIES*2))
		if(A.status_flags & GODMODE)
			to_chat(owner, span_warning("We can't do any more of that while they are in this state."))
			return FALSE
	if(X.is_on_fire())
		if(!silent)
			to_chat(X, span_warning("We feel as if exposing our genitals while on fire is a bad idea..."))
		return FALSE
	X.visible_message(span_danger("[X] starts to [sexverb] [victim]!"), \
	span_danger("We start to [sexverb] [victim]!"), null, 5)

//RECODE HERE
/datum/action/ability/activable/xeno/impregnatequeen/use_ability(mob/living/A)
	var/channel = SSsounds.random_available_channel()
	var/mob/living/carbon/xenomorph/X = owner
	var/victimhole = "[A.gender == MALE ? HOLE_ASS : HOLE_VAGINA]"
	if(ishuman(A))
		switch(X.a_intent)
			if(INTENT_HARM)
				sexverb = pick(harmintenttext)
				lethaldamage = TRUE
			if(INTENT_HELP)
				sexverb = pick(helpintenttext)
				lethaldamage = FALSE
	X.face_atom(A)
	X.do_jitter_animation() //No need for the human to jostle too.
	to_chat(owner, span_warning("We will impregnate this host shortly. Remain in proximity."))
	var/implanted_embryos = 0
	for(var/obj/item/alien_embryo/implanted in A.contents)
		implanted_embryos++
	for(var/mob/living/carbon/xenomorph/larva/implanted in A.contents)
		implanted_embryos++
	if(implanted_embryos >= MAX_LARVA_PREGNANCIES)
		to_chat(owner, span_danger("This Host's belly looks like they are about to burst!.."))
	playsound(X, 'modular_ntf_nsfw/sound/effects/alien_plapping.ogg', 40, channel = channel)
	if(!do_after(X, 1.5 SECONDS, FALSE, A, BUSY_ICON_DANGER, extra_checks = CALLBACK(owner, TYPE_PROC_REF(/mob, break_do_after_checks), list("health" = X.health))))
		to_chat(owner, span_warning("We stop [sexverb] \the [A]. They probably were loose anyways."))
		X.stop_sound_channel(channel)
		return fail_activate()
	owner.visible_message(span_warning("[X] [sexverb]s [A]"), span_warning("We destroy [A]'s poor [victimhole]!"), span_warning("You hear harsh slapping."), 5, A)
	A.apply_damage(5, BRUTE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE) //Too many larvae!
	A.reagents.remove_reagent(/datum/reagent/toxin/xeno_aphrotoxin, 20) // Remove aphrotoxin cause orgasm or otherwise genital action.
	new /obj/effect/decal/cleanable/blood/splatter/xenocum(owner.loc)
	if(A.stat == CONSCIOUS)
		to_chat(A, span_warning("[X] thoroughly [sexverb]s you!"))
		implanted_embryos++
	if(implanted_embryos > MAX_LARVA_PREGNANCIES)
		to_chat(owner, span_danger("This Host is way too full! We overstuff them..."))
		A.emote("scream")
		A.apply_damage((damageperlarva/damagescaledivisor)*implanted_embryos, BRUTE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE) //Too many larvae!
		A.apply_damage(isxenohybrid(A) ? max(1, round(0.25*implanted_embryos)) : 1*implanted_embryos, CLONE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE) //ripping that womb
		if(ismonkey(A) || HAS_TRAIT(A, TRAIT_FRAIL_LARVABURSTS))
			A.apply_damage(50, BRUTE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE) //They CERTAINLY aren't fitting in a monkey.
			A.apply_damage(isxenohybrid(A) ? max(1, round(2.5*implanted_embryos)) : 10*implanted_embryos, CLONE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE)
			if(prob(50))
				owner.visible_message(span_danger("[X] causes [A] to blow up in a gorey mess!"), span_danger("We make [A] explode into a gorey mess!"), span_warning("You hear a gorey explosion."), 5, A)
				for(var/obj/item/alien_embryo/implanted in A.contents)
					new /obj/item/alien_embryo(A.loc)
				for(var/mob/living/carbon/xenomorph/larva/implanted in A.contents)
					new /mob/living/carbon/xenomorph/larva(A.loc)
				explosion(A.loc,0,0,0,1,1,0,1)
				A.gib()
		if(A.stat == CONSCIOUS)
			to_chat(A, span_danger("You're too full, you feel like you're going to burst apart! You might want to beg [X] to stop... If they'll listen.")) //Way too many.
			if(implanted_embryos >= (MAX_LARVA_PREGNANCIES*2))
				for(var/D in damagetypes)
					A.apply_damage((damageperlarva/damagescaledivisor)*implanted_embryos, D, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE) //It'll get worse!
				A.apply_damage(isxenohybrid(A) ? 1 : 3, CLONE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE) //REALLY ripping that womb
	if(prob(chancebunch)) //Queen has a higher chance to lay in batches.
		implant_embryo(A, victimhole, 2, source = X, override_limit = MAX_LARVA_PREGNANCIES*2)
		to_chat(owner, span_danger("You lay multiple larva at once!"))
		to_chat(A, span_danger("You feel multiple larva being inserted at once!"))
		if(ismonkey(A) || HAS_TRAIT(A, TRAIT_FRAIL_LARVABURSTS))
			A.apply_damage(isxenohybrid(A) ? max(1, round(larvalbunch*2.5)) : larvalbunch*10, CLONE, BODY_ZONE_PRECISE_GROIN, updating_health = TRUE)
	else
		implant_embryo(A, victimhole, source = X, override_limit = MAX_LARVA_PREGNANCIES*2)
	if(A.stat == DEAD)
		owner.visible_message(span_danger("[X] causes [A]'s belly to blow up in a gorey mess!"), span_danger("We make [A]'s belly explode into a gorey mess!"), span_warning("You hear a gorey explosion."), 5, A)
		for(var/obj/item/alien_embryo/implanted in A.contents)
			new /obj/item/alien_embryo(A.loc)
		for(var/mob/living/carbon/xenomorph/larva/implanted in A.contents)
			new /mob/living/carbon/xenomorph/larva(A.loc)
		explosion(A.loc,0,0,0,1,1,0,1)

	add_cooldown()
	succeed_activate()

// The base no longer lists the adult impregnation actions in xeno caste data.
// Re-attach them to every caste datum at creation time so the normal action
// granting and upgrade paths keep working when this module is compiled.
/datum/xeno_caste/New()
	. = ..()
	// Castes such as the chimera phantom intentionally have no action list.
	if(!islist(actions))
		return
	actions |= list(/datum/action/ability/activable/xeno/impregnate)
	if(istype(src, /datum/xeno_caste/queen) || istype(src, /datum/xeno_caste/king))
		actions |= list(/datum/action/ability/activable/xeno/impregnatequeen)
	if(istype(src, /datum/xeno_caste/queen))
		actions |= list(/datum/action/ability/xeno_action/lay_egg/advanced)

/datum/action/ability/activable/xeno/secrete_resin/New(Target)
	. = ..()
	if(!islist(buildable_structures))
		return
	if(!(/obj/structure/bed/nest/advanced in buildable_structures))
		buildable_structures += /obj/structure/bed/nest/advanced
	if(!(/obj/structure/bed/nest/advanced/special in buildable_structures))
		buildable_structures += /obj/structure/bed/nest/advanced/special

/proc/initialize_nsfw_resin_build_menu()
	if(GLOB.resin_images_list)
		if(!(NTF_RESIN_NEST_ADVANCED in GLOB.resin_images_list))
			GLOB.resin_images_list[NTF_RESIN_NEST_ADVANCED] = image('ntf_modular/icons/Xeno/construction.dmi', icon_state = RESIN_NEST)
		if(!(NTF_RESIN_NEST_SENTIENT in GLOB.resin_images_list))
			GLOB.resin_images_list[NTF_RESIN_NEST_SENTIENT] = image('ntf_modular/icons/Xeno/construction.dmi', icon_state = RESIN_NEST)
	if(GLOB.xeno_resin_keys)
		GLOB.xeno_resin_keys[/obj/structure/bed/nest/advanced] = NTF_RESIN_NEST_ADVANCED
		GLOB.xeno_resin_keys[/obj/structure/bed/nest/advanced/special] = NTF_RESIN_NEST_SENTIENT
	if(GLOB.xeno_resin_costs)
		GLOB.xeno_resin_costs[/obj/structure/bed/nest/advanced] = 60
		GLOB.xeno_resin_costs[/obj/structure/bed/nest/advanced/special] = 150
