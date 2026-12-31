/mob/living/carbon/human/Login()
	. = ..()
	species?.handle_login_special(src)

	if(HAS_TRAIT(src, TRAIT_IS_RESURRECTING))
		to_chat(src, span_notice("You are resurrecting, hold still..."))

	if(SStts.tts_enabled && !voice)
		voice = random_tts_voice()

	hud_set_job(faction) //sprout icon updates
	update_body()
	update_hair()
	handle_regular_hud_updates() //pain and crit effects aren't kept up to date while nobody is in here
