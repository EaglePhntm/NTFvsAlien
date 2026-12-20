#define WHITELISTFILE "[global.config.directory]/whitelist.txt"

GLOBAL_LIST_EMPTY(whitelist)

/// Returns the ckey on one line of whitelist.txt, or null for blank and comment-only lines.
/proc/whitelist_ckey_from_line(line)
	if(!line)
		return null
	var/comment_pos = findtext(line, "#")
	if(comment_pos)
		line = copytext(line, 1, comment_pos)
	return ckey(trim(line))

// Loads/refreshes the in-memory cache from the local file on disk
/proc/reload_whitelist(file_path = WHITELISTFILE)
	var/list/entries = list()

	if(!fexists(file_path))
		GLOB.whitelist = entries
		return GLOB.whitelist

	var/raw_text = file2text(file_path)
	if(!raw_text)
		GLOB.whitelist = entries
		return GLOB.whitelist

	var/list/lines = splittext(raw_text, "\n")
	for(var/line in lines)
		var/cleaned = whitelist_ckey_from_line(line)
		if(cleaned && !(cleaned in entries))
			entries += cleaned

	GLOB.whitelist = entries
	return GLOB.whitelist

// Persists the in-memory whitelist cache back to the local file
/proc/save_whitelist(file_path = WHITELISTFILE)
	if(fexists(file_path))
		fdel(file_path)

	var/out = file(file_path)
	for(var/entry in GLOB.whitelist)
		out << "[entry]\n"

// Accepts a ckey string as well as a mob or client; IsBanned needs this before a client exists.
/proc/check_whitelist(target)
	if(!target)
		return FALSE

	var/targetkey
	if(istext(target))
		targetkey = ckey(target)
	else if(isclient(target))
		var/client/player_client = target
		targetkey = player_client.ckey
	else if(ismob(target))
		var/mob/player = target
		targetkey = player.ckey
	if(!targetkey)
		return FALSE

	return (targetkey in GLOB.whitelist)

/client/verb/whitelist_add(target_input as text)
	set category = "Admin"
	set name = "Add to Whitelist"
	set desc = "Adds a ckey to the local whitelist file and refreshes the active whitelist immediately."

	if(!src || !(check_rights(R_ADMIN)))
		to_chat(src, span_warning("You do not have permission to use this verb."))
		return

	var/target_ckey = ckey(target_input)
	if(!target_ckey)
		to_chat(src, span_warning("Invalid ckey."))
		return

	if(target_ckey in GLOB.whitelist)
		to_chat(src, span_notice("'[target_ckey]' is already whitelisted."))
		return

	GLOB.whitelist += target_ckey
	save_whitelist()
	reload_whitelist()

	log_admin("[key_name(src)] added '[target_ckey]' to [WHITELISTFILE].")
	message_admins("[key_name_admin(src)] added <b>[target_ckey]</b> to the whitelist.")
	to_chat(src, span_boldnotice("Added '[target_ckey]' and refreshed whitelist"))

/client/verb/whitelist_remove(target_input as text)
	set category = "Admin"
	set name = "Remove from Whitelist"
	set desc = "Removes a ckey from the local whitelist file and refreshes the active whitelist immediately."

	if(!src || !(check_rights(R_ADMIN)))
		to_chat(src, span_warning("You do not have permission to use this verb."))
		return

	var/target_ckey = ckey(target_input)
	if(!target_ckey)
		to_chat(src, span_warning("Invalid ckey."))
		return

	reload_whitelist()

	if(!(target_ckey in GLOB.whitelist))
		to_chat(src, span_warning("'[target_ckey]' is not on the whitelist."))
		return

	GLOB.whitelist -= target_ckey
	save_whitelist()
	reload_whitelist()

	log_admin("[key_name(src)] removed '[target_ckey]' from [WHITELISTFILE].")
	message_admins("[key_name_admin(src)] removed <b>[target_ckey]</b> from the whitelist.")
	to_chat(src, span_boldnotice("Removed '[target_ckey]' and refreshed whitelist."))

