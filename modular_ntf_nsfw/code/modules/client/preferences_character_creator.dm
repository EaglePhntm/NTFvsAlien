// Adult character-creator rows, preview modes, and preference UI hooks. The
// base PlayerPreferences UI no longer knows about these fields; the module
// restores the original row/action helpers and TGUI data only when compiled in.

/datum/preferences/proc/character_creator_genital_color_count(id)
	switch(id)
		if("genitalia_boobs")
			return 2
		if("genitalia_ass")
			return 1
		if("genitalia_cock")
			return 2
		if("genitalia_vagina")
			return 1
		if("genitalia_belly")
			return 1
		if("genitalia_testicles")
			return 2
	return 0

/datum/preferences/proc/character_creator_genital_color_var(id, color_index)
	switch(id)
		if("genitalia_boobs")
			return color_index == 2 ? "genitalia_boobs_color_secondary" : "genitalia_boobs_color"
		if("genitalia_ass")
			return "genitalia_ass_color"
		if("genitalia_cock")
			return color_index == 2 ? "genitalia_cock_color_secondary" : "genitalia_cock_color"
		if("genitalia_vagina")
			return "genitalia_vagina_color"
		if("genitalia_belly")
			return "genitalia_belly_color"
		if("genitalia_testicles")
			return color_index == 2 ? "genitalia_testicles_color_secondary" : "genitalia_testicles_color"
	return null

/datum/preferences/proc/character_creator_genital_emissive_var(id)
	return "[id]_emissive"

/proc/genital_emissive_forced(id, color_index, datum/species/check_species)
	if(!check_species)
		return FALSE
	if(id == "genitalia_boobs" && color_index == 2)
		return !!check_species.force_nipple_emissive
	if(id == "genitalia_vagina" && color_index == 1)
		return !!check_species.force_vagina_emissive
	return FALSE

/datum/preferences/proc/character_creator_genital_color_action(id, color_index)
	return character_creator_genital_color_var(id, color_index)

/datum/preferences/proc/character_creator_genital_color_label(id, color_index)
	var/list/genital_names = list(
		"genitalia_ass" = "Butt",
		"genitalia_boobs" = "Breast",
		"genitalia_cock" = "Penis",
		"genitalia_vagina" = "Vagina",
		"genitalia_belly" = "Belly",
		"genitalia_testicles" = "Testicle",
	)
	var/genital_name = genital_names[id] || "Feature"
	return color_index == 2 ? "[genital_name] Color 2" : "[genital_name] Color"

/datum/preferences/proc/character_creator_breast_sizes()
	return list("Flat", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "R", "S", "T")

/datum/preferences/proc/character_creator_breast_size_label(size_number)
	var/list/sizes = character_creator_breast_sizes()
	var/size_index = sanitize_integer(size_number, 0, length(sizes) - 1, initial(genitalia_boobs_size)) + 1
	return sizes[size_index] || "C"

/datum/preferences/proc/character_creator_breast_size_number(size_label)
	var/list/sizes = character_creator_breast_sizes()
	var/size_index = sizes.Find(size_label)
	if(!size_index)
		return initial(genitalia_boobs_size)
	return size_index - 1

/datum/preferences/proc/character_creator_genital_options(id)
	switch(id)
		if("genitalia_boobs")
			return list(
				"None" = null,
				"Pair" = "pair",
				"Quad" = "quad",
				"Sextuple" = "sextuple",
			)
		if("genitalia_ass")
			return list(
				"None" = null,
				"Pair" = "pair",
			)
		if("genitalia_cock")
			return list(
				"Default" = null,
				"Human" = "human",
				"Knotted" = "knotted",
				"Flared" = "flared",
				"Barbed Knot" = "barbknot",
				"Tapered" = "tapered",
				"Tentacle" = "tentacle",
				"Hemi" = "hemi",
				"Knotted Hemi" = "hemiknot",
				"Nondescript" = "nondescript",
			)
		if("genitalia_cock_storage")
			if(!cock_style_supports_storage(genitalia_cock))
				return list()
			return GLOB.possible_cock_storage
		if("genitalia_testicles")
			return list(
				"None" = null,
				"Pair" = "pair",
				"Internal" = "internal",
				"Sheathed Pair" = "sheath",
			)
		if("genitalia_vagina")
			return list(
				"Default" = null,
				"Human" = "human",
				"Gaping" = "gaping",
				"Tentacle" = "tentacle",
				"Dentata" = "dentata",
				"Hairy" = "hairy",
				"Extra Hairy" = "extrahairy",
				"Furred" = "furred",
				"Spade" = "spade",
				"Cloaca" = "cloaca",
				"Taur" = "taur",
			)
		if("genitalia_belly")
			return list(
				"None" = null,
				"Belly" = "pair",
			)
	return list()

