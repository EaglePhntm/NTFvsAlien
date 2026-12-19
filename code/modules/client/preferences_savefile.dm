//This is the lowest supported version, anything below this is completely obsolete and the entire savefile will be wiped.
#define SAVEFILE_VERSION_MIN 38
//This is the current version, anything below this will attempt to update (if it's not obsolete)
//	You do not need to raise this if you are adding new values that have sane defaults.
//	Only raise this value when changing the meaning/format/name/layout of an existing value
//	where you would want the updater procs below to run
#define SAVEFILE_VERSION_MAX 46

/datum/preferences/proc/normalize_genital_style_and_size()
	var/list/sized_styles = list("sextuple_s", "sextuple", "sheath_s", "sheath", "quad_s", "quad", "pair_s", "pair")

	if(istext(genitalia_ass))
		for(var/style in sized_styles)
			if(findtext(genitalia_ass, "[style]_") == 1)
				genitalia_ass_size = text2num(copytext(genitalia_ass, length(style) + 2)) || genitalia_ass_size
				genitalia_ass = style
				break
		if(genitalia_ass == "pair_s")
			genitalia_ass = "pair"

	if(istext(genitalia_boobs))
		for(var/style in sized_styles)
			if(findtext(genitalia_boobs, "[style]_") == 1)
				genitalia_boobs_size = text2num(copytext(genitalia_boobs, length(style) + 2)) || genitalia_boobs_size
				genitalia_boobs = style
				break

	if(istext(genitalia_belly))
		var/belly_number = text2num(genitalia_belly)
		if(belly_number)
			genitalia_belly_size = belly_number
			genitalia_belly = "pair"
		else
			for(var/style in sized_styles)
				if(findtext(genitalia_belly, "[style]_") == 1)
					genitalia_belly_size = text2num(copytext(genitalia_belly, length(style) + 2)) || genitalia_belly_size
					genitalia_belly = style
					break
		if(genitalia_belly == "pair_s")
			genitalia_belly = "pair"

	if(istext(genitalia_testicles))
		for(var/style in sized_styles)
			if(findtext(genitalia_testicles, "[style]_") == 1)
				genitalia_testicles_size = text2num(copytext(genitalia_testicles, length(style) + 2)) || genitalia_testicles_size
				genitalia_testicles = style
				break
		if(genitalia_testicles == "pair_s")
			genitalia_testicles = "pair"
		if(genitalia_testicles == "sheath_s")
			genitalia_testicles = "sheath"

	if(istext(genitalia_cock))
		var/list/cock_styles = list("nondescript", "hemiknot", "barbknot", "tentacle", "knotted", "tapered", "flared", "human", "hemi")
		for(var/style in cock_styles)
			if(findtext(genitalia_cock, "[style]_") == 1)
				genitalia_cock_size = text2num(copytext(genitalia_cock, length(style) + 2)) || genitalia_cock_size
				genitalia_cock = style
				break

/datum/preferences/proc/normalize_cock_storage_state()
	if(genitalia_vagina == COCK_STORAGE_SLIT)
		if(!genitalia_cock_storage)
			genitalia_cock_storage = COCK_STORAGE_SLIT
		genitalia_vagina = initial(genitalia_vagina)
	genitalia_cock_storage = sanitize_inlist_assoc(genitalia_cock_storage, GLOB.possible_cock_storage, initial(genitalia_cock_storage))
	genitalia_cock_state = sanitize_inlist_assoc(genitalia_cock_state, GLOB.possible_cock_states, initial(genitalia_cock_state))
	if(!cock_style_supports_storage(genitalia_cock))
		genitalia_cock_storage = initial(genitalia_cock_storage)
	if((genitalia_cock_state in list(COCK_STATE_STORED, COCK_STATE_PARTIAL)) && !genitalia_cock_storage)
		genitalia_cock_state = COCK_STATE_FLACCID

/datum/preferences/proc/savefile_needs_update(savefile/S)
	var/savefile_version
	READ_FILE(S["version"], savefile_version)

	if(savefile_version < SAVEFILE_VERSION_MIN)
		S.dir.Cut()
		return -2
	if(savefile_version < SAVEFILE_VERSION_MAX)
		return savefile_version
	return -1

//should these procs get fairly long
//just increase SAVEFILE_VERSION_MIN so it's not as far behind
//SAVEFILE_VERSION_MAX and then delete any obsolete if clauses
//from these procs.
//This only really meant to avoid annoying frequent players
//if your savefile is 3 months out of date, then 'tough shit'.

/datum/preferences/proc/update_preferences(current_version, savefile/S)
	if(current_version < 39)
		key_bindings = deepCopyList(GLOB.hotkey_keybinding_list_by_key)
		parent.set_macros()
		to_chat(parent, span_userdanger("Empty keybindings, setting to default"))

	// Add missing keybindings for T L O M for when they were removed as defaults
	if(current_version < 42)
		var/list/missing_keybinds = list(
			"T" = "say",
			"M" = "me",
			"O" = "ooc",
			"L" = "looc",
		)
		for(var/key in missing_keybinds)
			var/kb_path = missing_keybinds[key]
			if(!(key in key_bindings) || !islist(key_bindings[key]))
				key_bindings[key] = list()
			if(!(kb_path in key_bindings[key]))
				key_bindings[key] += list(kb_path)

		to_chat(parent, span_userdanger("Forced keybindings for say (T), me (M), ooc (O), looc (L) have been applied."))

	// Reset the xeno crit health alerts to default
	if(current_version < 43)
		WRITE_FILE(S["mute_xeno_health_alert_messages"], TRUE)
		mute_xeno_health_alert_messages = TRUE
		to_chat(parent, span_userdanger("Preferences for Mute xeno health alert messages have been reverted to default settings; these are now muted. Go into Preferences and set Mute xeno health alert messages to No if you wish to get xeno critical health alerts."))
	if(current_version < 46)
		toggles_sound |= SOUND_WEATHER
		WRITE_FILE(S["toggles_sound"], toggles_sound)
		to_chat(parent, span_userdanger("Due to a fix, preferences for weather sound have been reverted to default settings; these are now ON. Go into Preferences and set sound toggles to OFF if you wish to not hear these sounds."))


//handles converting savefiles to new formats
//MAKE SURE YOU KEEP THIS UP TO DATE!
//If the sanity checks are capable of handling any issues. Only increase SAVEFILE_VERSION_MAX,
//this will mean that savefile_version will still be over SAVEFILE_VERSION_MIN, meaning
//this savefile update doesn't run everytime we load from the savefile.
//This is mainly for format changes, such as the bitflags in toggles changing order or something.
//if a file can't be updated, return FALSE to delete it and start again
//if a file was updated, return TRUE
/datum/preferences/proc/savefile_update(savefile/S)
	if(!isnum(savefile_version) || savefile_version < SAVEFILE_VERSION_MIN)	//lazily delete everything + additional files so they can be saved in the new format
		for(var/ckey in GLOB.preferences_datums)
			var/datum/preferences/D = GLOB.preferences_datums[ckey]
			if(D == src)
				var/delpath = "data/player_saves/[ckey[1]]/[ckey]/"
				if(delpath && fexists(delpath))
					fdel(delpath)
				break
		return FALSE

	if(savefile_version < 39)
		WRITE_FILE(S["toggles_gameplay"], toggles_gameplay)

	if(savefile_version < 41)
		WRITE_FILE(S["chat_on_map"], chat_on_map)
		WRITE_FILE(S["max_chat_length"], max_chat_length)
		WRITE_FILE(S["see_chat_non_mob"], see_chat_non_mob)

	if(savefile_version == 43)
		var/datum/loadout_manager/manager = load_loadout_manager()
		if(istype(manager))
			loadout_manager.loadouts_data = convert_loadouts_list(manager?.loadouts_data)

	if(savefile_version < 45) // merged sound_tts_blips and sound_tts
		var/used_blips = FALSE
		READ_FILE(S["sound_tts_blips"], used_blips)
		var/used_tts = TRUE
		READ_FILE(S["sound_tts"], used_tts)
		var/new_val = TTS_SOUND_ENABLED
		if(!used_tts)
			new_val = TTS_SOUND_OFF
		else if(used_blips)
			new_val = TTS_SOUND_BLIPS
		WRITE_FILE(S["sound_tts"], new_val)
		sound_tts = new_val


	savefile_version = SAVEFILE_VERSION_MAX
	save_preferences()
	return TRUE


/datum/preferences/proc/load_path(ckey, filename = "preferences.sav")
	ckey = ckey(ckey)
	if(!ckey)
		return
	path = "data/player_saves/[ckey[1]]/[ckey]/[filename]"

	savefile_version = SAVEFILE_VERSION_MAX

