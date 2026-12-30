/// Account-only bans issued on this server. Keep enforcing them after SQL recovers.
/// Two alternating snapshots keep the last good file intact through an interrupted write.
GLOBAL_DATUM_INIT(local_admin_bans, /datum/local_admin_bans, new)
GLOBAL_PROTECT(local_admin_bans)

/datum/local_admin_bans
	var/list/records
	var/revision = 0
	var/load_failed = FALSE

GENERAL_PROTECT_DATUM(/datum/local_admin_bans)

/datum/local_admin_bans/proc/path(slot)
	return "data/admin_bans_[slot].json"

/datum/local_admin_bans/proc/read_records()
	if(!isnull(records) || load_failed)
		return !isnull(records)
	var/found = FALSE
	for(var/slot in 0 to 1)
		var/filename = path(slot)
		if(!fexists(filename))
			continue
		found = TRUE
		var/list/snapshot
		try
			snapshot = json_decode(file2text(filename))
		catch
			log_admin("Could not decode local bans in [filename].")
			continue
		if(!islist(snapshot) || !isnum(snapshot["revision"]) || snapshot["revision"] <= revision || !islist(snapshot["records"]))
			continue
		var/list/candidates = snapshot["records"]
		var/valid = TRUE
		for(var/account in candidates)
			var/list/item = candidates[account]
			if(!istext(account) || ckey(account) != account || !islist(item) || !isnum(item["until"]) || !istext(item["reason"]) || !istext(item["by"]))
				valid = FALSE
				break
		if(valid)
			records = candidates
			revision = snapshot["revision"]
	if(isnull(records) && found)
		load_failed = TRUE
		log_admin("Local bans could not be loaded. Check data/admin_bans_*.json before restarting.")
		message_admins("Local ban files unreadable. Local enforcement unavailable.")
		return FALSE
	if(isnull(records))
		records = list()
	return TRUE

/datum/local_admin_bans/proc/active(account)
	if(!read_records())
		return
	var/list/item = records[account]
	if(item && (!item["until"] || item["until"] > world.realtime))
		return item

/// Never disconnect a player unless the new snapshot has been read back successfully.
/datum/local_admin_bans/proc/store(account, list/item)
	if(IsAdminAdvancedProcCall() || !read_records() || !istext(account) || !length(account) || account != ckey(account))
		return FALSE
	var/list/updated = list()
	for(var/other in records)
		if(other != account && active(other))
			updated[other] = records[other]
	if(item)
		updated[account] = item
	var/next_revision = revision + 1
	var/filename = path(next_revision % 2)
	var/encoded = json_encode(list("revision" = next_revision, "records" = updated))
	rustg_file_write(encoded, filename)
	if(!fexists(filename) || file2text(filename) != encoded)
		log_admin("Could not verify the local ban file [filename].")
		return FALSE
	records = updated
	revision = next_revision
	return TRUE

/datum/admins
	/// Session scoped. Never accept a skip-confirmation flag from a link or TGUI payload.
	var/ban_mode_until = 0

/datum/admins/proc/confirm_discipline(question)
	if(!is_active_viewer(usr) || !check_rights(R_BAN) || IsAdminAdvancedProcCall())
		return FALSE
	var/client/admin = owner
	if(ban_mode_until <= world.time && tgui_alert(usr, question, "Confirm moderation", list("Yes", "No")) != "Yes")
		return FALSE
	return owner == admin && is_active_viewer(usr) && check_rights(R_BAN)

