#if defined(UNIT_TESTS)
/datum/unit_test/admin_windows
#ifdef ADMIN_WINDOWS_TEST_FOCUS
	focus = TRUE
#endif


/datum/local_admin_bans/unit_test/path(slot)
	return "data/unit_test_local_bans_[slot].json"

/datum/unit_test/admin_windows/proc/check_local_bans()
	var/datum/local_admin_bans/unit_test/bans = allocate(/datum/local_admin_bans/unit_test)
	for(var/slot in 0 to 1)
		fdel(bans.path(slot))
	var/list/item = list("by" = "testadmin", "reason" = "test reason", "until" = 0)
	TEST_ASSERT(bans.store("bantest", item), "Could not write local ban")
	var/datum/local_admin_bans/unit_test/reloaded = allocate(/datum/local_admin_bans/unit_test)
	TEST_ASSERT(reloaded.active("bantest") && !reloaded.active("other"), "Reload lost ban or blocked a different account")
	TEST_ASSERT(reloaded.store("bantest", null), "Local unban failed")
	var/datum/local_admin_bans/unit_test/after = allocate(/datum/local_admin_bans/unit_test)
	TEST_ASSERT(!after.active("bantest"), "Unban did not survive reload")
	item["until"] = world.realtime - 1 HOURS
	TEST_ASSERT(after.store("expired", item) && !after.active("expired"), "Expired ban is active")
	for(var/slot in 0 to 1)
		fdel(bans.path(slot))


/datum/unit_test/admin_windows/proc/check_cryo_history()
	var/datum/player_details/account = allocate(/datum/player_details)
	account.key = "PanelTestCryo"
	account.ckey = ckey(account.key)
	TEST_ASSERT(!GLOB.player_details[account.ckey], "Test account already in use")
	GLOB.player_details[account.ckey] = account
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	first.real_name = "Bob Bobbing"
	first.ckey_history += account.key
	var/first_account = first.panel_account(TRUE)
	var/hidden = first.panel_account(FALSE)
	var/datum/body_record/old = first.body_record
	first.logging["[LOG_SAY]"] = list("test" = "First life")
	first.despawn()
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	second.real_name = "Bob Bobbing"
	second.mind_initialize()
	var/datum/mind/mind = second.mind
	mind.active = FALSE
	mind.key = account.key
	mind.transfer_to(second)
	var/datum/body_record/middle = second.body_record
	var/via_transfer = middle && (middle in account.bodies)
	second.despawn()
	var/mob/living/carbon/human/third = allocate(/mob/living/carbon/human)
	third.real_name = "Bob Bobbing"
	var/datum/body_record/current = third.get_body_record()
	current.player_joined(third, account)
	current.player_left(third)
	current.start_hypersleep(third)
	var/sleep_state = current.summary()["status"]
	current.player_joined(third, account)
	var/last_account = third.panel_account(TRUE)
	var/list/rows = account.body_rows(third, current)
	var/mob/dead/observer/ghost = allocate(/mob/dead/observer)
	account.note_mob(ghost)
	var/list/ghost_row = account.overview_row(FALSE, TRUE)
	var/list/limited_row = account.overview_row(FALSE)
	var/datum/admin_window/player/panel/ghost_panel = allocate(/datum/admin_window/player/panel)
	ghost_panel.ckey = account.ckey
	ghost_panel.target = WEAKREF(ghost)
	var/list/ghost_bodies = account.body_rows(ghost, null)
	TEST_ASSERT(ghost_bodies[3]["latest"] && !ghost_bodies[3]["shown"], "Ghost should see the previous body without targeting it")
	TEST_ASSERT(ghost_panel.review_record(old.id) == old && ghost_panel.get_target() == ghost, "Reviewing a cryo record redirected actions away from the ghost")
	TEST_ASSERT(!ghost_panel.review_record("missing") && !ghost_panel.review_record(1), "Invalid review target accepted")
	var/mob/living/carbon/human/unrelated = allocate(/mob/living/carbon/human)
	var/datum/body_record/other = unrelated.get_body_record()
	ghost.can_reenter_corpse = WEAKREF(unrelated)
	TEST_ASSERT(account.previous_body(ghost) == current && !ghost_panel.review_record(other.id), "Unrelated body was attributed to a ghost")
	unrelated.ckey_history |= account.ckey
	var/list/recovered = account.body_rows(ghost, null)
	TEST_ASSERT(length(recovered) == 4 && recovered[4]["latest"] && ghost_panel.review_record(other.id) == other, "Ghost panel did not recover the linked body's ckey history")
	TEST_ASSERT(account.overview_row(FALSE, TRUE)["previous_id"] == other.id && length(account.body_rows(ghost, null)) == 4, "Roster and panel disagree or duplicate the ghost's original body")
	ghost.can_reenter_corpse = null
	GLOB.player_details -= account.ckey
	TEST_ASSERT(ghost_row["kind"] == "ghost" && ghost_row["previous_kind"] == "human" && ghost_row["previous_id"] == current.id, "Roster lost the ghost's human body or changed the current target")
	TEST_ASSERT(!limited_row["previous_id"], "Roster sent a history link without log permission")
	TEST_ASSERT(first_account == account.ckey && !hidden, "History fallback missed a keyless body or ignored log rights")
	TEST_ASSERT(via_transfer, "A clientless mind transfer was lost")
	TEST_ASSERT(last_account == account.ckey && current.current_ckey == account.ckey, "Returning controller was lost")
	TEST_ASSERT_EQUAL(sleep_state, "In hypersleep", "Temporary stasis treated as permanent removal")
	TEST_ASSERT_EQUAL(length(rows), 3, "Lost a life or duplicated the same body on wake")
	TEST_ASSERT(rows[1]["name"] == "Bob Bobbing" && rows[2]["name"] == "Bob Bobbing (1)" && rows[3]["name"] == "Bob Bobbing (2)", "Wrong same-name body numbering")
	TEST_ASSERT(rows[1]["status"] == "Cryo'd" && rows[2]["status"] == "Cryo'd" && !rows[1]["exists"] && !rows[2]["playing"], "Cryo was lost on deletion")
	TEST_ASSERT(rows[3]["playing"] && rows[3]["shown"] && rows[3]["status"] == "Alive" && third.real_name == "Bob Bobbing", "Active body incorrectly displayed or renamed")
	TEST_ASSERT(old.logs["[LOG_SAY]"]["test"] == "First life" && old.removal_place["z"] && old.players[account.ckey], "Cryo lost logs, coordinates or prior controller")
	TEST_ASSERT(old.id != middle.id && middle.id != current.id, "Repeated name reused a body ID")
	third.despawn("Consumed by silo")
	TEST_ASSERT_EQUAL(current.summary()["status"], "Consumed by silo", "Silo consumption mislabelled as cryo")
	TEST_ASSERT(!current.current_ckey, "Deleted body still has a controller")

