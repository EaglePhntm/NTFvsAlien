// Discord (TGS chat) commands for the USEWHITELIST connection whitelist: "whitelist <ckey>" and "unwhitelist <ckey>".
// They edit config/whitelist.txt and the loaded list together, so a change takes effect straight away and survives a restart.
// Like the other admin chat commands, they only work from a TGS admin channel. With SECURE_CHAT_COMMANDS on in config.txt
// (and the database up), the sender's Discord account must also be linked to a game admin with R_ADMIN.

#define WHITELISTFILE "[global.config.directory]/whitelist.txt"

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