// Keeps GLOB.whitelisted_clients accurate. It's the server's player count: TGS's player count for the Discord bot,
// the world "status" and "ping" topics, and gameplay population scaling all use its length.
// It could only grow:
// - A client added twice (e.g. "Add Amia Bypass" on someone already whitelisted) was only removed once on logout.
// - A player who disconnected while /client/New was still running (it waits on database queries) was removed by
//   Destroy before New had added them, so New then added them after they'd gone, leaving a dead entry.
// So the count reported more players than there were, and climbed during the round.

/// Removes dead and duplicate entries from GLOB.whitelisted_clients, keeping each live client's reason.
/proc/prune_whitelisted_clients()
	var/list/cleaned = list()
	for(var/client/C in GLOB.whitelisted_clients)
		if(QDELETED(C) || !(C in GLOB.clients) || (C in cleaned))
			continue
		cleaned[C] = GLOB.whitelisted_clients[C]
	if(length(cleaned) == length(GLOB.whitelisted_clients))
		return
	// Change the list in place: other code may be holding a reference to it.
	GLOB.whitelisted_clients.Cut()
	for(var/client/C as anything in cleaned)
		GLOB.whitelisted_clients[C] = cleaned[C]

/client/New(TopicData)
	. = ..()
	// Done connecting, or disconnected partway (then src is null): drop anything stale either way.
	prune_whitelisted_clients()

/client/Destroy()
	. = ..()
	GLOB.whitelisted_clients -= src // Again, in case they were in it twice.
	prune_whitelisted_clients()

// Discord (TGS chat) admin commands and extras for the USEWHITELIST connection whitelist:
//   whitelist <ckey>          adds them to config/whitelist.txt and the loaded list (works at once, survives a restart)

//   unwhitelist <ckey>        takes them off
//   checkwhitelist [ckey]     whether they can get past the whitelist and why (no argument: how many are listed)
//   listwhitelist             lists every ckey on the whitelist
//   whitelist_admins [on|off] whether admins must be on the whitelist too (no argument: show the setting)
//   kick <ckey> [reason]      disconnects a player
//   addadmin <ckey> <rank>    makes them an admin (in config/admins.txt) and whitelists them; no arguments lists the ranks
//   removeadmin <ckey>        takes them out of config/admins.txt
// Like the other admin chat commands, they only work from a TGS admin channel. With SECURE_CHAT_COMMANDS on in config.txt
// (and the database up), the sender's Discord account must also be linked to a game admin with R_ADMIN.
// Also: an admin getting past the whitelist is announced on every connection, not just their first of the round.

/// WHITELIST_ADMINS in config.txt: admins must be on the whitelist to connect, like everyone else. Off by default.
/datum/config_entry/flag/whitelist_admins
	default = FALSE

// The base IsBanned's whitelist block is commented out (code/modules/admin/IsBanned.dm), so this override performs
// the whole USEWHITELIST check itself. Admins who bypass it are logged and announced on every connection.
/world/IsBanned(key, address, computer_id, type, real_bans_only = FALSE)
	var/ckey = ckey(key)
	if(!ckey || real_bans_only || type == "world" || !address || !computer_id || !CONFIG_GET(flag/usewhitelist))
		return ..()

	if(GLOB.directory[ckey]) // Already connected: the base proc doesn't check the whitelist for them.
		return ..()
	if(check_whitelist(ckey))
		return ..()

	var/admin = GLOB.admin_datums[ckey] || GLOB.deadmins[ckey]
	if(!admin)
		log_access("Failed Login: [key] - Not on whitelist")
		return list("reason" = "whitelist", "desc" = "\nReason: You are not on the white list for this server")

	// An admin who isn't on the whitelist.
	if(CONFIG_GET(flag/whitelist_admins))
		var/refused = "The admin [key] was refused: not on the whitelist, and admins have to be (WHITELIST_ADMINS is on)."
		log_access("Failed Login: [key] - Admin not on whitelist (WHITELIST_ADMINS)")
		log_admin(refused)
		message_admins(span_adminnotice(refused))
		send2adminchat("Whitelist", refused)
		return list("reason" = "whitelist", "desc" = "\nReason: You are not on the white list for this server. Admins have to be on it too right now.")

	var/bypass = "The admin [key] has been allowed to bypass the whitelist"
	log_admin(bypass)
	message_admins(span_adminnotice(bypass))
	addclientmessage(ckey, span_adminnotice("You have been allowed to bypass the whitelist"))
	send2adminchat("Whitelist", bypass)
	return ..()