/datum/unit_test/admin_windows/proc/check_support_logs()
	var/mob/living/carbon/human/gunner = allocate(/mob/living/carbon/human)
	var/turf/target = get_step(gunner, EAST)
	var/datum/body_record/history = gunner.get_body_record()
	var/datum/admin_window/player/logs/window = allocate(/datum/admin_window/player/logs)
	window.record = history
	window.by_player = FALSE
	var/datum/fire_support/mortar/barrage = allocate(/datum/fire_support/mortar)
	barrage.disable()
	barrage.initiate_fire_support(target, gunner)
	var/list/result = window.log_data(null, gunner)
	TEST_ASSERT_EQUAL(result["found"], 0, "Unavailable mortar mission logged as a shot")
	barrage.enable_firesupport(1)
	barrage.initiate_sound = null
	barrage.portrait_type = null
	barrage.delay_to_impact = 1 HOURS
	barrage.initiate_fire_support(target, gunner)
	qdel(barrage)
	var/obj/item/stack/sandbags/bags = allocate(/obj/item/stack/sandbags/large_stack)
	var/datum/stack_recipe/recipe = new("sandbag barricade", /obj/structure/barricade/sandbags, 5)
	bags.do_create_object(gunner, recipe, 1, target, EAST)
	var/obj/structure/barricade/sandbags/built = locate() in target
	TEST_ASSERT(built, "Missing test barricade")
	qdel(built)
	gunner.log_player_action(PLAYER_ACTION_CAS, "Fired rockets", target)
	gunner.log_player_action(PLAYER_ACTION_CAS, "Fired rockets", target)
	gunner.log_player_action(PLAYER_ACTION_OB, "Ordered orbital bombardment", target)
	gunner.log_player_action(PLAYER_ACTION_ARTILLERY, "Fired howitzer", target)
	gunner.log_message("Ordinary attack", LOG_ATTACK, log_globally = FALSE)
	qdel(gunner)
	window.toggle_types(0, PLAYER_ACTION_MORTAR)
	result = window.log_data(null, null)
	TEST_ASSERT_EQUAL(result["found"], 1, "Mortar mission missing or duplicated")
	var/list/line = result["lines"][1]
	TEST_ASSERT(line["target"]["x"] == target.x && line["origin"]["x"] != target.x && line["actor"], "Lost target, operator or origin after deletion")
	window.toggle_types(0, PLAYER_ACTION_CAS)
	window.toggle_types(LOG_ATTACK)
	result = window.log_data(null, null)
	TEST_ASSERT_EQUAL(result["found"], 4, "Combined combat and support filters lost same-second events")
	window.toggle_types(0, PLAYER_ACTION_BUILD, TRUE)
	window.search = "sandbag"
	result = window.log_data(null, null)
	TEST_ASSERT_EQUAL(result["found"], 1, "Completed barricade missing after removal")
	window.search = ""
	window.toggle_types(0, PLAYER_ACTION_BUILD)
	result = window.log_data(null, null)
	TEST_ASSERT_EQUAL(result["found"], 7, "Clearing final action selection lost entries")
	window.toggle_types(0, PLAYER_ACTION_ALL + 1)
	TEST_ASSERT_EQUAL(window.shown_actions, PLAYER_ACTION_ALL, "Accepted invalid action mask")
	var/datum/player_details/account = allocate(/datum/player_details)
	account.logging = history.logs
	window.by_player = TRUE
	window.toggle_types(0, PLAYER_ACTION_OB | PLAYER_ACTION_ARTILLERY, TRUE)
	result = window.log_data(account, null)
	TEST_ASSERT_EQUAL(result["found"], 2, "Account log could not isolate OB and artillery")
	window.search = "howitzer"
	result = window.log_data(account, null)
	TEST_ASSERT_EQUAL(result["found"], 1, "Weapon search did not match the firing action")

