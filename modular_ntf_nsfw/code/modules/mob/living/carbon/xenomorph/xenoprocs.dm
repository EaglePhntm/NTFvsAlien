// Adult xenomorph visuals and gender selection.

/mob/living/carbon/xenomorph/verb/swapgender()
	set name = "Swap Gender"
	set desc = "Swap between xeno genders in an instant, nothing compared to evolving. Some may not have textures, PR it yourself."
	set category = "Alien"

	update_xeno_gender(src, TRUE)

/mob/living/carbon/xenomorph/proc/sync_genital_overlay_alpha(animation_time = 0, override_alpha = null)
	if(genital_overlay)
		var/overlay_alpha = alpha
		if(!isnull(override_alpha))
			overlay_alpha = override_alpha
		else
			var/datum/component/seethrough_mob/transparency = GetComponent(/datum/component/seethrough_mob)
			if(transparency?.is_active)
				overlay_alpha = transparency.target_alpha
		if(animation_time)
			animate(genital_overlay, alpha = overlay_alpha, time = animation_time)
		else
			genital_overlay.alpha = overlay_alpha

/mob/living/carbon/xenomorph/proc/sync_genital_overlay_color()
	if(genital_overlay)
		genital_overlay.color = color

/mob/living/carbon/xenomorph/set_xeno_alpha(new_alpha)
	. = ..()
	sync_genital_overlay_alpha()

/mob/living/carbon/xenomorph/smokecloak_on(smokecloak_alpha)
	. = ..()
	set_xeno_alpha(alpha)

/mob/living/carbon/xenomorph/smokecloak_off()
	. = ..()
	set_xeno_alpha(alpha)

/mob/living/carbon/xenomorph/proc/update_xeno_gender(mob/living/carbon/xenomorph/user = src, swapping = FALSE)
	remove_overlay(GENITAL_LAYER)
	if(QDELETED(user)||QDELETED(src))
		return
	sync_genital_overlay_alpha()
	sync_genital_overlay_color()
	var/xgen = client?.prefs?.xenogender
	if(swapping)
		if(!COOLDOWN_FINISHED(src, gender_swap_cooldown))
			to_chat(src, span_xenonotice("You need to wait [DisplayTimeText(COOLDOWN_TIMELEFT(src, gender_swap_cooldown))] more."))
			return
		var/gchoice = tgui_input_list(src, "Select a new role to take.", "Gender Selection", list(
			NEUTER,
			FEMALE,
			MALE,
			"Futa",
			"cancel",
		), "cancel")
		if(xgen == gchoice)
			return
		if(gchoice == "cancel")
			return
		do_jitter_animation()
		xgen = gchoice
		if(!(SSticker.mode.round_type_flags2 & MODE_2_CHILL_RULES))
			COOLDOWN_START(src, gender_swap_cooldown, 5 MINUTES)
	switch(xgen) //convert string to number
		if(NEUTER)
			xgen = 1
		if(FEMALE)
			xgen = 2
		if(MALE)
			xgen = 3
		if("Futa")
			xgen = 4
	genital_overlay.vis_flags |= VIS_HIDE
	genital_overlay.icon = src.icon
	genital_overlay.icon_state = "none"
	//updates the overlays
	switch(xgen)
		if(1) //blank
			genital_overlay.icon_state = null
			gender=NEUTER
			if(swapping)
				user.balloon_alert(user, "None")
		if(2)
			genital_overlay.icon_state = "[icon_state]_female"
			gender=FEMALE
			if(swapping)
				user.balloon_alert(user, "Female")
		if(3)
			genital_overlay.icon_state = "[icon_state]_male"
			gender=MALE
			if(swapping)
				user.balloon_alert(user, "Male")
		if(4)
			genital_overlay.icon_state = "[icon_state]_futa"
			gender=FEMALE
			if(swapping)
				user.balloon_alert(user, "Futa")
	user.client?.prefs?.xenogender = xgen
	if(swapping)
		user.client.prefs.save_character()
		user.client.prefs.save_preferences()

	if(xeno_caste.caste_flags & CASTE_HAS_WOUND_MASK && !HAS_TRAIT(src, TRAIT_XENOMORPH_INVISIBLE_BLOOD)) //ig if u cant see wounds u shouldnt see tiddies too maybe for things like being ethereal
		apply_overlay(GENITAL_LAYER)
	genital_overlay.vis_flags &= ~VIS_HIDE // Show the overlay

