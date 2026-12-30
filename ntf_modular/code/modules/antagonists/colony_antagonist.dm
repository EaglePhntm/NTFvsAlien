/*
 * An ordinary member of the round who secretly has another agenda.
 * They keep their job. Players are picked by /datum/antag_roller from those who opted in to the role.
 * To add a role, make a subtype with a name and description: it shows up in the preferences, the roll and the admin panel.
 */
/datum/antagonist/colony
	antagpanel_category = "Colony Antagonists"
	roundend_category = "colony antagonists"
	show_name_in_check_antagonists = TRUE
	show_in_antagpanel = FALSE
	/// What the preferences tab says about it.
	var/description = ""
	/// Who can be it, in words, for the preferences tab.
	var/who_can = "Any colony or NTC, SOM, KN job, except the marshals"
	/// How likely the roll picks it over the others. 0 keeps it out of the roll.
	var/weight = 10
	/// The most there can be at once. Subtypes inherit this unless they set their own max_count.
	max_count = 1
	/// Whether they use up one of the places the roll has. Recruits and people who arrive during the round don't.
	var/takes_antag_slot = TRUE
	/// Whether the authorities are looking for them, and how much they know.
	var/wanted = ANTAG_WANTED_UNKNOWN
	/// What the records call the suspect, when they don't know the name.
	var/suspect_name = "Unidentified Suspect"
	var/crime = "Unknown"
	var/crime_details = ""
	/// Their entry in the security records.
	var/datum/data/record/security_record
	var/datum/data/record/general_record
	/// Items they start with. Values are how many.
	var/list/gear = list()
	/// What they are told, a line each.
	var/list/briefing = list()

/datum/antagonist/colony/New()
	. = ..()
	job_rank = name

/// Whether the round could pick this person for the role.
/datum/antagonist/colony/proc/can_be_picked(mob/living/carbon/human/candidate)
	if(!ishuman(candidate) || !candidate.mind || !candidate.job || candidate.stat == DEAD)
		return FALSE
	if(LAZYLEN(candidate.mind.antag_datums))
		return FALSE
	if(!(candidate.job.faction in list(FACTION_TERRAGOV, FACTION_SOM, FACTION_VSD, FACTION_ICC)))
		return FALSE
	if(is_police_job(candidate.job))
		return FALSE
	// Prisoners are watched too closely, and synthetics have roles of their own.
	return !istype(candidate.job, /datum/job/survivor/prisoner) && !istype(candidate.job, /datum/job/survivor/synth) && !istype(candidate.job, /datum/job/terragov/silicon)

/// The people who are supposed to catch antagonists, and can edit their files.
/proc/is_police_job(datum/job/job)
	return istype(job, /datum/job/icc/security) || istype(job, /datum/job/survivor/marshal) || istype(job, /datum/job/terragov/security)

/datum/antagonist/colony/enabled_in_preferences(datum/mind/M)
	return antag_opted_in(ckey(M.key), name)

/// Whether that player ticked the role in their character's preferences.
/proc/antag_opted_in(player_ckey, role_name)
	if(!player_ckey)
		return FALSE
	var/client/player = GLOB.directory[player_ckey]
	var/datum/preferences/prefs = player?.prefs || GLOB.preferences_datums[player_ckey]
	return prefs && (role_name in prefs.antag_roles)

/// The roles in a saved list that exist, each once.
/proc/sanitize_antag_roles(list/saved_roles)
	. = list()
	if(!islist(saved_roles))
		return
	for(var/role_name in get_colony_roles())
		if(role_name in saved_roles)
			. += role_name

/// Whether the word filter refuses something a player typed for others to read. Tells them if so.
/proc/is_typed_text_refused(mob/user, text)
	text = html_decode(text)
	if((CAN_BYPASS_FILTER(user) || !is_ic_filtered(text)) && !NON_ASCII_CHECK(text))
		return FALSE
	to_chat(user, span_warning("You can't write that. Please reword it."))
	return TRUE

/datum/antagonist/colony/on_gain()
	make_objectives()
	. = ..()
	give_gear()
	if(wanted)
		make_records()

/datum/antagonist/colony/greet()
	var/list/lines = list("<b>[span_danger("You are the [name].")]</b>")
	for(var/line in briefing)
		lines += line
	to_chat(owner.current, "<div class='boxed_message'>[lines.Join("<br>")]</div>")
	SEND_SOUND(owner.current, sound('sound/effects/alert.ogg', volume = 40))
	antag_memory = briefing.Join("<br>")
	if(length(objectives))
		owner.announce_objectives()
	to_chat(owner.current, span_notice("You can read this again with <b>Notes</b> in the IC tab."))