/datum/tgs_chat_command/validated/whitelist
	name = "whitelist"
	help_text = "Adds a ckey to the server whitelist. Usage: whitelist <ckey>"
	required_rights = R_ADMIN

/datum/tgs_chat_command/validated/whitelist/Validated_Run(datum/tgs_chat_user/sender, params)
	var/target_ckey = ckey(params)
	if(!target_ckey)
		return new /datum/tgs_message_content("Usage: whitelist <ckey>")

	if(whitelist_file_has(target_ckey))
		if(!GLOB.whitelist)
			GLOB.whitelist = list()
		GLOB.whitelist |= target_ckey
		return new /datum/tgs_message_content("`[target_ckey]` is already whitelisted.")

	// Make sure the new entry starts on a line of its own (the file may not end with a newline).
	var/existing = file2text(WHITELISTFILE)
	var/prefix = (length(existing) && copytext(existing, -1) != "\n") ? "\n" : ""
	if(!text2file("[prefix][target_ckey]", WHITELISTFILE))
		return new /datum/tgs_message_content("Error: couldn't write to the whitelist file.")

	if(!GLOB.whitelist)
		GLOB.whitelist = list()
	GLOB.whitelist |= target_ckey

	log_admin("[sender.friendly_name] added [target_ckey] to the whitelist via chat command.")
	message_admins("[sender.friendly_name] added [target_ckey] to the whitelist via chat command.")
	return new /datum/tgs_message_content("Added `[target_ckey]` to the whitelist.[whitelist_off_note()]")


/datum/tgs_chat_command/validated/unwhitelist
	name = "unwhitelist"
	help_text = "Removes a ckey from the server whitelist. Usage: unwhitelist <ckey>"
	required_rights = R_ADMIN

/datum/tgs_chat_command/validated/unwhitelist/Validated_Run(datum/tgs_chat_user/sender, params)
	var/target_ckey = ckey(params)
	if(!target_ckey)
		return new /datum/tgs_message_content("Usage: unwhitelist <ckey>")

	if(!whitelist_file_has(target_ckey))
		if(GLOB.whitelist)
			GLOB.whitelist -= target_ckey
		return new /datum/tgs_message_content("`[target_ckey]` isn't on the whitelist.")

	// Keep every other line (comments and blank lines included) exactly as it was.
	var/list/kept = list()
	for(var/line in splittext(file2text(WHITELISTFILE), "\n"))
		if(whitelist_ckey_from_line(line) != target_ckey)
			kept += line

	// Write to a temporary file first, so a failed write can't lose the whole list.
	// Use rust-g to write the exact contents: text2file() always appends a newline, which would add a blank line every time.
	var/temp_file = "[WHITELISTFILE].tmp"
	var/contents = jointext(kept, "\n")
	fdel(temp_file)
	rustg_file_write(contents, temp_file)
	if(!fexists(temp_file) || length(file2text(temp_file)) != length(contents) || !fcopy(temp_file, WHITELISTFILE))
		fdel(temp_file)
		return new /datum/tgs_message_content("Error: couldn't write to the whitelist file. Nothing was changed.")
	fdel(temp_file)

	if(GLOB.whitelist)
		GLOB.whitelist -= target_ckey
		if(!length(GLOB.whitelist))
			GLOB.whitelist = list()

	log_admin("[sender.friendly_name] removed [target_ckey] from the whitelist via chat command.")
	message_admins("[sender.friendly_name] removed [target_ckey] from the whitelist via chat command.")
	return new /datum/tgs_message_content("Removed `[target_ckey]` from the whitelist. If they're connected right now they stay on until they leave.[whitelist_off_note()]")


/datum/tgs_chat_command/validated/checkwhitelist
	name = "checkwhitelist"
	help_text = "Shows whether a ckey can get past the whitelist, and why. Usage: checkwhitelist <ckey>"
	required_rights = R_ADMIN

