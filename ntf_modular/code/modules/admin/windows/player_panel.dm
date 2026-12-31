/// Everything an admin can do to one player and their mob.
/datum/admin_window/player/panel
	interface = "AdminPlayerPanel"
	/// Reading history must never retarget moderation actions.
	var/review_id

/datum/admin_window/player/panel/ui_close(mob/user)
	review_id = null
	return ..()

/datum/admin_window/player/panel/proc/review_record(id)
	RETURN_TYPE(/datum/body_record)
	if(!istext(id))
		return
	var/datum/player_details/details = get_details()
	if(!details)
		return inspected_body?.id == id ? inspected_body : null
	for(var/datum/body_record/record AS in details.bodies)
		if(record.id == id)
			return record

/// Panel button = the admin link that does it. They all act on the panel's mob.
GLOBAL_LIST_INIT(player_panel_mob_links, list(
	"heal" = "revive",
	"sleep" = "sleep",
	"cryo" = "cryo",
	"lobby" = "lobby",
	"gib" = "gib",
	"thunderdome" = "thunderdome",
	"jump_as_ghost" = "observejump",
	"follow" = "observefollow",
	"jump_to" = "jumpto",
	"get_mob" = "getmob",
	"send_mob" = "sendmob",
	"subtle_message" = "subtlemessage",
	"cookie" = "spawncookie",
	"fortune_cookie" = "spawnfortunecookie",
	"check_contents" = "checkcontents",
	"offer" = "offer",
	"give" = "give",
	"rank_and_equipment" = "rankequip",
	"edit_appearance" = "editappearance",
	"randomize_name" = "randomname",
	"rouny" = "togglerouny",
))

/// Server allowlist. The existing admin verb dispatcher also checks the caller's rights.
GLOBAL_LIST_INIT(player_panel_verbs, list(
	"objectives" = /datum/admin_verb/show_traitor_panel,
	"smite" = /datum/admin_verb/admin_smite,
	"narrate" = /datum/admin_verb/narrate_direct,
	"xeno_panel" = /datum/admin_verb/xeno_panel,
	"equipment" = /datum/admin_verb/cmd_select_equipment,
	"mark" = /datum/admin_verb/mark_datum,
	"fingerprints" = /datum/admin_verb/check_fingerprints,
))

/// Leave other sources of immobility and incapacitation intact when releasing a body.
/mob/living/proc/toggle_admin_freeze()
	if(HAS_TRAIT_FROM(src, TRAIT_IMMOBILE, "admin_freeze"))
		REMOVE_TRAIT(src, TRAIT_IMMOBILE, "admin_freeze")
		REMOVE_TRAIT(src, TRAIT_INCAPACITATED, "admin_freeze")
		return FALSE
	ADD_TRAIT(src, TRAIT_IMMOBILE, "admin_freeze")
	ADD_TRAIT(src, TRAIT_INCAPACITATED, "admin_freeze")
	return TRUE

/// Group name = list(the "transform" admin link's option = what the button says).
GLOBAL_LIST_INIT(player_panel_transformations, list(
	"Special" = list("observer" = "Observer", "ai" = "AI", "sectoid" = "Sectoid", "SKELETON" = "Skeleton"),
	"Humanoid" = list(
		"human" = "Human", "synthetic" = "Synthetic", "early_synth" = "Early Synthetic", "vatborn" = "Vatborn", "vatgrown" = "Vatgrown",
		"prototype_supersoldier" = "Prototype Supersoldier", "combat_robot" = "Combat Robot", "monkey" = "Monkey", "moth" = "Moth", "zombie" = "Zombie",
	),
	"Xenomorph, tier 0" = list("larva" = "Larva", "facehugger" = "Facehugger", "baneling" = "Baneling"),
	"Xenomorph, tier 1" = list("runner" = "Runner", "drone" = "Drone", "sentinel" = "Sentinel", "defender" = "Defender"),
	"Xenomorph, tier 2" = list(
		"hunter" = "Hunter", "bull" = "Bull", "warrior" = "Warrior", "spitter" = "Spitter", "hivelord" = "Hivelord", "carrier" = "Carrier",
		"wraith" = "Wraith", "puppeteer" = "Puppeteer", "pyrogen" = "Pyrogen",
	),
	"Xenomorph, tier 3" = list(
		"ravager" = "Ravager", "widow" = "Widow", "praetorian" = "Praetorian", "boiler" = "Boiler", "defiler" = "Defiler", "crusher" = "Crusher",
		"gorger" = "Gorger", "warlock" = "Warlock", "behemoth" = "Behemoth", "chimera" = "Chimera", "reaper" = "Reaper",
	),
	"Xenomorph, tier 4" = list("queen" = "Queen", "shrike" = "Shrike", "hivemind" = "Hivemind", "king" = "King", "dragon" = "Dragon"),
))