/datum/preferences/proc/load_preferences()
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"

	var/needs_update = savefile_needs_update(S)
	if(needs_update == -2)		//fatal, can't load any data
		return FALSE

	READ_FILE(S["version"], savefile_version)
	if(!savefile_version || !isnum(savefile_version) || savefile_version != SAVEFILE_VERSION_MAX)
		if(!savefile_update(S))
			savefile_version = SAVEFILE_VERSION_MAX
			save_preferences()
			save_character()
			save_keybinds()
			return FALSE

	READ_FILE(S["default_slot"], default_slot)
	READ_FILE(S["lastchangelog"], lastchangelog)
	READ_FILE(S["ooccolor"], ooccolor)

	READ_FILE(S["ui_style"], ui_style)
	READ_FILE(S["ui_style_color"], ui_style_color)
	READ_FILE(S["ui_style_alpha"], ui_style_alpha)

	READ_FILE(S["toggles_chat"], toggles_chat)
	READ_FILE(S["toggles_sound"], toggles_sound)
	READ_FILE(S["toggles_gameplay"], toggles_gameplay)
	READ_FILE(S["fullscreen_mode"], fullscreen_mode)
	READ_FILE(S["show_status_bar"], show_status_bar)
	READ_FILE(S["ambient_occlusion"], ambient_occlusion)
	READ_FILE(S["multiz_parallax"], multiz_parallax)
	READ_FILE(S["multiz_performance"], multiz_performance)
	READ_FILE(S["show_typing"], show_typing)
	READ_FILE(S["ghost_hud"], ghost_hud)
	READ_FILE(S["windowflashing"], windowflashing)
	READ_FILE(S["auto_fit_viewport"], auto_fit_viewport)
	READ_FILE(S["widescreenpref"], widescreenpref)
	READ_FILE(S["pixel_size"], pixel_size)
	READ_FILE(S["scaling_method"], scaling_method)
	READ_FILE(S["menuoptions"], menuoptions)
	READ_FILE(S["ignoring"], ignoring)
	READ_FILE(S["ghost_vision"], ghost_vision)
	READ_FILE(S["ghost_orbit"], ghost_orbit)
	READ_FILE(S["ghost_form"], ghost_form)
	READ_FILE(S["ghost_others"], ghost_others)
	READ_FILE(S["clientfps"], clientfps)
	READ_FILE(S["parallax"], parallax)
	READ_FILE(S["tooltips"], tooltips)
	READ_FILE(S["sound_tts"], sound_tts)
	READ_FILE(S["volume_tts"], volume_tts)
	READ_FILE(S["radio_tts_flags"], radio_tts_flags)
	READ_FILE(S["accessible_tgui_themes"], accessible_tgui_themes)
	READ_FILE(S["allow_being_shown_health_scan"], allow_being_shown_health_scan)
	READ_FILE(S["fast_mc_refresh"], fast_mc_refresh)
	READ_FILE(S["split_admin_tabs"], split_admin_tabs)
	READ_FILE(S["sex_pref_flags"], sex_pref_flags)
	READ_FILE(S["sex_pref_role_hud_icon"], sex_pref_role_hud_icon)
	READ_FILE(S["sex_pref_freeuse_hud_icon"], sex_pref_freeuse_hud_icon)
	READ_FILE(S["hear_ooc_anywhere_as_staff"], hear_ooc_anywhere_as_staff)

	READ_FILE(S["key_bindings"], key_bindings)
	READ_FILE(S["slot_draw_order"], slot_draw_order_pref)
	READ_FILE(S["custom_emotes"], custom_emotes)
	READ_FILE(S["favourite_decals"], favourite_decals)
	READ_FILE(S["chem_macros"], chem_macros)
	READ_FILE(S["status_toggle_flags"], status_toggle_flags)

	READ_FILE(S["toggle_bump_attacking"], toggle_bump_attacking)
	READ_FILE(S["mute_self_combat_messages"], mute_self_combat_messages)
	READ_FILE(S["mute_others_combat_messages"], mute_others_combat_messages)
	READ_FILE(S["mute_xeno_health_alert_messages"], mute_xeno_health_alert_messages)
	READ_FILE(S["show_xeno_rank"], show_xeno_rank)

	READ_FILE(S["stim_sequences"], stim_sequences)
	// Runechat options
	READ_FILE(S["chat_on_map"], chat_on_map)
	READ_FILE(S["max_chat_length"], max_chat_length)
	READ_FILE(S["see_chat_non_mob"], see_chat_non_mob)
	READ_FILE(S["see_rc_emotes"], see_rc_emotes)

	// Tgui options
	READ_FILE(S["tgui_lock"], tgui_lock)
	READ_FILE(S["ui_scale"], ui_scale)
	READ_FILE(S["tgui_input"], tgui_input)
	READ_FILE(S["tgui_input_big_buttons"], tgui_input_big_buttons)
	READ_FILE(S["tgui_input_buttons_swap"], tgui_input_buttons_swap)

	//try to fix any outdated data if necessary
	if(needs_update >= 0)
		update_preferences(needs_update, S)		//needs_update = savefile_version if we need an update (positive integer)

	default_slot = sanitize_integer(default_slot, 1, MAX_SAVE_SLOTS, initial(default_slot))
	lastchangelog = sanitize_text(lastchangelog, initial(lastchangelog))
	ooccolor = sanitize_hexcolor(ooccolor, 6, TRUE, initial(ooccolor))
	be_special = sanitize_integer(be_special, NONE, MAX_BITFLAG, initial(be_special))

	ui_style = sanitize_inlist(ui_style, UI_STYLES, initial(ui_style))
	ui_style_color = sanitize_hexcolor(ui_style_color, 6, TRUE, initial(ui_style_color))
	ui_style_alpha = sanitize_integer(ui_style_alpha, 0, 255, initial(ui_style_alpha))

	toggles_chat = sanitize_integer(toggles_chat, NONE, MAX_BITFLAG, initial(toggles_chat))
	toggles_sound = sanitize_integer(toggles_sound, NONE, MAX_BITFLAG, initial(toggles_sound))
	toggles_gameplay = sanitize_integer(toggles_gameplay, NONE, MAX_BITFLAG, initial(toggles_gameplay))
	fullscreen_mode = sanitize_integer(fullscreen_mode, FALSE, TRUE, initial(fullscreen_mode))
	show_status_bar = sanitize_integer(show_status_bar, FALSE, TRUE, initial(show_status_bar))
	ambient_occlusion = sanitize_integer(ambient_occlusion, FALSE, TRUE, initial(ambient_occlusion))
	multiz_parallax = sanitize_integer(multiz_parallax, FALSE, TRUE, initial(multiz_parallax))
	multiz_performance = sanitize_integer(multiz_performance, MULTIZ_PERFORMANCE_DISABLE, MAX_EXPECTED_Z_DEPTH - 1, initial(multiz_performance))
	show_typing = sanitize_integer(show_typing, FALSE, TRUE, initial(show_typing))
	ghost_hud = sanitize_integer(ghost_hud, NONE, MAX_BITFLAG, initial(ghost_hud))
	windowflashing = sanitize_integer(windowflashing, FALSE, TRUE, initial(windowflashing))
	auto_fit_viewport = sanitize_integer(auto_fit_viewport, FALSE, TRUE, initial(auto_fit_viewport))
	widescreenpref = sanitize_integer(widescreenpref, FALSE, TRUE, initial(widescreenpref))
	pixel_size = sanitize_float(pixel_size, PIXEL_SCALING_AUTO, PIXEL_SCALING_3X, 0.5, initial(pixel_size))
	scaling_method = sanitize_text(scaling_method, initial(scaling_method))
	ignoring = SANITIZE_LIST(ignoring)
	ghost_vision = sanitize_integer(ghost_vision, FALSE, TRUE, initial(ghost_vision))
	ghost_orbit = sanitize_inlist(ghost_orbit, GLOB.ghost_orbits, initial(ghost_orbit))
	ghost_form = sanitize_inlist_assoc(ghost_form, GLOB.ghost_forms, initial(ghost_form))
	ghost_others = sanitize_inlist(ghost_others, GLOB.ghost_others_options, initial(ghost_others))
	clientfps = sanitize_integer(clientfps, 0, 240, initial(clientfps))
	parallax = sanitize_integer(parallax, PARALLAX_INSANE, PARALLAX_DISABLE, null)
	tooltips = sanitize_integer(tooltips, FALSE, TRUE, initial(tooltips))
	sound_tts = sanitize_inlist(sound_tts, GLOB.all_tts_options, initial(sound_tts))
	volume_tts = sanitize_integer(volume_tts, 1, 100, initial(volume_tts))
	radio_tts_flags = sanitize_bitfield(radio_tts_flags, GLOB.all_radio_tts_options, (RADIO_TTS_SL | RADIO_TTS_SQUAD | RADIO_TTS_COMMAND | RADIO_TTS_HIVEMIND))
	accessible_tgui_themes = sanitize_integer(accessible_tgui_themes, FALSE, TRUE, initial(accessible_tgui_themes))
	allow_being_shown_health_scan = sanitize_integer(allow_being_shown_health_scan, FALSE, TRUE, initial(allow_being_shown_health_scan))

	key_bindings = sanitize_islist(key_bindings, list())
	if (!length(key_bindings))
		key_bindings = deepCopyList(GLOB.hotkey_keybinding_list_by_key)

	custom_emotes = sanitize_is_full_emote_list(custom_emotes)
	chem_macros = sanitize_islist(chem_macros, list())
	quick_equip = sanitize_islist(quick_equip, QUICK_EQUIP_ORDER, MAX_QUICK_EQUIP_SLOTS, TRUE, VALID_EQUIP_SLOTS)
	favourite_decals = sanitize_islist(favourite_decals, list())
	slot_draw_order_pref = sanitize_islist(slot_draw_order_pref, SLOT_DRAW_ORDER, length(SLOT_DRAW_ORDER), TRUE, SLOT_DRAW_ORDER)
	status_toggle_flags = sanitize_integer(status_toggle_flags, NONE, MAX_BITFLAG, initial(status_toggle_flags))
	sex_pref_role_hud_icon = sanitize_inlist(sex_pref_role_hud_icon, list("None", "bottom", "top", "switch"), initial(sex_pref_role_hud_icon))
	sex_pref_freeuse_hud_icon = sanitize_inlist(sex_pref_freeuse_hud_icon, list("None", "freeuse"), initial(sex_pref_freeuse_hud_icon))

	toggle_bump_attacking = sanitize_integer(toggle_bump_attacking, FALSE, TRUE, initial(toggle_bump_attacking))
	mute_self_combat_messages = sanitize_integer(mute_self_combat_messages, FALSE, TRUE, initial(mute_self_combat_messages))
	mute_others_combat_messages = sanitize_integer(mute_others_combat_messages, FALSE, TRUE, initial(mute_others_combat_messages))
	mute_xeno_health_alert_messages = sanitize_integer(mute_xeno_health_alert_messages, FALSE, TRUE, initial(mute_xeno_health_alert_messages))
	show_xeno_rank = sanitize_integer(show_xeno_rank, FALSE, TRUE, initial(show_xeno_rank))

	stim_sequences = sanitize_islist(stim_sequences, list())
	for(var/spell_sequence in stim_sequences)
		stim_sequences[spell_sequence] = sanitize_islist(stim_sequences[spell_sequence], list(), null, TRUE, GLOB.stim_type_lookup)

	chat_on_map = sanitize_integer(chat_on_map, FALSE, TRUE, initial(chat_on_map))
	max_chat_length = sanitize_integer(max_chat_length, 1, CHAT_MESSAGE_MAX_LENGTH, initial(max_chat_length))
	see_chat_non_mob = sanitize_integer(see_chat_non_mob, FALSE, TRUE, initial(see_chat_non_mob))
	see_rc_emotes = sanitize_integer(see_rc_emotes, FALSE, TRUE, initial(see_rc_emotes))

	tgui_lock = sanitize_integer(tgui_lock, FALSE, TRUE, initial(tgui_lock))
	ui_scale = sanitize_integer(ui_scale, FALSE, TRUE, initial(ui_scale))
	tgui_input = sanitize_integer(tgui_input, FALSE, TRUE, initial(tgui_input))
	tgui_input_big_buttons = sanitize_integer(tgui_input_big_buttons, FALSE, TRUE, initial(tgui_input_big_buttons))
	tgui_input_buttons_swap = sanitize_integer(tgui_input_buttons_swap, FALSE, TRUE, initial(tgui_input_buttons_swap))

	fast_mc_refresh = sanitize_integer(fast_mc_refresh, FALSE, TRUE, initial(fast_mc_refresh))
	split_admin_tabs = sanitize_integer(split_admin_tabs, FALSE, TRUE, initial(split_admin_tabs))
	hear_ooc_anywhere_as_staff = sanitize_integer(hear_ooc_anywhere_as_staff, FALSE, TRUE, initial(hear_ooc_anywhere_as_staff))
	return TRUE


