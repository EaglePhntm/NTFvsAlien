/mob/living/carbon/human/update_accessories()
	. = ..()
	if(overlays_standing[GENITAL_LAYER])
		update_genitals(FALSE)
	return .

/mob/living/carbon/human/update_directional_overlays()
	ntf_suppress_genital_refresh = TRUE
	. = ..()
	ntf_suppress_genital_refresh = FALSE
	if(overlays_standing[GENITAL_LAYER])
		update_genitals(FALSE)