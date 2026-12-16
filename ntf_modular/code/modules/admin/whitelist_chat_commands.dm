// Discord (TGS chat) admin commands and extras for the USEWHITELIST connection whitelist:
//   whitelist <ckey>          adds them to config/whitelist.txt and the loaded list (works at once, survives a restart)
//   unwhitelist <ckey>        takes them off
//   checkwhitelist [ckey]     whether they can get past the whitelist and why (no argument: how many are listed)
//   whitelist_admins [on|off] whether admins must be on the whitelist too (no argument: show the setting)
//   kick <ckey> [reason]      disconnects a player
// Like the other admin chat commands, they only work from a TGS admin channel. With SECURE_CHAT_COMMANDS on in config.txt
// (and the database up), the sender's Discord account must also be linked to a game admin with R_ADMIN.
// Also: an admin getting past the whitelist is announced on every connection, not just their first of the round.

#define WHITELISTFILE "[global.config.directory]/whitelist.txt"

/// WHITELIST_ADMINS in config.txt: admins must be on the whitelist to connect, like everyone else. Off by default.
/datum/config_entry/flag/whitelist_admins
	default = FALSE

// Runs before the base IsBanned (in code/modules/admin/IsBanned.dm), which lets admins past the whitelist but only
// announces it the first time they connect in a round.
/world/IsBanned(key, address, computer_id, type, real_bans_only = FALSE)
	var/ckey = ckey(key)
	if(!ckey || real_bans_only || type == "world" || !address || !computer_id || !CONFIG_GET(flag/usewhitelist))
		return ..()

	// Same counting as the base proc, so we can tell when it will announce the bypass itself.
	var/static/list/seen = list()
	var/first_time = !seen[ckey]++

	if(GLOB.directory[ckey]) // Already connected: the base proc doesn't check the whitelist for them.
		return ..()
	if(check_whitelist(ckey) || !(GLOB.admin_datums[ckey] || GLOB.deadmins[ckey]))
		return ..()

	// An admin who isn't on the whitelist.
	if(CONFIG_GET(flag/whitelist_admins))
		var/refused = "The admin [key] was refused: not on the whitelist, and admins have to be (WHITELIST_ADMINS is on)."
		log_access("Failed Login: [key] - Admin not on whitelist (WHITELIST_ADMINS)")
		log_admin(refused)
		message_admins(span_adminnotice(refused))
		send2adminchat("Whitelist", refused)
		return list("reason" = "whitelist", "desc" = "\nReason: You are not on the white list for this server. Admins have to be on it too right now.")

	var/bypass = "The admin [key] has been allowed to bypass the whitelist"
	send2adminchat("Whitelist", bypass)
	if(!first_time) // The base proc announces (and logs) the first one; it logs every one.
		message_admins(span_adminnotice(bypass))
		addclientmessage(ckey, span_adminnotice("You have been allowed to bypass the whitelist"))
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
		if(GLOB.whitelist)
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
		if(!findtextEx(line, "#", 1, 2) && ckey(line) == target_ckey)
			continue
		kept += line

	// Write to a temporary file first, so a failed write can't lose the whole list.
	var/temp_file = "[WHITELISTFILE].tmp"
	fdel(temp_file)
	if(!text2file(jointext(kept, "\n"), temp_file) || !fcopy(temp_file, WHITELISTFILE))
		fdel(temp_file)
		return new /datum/tgs_message_content("Error: couldn't write to the whitelist file. Nothing was changed.")
	fdel(temp_file)

	if(GLOB.whitelist)
		GLOB.whitelist -= target_ckey
		if(!length(GLOB.whitelist))
			GLOB.whitelist = null // What load_whitelist() leaves for an empty list.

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
		var/count = 0
		for(var/line in file2list(WHITELISTFILE))
			if(line && !findtextEx(line, "#", 1, 2) && ckey(line))
				count++
		return new /datum/tgs_message_content("[count] ckey(s) on the whitelist.[whitelist_off_note()]\nUsage: checkwhitelist <ckey>")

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


/// Whether config/whitelist.txt lists this ckey. Reads the file rather than GLOB.whitelist, which is only loaded when USEWHITELIST is on.
/proc/whitelist_file_has(target_ckey)
	for(var/line in file2list(WHITELISTFILE))
		if(!line || findtextEx(line, "#", 1, 2))
			continue
		if(ckey(line) == target_ckey)
			return TRUE
	return FALSE

/// A warning to add to a reply when the whitelist file is being edited but isn't in use.
/proc/whitelist_off_note()
	if(CONFIG_GET(flag/usewhitelist))
		return ""
	return "\nNote: USEWHITELIST is off in config.txt, so the whitelist isn't being enforced."

#undef WHITELISTFILE
