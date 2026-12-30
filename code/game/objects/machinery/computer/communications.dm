
#define STATE_DEFAULT 1
#define STATE_EVACUATION 2
#define STATE_EVACUATION_CANCEL 3
#define STATE_DISTRESS 4
#define STATE_MESSAGELIST 5
#define STATE_VIEWMESSAGE 6
#define STATE_DELMESSAGE 7
#define STATE_STATUSDISPLAY 8
#define STATE_ALERT_LEVEL 9
#define STATE_CONFIRM_LEVEL 10
#define STATE_RELATIONS 11
#define STATE_LOANS 12
#define STATE_ERT 13
#define STATE_DISTRESS_CONFIRM 14

//Note: Commented out procs are things I left alone and did not revise. Usually AI-related interactions.

// The communications computer
/obj/machinery/computer/communications
	name = "communications console"
	desc = "This can be used for various important functions."
	icon_state = "computer_small"
	screen_overlay = "comm"
	req_access = list(ACCESS_MARINE_BRIDGE)
	circuit = /obj/item/circuitboard/computer/communications
	interaction_flags = INTERACT_MACHINE_TGUI
	var/prints_intercept = TRUE
	var/authenticated = 0
	var/list/messagetitle = list()
	var/list/messagetext = list()
	var/currmsg = 0
	var/aicurrmsg = 0
	var/state = STATE_DEFAULT
	var/aistate = STATE_DEFAULT
	var/cooldown_message = FALSE //Based on world.time.
	var/cooldown_request = FALSE
	var/cooldown_central = FALSE
	var/just_called = FALSE
	var/tmp_alertlevel = SEC_LEVEL_GREEN

	var/status_display_freq = "1435"
	var/stat_msg1
	var/stat_msg2
	faction = FACTION_TERRAGOV
	var/basic_comms = FALSE

/obj/machinery/computer/communications/bee
	machine_stat = BROKEN

/obj/machinery/computer/communications/bee/Initialize(mapload)
	. = ..()
	update_icon()


/obj/machinery/computer/communications/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Communications", name)
		ui.open()

