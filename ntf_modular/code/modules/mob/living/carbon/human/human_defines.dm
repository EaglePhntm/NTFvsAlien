/mob/living/carbon/human
	///For xeno healing bone repair
	var/xeno_heals = 0
	// Xenomorph that is hauling us if we are hauled
	var/mob/living/carbon/xenomorph/devouring_mob
	// Haul resist cooldown
	var/next_haul_resist
	var/last_directional_overlay_dir = NONE
	speaking_noise = 'ntf_modular/sound/voice/talk.ogg'