/datum/admins/proc/local_ban(account)
	if(!is_active_viewer(usr) || !check_rights(R_BAN) || IsAdminAdvancedProcCall() || !istext(account) || !length(account) || account != ckey(account))
		return
	if(account == owner.ckey || GLOB.admin_datums[account] || GLOB.deadmins[account])
		to_chat(usr, span_warning("Local bans cannot target yourself or another admin."))
		return
	var/client/admin = owner
	var/datum/local_admin_bans/bans = GLOB.local_admin_bans
	if(!bans.read_records())
		to_chat(usr, span_danger("Cannot read local bans. No changes made."))
		return
	if(bans.active(account))
		to_chat(usr, span_warning("[account] already has a local ban. Use Local Bans to review it."))
		return
	var/list/durations = list("1 hour" = 1 HOURS, "6 hours" = 6 HOURS, "1 day" = 1 DAYS, "3 days" = 3 DAYS, "7 days" = 7 DAYS, "30 days" = 30 DAYS, "Permanent" = 0)
	var/list/choices = list()
	for(var/label in durations)
		choices += label
	var/choice = tgui_input_list(usr, "Ban [account] on this server by account only. Choose a duration.", "Local server ban", choices)
	if(!istext(choice) || !(choice in durations) || admin != owner || !is_active_viewer(usr) || !check_rights(R_BAN))
		return
	var/reason = trim(tgui_input_text(usr, "Reason shown to [account] for this [choice] ban", "Local server ban", max_length = 400) || "")
	if(!length(reason) || admin != owner || !confirm_discipline("Are you sure you want to ban [account] locally? [choice]. Reason: [reason]"))
		return
	var/client/player = GLOB.directory[account]
	if(admin != owner || GLOB.admin_datums[account] || GLOB.deadmins[account] || (player && !check_if_greater_rights_than(player)) || bans.active(account))
		to_chat(usr, span_warning("Local ban cancelled. The account or ban changed."))
		return
	var/until = durations[choice] ? world.realtime + durations[choice] : 0
	var/list/item = list("by" = admin.ckey, "reason" = reason, "until" = until)
	if(!bans.store(account, item))
		to_chat(usr, span_danger("Could not save the local ban. No one was kicked."))
		return
	var/notice = "[admin.ckey] locally banned [account] ([choice]). Reason: [html_encode(reason)]"
	log_admin_private(notice)
	message_admins(notice)
	if(player && player.ckey == account)
		to_chat_immediate(player, span_danger("Server ban ([choice]). Reason: [html_encode(reason)]"))
		qdel(player)

/datum/admins/proc/manage_local_bans()
	if(!is_active_viewer(usr) || !check_rights(R_BAN) || IsAdminAdvancedProcCall())
		return
	var/client/admin = owner
	var/datum/local_admin_bans/bans = GLOB.local_admin_bans
	if(!bans.read_records())
		to_chat(usr, span_danger("Local bans are unreadable. Check the server log."))
		return
	var/list/options = list()
	var/list/keys = list()
	for(var/account in bans.records)
		var/list/item = bans.active(account)
		if(item)
			options[account] = item
			keys += account
	if(!length(options))
		to_chat(usr, span_notice("No active local server bans."))
		return
	var/selected = tgui_input_list(usr, "Select an account to inspect a local ban.", "Local Bans", keys)
	if(!istext(selected) || !options[selected] || owner != admin || !is_active_viewer(usr) || !check_rights(R_BAN))
		return
	var/list/entry = options[selected]
	var/expiry = entry["until"] ? time2text(entry["until"], "YYYY-MM-DD hh:mm") : "Permanent"
	if(tgui_alert(usr, "[selected] banned by [entry["by"]]. Expiry: [expiry]. Reason: [entry["reason"]]", "Local ban", list("Keep", "Unban")) != "Unban")
		return
	if(owner != admin || !is_active_viewer(usr) || !check_rights(R_BAN) || bans.active(selected) != entry)
		return
	if(!bans.store(selected, null))
		to_chat(usr, span_danger("Unable to save the unban."))
		return
	log_admin_private("[admin.ckey] removed the local ban on [selected].")
	message_admins("[admin.ckey] removed the local ban on [selected].")

ADMIN_VERB(local_bans, R_BAN, "Local Bans", "Review or remove server bans stored on this host.", ADMIN_CATEGORY_MAIN)
	user.holder.manage_local_bans()