/datum/tgs_chat_command/validated/checkwhitelist/Validated_Run(datum/tgs_chat_user/sender, params)
	var/target_ckey = ckey(params)
	if(!target_ckey)
		var/list/counted = list()
		for(var/line in file2list(WHITELISTFILE))
			var/entry = whitelist_ckey_from_line(line)
			if(entry)
				counted |= entry
		return new /datum/tgs_message_content("[length(counted)] ckey(s) on the whitelist.[whitelist_off_note()]\nUsage: checkwhitelist <ckey>")

	var/listed = whitelist_file_has(target_ckey)
	var/admin = GLOB.admin_datums[target_ckey] || GLOB.deadmins[target_ckey]
	var/list/reply = list()
	reply += "`[target_ckey]` is [listed ? "**on** the whitelist" : "**not** on the whitelist"][admin ? ", and is an admin" : ""]."

	var/verdict
	if(!CONFIG_GET(flag/usewhitelist))
		verdict = "can connect (the whitelist is off)"
	else if(check_whitelist(target_ckey))
		verdict = "can connect"
	else if(admin && !CONFIG_GET(flag/whitelist_admins))
		verdict = "can connect (admins bypass the whitelist)"
	else if(admin)
		verdict = "will be refused (admins have to be whitelisted: WHITELIST_ADMINS is on)"
	else
		verdict = "will be refused"
	reply += "They [verdict]."
	if(GLOB.directory[target_ckey])
		reply += "They're connected right now."
	if(listed && CONFIG_GET(flag/usewhitelist) && !check_whitelist(target_ckey))
		reply += "Their line in whitelist.txt hasn't been loaded yet: use Reload Whitelist in game, or `whitelist [target_ckey]`."
	return new /datum/tgs_message_content(jointext(reply, "\n"))


/datum/tgs_chat_command/validated/listwhitelist
	name = "listwhitelist"
	help_text = "Lists every ckey on the whitelist."
	required_rights = R_ADMIN

/datum/tgs_chat_command/validated/listwhitelist/Validated_Run(datum/tgs_chat_user/sender, params)
	var/list/listed = list()
	for(var/line in file2list(WHITELISTFILE))
		var/entry = whitelist_ckey_from_line(line)
		if(entry)
			listed |= entry
	if(!length(listed))
		return new /datum/tgs_message_content("The whitelist is empty ([WHITELISTFILE]).[whitelist_off_note()]")

	sortTim(listed, GLOBAL_PROC_REF(cmp_text_asc))
	// Discord messages are capped at 2000 characters.
	var/list/shown = list()
	var/used = 0
	for(var/entry in listed)
		if(used + length(entry) + 2 > 1700)
			break
		shown += entry
		used += length(entry) + 2
	var/more = length(listed) - length(shown)
	return new /datum/tgs_message_content("[length(listed)] ckey(s) on the whitelist ([WHITELISTFILE]):\n[jointext(shown, ", ")][more ? "\n...and [more] more." : ""][whitelist_off_note()]")


/datum/tgs_chat_command/validated/whitelist_admins
	name = "whitelist_admins"
	help_text = "Whether admins must be on the whitelist to connect. Usage: whitelist_admins \[on|off] (no argument shows the setting)"
	required_rights = R_ADMIN

/datum/tgs_chat_command/validated/whitelist_admins/Validated_Run(datum/tgs_chat_user/sender, params)
	var/choice = lowertext(trim(params))
	if(choice && choice != "on" && choice != "off")
		return new /datum/tgs_message_content("Usage: whitelist_admins \[on|off]")

	if(choice)
		CONFIG_SET(flag/whitelist_admins, choice == "on")
		var/changed = "[sender.friendly_name] turned [choice] whitelist enforcement for admins via chat command."
		log_admin(changed)
		message_admins(changed)

	var/list/reply = list("Admins have to be on the whitelist: **[CONFIG_GET(flag/whitelist_admins) ? "on" : "off"]**.")
	if(choice)
		reply += "This lasts until the server restarts. To make it stick, [choice == "on" ? "add a line `WHITELIST_ADMINS`" : "comment out `WHITELIST_ADMINS`"] in config.txt."
	if(!CONFIG_GET(flag/usewhitelist))
		reply += "USEWHITELIST is off in config.txt, so nobody is being checked at the moment."
	else if(CONFIG_GET(flag/whitelist_admins))
		var/list/locked_out = list()
		for(var/admin_ckey in GLOB.admin_datums | GLOB.deadmins)
			if(!check_whitelist(admin_ckey))
				locked_out += admin_ckey
		if(length(locked_out))
			reply += "These admins aren't on the whitelist and will be refused: [jointext(locked_out, ", ")]"
	return new /datum/tgs_message_content(jointext(reply, "\n"))