/// Adds one modernized character-creator row as flat top-level TGUI data.
///
/// BYOND serializes nested lists differently across older TGUI paths, so the
/// modern creator island intentionally avoids nested row objects for discovery.
/// `character_creator_genital_row_ids` lists the row ids, and each row stores
/// its data under `character_creator_<id>_*`.

/datum/preferences/proc/write_character_creator_genital_data(list/data)
	var/list/row_ids = list()
	data["character_creator_genital_row_ids"] = row_ids
	data["character_creator_genital_row_count"] = 0

	add_character_creator_flat_row(data, row_ids, "genitalia_boobs", "Breasts", character_creator_genital_options("genitalia_boobs"), null, genitalia_boobs, "None", "genitalia_boobs_size", character_creator_breast_size_label(genitalia_boobs_size), "breast", null, null, "soft_anatomy")
	add_character_creator_flat_row(data, row_ids, "genitalia_ass", "Butt", character_creator_genital_options("genitalia_ass"), null, genitalia_ass, "None", "genitalia_ass_size", genitalia_ass_size || initial(genitalia_ass_size), "number", 1, 8, "soft_anatomy")
	add_character_creator_flat_row(data, row_ids, "genitalia_cock", "Penis", character_creator_genital_options("genitalia_cock"), null, genitalia_cock, "Default", "genitalia_cock_size", genitalia_cock_size || initial(genitalia_cock_size), "penis_range", null, null, "soft_anatomy")
	if(cock_style_supports_storage(genitalia_cock))
		add_character_creator_flat_row(data, row_ids, "genitalia_cock_storage", "Penis Sheath", character_creator_genital_options("genitalia_cock_storage"), null, genitalia_cock_storage, "None", group = "soft_anatomy")
	add_character_creator_flat_row(data, row_ids, "genitalia_testicles", "Testicles", character_creator_genital_options("genitalia_testicles"), null, genitalia_testicles, "None", "genitalia_testicles_size", genitalia_testicles_size || initial(genitalia_testicles_size), "number", 0, 8, "soft_anatomy")
	add_character_creator_flat_row(data, row_ids, "genitalia_vagina", "Vagina", character_creator_genital_options("genitalia_vagina"), null, genitalia_vagina, "Default", null, null, null, null, null, "soft_anatomy")
	add_character_creator_flat_row(data, row_ids, "genitalia_belly", "Belly", character_creator_genital_options("genitalia_belly"), null, genitalia_belly, "None", "genitalia_belly_size", genitalia_belly_size || initial(genitalia_belly_size), "number", 0, 10, "soft_anatomy")
	var/datum/species/creator_species = GLOB.all_species[species]
	for(var/id in row_ids)
		var/color_count = character_creator_genital_color_count(id)
		data["character_creator_[id]_color_count"] = color_count
		for(var/color_index in 1 to color_count)
			var/color_var = character_creator_genital_color_var(id, color_index)
			data["character_creator_[id]_color_[color_index]"] = vars[color_var]
			data["character_creator_[id]_color_action_[color_index]"] = character_creator_genital_color_action(id, color_index)
			var/list/emissive_list = vars[character_creator_genital_emissive_var(id)]
			var/forced_emissive = genital_emissive_forced(id, color_index, creator_species)
			data["character_creator_[id]_emissive_[color_index]"] = forced_emissive || (allow_emissives && islist(emissive_list) && emissive_list[color_index])
			data["character_creator_[id]_emissive_forced_[color_index]"] = forced_emissive
			data["character_creator_[id]_emissive_action_[color_index]"] = "toggle_character_creator_emissive"
	data["character_creator_genital_row_ids"] = row_ids
	data["character_creator_genital_row_count"] = length(row_ids)