/obj/machinery/computer/communications/ui_data(mob/living/user)
	var/list/data = list()
	data["authenticated"] = authenticated
	data["fullyAuthenticated"] = authenticated == 2
	data["screen"] = state
	data["faction"] = faction
	data["factionName"] = GLOB.faction_to_acronym[faction] || faction
	data["basicComms"] = basic_comms
	data["alertLevel"] = SSsecurity_level.get_current_level_as_text()
	data["shipName"] = SSmapping.configs[SHIP_MAP].map_name
	data["evacStatus"] = SSevacuation.evac_status
	data["evacuationInProgress"] = SSevacuation.evac_status == EVACUATION_STATUS_INITIATING
	data["evacuationStandingBy"] = SSevacuation.evac_status == EVACUATION_STATUS_STANDING_BY
	data["evacEta"] = SSevacuation.get_status_panel_eta()
	data["selfDestructActive"] = SSevacuation.dest_status >= NUKE_EXPLOSION_ACTIVE
	data["stateOfEmergency"] = !!(SSsecurity_level.current_security_level.sec_level_flags & SEC_LEVEL_FLAG_STATE_OF_EMERGENCY)
	data["canChangeAlert"] = !(SSsecurity_level.current_security_level.sec_level_flags & SEC_LEVEL_FLAG_CANNOT_SWITCH)
	data["tmpAlertLevel"] = SSsecurity_level.number_level_to_text(tmp_alertlevel)
	data["distressAllowed"] = CONFIG_GET(flag/infestation_ert_allowed)
	data["highCommandOnline"] = length(GLOB.admins) > 0
	data["canAward"] = ishuman(user) && ismarinecommandjob(user.job)
	data["onCooldown"] = TIMER_COOLDOWN_RUNNING(user, COOLDOWN_HUD_ORDER) || world.time < cooldown_message + COOLDOWN_COMM_MESSAGE
	data["centralCooldown"] = world.time < cooldown_central + COOLDOWN_COMM_CENTRAL
	data["statusMsg1"] = stat_msg1
	data["statusMsg2"] = stat_msg2

	data["messages"] = list()
	for(var/i in 1 to length(messagetitle))
		data["messages"] += list(list(
			"id" = i,
			"title" = messagetitle[i],
			"body" = messagetext[i],
		))
	data["currentMessage"] = currmsg
	if(currmsg && currmsg <= length(messagetitle))
		data["messageTitle"] = messagetitle[currmsg]
		data["messageBody"] = messagetext[currmsg]

	data["alertLevels"] = list()
	for(var/iter_level_text AS in SSsecurity_level.available_levels)
		var/datum/security_level/iter_level_datum = SSsecurity_level.available_levels[iter_level_text]
		if(!(iter_level_datum.sec_level_flags & SEC_LEVEL_FLAG_CAN_SWITCH_COMMS_CONSOLE))
			continue
		data["alertLevels"] += list(list("name" = iter_level_datum.name))

	data["relations"] = list()
	for(var/other_faction in get_faction_relation_targets(faction))
		if(other_faction in GLOB.noncanon_factions) //we dont let them see or change relations with secret factions.
			continue
		data["relations"] += list(list(
			"faction" = other_faction,
			"name" = GLOB.faction_to_acronym[other_faction] || other_faction,
			"relation" = get_faction_relation(faction, other_faction), // directional IFF
		))

	data["loanTargets"] = list()
	for(var/other_faction in loanable_factions(faction))
		data["loanTargets"] += list(list(
			"faction" = other_faction,
			"name" = GLOB.faction_to_acronym[other_faction] || other_faction,
		))
	data["loans"] = loan_ui_entries(faction)
	var/datum/money_account/command_fund = get_department_fund(faction, "Command")
	data["commandBalance"] = command_fund ? round(command_fund.money, 0.01) : 0
	data["loanTerms"] = faction_loan_terms()
	data["withdrawal"] = withdrawal_ui_data(faction)
	data["erts"] = purchasable_ert_ui_data(faction)

	return data

