/mob
	var/image/sex_pref_role_hud_overlay
	var/image/sex_pref_freeuse_hud_overlay

/mob/proc/update_sex_pref_role_hud_icon()
	var/image/shared_hud
	if(hud_list)
		shared_hud = hud_list[XENO_HUMAN_SHARED_HUD]
	if(sex_pref_role_hud_overlay)
		if(shared_hud)
			shared_hud.overlays -= sex_pref_role_hud_overlay
		sex_pref_role_hud_overlay = null
	if(!shared_hud)
		return
	var/icon_state = client?.prefs?.sex_pref_role_hud_icon
	if(!(icon_state in list("bottom", "top", "switch")))
		return
	var/icon_file = isxeno(src) ? 'ntf_modular/icons/mob/hud/xeno.dmi' : 'ntf_modular/icons/mob/hud/human.dmi'
	sex_pref_role_hud_overlay = image(icon_file, src, icon_state)
	shared_hud.overlays += sex_pref_role_hud_overlay

/mob/proc/update_sex_pref_freeuse_hud_icon()
	var/image/shared_hud
	if(hud_list)
		shared_hud = hud_list[XENO_HUMAN_SHARED_HUD]
	if(sex_pref_freeuse_hud_overlay)
		if(shared_hud)
			shared_hud.overlays -= sex_pref_freeuse_hud_overlay
		sex_pref_freeuse_hud_overlay = null
	if(!shared_hud)
		return
	var/icon_state = client?.prefs?.sex_pref_freeuse_hud_icon
	if(!(icon_state in list("freeuse")))
		return
	var/icon_file = isxeno(src) ? 'ntf_modular/icons/mob/hud/xeno.dmi' : 'ntf_modular/icons/mob/hud/human.dmi'
	sex_pref_freeuse_hud_overlay = image(icon_file, src, icon_state)
	shared_hud.overlays += sex_pref_freeuse_hud_overlay

/mob/proc/clear_sex_pref_role_hud_icon()
	if(!sex_pref_role_hud_overlay)
		return
	if(hud_list)
		var/image/shared_hud = hud_list[XENO_HUMAN_SHARED_HUD]
		if(shared_hud)
			shared_hud.overlays -= sex_pref_role_hud_overlay
	sex_pref_role_hud_overlay = null

/mob/proc/clear_sex_pref_freeuse_hud_icon()
	if(!sex_pref_freeuse_hud_overlay)
		return
	if(hud_list)
		var/image/shared_hud = hud_list[XENO_HUMAN_SHARED_HUD]
		if(shared_hud)
			shared_hud.overlays -= sex_pref_freeuse_hud_overlay
	sex_pref_freeuse_hud_overlay = null

/mob/living/verb/sex_prefs()
	set name = "Sex Prefs"
	set desc = "Open the sex preferences panel."
	set category = "IC"
	ui_interact(usr)

/mob/living/ui_state(mob/user)
	return GLOB.always_state

/mob/living/ui_interact(mob/user, datum/tgui/ui)
	if(user != src || !client?.prefs)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SexPrefs", "Sex Preferences")
		ui.open()

/mob/living/ui_data(mob/user)
	. = ..()
	var/list/sex_preferences_data = client?.prefs?.sex_preferences_ui_data()
	for(var/key in sex_preferences_data)
		.[key] = sex_preferences_data[key]

/mob/living/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/client/user_client = client
	if(usr != src || !user_client?.prefs)
		return FALSE

	if(!user_client.prefs.handle_sex_preferences_ui_action(src, action, params))
		return FALSE
	SStgui.update_uis(src)
	return TRUE
