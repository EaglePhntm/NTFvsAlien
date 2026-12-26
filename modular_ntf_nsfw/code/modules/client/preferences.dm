// Adult preference persistence and application. The base preferences no longer
// know about any adult fields; these overrides re-add them only when the module
// is compiled in.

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

/datum/preferences/proc/sanitize_adult_preferences()
	sex_pref_role_hud_icon = sanitize_inlist(sex_pref_role_hud_icon, list("None", "bottom", "top", "switch"), initial(sex_pref_role_hud_icon))
	sex_pref_freeuse_hud_icon = sanitize_inlist(sex_pref_freeuse_hud_icon, list("None", "freeuse"), initial(sex_pref_freeuse_hud_icon))
	sex_pref_flags = sanitize_integer(sex_pref_flags, NONE, MAX_BITFLAG, initial(sex_pref_flags))

/datum/preferences/proc/sanitize_adult_character_preferences()
	nsfwprofile_pic = sanitize_text(nsfwprofile_pic, initial(nsfwprofile_pic))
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

/datum/preferences/load_preferences()
	. = ..()
	if(!. || !path)
		return
	var/savefile/S = new /savefile(path)
	if(!S)
		return
	S.cd = "/"
	READ_FILE(S["sex_pref_flags"], sex_pref_flags)
	READ_FILE(S["sex_pref_role_hud_icon"], sex_pref_role_hud_icon)
	READ_FILE(S["sex_pref_freeuse_hud_icon"], sex_pref_freeuse_hud_icon)
	sanitize_adult_preferences()

/datum/preferences/save_preferences()
	. = ..()
	if(!. || !path)
		return
	sanitize_adult_preferences()
	var/savefile/S = new /savefile(path)
	if(!S)
		return
	S.cd = "/"
	WRITE_FILE(S["sex_pref_flags"], sex_pref_flags)
	WRITE_FILE(S["sex_pref_role_hud_icon"], sex_pref_role_hud_icon)
	WRITE_FILE(S["sex_pref_freeuse_hud_icon"], sex_pref_freeuse_hud_icon)

/datum/preferences/load_character(slot)
	. = ..()
	if(!. || !path)
		return
	var/savefile/S = new /savefile(path)
	if(!S)
		return
	S.cd = "/character[default_slot]"
	READ_FILE(S["nsfwprofile_pic"], nsfwprofile_pic)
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
	sanitize_adult_character_preferences()

/datum/preferences/save_character()
	. = ..()
	if(!. || !path)
		return
	sanitize_adult_character_preferences()
	var/savefile/S = new /savefile(path)
	if(!S)
		return
	S.cd = "/character[default_slot]"
	WRITE_FILE(S["nsfwprofile_pic"], nsfwprofile_pic)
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

/datum/preferences/copy_to(mob/living/carbon/human/character, safety = FALSE)
	. = ..()
	if(QDELETED(character) || !character.species)
		return
	character.nsfwprofile_pic = nsfwprofile_pic
	if(character.species.has_genital_selection)
		character.ass = genitalia_ass
		character.ass_size = genitalia_ass_size
		character.ass_color = genitalia_ass_color
		character.ass_emissive = genitalia_ass_emissive ? genitalia_ass_emissive.Copy() : list(FALSE, FALSE, FALSE)
		character.boobs = genitalia_boobs
		character.boobs_size = genitalia_boobs_size
		character.boobs_color = genitalia_boobs_color
		character.boobs_color_secondary = genitalia_boobs_color_secondary
		character.boobs_emissive = genitalia_boobs_emissive ? genitalia_boobs_emissive.Copy() : list(FALSE, FALSE, FALSE)
		character.cock = genitalia_cock
		character.cock_size = genitalia_cock_size
		character.cock_storage = genitalia_cock_storage
		character.cock_state = COCK_STATE_FLACCID
		character.cock_color = genitalia_cock_color
		character.cock_color_secondary = genitalia_cock_color_secondary
		character.cock_emissive = genitalia_cock_emissive ? genitalia_cock_emissive.Copy() : list(FALSE, FALSE, FALSE)
		character.vagina = genitalia_vagina
		character.vagina_color = genitalia_vagina_color
		character.vagina_emissive = genitalia_vagina_emissive ? genitalia_vagina_emissive.Copy() : list(FALSE, FALSE, FALSE)
		character.belly = genitalia_belly
		character.belly_size = genitalia_belly_size
		character.belly_color = genitalia_belly_color
		character.belly_emissive = genitalia_belly_emissive ? genitalia_belly_emissive.Copy() : list(FALSE, FALSE, FALSE)
		character.testicles = genitalia_testicles
		character.testicles_size = genitalia_testicles_size
		character.testicles_color = genitalia_testicles_color
		character.testicles_color_secondary = genitalia_testicles_color_secondary
		character.testicles_emissive = genitalia_testicles_emissive ? genitalia_testicles_emissive.Copy() : list(FALSE, FALSE, FALSE)
		character.update_genitals(FALSE)

/datum/species/resurgentis/randomize_character_preferences(datum/preferences/prefs)
	. = ..()
	prefs.genitalia_ass_color = prefs.body_color
	prefs.genitalia_boobs_color = prefs.body_color
	prefs.genitalia_boobs_color_secondary = prefs.blood_color
	prefs.genitalia_boobs_emissive = list(FALSE, TRUE, FALSE)
	prefs.genitalia_cock_color = prefs.body_color
	prefs.genitalia_testicles_color = prefs.body_color
	prefs.genitalia_vagina_color = prefs.blood_color
	prefs.genitalia_vagina_emissive = list(TRUE, FALSE, FALSE)
	prefs.genitalia_belly_color = prefs.body_color