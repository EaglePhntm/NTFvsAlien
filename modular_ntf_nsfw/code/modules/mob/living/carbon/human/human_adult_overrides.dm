// Adult examine/profile and HUD overlays restored without duplicating the whole base procs.
/mob/living/carbon/human/examine(mob/user)
	. = ..()
	if(!length(.))
		return
	var/msg = .[1]
	var/skipface = 0
	if(head)
		skipface = head.inv_hide_flags & HIDEFACE
	if(wear_mask)
		skipface |= wear_mask.inv_hide_flags & HIDEFACE
	if(!skipface && !w_uniform && nsfwprofile_pic)
		var/alternate_picture = profile_picture_html(nsfwprofile_pic)
		if(alternate_picture)
			var/default_picture = profile_picture_html(profile_pic)
			if(default_picture)
				msg = replacetext(msg, default_picture, "")
			msg += alternate_picture
	var/aphrotoxin_amount = reagents?.get_reagent_amount(/datum/reagent/toxin/xeno_aphrotoxin)
	if(aphrotoxin_amount)
		msg += "Aphrotoxin([aphrotoxin_amount]u): A strong aphrodisiac, will cause shuffling around, exhaustion, difficulty to focus and increase arousal. Metabolizes very slowly.\n"
	.[1] = msg

/mob/living/carbon/human/med_hud_set_status()
	. = ..()
	if(stat == DEAD || !reagents || !hud_list)
		return
	var/image/xeno_reagent = hud_list[XENO_REAGENT_HUD]
	if(!xeno_reagent)
		return
	var/aphrotoxin_amount = reagents.get_reagent_amount(/datum/reagent/toxin/xeno_aphrotoxin)
	if(aphrotoxin_amount <= 0)
		return
	var/static/image/aphrotoxin_image = image('ntf_modular/icons/mob/hud/human.dmi', icon_state = "aphrotoxin")
	var/static/image/aphrotoxin_high_image = image('ntf_modular/icons/mob/hud/human.dmi', icon_state = "aphrotoxin_high")
	if(aphrotoxin_amount > 15)
		xeno_reagent.overlays += aphrotoxin_high_image
	else
		xeno_reagent.overlays += aphrotoxin_image