/datum/admin_window/player/panel/ui_static_data(mob/user)
	if(ui_status(user) != UI_INTERACTIVE)
		return
	. = list()
	.["transformations"] = GLOB.player_panel_transformations
	var/list/traits = list()
	for(var/trait in GLOB.admin_mob_traits)
		var/list/info = GLOB.admin_mob_traits[trait]
		traits += list(list("id" = trait, "name" = info[1], "about" = info[2]))
	.["all_traits"] = traits
	.["mutes"] = list(
		list("name" = "In character", "flag" = MUTE_IC),
		list("name" = "OOC", "flag" = MUTE_OOC),
		list("name" = "XOOC", "flag" = MUTE_XOOC),
		list("name" = "MOOC", "flag" = MUTE_MOOC),
		list("name" = "LOOC", "flag" = MUTE_LOOC),
		list("name" = "Prayers", "flag" = MUTE_PRAY),
		list("name" = "Adminhelp", "flag" = MUTE_ADMINHELP),
		list("name" = "Music requests", "flag" = MUTE_INTERNET_REQUEST),
		list("name" = "Deadchat", "flag" = MUTE_DEADCHAT),
		list("name" = "Text to speech", "flag" = MUTE_TTS),
	)
	.["ban_database"] = !!CONFIG_GET(string/centcom_ban_db)

/// Historical matches come from the login lookup. If it never ran, compare only
/// the latest identifiers held for each account this round. Never infer ownership.
/datum/player_details/proc/account_matches(list/players = GLOB.player_details)
	var/round_ip = isnull(related_accounts_ip) || related_accounts_ip == "Requires database"
	var/round_cid = isnull(related_accounts_cid) || related_accounts_cid == "Requires database"
	var/list/ip_matches = list()
	var/list/cid_matches = list()
	if(round_ip || round_cid)
		for(var/player_key in players)
			var/datum/player_details/other = players[player_key]
			if(player_key == ckey || isnull(other.first_connected))
				continue
			if(round_ip && ip && other.ip == ip)
				ip_matches += player_key
			if(round_cid && cid && other.cid == cid)
				cid_matches += player_key
	return list(
		"ip" = round_ip ? jointext(ip_matches, ", ") : related_accounts_ip,
		"cid" = round_cid ? jointext(cid_matches, ", ") : related_accounts_cid,
		"round_ip" = round_ip,
		"round_cid" = round_cid,
	)

/// Oldest first. The suffix is per account and character name. Never rename the actual mob.
/datum/player_details/proc/body_rows(mob/shown, datum/body_record/inspected)
	var/list/counts = list()
	var/datum/body_record/previous_body_record = previous_body(shown)
	. = list()
	for(var/datum/body_record/record AS in bodies)
		var/list/row = record.summary()
		var/label = row["name"] || "Unknown body"
		var/name_key = LOWER_TEXT(label)
		var/previous = counts[name_key] || 0
		counts[name_key] = previous + 1
		if(previous)
			row["name"] = "[label] ([previous])"
		var/mob/other = record.body?.resolve()
		row["exists"] = !!other
		row["shown"] = shown ? other == shown : record == inspected
		row["latest"] = record == previous_body_record
		row["playing"] = !!other && record.current_ckey == ckey
		. += list(row)