/datum/tgs_chat_command/validated/kick
	name = "kick"
	help_text = "Disconnects a player. Usage: kick <ckey> \[reason]"
	required_rights = R_ADMIN

/datum/tgs_chat_command/validated/kick/Validated_Run(datum/tgs_chat_user/sender, params)
	var/list/words = splittext(trim(params), " ")
	var/target_ckey = length(words) ? ckey(words[1]) : null
	if(!target_ckey)
		return new /datum/tgs_message_content("Usage: kick <ckey> \[reason]")
	var/reason = length(words) > 1 ? trim(jointext(words, " ", 2)) : ""

	var/client/target = GLOB.directory[target_ckey]
	if(!target)
		return new /datum/tgs_message_content("`[target_ckey]` isn't connected.")

	var/target_name = key_name(target)
	to_chat_immediate(target, span_danger("You have been kicked from the server by an admin.[reason ? " Reason: [reason]" : ""]"))
	qdel(target)

	var/kicked = "[sender.friendly_name] kicked [target_name] via chat command.[reason ? " Reason: [reason]" : ""]"
	log_admin(kicked)
	message_admins(kicked)
	return new /datum/tgs_message_content("Kicked `[target_ckey]`. They can reconnect unless they're banned or not on the whitelist.")


// Admins from Discord. They edit config/admins.txt (the file load_admins() always reads, as "ckey = Rank" lines) and reload
// admins. Admins only in the database are left alone. These need R_PERMISSIONS when SECURE_CHAT_COMMANDS is on; with it off,
// anyone who can post in the TGS admin channel can use them.
#define ADMINSFILE "config/admins.txt"

/datum/tgs_chat_command/validated/addadmin
	name = "addadmin"
	help_text = "Makes a ckey an admin with the given rank, and whitelists them. Usage: addadmin <ckey> <rank> (no arguments lists the ranks)"
	required_rights = R_PERMISSIONS

/datum/tgs_chat_command/validated/addadmin/Validated_Run(datum/tgs_chat_user/sender, params)
	var/list/rank_names = list()
	for(var/datum/admin_rank/rank as anything in GLOB.admin_ranks)
		rank_names += rank.name
	var/list/words = splittext(trim(params), " ")
	var/target_ckey = length(words) ? ckey(words[1]) : null
	var/rank_wanted = length(words) > 1 ? trim(jointext(words, " ", 2)) : ""
	if(!target_ckey || !rank_wanted)
		return new /datum/tgs_message_content("Usage: addadmin <ckey> <rank>\nRanks: [jointext(rank_names, ", ")]")

	var/rank_name
	for(var/name in rank_names)
		if(lowertext(name) == lowertext(rank_wanted))
			rank_name = name
			break
	if(!rank_name)
		return new /datum/tgs_message_content("There's no rank called `[rank_wanted]`. Ranks: [jointext(rank_names, ", ")]")

	// Replace any line they already have, so there's only ever one.
	var/list/lines = admins_file_lines_without(target_ckey)
	lines += "[target_ckey] = [rank_name]"
	if(!rewrite_text_file(ADMINSFILE, lines))
		return new /datum/tgs_message_content("Error: couldn't write to [ADMINSFILE]. Nothing was changed.")

	var/whitelisted = whitelist_add_ckey(target_ckey)
	reload_admins_async()

	var/added = "[sender.friendly_name] made [target_ckey] an admin ([rank_name]) via chat command."
	log_admin(added)
	message_admins(added)
	return new /datum/tgs_message_content("`[target_ckey]` is now an admin: [rank_name].[whitelisted ? " Also added them to the whitelist." : ""] If they're connected, they have it now.")


/datum/tgs_chat_command/validated/removeadmin
	name = "removeadmin"
	help_text = "Takes admin away from a ckey (removes them from admins.txt). Usage: removeadmin <ckey>"
	required_rights = R_PERMISSIONS

