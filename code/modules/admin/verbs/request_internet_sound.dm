/mob/verb/request_internet_sound()
	set category = "OOC"
	set name = "Request Music (Internet)"

	if (!CONFIG_GET(flag/request_internet_sound))
		to_chat(usr, span_danger("This server has disabled internet music requests."), confidential = TRUE)
		return

	var/client/requester = client
	var/request_url = tgui_input_text(usr, "Please Input a URL", "Only certain sites are allowed, such as SoundCloud, and Bandcamp.", "", encode = FALSE)
	if(!request_url)
		return

	if(!allowed_sound_request(request_url))
		to_chat(usr, span_danger("Invalid URL. Please use a URL from one of the following sites: [replacetext(CONFIG_GET(string/request_internet_allowed), "\\", "")]"), confidential = TRUE)
		return

	var/credit = tgui_alert(usr, "Credit yourself for requesting this song? (will show up as [usr.ckey])", "Credit Yourself?", list("No", "Yes", "Cancel"))

	if(!requester || client != requester || usr != src || !(credit in list("Yes", "No")) || !allowed_sound_request(request_url))
		return
	else if (credit == "Yes")
		credit = "[usr.ckey] requested this track."
	else
		credit = "Someone requested this track."

	log_internet_request("[src.key]/([src.name]): [request_url]")
	if(client.prefs.muted & MUTE_INTERNET_REQUEST)
		to_chat(usr, span_danger("You cannot request music at this time. (muted)."), confidential = TRUE)
		return
	if(client.handle_spam_prevention(request_url, MUTE_INTERNET_REQUEST))
		return

	to_chat(usr, span_info("You requested: \"[html_encode(request_url)]\" to be played."), confidential = TRUE)
	var/notice = "<b><font color='purple'>MUSIC REQUEST: </font>[ADMIN_FULLMONTY(src)] [ADMIN_SC(src)]:</b> [span_linkify(html_encode(request_url))]"
	for(var/client/admin_client in GLOB.admins)
		var/datum/admins/staff = admin_client.holder
		if(!staff?.is_active_viewer(admin_client.mob) || !check_rights_for(admin_client, R_ADMIN) || !check_rights_for(admin_client, R_SOUND))
			continue
		var/request_id = store_sound_request(staff.sound_requests, request_url, credit)
		var/play = "(<a href='byond://?_src_=holder;admin_token=[staff.href_token];play_internet=[request_id]'>PLAY</a>)"
		to_chat(admin_client, span_adminnotice("[notice] [play]"), type = MESSAGE_TYPE_PRAYER, confidential = TRUE)

	SSblackbox.record_feedback("text", "music_request", 1, "Music Request") // If you are copy-pasting this, ensure the 4th parameter is unique to the new proc!

/// A PLAY click selects an issued request, never a URL or credit supplied by the click.
/proc/store_sound_request(list/pending, request_url, credit)
	if(length(pending) >= 50)
		pending.Cut(1, 2)
	var/request_id = GenerateToken()
	pending[request_id] = list("url" = request_url, "credit" = credit, "expires" = world.time + 10 MINUTES)
	return request_id

/proc/take_sound_request(list/pending, request_id)
	if(!istext(request_id) || !pending[request_id])
		return
	var/list/request = pending[request_id]
	pending -= request_id
	if(request["expires"] > world.time)
		return request

/// Match the configured provider at the start of the host, including artist subdomains.
/proc/allowed_sound_request(request_url)
	if(!CONFIG_GET(flag/request_internet_sound) || !is_web_display_url(request_url))
		return FALSE
	var/providers = CONFIG_GET(string/request_internet_allowed)
	if(!length(providers))
		return FALSE
	var/regex/allowed = regex(@"^https?://(?:[a-z0-9-]+\.)*(?:" + replacetext(providers, ",", "|") + ")", "i")
	return !!allowed.Find(request_url)