/datum/admin_window/player/panel/ui_data(mob/user)
	. = ..()
	if(!.)
		return
	var/datum/player_details/details = get_details()
	var/client/player = ckey && GLOB.directory[ckey]
	var/mob/body = get_target()
	if(body)
		inspected_body = body.body_record
	.["inspected"] = null
	if(.["rights"]["logs"] && inspected_body)
		.["inspected"] = inspected_body.summary()
	// TGUI merges updates. Clear fields that can disappear between two refreshes.
	.["database_issue"] = database_issue()
	.["exp_tracking"] = !!CONFIG_GET(flag/use_exp_tracking)
	.["mob"] = null
	.["player"] = null
	.["bodies"] = list()
	.["review"] = null
	if(.["rights"]["logs"] && review_id)
		var/datum/body_record/review = review_record(review_id)
		.["review"] = review?.details()
	if(!details && .["inspected"])
		.["bodies"] = list(.["inspected"])
	.["moved_to"] = null
	.["traits"] = list()

	if(details)
		var/show_identifiers = .["rights"]["ban"]
		if(player)
			details.update_account(player) // Some of it is only known a while after they connect.
		.["player"] = list(
			"ckey" = ckey,
			"key" = details.key,
			"connected" = !!player,
			"disconnected_ago" = player ? null : seconds_since(details.disconnected_at),
			"connected_ago" = seconds_since(details.last_connected),
			"times_connected" = details.times_connected,
			"round_seconds" = round(details.round_connection_time() / (1 SECONDS)),
			"idle" = player && player.inactivity > 5 MINUTES ? round(player.inactivity / (1 SECONDS)) : null,
			"rank" = details.rank,
			"ip" = show_identifiers ? details.ip : null,
			"cid" = show_identifiers ? details.cid : null,
			"byond_version" = details.byond_version,
			"first_seen" = details.player_join_date,
			"account_date" = details.account_join_date,
			"matches" = show_identifiers ? details.account_matches() : null,
			"names" = details.played_names,
			"muted" = player?.prefs?.muted,
			"last_name" = details.last_name,
			"last_role" = details.last_role,
			"last_place" = details.last_place,
		)
		if(.["rights"]["logs"])
			.["bodies"] = details.body_rows(body, inspected_body)
		// Someone can leave the mob that the panel was opened on.
		if(player?.mob && player.mob != body)
			.["moved_to"] = list("name" = player.mob.real_name || player.mob.name, "role" = describe_mob_role(player.mob))

	if(!body)
		return
	var/mob/living/living = isliving(body) ? body : null
	.["mob"] = list(
		"target_id" = panel_target_id(body),
		"occupant" = body.client?.key,
		"name" = body.name,
		"real_name" = body.real_name,
		"type" = "[body.type]",
		"role" = describe_mob_role(body),
		"faction" = body.faction,
		"state" = living && overview_state(living),
		"kind" = overview_kind(body),
		"living" = !!living,
		"place" = place_data(body),
		"asleep" = !!living?.IsAdminSleeping(),
		"frozen" = living && HAS_TRAIT_FROM(living, TRAIT_IMMOBILE, "admin_freeze"),
		"played" = !!body.key,
		"body_id" = .["rights"]["logs"] ? body.body_record?.id : null,
	)
	if(living)
		.["mob"]["health"] = round(living.health)
		.["mob"]["max_health"] = living.maxHealth
		.["mob"]["damage"] = list(
			"Brute" = round(living.getBruteLoss()),
			"Burn" = round(living.getFireLoss()),
			"Toxin" = round(living.getToxLoss()),
			"Oxygen" = round(living.getOxyLoss()),
			"Clone" = round(living.getCloneLoss()),
			"Stamina" = round(living.getStaminaLoss()),
		)
	var/list/traits = list()
	for(var/trait in body._status_traits)
		var/list/sources = list()
		for(var/source in body._status_traits[trait])
			sources += "[source]"
		traits += list(list("id" = "[trait]", "sources" = sources, "admin_added" = (ADMIN_TRAIT in body._status_traits[trait])))
	.["traits"] = traits

/// Echoed by the button for stale-click detection. Only the server resolves the target.
/proc/panel_target_id(mob/body)
	return "[body.tag]:[body.ckey]"

