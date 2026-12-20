// Restore the adult skill entries and milker restraints used by the KN neural station.

/obj/structure/bed/chair/kn/neural_station/post_buckle_mob(mob/living/affected_mob)
	affected_mob.layer = BELOW_MOB_LAYER
	if(LAZYLEN(buckled_mobs))
		if(ishuman(buckled_mobs[1]))
			current_occupant = buckled_mobs[1]
	if(!current_occupant)
		return FALSE
	if(current_occupant.handcuffed)
		return FALSE
	var/obj/item/restraints/handcuffs/milker/cuffs = new(current_occupant)
	current_occupant.equip_to_slot_if_possible(cuffs, SLOT_HANDCUFFED, 1, 0, 1, 1)
	cuffs.parent_chair = WEAKREF(src)
	current_occupant.update_abstract_handcuffed()

/obj/structure/bed/chair/kn/neural_station/perform_extract(mob/living/carbon/human/target, mob/user)
	if(!can_extract(target))
		return FALSE
	if(!target.base_skills)
		to_chat(user, span_warning("Target has no base skills recorded!"))
		return FALSE
	var/datum/skills/base_copy = target.base_skills.Copy()
	loaded_disk.stored_name = target.real_name
	loaded_disk.stored_skills = base_copy
	var/list/skill_names = list(
		"unarmed","melee_weapons","combat","pistols","shotguns",
		"rifles","smgs","heavy_weapons","smartgun","engineer",
		"construction","leadership","medical","surgery","pilot",
		"police","powerloader","large_vehicle","mech","stamina","sex","chemistry")
	var/list/old_values = list()
	for(var/skill in skill_names)
		old_values[skill] = target.skills.vars[skill]
	target.adjustCloneLoss(25)
	var/datum/status_effect/skill_modifier/extraction/existing_effect = target.has_status_effect(/datum/status_effect/skill_modifier/extraction)
	if(existing_effect)
		qdel(existing_effect)
	var/datum/status_effect/skill_modifier/extraction/extract_effect = target.apply_status_effect(/datum/status_effect/skill_modifier/extraction)
	if(!extract_effect)
		to_chat(user, span_warning("Extraction failed!"))
		return FALSE
	target.extract_count++
	if(target.client)
		addtimer(CALLBACK(target, /mob/living/carbon/human/proc/enable_skill_restore), 5 MINUTES)
	to_chat(user, span_notice("Extraction complete. Neurodisk encoded with [target]'s base skills."))
	to_chat(target, span_userdanger("Your mind feels distorted... You should rest in a cryotube."))
	if(attached_console)
		var/list/changes = list()
		for(var/skill in skill_names)
			var/old_val = old_values[skill]
			var/new_val = target.skills.vars[skill]
			if(old_val != new_val)
				changes += list(list("skill" = skill, "from" = old_val, "to" = new_val))
		var/extractor_name = user ? user.real_name : "Unknown"
		attached_console.logs += list(list(
			"time" = stationTimestamp(),
			"text" = "[stationTimestamp()] : Extracted from [target.real_name] by [extractor_name]",
			"type" = "extract",
			"changes" = changes
		))
	return TRUE

/obj/structure/bed/chair/kn/neural_station/perform_imprint(mob/living/carbon/human/target, mob/user)
	if(!can_imprint(target))
		return FALSE
	if(!target.base_skills)
		to_chat(user, span_warning("Target has no base skills recorded!"))
		return FALSE
	if(!loaded_disk?.stored_skills)
		to_chat(user, span_warning("Disk data is corrupted!"))
		return FALSE
	var/datum/skills/disk_skills = loaded_disk.stored_skills
	var/datum/skills/target_base = target.base_skills
	var/datum/skills/target_current = target.skills
	var/list/skills_to_apply = list()
	var/list/skill_names = list(
		"unarmed","melee_weapons","combat","pistols","shotguns",
		"rifles","smgs","heavy_weapons","smartgun","engineer",
		"construction","leadership","medical","surgery","pilot",
		"police","powerloader","large_vehicle","mech","stamina","sex","chemistry")
	for(var/skill in skill_names)
		var/base_value = target_base.vars[skill]
		var/disk_value = disk_skills.vars[skill]
		var/current_value = target_current.vars[skill]
		if(disk_value > base_value && disk_value > current_value)
			skills_to_apply[skill] = disk_value
	if(!skills_to_apply.len)
		to_chat(user, span_warning("No skills were improved by this imprint."))
		return FALSE
	var/list/old_values = list()
	for(var/skill in skill_names)
		old_values[skill] = target_current.vars[skill]
	var/datum/status_effect/skill_modifier/imprint/existing_effect = target.has_status_effect(/datum/status_effect/skill_modifier/imprint)
	if(existing_effect)
		qdel(existing_effect)
	var/datum/status_effect/skill_modifier/imprint/imprint_effect = target.apply_status_effect(/datum/status_effect/skill_modifier/imprint)
	if(!imprint_effect)
		to_chat(user, span_warning("Imprint failed!"))
		return FALSE
	imprint_effect.skills_to_apply = skills_to_apply
	if(!imprint_effect.apply_imprint())
		qdel(imprint_effect)
		to_chat(user, span_warning("Imprint failed!"))
		return FALSE
	if(target.client)
		addtimer(CALLBACK(target, /mob/living/carbon/human/proc/enable_skill_restore), 5 MINUTES)
	target.adjustCloneLoss(25)
	to_chat(user, span_notice("Imprint complete. [target]'s skills have been enhanced."))
	to_chat(target, span_userdanger("A wave of disorientation washes over you."))
	if(attached_console)
		var/list/changes = list()
		for(var/skill in skills_to_apply)
			var/old_val = old_values[skill]
			var/new_val = target.skills.vars[skill]
			if(old_val != new_val)
				changes += list(list("skill" = skill, "from" = old_val, "to" = new_val))
		var/imprinter_name = user ? user.real_name : "Unknown"
		attached_console.logs += list(list(
			"time" = stationTimestamp(),
			"text" = "[stationTimestamp()] : Imprinted [loaded_disk.stored_name] into [target.real_name] by [imprinter_name]",
			"type" = "imprint",
			"changes" = changes
		))
	loaded_disk.stored_name = null
	loaded_disk.stored_skills = null
	return TRUE

