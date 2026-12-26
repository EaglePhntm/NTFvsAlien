// Restore the adult genital randomisation removed from the base NPC appearance setup.
/mob/living/carbon/human/npc_characterise()
	. = ..()
	var/is_resurgentis = istype(species, /datum/species/resurgentis)
	var/resurgentis_essence = is_resurgentis ? (character_blood_color || get_render_hair_color()) : null
	if(gender == MALE)
		cock = "human"
		cock_size = rand(1,7)
		cock_color = body_color
		testicles = "pair"
		testicles_color = body_color
		testicles_size = cock_size //proportional ig
	else
		boobs = "pair"
		boobs_size = rand(1,8) //goes up to 19 but lets not go nuts
		boobs_color = body_color
		vagina = pick("human","gaping","hairy","extrahairy")
		vagina_color = COLOR_PINK
		if(vagina == "hairy" || vagina == "extrahairy")
			vagina_color = get_render_hair_color()
		if(is_resurgentis)
			boobs_color_secondary = resurgentis_essence
			vagina_color = resurgentis_essence
			boobs_emissive = list(FALSE, TRUE, FALSE)
			vagina_emissive = list(TRUE, FALSE, FALSE)
		ass = "pair"
		ass_color = body_color
		ass_size = boobs_size //proportions
	update_body()