/datum/admin_window/player/panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	params ||= list()
	var/client/admin = ui.user.client
	var/datum/player_details/details = get_details()
	// Things to do with the player, whether they're connected or not.
	switch(action)
		if("review_body", "body_logs")
			if(!check_rights(R_LOG))
				return TRUE
			var/datum/body_record/review = review_record(params["id"])
			if(action == "review_body")
				review_id = review?.id
			else if(review)
				owner.open_body_logs(review)
			return TRUE
		if("kick", "playtime")
			if(action == "playtime" && (!CONFIG_GET(flag/use_exp_tracking) || !database_ready()))
				return TRUE
			// Account actions always follow the account, even when inspecting an old body.
			var/client/connected = ckey && GLOB.directory[ckey]
			if(connected?.mob && connected.ckey == ckey)
				run_link(list("[action]" = REF(connected.mob)))
			return
		if("ban")
			if(details && check_rights(R_BAN))
				if(database_issue())
					owner.local_ban(ckey)
					return TRUE
				run_link(list("newbankey" = details.key, "newbanip" = details.ip, "newbancid" = details.cid))
			return
		if("ban_database")
			if(details)
				run_link(list("centcomlookup" = ckey))
			return
		if("rank")
			if(details)
				run_link(list("editrights" = (GLOB.admin_datums[ckey] || GLOB.deadmins[ckey]) ? "rank" : "add", "key" = details.key, "close" = "1"))
			return
		if("logs")
			if(!check_rights(R_LOG))
				return
			if(details)
				var/datum/admin_window/player/logs/window = owner.get_admin_window(/datum/admin_window/player/logs, "player:[ckey]")
				window.ckey = ckey
				window.target = target
				window.by_player = TRUE
				window.show()
			else if(target?.resolve())
				owner.open_mob_window(/datum/admin_window/player/logs, target.resolve())
			return
		if("mute")
			var/client/player = ckey && GLOB.directory[ckey]
			if(player && check_rights(R_BAN) && (params["everything"] == TRUE || isnum(params["flag"])))
				// Not through the link: that goes by mob.
				var/datum/weakref/shown = target
				admin.mute(player, params["everything"] == TRUE ? MUTE_ALL : params["flag"])
				target = shown // Muting shows the panel of whatever they're in now.
			return TRUE
		if("go_to_player")
			review_id = null
			var/mob/current = details?.get_mob()
			target = current && WEAKREF(current)
			return TRUE
		if("go_to_body")
			if(!check_rights(R_LOG) || !istext(params["id"]))
				return
			for(var/datum/body_record/record AS in details?.bodies)
				if(record.id == params["id"] && record.body?.resolve())
					target = record.body
			return TRUE

	var/link = GLOB.player_panel_mob_links[action]
	var/verb_type = GLOB.player_panel_verbs[action]
	if(!link && !verb_type && !(action in list("freeze", "view_variables", "transform", "add_trait", "remove_trait", "strip_trait")))
		return
	var/mob/body = target?.resolve()
	if(!body || panel_target_id(body) != params["target_id"])
		to_chat(admin, span_warning("The target changed. Check the refreshed panel and try again."))
		return TRUE
	if(verb_type)
		if(action == "xeno_panel" && !isxeno(body))
			return
		if(action == "smite" && !isliving(body))
			return
		if(action == "equipment" && !ishuman(body) && !isobserver(body))
			return
		SSadmin_verbs.dynamic_invoke_verb(admin, verb_type, body)
		return TRUE
	if(link)
		run_link(list("[link]" = REF(body)))
		return
	switch(action)
		if("freeze")
			if(!isliving(body) || IsAdminAdvancedProcCall() || (body.client && body.client != admin && !check_if_greater_rights_than(body.client)))
				return
			var/mob/living/subject = body
			var/frozen = subject.toggle_admin_freeze()
			var/change = frozen ? "froze" : "unfroze"
			log_admin("[key_name(admin)] [change] [key_name(subject)].")
			message_admins("[ADMIN_TPMONTY(admin.mob)] [change] [ADMIN_TPMONTY(subject)].")
			to_chat(subject, span_warning("An administrator [change] you."))
			return TRUE
		if("view_variables")
			view_variables(body)
		if("transform")
			if(is_panel_transformation(params["into"]))
				run_link(list("transform" = params["into"], "mob" = REF(body)))
		if("add_trait", "remove_trait", "strip_trait")
			change_trait(admin, body, params["trait"], action)
			return TRUE

/proc/is_panel_transformation(option)
	if(!istext(option))
		return FALSE
	for(var/group in GLOB.player_panel_transformations)
		if(GLOB.player_panel_transformations[group][option])
			return TRUE
	return FALSE

/// Ordinary removal only undoes an admin grant. Editing other sources requires explicit confirmation.
/datum/admin_window/player/panel/proc/change_trait(client/admin, mob/body, trait, action)
	if(!istext(trait) || !check_rights(R_FUN) || ui_status(usr) != UI_INTERACTIVE || admin != owner.owner)
		return
	var/adding = action == "add_trait"
	if(adding)
		if(!GLOB.admin_mob_traits[trait] || HAS_TRAIT(body, trait))
			return
		ADD_TRAIT(body, trait, ADMIN_TRAIT)
	else if(action == "remove_trait")
		if(!HAS_TRAIT_FROM(body, trait, ADMIN_TRAIT))
			return
		REMOVE_TRAIT(body, trait, ADMIN_TRAIT)
	else
		if(action != "strip_trait" || !check_rights(R_VAREDIT) || !HAS_TRAIT(body, trait))
			return
		var/old_target = panel_target_id(body)
		if(tgui_alert(usr, "Remove every source of [trait] from [body]? This can break equipment or character state.", "Remove trait", list("Remove", "Cancel")) != "Remove")
			return
		if(QDELETED(body) || target?.resolve() != body || old_target != panel_target_id(body) || usr != admin?.mob || ui_status(usr) != UI_INTERACTIVE)
			return
		if(!check_rights(R_FUN) || !check_rights(R_VAREDIT) || !HAS_TRAIT(body, trait))
			return
		var/list/sources = body._status_traits[trait].Copy()
		REMOVE_TRAIT(body, trait, sources)
	// Some of them change how a mob looks or sees.
	body.update_sight()
	if(ishuman(body))
		body.regenerate_icons()
	var/change = adding ? "added" : (action == "strip_trait" ? "stripped all sources of" : "removed the admin grant of")
	log_admin("[key_name(admin)] [change] the trait \"[trait]\" [adding ? "to" : "from"] [key_name(body)].")
	message_admins("[ADMIN_TPMONTY(admin.mob)] [change] the trait \"[trait]\" [adding ? "to" : "from"] [ADMIN_TPMONTY(body)].")
