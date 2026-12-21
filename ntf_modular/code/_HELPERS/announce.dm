/proc/faction_announce(message, title = null, subtitle = "", sound, list/receivers = GLOB.alive_human_list, should_play_sound = TRUE, to_faction = FACTION_TERRAGOV)
	if(!message)
		return

	if(title == null)
		title = "[to_faction] Announcement"

	var/sound/announcement_sound
	if(!sound)
		announcement_sound = sound('sound/misc/notice2.ogg')
	else
		announcement_sound = sound(sound)
	announcement_sound.channel = CHANNEL_ANNOUNCEMENTS
	for(var/mob/M AS in receivers)
		if(!isnewplayer(M) && !isdeaf(M) && M.faction == to_faction)
			to_chat(M, assemble_alert(
				title = title,
				subtitle = subtitle,
				message = message,
				minor = TRUE
			))
			if(should_play_sound)
				SEND_SOUND(M, announcement_sound)
