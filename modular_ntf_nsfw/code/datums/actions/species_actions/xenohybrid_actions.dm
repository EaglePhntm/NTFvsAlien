// Adult xeno ability/gas integration restored from the original base implementation.

/datum/action/ability/activable/xenohybrid_tail_sting/select_tail_options_radial()
	if(!can_use_action(FALSE, NONE, TRUE))
		return
	var/static/list/tail_options_images_list = list(
		"Neurotoxin" = image('icons/Xeno/actions/sentinel.dmi', icon_state = "neuro_sting"),
		"Aphrotoxin" = image('ntf_modular/icons/Xeno/actions.dmi', icon_state = "Aphrotoxin"),
		"Swing" = image('ntf_modular/icons/Xeno/actions.dmi', icon_state = "tail_attack"),
		"Bite" = image('icons/Xeno/actions/general.dmi', icon_state = "headbite"),
	)
	var/choice = show_radial_menu(owner, owner, tail_options_images_list, radius = 48)
	if(!choice)
		return
	switch(choice)
		if("Neurotoxin")
			set_selected_reagent(/datum/reagent/toxin/xeno_neurotoxin)
		if("Aphrotoxin")
			set_selected_reagent(/datum/reagent/toxin/xeno_aphrotoxin)
		if("Swing")
			set_selected_method("Swing")
		if("Bite")
			set_selected_method("Bite")
	var/mob/living/carbon/human/human_owner = owner
	human_owner.balloon_alert(human_owner, "[choice] selected")
	update_button_icon()
	return succeed_activate()

/datum/action/ability/activable/xenohybrid_tail_sting/get_selected_reagent_name()
	switch(selected_reagent)
		if(/datum/reagent/toxin/xeno_aphrotoxin)
			return "Aphrotoxin"
		if(/datum/reagent/toxin/xeno_neurotoxin)
			return "Neurotoxin"
	return "toxin"