/datum/preferences/proc/save_preferences()
	if(!path)
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"

	try
		WRITE_FILE(S["savefile_write_test"], "lebowskilebowski")
	catch
		to_chat(parent, span_warning("Writing to the savefile failed, please try again."))
		return FALSE

	WRITE_FILE(S["version"], savefile_version)

	default_slot = sanitize_integer(default_slot, 1, MAX_SAVE_SLOTS, initial(default_slot))
	lastchangelog = sanitize_text(lastchangelog, initial(lastchangelog))
	ooccolor = sanitize_hexcolor(ooccolor, 6, TRUE, initial(ooccolor))

	ui_style = sanitize_inlist(ui_style, UI_STYLES, initial(ui_style))
	ui_style_color = sanitize_hexcolor(ui_style_color, 6, TRUE, initial(ui_style_color))
	ui_style_alpha = sanitize_integer(ui_style_alpha, 0, 255, initial(ui_style_alpha))

	toggles_chat = sanitize_integer(toggles_chat, NONE, MAX_BITFLAG, initial(toggles_chat))
	toggles_sound = sanitize_integer(toggles_sound, NONE, MAX_BITFLAG, initial(toggles_sound))
	toggles_gameplay = sanitize_integer(toggles_gameplay, NONE, MAX_BITFLAG, initial(toggles_gameplay))
	fullscreen_mode = sanitize_integer(fullscreen_mode, FALSE, TRUE, initial(fullscreen_mode))
	show_status_bar = sanitize_integer(show_status_bar, FALSE, TRUE, initial(show_status_bar))
	ambient_occlusion = sanitize_integer(ambient_occlusion, FALSE, TRUE, initial(ambient_occlusion))
	multiz_parallax = sanitize_integer(multiz_parallax, FALSE, TRUE, initial(multiz_parallax))
	multiz_performance = sanitize_integer(multiz_performance, MULTIZ_PERFORMANCE_DISABLE, MAX_EXPECTED_Z_DEPTH - 1, initial(multiz_performance))
	show_typing = sanitize_integer(show_typing, FALSE, TRUE, initial(show_typing))
	ghost_hud = sanitize_integer(ghost_hud, NONE, MAX_BITFLAG, initial(ghost_hud))
	windowflashing = sanitize_integer(windowflashing, FALSE, TRUE, initial(windowflashing))
	auto_fit_viewport = sanitize_integer(auto_fit_viewport, FALSE, TRUE, initial(auto_fit_viewport))
	widescreenpref = sanitize_integer(widescreenpref, FALSE, TRUE, initial(widescreenpref))
	pixel_size = sanitize_float(pixel_size, PIXEL_SCALING_AUTO, PIXEL_SCALING_3X, 0.5, initial(pixel_size))
	scaling_method = sanitize_text(scaling_method, initial(scaling_method))
	ignoring = SANITIZE_LIST(ignoring)
	chem_macros = sanitize_islist(chem_macros, list())
	ghost_vision = sanitize_integer(ghost_vision, FALSE, TRUE, initial(ghost_vision))
	ghost_orbit = sanitize_inlist(ghost_orbit, GLOB.ghost_orbits, initial(ghost_orbit))
	ghost_form = sanitize_inlist_assoc(ghost_form, GLOB.ghost_forms, initial(ghost_form))
	ghost_others = sanitize_inlist(ghost_others, GLOB.ghost_others_options, initial(ghost_others))
	clientfps = sanitize_integer(clientfps, 0, 240, initial(clientfps))
	parallax = sanitize_integer(parallax, PARALLAX_INSANE, PARALLAX_DISABLE, null)
	tooltips = sanitize_integer(tooltips, FALSE, TRUE, initial(tooltips))
	sound_tts = sanitize_inlist(sound_tts, GLOB.all_tts_options, initial(sound_tts))
	volume_tts = sanitize_integer(volume_tts, 1, 100, initial(volume_tts))
	radio_tts_flags = sanitize_bitfield(radio_tts_flags, GLOB.all_radio_tts_options, (RADIO_TTS_SL | RADIO_TTS_SQUAD | RADIO_TTS_COMMAND | RADIO_TTS_HIVEMIND))

	toggle_bump_attacking = sanitize_integer(toggle_bump_attacking, FALSE, TRUE, initial(toggle_bump_attacking))
	mute_self_combat_messages = sanitize_integer(mute_self_combat_messages, FALSE, TRUE, initial(mute_self_combat_messages))
	mute_others_combat_messages = sanitize_integer(mute_others_combat_messages, FALSE, TRUE, initial(mute_others_combat_messages))
	mute_xeno_health_alert_messages = sanitize_integer(mute_xeno_health_alert_messages, FALSE, TRUE, initial(mute_xeno_health_alert_messages))
	show_xeno_rank = sanitize_integer(show_xeno_rank, FALSE, TRUE, initial(show_xeno_rank))
	favourite_decals = sanitize_islist(favourite_decals, list())
	slot_draw_order_pref = sanitize_islist(slot_draw_order_pref, SLOT_DRAW_ORDER, length(SLOT_DRAW_ORDER), TRUE, SLOT_DRAW_ORDER)
	status_toggle_flags = sanitize_integer(status_toggle_flags, NONE, MAX_BITFLAG, initial(status_toggle_flags))
	sex_pref_role_hud_icon = sanitize_inlist(sex_pref_role_hud_icon, list("None", "bottom", "top", "switch"), initial(sex_pref_role_hud_icon))
	sex_pref_freeuse_hud_icon = sanitize_inlist(sex_pref_freeuse_hud_icon, list("None", "freeuse"), initial(sex_pref_freeuse_hud_icon))


	stim_sequences = sanitize_islist(stim_sequences, list())
	for(var/spell_sequence in stim_sequences)
		stim_sequences[spell_sequence] = sanitize_islist(stim_sequences[spell_sequence], list(), null, TRUE, GLOB.stim_type_lookup)

	// Runechat
	chat_on_map = sanitize_integer(chat_on_map, FALSE, TRUE, initial(chat_on_map))
	max_chat_length = sanitize_integer(max_chat_length, 1, CHAT_MESSAGE_MAX_LENGTH, initial(max_chat_length))
	see_chat_non_mob = sanitize_integer(see_chat_non_mob, FALSE, TRUE, initial(see_chat_non_mob))
	see_rc_emotes = sanitize_integer(see_rc_emotes, FALSE, TRUE, initial(see_rc_emotes))

	tgui_lock = sanitize_integer(tgui_lock, FALSE, TRUE, initial(tgui_lock))
	ui_scale = sanitize_integer(ui_scale, FALSE, TRUE, initial(ui_scale))
	tgui_input = sanitize_integer(tgui_input, FALSE, TRUE, initial(tgui_input))
	tgui_input_big_buttons = sanitize_integer(tgui_input_big_buttons, FALSE, TRUE, initial(tgui_input_big_buttons))
	tgui_input_buttons_swap = sanitize_integer(tgui_input_buttons_swap, FALSE, TRUE, initial(tgui_input_buttons_swap))

	// Admin
	fast_mc_refresh = sanitize_integer(fast_mc_refresh, FALSE, TRUE, initial(fast_mc_refresh))
	split_admin_tabs = sanitize_integer(split_admin_tabs, FALSE, TRUE, initial(split_admin_tabs))
	hear_ooc_anywhere_as_staff = sanitize_integer(hear_ooc_anywhere_as_staff, FALSE, TRUE, initial(hear_ooc_anywhere_as_staff))

	WRITE_FILE(S["default_slot"], default_slot)
	WRITE_FILE(S["lastchangelog"], lastchangelog)
	WRITE_FILE(S["ooccolor"], ooccolor)

	WRITE_FILE(S["ui_style"], ui_style)
	WRITE_FILE(S["ui_style_color"], ui_style_color)
	WRITE_FILE(S["ui_style_alpha"], ui_style_alpha)

	WRITE_FILE(S["toggles_chat"], toggles_chat)
	WRITE_FILE(S["toggles_sound"], toggles_sound)
	WRITE_FILE(S["toggles_gameplay"], toggles_gameplay)
	WRITE_FILE(S["fullscreen_mode"], fullscreen_mode)
	WRITE_FILE(S["show_status_bar"], show_status_bar)
	WRITE_FILE(S["ambient_occlusion"], ambient_occlusion)
	WRITE_FILE(S["multiz_parallax"], multiz_parallax)
	WRITE_FILE(S["multiz_performance"], multiz_performance)
	WRITE_FILE(S["show_typing"], show_typing)
	WRITE_FILE(S["ghost_hud"], ghost_hud)
	WRITE_FILE(S["windowflashing"], windowflashing)
	WRITE_FILE(S["auto_fit_viewport"], auto_fit_viewport)
	WRITE_FILE(S["widescreenpref"], widescreenpref)
	WRITE_FILE(S["pixel_size"], pixel_size)
	WRITE_FILE(S["scaling_method"], scaling_method)
	WRITE_FILE(S["menuoptions"], menuoptions)
	WRITE_FILE(S["ignoring"], ignoring)
	WRITE_FILE(S["chem_macros"], chem_macros)
	WRITE_FILE(S["ghost_vision"], ghost_vision)
	WRITE_FILE(S["ghost_orbit"], ghost_orbit)
	WRITE_FILE(S["ghost_form"], ghost_form)
	WRITE_FILE(S["ghost_others"], ghost_others)
	WRITE_FILE(S["clientfps"], clientfps)
	WRITE_FILE(S["parallax"], parallax)
	WRITE_FILE(S["tooltips"], tooltips)
	WRITE_FILE(S["sound_tts"], sound_tts)
	WRITE_FILE(S["volume_tts"], volume_tts)
	WRITE_FILE(S["radio_tts_flags"], radio_tts_flags)
	WRITE_FILE(S["accessible_tgui_themes"], accessible_tgui_themes)
	WRITE_FILE(S["allow_being_shown_health_scan"], allow_being_shown_health_scan)
	WRITE_FILE(S["favourite_decals"], favourite_decals)
	WRITE_FILE(S["slot_draw_order"], slot_draw_order_pref)
	WRITE_FILE(S["status_toggle_flags"], status_toggle_flags)
	WRITE_FILE(S["sex_pref_flags"], sex_pref_flags)
	WRITE_FILE(S["sex_pref_role_hud_icon"], sex_pref_role_hud_icon)
	WRITE_FILE(S["sex_pref_freeuse_hud_icon"], sex_pref_freeuse_hud_icon)

	WRITE_FILE(S["toggle_bump_attacking"], toggle_bump_attacking)
	WRITE_FILE(S["mute_self_combat_messages"], mute_self_combat_messages)
	WRITE_FILE(S["mute_others_combat_messages"], mute_others_combat_messages)
	WRITE_FILE(S["mute_xeno_health_alert_messages"], mute_xeno_health_alert_messages)
	WRITE_FILE(S["show_xeno_rank"], show_xeno_rank)

	WRITE_FILE(S["stim_sequences"], stim_sequences)

	// Runechat options
	WRITE_FILE(S["chat_on_map"], chat_on_map)
	WRITE_FILE(S["max_chat_length"], max_chat_length)
	WRITE_FILE(S["see_chat_non_mob"], see_chat_non_mob)
	WRITE_FILE(S["see_rc_emotes"], see_rc_emotes)

	// Tgui options
	WRITE_FILE(S["tgui_lock"], tgui_lock)
	WRITE_FILE(S["ui_scale"], ui_scale)
	WRITE_FILE(S["tgui_input"], tgui_input)
	WRITE_FILE(S["tgui_input_big_buttons"], tgui_input_big_buttons)
	WRITE_FILE(S["tgui_input_buttons_swap"], tgui_input_buttons_swap)

	// Admin options
	WRITE_FILE(S["fast_mc_refresh"], fast_mc_refresh)
	WRITE_FILE(S["split_admin_tabs"], split_admin_tabs)
	WRITE_FILE(S["hear_ooc_anywhere_as_staff"], hear_ooc_anywhere_as_staff)

	return TRUE

/datum/preferences/proc/save_keybinds()
	if(!path)
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"
	key_bindings = sanitize_islist(key_bindings, list())
	custom_emotes = sanitize_is_full_emote_list(custom_emotes)
	WRITE_FILE(S["key_bindings"], key_bindings)
	WRITE_FILE(S["custom_emotes"], custom_emotes)

/datum/preferences/proc/delete_character(slot)
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"
	slot = sanitize_integer(slot, 1, MAX_SAVE_SLOTS, default_slot)
	default_slot = slot
	WRITE_FILE(S["default_slot"], slot)
	S.dir.Remove("character[slot]")
	return TRUE