/datum/preferences/proc/apply_character_creator_preview_mode(mob/living/carbon/human/dummy/mannequin)
	switch(preference_preview_mode)
		if("naked_aroused")
			mannequin.cock_state = COCK_STATE_ERECT
		if("naked")
			mannequin.cock_state = mannequin.cock_storage ? COCK_STATE_STORED : COCK_STATE_FLACCID
		else
			mannequin.cock_state = mannequin.cock_storage ? COCK_STATE_STORED : COCK_STATE_FLACCID

/datum/preferences/write_character_creator_accessory_data(list/data)
	write_character_creator_genital_data(data)
	return ..()

/datum/preferences/character_creator_preview_modes()
	var/list/modes = ..()
	modes["Naked"] = "naked"
	modes["Naked - Aroused"] = "naked_aroused"
	return modes

/datum/preferences/render_character_creator_preview_body(mob/living/carbon/human/dummy/mannequin)
	var/datum/job/previewJob
	var/highest_pref = JOBS_PRIORITY_NEVER
	if(preference_preview_mode == "job" && LAZYLEN(SSjob.occupations))
		for(var/job in job_preferences)
			if(job_preferences[job] > highest_pref)
				previewJob = SSjob.GetJob(job)
				highest_pref = job_preferences[job]

	copy_to(mannequin)
	mannequin.set_species(species)
	apply_character_creator_preview_mode(mannequin)

	if(previewJob)
		mannequin.job = previewJob
		previewJob.equip_dummy(mannequin, preference_source = parent)

	mannequin.update_genitals()
	return mannequin

/datum/preferences/sanitize_character_appearance_for_render()
	. = ..()
	if(.)
		sanitize_adult_character_preferences()
		enforce_species_forced_emissives()
	return .

/datum/preferences/enforce_species_forced_emissives()
	..()
	var/datum/species/current_species = GLOB.all_species[species]
	if(!current_species)
		return
	if(current_species.force_nipple_emissive)
		var/list/boobs_emissives = sanitize_character_creator_emissive_list(genitalia_boobs_emissive)
		boobs_emissives[2] = TRUE
		genitalia_boobs_emissive = boobs_emissives
	if(current_species.force_vagina_emissive)
		var/list/vagina_emissives = sanitize_character_creator_emissive_list(genitalia_vagina_emissive)
		vagina_emissives[1] = TRUE
		genitalia_vagina_emissive = vagina_emissives