// The base extraction handler populates the base skill lists before calling its
// parent handler. Inject the adult sex skill at that point so it is applied
// together with the base skills and stored for later skill restoration.
/datum/status_effect/skill_modifier/on_apply()
	if(istype(src, /datum/status_effect/skill_modifier/extraction))
		var/datum/status_effect/skill_modifier/extraction/extract = src
		var/mob/living/carbon/human/human_owner = owner
		if(istype(human_owner) && human_owner.skills)
			extract.pre_extraction_skills[SKILL_SEX] = human_owner.skills.sex
			if(human_owner.skills.sex > 0)
				extract.skill_differences[SKILL_SEX] = -1
	return ..()

/obj/machinery/computer/neural_station_console/ui_data(mob/user)
	var/list/data = list()
	if(!linked_station)
		data["error"] = "No neural station linked."
		return data
	var/mob/living/carbon/human/target = linked_station.current_occupant
	data["has_disk"] = !!linked_station?.loaded_disk
	data["disk_has_data"] = linked_station?.loaded_disk && linked_station.loaded_disk.stored_name ? TRUE : FALSE
	data["disk_name"] = linked_station?.loaded_disk?.stored_name
	var/list/formatted_logs = list()
	for(var/list/log_entry in logs)
		var/list/formatted_entry = list()
		formatted_entry["text"] = log_entry["text"]
		formatted_entry["type"] = log_entry["type"]
		var/list/formatted_changes = list()
		for(var/list/change in log_entry["changes"])
			var/formatted_skill = capitalize(replacetext(change["skill"], "_", " "))
			formatted_changes += list(list(
				"skill" = formatted_skill,
				"from" = change["from"],
				"to" = change["to"],
				"direction" = (change["to"] > change["from"] ? "up" : "down")
			))
		formatted_entry["changes"] = formatted_changes
		formatted_logs += list(formatted_entry)
	var/list/reversed_logs = list()
	for(var/i = formatted_logs.len; i >= 1; i--)
		reversed_logs += list(formatted_logs[i])
	data["logs"] = reversed_logs
	if(!target)
		data["no_target"] = TRUE
		return data
	data["target_name"] = target.real_name
	data["health"] = target.health
	data["brute"] = target.getBruteLoss()
	data["burn"] = target.getFireLoss()
	data["toxin"] = target.getToxLoss()
	data["clone"] = target.getCloneLoss()
	data["brain"] = target.getBrainLoss()
	data["oxy"] = target.getOxyLoss()
	var/list/skills_data = list()
	if(target.base_skills && target.skills)
		var/list/skill_names = list(
			"unarmed","melee_weapons","combat","pistols","shotguns",
			"rifles","smgs","heavy_weapons","smartgun","engineer",
			"construction","leadership","medical","surgery","pilot",
			"police","powerloader","large_vehicle","mech","stamina","sex","chemistry")
		for(var/skill in skill_names)
			var/base_value = target.base_skills.vars[skill]
			var/current_value = target.skills.vars[skill]
			var/color = "white"
			if(current_value < base_value)
				color = "red"
			else if(current_value > base_value)
				color = "green"
			skills_data += list(list(
				"name" = skill,
				"base" = base_value,
				"current" = current_value,
				"color" = color))
	data["skills"] = skills_data
	return data