/datum/preferences/proc/load_character(slot)
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/"
	if(!slot)
		slot = default_slot
	slot = sanitize_integer(slot, 1, MAX_SAVE_SLOTS, initial(default_slot))
	if(slot != default_slot)
		WRITE_FILE(S["default_slot"], slot)
		default_slot = slot
	S.cd = "/character[slot]"

	READ_FILE(S["be_special"], be_special)

	READ_FILE(S["synthetic_name"], synthetic_name)
	READ_FILE(S["synthetic_type"], synthetic_type)
	READ_FILE(S["synthetic_body_base"], synthetic_body_base)
	READ_FILE(S["robot_type"], robot_type)
	READ_FILE(S["robot_body_base"], robot_body_base)
	READ_FILE(S["robot_head_base"], robot_head_base)
	READ_FILE(S["custom_supersoldier_parts"], custom_supersoldier_parts)
	READ_FILE(S["supersoldier_body_base"], supersoldier_body_base)
	READ_FILE(S["supersoldier_head_base"], supersoldier_head_base)
	READ_FILE(S["xeno_name"], xeno_name)
	READ_FILE(S["ai_name"], ai_name)

	READ_FILE(S["real_name"], real_name)
	READ_FILE(S["random_name"], random_name)
	READ_FILE(S["gender"], gender)
	READ_FILE(S["physique"], physique)
	READ_FILE(S["age"], age)
	READ_FILE(S["species"], species)
	READ_FILE(S["ethnicity"], ethnicity)
	READ_FILE(S["human_body_style"], human_body_style)
	READ_FILE(S["good_eyesight"], good_eyesight)
	READ_FILE(S["preferred_squad"], preferred_squad)
	READ_FILE(S["preferred_squad_som"], preferred_squad_som)
	READ_FILE(S["alternate_option"], alternate_option)
	READ_FILE(S["job_preferences"], job_preferences)
	READ_FILE(S["quick_equip"], quick_equip)
	READ_FILE(S["gear"], gear)
	//READ_FILE(S["underwear"], underwear)
	//READ_FILE(S["undershirt"], undershirt)
	READ_FILE(S["backpack"], backpack)

	READ_FILE(S["h_style"], h_style)
	READ_FILE(S["r_hair"], r_hair)
	READ_FILE(S["g_hair"], g_hair)
	READ_FILE(S["b_hair"], b_hair)
	READ_FILE(S["hair_emissive"], hair_emissive)

	READ_FILE(S["grad_style"], grad_style)
	READ_FILE(S["r_grad"], r_grad)
	READ_FILE(S["g_grad"], g_grad)
	READ_FILE(S["b_grad"], b_grad)

	READ_FILE(S["f_style"], f_style)
	READ_FILE(S["r_facial"], r_facial)
	READ_FILE(S["g_facial"], g_facial)
	READ_FILE(S["b_facial"], b_facial)

	READ_FILE(S["r_eyes"], r_eyes)
	READ_FILE(S["g_eyes"], g_eyes)
	READ_FILE(S["b_eyes"], b_eyes)
	READ_FILE(S["eye_emissive"], eye_emissive)
	READ_FILE(S["quad_eyes"], quad_eyes)
	READ_FILE(S["quad_eyes_offset"], quad_eyes_offset)
	READ_FILE(S["quad_eyes_offset_width"], quad_eyes_offset_width)
	READ_FILE(S["body_color"], body_color)

	READ_FILE(S["moth_wings"], moth_wings)
	READ_FILE(S["allow_mismatched_parts"], allow_mismatched_parts)
	READ_FILE(S["use_genital_size_controls"], use_genital_size_controls)
	READ_FILE(S["allow_emissives"], allow_emissives)

	READ_FILE(S["tail"], tail)
	READ_FILE(S["tail_color"], tail_color)
	READ_FILE(S["tail_color_secondary"], tail_color_secondary)
	READ_FILE(S["tail_color_tertiary"], tail_color_tertiary)
	READ_FILE(S["tail_emissive"], tail_emissive)
	READ_FILE(S["snout"], snout)
	READ_FILE(S["snout_color"], snout_color)
	READ_FILE(S["snout_color_secondary"], snout_color_secondary)
	READ_FILE(S["snout_color_tertiary"], snout_color_tertiary)
	READ_FILE(S["snout_emissive"], snout_emissive)
	READ_FILE(S["ears"], ears)
	READ_FILE(S["ears_color"], ears_color)
	READ_FILE(S["ears_color_secondary"], ears_color_secondary)
	READ_FILE(S["ears_color_tertiary"], ears_color_tertiary)
	READ_FILE(S["ears_emissive"], ears_emissive)
	READ_FILE(S["horns"], horns)
	READ_FILE(S["horns_color"], horns_color)
	READ_FILE(S["horns_color_secondary"], horns_color_secondary)
	READ_FILE(S["horns_color_tertiary"], horns_color_tertiary)
	READ_FILE(S["horns_emissive"], horns_emissive)
	READ_FILE(S["wings"], wings)
	READ_FILE(S["wings_color"], wings_color)
	READ_FILE(S["wings_color_secondary"], wings_color_secondary)
	READ_FILE(S["wings_color_tertiary"], wings_color_tertiary)
	READ_FILE(S["wings_emissive"], wings_emissive)
	READ_FILE(S["synth_antenna"], synth_antenna)
	READ_FILE(S["synth_antenna_color"], synth_antenna_color)
	READ_FILE(S["synth_antenna_color_secondary"], synth_antenna_color_secondary)
	READ_FILE(S["synth_antenna_color_tertiary"], synth_antenna_color_tertiary)
	READ_FILE(S["synth_antenna_emissive"], synth_antenna_emissive)
	READ_FILE(S["fluff"], fluff)
	READ_FILE(S["fluff_color"], fluff_color)
	READ_FILE(S["fluff_color_secondary"], fluff_color_secondary)
	READ_FILE(S["fluff_color_tertiary"], fluff_color_tertiary)
	READ_FILE(S["fluff_emissive"], fluff_emissive)
	READ_FILE(S["taur_body"], taur_body)
	READ_FILE(S["taur_body_color"], taur_body_color)
	READ_FILE(S["taur_body_color_secondary"], taur_body_color_secondary)
	READ_FILE(S["taur_body_color_tertiary"], taur_body_color_tertiary)
	READ_FILE(S["taur_body_emissive"], taur_body_emissive)
	READ_FILE(S["xenodorsal"], xenodorsal)
	READ_FILE(S["xenodorsal_color"], xenodorsal_color)
	READ_FILE(S["xenodorsal_emissive"], xenodorsal_emissive)
	READ_FILE(S["xenohead"], xenohead)
	READ_FILE(S["xenohead_color"], xenohead_color)
	READ_FILE(S["xenohead_color_secondary"], xenohead_color_secondary)
	READ_FILE(S["xenohead_color_tertiary"], xenohead_color_tertiary)
	READ_FILE(S["xenohead_emissive"], xenohead_emissive)
	READ_FILE(S["digitigrade_legs"], digitigrade_legs)
	READ_FILE(S["body_markings"], body_markings)
	READ_FILE(S["citizenship"], citizenship)
	READ_FILE(S["blood_type"], blood_type)
	READ_FILE(S["blood_color"], blood_color)
	READ_FILE(S["religion"], religion)

	READ_FILE(S["tts_voice"], tts_voice)
	READ_FILE(S["tts_pitch"], tts_pitch)

	READ_FILE(S["med_record"], med_record)
	READ_FILE(S["sec_record"], sec_record)
	READ_FILE(S["gen_record"], gen_record)
	READ_FILE(S["exploit_record"], exploit_record)
	READ_FILE(S["flavor_text"], flavor_text)

	READ_FILE(S["xeno_desc"], xeno_desc)
	READ_FILE(S["profile_pic"], profile_pic)
	READ_FILE(S["nsfwprofile_pic"], nsfwprofile_pic)
	READ_FILE(S["xenoprofile_pic"], xenoprofile_pic)
	READ_FILE(S["xenogender"], xenogender)
	READ_FILE(S["genitalia_ass"], genitalia_ass)
	READ_FILE(S["genitalia_ass_size"], genitalia_ass_size)
	READ_FILE(S["genitalia_ass_color"], genitalia_ass_color)
	READ_FILE(S["genitalia_ass_emissive"], genitalia_ass_emissive)
	READ_FILE(S["genitalia_boobs"], genitalia_boobs)
	READ_FILE(S["genitalia_boobs_size"], genitalia_boobs_size)
	READ_FILE(S["genitalia_boobs_color"], genitalia_boobs_color)
	READ_FILE(S["genitalia_boobs_color_secondary"], genitalia_boobs_color_secondary)
	READ_FILE(S["genitalia_boobs_emissive"], genitalia_boobs_emissive)
	READ_FILE(S["genitalia_cock"], genitalia_cock)
	READ_FILE(S["genitalia_cock_size"], genitalia_cock_size)
	READ_FILE(S["genitalia_cock_storage"], genitalia_cock_storage)
	READ_FILE(S["genitalia_cock_state"], genitalia_cock_state)
	READ_FILE(S["genitalia_cock_color"], genitalia_cock_color)
	READ_FILE(S["genitalia_cock_color_secondary"], genitalia_cock_color_secondary)
	READ_FILE(S["genitalia_cock_emissive"], genitalia_cock_emissive)
	READ_FILE(S["genitalia_vagina"], genitalia_vagina)
	READ_FILE(S["genitalia_vagina_color"], genitalia_vagina_color)
	READ_FILE(S["genitalia_vagina_emissive"], genitalia_vagina_emissive)
	READ_FILE(S["genitalia_belly"], genitalia_belly)
	READ_FILE(S["genitalia_belly_size"], genitalia_belly_size)
	READ_FILE(S["genitalia_belly_color"], genitalia_belly_color)
	READ_FILE(S["genitalia_belly_emissive"], genitalia_belly_emissive)
	READ_FILE(S["genitalia_testicles"], genitalia_testicles)
	READ_FILE(S["genitalia_testicles_size"], genitalia_testicles_size)
	READ_FILE(S["genitalia_testicles_color"], genitalia_testicles_color)
	READ_FILE(S["genitalia_testicles_color_secondary"], genitalia_testicles_color_secondary)
	READ_FILE(S["genitalia_testicles_emissive"], genitalia_testicles_emissive)
	READ_FILE(S["xeno_edible_jelly_name"], xeno_edible_jelly_name)
	READ_FILE(S["r_jelly"], r_jelly)
	READ_FILE(S["g_jelly"], g_jelly)
	READ_FILE(S["b_jelly"], b_jelly)
	READ_FILE(S["xeno_edible_jelly_desc"], xeno_edible_jelly_desc)
	READ_FILE(S["xeno_edible_jelly_flavors"], xeno_edible_jelly_flavors)

	READ_FILE(S["metadata"], metadata)
	READ_FILE(S["metadata_likes"], metadata_likes)
	READ_FILE(S["metadata_dislikes"], metadata_dislikes)
	READ_FILE(S["metadata_maybes"], metadata_maybes)
	READ_FILE(S["metadata_favs"], metadata_favs)
	READ_FILE(S["metadata_ooc_style"], metadata_ooc_style)

	be_special = sanitize_integer(be_special, NONE, MAX_BITFLAG, initial(be_special))

	synthetic_name = reject_bad_name(synthetic_name, TRUE)
	synthetic_type = sanitize_inlist(synthetic_type, SYNTH_TYPES, initial(synthetic_type))
	synthetic_body_base = sanitize_inlist(synthetic_body_base, SYNTHETIC_BODY_BASES, initial(synthetic_body_base))
	robot_type = sanitize_inlist(robot_type, ROBOT_TYPES, initial(robot_type))
	robot_body_base = sanitize_inlist(robot_body_base, ROBOT_BODY_BASES, initial(robot_body_base))
	robot_head_base = sanitize_inlist(robot_head_base, ROBOT_HEAD_BASES, initial(robot_head_base))
	custom_supersoldier_parts = sanitize_integer(custom_supersoldier_parts, FALSE, TRUE, initial(custom_supersoldier_parts))
	supersoldier_body_base = sanitize_inlist(supersoldier_body_base, SUPERSOLDIER_BODY_BASES, initial(supersoldier_body_base))
	supersoldier_head_base = sanitize_inlist(supersoldier_head_base, SUPERSOLDIER_HEAD_BASES, initial(supersoldier_head_base))
	xeno_name = reject_bad_name(xeno_name)
	xeno_edible_jelly_name = reject_bad_name(xeno_edible_jelly_name)
	ai_name = reject_bad_name(ai_name, TRUE)

	real_name = reject_bad_name(real_name, TRUE)
	random_name = sanitize_integer(random_name, TRUE, TRUE, initial(random_name))
	gender = sanitize_gender(gender, TRUE, TRUE)
	physique = sanitize_gender(physique, FALSE, FALSE, USE_GENDER)
	age = sanitize_integer(age, AGE_MIN, AGE_MAX, initial(age))
	species = sanitize_inlist(species, GLOB.all_species, initial(species))
	ethnicity = sanitize_ethnicity(ethnicity)
	human_body_style = sanitize_inlist(human_body_style, list(HUMAN_BODY_STYLE_SPLURT, HUMAN_BODY_STYLE_TGMC), initial(human_body_style))
	good_eyesight = sanitize_integer(good_eyesight, FALSE, TRUE, initial(good_eyesight))
	preferred_squad = sanitize_inlist(preferred_squad, SELECTABLE_SQUADS, initial(preferred_squad))
	preferred_squad_som = sanitize_inlist(preferred_squad_som, SELECTABLE_SQUADS_SOM, initial(preferred_squad_som))
	alternate_option = sanitize_integer(alternate_option, 0, 2, initial(alternate_option))
	job_preferences = SANITIZE_LIST(job_preferences)
	quick_equip = sanitize_islist(quick_equip, QUICK_EQUIP_ORDER, MAX_QUICK_EQUIP_SLOTS, TRUE, VALID_EQUIP_SLOTS)
	slot_draw_order_pref = sanitize_islist(slot_draw_order_pref, SLOT_DRAW_ORDER, length(SLOT_DRAW_ORDER), TRUE, SLOT_DRAW_ORDER)
	for(var/quick_equip_slots in quick_equip)
		quick_equip_slots = sanitize_inlist(quick_equip_slots, SLOT_DRAW_ORDER[quick_equip], quick_equip_slots)
	gear = sanitize_islist(gear, default = list(), check_valid = TRUE, possible_input_list = GLOB.gear_datums)
	// NTF EDIT START
	//if(gender == MALE)
	//	underwear = sanitize_integer(underwear, 1, length(GLOB.underwear_m), initial(underwear))
	//	undershirt = sanitize_integer(undershirt, 1, length(GLOB.undershirt_m), initial(undershirt))
	//else
	//	underwear = sanitize_integer(underwear, 1, length(GLOB.underwear_f), initial(underwear))
	//	undershirt = sanitize_integer(undershirt, 1, length(GLOB.undershirt_f), initial(undershirt))
	/* removed since we have a different underwear system now
	underwear = initial(underwear)
	undershirt = initial(undershirt)
	*/
	// NTF EDIT END
	backpack = sanitize_integer(backpack, 1, length(GLOB.backpacklist), initial(backpack))

	h_style = sanitize_inlist(h_style, GLOB.hair_styles_list, initial(h_style))
	r_hair = sanitize_integer(r_hair, 0, 255, initial(r_hair))
	g_hair = sanitize_integer(g_hair, 0, 255, initial(g_hair))
	b_hair = sanitize_integer(b_hair, 0, 255, initial(b_hair))
	hair_emissive = sanitize_integer(hair_emissive, FALSE, TRUE, initial(hair_emissive))

	grad_style = sanitize_inlist(grad_style, GLOB.hair_gradients_list, initial(grad_style))
	r_grad = sanitize_integer(r_grad, 0, 255, initial(r_grad))
	g_grad = sanitize_integer(g_grad, 0, 255, initial(g_grad))
	b_grad = sanitize_integer(b_grad, 0, 255, initial(b_grad))

	f_style = sanitize_inlist(f_style, GLOB.facial_hair_styles_list, initial(f_style))
	r_facial = sanitize_integer(r_facial, 0, 255, initial(r_facial))
	g_facial = sanitize_integer(g_facial, 0, 255, initial(g_facial))
	b_facial = sanitize_integer(b_facial, 0, 255, initial(b_facial))

	r_eyes = sanitize_integer(r_eyes, 0, 255, initial(r_eyes))
	g_eyes = sanitize_integer(g_eyes, 0, 255, initial(g_eyes))
	b_eyes = sanitize_integer(b_eyes, 0, 255, initial(b_eyes))
	eye_emissive = sanitize_integer(eye_emissive, FALSE, TRUE, initial(eye_emissive))
	quad_eyes = sanitize_integer(quad_eyes, FALSE, TRUE, initial(quad_eyes))
	quad_eyes_offset = sanitize_integer(quad_eyes_offset, -2, 2, initial(quad_eyes_offset))
	quad_eyes_offset_width = sanitize_integer(quad_eyes_offset_width, -2, 2, initial(quad_eyes_offset_width))
	body_color = sanitize_hexcolor(body_color, 6, TRUE, initial(body_color))

	moth_wings = sanitize_inlist(moth_wings, GLOB.moth_wings_list, initial(moth_wings))
	allow_mismatched_parts = sanitize_integer(allow_mismatched_parts, FALSE, TRUE, initial(allow_mismatched_parts))
	use_genital_size_controls = sanitize_integer(use_genital_size_controls, FALSE, TRUE, initial(use_genital_size_controls))
	allow_emissives = sanitize_integer(allow_emissives, FALSE, TRUE, initial(allow_emissives))

	tail = sanitize_inlist(tail, GLOB.lizard_tails_list, initial(tail))
	tail_color = sanitize_hexcolor(tail_color, 6, TRUE, "#6BA36B")
	tail_color_secondary = sanitize_hexcolor(tail_color_secondary, 6, TRUE, "#6BA36B")
	tail_color_tertiary = sanitize_hexcolor(tail_color_tertiary, 6, TRUE, "#6BA36B")
	tail_emissive = sanitize_character_creator_emissive_list(tail_emissive)
	snout = sanitize_inlist(snout, GLOB.snouts_list, initial(snout))
	if(!snout)
		snout = initial(snout)
	snout_color = sanitize_hexcolor(snout_color, 6, TRUE, "#6BA36B")
	snout_color_secondary = sanitize_hexcolor(snout_color_secondary, 6, TRUE, "#6BA36B")
	snout_color_tertiary = sanitize_hexcolor(snout_color_tertiary, 6, TRUE, "#6BA36B")
	snout_emissive = sanitize_character_creator_emissive_list(snout_emissive)
	ears = sanitize_inlist(ears, GLOB.ears_list, initial(ears))
	if(!ears)
		ears = initial(ears)
	ears_color = sanitize_hexcolor(ears_color, 6, TRUE, "#6BA36B")
	ears_color_secondary = sanitize_hexcolor(ears_color_secondary, 6, TRUE, "#6BA36B")
	ears_color_tertiary = sanitize_hexcolor(ears_color_tertiary, 6, TRUE, "#6BA36B")
	ears_emissive = sanitize_character_creator_emissive_list(ears_emissive)
	horns = sanitize_inlist(horns, GLOB.horns_list, initial(horns))
	if(!horns)
		horns = initial(horns)
	horns_color = sanitize_hexcolor(horns_color, 6, TRUE, "#555555")
	horns_color_secondary = sanitize_hexcolor(horns_color_secondary, 6, TRUE, "#555555")
	horns_color_tertiary = sanitize_hexcolor(horns_color_tertiary, 6, TRUE, "#555555")
	horns_emissive = sanitize_character_creator_emissive_list(horns_emissive)
	wings = sanitize_inlist(wings, GLOB.wings_list, initial(wings))
	if(!wings)
		wings = initial(wings)
	wings_color = sanitize_hexcolor(wings_color, 6, TRUE, "#6BA36B")
	wings_color_secondary = sanitize_hexcolor(wings_color_secondary, 6, TRUE, "#6BA36B")
	wings_color_tertiary = sanitize_hexcolor(wings_color_tertiary, 6, TRUE, "#6BA36B")
	wings_emissive = sanitize_character_creator_emissive_list(wings_emissive)
	synth_antenna = sanitize_inlist(synth_antenna, GLOB.synth_antennas_list, initial(synth_antenna))
	if(!synth_antenna)
		synth_antenna = initial(synth_antenna)
	synth_antenna_color = sanitize_hexcolor(synth_antenna_color, 6, TRUE, "#6BA36B")
	synth_antenna_color_secondary = sanitize_hexcolor(synth_antenna_color_secondary, 6, TRUE, "#6BA36B")
	synth_antenna_color_tertiary = sanitize_hexcolor(synth_antenna_color_tertiary, 6, TRUE, "#6BA36B")
	synth_antenna_emissive = sanitize_character_creator_emissive_list(synth_antenna_emissive)
	fluff = sanitize_inlist(fluff, GLOB.fluffs_list, initial(fluff))
	if(!fluff)
		fluff = initial(fluff)
	fluff_color = sanitize_hexcolor(fluff_color, 6, TRUE, "#6BA36B")
	fluff_color_secondary = sanitize_hexcolor(fluff_color_secondary, 6, TRUE, "#6BA36B")
	fluff_color_tertiary = sanitize_hexcolor(fluff_color_tertiary, 6, TRUE, "#6BA36B")
	fluff_emissive = sanitize_character_creator_emissive_list(fluff_emissive)
	taur_body = sanitize_inlist(taur_body, GLOB.taur_bodies_list, initial(taur_body))
	if(!taur_body)
		taur_body = initial(taur_body)
	taur_body_color = sanitize_hexcolor(taur_body_color, 6, TRUE, "#6BA36B")
	taur_body_color_secondary = sanitize_hexcolor(taur_body_color_secondary, 6, TRUE, "#6BA36B")
	taur_body_color_tertiary = sanitize_hexcolor(taur_body_color_tertiary, 6, TRUE, "#6BA36B")
	taur_body_emissive = sanitize_character_creator_emissive_list(taur_body_emissive)
	xenodorsal = sanitize_inlist(xenodorsal, GLOB.xenodorsals_list, initial(xenodorsal))
	if(!xenodorsal)
		xenodorsal = initial(xenodorsal)
	xenodorsal_color = sanitize_hexcolor(xenodorsal_color, 6, TRUE, "#525288")
	xenodorsal_emissive = sanitize_character_creator_emissive_list(xenodorsal_emissive)
	xenohead = sanitize_inlist(xenohead, GLOB.xenoheads_list, initial(xenohead))
	if(!xenohead)
		xenohead = initial(xenohead)
	xenohead_color = sanitize_hexcolor(xenohead_color, 6, TRUE, "#525288")
	xenohead_color_secondary = sanitize_hexcolor(xenohead_color_secondary, 6, TRUE, "#525288")
	xenohead_color_tertiary = sanitize_hexcolor(xenohead_color_tertiary, 6, TRUE, "#525288")
	xenohead_emissive = sanitize_character_creator_emissive_list(xenohead_emissive)
	digitigrade_legs = sanitize_inlist(digitigrade_legs, DIGITIGRADE_LEG_TYPES, initial(digitigrade_legs))
	if(!(digitigrade_legs in digitigrade_leg_options()))
		digitigrade_legs = initial(digitigrade_legs)
	sanitize_body_markings()

	citizenship = sanitize_inlist(citizenship, CITIZENSHIP_CHOICES, initial(citizenship))
	blood_type = sanitize_inlist(blood_type, list("O-", "O+", "A-", "A+", "B-", "B+", "AB-", "AB+"), initial(blood_type))
	blood_color = sanitize_hexcolor(blood_color, 6, TRUE, initial(blood_color))
	religion = sanitize_inlist(religion, RELIGION_CHOICES, initial(religion))

	tts_voice = sanitize_inlist_tts(tts_voice)
	tts_pitch = sanitize_integer(tts_pitch, -12, 12, initial(tts_pitch))

	med_record = sanitize_text(med_record, initial(med_record))
	sec_record = sanitize_text(sec_record, initial(sec_record))
	gen_record = sanitize_text(gen_record, initial(gen_record))
	exploit_record = sanitize_text(exploit_record, initial(exploit_record))
	flavor_text = sanitize_text(flavor_text, initial(flavor_text))
	xeno_desc = sanitize_text(xeno_desc, initial(xeno_desc))
	profile_pic = sanitize_text(profile_pic, initial(profile_pic))
	nsfwprofile_pic = sanitize_text(nsfwprofile_pic, initial(nsfwprofile_pic))
	xenoprofile_pic = sanitize_text(xenoprofile_pic, initial(xenoprofile_pic))
	xenogender = sanitize_integer(xenogender, 1, 4, initial(xenogender))
	normalize_genital_style_and_size()
	normalize_cock_storage_state()
	genitalia_ass = sanitize_inlist_assoc(genitalia_ass, GLOB.possible_ass_sprites, initial(genitalia_ass))
	genitalia_ass_size = sanitize_integer(genitalia_ass_size, 1, 8, initial(genitalia_ass_size))
	genitalia_ass_color = sanitize_hexcolor(genitalia_ass_color, 6, TRUE, initial(genitalia_ass_color))
	genitalia_ass_emissive = sanitize_character_creator_emissive_list(genitalia_ass_emissive)
	genitalia_boobs = sanitize_inlist_assoc(genitalia_boobs, GLOB.possible_boob_sprites, initial(genitalia_boobs))
	genitalia_boobs_size = sanitize_integer(genitalia_boobs_size, 0, 19, initial(genitalia_boobs_size))
	genitalia_boobs_color = sanitize_hexcolor(genitalia_boobs_color, 6, TRUE, initial(genitalia_boobs_color))
	genitalia_boobs_color_secondary = sanitize_hexcolor(genitalia_boobs_color_secondary, 6, TRUE, initial(genitalia_boobs_color_secondary))
	genitalia_boobs_emissive = sanitize_character_creator_emissive_list(genitalia_boobs_emissive)
	genitalia_cock = sanitize_inlist_assoc(genitalia_cock, GLOB.possible_cock_sprites, initial(genitalia_cock))
	genitalia_cock_size = sanitize_integer(genitalia_cock_size, 1, 7, initial(genitalia_cock_size))
	normalize_cock_storage_state()
	genitalia_cock_color = sanitize_hexcolor(genitalia_cock_color, 6, TRUE, initial(genitalia_cock_color))
	genitalia_cock_color_secondary = sanitize_hexcolor(genitalia_cock_color_secondary, 6, TRUE, initial(genitalia_cock_color_secondary))
	genitalia_cock_emissive = sanitize_character_creator_emissive_list(genitalia_cock_emissive)
	genitalia_vagina = sanitize_inlist_assoc(genitalia_vagina, GLOB.possible_vagina_sprites, initial(genitalia_vagina))
	genitalia_vagina_color = sanitize_hexcolor(genitalia_vagina_color, 6, TRUE, initial(genitalia_vagina_color))
	genitalia_vagina_emissive = sanitize_character_creator_emissive_list(genitalia_vagina_emissive)
	genitalia_belly = sanitize_inlist_assoc(genitalia_belly, GLOB.possible_belly_sprites, initial(genitalia_belly))
	genitalia_belly_size = sanitize_integer(genitalia_belly_size, 0, 10, initial(genitalia_belly_size))
	genitalia_belly_color = sanitize_hexcolor(genitalia_belly_color, 6, TRUE, initial(genitalia_belly_color))
	genitalia_belly_emissive = sanitize_character_creator_emissive_list(genitalia_belly_emissive)
	genitalia_testicles = sanitize_inlist_assoc(genitalia_testicles, GLOB.possible_testicle_sprites, initial(genitalia_testicles))
	genitalia_testicles_size = sanitize_integer(genitalia_testicles_size, 0, 8, initial(genitalia_testicles_size))
	genitalia_testicles_color = sanitize_hexcolor(genitalia_testicles_color, 6, TRUE, initial(genitalia_testicles_color))
	genitalia_testicles_color_secondary = sanitize_hexcolor(genitalia_testicles_color_secondary, 6, TRUE, initial(genitalia_testicles_color_secondary))
	genitalia_testicles_emissive = sanitize_character_creator_emissive_list(genitalia_testicles_emissive)
	sex_pref_flags = sanitize_integer(sex_pref_flags, NONE, MAX_BITFLAG, initial(sex_pref_flags))

	metadata = sanitize_text(metadata, initial(metadata))
	metadata_likes = sanitize_text(metadata_likes, initial(metadata_likes))
	metadata_dislikes = sanitize_text(metadata_dislikes, initial(metadata_dislikes))
	metadata_maybes = sanitize_text(metadata_maybes, initial(metadata_maybes))
	metadata_favs = sanitize_text(metadata_favs, initial(metadata_favs))
	metadata_ooc_style = sanitize_integer(metadata_ooc_style, FALSE, TRUE, initial(metadata_ooc_style))
	if(parent && isnewplayer(parent.mob))
		parent.mob.ooc_notes = metadata
		parent.mob.ooc_notes_likes = metadata_likes
		parent.mob.ooc_notes_dislikes = metadata_dislikes
		parent.mob.ooc_notes_maybes = metadata_maybes
		parent.mob.ooc_notes_favs = metadata_favs
		parent.mob.ooc_notes_style = metadata_ooc_style
	xeno_edible_jelly_name = sanitize_text (xeno_edible_jelly_name, initial(xeno_edible_jelly_name))
	xeno_edible_jelly_desc = sanitize_text (xeno_edible_jelly_desc, initial(xeno_edible_jelly_desc))
	xeno_edible_jelly_flavors = sanitize_text (xeno_edible_jelly_flavors, initial(xeno_edible_jelly_flavors))
	r_jelly = sanitize_integer(r_jelly, 0, 255, initial(r_jelly))
	g_jelly = sanitize_integer(g_jelly, 0, 255, initial(g_jelly))
	b_jelly = sanitize_integer(b_jelly, 0, 255, initial(b_jelly))

	if(!synthetic_name)
		synthetic_name = "David"
	if(!xeno_name)
		xeno_name = "Undefined"
	if(!ai_name)
		ai_name = "ARES v3.2"
	if(!real_name)
		real_name = GLOB.namepool[/datum/namepool].get_random_name(gender)

	return TRUE


