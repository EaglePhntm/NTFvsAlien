/// How many lines are shown at once.
#define LOG_LINES_SHOWN 400

/// Capture the controller and destination at the time of the action. Delayed
/// impacts must not look up a different occupant or retain the target atom.
/mob/proc/log_player_action(action, message, atom/destination)
	var/datum/player_details/details = client?.player_details
	var/list/event = list(
		"entry" = "\[[time_stamp(format = "YYYY-MM-DD hh:mm:ss")]\] [href_for_log(logdetails(src))]",
		"actor" = href_for_log(details?.key || key || real_name || name),
		"origin" = place_data(src),
		"message" = href_for_log(message),
		"target" = place_data(destination),
	)
	// The same immutable snapshot appears in both histories. Numeric message
	// buckets remain timestamp-keyed. Action buckets are ordered lists.
	var/bucket = "action_[action]"
	LAZYADD(logging[bucket], list(event))
	if(details)
		LAZYADD(details.logging[bucket], list(event))

/mob/proc/log_construction(atom/built, verb_text = "Built")
	if(!QDELETED(built))
		log_player_action(PLAYER_ACTION_BUILD, "[verb_text] [built.name]", built)

/// One player's or one body's logs of this round.
/datum/admin_window/player/logs
	requires_logs = TRUE
	interface = "AdminPlayerLogs"
	refresh_time = 0
	/// The LOG_* flags to show.
	var/shown_types = INDIVIDUAL_SHOW_ALL_LOG
	var/shown_actions = PLAYER_ACTION_ALL
	var/search = ""
	var/search_metadata = FALSE
	/// Everything of this player, whichever mob they were in, or everything of one body, whoever was in it.
	var/by_player = TRUE
	/// A /datum/body_record whose logs to show, which works after the mob is gone.
	var/datum/body_record/record

/datum/admin_window/player/logs/ui_data(mob/user)
	. = ..()
	if(!.)
		return
	. += log_data(get_details(), get_target())

/datum/admin_window/player/logs/proc/log_data(datum/player_details/details, mob/body)
	. = list()
	var/datum/body_record/body_record = record || body?.body_record
	var/from_player = by_player && details
	var/list/logs = from_player ? details.logging : (body_record?.logs || body?.logging)

	var/list/lines = list()
	var/list/counts = list()
	var/needle = LOWER_TEXT(search)
	for(var/log_type in logs)
		var/list/entries = logs[log_type]
		counts[log_type] = length(entries)
		var/action_flag = findtextEx(log_type, "action_") == 1 ? text2num(copytext(log_type, 8)) : 0
		var/type_flag = action_flag ? 0 : text2num(log_type)
		if(!(action_flag & shown_actions) && !(type_flag & shown_types))
			continue
		// The newest of each kind are enough, unless something is searched for.
		var/kept = 0
		for(var/i in length(entries) to 1 step -1)
			if(action_flag)
				var/list/event = entries[i]
				var/list/place = event["target"]
				if(needle && !log_message_matches(event["message"], needle) && !findtext(event["actor"], needle) && !findtext(place["area"], needle) && !(search_metadata && findtext(event["entry"], needle)))
					continue
				lines += list(event + list("type" = 0, "action" = action_flag, "index" = i))
				if(++kept > LOG_LINES_SHOWN)
					break
				continue
			var/entry = entries[i]
			var/display_entry = href_for_log(entry)
			var/message = href_for_log(entries[entry])
			if(needle && !(search_metadata && findtext(display_entry, needle)) && !log_message_matches(message, needle))
				continue
			lines += list(list("type" = type_flag, "entry" = display_entry, "message" = message, "index" = i))
			if(++kept > LOG_LINES_SHOWN)
				break
	sortTim(lines, GLOBAL_PROC_REF(cmp_log_line_dsc))
	.["found"] = length(lines)
	if(length(lines) > LOG_LINES_SHOWN)
		lines.Cut(LOG_LINES_SHOWN + 1)
	.["lines"] = lines
	.["counts"] = counts
	.["shown_types"] = shown_types
	.["shown_actions"] = shown_actions
	.["search"] = search
	.["search_metadata"] = search_metadata
	.["by_player"] = !!from_player
	.["can_switch"] = !!details && !!(body_record || body)
	.["key"] = details?.key
	.["ckey"] = ckey
	.["connected"] = ckey && !!GLOB.directory[ckey]
	.["disconnected_ago"] = .["connected"] ? null : seconds_since(details?.disconnected_at)
	.["body_name"] = body_record?.name || body?.real_name || body?.name || details?.last_name

/// Match the text shown by tidyMessage, excluding links and internal DM type paths.
/datum/admin_window/player/logs/proc/log_message_matches(message, needle)
	if(!istext(message))
		return FALSE
	if(!findtext(message, "<") && !findtext(message, "(/") && !findtext(message, "&"))
		return findtext(message, needle)
	var/static/regex/hidden = regex(@"<[^>]*>|\((/[a-z_]+)+\)|\([^()]+ \(\d+, \d+, \d+\)\)", "gi")
	return findtext(html_decode(hidden.Replace(message, "")), needle)

/// Newest first. Entries start with "\[YYYY-MM-DD hh:mm:ss]", and only those of one type know their order within a second.
/proc/cmp_log_line_dsc(list/a, list/b)
	return sorttext(copytext(a["entry"], 1, 22), copytext(b["entry"], 1, 22)) || (a["type"] - b["type"]) || (b["index"] - a["index"])

/// Apply each click to current server state so rapid changes cannot overwrite one another.
/datum/admin_window/player/logs/proc/toggle_types(types, actions = 0, preset = FALSE)
	if(!isnum(types) || !isnum(actions) || (types & INDIVIDUAL_SHOW_ALL_LOG) != types || (actions & PLAYER_ACTION_ALL) != actions || (!types && !actions))
		return
	if(preset || (shown_types == INDIVIDUAL_SHOW_ALL_LOG && shown_actions == PLAYER_ACTION_ALL))
		shown_types = types
		shown_actions = actions
	else
		shown_types ^= types
		shown_actions ^= actions
		if(!shown_types && !shown_actions)
			shown_types = INDIVIDUAL_SHOW_ALL_LOG
			shown_actions = PLAYER_ACTION_ALL

/datum/admin_window/player/logs/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	params ||= list()
	switch(action)
		if("toggle_types", "set_types")
			toggle_types(params["types"], isnull(params["actions"]) ? 0 : params["actions"], action == "set_types")
			return TRUE
		if("search_metadata")
			search_metadata = !search_metadata
			return TRUE
		if("search")
			if(istext(params["search"]))
				search = copytext_char(params["search"], 1, 100)
			return TRUE
		if("set_source")
			by_player = !!params["by_player"]
			return TRUE

/// Shows the logs of a body, even one that's gone.
/datum/admins/proc/open_body_logs(datum/body_record/record)
	var/datum/admin_window/player/logs/window = get_admin_window(/datum/admin_window/player/logs, "body:[record.id]")
	window.record = record
	window.by_player = FALSE
	window.show()

#undef LOG_LINES_SHOWN
