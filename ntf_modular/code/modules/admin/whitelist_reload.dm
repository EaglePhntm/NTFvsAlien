// Re-reads config/whitelist.txt, so names added to it take effect without restarting the server.
// Only matters with USEWHITELIST on in config.txt; players are checked as they connect.
ADMIN_VERB(reload_whitelist, R_ADMIN, "Reload Whitelist", "Re-reads config/whitelist.txt (the USEWHITELIST connection whitelist).", ADMIN_CATEGORY_SERVER)
	if(!check_rights(R_ADMIN))
		return
	if(!CONFIG_GET(flag/usewhitelist))
		to_chat(usr, span_warning("The whitelist is off: add USEWHITELIST to config/config.txt and restart the server to turn it on."))
		return
	load_whitelist()
	var/count = length(GLOB.whitelist)
	log_admin("[key_name(usr)] reloaded the whitelist ([count] ckeys).")
	message_admins("[key_name_admin(usr)] reloaded the whitelist ([count] ckeys).")
