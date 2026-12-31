/datum/admins
	/// This admin's own windows, so they come back the way they were left: key = /datum/admin_window
	var/list/datum/admin_window/admin_windows = list()

/// Returns this admin's window of `window_type` about `subject`, making it if needed.
/datum/admins/proc/get_admin_window(window_type, subject = "")
	RETURN_TYPE(/datum/admin_window)
	if(!ispath(window_type, /datum/admin_window) || IsAdminAdvancedProcCall())
		return
	var/window_key = "[window_type]-[subject]"
	if(!admin_windows[window_key])
		admin_windows[window_key] = new window_type(src)
	return admin_windows[window_key]

/// A window that belongs to one admin.
/datum/admin_window
	var/datum/admins/owner
	/// The TGUI interface's name.
	var/interface
	/// How often it updates by itself. 0 for only when something is clicked.
	var/refresh_time = 5 SECONDS
	var/refresh_timer
	var/is_open = FALSE
	/// Historical activity requires log access in addition to normal admin access.
	var/requires_logs = FALSE

GENERAL_PROTECT_DATUM(/datum/admin_window)

/datum/admin_window/New(datum/admins/owner)
	src.owner = owner

/datum/admin_window/Destroy(force)
	deltimer(refresh_timer)
	owner = null
	return ..()

/datum/admin_window/ui_state(mob/user)
	return ADMIN_STATE(R_ADMIN)

/datum/admin_window/ui_status(mob/user, datum/ui_state/state)
	// The default status calculation also grants access to nearby ghosts.
	if(!owner?.is_active_viewer(user))
		return UI_CLOSE
	if(!has_window_rights(owner.rank?.rights))
		return UI_CLOSE
	return UI_INTERACTIVE

/// check_rights_for accepts any matching bit. These windows require every bit in the mask.
/datum/admin_window/proc/has_window_rights(rights)
	var/required = requires_logs ? (R_ADMIN|R_LOG) : R_ADMIN
	return (rights & required) == required

/datum/admin_window/ui_interact(mob/user, datum/tgui/ui)
	if(ui_status(user) != UI_INTERACTIVE)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	ui = new(user, src, interface)
	ui.set_autoupdate(FALSE)
	if(!ui.open())
		return
	is_open = TRUE
	if(refresh_time && !refresh_timer)
		refresh_timer = addtimer(CALLBACK(src, PROC_REF(refresh)), refresh_time, TIMER_STOPPABLE|TIMER_LOOP)

/datum/admin_window/ui_close(mob/user)
	. = ..()
	is_open = FALSE
	deltimer(refresh_timer)
	refresh_timer = null

/datum/admin_window/proc/refresh()
	SStgui.update_uis(src)

/// Shows the window, or brings it up to date if it's open already.
/datum/admin_window/proc/show()
	var/mob/viewer = owner?.owner?.mob
	if(viewer && ui_status(viewer) == UI_INTERACTIVE)
		ui_interact(viewer)

/datum/admin_window/ui_data(mob/user)
	if(ui_status(user) != UI_INTERACTIVE)
		return
	var/client/admin = user.client
	return list(
		// Seconds since midnight, by the same clock as people's logs. Everything else is sent as seconds ago.
		"clock" = text2num(time_stamp("hh")) * 3600 + text2num(time_stamp("mm")) * 60 + text2num(time_stamp("ss")),
		"ban_mode" = owner.ban_mode_until > world.time && check_rights_for(admin, R_BAN),
		"rights" = list(
			"ban" = check_rights_for(admin, R_BAN),
			"fun" = check_rights_for(admin, R_FUN),
			"subtle" = check_rights_for(admin, R_FUN|R_MENTOR),
			"debug" = check_rights_for(admin, R_DEBUG),
			"logs" = check_rights_for(admin, R_LOG),
			"permissions" = check_rights_for(admin, R_PERMISSIONS),
			"varedit" = check_rights_for(admin, R_VAREDIT),
		),
	)

