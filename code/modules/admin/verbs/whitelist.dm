#define WHITELISTFILE "[global.config.directory]/whitelist.txt"

GLOBAL_LIST_EMPTY(whitelist)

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
		// Strip optional '#' comments if your config/whitelist.txt uses them
		var/comment_pos = findtext(line, "#")
		if(comment_pos)
			line = copytext(line, 1, comment_pos)

		var/cleaned = ckey(trim(line))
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

/proc/check_whitelist(target)
	if(!target)
		return FALSE

	var/targetkey
	if(ismob(target))
		var/mob/player = target
		targetkey = player.ckey
	if(isclient(target))
		var/client/player_client = target
		targetkey = player_client.ckey
	if(isobserver(target))
		var/mob/dead/observer/player_observer = target
		targetkey = player_observer.ckey
	if(!targetkey)
		return FALSE

	reload_whitelist()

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
