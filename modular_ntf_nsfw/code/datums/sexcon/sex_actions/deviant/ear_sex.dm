/datum/sex_action/ear_sex
	name = "Fuck their Ear"
	stamina_cost = 1.0
	menu_color = "red"

/datum/sex_action/ear_sex/shows_on_menu(mob/living/carbon/user, mob/living/carbon/target)
	if(user == target)
		return FALSE
	return TRUE

/datum/sex_action/ear_sex/can_perform(mob/living/carbon/user, mob/living/carbon/target)
	if(user == target)
		return FALSE
	return TRUE

/datum/sex_action/ear_sex/on_start(mob/living/carbon/user, mob/living/carbon/target)
	user.visible_message(span_warning("[user] slides [user.p_their()] cock into [target]'s ear!"))
	playsound(target, pick(list('modular_ntf_nsfw/sound/misc/mat/insert (1).ogg','modular_ntf_nsfw/sound/misc/mat/insert (2).ogg')), 20, TRUE, 7, ignore_walls = FALSE)

/datum/sex_action/ear_sex/on_perform(mob/living/carbon/user, mob/living/carbon/target)
	if(user.sexcon.do_message_signature("[type]"))
		user.visible_message(user.sexcon.spanify_force("[user] [user.sexcon.get_generic_force_adjective()] fucks [target]'s ear."))
	playsound(target, 'modular_ntf_nsfw/sound/misc/mat/segso.ogg', 50, TRUE, 5, ignore_walls = FALSE)

	user.sexcon.perform_sex_action(user, 2, 0, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s ear!"))
		to_chat(target, span_notice("I feel the magical potency of cum mending my ear and brain..."))
		target.reagents.add_reagent(/datum/reagent/medicine/alkysine, 3, safety = TRUE) //guess cum heals your ear and brain
		user.sexcon.cum_into(FALSE, target)
		if(isxeno(user))
			var/mob/living/carbon/xenomorph/X = user
			X.impregify(target, HOLE_EAR)

	var/datum/sex_controller/sc = user.sexcon


	if(user.sexcon.considered_limp())
		user.sexcon.perform_sex_action(target, 1.2, 3, FALSE)
	else
		user.sexcon.perform_sex_action(target, 2.4, 7, FALSE)
	var/flags = target.client?.prefs.sex_pref_flags
	if(flags & SEXPREF_ROUGH_SEX)
		if(ishuman(target))
			if(flags & SEXPREF_ROUGH_SEX)
				if(sc.force > SEX_FORCE_HIGH)
					target.adjust_ear_damage(1)
				if(sc.force > SEX_FORCE_HIGH)
					if(prob(15))
						to_chat(user, span_warning("I feel something squish against my tip..."))
			target.adjustBrainLoss(1)
	target.sexcon.handle_passive_ejaculation(user)

/datum/sex_action/ear_sex/on_finish(mob/living/carbon/user, mob/living/carbon/target)
	playsound(src, pick(list('ntf_modular/sound/misc/cork_pop.ogg','ntf_modular/sound/misc/cork_pop (2).ogg')), 75, TRUE, 7, ignore_walls = FALSE)
	user.visible_message(span_warning("[user] pulls [user.p_their()] cock out of [target]'s ear."))

/datum/sex_action/ear_sex/is_finished(mob/living/carbon/user, mob/living/carbon/target)
	if(user.sexcon.finished_check())
		return TRUE
	return FALSE



/datum/sex_action/ear_sex
	name = "Force them to Fuck Ear"
	stamina_cost = 1.0
	menu_color = "red"

/datum/sex_action/ear_sex/shows_on_menu(mob/living/carbon/user, mob/living/carbon/target)
	if(target == user)
		return FALSE
	return TRUE

/datum/sex_action/ear_sex/can_perform(mob/living/carbon/user, mob/living/carbon/target)
	if(target == user)
		return FALSE
	return TRUE

/datum/sex_action/ear_sex/on_start(mob/living/carbon/user, mob/living/carbon/target)
	target.visible_message(span_warning("[user] forces [target]'s cock into [user.p_their()] [user]'s ear!"))
	playsound(user, pick(list('ntf_modular/sound/misc/mat/insert (1).ogg','ntf_modular/sound/misc/mat/insert (2).ogg')), 20, TRUE, 7, ignore_walls = FALSE)

/datum/sex_action/ear_sex/on_perform(mob/living/carbon/user, mob/living/carbon/target)
	if(target.sexcon.do_message_signature("[type]"))
		target.visible_message(target.sexcon.spanify_force("[target] [target.sexcon.get_generic_force_adjective()] fucks [user]'s ear."))
	playsound(user, 'ntf_modular/sound/misc/mat/segso.ogg', 50, TRUE, 5, ignore_walls = FALSE)

	target.sexcon.perform_sex_action(target, 2, 0, TRUE)
	if(target.sexcon.check_active_ejaculation())
		target.visible_message(span_love("[target] cums into [user]'s ear!"))
		to_chat(user, span_notice("I feel the magical potency of cum mending my ear and brain..."))
		user.reagents.add_reagent(/datum/reagent/medicine/alkysine, 3, safety = TRUE) //guess cum heals your ear and brain
		target.sexcon.cum_into(FALSE, user)
		if(isxeno(target))
			var/mob/living/carbon/xenomorph/X = target
			X.impregify(user, HOLE_EAR)

	var/datum/sex_controller/sc = target.sexcon


	if(target.sexcon.considered_limp())
		target.sexcon.perform_sex_action(user, 1.2, 3, FALSE)
	else
		target.sexcon.perform_sex_action(user, 2.4, 7, FALSE)
	var/flags = user.client?.prefs.sex_pref_flags
	if(flags & SEXPREF_ROUGH_SEX)
		if(ishuman(user))
			if(flags & SEXPREF_ROUGH_SEX)
				if(sc.force > SEX_FORCE_HIGH)
					user.adjust_ear_damage(1)
				if(sc.force > SEX_FORCE_HIGH)
					if(prob(15))
						to_chat(target, span_warning("I feel something squish against my tip..."))
						to_chat(user, span_warning("You feel your thoughts scramble with an impact to your brain..."))
						user.adjustBrainLoss(1)
	user.sexcon.handle_passive_ejaculation(target)

/datum/sex_action/ear_sex/on_finish(mob/living/carbon/user, mob/living/carbon/target)
	playsound(src, pick(list('ntf_modular/sound/misc/cork_pop.ogg','ntf_modular/sound/misc/cork_pop (2).ogg')), 75, TRUE, 7, ignore_walls = FALSE)
	target.visible_message(span_warning("[target] pulls [target.p_their()] cock out of [user]'s ear."))

/datum/sex_action/ear_sex/is_finished(mob/living/carbon/user, mob/living/carbon/target)
	if(target.sexcon.finished_check())
		return TRUE
	return FALSE
