// Adult survival-mode announcement text restored from the original base proc.

/datum/game_mode/infestation/colony_fall/announce()
	to_chat("all", span_round_header("The current map is - [SSmapping.configs[GROUND_MAP].map_name]!"))
	to_chat("all", span_information("A prison labor station formed recently in XF-69's orbit, good prisoners will be put to work while rest are to be held confined, only let out for daily scheduled activities. (prisoners are expected to get in their cells at roundstart)"))
	priority_announce(
		message = "It's the beginning of another shift in [SSmapping.configs[GROUND_MAP].map_name]. Make Phantom City proud!",
		title = "Good morning, crew.",
		type = ANNOUNCEMENT_PRIORITY,
		color_override = "blue"
	)
	var/sound/S = sound(get_sfx(SFX_QUEEN), channel = CHANNEL_ANNOUNCEMENTS, volume = 50)
	for(var/i in (GLOB.xeno_mob_list + GLOB.observer_list))
		var/mob/M = i
		SEND_SOUND(M, S)
		to_chat(M, assemble_alert(
			title = "Queen Mother Calls.",
			message = "Rise my children, you came to this tall hive in one of their birds, stashed away... It is time to claim it for ourselves.",
			color_override = "purple"
		))
		to_chat(M, span_information("You are a xenomorph, your primary goal is to breed as many hosts as possible while keeping yourself and the larvas in the hosts alive. You must still stick to roleplay standards. There is no time limit in this mode, take your time with erp or whatever rather than spamming impregnate on people. Game ends when all Xenos or Humans die. If you allow the talls to call for help, you will have trouble."))
		to_chat("all", span_boldwarning("Xenos can not see mobs through walls in this mode."))