///All actions return TRUE when handled so tgui refreshes immediately after every button press.
/obj/machinery/computer/communications/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/ui_state)
	. = ..()
	if(.)
		return TRUE

	var/mob/user = ui?.user || usr
	if(!user || !can_interact(user))
		return FALSE
	if(!authenticated && action != "login") // The window hides the rest, but a client can still send it.
		return FALSE

	switch(action)
		if("main")
			state = STATE_DEFAULT
			return TRUE

		if("login")
			if(isAI(user))
				authenticated = 2
				return TRUE
			if(!ishuman(user))
				to_chat(user, span_warning("Only crew with an ID can log in."))
				return TRUE
			var/mob/living/carbon/human/C = user
			var/obj/item/card/id/I = C.get_active_held_item()
			if(!istype(I))
				I = C.wear_id
			if(istype(I) && check_access(I))
				authenticated = 2
			else
				to_chat(user, span_warning("Access denied."))
			return TRUE

		if("logout")
			authenticated = 0
			state = STATE_DEFAULT
			return TRUE

		if("swipeidseclevel")
			var/mob/M = user
			var/obj/item/card/id/I = M.get_active_held_item()
			if(istype(I) && ((ACCESS_MARINE_CAPTAIN in I.access) || (ACCESS_MARINE_BRIDGE in I.access)))
				switch_alert_level(tmp_alertlevel)
			else
				to_chat(user, span_warning("ID required, hold the authorized ID in your hand."))
			tmp_alertlevel = SEC_LEVEL_GREEN //Reset to green.
			state = STATE_DEFAULT
			return TRUE

		if("announce")
			if(authenticated != 2)
				return TRUE
			if(TIMER_COOLDOWN_RUNNING(user, COOLDOWN_HUD_ORDER))
				to_chat(user, span_warning("You've sent an announcement or message too recently!"))
				return TRUE
			if(world.time < cooldown_message + COOLDOWN_COMM_MESSAGE)
				to_chat(user, span_warning("Please allow at least [COOLDOWN_COMM_MESSAGE*0.1] second\s to pass between announcements."))
				return TRUE

			var/input = tgui_input_text(user, "Please write a message to announce to the the public.", "[faction] Public Announcement", "", multiline = TRUE, encode = FALSE, max_length = 500)
			if(!input || !(user in view(1,src)) || authenticated != 2 || world.time < cooldown_message + COOLDOWN_COMM_MESSAGE)
				return TRUE

			var/filter_result = CAN_BYPASS_FILTER(user) ? null : is_ic_filtered(input)
			if(filter_result)
				to_chat(user, span_warning("That announcement contained a word prohibited in IC chat! Consider reviewing the server rules.\n<span replaceRegex='show_filtered_ic_chat'>\"[input]\"</span>"))
				SSblackbox.record_feedback(FEEDBACK_TALLY, "ic_blocked_words", 1, lowertext(config.ic_filter_regex.match))
				REPORT_CHAT_FILTER_TO_USER(src, filter_result)
				log_filter("IC", input, filter_result)
				return TRUE

			if(NON_ASCII_CHECK(input))
				to_chat(user, span_warning("That announcement contained characters prohibited in IC chat! Consider reviewing the server rules."))
				return TRUE

			var/subtitle = "Sent by [user]"
			if(ishuman(user))
				var/mob/living/carbon/human/sender = user
				subtitle = "Sent by [sender.get_paygrade(PAYGRADE_FULL) ? sender.get_paygrade(PAYGRADE_FULL) : sender.job.title] [sender.real_name]"
			priority_announce(input, subtitle = subtitle)
			message_admins("[ADMIN_TPMONTY(user)] has just sent a public announcement")
			log_game("[key_name(user)] has just sent a public announcement.")
			TIMER_COOLDOWN_START(user, COOLDOWN_HUD_ORDER, CIC_ORDER_COOLDOWN)
			cooldown_message = world.time
			return TRUE

		if("factionannounce")
			if(authenticated != 2)
				return TRUE
			if(TIMER_COOLDOWN_RUNNING(user, COOLDOWN_HUD_ORDER))
				to_chat(user, span_warning("You've sent an announcement or message too recently!"))
				return TRUE
			if(world.time < cooldown_message + COOLDOWN_COMM_MESSAGE)
				to_chat(user, span_warning("Please allow at least [COOLDOWN_COMM_MESSAGE*0.1] second\s to pass between announcements."))
				return TRUE

			var/input = tgui_input_text(user, "Please write a message to announce to the console's faction..", "[faction] Announcement", "", multiline = TRUE, encode = FALSE, max_length = 500)
			if(!input || !(user in view(1,src)) || authenticated != 2 || world.time < cooldown_message + COOLDOWN_COMM_MESSAGE)
				return TRUE

			var/filter_result = CAN_BYPASS_FILTER(user) ? null : is_ic_filtered(input)
			if(filter_result)
				to_chat(user, span_warning("That announcement contained a word prohibited in IC chat! Consider reviewing the server rules.\n<span replaceRegex='show_filtered_ic_chat'>\"[input]\"</span>"))
				SSblackbox.record_feedback(FEEDBACK_TALLY, "ic_blocked_words", 1, lowertext(config.ic_filter_regex.match))
				REPORT_CHAT_FILTER_TO_USER(src, filter_result)
				log_filter("IC", input, filter_result)
				return TRUE

			if(NON_ASCII_CHECK(input))
				to_chat(user, span_warning("That announcement contained characters prohibited in IC chat! Consider reviewing the server rules."))
				return TRUE

			var/subtitle = "Sent by [user]"
			if(ishuman(user))
				var/mob/living/carbon/human/sender = user
				subtitle = "Sent by [sender.get_paygrade(PAYGRADE_FULL) ? sender.get_paygrade(PAYGRADE_FULL) : sender.job.title] [sender.real_name]"
			faction_announce(input, subtitle = subtitle, to_faction = faction)
			message_admins("[ADMIN_TPMONTY(user)] has just sent a faction announcement")
			log_game("[key_name(user)] has just sent a faction announcement.")
			TIMER_COOLDOWN_START(user, COOLDOWN_HUD_ORDER, CIC_ORDER_COOLDOWN)
			cooldown_message = world.time
			return TRUE

		if("award")
			if(!isliving(user))
				to_chat(user, span_warning("Only the Captain can award medals."))
				return TRUE
			var/mob/living/user_living = user
			if(!ismarinecommandjob(user_living.job))
				to_chat(user, span_warning("Only the Captain can award medals."))
				return TRUE
			if(do_award_medal(user))
				visible_message(span_notice("[src] prints a medal."))
			return TRUE

		if("evacuation_start")
			if(state != STATE_EVACUATION)
				state = STATE_EVACUATION
				return TRUE

			if(world.time < EVACUATION_TIME_LOCK) //Cannot call it early in the round.
				to_chat(user, span_warning("NTC protocol does not allow immediate evacuation. Please wait another [round((EVACUATION_TIME_LOCK-world.time)/600)] minutes before trying again."))
				return TRUE

			if(!SSticker?.mode)
				to_chat(user, span_warning("The [SSmapping.configs[SHIP_MAP].map_name]'s distress beacon must be activated prior to evacuation taking place."))
				return TRUE

			if(SSsecurity_level.get_current_level_as_number() < SEC_LEVEL_RED)
				to_chat(user, span_warning("The ship must be under red alert in order to enact evacuation procedures."))
				return TRUE

			if(SSevacuation.scuttle_flags & FLAGS_EVACUATION_DENY)
				to_chat(user, span_warning("The NTC has placed a lock on deploying the evacuation pods."))
				return TRUE

			if(!SSevacuation.initiate_evacuation())
				to_chat(user, span_warning("You are unable to initiate an evacuation procedure right now!"))
				return TRUE

			if(!SSevacuation.dest_master)
				SSevacuation.prepare()
			SSevacuation.enable_self_destruct()
			log_game("[key_name(user)] has called for an emergency evacuation.")
			message_admins("[ADMIN_TPMONTY(user)] has called for an emergency evacuation.")
			post_status("shuttle")
			state = STATE_DEFAULT
			return TRUE

		if("delta_cancel")
			if(state != STATE_EVACUATION_CANCEL)
				state = STATE_EVACUATION_CANCEL
				return TRUE

			if(!SSevacuation.cancel_evacuation())
				to_chat(user, span_warning("You are unable to cancel the evacuation right now!"))
				return TRUE

			spawn(35) //some time between AI announcements for evac cancel and SD cancel.
				if(SSevacuation.evac_status == EVACUATION_STATUS_STANDING_BY)
					//if the self_destruct is active we try to cancel it (which includes lowering alert level to red)
					if(!SSevacuation.cancel_self_destruct(1))
						//if SD wasn't active (likely canceled manually in the SD room), then we lower the alert level manually.
						SSsecurity_level.set_level(SEC_LEVEL_RED, TRUE)

			log_game("[key_name(user)] has canceled the emergency evacuation.")
			message_admins("[ADMIN_TPMONTY(user)] has canceled the emergency evacuation.")
			state = STATE_DEFAULT
			return TRUE

		if("distressmenu")
			state = STATE_DISTRESS
			return TRUE

		if("distress")
			if(state != STATE_DISTRESS_CONFIRM)
				state = STATE_DISTRESS_CONFIRM
				return TRUE

			if(!CONFIG_GET(flag/infestation_ert_allowed))
				log_admin_private("[key_name(user)] may have attempted a href exploit on a [src]. [AREACOORD(user)].")
				message_admins("[ADMIN_TPMONTY(user)] may be attempting a href exploit on a [src]. [ADMIN_VERBOSEJMP(user)].")
				return TRUE

			if(!SSticker?.mode)
				return TRUE //Not a game mode?

			if(just_called || SSticker.mode.waiting_for_candidates)
				to_chat(user, span_warning("The distress beacon has been just launched."))
				return TRUE

			if(SSticker.mode.on_distress_cooldown)
				to_chat(user, span_warning("The distress beacon is currently recalibrating."))
				return TRUE

			var/All[] = SSticker.mode.count_humans_and_xenos(null, COUNT_CULT_TOWARDS_XENOS | COUNT_GREENOS_TOWARDS_MARINES)
			var/AllMarines[] = All[1]
			var/AllXenos[] = All[2]

			SSticker.mode.distress_cancelled = FALSE
			just_called = TRUE
			var/datum/emergency_call/E = SSticker.mode.get_random_call()
			var/admin_response = admin_approval("<span color='prefix'>DISTRESS:</span> [ADMIN_TPMONTY(user)] has called a Distress Beacon that was received by [E.name]. Humans: [AllMarines], Xenos: [AllXenos].",
				user_message = span_boldnotice("A distress beacon will launch in 60 seconds unless High Command responds otherwise."),
				options = list("approve" = "approve", "deny" = "deny", "deny without annoncing" = "deny without annoncing"),
				user = user, admin_sound = sound('sound/effects/sos-morse-code.ogg', channel = CHANNEL_ADMIN))
			just_called = FALSE
			cooldown_request = world.time
			if(admin_response == "deny")
				SSticker.mode.distress_cancelled = TRUE
				priority_announce("The distress signal has been blocked, the launch tubes are now recalibrating.", "Distress Beacon")
				return TRUE
			if(admin_response == "deny without annoncing")
				SSticker.mode.distress_cancelled = TRUE
				return TRUE
			if(SSticker.mode.on_distress_cooldown || SSticker.mode.waiting_for_candidates)
				return TRUE
			if(SSticker.mode.activate_distress(E))
				SSticker.mode.picked_call.calling_faction = faction
			E.base_probability = 0
			state = STATE_DEFAULT
			return TRUE

		if("ert")
			state = STATE_ERT
			return TRUE

		if("purchaseert")
			if(authenticated != 2)
				return TRUE
			if(state != STATE_ERT)
				state = STATE_ERT
				return TRUE

			var/datum/purchasable_ert/ert = get_purchasable_ert_by_id(params["ert"])
			if(!can_faction_buy_ert(faction, ert))
				to_chat(user, span_warning("That response team is not available to [faction]."))
				return TRUE
			if(!SSticker?.mode || just_called || SSticker.mode.waiting_for_candidates || SSticker.mode.on_distress_cooldown)
				to_chat(user, span_warning("The distress beacon is currently unavailable."))
				return TRUE

			var/fund_department = params["fund"]
			if(fund_department != "Command" && fund_department != "Security")
				to_chat(user, span_warning("Select a Command or Security department fund."))
				return TRUE

			var/dispatch_order = istext(params["message"]) ? trim(strip_html(params["message"])) : null
			if(dispatch_order && ((!CAN_BYPASS_FILTER(user) && is_ic_filtered(dispatch_order)) || NON_ASCII_CHECK(dispatch_order)))
				to_chat(user, span_warning("That dispatch order can't be sent. Please reword it."))
				return TRUE

			initialize_funds()
			var/datum/money_account/fund = get_department_fund(faction, fund_department)
			if(!withdraw_from_account(fund, ert.cost, "ERT Dispatch", "Purchase of [ert.name]", "COMMS"))
				to_chat(user, span_warning("Your [fund_department] department fund cannot cover the [ert.cost]c fee."))
				return TRUE

			var/datum/emergency_call/E = new ert.call_type()
			E.was_purchased = TRUE
			E.calling_faction = faction
			E.purchasing_faction = faction
			E.purchase_cost = ert.cost
			E.purchase_fund_department = fund_department
			if(dispatch_order)
				E.dispatch_message = dispatch_order
				log_game("[key_name(user)] set the dispatch order for [ert.name]: [dispatch_order]")

			var/list/All[] = SSticker.mode.count_humans_and_xenos(null, COUNT_CULT_TOWARDS_XENOS | COUNT_GREENOS_TOWARDS_MARINES)
			SSticker.mode.distress_cancelled = FALSE
			just_called = TRUE
			var/admin_response = admin_approval("<span color='prefix'>PURCHASED ERT:</span> [ADMIN_TPMONTY(user)] purchased [ert.name] for [faction] ([fund_department], [ert.cost]c). Humans: [All[1]], Xenos: [All[2]].",
				user_message = span_boldnotice("Your purchased [ert.name] will launch in 60 seconds unless High Command responds otherwise."),
				options = list("approve" = "approve", "deny" = "deny", "deny without annoncing" = "deny without annoncing"),
				user = user, admin_sound = sound('sound/effects/sos-morse-code.ogg', channel = CHANNEL_ADMIN))
			just_called = FALSE
			cooldown_request = world.time
			if(admin_response != "approve" || !SSticker?.mode || SSticker.mode.on_distress_cooldown || SSticker.mode.waiting_for_candidates)
				E.refund_purchase()
				if(admin_response == "deny")
					priority_announce("The distress signal has been blocked, the launch tubes are now recalibrating.", "Distress Beacon")
				state = STATE_ERT
				return TRUE
			if(!SSticker.mode.activate_distress(E))
				E.refund_purchase()
				state = STATE_ERT
				return TRUE

			faction_announce("[faction] has contracted [ert.name] for [ert.cost]c from the [fund_department] department fund.", "ERT Contract", "Emergency response team inbound.", should_play_sound = TRUE, to_faction = faction)
			message_admins("[ADMIN_TPMONTY(user)] purchased [ert.name] for [faction] using [fund_department] funds ([ert.cost]c).")
			log_game("[key_name(user)] purchased [ert.name] for [faction] using [fund_department] funds ([ert.cost]c).")
			state = STATE_DEFAULT
			return TRUE

		if("calloffteam")
			if(authenticated != 2)
				return TRUE
			var/datum/emergency_call/team = SSticker?.mode?.picked_call
			if(!team || team.calling_faction != faction || !team.call_off())
				to_chat(user, span_warning("There's no call of yours to take back anymore."))
				return TRUE
			log_game("[key_name(user)] called off the response team [team.name].")
			priority_announce("[faction] has taken back its distress call.", "Distress Beacon")
			return TRUE

		if("messagelist")
			currmsg = 0
			state = STATE_MESSAGELIST
			return TRUE

		if("viewmessage")
			state = STATE_VIEWMESSAGE
			if(!currmsg)
				var/message_number = round(text2num(params["message-num"]))
				if(message_number >= 1 && message_number <= length(messagetitle))
					currmsg = message_number
				else
					state = STATE_MESSAGELIST
			return TRUE

		if("delmessage")
			state = (currmsg) ? STATE_DELMESSAGE : STATE_MESSAGELIST
			return TRUE

		if("delmessage2")
			if(authenticated && currmsg)
				messagetitle.Cut(currmsg, currmsg + 1)
				messagetext.Cut(currmsg, currmsg + 1)
				if(currmsg == aicurrmsg)
					aicurrmsg = 0
				currmsg = 0
			state = (authenticated) ? STATE_MESSAGELIST : STATE_VIEWMESSAGE
			return TRUE

		if("status")
			state = STATE_STATUSDISPLAY
			return TRUE

		if("setstat")
			switch(params["statdisp"])
				if("message")
					post_status("message", stat_msg1, stat_msg2)
				if("alert")
					post_status("alert", params["alert"])
				else
					post_status(params["statdisp"])
			return TRUE

		if("setmsg1")
			stat_msg1 = reject_bad_text(params["value"], 40)
			post_status("message", stat_msg1, stat_msg2)
			return TRUE

		if("setmsg2")
			stat_msg2 = reject_bad_text(params["value"], 40)
			post_status("message", stat_msg1, stat_msg2)
			return TRUE

		if("messageNTC")
			if(authenticated != 2)
				return TRUE
			if(world.time < cooldown_central + COOLDOWN_COMM_CENTRAL)
				to_chat(user, span_warning("Arrays recycling.  Please stand by."))
				return TRUE

			var/msg = tgui_input_text(user, "Please choose a message to transmit to the NTC High Command.  Please be aware that this process is very expensive, and abuse will lead to termination.  Transmission does not guarantee a response. There is a small delay before you may send another message. Be clear and concise.", "To abort, send an empty message.", "", encode = FALSE)
			if(!msg || !user.Adjacent(src) || authenticated != 2 || world.time < cooldown_central + COOLDOWN_COMM_CENTRAL)
				return TRUE

			tgmc_message(msg, user)
			to_chat(user, span_notice("Message transmitted."))
			user.log_talk(msg, LOG_SAY, tag = "NTC announcement")
			cooldown_central = world.time
			return TRUE

		if("securitylevel")
			tmp_alertlevel = SSsecurity_level.text_level_to_number(params["newalertlevel"])
			if(!tmp_alertlevel)
				tmp_alertlevel = SEC_LEVEL_GREEN
			if(isAI(user))
				switch_alert_level(tmp_alertlevel)
				tmp_alertlevel = SEC_LEVEL_GREEN
				state = STATE_DEFAULT
			else
				state = STATE_CONFIRM_LEVEL
			return TRUE

		if("changeseclevel")
			state = STATE_ALERT_LEVEL
			return TRUE

		if("relations")
			state = STATE_RELATIONS
			return TRUE

		if("loans")
			state = STATE_LOANS
			return TRUE

		if("requestloan")
			if(authenticated != 2)
				return TRUE
			var/target_faction = params["target"]
			var/amount = round(text2num(params["amount"]), 0.01)
			var/datum/faction_loan/loan = request_faction_loan(faction, target_faction, amount, user?.real_name)
			if(!loan)
				to_chat(user, span_warning("Loan request failed. Check the amount, active loans, and both factions' Command department funds."))
			else
				to_chat(user, span_info("Loan #[loan.id] requested from [target_faction]. Awaiting their approval."))
			state = STATE_LOANS
			return TRUE

		if("withdrawal")
			if(authenticated != 2)
				return TRUE
			var/was_active = !!GLOB.faction_withdrawals[faction]
			if(toggle_faction_withdrawal(faction, user.real_name))
				message_admins("[ADMIN_TPMONTY(user)] [was_active ? "cancelled" : "started"] the withdrawal of [faction].")
			else
				to_chat(user, span_warning("The withdrawal can't be changed right now."))
			return TRUE

		if("sendfunds")
			if(authenticated != 2)
				return TRUE
			if(send_faction_funds(faction, params["target"], text2num(params["amount"]), user.real_name))
				message_admins("[ADMIN_TPMONTY(user)] sent [params["amount"]]c from [faction] to [params["target"]].")
			else
				to_chat(user, span_warning("Transfer failed. Check the amount and your Command department fund."))
			state = STATE_LOANS
			return TRUE

		if("acceptloan")
			if(authenticated != 2)
				return TRUE
			var/datum/faction_loan/loan = get_faction_loan(params["id"])
			if(!accept_faction_loan(loan, faction, user?.real_name))
				to_chat(user, span_warning("Unable to accept that loan request."))
			state = STATE_LOANS
			return TRUE

		if("denyloan")
			if(authenticated != 2)
				return TRUE
			var/datum/faction_loan/loan = get_faction_loan(params["id"])
			if(!deny_faction_loan(loan, faction, user?.real_name))
				to_chat(user, span_warning("Unable to deny that loan request."))
			state = STATE_LOANS
			return TRUE

		if("setrelation")
			if(authenticated != 2)
				return TRUE
			var/target_faction = params["target"]
			var/new_relation = params["relation"]
			if(!target_faction || target_faction == faction)
				return TRUE
			if(!(target_faction in get_faction_relation_targets(faction)))
				return TRUE
			if(!(new_relation in list(FACTION_RELATION_HOSTILE, FACTION_RELATION_NEUTRAL, FACTION_RELATION_ALLIED)))
				return TRUE
			if(!set_faction_relation(faction, target_faction, new_relation))
				return TRUE
			log_game("[key_name(user)] set [faction] IFF recognition: [faction] -> [target_faction] = [new_relation] (one-way).")
			message_admins("[ADMIN_TPMONTY(user)] set [faction] IFF recognition: [faction] -> [target_faction] = [new_relation] (one-way).")
			if(new_relation != FACTION_RELATION_NEUTRAL) //dont spam neutraling
				faction_announce("[faction] IFF now recognizes [target_faction] as [new_relation].", "IFF Change.", "Faction relations adjusted.", should_play_sound = FALSE, to_faction = faction)
			state = STATE_RELATIONS
			return TRUE

	return FALSE