/datum/preferences/proc/save_character()
	if(!path)
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/character[default_slot]"

	try
		WRITE_FILE(S["savefile_write_test"], "lebowskilebowski")
	catch
		to_chat(parent, span_warning("Writing to the savefile failed, please try again."))
		return FALSE

	be_special = sanitize_integer(be_special, NONE, MAX_BITFLAG, initial(be_special))

	synthetic_name = reject_bad_name(synthetic_name, TRUE)
/*	if(synthetic_type in list("Combat Robot", "Robot"))
		synthetic_type = "Robot"*/
	synthetic_type = sanitize_inlist(synthetic_type, SYNTH_TYPES, initial(synthetic_type))
	synthetic_body_base = sanitize_inlist(synthetic_body_base, SYNTHETIC_BODY_BASES, initial(synthetic_body_base))
	robot_type = sanitize_inlist(robot_type, ROBOT_TYPES, initial(robot_type))
	robot_body_base = sanitize_inlist(robot_body_base, ROBOT_BODY_BASES, initial(robot_body_base))
	robot_head_base = sanitize_inlist(robot_head_base, ROBOT_HEAD_BASES, initial(robot_head_base))
	custom_supersoldier_parts = sanitize_integer(custom_supersoldier_parts, FALSE, TRUE, initial(custom_supersoldier_parts))
	supersoldier_body_base = sanitize_inlist(supersoldier_body_base, SUPERSOLDIER_BODY_BASES, initial(supersoldier_body_base))
	supersoldier_head_base = sanitize_inlist(supersoldier_head_base, SUPERSOLDIER_HEAD_BASES, initial(supersoldier_head_base))
	xeno_name = reject_bad_name(xeno_name)
	ai_name = reject_bad_name(ai_name, TRUE)

	real_name = reject_bad_name(real_name, TRUE)
	random_name = sanitize_integer(random_name, FALSE, TRUE, initial(random_name))
	gender = sanitize_gender(gender, TRUE, TRUE)
	physique = sanitize_gender(physique, FALSE, FALSE, USE_GENDER)
	age = sanitize_integer(age, AGE_MIN, AGE_MAX, initial(age))
	species = sanitize_inlist(species, GLOB.all_species, initial(species))
	ethnicity = sanitize_ethnicity(ethnicity)
	human_body_style = sanitize_inlist(human_body_style, list(HUMAN_BODY_STYLE_SPLURT, HUMAN_BODY_STYLE_TGMC), initial(human_body_style))
	good_eyesight = sanitize_integer(good_eyesight, FALSE, TRUE, initial(good_eyesight))
	preferred_squad = sanitize_inlist(preferred_squad, SELECTABLE_SQUADS, initial(preferred_squad))
	preferred_squad_som = sanitize_inlist(preferred_squad_som, SELECTABLE_SQUADS_SOM, initial(preferred_squad_som))
	alternate_option = sanitize_integer(alternate_option, 0, 2, initial(alternate_option))
	job_preferences = SANITIZE_LIST(job_preferences)
	quick_equip = sanitize_islist(quick_equip, QUICK_EQUIP_ORDER, MAX_QUICK_EQUIP_SLOTS, TRUE, VALID_EQUIP_SLOTS)
	for(var/quick_equip_slots in quick_equip)
		quick_equip_slots = sanitize_inlist(quick_equip_slots, SLOT_DRAW_ORDER[quick_equip], quick_equip_slots)
	slot_draw_order_pref = sanitize_islist(slot_draw_order_pref, SLOT_DRAW_ORDER, length(SLOT_DRAW_ORDER), TRUE, SLOT_DRAW_ORDER)
	/*NTF removal
	var/physique_to_check = get_physique()
	if(physique_to_check == MALE)
		underwear = sanitize_integer(underwear, 1, length(GLOB.underwear_m), initial(underwear))
		undershirt = sanitize_integer(undershirt, 1, length(GLOB.undershirt_m), initial(undershirt))
	else
		underwear = sanitize_integer(underwear, 1, length(GLOB.underwear_f), initial(underwear))
	undershirt = sanitize_integer(undershirt, 1, length(GLOB.undershirt_f), initial(undershirt))
	*/
	backpack = sanitize_integer(backpack, 1, length(GLOB.backpacklist), initial(backpack))

	h_style = sanitize_inlist(h_style, GLOB.hair_styles_list, initial(h_style))
	r_hair = sanitize_integer(r_hair, 0, 255, initial(r_hair))
	g_hair = sanitize_integer(g_hair, 0, 255, initial(g_hair))
	b_hair = sanitize_integer(b_hair, 0, 255, initial(b_hair))
	hair_emissive = sanitize_integer(hair_emissive, FALSE, TRUE, initial(hair_emissive))

	grad_style = sanitize_inlist(grad_style, GLOB.hair_gradients_list, initial(grad_style))
	r_grad = sanitize_integer(r_grad, 0, 255, initial(r_grad))
	g_grad = sanitize_integer(g_grad, 0, 255, initial(g_grad))
	b_grad = sanitize_integer(b_grad, 0, 255, initial(b_grad))

	f_style = sanitize_inlist(f_style, GLOB.facial_hair_styles_list, initial(f_style))
	r_facial = sanitize_integer(r_facial, 0, 255, initial(r_facial))
	g_facial = sanitize_integer(g_facial, 0, 255, initial(g_facial))
	b_facial = sanitize_integer(b_facial, 0, 255, initial(b_facial))

	r_eyes = sanitize_integer(r_eyes, 0, 255, initial(r_eyes))
	g_eyes = sanitize_integer(g_eyes, 0, 255, initial(g_eyes))
	b_eyes = sanitize_integer(b_eyes, 0, 255, initial(b_eyes))
	eye_emissive = sanitize_integer(eye_emissive, FALSE, TRUE, initial(eye_emissive))
	quad_eyes = sanitize_integer(quad_eyes, FALSE, TRUE, initial(quad_eyes))
	quad_eyes_offset = sanitize_integer(quad_eyes_offset, -2, 2, initial(quad_eyes_offset))
	quad_eyes_offset_width = sanitize_integer(quad_eyes_offset_width, -2, 2, initial(quad_eyes_offset_width))
	body_color = sanitize_hexcolor(body_color, 6, TRUE, initial(body_color))

	moth_wings = sanitize_inlist(moth_wings, GLOB.moth_wings_list, initial(moth_wings))
	allow_mismatched_parts = sanitize_integer(allow_mismatched_parts, FALSE, TRUE, initial(allow_mismatched_parts))
	use_genital_size_controls = sanitize_integer(use_genital_size_controls, FALSE, TRUE, initial(use_genital_size_controls))
	allow_emissives = sanitize_integer(allow_emissives, FALSE, TRUE, initial(allow_emissives))

	tail = sanitize_inlist(tail, GLOB.lizard_tails_list, initial(tail))
	tail_color = sanitize_hexcolor(tail_color, 6, TRUE, "#6BA36B")
	tail_color_secondary = sanitize_hexcolor(tail_color_secondary, 6, TRUE, "#6BA36B")
	tail_color_tertiary = sanitize_hexcolor(tail_color_tertiary, 6, TRUE, "#6BA36B")
	tail_emissive = sanitize_character_creator_emissive_list(tail_emissive)
	snout = sanitize_inlist(snout, GLOB.snouts_list, initial(snout))
	if(!snout)
		snout = initial(snout)
	snout_color = sanitize_hexcolor(snout_color, 6, TRUE, "#6BA36B")
	snout_color_secondary = sanitize_hexcolor(snout_color_secondary, 6, TRUE, "#6BA36B")
	snout_color_tertiary = sanitize_hexcolor(snout_color_tertiary, 6, TRUE, "#6BA36B")
	snout_emissive = sanitize_character_creator_emissive_list(snout_emissive)
	ears = sanitize_inlist(ears, GLOB.ears_list, initial(ears))
	if(!ears)
		ears = initial(ears)
	ears_color = sanitize_hexcolor(ears_color, 6, TRUE, "#6BA36B")
	ears_color_secondary = sanitize_hexcolor(ears_color_secondary, 6, TRUE, "#6BA36B")
	ears_color_tertiary = sanitize_hexcolor(ears_color_tertiary, 6, TRUE, "#6BA36B")
	ears_emissive = sanitize_character_creator_emissive_list(ears_emissive)
	horns = sanitize_inlist(horns, GLOB.horns_list, initial(horns))
	if(!horns)
		horns = initial(horns)
	horns_color = sanitize_hexcolor(horns_color, 6, TRUE, "#555555")
	horns_color_secondary = sanitize_hexcolor(horns_color_secondary, 6, TRUE, "#555555")
	horns_color_tertiary = sanitize_hexcolor(horns_color_tertiary, 6, TRUE, "#555555")
	horns_emissive = sanitize_character_creator_emissive_list(horns_emissive)
	wings = sanitize_inlist(wings, GLOB.wings_list, initial(wings))
	if(!wings)
		wings = initial(wings)
	wings_color = sanitize_hexcolor(wings_color, 6, TRUE, "#6BA36B")
	wings_color_secondary = sanitize_hexcolor(wings_color_secondary, 6, TRUE, "#6BA36B")
	wings_color_tertiary = sanitize_hexcolor(wings_color_tertiary, 6, TRUE, "#6BA36B")
	wings_emissive = sanitize_character_creator_emissive_list(wings_emissive)
	synth_antenna = sanitize_inlist(synth_antenna, GLOB.synth_antennas_list, initial(synth_antenna))
	if(!synth_antenna)
		synth_antenna = initial(synth_antenna)
	synth_antenna_color = sanitize_hexcolor(synth_antenna_color, 6, TRUE, "#6BA36B")
	synth_antenna_color_secondary = sanitize_hexcolor(synth_antenna_color_secondary, 6, TRUE, "#6BA36B")
	synth_antenna_color_tertiary = sanitize_hexcolor(synth_antenna_color_tertiary, 6, TRUE, "#6BA36B")
	synth_antenna_emissive = sanitize_character_creator_emissive_list(synth_antenna_emissive)
	fluff = sanitize_inlist(fluff, GLOB.fluffs_list, initial(fluff))
	if(!fluff)
		fluff = initial(fluff)
	fluff_color = sanitize_hexcolor(fluff_color, 6, TRUE, "#6BA36B")
	fluff_color_secondary = sanitize_hexcolor(fluff_color_secondary, 6, TRUE, "#6BA36B")
	fluff_color_tertiary = sanitize_hexcolor(fluff_color_tertiary, 6, TRUE, "#6BA36B")
	fluff_emissive = sanitize_character_creator_emissive_list(fluff_emissive)
	digitigrade_legs = sanitize_inlist(digitigrade_legs, DIGITIGRADE_LEG_TYPES, initial(digitigrade_legs))
	if(!(digitigrade_legs in digitigrade_leg_options()))
		digitigrade_legs = initial(digitigrade_legs)
	sanitize_body_markings()

	citizenship = sanitize_inlist(citizenship, CITIZENSHIP_CHOICES, initial(citizenship))
	blood_type = sanitize_inlist(blood_type, list("O-", "O+", "A-", "A+", "B-", "B+", "AB-", "AB+"), initial(blood_type))
	blood_color = sanitize_hexcolor(blood_color, 6, TRUE, initial(blood_color))
	religion = sanitize_inlist(religion, RELIGION_CHOICES, initial(religion))

	tts_voice = sanitize_inlist_tts(tts_voice)
	tts_pitch = sanitize_integer(tts_pitch, -12, 12, initial(tts_pitch))

	med_record = sanitize_text(med_record, initial(med_record))
	sec_record = sanitize_text(sec_record, initial(sec_record))
	gen_record = sanitize_text(gen_record, initial(gen_record))
	exploit_record = sanitize_text(exploit_record, initial(exploit_record))
	flavor_text = sanitize_text(flavor_text, initial(flavor_text))
	xeno_desc = sanitize_text(xeno_desc, initial(xeno_desc))
	profile_pic = sanitize_text(profile_pic, initial(profile_pic))
	nsfwprofile_pic = sanitize_text(nsfwprofile_pic, initial(nsfwprofile_pic))
	xenoprofile_pic = sanitize_text(xenoprofile_pic, initial(xenoprofile_pic))
	xenogender = sanitize_integer(xenogender, 1, 4, initial(xenogender))
	normalize_genital_style_and_size()
	normalize_cock_storage_state()
	genitalia_ass = sanitize_inlist_assoc(genitalia_ass, GLOB.possible_ass_sprites, initial(genitalia_ass))
	genitalia_ass_size = sanitize_integer(genitalia_ass_size, 1, 8, initial(genitalia_ass_size))
	genitalia_ass_color = sanitize_hexcolor(genitalia_ass_color, 6, TRUE, initial(genitalia_ass_color))
	genitalia_ass_emissive = sanitize_character_creator_emissive_list(genitalia_ass_emissive)
	genitalia_boobs = sanitize_inlist_assoc(genitalia_boobs, GLOB.possible_boob_sprites, initial(genitalia_boobs))
	genitalia_boobs_size = sanitize_integer(genitalia_boobs_size, 0, 19, initial(genitalia_boobs_size))
	genitalia_boobs_color = sanitize_hexcolor(genitalia_boobs_color, 6, TRUE, initial(genitalia_boobs_color))
	genitalia_boobs_color_secondary = sanitize_hexcolor(genitalia_boobs_color_secondary, 6, TRUE, initial(genitalia_boobs_color_secondary))
	genitalia_boobs_emissive = sanitize_character_creator_emissive_list(genitalia_boobs_emissive)
	genitalia_cock = sanitize_inlist_assoc(genitalia_cock, GLOB.possible_cock_sprites, initial(genitalia_cock))
	genitalia_cock_size = sanitize_integer(genitalia_cock_size, 1, 7, initial(genitalia_cock_size))
	normalize_cock_storage_state()
	genitalia_cock_color = sanitize_hexcolor(genitalia_cock_color, 6, TRUE, initial(genitalia_cock_color))
	genitalia_cock_color_secondary = sanitize_hexcolor(genitalia_cock_color_secondary, 6, TRUE, initial(genitalia_cock_color_secondary))
	genitalia_cock_emissive = sanitize_character_creator_emissive_list(genitalia_cock_emissive)
	genitalia_vagina = sanitize_inlist_assoc(genitalia_vagina, GLOB.possible_vagina_sprites, initial(genitalia_vagina))
	genitalia_vagina_color = sanitize_hexcolor(genitalia_vagina_color, 6, TRUE, initial(genitalia_vagina_color))
	genitalia_vagina_emissive = sanitize_character_creator_emissive_list(genitalia_vagina_emissive)
	genitalia_belly = sanitize_inlist_assoc(genitalia_belly, GLOB.possible_belly_sprites, initial(genitalia_belly))
	genitalia_belly_size = sanitize_integer(genitalia_belly_size, 0, 10, initial(genitalia_belly_size))
	genitalia_belly_color = sanitize_hexcolor(genitalia_belly_color, 6, TRUE, initial(genitalia_belly_color))
	genitalia_belly_emissive = sanitize_character_creator_emissive_list(genitalia_belly_emissive)
	genitalia_testicles = sanitize_inlist_assoc(genitalia_testicles, GLOB.possible_testicle_sprites, initial(genitalia_testicles))
	genitalia_testicles_size = sanitize_integer(genitalia_testicles_size, 0, 8, initial(genitalia_testicles_size))
	genitalia_testicles_color = sanitize_hexcolor(genitalia_testicles_color, 6, TRUE, initial(genitalia_testicles_color))
	genitalia_testicles_color_secondary = sanitize_hexcolor(genitalia_testicles_color_secondary, 6, TRUE, initial(genitalia_testicles_color_secondary))
	genitalia_testicles_emissive = sanitize_character_creator_emissive_list(genitalia_testicles_emissive)
	sex_pref_flags = sanitize_integer(sex_pref_flags, NONE, MAX_BITFLAG, initial(sex_pref_flags))

	metadata = sanitize_text(metadata, initial(metadata))
	metadata_likes = sanitize_text(metadata_likes, initial(metadata_likes))
	metadata_dislikes = sanitize_text(metadata_dislikes, initial(metadata_dislikes))
	metadata_maybes = sanitize_text(metadata_maybes, initial(metadata_maybes))
	metadata_favs = sanitize_text(metadata_favs, initial(metadata_favs))
	metadata_ooc_style = sanitize_integer(metadata_ooc_style, FALSE, TRUE, initial(metadata_ooc_style))

	WRITE_FILE(S["be_special"], be_special)

	WRITE_FILE(S["synthetic_name"], synthetic_name)
	WRITE_FILE(S["synthetic_type"], synthetic_type)
	WRITE_FILE(S["synthetic_body_base"], synthetic_body_base)
	WRITE_FILE(S["robot_type"], robot_type)
	WRITE_FILE(S["robot_body_base"], robot_body_base)
	WRITE_FILE(S["robot_head_base"], robot_head_base)
	WRITE_FILE(S["custom_supersoldier_parts"], custom_supersoldier_parts)
	WRITE_FILE(S["supersoldier_body_base"], supersoldier_body_base)
	WRITE_FILE(S["supersoldier_head_base"], supersoldier_head_base)
	WRITE_FILE(S["xeno_name"], xeno_name)
	WRITE_FILE(S["ai_name"], ai_name)

	WRITE_FILE(S["real_name"], real_name)
	WRITE_FILE(S["random_name"], random_name)
	WRITE_FILE(S["gender"], gender)
	WRITE_FILE(S["physique"], physique)
	WRITE_FILE(S["age"], age)
	WRITE_FILE(S["species"], species)
	WRITE_FILE(S["ethnicity"], ethnicity)
	WRITE_FILE(S["human_body_style"], human_body_style)
	WRITE_FILE(S["good_eyesight"], good_eyesight)
	WRITE_FILE(S["preferred_squad"], preferred_squad)
	WRITE_FILE(S["preferred_squad_som"], preferred_squad_som)
	WRITE_FILE(S["alternate_option"], alternate_option)
	WRITE_FILE(S["job_preferences"], job_preferences)
	WRITE_FILE(S["quick_equip"], quick_equip)
	WRITE_FILE(S["gear"], gear)
	//WRITE_FILE(S["underwear"], underwear)
	//WRITE_FILE(S["undershirt"], undershirt)
	WRITE_FILE(S["backpack"], backpack)

	WRITE_FILE(S["h_style"], h_style)
	WRITE_FILE(S["r_hair"], r_hair)
	WRITE_FILE(S["g_hair"], g_hair)
	WRITE_FILE(S["b_hair"], b_hair)
	WRITE_FILE(S["hair_emissive"], hair_emissive)

	WRITE_FILE(S["grad_style"], grad_style)
	WRITE_FILE(S["r_grad"], r_grad)
	WRITE_FILE(S["g_grad"], g_grad)
	WRITE_FILE(S["b_grad"], b_grad)

	WRITE_FILE(S["f_style"], f_style)
	WRITE_FILE(S["r_facial"], r_facial)
	WRITE_FILE(S["g_facial"], g_facial)
	WRITE_FILE(S["b_facial"], b_facial)

	WRITE_FILE(S["r_eyes"], r_eyes)
	WRITE_FILE(S["g_eyes"], g_eyes)
	WRITE_FILE(S["b_eyes"], b_eyes)
	WRITE_FILE(S["eye_emissive"], eye_emissive)
	WRITE_FILE(S["quad_eyes"], quad_eyes)
	WRITE_FILE(S["quad_eyes_offset"], quad_eyes_offset)
	WRITE_FILE(S["quad_eyes_offset_width"], quad_eyes_offset_width)
	WRITE_FILE(S["body_color"], body_color)

	WRITE_FILE(S["moth_wings"], moth_wings)
	WRITE_FILE(S["allow_mismatched_parts"], allow_mismatched_parts)
	WRITE_FILE(S["use_genital_size_controls"], use_genital_size_controls)
	WRITE_FILE(S["allow_emissives"], allow_emissives)

	WRITE_FILE(S["tail"], tail)
	WRITE_FILE(S["tail_color"], tail_color)
	WRITE_FILE(S["tail_color_secondary"], tail_color_secondary)
	WRITE_FILE(S["tail_color_tertiary"], tail_color_tertiary)
	WRITE_FILE(S["tail_emissive"], tail_emissive)
	WRITE_FILE(S["snout"], snout)
	WRITE_FILE(S["snout_color"], snout_color)
	WRITE_FILE(S["snout_color_secondary"], snout_color_secondary)
	WRITE_FILE(S["snout_color_tertiary"], snout_color_tertiary)
	WRITE_FILE(S["snout_emissive"], snout_emissive)
	WRITE_FILE(S["ears"], ears)
	WRITE_FILE(S["ears_color"], ears_color)
	WRITE_FILE(S["ears_color_secondary"], ears_color_secondary)
	WRITE_FILE(S["ears_color_tertiary"], ears_color_tertiary)
	WRITE_FILE(S["ears_emissive"], ears_emissive)
	WRITE_FILE(S["horns"], horns)
	WRITE_FILE(S["horns_color"], horns_color)
	WRITE_FILE(S["horns_color_secondary"], horns_color_secondary)
	WRITE_FILE(S["horns_color_tertiary"], horns_color_tertiary)
	WRITE_FILE(S["horns_emissive"], horns_emissive)
	WRITE_FILE(S["wings"], wings)
	WRITE_FILE(S["wings_color"], wings_color)
	WRITE_FILE(S["wings_color_secondary"], wings_color_secondary)
	WRITE_FILE(S["wings_color_tertiary"], wings_color_tertiary)
	WRITE_FILE(S["wings_emissive"], wings_emissive)
	WRITE_FILE(S["synth_antenna"], synth_antenna)
	WRITE_FILE(S["synth_antenna_color"], synth_antenna_color)
	WRITE_FILE(S["synth_antenna_color_secondary"], synth_antenna_color_secondary)
	WRITE_FILE(S["synth_antenna_color_tertiary"], synth_antenna_color_tertiary)
	WRITE_FILE(S["synth_antenna_emissive"], synth_antenna_emissive)
	WRITE_FILE(S["fluff"], fluff)
	WRITE_FILE(S["fluff_color"], fluff_color)
	WRITE_FILE(S["fluff_color_secondary"], fluff_color_secondary)
	WRITE_FILE(S["fluff_color_tertiary"], fluff_color_tertiary)
	WRITE_FILE(S["fluff_emissive"], fluff_emissive)
	WRITE_FILE(S["taur_body"], taur_body)
	WRITE_FILE(S["taur_body_color"], taur_body_color)
	WRITE_FILE(S["taur_body_color_secondary"], taur_body_color_secondary)
	WRITE_FILE(S["taur_body_color_tertiary"], taur_body_color_tertiary)
	WRITE_FILE(S["taur_body_emissive"], taur_body_emissive)
	WRITE_FILE(S["xenodorsal"], xenodorsal)
	WRITE_FILE(S["xenodorsal_color"], xenodorsal_color)
	WRITE_FILE(S["xenodorsal_emissive"], xenodorsal_emissive)
	WRITE_FILE(S["xenohead"], xenohead)
	WRITE_FILE(S["xenohead_color"], xenohead_color)
	WRITE_FILE(S["xenohead_color_secondary"], xenohead_color_secondary)
	WRITE_FILE(S["xenohead_color_tertiary"], xenohead_color_tertiary)
	WRITE_FILE(S["xenohead_emissive"], xenohead_emissive)
	WRITE_FILE(S["digitigrade_legs"], digitigrade_legs)
	WRITE_FILE(S["body_markings"], body_markings)

	WRITE_FILE(S["citizenship"], citizenship)
	WRITE_FILE(S["blood_type"], blood_type)
	WRITE_FILE(S["blood_color"], blood_color)
	WRITE_FILE(S["religion"], religion)

	WRITE_FILE(S["tts_voice"], tts_voice)
	WRITE_FILE(S["tts_pitch"], tts_pitch)

	WRITE_FILE(S["med_record"], med_record)
	WRITE_FILE(S["sec_record"], sec_record)
	WRITE_FILE(S["gen_record"], gen_record)
	WRITE_FILE(S["exploit_record"], exploit_record)
	WRITE_FILE(S["flavor_text"], flavor_text)

	WRITE_FILE(S["xeno_desc"], xeno_desc)
	WRITE_FILE(S["profile_pic"], profile_pic)
	WRITE_FILE(S["nsfwprofile_pic"], nsfwprofile_pic)
	WRITE_FILE(S["xenoprofile_pic"], xenoprofile_pic)
	WRITE_FILE(S["xenogender"], xenogender)
	WRITE_FILE(S["genitalia_ass"], genitalia_ass)
	WRITE_FILE(S["genitalia_ass_size"], genitalia_ass_size)
	WRITE_FILE(S["genitalia_ass_color"], genitalia_ass_color)
	WRITE_FILE(S["genitalia_ass_emissive"], genitalia_ass_emissive)
	WRITE_FILE(S["genitalia_boobs"], genitalia_boobs)
	WRITE_FILE(S["genitalia_boobs_size"], genitalia_boobs_size)
	WRITE_FILE(S["genitalia_boobs_color"], genitalia_boobs_color)
	WRITE_FILE(S["genitalia_boobs_color_secondary"], genitalia_boobs_color_secondary)
	WRITE_FILE(S["genitalia_boobs_emissive"], genitalia_boobs_emissive)
	WRITE_FILE(S["genitalia_cock"], genitalia_cock)
	WRITE_FILE(S["genitalia_cock_size"], genitalia_cock_size)
	WRITE_FILE(S["genitalia_cock_storage"], genitalia_cock_storage)
	WRITE_FILE(S["genitalia_cock_state"], genitalia_cock_state)
	WRITE_FILE(S["genitalia_cock_color"], genitalia_cock_color)
	WRITE_FILE(S["genitalia_cock_color_secondary"], genitalia_cock_color_secondary)
	WRITE_FILE(S["genitalia_cock_emissive"], genitalia_cock_emissive)
	WRITE_FILE(S["genitalia_vagina"], genitalia_vagina)
	WRITE_FILE(S["genitalia_vagina_color"], genitalia_vagina_color)
	WRITE_FILE(S["genitalia_vagina_emissive"], genitalia_vagina_emissive)
	WRITE_FILE(S["genitalia_belly"], genitalia_belly)
	WRITE_FILE(S["genitalia_belly_size"], genitalia_belly_size)
	WRITE_FILE(S["genitalia_belly_color"], genitalia_belly_color)
	WRITE_FILE(S["genitalia_belly_emissive"], genitalia_belly_emissive)
	WRITE_FILE(S["genitalia_testicles"], genitalia_testicles)
	WRITE_FILE(S["genitalia_testicles_size"], genitalia_testicles_size)
	WRITE_FILE(S["genitalia_testicles_color"], genitalia_testicles_color)
	WRITE_FILE(S["genitalia_testicles_color_secondary"], genitalia_testicles_color_secondary)
	WRITE_FILE(S["genitalia_testicles_emissive"], genitalia_testicles_emissive)

	WRITE_FILE(S["metadata"], metadata)
	WRITE_FILE(S["metadata_likes"], metadata_likes)
	WRITE_FILE(S["metadata_dislikes"], metadata_dislikes)
	WRITE_FILE(S["metadata_maybes"], metadata_maybes)
	WRITE_FILE(S["metadata_favs"], metadata_favs)
	WRITE_FILE(S["metadata_ooc_style"], metadata_ooc_style)
	WRITE_FILE(S["xeno_edible_jelly_name"], xeno_edible_jelly_name)
	WRITE_FILE(S["r_jelly"], r_jelly)
	WRITE_FILE(S["g_jelly"], g_jelly)
	WRITE_FILE(S["b_jelly"], b_jelly)
	WRITE_FILE(S["xeno_edible_jelly_desc"], xeno_edible_jelly_desc)
	WRITE_FILE(S["xeno_edible_jelly_flavors"], xeno_edible_jelly_flavors)

	return TRUE