/// Refreshing a window must never open a connection or run a query.
/datum/admin_window/proc/database_issue()
	if(!CONFIG_GET(flag/sql_enabled))
		return "SQL is disabled on this server."
	if(!SSdbcore?.IsConnected())
		return "The database is offline."
	return null

/// Recheck on click in case the connection changed after the last refresh.
/datum/admin_window/proc/database_ready()
	var/issue = database_issue()
	if(issue)
		to_chat(usr, span_warning(issue))
		return FALSE
	return TRUE

/// Buttons that every window has.
/datum/admin_window/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || ui.user != usr || ui.src_object != src || ui.closing || ui_status(usr) != UI_INTERACTIVE)
		return TRUE
	if(!istext(action) || (!isnull(params) && !islist(params)))
		return TRUE
	params ||= list()
	switch(action)
		if("refresh")
			return TRUE
		if("open_player")
			owner.open_player_window(/datum/admin_window/player/panel, params["ckey"])
		if("open_player_logs")
			if(!check_rights(R_LOG))
				return TRUE
			owner.open_player_window(/datum/admin_window/player/logs, params["ckey"])
		if("player_combat")
			var/player_key = params["ckey"]
			if(!check_rights(R_LOG) || !istext(player_key) || !GLOB.player_details[player_key])
				return TRUE
			var/datum/admin_window/combat_overview/combat = owner.get_admin_window(/datum/admin_window/combat_overview)
			combat.start_search("@[player_key]")
			combat.show()
			return TRUE
		if("ban_mode")
			if(!check_rights(R_BAN) || IsAdminAdvancedProcCall())
				return TRUE
			var/client/admin = usr.client
			if(owner.ban_mode_until > world.time)
				owner.ban_mode_until = 0
			else if(tgui_alert(usr, "Skip final Yes/No prompts for kicks, lobby kicks and bans for five minutes?", "Ban mode", list("Enable", "Cancel")) == "Enable")
				if(!admin || usr?.client != admin || ui_status(usr) != UI_INTERACTIVE || !check_rights(R_BAN))
					return TRUE
				owner.ban_mode_until = world.time + 5 MINUTES
				log_admin_private("[admin.ckey] enabled ban mode for five minutes.")
			return TRUE
		if("local_bans")
			if(check_rights(R_BAN))
				owner.manage_local_bans()
			return TRUE
		if("jump_body")
			if(!check_rights(R_LOG) || !istext(params["id"]))
				return TRUE
			for(var/datum/body_record/record AS in SSround_history.bodies)
				if(record.id != params["id"])
					continue
				var/mob/current = record.body?.resolve()
				if(current && get_turf(current))
					run_link(list("observejump" = REF(current)))
				else
					var/list/place = record.removal_place || record.death_place || (length(record.trail) && record.trail[length(record.trail)])
					if(place)
						run_link(list("observecoordjump" = "1", "X" = "[place["x"]]", "Y" = "[place["y"]]", "Z" = "[place["z"]]"))
					else
						to_chat(usr, span_warning("This body has no recorded location."))
				return TRUE
			return TRUE
		if("open_body")
			if(!check_rights(R_LOG) || !istext(params["id"]))
				return TRUE
			var/datum/admin_window/body_history/window = owner.get_admin_window(/datum/admin_window/body_history)
			window.show_body(params["id"])
		if("jump_to_place")
			var/x = params["x"]
			var/y = params["y"]
			var/z = params["z"]
			if(isnum(x) && isnum(y) && isnum(z) && locate(x, y, z))
				run_link(list("observecoordjump" = "1", "X" = "[x]", "Y" = "[y]", "Z" = "[z]"))
		if("private_message", "notes")
			var/recipient = params["ckey"]
			if(!istext(recipient) || !GLOB.player_details[recipient])
				return TRUE
			if(action == "notes")
				if(check_rights(R_BAN) && database_ready())
					run_link(list("showmessageckey" = recipient))
			else if(GLOB.directory[recipient])
				INVOKE_ASYNC(ui.user.client, TYPE_PROC_REF(/client, private_message), recipient, null)