/obj/machinery/computer/communications/proc/post_status(command, data1, data2)
	for(var/obj/machinery/status_display/display as anything in GLOB.machines)
		if(istype(display, /obj/machinery/status_display/ai))
			continue
		if(display.machine_stat & (NOPOWER|BROKEN))
			continue
		switch(command)
			if("blank")
				display.remove_display()
				display.set_message(null, null)
			if("time")
				display.set_message(time2text(world.realtime, "hh:mm"), "STATION TIME")
				display.update()
			if("shuttle")
				display.set_message("SHUTTLE ETA", SSevacuation.get_status_panel_eta())
				display.update()
			if("message")
				display.set_message(data1, data2)
				display.update()
			if("alert")
				var/picture = data1
				if(!(picture in GLOB.status_display_icons))
					picture = "default"
				display.set_picture(picture)


/obj/machinery/computer/communications/proc/switch_alert_level(new_level)
	var/old_level = SSsecurity_level.get_current_level_as_text()
	SSsecurity_level.set_level(new_level)
	if(SSsecurity_level.get_current_level_as_text() == old_level)
		return //Only notify the admins if an actual change happened
	log_game("[key_name(usr)] has changed the security level from [old_level] to [SSsecurity_level.get_current_level_as_text()].")
	message_admins("[ADMIN_TPMONTY(usr)] has changed the security level from [old_level] to [SSsecurity_level.get_current_level_as_text()].")