/datum/preferences/handle_character_creator_accessory_action(action, mob/user, list/params = list())

	if(action in list("togglePreference", "setRoleHudIcon", "setFreeuseHudIcon"))
		return handle_sex_preferences_ui_action(user, action, params)
	if(action == "nsfwprofile_pic")
		var/new_record = trim(html_encode(params["nsfwprofilePic"]), MAX_MESSAGE_LEN)
		if(!new_record)
			return FALSE
		if(new_record == "!clear")
			new_record = ""
		nsfwprofile_pic = new_record
		return TRUE
	if(action == "xenogender")
		var/new_xgender = text2num(params["newValue"])
		if(!isnum(new_xgender))
			return FALSE
		new_xgender = round(new_xgender)
		xenogender = new_xgender
		return TRUE
	if(action == "toggle_genital_size_controls")
		use_genital_size_controls = !use_genital_size_controls
		update_preview_icon()
		return TRUE

	var/list/genital_actions = list(
		"genitalia_ass" = list("label" = "Butt", "pref" = "genitalia_ass"),
		"genitalia_boobs" = list("label" = "Breasts", "pref" = "genitalia_boobs"),
		"genitalia_cock" = list("label" = "Penis", "pref" = "genitalia_cock"),
		"genitalia_cock_storage" = list("label" = "Penis Sheath", "pref" = "genitalia_cock_storage"),
		"genitalia_vagina" = list("label" = "Vagina", "pref" = "genitalia_vagina"),
		"genitalia_belly" = list("label" = "Belly", "pref" = "genitalia_belly"),
		"genitalia_testicles" = list("label" = "Testicles", "pref" = "genitalia_testicles"),
	)
	if(action == "set_character_creator_value")
		var/field = params["field"]
		var/chosen_value = params["value"]
		if(!(field in genital_actions))
			return FALSE
		var/list/genital_data = genital_actions[field]
		var/list/values = character_creator_genital_options(field)
		if(chosen_value == "")
			chosen_value = null
		var/found_value = FALSE
		for(var/entry in values)
			if(values[entry] == chosen_value)
				found_value = TRUE
				break
		if(!found_value)
			return TRUE
		vars[genital_data["pref"]] = chosen_value
		if(field == "genitalia_cock" && !cock_style_supports_storage(genitalia_cock))
			genitalia_cock_storage = initial(genitalia_cock_storage)
		if(field in list("genitalia_cock_storage", "genitalia_vagina"))
			normalize_cock_storage_state()
		queue_preview_icon_update()
		return TRUE

	if(action == "set_character_creator_part_value")
		var/field = params["field"]
		var/chosen_value = params["value"]
		var/list/part_definition = character_creator_part_definition(field)
		if(!part_definition)
			return FALSE
		var/list/values = part_definition["values"]
		var/found_value = FALSE
		for(var/entry in values)
			if(values[entry] == chosen_value)
				found_value = TRUE
				break
		if(!found_value)
			return TRUE
		vars[part_definition["pref"]] = chosen_value
		normalize_character_creator_parts(field)
		queue_preview_icon_update()
		return TRUE

	if(action == "toggle_character_creator_emissive")
		var/field = params["field"]
		var/color_index = sanitize_integer(params["color_index"], 1, 3, 1)
		if(field in genital_actions)
			if(genital_emissive_forced(field, color_index, GLOB.all_species[species]))
				return TRUE
		var/emissive_var
		if(field in genital_actions)
			emissive_var = character_creator_genital_emissive_var(field)
		else if(character_creator_part_definition(field))
			emissive_var = character_creator_emissive_var(field)
		if(!emissive_var)
			return FALSE
		var/list/emissive_list = sanitize_character_creator_emissive_list(vars[emissive_var])
		emissive_list[color_index] = !emissive_list[color_index]
		vars[emissive_var] = emissive_list
		queue_preview_icon_update()
		return TRUE

	if(action == "toggle_quad_eyes")
		quad_eyes = !quad_eyes
		queue_preview_icon_update()
		return TRUE

	if(action == "quad_eyes_offset")
		quad_eyes_offset = sanitize_integer(params["newValue"], -2, 2, initial(quad_eyes_offset))
		queue_preview_icon_update()
		return TRUE

	if(action == "quad_eyes_offset_width")
		quad_eyes_offset_width = sanitize_integer(params["newValue"], -2, 2, initial(quad_eyes_offset_width))
		queue_preview_icon_update()
		return TRUE

	if(action == "add_character_creator_marking")
		ensure_body_marking_references()
		sanitize_body_markings()
		var/zone = params["zone"]
		if(!(zone in GLOB.marking_zones))
			return TRUE
		var/list/choices = GLOB.body_markings_per_limb[zone]
		if(!length(choices))
			return TRUE
		if(!body_markings[zone])
			body_markings[zone] = list()
		if(length(body_markings[zone]) >= MAXIMUM_MARKINGS_PER_LIMB)
			return TRUE
		var/marking_name = choices[1]
		var/datum/body_marking/marking = GLOB.body_markings[marking_name]
		body_markings[zone][marking_name] = list(marking.get_default_color(null), FALSE)
		queue_preview_icon_update()
		return TRUE

	if(action == "remove_character_creator_marking")
		sanitize_body_markings()
		var/zone = params["zone"]
		var/row_id = params["row_id"]
		if(!(zone in GLOB.marking_zones) || !islist(body_markings[zone]))
			return TRUE
		var/list/new_markings = list()
		var/marking_index = 0
		for(var/marking_name in body_markings[zone])
			marking_index++
			if(row_id == body_marking_row_id(zone, marking_index))
				continue
			new_markings[marking_name] = body_markings[zone][marking_name]
		if(length(new_markings))
			body_markings[zone] = new_markings
		else
			body_markings -= zone
		queue_preview_icon_update()
		return TRUE

	if(action == "set_character_creator_marking")
		ensure_body_marking_references()
		sanitize_body_markings()
		var/zone = params["zone"]
		var/row_id = params["row_id"]
		var/new_marking_name = params["marking_name"]
		if(!(zone in GLOB.marking_zones) || !(new_marking_name in GLOB.body_markings_per_limb[zone]) || !islist(body_markings[zone]))
			return TRUE
		var/list/new_markings = list()
		var/marking_index = 0
		for(var/marking_name in body_markings[zone])
			marking_index++
			if(row_id == body_marking_row_id(zone, marking_index))
				new_markings[new_marking_name] = body_markings[zone][marking_name]
				continue
			new_markings[marking_name] = body_markings[zone][marking_name]
		body_markings[zone] = new_markings
		queue_preview_icon_update()
		return TRUE

	if(action == "color_character_creator_marking")
		sanitize_body_markings()
		var/zone = params["zone"]
		var/row_id = params["row_id"]
		if(!(zone in GLOB.marking_zones) || !islist(body_markings[zone]))
			return TRUE
		var/marking_index = 0
		for(var/marking_name in body_markings[zone])
			marking_index++
			if(row_id != body_marking_row_id(zone, marking_index))
				continue
			var/new_color = input_preference_color(user, "Choose your marking color:", "Marking Color", body_marking_entry_color(body_markings[zone][marking_name]))
			if(new_color)
				body_markings[zone][marking_name][1] = new_color
				queue_preview_icon_update()
			return TRUE

	if(action == "toggle_character_creator_marking_emissive")
		sanitize_body_markings()
		var/zone = params["zone"]
		var/row_id = params["row_id"]
		if(!(zone in GLOB.marking_zones) || !islist(body_markings[zone]))
			return TRUE
		var/marking_index = 0
		for(var/marking_name in body_markings[zone])
			marking_index++
			if(row_id != body_marking_row_id(zone, marking_index))
				continue
			body_markings[zone][marking_name][2] = !body_marking_entry_emissive(body_markings[zone][marking_name])
			queue_preview_icon_update()
			return TRUE

	if(action in genital_actions)
		var/list/genital_data = genital_actions[action]
		var/list/values = character_creator_genital_options(action)
		var/choice = params["newValue"]
		if(choice && !(choice in values))
			return TRUE
		if(!choice)
			choice = tgui_input_list(user, "Choose your [lowertext(genital_data["label"])].", genital_data["label"], values)
		if(!choice)
			return TRUE
		vars[genital_data["pref"]] = values[choice]
		if(action == "genitalia_cock" && !cock_style_supports_storage(genitalia_cock))
			genitalia_cock_storage = initial(genitalia_cock_storage)
		if(action in list("genitalia_cock_storage", "genitalia_vagina"))
			normalize_cock_storage_state()
		queue_preview_icon_update()
		return TRUE

	switch(action)
		if("sync_character_creator_colors_to_body")
			var/field = params["field"]
			var/body_color_to_copy = sanitize_hexcolor(body_color, 6, TRUE, initial(body_color))
			if(field in genital_actions)
				for(var/color_index in 1 to character_creator_genital_color_count(field))
					var/color_var = character_creator_genital_color_var(field, color_index)
					if(color_var)
						vars[color_var] = body_color_to_copy
				queue_preview_icon_update()
				return TRUE
			if(field in character_creator_part_ids())
				var/list/part_definition = character_creator_part_definition(field)
				var/color_count = part_definition?["colors"] || 0
				for(var/color_index in 1 to color_count)
					var/color_var = character_creator_color_var(field, color_index)
					if(color_var)
						vars[color_var] = body_color_to_copy
				queue_preview_icon_update()
				return TRUE
		if("genitalia_ass_size")
			genitalia_ass_size = sanitize_integer(params["newValue"], 1, 8, initial(genitalia_ass_size))
			queue_preview_icon_update()
			return TRUE
		if("genitalia_boobs_size")
			var/choice = params["newValue"]
			if(!choice)
				choice = tgui_input_list(user, "Choose your breast size.", "Breast Size", character_creator_breast_sizes())
			if(!choice)
				return TRUE
			if(!(choice in character_creator_breast_sizes()))
				return TRUE
			genitalia_boobs_size = character_creator_breast_size_number(choice)
			queue_preview_icon_update()
			return TRUE
		if("genitalia_cock_size")
			genitalia_cock_size = sanitize_integer(params["newValue"], 1, 7, initial(genitalia_cock_size))
			queue_preview_icon_update()
			return TRUE
		if("genitalia_belly_size")
			genitalia_belly_size = sanitize_integer(params["newValue"], 0, 10, initial(genitalia_belly_size))
			queue_preview_icon_update()
			return TRUE
		if("genitalia_testicles_size")
			genitalia_testicles_size = sanitize_integer(params["newValue"], 0, 8, initial(genitalia_testicles_size))
			queue_preview_icon_update()
			return TRUE

	for(var/genital_id in genital_actions)
		var/color_count = character_creator_genital_color_count(genital_id)
		for(var/color_index in 1 to color_count)
			var/color_action = character_creator_genital_color_action(genital_id, color_index)
			if(action != color_action)
				continue

			var/color_var = character_creator_genital_color_var(genital_id, color_index)
			var/new_color = input_preference_color(user, "Choose your [lowertext(character_creator_genital_color_label(genital_id, color_index))]:", character_creator_genital_color_label(genital_id, color_index), vars[color_var])
			if(!new_color)
				return TRUE
			vars[color_var] = new_color
			queue_preview_icon_update()
			return TRUE

	for(var/part_id in character_creator_part_ids())
		var/list/part_definition = character_creator_part_definition(part_id)
		if(action == part_id)
			var/part_name = part_definition["label"]
			var/choice = tgui_input_list(user, "Choose your [lowertext(part_name)].", part_name, part_definition["values"])
			if(!choice)
				return TRUE
			vars[part_definition["pref"]] = choice
			normalize_character_creator_parts()
			queue_preview_icon_update()
			return TRUE

		var/color_count = part_definition["colors"] || 0
		for(var/color_index in 1 to color_count)
			var/color_action = character_creator_color_action(part_id, color_index)
			if(action != color_action)
				continue

			var/color_var = character_creator_color_var(part_id, color_index)
			var/new_color = input_preference_color(user, "Choose your [lowertext(character_creator_accessory_color_label(part_id, color_index))]:", character_creator_accessory_color_label(part_id, color_index), vars[color_var])
			if(!new_color)
				return TRUE
			vars[color_var] = new_color
			queue_preview_icon_update()
			return TRUE

	return FALSE

/datum/preferences/ui_data(mob/user)
	. = ..()
	if(!.)
		return
	var/list/sex_preferences_data = sex_preferences_ui_data()
	for(var/key in sex_preferences_data)
		.[key] = sex_preferences_data[key]
	.["genitalia_ass_color"] = genitalia_ass_color
	.["genitalia_boobs_color"] = genitalia_boobs_color
	.["genitalia_boobs_color_secondary"] = genitalia_boobs_color_secondary
	.["genitalia_cock_color"] = genitalia_cock_color
	.["genitalia_cock_color_secondary"] = genitalia_cock_color_secondary
	.["genitalia_vagina_color"] = genitalia_vagina_color
	.["genitalia_belly_color"] = genitalia_belly_color
	.["genitalia_testicles_color"] = genitalia_testicles_color
	.["genitalia_testicles_color_secondary"] = genitalia_testicles_color_secondary
	.["use_genital_size_controls"] = use_genital_size_controls
	.["nsfwprofile_pic"] = html_decode(nsfwprofile_pic)
	return .