/// Opens the View Variables window. The proc for it only checks that someone is any kind of admin.
/datum/admin_window/proc/view_variables(datum/thing)
	if(check_rights(R_VAREDIT))
		owner.owner.debug_variables(thing)

/datum/admins/proc/open_player_window(window_type, ckey, review_id = null)
	if(!istext(ckey) || !GLOB.player_details[ckey]) // A number would find something too: windows send whatever they like.
		return
	var/datum/admin_window/player/window = get_admin_window(window_type, "player:[ckey]")
	window.ckey = ckey
	window.target = null
	window.inspected_body = null
	if(istype(window, /datum/admin_window/player/panel))
		var/datum/admin_window/player/panel/panel = window
		panel.review_id = review_id && check_rights_for(owner, R_LOG) ? panel.review_record(review_id)?.id : null
	if(istype(window, /datum/admin_window/player/logs))
		var/datum/admin_window/player/logs/log_window = window
		log_window.by_player = TRUE
	window.show()

/// Opens a window about whoever is in `body`, or about the body itself if nobody ever was.
/datum/admins/proc/open_mob_window(window_type, mob/body)
	if(QDELETED(body))
		return
	var/ckey = body.panel_account(check_rights_for(owner, R_LOG))
	var/datum/admin_window/player/window = get_admin_window(window_type, ckey ? "player:[ckey]" : "mob:[body.tag]")
	window.ckey = ckey
	window.target = WEAKREF(body)
	window.inspected_body = body.body_record
	if(istype(window, /datum/admin_window/player/panel))
		var/datum/admin_window/player/panel/panel = window
		panel.review_id = null
	window.show()

/**
 * Does what clicking the old admin link with these parameters did, with its own permission checks, questions and logging.
 * They ask questions, so this doesn't wait for them.
 */
/datum/admin_window/proc/run_link(list/href_list)
	INVOKE_ASYNC(src, PROC_REF(run_link_async), href_list)

/datum/admin_window/proc/run_link_async(list/href_list)
	var/client/admin = owner?.owner
	if(!admin || usr != admin.mob || ui_status(usr) != UI_INTERACTIVE || IsAdminAdvancedProcCall())
		return
	var/mob/old_mob = admin.mob
	var/list/open_windows = list()
	for(var/window_key in owner.admin_windows)
		var/datum/admin_window/window = owner.admin_windows[window_key]
		if(window.is_open)
			open_windows += window
	href_list["admin_token"] = owner.href_token
	owner.Topic(null, href_list)
	if(!admin || admin.holder != owner || !admin.mob || ui_status(admin.mob) != UI_INTERACTIVE)
		return
	// Ghosting to look at something closes everything the old body had open.
	if(admin.mob != old_mob)
		for(var/datum/admin_window/window AS in open_windows)
			window.show()
		return
	refresh()

/// A window about one player, or one mob that nobody ever played.
/datum/admin_window/player
	/// The player, if any. The window keeps working after they disconnect.
	var/ckey
	/// The mob that it acts on. Null to go by whatever the player is in.
	var/datum/weakref/target
	/// A weak target goes away during cryo. Keep the history record, never the mob.
	var/datum/body_record/inspected_body

/datum/admin_window/player/proc/get_details()
	RETURN_TYPE(/datum/player_details)
	return ckey && GLOB.player_details[ckey]

/// Once selected, stay on this body even if it disappears. Switching requires an explicit action.
/datum/admin_window/player/proc/get_target()
	RETURN_TYPE(/mob)
	if(target)
		return target.resolve()
	var/mob/current = get_details()?.get_mob()
	target = current && WEAKREF(current)
	return current

/// Seconds since `time`, or null if it never happened.
/proc/seconds_since(time)
	if(isnull(time))
		return null
	return round((world.time - time) / (1 SECONDS))
