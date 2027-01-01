// Lets admins hand out objectives, in any mode. The ones an insurgency gives out by itself show up here too.

/// Something only admins can tell whether it's done
/datum/faction_task/custom

/datum/faction_task/custom/details()
	return list("Command keeps track of this one.")

ADMIN_VERB(faction_objectives, R_ADMIN|R_FUN, "Faction Objectives", "Give factions new objectives, and keep track of them.", ADMIN_CATEGORY_MAIN)
	var/static/datum/admin_objectives/panel = new
	panel.ui_interact(user.mob)

/datum/admin_objectives

/datum/admin_objectives/ui_state(mob/user)
	return ADMIN_STATE(R_ADMIN|R_FUN)

/datum/admin_objectives/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "AdminObjectives", "Faction Objectives")
		ui.open()

/// Kinds of objectives that keep track of themselves, by the name admins see
/datum/admin_objectives/proc/get_kinds()
	var/static/list/kinds = list(
		"Take prisoners" = /datum/faction_task/take_prisoners,
		"Kill fighters" = /datum/faction_task/kill_enemies,
		"Kill or capture their leader" = /datum/faction_task/get_leader,
	)
	return kinds

/datum/admin_objectives/proc/get_factions()
	var/list/factions = list()
	for(var/faction in SSticker.mode?.factions)
		factions |= faction
	factions |= list(FACTION_TERRAGOV, FACTION_SOM, FACTION_ICC, FACTION_VSD, FACTION_CLF, FACTION_CULT, FACTION_XENO_NORMAL)
	return factions

/datum/admin_objectives/ui_static_data(mob/user)
	var/list/kinds = list()
	for(var/kind in get_kinds())
		kinds += kind
	return list("factions" = get_factions(), "kinds" = kinds)

/datum/admin_objectives/ui_data(mob/user)
	var/list/objectives = list()
	for(var/datum/faction_task/task AS in GLOB.faction_tasks.tasks)
		objectives += list(list(
			"ref" = REF(task),
			"faction" = task.faction,
			"title" = capitalize(task.short_text),
			"text" = task.text,
			"count" = task.count_text(),
			"done" = task.is_done(),
			"custom" = istype(task, /datum/faction_task/custom),
		))
	return list("objectives" = objectives)

/datum/admin_objectives/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(!check_rights_for(user.client, R_ADMIN|R_FUN))
		return
	if(action == "add")
		return add_objective(user, params)
	var/datum/faction_task/task = locate(params["ref"]) in GLOB.faction_tasks.tasks
	if(!task)
		return
	switch(action)
		if("progress")
			if(!istype(task, /datum/faction_task/custom))
				return
			task.progress = clamp(task.progress + (text2num(params["by"]) > 0 ? 1 : -1), 0, task.amount)
			tell_faction(task.faction, "<b>Objective:</b> [task.status_text()]")
			log_admin("[key_name(user)] set an objective of [task.faction] to [task.count_text()]: [task.text]")
			return TRUE
		if("announce")
			announce(task)
			return TRUE
		if("remove")
			tell_faction(task.faction, "<b>Objective called off:</b> [task.short_text]")
			GLOB.faction_tasks.tasks -= task
			log_admin("[key_name(user)] removed an objective from [task.faction]: [task.text]")
			message_admins("[ADMIN_TPMONTY(user)] has removed an objective from [task.faction].")
			qdel(task)
			return TRUE

/datum/admin_objectives/proc/add_objective(mob/user, list/params)
	var/faction = params["faction"]
	if(!(faction in get_factions()))
		return
	var/amount = clamp(round(text2num(params["amount"]) || 1), 1, 50)
	var/datum/faction_task/task
	var/task_type = get_kinds()[params["kind"]]
	if(task_type)
		var/enemy = params["enemy"]
		if(!(enemy in get_factions()) || enemy == faction)
			to_chat(user, span_warning("Pick another faction as the target."))
			return
		if(enemy == FACTION_XENO_NORMAL && task_type != /datum/faction_task/take_prisoners)
			to_chat(user, span_warning("That kind only works on humans. Write your own objective for xenos."))
			return
		if(task_type == /datum/faction_task/get_leader)
			amount = 1
		task = GLOB.faction_tasks.add_task(task_type, faction, enemy, amount)
	else
		var/title = clean_text(params["title"], 80)
		var/text = clean_text(params["text"], 600)
		if(!title || !text)
			to_chat(user, span_warning("An objective needs a title and a description."))
			return
		task = new /datum/faction_task/custom(faction, null, amount)
		task.short_text = title
		task.text = text
		GLOB.faction_tasks.tasks += task
	GLOB.faction_tasks.start()
	announce(task)
	log_admin("[key_name(user)] gave [faction] an objective: [task.text]")
	message_admins("[ADMIN_TPMONTY(user)] has given [faction] an objective: [task.text]")
	return TRUE

/// It's shown in chat as well as in windows, so it can't have any HTML in it.
/datum/admin_objectives/proc/clean_text(text, max_length)
	return trim(replacetext(replacetext(copytext_char("[text]", 1, max_length + 1), "<", ""), ">", ""))

/// Tells a faction about an objective, and has them remember it
/datum/admin_objectives/proc/announce(datum/faction_task/task)
	var/message = "<b>New objective:</b> [task.text]"
	tell_faction(task.faction, "<div class='boxed_message'>[message]</div>", 'sound/AI/commandreport.ogg')
	for(var/mob/living/person in GLOB.player_list)
		if(person.get_true_faction() == task.faction)
			person.mind?.store_memory(message)

/datum/admin_objectives/proc/tell_faction(faction, message, sound)
	for(var/mob/living/person in GLOB.player_list)
		if(person.get_true_faction() != faction)
			continue
		to_chat(person, span_notice(message))
		if(sound)
			SEND_SOUND(person, sound(sound, volume = 40))

// Insurgencies show tasks in their own way.

/datum/game_mode/get_status_tab_items(datum/dcs, mob/source, list/items)
	. = ..()
	if(!isliving(source) || istype(src, /datum/game_mode/infestation/secret_of_life/insurgency))
		return
	for(var/datum/faction_task/task AS in GLOB.faction_tasks.tasks_of(source.get_true_faction()))
		items += "Objective: [task.status_text()]"

/datum/game_mode/antag_report()
	. = ..()
	if(!istype(src, /datum/game_mode/infestation/secret_of_life/insurgency))
		. = "[.][GLOB.faction_tasks.report()]"