/obj/machinery/computer/communications/som
	name = "som communications console"
	req_access = list(ACCESS_SOM_COMMAND)
	basic_comms = TRUE
	faction = FACTION_SOM

/obj/machinery/computer/communications/cm
	name = "cm communications console"
	req_access = ACCESS_ICC_LEADPREP
	basic_comms = TRUE
	faction = FACTION_ICC

/obj/machinery/computer/communications/ntc
	name = "ntc communications console"
	req_access = list(ACCESS_MARINE_BRIDGE)
	basic_comms = TRUE
	faction = FACTION_TERRAGOV

/obj/machinery/computer/communications/coe
	name = "coe communications console"
	req_access = null
	basic_comms = TRUE
	faction = FACTION_CULT

/obj/machinery/computer/communications/kn
	name = "kn communications console"
	req_access = ACCESS_VSD_LEADPREP
	basic_comms = TRUE
	faction = FACTION_VSD

/obj/machinery/computer/communications/pmc
	name = "ac communications console"
	req_access = ACCESS_NT_CORPORATE
	basic_comms = TRUE
	faction = FACTION_NANOTRASEN


#undef STATE_DEFAULT
#undef STATE_MESSAGELIST
#undef STATE_VIEWMESSAGE
#undef STATE_DELMESSAGE
#undef STATE_STATUSDISPLAY
#undef STATE_ALERT_LEVEL
#undef STATE_CONFIRM_LEVEL
#undef STATE_RELATIONS
#undef STATE_LOANS
#undef STATE_ERT
#undef STATE_DISTRESS_CONFIRM