/datum/antagonist/colony/farewell()
	to_chat(owner.current, span_userdanger("You are no longer the [name]."))

/datum/antagonist/colony/on_removal()
	clear_records()
	QDEL_LIST(objectives)
	return ..()

/// Fills [/datum/antagonist/var/objectives].
/datum/antagonist/colony/proc/make_objectives()
	return

/datum/antagonist/colony/proc/add_objective(objective_type)
	var/datum/objective/colony/objective = new objective_type
	objective.owner = owner
	objective.prepare()
	objectives += objective
	return objective

/datum/antagonist/colony/proc/give_gear()
	var/list/obj/item/leftovers = list()
	for(var/item_type in gear)
		for(var/i in 1 to (gear[item_type] || 1))
			var/obj/item/thing = new item_type(get_turf(owner.current))
			if(!owner.current.equip_to_slot_if_possible(thing, SLOT_IN_BACKPACK, TRUE, FALSE, FALSE, TRUE, TRUE))
				leftovers += thing
	if(!length(leftovers))
		return
	// A full bag must not leave a pile of evidence on the floor.
	var/list/obj/item/storage/spare_bags = list()
	for(var/obj/item/thing AS in leftovers)
		var/obj/item/storage/spare_bag
		for(var/obj/item/storage/bag AS in spare_bags)
			if(bag.storage_datum.can_be_inserted(thing, null, FALSE))
				spare_bag = bag
				break
		if(!spare_bag)
			spare_bag = new /obj/item/storage/backpack/satchel/norm(get_turf(owner.current))
			if(!spare_bag.storage_datum.can_be_inserted(thing, null, FALSE))
				qdel(spare_bag)
				give_item(thing)
				continue
			spare_bags += spare_bag
		spare_bag.storage_datum.handle_item_insertion(thing, TRUE)
	for(var/obj/item/storage/spare_bag AS in spare_bags)
		if(!owner.current.equip_to_slot_if_possible(spare_bag, SLOT_BACK, TRUE, FALSE, FALSE))
			give_item(spare_bag)

/// Hands them something: into the bag, a hand, or at their feet.
/datum/antagonist/colony/proc/give_item(obj/item/thing)
	var/mob/living/carbon/human/holder = owner.current
	if(!istype(holder))
		return
	if(holder.equip_to_slot_if_possible(thing, SLOT_IN_BACKPACK, TRUE, FALSE, FALSE, TRUE, TRUE))
		return
	if(holder.put_in_hands(thing))
		return
	// Some jobs start with both hands full. Their tool can lie on the floor, this can't.
	var/obj/item/put_down = holder.get_inactive_held_item()
	if(holder.dropItemToGround(put_down) && holder.put_in_hands(thing))
		to_chat(holder, span_notice("You put down \the [put_down] to hold \the [thing]."))
		return
	thing.forceMove(get_turf(holder))
	to_chat(holder, span_notice("\The [thing] is at your feet."))

/datum/antagonist/colony/antag_panel_data()
	switch(wanted)
		if(ANTAG_WANTED_UNKNOWN)
			return "Wanted, identity unknown to the authorities"
		if(ANTAG_WANTED_NAMED)
			return "Wanted by name"
	return "Not wanted"

/datum/antagonist/colony/roundend_report_header()
	return "<span class='header'>The colony's antagonists were:</span><br>"

/datum/antagonist/colony/get_admin_commands()
	. = ..()
	.["Give gear again"] = CALLBACK(src, PROC_REF(admin_give_gear))
	if(wanted == ANTAG_WANTED_UNKNOWN)
		.["Reveal their name"] = CALLBACK(src, PROC_REF(admin_reveal))

/datum/antagonist/colony/proc/admin_give_gear(mob/admin)
	give_gear()
	message_admins("[key_name_admin(admin)] gave [key_name_admin(owner)] their [name] gear again.")

/datum/antagonist/colony/proc/admin_reveal(mob/admin)
	reveal_identity()
	message_admins("[key_name_admin(admin)] put the name of [key_name_admin(owner)] on their [name] record.")

/// A living person this antagonist could be after, or null.
/datum/antagonist/colony/proc/pick_victim(list/exclude)
	var/list/victims = list()
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		if(person == owner.current || !person.mind || !person.ckey || !person.job || (person.mind in exclude))
			continue
		if(person.job.faction in list(FACTION_ICC))
			victims += person
	return length(victims) ? pick(victims) : null

/// Their objectives as a list, for their notes.
/datum/antagonist/proc/printed_objectives()
	var/list/lines = list()
	for(var/datum/objective/objective AS in objectives)
		lines += "- [objective.explanation_text]"
	return lines.Join("<br>")
