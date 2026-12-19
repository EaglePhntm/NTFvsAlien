/datum/preferences/proc/sex_preferences_ui_data()
	var/list/preferences = list()
	for(var/list/option as anything in get_sex_preferences_ui_options())
		preferences += list(list(
			"id" = option["id"],
			"label" = option["label"],
			"description" = option["description"],
			"category" = option["category"],
			"enabled" = !!(sex_pref_flags & option["flag"]),
		))
	return list(
		"preferences" = preferences,
		"RolehudIcon" = sex_pref_role_hud_icon ? sex_pref_role_hud_icon : "None",
		"FreeusehudIcon" = sex_pref_freeuse_hud_icon ? sex_pref_freeuse_hud_icon : "None",
		"RolehudIconOptions" = list("None", "bottom", "top", "switch"),
		"FreeusehudIconOptions" = list("None", "freeuse"),
	)

/datum/preferences/proc/get_sex_preferences_ui_options()
	return list(
		list("id" = "burst_screams", "label" = "Larva burst screams", "description" = "Play screams when a larva bursts.", "category" = "effects", "flag" = SEXPREF_BURSTSCREAMS),
		list("id" = "aphrodisiacs", "label" = "Aphrodisiacs", "description" = "Allow aphrodisiacs to affect you.", "category" = "effects", "flag" = SEXPREF_APHRO),
		list("id" = "facehugger_lewd", "label" = "Lewd facehuggers", "description" = "Allow lewd facehugger interactions. Disabling this re-enables chestbursters.", "category" = "effects", "flag" = SEXPREF_FACEHUGGER_LEWD),
		list("id" = "tentacle_nest", "label" = "Lewd tentacle nests", "description" = "Allow lewd tentacle nest interactions.", "category" = "effects", "flag" = SEXPREF_TENTACLE_NEST),
		list("id" = "rough_sex", "label" = "Harm from rough or forceful sex", "description" = "Allow harm from rough or forceful interactions.", "category" = "effects", "flag" = SEXPREF_ROUGH_SEX),
		list("id" = "choking", "label" = "Oxygen loss from rough oral", "description" = "Allow oxygen loss from rough oral interactions.", "category" = "effects", "flag" = SEXPREF_CHOKING),
		list("id" = "stamina_drain", "label" = "Stamina drain", "description" = "Allow stamina to be drained through sex.", "category" = "effects", "flag" = SEXPREF_STAMINA_DRAIN),
		list("id" = "blood_drain", "label" = "Blood and life drain", "description" = "Allow blood or life to be drained through sex.", "category" = "effects", "flag" = SEXPREF_BLOOD_DRAIN),
		list("id" = "quick_sex", "label" = "Initiate quick sex", "description" = "Allow yourself to initiate quick sex.", "category" = "quick_sex", "flag" = SEXPREF_QUICK_SEX),
		list("id" = "quick_sex_heal", "label" = "Healing from quick sex", "description" = "Allow quick sex to heal you.", "category" = "quick_sex", "flag" = SEXPREF_QUICK_SEX_HEAL),
	)

/datum/preferences/proc/handle_sex_preferences_ui_action(mob/user, action, list/params)
	if(user?.client != parent)
		return FALSE

	var/old_sex_pref_flags = sex_pref_flags
	var/old_hud_icon = sex_pref_role_hud_icon
	switch(action)
		if("togglePreference")
			var/selected_flag
			for(var/list/option as anything in get_sex_preferences_ui_options())
				if(option["id"] == params["preference"])
					selected_flag = option["flag"]
					break
			if(!selected_flag)
				return FALSE
			if(sex_pref_flags & selected_flag)
				DISABLE_BITFIELD(sex_pref_flags, selected_flag)
			else
				ENABLE_BITFIELD(sex_pref_flags, selected_flag)
		if("setRoleHudIcon")
			var/icon_state = params["icon"]
			if(!(icon_state in list("None", "bottom", "top", "switch")))
				return FALSE
			sex_pref_role_hud_icon = icon_state
			user.update_sex_pref_role_hud_icon()
		if("setFreeuseHudIcon")
			var/icon_state = params["icon"]
			if(!(icon_state in list("None", "freeuse")))
				return FALSE
			sex_pref_freeuse_hud_icon = icon_state
			user.update_sex_pref_freeuse_hud_icon()
		else
			return FALSE

	if(!save_preferences())
		sex_pref_flags = old_sex_pref_flags
		sex_pref_role_hud_icon = old_hud_icon
		user.update_sex_pref_role_hud_icon()
		to_chat(user, span_warning("Your sex preferences could not be saved."))
	return TRUE