/datum/unit_test/admin_windows/Run()
	check_support_logs()
	check_cryo_history()
	check_local_bans()
	TEST_ASSERT(!(MUTE_XOOC & (MUTE_MOOC|MUTE_OOC)) && !(MUTE_MOOC & MUTE_OOC), "Team mute flags overlap")
	for(var/window_type in list(/datum/admin_window/player/panel, /datum/admin_window/player_overview, /datum/admin_window/player/logs, /datum/admin_window/body_history, /datum/admin_window/combat_overview))
		var/datum/admin_window/window = allocate(window_type)
		var/history = (window_type in list(/datum/admin_window/player/logs, /datum/admin_window/body_history, /datum/admin_window/combat_overview))
		TEST_ASSERT(!window.has_window_rights(NONE), "[window_type] accepted a player")
		TEST_ASSERT(!window.has_window_rights(R_MENTOR|R_LOG), "[window_type] did not require admin")
		TEST_ASSERT(window.has_window_rights(R_ADMIN) == !history, "[window_type] log permission mismatch (expected history=[history], got requires_logs=[window.requires_logs], allowed=[window.has_window_rights(R_ADMIN)])")
		TEST_ASSERT(window.has_window_rights(R_ADMIN|R_LOG), "[window_type] rejected an admin with logs")
		TEST_ASSERT_EQUAL(window.ui_status(null), UI_CLOSE, "No viewer must close [window_type]")
		TEST_ASSERT(isnull(window.ui_data(null)), "[window_type] returned data without a viewer")
		if(window_type == /datum/admin_window/player/panel || window_type == /datum/admin_window/combat_overview)
			TEST_ASSERT(isnull(window.ui_static_data(null)), "[window_type] returned static data without a viewer")

	TEST_ASSERT(!ticket_access_allowed(TICKET_ADMIN, R_MENTOR, "ticket"), "Mentor could read an admin ticket")
	TEST_ASSERT(!ticket_access_allowed(TICKET_ADMIN, R_MENTOR, "reply"), "Mentor could reply to an admin ticket")
	TEST_ASSERT(!ticket_access_allowed(TICKET_MENTOR, NONE, "ticket"), "Player could manage a mentor ticket")
	TEST_ASSERT(!ticket_access_allowed(TICKET_MENTOR, R_MENTOR, "reject"), "Mentor could reject a ticket")
	TEST_ASSERT(ticket_access_allowed(TICKET_MENTOR, R_MENTOR, "tier"), "Mentor could not escalate a ticket")
	TEST_ASSERT(ticket_access_allowed(TICKET_ADMIN, R_ADMINTICKET, "reply"), "Ticket admin could not reply")
	TEST_ASSERT(!ticket_access_allowed(null, R_ADMINTICKET, "ticket"), "Unknown tier allowed")

	TEST_ASSERT(ticket_access_allowed(TICKET_MENTOR, R_MENTOR), "Mentor could not view a mentor ticket")
	TEST_ASSERT(!ticket_access_allowed(TICKET_MENTOR, R_MENTOR, "unknown"), "Unknown mentor action accepted")
	TEST_ASSERT(!ticket_access_allowed(TICKET_ADMIN, R_ADMINTICKET, "unknown"), "Unknown admin action accepted")
	TEST_ASSERT(ticket_access_allowed(TICKET_MENTOR, R_ADMINTICKET, "reject"), "Ticket admin could not reject a mentor ticket")
	TEST_ASSERT(!ticket_access_allowed(TICKET_MENTOR, R_MENTOR, "icissue"), "Mentor could mark an IC issue")
	var/player_page = player_ticket_html(AHELP_ACTIVE, world.time, null, list("Help requested", "admin_token=test", "_src_=holder", "_src_=vars"))
	TEST_ASSERT(findtext(player_page, "Help requested") && findtext(player_page, "byond://?player_ticket_panel=1"), "Missing ticket message or Refresh link")
	TEST_ASSERT(!findtext(player_page, "admin_token=") && !findtext(player_page, "_src_="), "Staff link in player ticket")

	TEST_ASSERT_EQUAL(href_for_log("ordinary click", list()), "ordinary click", "Ordinary click was lost")
	TEST_ASSERT_EQUAL(href_for_log("private click", list("admin_token" = "sample")), "(admin link withheld)", "Session data in click log")
	TEST_ASSERT_EQUAL(href_for_log("private click", list("_src_" = "vars")), "(admin link withheld)", "Variable viewer parameters in click log")
	TEST_ASSERT_EQUAL(href_for_log("admin_token=sample"), "(admin link withheld)", "Session data in player logs")

	var/list/pending = list()
	var/sample_url = "https://media.example.org/sample"
	var/request_id = store_sound_request(pending, sample_url, "Sample credit")
	TEST_ASSERT(!take_sound_request(list(), request_id), "Request crossed sessions")
	TEST_ASSERT(!take_sound_request(pending, 1), "Numeric index selected a request")
	var/list/request = take_sound_request(pending, request_id)
	TEST_ASSERT(request && request["url"] == sample_url && request["credit"] == "Sample credit", "Stored request was not preserved")
	TEST_ASSERT(!take_sound_request(pending, request_id), "Request used twice")
	request_id = store_sound_request(pending, sample_url, "Sample credit")
	pending[request_id]["expires"] = world.time
	TEST_ASSERT(!take_sound_request(pending, request_id) && !length(pending), "Expired request was retained")

	var/picture = "https://images.example.org/profile.png?width=100&height=120"
	var/picture_html = profile_picture_html(html_encode(picture))
	TEST_ASSERT(findtext(picture_html, "src=\"[html_encode(picture)]\""), "Profile URL was not quoted or preserved")
	TEST_ASSERT(!profile_picture_html("https://images.example.org/photo one.png"), "Unescaped whitespace accepted")
	TEST_ASSERT(!profile_picture_html("file:///portrait.png"), "Local profile path accepted")
	TEST_ASSERT(!profile_picture_html(null), "Empty profile returned an image")

	var/datum/player_details/details = allocate(/datum/player_details)
	details.ckey = "paneltest"
	details.ip = "192.0.2.1"
	details.cid = "1234"
	var/datum/admin_window/player_overview/roster = allocate(/datum/admin_window/player_overview)
	if(!CONFIG_GET(flag/sql_enabled))
		TEST_ASSERT_EQUAL(roster.database_issue(), "SQL is disabled on this server.", "Disabled SQL presented as usable")
	else if(!SSdbcore.IsConnected())
		TEST_ASSERT_EQUAL(roster.database_issue(), "The database is offline.", "Database outage presented as usable")
	else
		TEST_ASSERT(isnull(roster.database_issue()), "Online database presented as unavailable")
	var/list/accounts = list()
	accounts[details.ckey] = details
	TEST_ASSERT(!length(roster.round_players(FALSE, accounts)), "Listed an account that never connected")
	details.first_connected = 0
	details.last_connected = 0
	details.disconnected_at = 10 SECONDS
	TEST_ASSERT_EQUAL(details.round_connection_time(), 10 SECONDS, "Disconnect time was counted as play")
	var/list/left = roster.round_players(FALSE, accounts)
	TEST_ASSERT(length(left) == 1 && !left[1]["connected"] && left[1]["ckey"] == details.ckey, "Disconnect removed a player without account metadata")
	details.start_session()
	TEST_ASSERT_EQUAL(details.first_connected, 0, "Reconnect replaced a time-zero first connection")
	TEST_ASSERT_EQUAL(details.round_connection_time(), 10 SECONDS, "Reconnect lost the previous session or counted the gap")
	details.last_connected = world.time - 5 SECONDS
	details.disconnected_at = world.time
	TEST_ASSERT_EQUAL(details.round_connection_time(), 15 SECONDS, "Reconnect double-counted time")
	var/list/row = details.overview_row(FALSE)
	TEST_ASSERT(!row["ip"] && !row["cid"], "Overview included restricted identifiers")
	row = details.overview_row(TRUE)
	TEST_ASSERT(row["ip"] == details.ip && row["cid"] == details.cid, "Missing authorized identifiers")

	TEST_ASSERT(is_panel_transformation("human"), "Missing human transformation")
	TEST_ASSERT(!is_panel_transformation(1) && !is_panel_transformation("unknown"), "Invalid transformation accepted")
	TEST_ASSERT(INDIVIDUAL_SHOW_ALL_LOG & LOG_PRAYER, "Missing prayers in speech logs")

	TEST_ASSERT(INDIVIDUAL_SHOW_ALL_LOG & LOG_SURRENDER, "Missing surrenders in player logs")
	TEST_ASSERT(INDIVIDUAL_SHOW_ALL_LOG & LOG_TRANSPORT, "Missing transport in player logs")
	var/datum/emote/living/carbon/human/surrender/surrender = /datum/emote/living/carbon/human/surrender
	TEST_ASSERT_EQUAL(initial(surrender.individual_log_type), LOG_SURRENDER, "Missing human surrender")
	var/datum/emote/living/carbon/xenomorph/xurrender/xurrender = /datum/emote/living/carbon/xenomorph/xurrender
	TEST_ASSERT_EQUAL(initial(xurrender.individual_log_type), LOG_SURRENDER, "Missing xeno surrender")

	var/datum/admin_window/player/logs/log_window = allocate(/datum/admin_window/player/logs)
	details.logging["[LOG_SAY]"] = list("test (/mob/living/carbon/xenomorph)" = "No thermal vision", "other" = "Xeno here")
	log_window.search = "xeno"
	var/list/search_results = log_window.log_data(details, null)
	TEST_ASSERT_EQUAL(search_results["found"], 1, "Search matched hidden mob metadata")
	TEST_ASSERT(!log_window.log_message_matches("Hello (/mob/living/carbon/xenomorph)", "xeno"), "Search matched hidden type path")
	log_window.search_metadata = TRUE
	search_results = log_window.log_data(details, null)
	TEST_ASSERT_EQUAL(search_results["found"], 2, "Metadata search omitted a matching row")
	log_window.search = ""
	details.logging.Cut()
	var/speech_types = LOG_SAY | LOG_WHISPER | LOG_SPEECH_INDICATORS
	log_window.toggle_types(LOG_ATTACK)
	TEST_ASSERT_EQUAL(log_window.shown_types, LOG_ATTACK, "First click should isolate one category")
	log_window.toggle_types(LOG_VICTIM)
	log_window.toggle_types(speech_types)
	log_window.toggle_types(LOG_SURRENDER)
	TEST_ASSERT_EQUAL(log_window.shown_types, LOG_ATTACK | LOG_VICTIM | speech_types | LOG_SURRENDER, "Rapid category selections lost an earlier choice")
	log_window.toggle_types(speech_types)
	log_window.toggle_types(0)
	log_window.toggle_types("invalid")
	log_window.toggle_types(1 << 23)
	TEST_ASSERT_EQUAL(log_window.shown_types, LOG_ATTACK | LOG_VICTIM | LOG_SURRENDER, "Grouped removal or invalid filter changed other categories")
	log_window.toggle_types(LOG_ATTACK)
	log_window.toggle_types(LOG_SURRENDER)
	log_window.toggle_types(LOG_VICTIM)
	TEST_ASSERT_EQUAL(log_window.shown_types, INDIVIDUAL_SHOW_ALL_LOG, "Clearing the final category should restore all logs")

	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	var/datum/admin_window/player/panel/panel = allocate(/datum/admin_window/player/panel)
	ADD_TRAIT(first, TRAIT_IMMOBILE, "test_freeze")
	TEST_ASSERT(first.toggle_admin_freeze() && HAS_TRAIT(first, TRAIT_INCAPACITATED), "Freeze did not incapacitate")
	TEST_ASSERT(!first.toggle_admin_freeze() && HAS_TRAIT_FROM(first, TRAIT_IMMOBILE, "test_freeze"), "Unfreeze removed other immobility")
	REMOVE_TRAIT(first, TRAIT_IMMOBILE, "test_freeze")
	panel.target = WEAKREF(first)
	TEST_ASSERT(panel_target_id(first) != panel_target_id(second), "Different mobs share a panel target")
	TEST_ASSERT_EQUAL(panel.get_target(), first, "Wrong body selected")
	var/datum/body_record/record = first.get_body_record()
	record.player_joined(first, details)
	first.logging["[LOG_SAY]"] = list("test speech" = "Body log")
	TEST_ASSERT_EQUAL(record.current_ckey, details.ckey, "Missing body occupant")
	record.player_left(first)
	TEST_ASSERT(isnull(record.current_ckey), "Old occupant still shown")
	var/datum/player_details/replacement = allocate(/datum/player_details)
	replacement.ckey = "paneltestsecond"
	replacement.ip = details.ip
	replacement.cid = "9999"
	replacement.first_connected = world.time
	accounts[replacement.ckey] = replacement
	details.related_accounts_ip = "Requires database"
	var/list/matches = details.account_matches(accounts)
	TEST_ASSERT(matches["round_ip"] && matches["ip"] == replacement.ckey && !matches["cid"], "Round lookup included self or missed another account")
	details.related_accounts_ip = ""
	replacement.cid = details.cid
	matches = details.account_matches(accounts)
	TEST_ASSERT(!matches["round_ip"] && !matches["ip"] && matches["round_cid"] && matches["cid"] == replacement.ckey, "Mixed historical and round lookups")
	record.player_joined(first, replacement)
	TEST_ASSERT_EQUAL(record.current_ckey, replacement.ckey, "Replacement occupant missing")
	TEST_ASSERT(length(record.players) == 2 && (record in details.bodies) && (record in replacement.bodies), "Changing occupants lost body history")
	record.player_left(first)
	SSround_history.record_attack(second, first, "punched")
	TEST_ASSERT(length(record.attackers), "Attack missing from body history")
	var/datum/fight/fight = SSround_history.find_fight(get_turf(first))
	TEST_ASSERT(fight && fight.attacks, "Attack missing from combat overview")
	TEST_ASSERT(length(fight.details()["lines"]), "No combat details")
	var/list/sample = SSround_history.attack_samples[length(SSround_history.attack_samples)]
	TEST_ASSERT(sample[1] == fight.id && sample[2] == first.x && sample[3] == first.y, "Attack sample did not use the target tile")
	var/datum/admin_window/combat_overview/overview = allocate(/datum/admin_window/combat_overview)
	overview.players_only = FALSE
	TEST_ASSERT(!length(overview.combat_data()["samples"]), "Sent heat data for circle markers")
	overview.show_heat = TRUE
	overview.selected_id = fight.id
	TEST_ASSERT(length(overview.combat_data()["samples"]), "Missing heat data for selected fight")
	var/turf/other_tile = locate(first.x + (first.x > 5 ? -4 : 4), first.y, first.z)
	fight.stretch_to(other_tile)
	var/list/jump = fight.summary_place()
	TEST_ASSERT(jump["x"] == first.x && jump["y"] == first.y && jump["z"] == first.z, "Fight jump moved to an unoccupied midpoint")
	var/sample_count = length(SSround_history.attack_samples)
	SSround_history.record_attack(second, first, "revived")
	TEST_ASSERT_EQUAL(length(SSround_history.attack_samples), sample_count, "Medical interaction counted as conflict")
	var/datum/fighter/participant = fight.get_fighter(first)
	participant.ckey = "paneltest"
	TEST_ASSERT("paneltest" in fight.summary()["accounts"], "Missing exact participant account in search data")
	overview.start_search("@paneltest")
	var/list/filtered = overview.combat_data()
	TEST_ASSERT(!filtered["selected"] && filtered["search_text"] == "@paneltest", "Player shortcut did not reset the selected fight and seed search")
	overview.start_search("@paneltest")
	TEST_ASSERT(overview.search_revision > filtered["search_revision"], "Repeated player shortcut did not refresh search")
	overview.start_search(null)
	TEST_ASSERT(!overview.search_text && length(overview.combat_data()["fights"]) == length(filtered["fights"]), "Search changed the round data")
	var/before = length(fight.minute_activity)
	fight.record_minute(other_tile, "West", friendly = TRUE, minute = 100000)
	fight.record_minute(other_tile, "West", death = TRUE, minute = 100000)
	fight.record_minute(get_turf(first), "East", minute = 100002)
	TEST_ASSERT_EQUAL(length(fight.minute_activity), before + 2, "Must only allocate buckets for active minutes")
	var/list/west = fight.minute_activity[before + 1]
	TEST_ASSERT(west[2] == 1 && west[3] == 1 && west[4] == 1 && west[5] == other_tile.x && west[7] == "West", "Later activity overwrote earlier counts or location")
	var/datum/status_effect/speech/stutter/derpspeech/speech = second.apply_status_effect(/datum/status_effect/speech/stutter/derpspeech)
	speech.capitalize_prob = 0
	speech.message_stutter_prob = 0
	var/list/words = list(html_encode("help 1 < 2 & 3 > 2"))
	speech.handle_message(second, words)
	TEST_ASSERT_EQUAL(words[TREAT_MESSAGE_ARG], html_encode("halp 1 < 2 & 3 > 2"), "Speech lost its encoding")

	// Exercise the same direct living-to-living transfer without a connected player.
	first.mind_initialize()
	var/datum/mind/original_mind = first.mind
	TEST_ASSERT(second.take_over(first, TRUE), "Living recipient could not take over another mob")
	TEST_ASSERT(!first.mind && second.mind == original_mind && original_mind.current == second, "Mind did not move in one step")
	qdel(first)
	TEST_ASSERT(isnull(panel.get_target()), "Deleted target still active")
	TEST_ASSERT(length(record.players) == 2 && (record in details.bodies), "Deleting a body lost its occupants")
	TEST_ASSERT_EQUAL(record.summary()["status"], "Gone", "Deleted body still shown as present")
	details.logging["[LOG_SURRENDER]"] = list("test surrender" = "Account log")
	log_window.ckey = details.ckey
	log_window.record = record
	var/list/log_data = log_window.log_data(details, null)
	TEST_ASSERT(!log_data["connected"] && log_data["lines"][1]["message"] == "Account log", "Disconnected account logs were lost")
	log_window.by_player = FALSE
	log_window.shown_types = LOG_SAY
	log_data = log_window.log_data(details, null)
	TEST_ASSERT(log_data["lines"][1]["message"] == "Body log", "Deleted body lost its own logs")
#endif
