/// Where and when the fighting was, on a map.
/datum/admin_window/combat_overview
	requires_logs = TRUE
	interface = "AdminCombatOverview"
	/// The /datum/fight id being looked at.
	var/selected_id
	/// Whether to leave out fights that no player was in.
	var/players_only = TRUE
	/// Only the heat overlay needs per-attack coordinates.
	var/show_heat = FALSE
	/// Seed the ordinary search field once per shortcut, including repeat clicks while open.
	var/search_text
	var/search_revision = 0
	refresh_time = 10 SECONDS

/datum/admin_window/combat_overview/proc/start_search(query)
	search_text = query
	search_revision++
	selected_id = null

/datum/admin_window/combat_overview/ui_close(mob/user)
	search_text = null
	return ..()

/datum/admin_window/combat_overview/ui_static_data(mob/user)
	if(ui_status(user) != UI_INTERACTIVE)
		return
	. = list()
	// Every level with a minimap: list("z", "name", "image", "width", "height", "x_offset", "y_offset")
	var/static/list/maps = list()
	var/static/levels_drawn = 0
	if(levels_drawn != length(SSmapping.z_list) && SSminimaps.initialized)
		levels_drawn = length(SSmapping.z_list)
		maps = list()
		for(var/datum/space_level/level AS in SSmapping.z_list)
			var/datum/hud_displays/minimap = SSminimaps.minimaps_by_z["[level.z_value]"]
			if(!minimap?.hud_image)
				continue
			var/icon/picture = minimap.hud_image
			maps += list(list(
				"z" = level.z_value,
				"name" = level.name,
				"image" = icon2base64(picture),
				"width" = picture.Width(),
				"height" = picture.Height(),
				"x_offset" = minimap.x_offset,
				"y_offset" = minimap.y_offset,
			))
	.["maps"] = maps

/datum/admin_window/combat_overview/ui_data(mob/user)
	. = ..()
	if(!.)
		return
	. += combat_data()

/datum/admin_window/combat_overview/proc/combat_data()
	. = list()
	var/list/fights = list()
	var/list/visible_ids = list()
	var/datum/fight/selected
	for(var/datum/fight/fight AS in SSround_history.fights)
		if(players_only && !fight.has_players)
			continue
		if(fight.id == selected_id)
			selected = fight
		if(show_heat)
			visible_ids["[fight.id]"] = TRUE
		fights += list(fight.summary())
	var/list/samples = list()
	if(show_heat)
		for(var/list/sample AS in SSround_history.attack_samples)
			if(selected ? sample[1] == selected.id : visible_ids["[sample[1]]"])
				samples += list(sample)
	.["show_heat"] = show_heat
	.["samples"] = samples
	.["now"] = world.time
	.["oldest_sample"] = show_heat && SSround_history.samples_trimmed ? seconds_since(SSround_history.attack_samples[1][4]) : null
	.["fights"] = fights
	.["selected"] = selected?.details()
	.["players_only"] = players_only
	.["search_text"] = search_text
	.["search_revision"] = search_revision
	.["round_seconds"] = SSticker.HasRoundStarted() ? (world.time - SSticker.round_start_time) / (1 SECONDS) : null
	var/list/explosions = list()
	for(var/datum/explosion_record/blast AS in SSround_history.explosions)
		if(blast.heavy)
			explosions += list(list("ago" = seconds_since(blast.time), "text" = capitalize(blast.describe())) + blast.place)
	.["explosions"] = explosions

/datum/fight/proc/summary()
	// Faction = how many of them fought.
	var/list/sides = list()
	var/list/player_keys = list()
	var/list/accounts = list()
	for(var/fighter_id in fighters)
		var/datum/fighter/fighter = fighters[fighter_id]
		sides[fighter.faction || "No faction"]++
		if(fighter.ckey)
			accounts += fighter.ckey
		player_keys += fighter.name
		if(fighter.key)
			player_keys += fighter.key
	return list(
		"id" = id,
		"started_ago" = seconds_since(first_time),
		"ended_ago" = seconds_since(last_time),
		"ongoing" = last_time + FIGHT_TIMEOUT > world.time,
		"attacks" = attacks,
		"own_side_attacks" = own_side_attacks,
		"deaths" = deaths,
		"has_players" = has_players,
		"sides" = sides,
		"accounts" = accounts,
		"activity" = minute_activity,
		"search" = "[jointext(player_keys, " ")] [jointext(areas, " ")]",
	) + summary_place()

/datum/fight/proc/details()
	. = summary()
	var/list/fighter_list = list()
	for(var/fighter_id in fighters)
		var/datum/fighter/fighter = fighters[fighter_id]
		fighter_list += list(list(
			"id" = fighter.id,
			"name" = fighter.name,
			"ckey" = fighter.ckey,
			"key" = fighter.key,
			"role" = fighter.role,
			"faction" = fighter.faction,
			"dealt" = fighter.dealt,
			"taken" = fighter.taken,
			"health_first" = isnull(fighter.health_first) ? null : round(fighter.health_first),
			"health_last" = isnull(fighter.health_last) ? null : round(fighter.health_last),
			"fate" = fighter.fate,
			"body_id" = fighter.body_id,
		))
	.["fighters"] = fighter_list
	var/list/line_list = list()
	for(var/line_id in lines)
		var/list/line = lines[line_id]
		line_list += list(line + list("first_ago" = seconds_since(line["first"]), "last_ago" = seconds_since(line["last"])))
	.["lines"] = line_list
	.["moments"] = with_ago(moments)
	.["areas"] = areas

/datum/admin_window/combat_overview/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	params ||= list()
	switch(action)
		if("clear_filters")
			start_search(null)
			players_only = FALSE
			return TRUE
		if("set_heat")
			show_heat = params["enabled"] == TRUE
			return TRUE
		if("select")
			selected_id = isnum(params["id"]) ? params["id"] : null
			return TRUE
		if("toggle_players_only")
			players_only = !players_only
			return TRUE

ADMIN_VERB(combat_overview, R_ADMIN, "Combat Overview", "See where and when the fighting was, who was in it and who died", ADMIN_CATEGORY_MAIN)
	if(!check_rights(R_LOG))
		return
	user.holder.get_admin_window(/datum/admin_window/combat_overview).show()
