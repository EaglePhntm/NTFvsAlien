// Adult xeno ability/gas integration restored from the original base implementation.

/datum/action/ability/xeno_action/select_reagent/baneling/select_reagent_radial()
	// This is cursed, don't copy this code its the WRONG way to do this.
	// TODO: generate this from GLOB.baneling_chem_type_list
	action_icon = 'icons/Xeno/actions/baneling.dmi'
	var/static/list/reagent_images_list = list(
		DEFILER_NEUROTOXIN = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_NEUROTOXIN),
		DEFILER_HEMODILE = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_HEMODILE),
		DEFILER_TRANSVITOX = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_TRANSVITOX),
		DEFILER_OZELOMELYN = image('icons/Xeno/actions/defiler.dmi', icon_state = DEFILER_OZELOMELYN),
		DEFILER_APHROTOXIN = image('ntf_modular/icons/Xeno/actions.dmi', icon_state = DEFILER_APHROTOXIN),
		BANELING_ACID = image('icons/Xeno/actions/baneling.dmi', icon_state = BANELING_ACID),
		)
	var/toxin_choice = show_radial_menu(owner, owner, reagent_images_list, radius = 48)
	if(!toxin_choice)
		return
	for(var/toxin in GLOB.baneling_chem_type_list)
		var/datum/reagent/R = GLOB.chemical_reagents_list[toxin]
		if(R.name == toxin_choice)
			xeno_owner.set_selected_reagent(R.type)
			break
	xeno_owner.balloon_alert(xeno_owner, "[toxin_choice]")
	update_button_icon()
	return succeed_activate()

// ***************************************
// *********** Spawn Pod
// ***************************************