/datum/tgs_chat_command/validated/removeadmin/Validated_Run(datum/tgs_chat_user/sender, params)
	var/target_ckey = ckey(params)
	if(!target_ckey)
		return new /datum/tgs_message_content("Usage: removeadmin <ckey>")

	var/list/all_lines = splittext(file2text(ADMINSFILE), "\n")
	var/found = FALSE
	var/regex/admin_line = new(@"^(?!#)(.+?)\s+=\s+(.+)")
	for(var/line in all_lines)
		if(admin_line.Find(line) && ckey(admin_line.group[1]) == target_ckey)
			found = TRUE
			break
	if(!found)
		var/in_db = (GLOB.admin_datums[target_ckey] || GLOB.deadmins[target_ckey]) ? " They're an admin, so they must come from the database: remove them with the Permissions Panel in game." : ""
		return new /datum/tgs_message_content("`[target_ckey]` isn't in [ADMINSFILE].[in_db]")
	var/list/lines = admins_file_lines_without(target_ckey)
	if(!rewrite_text_file(ADMINSFILE, lines))
		return new /datum/tgs_message_content("Error: couldn't write to [ADMINSFILE]. Nothing was changed.")

	reload_admins_async()

	var/removed = "[sender.friendly_name] removed [target_ckey] from admins.txt via chat command."
	log_admin(removed)
	message_admins(removed)
	return new /datum/tgs_message_content("Removed `[target_ckey]` from [ADMINSFILE]. They're still on the whitelist (use `unwhitelist` for that), and if they're also an admin in the database they stay one until removed with the Permissions Panel.")

/// The lines of admins.txt, minus any "ckey = Rank" line for this ckey. Comments and everything else are kept as they are.
/proc/admins_file_lines_without(target_ckey)
	var/list/kept = list()
	var/regex/admin_line = new(@"^(?!#)(.+?)\s+=\s+(.+)")
	for(var/line in splittext(file2text(ADMINSFILE), "\n"))
		if(admin_line.Find(line) && ckey(admin_line.group[1]) == target_ckey)
			continue
		kept += line
	// Drop trailing blank lines, so repeated edits don't pile them up.
	while(length(kept) && !trim(kept[length(kept)]))
		kept.len--
	return kept

/proc/reload_admins_async()
	set waitfor = FALSE
	load_admins()

/// Adds a ckey to whitelist.txt and the loaded list. Returns TRUE if it was added, FALSE if it was already there or the write failed.
/proc/whitelist_add_ckey(target_ckey)
	if(whitelist_file_has(target_ckey))
		if(!GLOB.whitelist)
			GLOB.whitelist = list()
		GLOB.whitelist |= target_ckey
		return FALSE
	var/existing = file2text(WHITELISTFILE)
	var/prefix = (length(existing) && copytext(existing, -1) != "\n") ? "\n" : ""
	if(!text2file("[prefix][target_ckey]", WHITELISTFILE))
		return FALSE
	if(!GLOB.whitelist)
		GLOB.whitelist = list()
	GLOB.whitelist |= target_ckey
	return TRUE

/// Replaces a text file's contents with these lines. Writes a temporary file first, so a failed write can't lose the file.
/proc/rewrite_text_file(path, list/lines)
	var/temp_file = "[path].tmp"
	fdel(temp_file)
	if(!text2file(jointext(lines, "\n"), temp_file) || !fcopy(temp_file, path))
		fdel(temp_file)
		return FALSE
	fdel(temp_file)
	return TRUE

/// Whether config/whitelist.txt lists this ckey. Reads the file rather than GLOB.whitelist, which is only loaded when USEWHITELIST is on.
/proc/whitelist_file_has(target_ckey)
	for(var/line in file2list(WHITELISTFILE))
		if(whitelist_ckey_from_line(line) == target_ckey)
			return TRUE
	return FALSE

/// A warning to add to a reply when the whitelist file is being edited but isn't in use.
/proc/whitelist_off_note()
	if(CONFIG_GET(flag/usewhitelist))
		return ""
	return "\nNote: USEWHITELIST is off in config.txt, so the whitelist isn't being enforced."

#undef WHITELISTFILE
#undef ADMINSFILE
