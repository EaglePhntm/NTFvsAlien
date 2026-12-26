/// url of the webhook to use for public status updates.  Caution: Anyone with the webhook url can use it.  Do not put webhook urls on github or in other public places.
/datum/config_entry/string/discord_webhook_public
	protection = CONFIG_ENTRY_HIDDEN

/// url of the webhook to use for admin updates like ahelp relays.  Caution: Anyone with the webhook url can use it.  Do not put webhook urls on github or in other public places.
/datum/config_entry/string/discord_webhook_admin
	protection = CONFIG_ENTRY_HIDDEN

/// ID of the Discord role to ping when a ticket comes in with no staff on. Blank for no ping.
/datum/config_entry/string/discord_admin_ping_role

///whether to even try to use the public webhook
/datum/config_entry/flag/webhook_enabled_public

///whether to even try to use the admin webhook
/datum/config_entry/flag/webhook_enabled_admin

ADMIN_VERB(toggle_webhook_public, R_SERVER, "Toggle public webhook", "Toggle the webhook for public status updates.", ADMIN_CATEGORY_SERVER)

	CONFIG_SET(flag/webhook_enabled_public, !CONFIG_GET(flag/webhook_enabled_public))

	log_admin("[key_name(user)] has [CONFIG_GET(flag/webhook_enabled_public) ? "enabled" : "disabled"] the public webhook.")
	message_admins("[ADMIN_TPMONTY(user.mob)] has [CONFIG_GET(flag/webhook_enabled_public) ? "enabled" : "disabled"] the public webhook.")

ADMIN_VERB(toggle_webhook_admin, R_SERVER, "Toggle admin webhook", "Toggle the webhook for admin status updates.", ADMIN_CATEGORY_SERVER)

	CONFIG_SET(flag/webhook_enabled_admin, !CONFIG_GET(flag/webhook_enabled_admin))

	log_admin("[key_name(user)] has [CONFIG_GET(flag/webhook_enabled_admin) ? "enabled" : "disabled"] the admin webhook.")
	message_admins("[ADMIN_TPMONTY(user.mob)] has [CONFIG_GET(flag/webhook_enabled_admin) ? "enabled" : "disabled"] the admin webhook.")

/// Sends a message to the Discord admin channel: through the admin webhook if it's set up, or else the TGS bot.
/// Returns FALSE if neither is available. ping mentions DISCORD_ADMIN_PING_ROLE. Run any player text through sanitizediscord() first.
/proc/send_admin_discord_message(message, ping = FALSE)
	var/role = ping ? CONFIG_GET(string/discord_admin_ping_role) : null
	if(CONFIG_GET(flag/webhook_enabled_admin) && CONFIG_GET(string/discord_webhook_admin))
		send_webhook_message_admin(message, role)
		return TRUE
	if(world.TgsAvailable())
		ASYNC
			world.TgsTargetedChatBroadcast(new /datum/tgs_message_content("[message][role ? "\n<@&[role]>" : ""]"), TRUE)
		return TRUE
	return FALSE

/// Posts to the admin webhook without waiting for the reply. Only pingid's role can be mentioned, whatever the message says.
/proc/send_webhook_message_admin(message, pingid)
	set waitfor = FALSE
	if(!message || !CONFIG_GET(flag/webhook_enabled_admin))
		return
	var/webhook_url = CONFIG_GET(string/discord_webhook_admin)
	if(!webhook_url)
		log_world("Webhook request failed: Admin webhook enabled but url not set")
		return
	var/list/allowed_mentions = list("parse" = list())
	if(pingid)
		message = "[message]\n<@&[pingid]>"
		allowed_mentions["roles"] = list("[pingid]")
	var/datum/http_request/request = new()
	request.prepare(RUSTG_HTTP_METHOD_POST, webhook_url, json_encode(list("content" = message, "allowed_mentions" = allowed_mentions)), list("Content-Type" = "application/json"), timeout_seconds = 15)
	request.begin_async()
	UNTIL(request.is_complete())
	var/datum/http_response/response = request.into_response()
	if(!response.errored)
		return
	// Error statuses come back as "<url>: status code 404". Only log the number: the webhook url has to stay secret.
	var/regex/status = regex(@"status code (\d+)")
	log_world("Discord admin webhook failed: [status.Find(response.error) ? "HTTP status [status.group[1]]" : "no HTTP response"]")

/proc/send_webhook_message_public(message, pingid)
	if(!message)
		return FALSE
	var/webhook_url = CONFIG_GET(string/discord_webhook_public)
	if(!webhook_url)
		log_world("Webhook request failed: Public webhook enabled but url not set")
		return FALSE
	if(pingid)
		message = "[message]<@&[pingid]>"
	var/list/data = list("content" = message)
	var/list/response = world.Export(webhook_url, data, 0, null, "POST")
	if(!response)
		log_world("Discord webhook failed: No HTTP Response")
		return FALSE
	if(response["STATUS"] == "200" || response["STATUS"] == "204")
		return TRUE
	log_world("Discord webhook failed with HTTP status [response["STATUS"]]")
	return FALSE
