// Adult xeno overlay lifecycle. The overlay is owned entirely by this module.

/mob/living/carbon/xenomorph/Initialize(mapload, do_not_set_as_ruler, _hivenumber)
	. = ..()
	if(QDELETED(src))
		return
	genital_overlay = new(src, src)
	vis_contents += genital_overlay
	update_xeno_gender(src)

/mob/living/carbon/xenomorph/Destroy()
	if(genital_overlay)
		vis_contents -= genital_overlay
		QDEL_NULL(genital_overlay)
	return ..()

/mob/living/carbon/xenomorph/Login()
	. = ..()
	if(!QDELETED(src))
		update_xeno_gender(src)
	return .

/mob/living/carbon/xenomorph/update_icons(state_change = TRUE)
	. = ..()
	if(genital_overlay && !QDELETED(src))
		update_xeno_gender(src)
	return .