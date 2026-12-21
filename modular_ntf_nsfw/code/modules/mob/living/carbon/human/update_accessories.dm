/mob/living/carbon/human/update_accessories()
	. = ..()
	if(overlays_standing[GENITAL_LAYER])
		update_genitals(FALSE)
	return .