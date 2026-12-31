/// Everyone who connected this round, connected or not.
/datum/admin_window/player_overview
	interface = "AdminPlayerOverview"
	/// Whose row is unfolded.
	var/selected_ckey

/datum/admin_window/player_overview/ui_data(mob/user)
	. = ..()
	if(!.)
		return
	.["database_issue"] = database_issue()
	.["players"] = round_players(.["rights"]["ban"], show_history = .["rights"]["logs"])
	.["selected"] = selected_ckey
	.["round_started"] = SSticker.HasRoundStarted()

/datum/admin_window/player_overview/proc/round_players(show_identifiers, list/players = GLOB.player_details, show_history = FALSE)
	. = list()
	for(var/ckey in players)
		var/datum/player_details/details = players[ckey]
		if(!isnull(details.first_connected))
			. += list(details.overview_row(show_identifiers, show_history))

/datum/player_details/proc/overview_row(show_identifiers, show_history = FALSE)
	var/client/player = GLOB.directory[ckey]
	var/mob/body = get_mob()
	if(player)
		update_account(player)
	. = list(
		"ckey" = ckey,
		"key" = key,
		"name" = body?.name || last_name,
		"real_name" = body?.real_name || last_name,
		"role" = body ? describe_mob_role(body) : last_role,
		"faction" = body?.faction || last_faction,
		"kind" = body ? overview_kind(body) : "gone",
		"state" = body && isliving(body) ? overview_state(body) : null,
		"connected" = !!player,
		"disconnected_ago" = player ? null : seconds_since(disconnected_at),
		"idle" = player && player.inactivity > 5 MINUTES ? round(player.inactivity / (1 SECONDS)) : null,
		"rank" = rank,
		"ip" = show_identifiers ? ip : null,
		"cid" = show_identifiers ? cid : null,
		"names" = played_names,
	)
	. += body ? place_data(body) : last_place
	if(isobserver(body))
		var/datum/body_record/previous = previous_body(body)
		if(previous)
			// Keep the row and its ordinary jump tied to the observer.
			.["previous_kind"] = ispath(previous.mob_type, /mob/living/carbon/human) ? "human" : ispath(previous.mob_type, /mob/living/carbon/xenomorph) ? "xeno" : "other"
			.["previous_role"] = previous.role
			.["name"] = previous.name || .["name"]
			if(show_history)
				.["previous_id"] = previous.id

/// Roster and panel must agree. A ghost may still be linked to an older, re-enterable body.
/datum/player_details/proc/previous_body(mob/who)
	RETURN_TYPE(/datum/body_record)
	if(isobserver(who))
		var/mob/dead/observer/ghost = who
		var/mob/living/corpse = ghost.can_reenter_corpse?.resolve()
		if(isliving(corpse))
			var/datum/body_record/previous = corpse.body_record
			if(!previous?.players[ckey] && length(corpse.ckey_history))
				previous = corpse.get_body_record()
				previous.import_history(corpse)
			if(previous?.players[ckey])
				return previous
	if(last_controlled)
		return last_controlled
	if(length(bodies))
		return bodies[length(bodies)]

/proc/overview_kind(mob/who)
	if(isnewplayer(who))
		return "lobby"
	if(isobserver(who))
		return "ghost"
	if(isxeno(who))
		return "xeno"
	if(ishuman(who))
		return "human"
	return "other"

/proc/overview_state(mob/living/who)
	switch(who.stat)
		if(CONSCIOUS)
			return "Alive"
		if(UNCONSCIOUS)
			return "Unconscious"
	return "Dead"

/datum/admin_window/player_overview/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	params ||= list()
	switch(action)
		if("select")
			if(istext(params["ckey"]) && GLOB.player_details[params["ckey"]])
				selected_ckey = params["ckey"] == selected_ckey ? null : params["ckey"]
			return TRUE
		if("kick_lobby")
			if(!check_rights(R_BAN) || !(params["afk_only"] in list(TRUE, FALSE)))
				return
			run_link(list("kick_all_from_lobby" = "1", "afkonly" = params["afk_only"] ? "1" : "0"))
			return
		if("body_history")
			if(!check_rights(R_LOG))
				return
			var/datum/admin_window/body_history/window = owner.get_admin_window(/datum/admin_window/body_history)
			window.show_nearby(null)
			return
		if("review_previous")
			if(!check_rights(R_LOG) || !istext(params["ckey"]) || !istext(params["id"]))
				return TRUE
			owner.open_player_window(/datum/admin_window/player/panel, params["ckey"], params["id"])
			return TRUE
		if("combat")
			if(!check_rights(R_LOG))
				return
			owner.get_admin_window(/datum/admin_window/combat_overview).show()
			return
	var/ckey = params["ckey"]
	var/datum/player_details/details = istext(ckey) && GLOB.player_details[ckey]
	var/mob/body = details && details.get_mob()
	if(!body)
		return
	switch(action)
		if("jump")
			run_link(list("observejump" = REF(body)))
		if("follow")
			run_link(list("observefollow" = REF(body)))
		if("subtle_message")
			run_link(list("subtlemessage" = REF(body)))
		if("view_variables")
			view_variables(body)
