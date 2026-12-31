/// How near counts as "nearby", in tiles.
#define BODY_SEARCH_RANGE 7

/// Who played each body, how it died, what hit it, and where its pieces are.
/datum/admin_window/body_history
	requires_logs = TRUE
	interface = "AdminBodyHistory"
	/// The /datum/body_record id being looked at.
	var/selected_id
	/// A direct body link starts on the record, without the round directory.
	var/focused = FALSE
	/// The turf to list bodies near, or null to list all of them.
	var/turf/center
	/// Whether to leave out bodies that nobody ever played when listing all of them.
	var/players_only = TRUE
	refresh_time = 0

/datum/admin_window/body_history/proc/show_body(id)
	focused = TRUE
	center = null
	selected_id = id
	show()

/// Lists the bodies that are, or died, near `where`.
/datum/admin_window/body_history/proc/show_nearby(turf/where)
	focused = FALSE
	center = where
	selected_id = null
	if(where)
		var/best_distance = INFINITY
		for(var/datum/body_record/record AS in SSround_history.bodies)
			var/distance = record.distance_from(where)
			if(distance <= BODY_SEARCH_RANGE && distance <= best_distance)
				best_distance = distance
				selected_id = record.id
	show()

/datum/admin_window/body_history/ui_data(mob/user)
	. = ..()
	if(!.)
		return
	var/list/bodies = list()
	var/datum/body_record/selected
	for(var/datum/body_record/record AS in SSround_history.bodies)
		if(record.id == selected_id)
			selected = record
			if(focused)
				break
		if(focused)
			continue
		var/distance
		if(center)
			distance = record.distance_from(center)
			if(distance > BODY_SEARCH_RANGE)
				continue
		else if(players_only && !length(record.players))
			continue
		bodies += list(record.summary() + list("distance" = distance))
	.["focused"] = focused
	.["bodies"] = bodies
	.["center"] = center && place_data(center)
	.["range"] = BODY_SEARCH_RANGE
	.["players_only"] = players_only
	.["selected"] = selected?.details()

/datum/body_record/proc/summary()
	var/list/keys = list()
	for(var/ckey in players)
		keys += players[ckey]["key"]
	var/mob/current = body?.resolve()
	if(current && !isbrain(current) && !removal_reason && !destroyed_how)
		update_identity(current)
	return list(
		"id" = id,
		"name" = name,
		"role" = role,
		"keys" = keys,
		"removed_ago" = seconds_since(removed_at),
		"status" = removal_reason || destroyed_how || (current && hypersleep ? "In hypersleep" : null) || (!current ? "Gone" : isliving(current) ? overview_state(current) : "Gone"),
		// It may have been revived since.
		"died_ago" = !destroyed_how && isliving(current) && current.stat != DEAD ? null : seconds_since(died_at),
		"created_ago" = seconds_since(created),
	)

/datum/body_record/proc/details()
	. = summary()
	.["faction"] = faction
	.["type"] = "[mob_type]"
	var/list/player_list = list()
	for(var/ckey in players)
		var/list/player = players[ckey]
		player_list += list(list(
			"ckey" = ckey,
			"key" = player["key"],
			"first_ago" = seconds_since(player["first"]),
			"last_ago" = seconds_since(player["last"]),
			"here" = current_ckey == ckey,
			"disconnected" = player["disconnected"],
			"connected" = !!GLOB.directory[ckey],
		))
	.["players"] = player_list
	.["events"] = with_ago(events)
	.["trail"] = with_ago(trail)
	.["attackers"] = with_ago(attackers)
	.["death_place"] = death_place
	.["removal_place"] = removal_place
	var/list/found = list()
	for(var/datum/weakref/piece_ref AS in pieces + body)
		var/atom/movable/piece = piece_ref?.resolve()
		if(!piece || !get_turf(piece))
			continue
		var/obj/item/holder = piece.loc
		found += list(list(
			"name" = ismob(piece) ? "The body" : piece.name,
			"inside" = isturf(holder) ? null : "[holder.name]",
		) + place_data(piece))
	.["pieces"] = found

/// Copies of `entries` with their "time" as seconds ago.
/proc/with_ago(list/entries)
	. = list()
	for(var/list/entry AS in entries)
		. += list(entry + list("ago" = seconds_since(entry["time"])))

/datum/admin_window/body_history/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	params ||= list()
	switch(action)
		if("select")
			selected_id = istext(params["id"]) ? params["id"] : null
			return TRUE
		if("show_all")
			focused = FALSE
			center = null
			return TRUE
		if("show_nearby")
			center = get_turf(ui.user)
			return TRUE
		if("toggle_players_only")
			players_only = !players_only
			return TRUE
		if("body_logs")
			for(var/datum/body_record/record AS in SSround_history.bodies)
				if(record.id == params["id"])
					owner.open_body_logs(record)
					return

/client/proc/open_body_history(atom/movable/thing)
	if(!check_rights_for(src, R_ADMIN) || !check_rights_for(src, R_LOG))
		return
	var/datum/admin_window/body_history/window = holder.get_admin_window(/datum/admin_window/body_history)
	if(istype(thing, /obj/item/mmi))
		var/obj/item/mmi/brain_holder = thing
		thing = brain_holder.brainmob || thing
	var/datum/body_record/record = thing?.body_record
	if(!record && isliving(thing))
		var/mob/living/untouched = thing
		record = untouched.get_body_record()
	if(record)
		window.show_body(record.id)
	else
		window.show_nearby(get_turf(thing))

ADMIN_VERB(body_history, R_ADMIN, "Body History", "See who played which body, how it died and where its pieces are", ADMIN_CATEGORY_MAIN)
	user.open_body_history(null)

// The right-click menu only tells mobs from objects, not kinds of objects.
// Every verb needs its own name: with two the same, neither can be clicked in the Admin tab.
ADMIN_VERB_ONLY_CONTEXT_MENU(body_history_mob, R_ADMIN, "Show Body History", mob/target in world)
	user.open_body_history(target)

ADMIN_VERB_ONLY_CONTEXT_MENU(body_history_object, R_ADMIN, "Whose Body Is This", obj/target in world)
	user.open_body_history(target)

#undef BODY_SEARCH_RANGE