///Save a loadout into the savefile
/datum/preferences/proc/save_loadout(datum/loadout/loadout)
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/loadouts"
	loadout.loadout_vendor = null
	var/loadout_json = jatum_serialize(loadout)
	WRITE_FILE(S["[loadout.name + loadout.job]"], loadout_json)
	return TRUE

///Delete a loadout from the savefile
/datum/preferences/proc/delete_loadout(loadout_name, loadout_job)
	if(!path)
		return
	if(!fexists(path))
		return
	var/savefile/S = new /savefile(path)
	if(!S)
		return
	S.cd = "/loadouts"
	WRITE_FILE(S["[loadout_name + loadout_job]"], "")

///Load a loadout from the savefile and returns it
/datum/preferences/proc/load_loadout(loadout_name, loadout_job)
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/loadouts"
	var/loadout_json = ""
	READ_FILE(S["[loadout_name + loadout_job]"], loadout_json)
	if(!loadout_json)
		return FALSE
	var/datum/loadout/loadout = jatum_deserialize(loadout_json)
	return loadout

///Save the loadout list
/datum/preferences/proc/save_loadout_list(loadouts_data, loadout_version)
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/loadouts"
	loadouts_data = sanitize_islist(loadouts_data, list())
	WRITE_FILE(S["loadouts_list"], loadouts_data)
	WRITE_FILE(S["loadout_version"], loadout_version)
	return TRUE

