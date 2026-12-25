/datum/looping_sound/oven
	start_sound = 'ntf_modular/sound/machines/oven/oven_loop_start.ogg'
	start_length = 1.2 SECONDS
	mid_sounds = list('ntf_modular/sound/machines/oven/oven_loop_mid.ogg' = 1)
	mid_length = 1.3 SECONDS
	end_sound = 'ntf_modular/sound/machines/oven/oven_loop_end.ogg'
	volume = 40
	range = 7

/datum/looping_sound/deep_fryer
	start_sound = 'ntf_modular/sound/machines/fryer/deep_fryer_immerse.ogg'
	start_length = 1 SECONDS
	mid_sounds = list('ntf_modular/sound/machines/fryer/deep_fryer_1.ogg' = 1, 'ntf_modular/sound/machines/fryer/deep_fryer_2.ogg' = 1)
	mid_length = 0.5 SECONDS
	end_sound = 'ntf_modular/sound/machines/fryer/deep_fryer_emerge.ogg'
	volume = 15
	range = 7

/datum/looping_sound/soup
	mid_sounds = list(
		'ntf_modular/sound/effects/soup_boil/soup_boil1.ogg' = 1,
		'ntf_modular/sound/effects/soup_boil/soup_boil2.ogg' = 1,
		'ntf_modular/sound/effects/soup_boil/soup_boil3.ogg' = 1,
		'ntf_modular/sound/effects/soup_boil/soup_boil4.ogg' = 1,
		'ntf_modular/sound/effects/soup_boil/soup_boil5.ogg' = 1,
	)
	mid_length = 3 SECONDS
	end_sound = 'ntf_modular/sound/effects/soup_boil/soup_boil_end.ogg'
	volume = 40
	range = 7
