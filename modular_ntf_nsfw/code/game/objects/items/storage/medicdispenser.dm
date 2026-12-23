// Adult mountable medic-dispenser behavior restored from the original base implementation.
/obj/machinery/deployable/dispenser/medic
	desc = "The Novamed Automedical dispenser is a machine capable of holding a large amount of items on it, while also healing nearby non-synthetics. Your allies will often ask you to lay down one of these. It can be climbed onto by more heal-slutty medics to provide even better healing in the vicinity... Being 'used' by another person during that will boost the effect even more."
	var/sex_boost_cd

/obj/machinery/deployable/dispenser/medic/do_climb(mob/living/user)
	if(user.do_actions || !can_climb(user))
		return

	user.visible_message(span_warning("[user] starts to adjust \the [src] for sex-boosted mode and climb on it..."))

	ADD_TRAIT(user, TRAIT_IS_CLIMBING, REF(src))
	if(!do_after(user, 2 SECONDS, IGNORE_HELD_ITEM, src, BUSY_ICON_GENERIC))
		REMOVE_TRAIT(user, TRAIT_IS_CLIMBING, REF(src))
		return
	REMOVE_TRAIT(user, TRAIT_IS_CLIMBING, REF(src))

	var/turf/destination_turf = can_climb(user)
	if(!istype(destination_turf))
		return

	user.forceMove(destination_turf)
	climbed_mob = user
	buckle_mob(climbed_mob)
	RegisterSignal(climbed_mob, COMSIG_RECEIVED_SEX, PROC_REF(sexboost))
	RegisterSignal(climbed_mob, COMSIG_MOVABLE_MOVED, PROC_REF(disconnect_from_climbed))
	user.visible_message(span_warning("[user] [atom_flags & ON_BORDER ? "leaps over" : "climbs onto"] \the [src]!"))
	var/usedverb = "into [user]'s ass!" //i guess everyone have an ass
	if(user.sexcon.can_use_penis())
		usedverb = "around [user]'s cock!"
	else if(user.sexcon.can_use_vagina())
		usedverb = "into [user]'s cunt!"

	user.visible_message(span_warning("[src]'s 'mana-uplink' pops out and slides itself [usedverb]"))
	playsound(user, pick(list('modular_ntf_nsfw/sound/misc/mat/insert (1).ogg','modular_ntf_nsfw/sound/misc/mat/insert (2).ogg')), 20, TRUE, 7, ignore_walls = FALSE)

/obj/machinery/deployable/dispenser/medic/proc/sexboost()
	SIGNAL_HANDLER
	if(COOLDOWN_FINISHED(src, sex_boost_cd))
		for(var/mob/living/person in affecting_list)
			affecting_list[person] = beam(person, "plasmabeam", max_distance = 3, time = 1.9 SECONDS)
		do_healing(1) //additive with being carried usually since it runs independently from process
		COOLDOWN_START(src, sex_boost_cd, 1.9 SECONDS)

/obj/machinery/deployable/dispenser/medic/disconnect_from_climbed()
	SIGNAL_HANDLER
	if(!isnull(climbed_mob))
		climbed_mob = null
		visible_message(span_warning("[src]'s 'mana-uplink' pops out and retracts into itself."))
		playsound(src, pick(list('ntf_modular/sound/misc/cork_pop.ogg','ntf_modular/sound/misc/cork_pop (2).ogg')), 75, TRUE, 7, ignore_walls = FALSE)

/obj/machinery/deployable/dispenser/medic/do_healing(healing_rate = 2, misc_healing = 0.10, internal_healing = 0.10)
	if(climbed_mob)
		if(climbed_mob in loc)
			healing_rate *= 2
			misc_healing *= 2
			internal_healing *= 2
			do_thrust_animate(src, climbed_mob)
			do_thrust_animate(climbed_mob,src) //carries them up with the machine
			for(var/mob/living/person in affecting_list)
				affecting_list[person] = beam(person, "bsa_beam", max_distance = 3, time = 1.9 SECONDS)
			var/usedverb = "into [climbed_mob]'s ass!" //i guess everyone have an ass
			if(climbed_mob.sexcon.can_use_penis())
				usedverb = "around [climbed_mob]'s cock!"
			else if(climbed_mob.sexcon.can_use_vagina())
				usedverb = "into [climbed_mob]'s cunt!"
			climbed_mob.visible_message(span_loveextreme("[src] roughly thrusts it's 'mana-uplink' [usedverb]!"))
			playsound(climbed_mob, 'modular_ntf_nsfw/sound/misc/mat/segso.ogg', 50, TRUE, 5, ignore_walls = FALSE)
			climbed_mob.sexcon.adjust_arousal(5)
		else
			UnregisterSignal(climbed_mob, COMSIG_RECEIVED_SEX)
			climbed_mob = null

	for(var/mob/living/carbon/human/affecting AS in affecting_list)
		if(!line_of_sight(src, affecting, 3))
			qdel(affecting_list[affecting])
			affecting_list -= affecting
			UnregisterSignal(affecting, COMSIG_QDELETING)
			continue
		affecting.heal_overall_damage(healing_rate, healing_rate, FALSE, TRUE)
		affecting.adjustOxyLoss(-misc_healing)
		affecting.adjustToxLoss(-misc_healing)
		affecting.adjust_radiation(-misc_healing)
		if(internal_healing)
			//Sex so good it sustains the dead around it
			if(affecting.stat == DEAD && affecting.dead_ticks < GLOB.time_before_dnr)
				affecting.dead_ticks = max(0, round(affecting.dead_ticks-(internal_healing*5)))
			affecting.adjust_blood_volume(internal_healing*2)
			affecting.adjustStaminaLoss(-internal_healing*10)
			for(var/datum/internal_organ/organussy in affecting.internal_organs)
				organussy.heal_organ_damage(internal_healing)