///Load the loadout list
/datum/preferences/proc/load_loadout_list()
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/loadouts"
	var/loadout_version = 0
	READ_FILE(S["loadout_version"], loadout_version)

	var/list/loadouts_data = list()
	READ_FILE(S["loadouts_list"], loadouts_data)
	return sanitize_islist(loadouts_data, list())

/**
 * Load from a savefile and unserialize the loadout manager
 * This is deprecated and should be used only to convert old loadout list save system to new one
 */
/datum/preferences/proc/load_loadout_manager()
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.cd = "/loadouts"
	var/json_loadout_manager = ""
	READ_FILE(S["loadouts_manager"], json_loadout_manager)
	if(!json_loadout_manager)
		return FALSE
	var/datum/loadout_manager/manager = jatum_deserialize(json_loadout_manager)
	return manager


///Erase all loadouts that could be saved on the savefile
/datum/preferences/proc/reset_loadouts_file()
	if(!path)
		return FALSE
	if(!fexists(path))
		return FALSE
	var/savefile/S = new /savefile(path)
	if(!S)
		return FALSE
	S.dir.Remove("loadouts")

/datum/preferences/proc/save()
	return (save_preferences() && save_character() && save_keybinds())


/datum/preferences/proc/load()
	return (load_preferences() && load_character())
