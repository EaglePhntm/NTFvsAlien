//Takes care of organ & limb related updates, such as broken and missing limbs
/mob/living/carbon/human/handle_organs()
	. = ..()

	if(reagents && !CHECK_BITFIELD(species.species_flags, NO_CHEM_METABOLIZATION))
		var/datum/internal_organ/liver/L
		if(species?.has_organ["liver"])
			L = get_organ_slot(ORGAN_SLOT_LIVER)
		var/overdosable = CHECK_BITFIELD(species.species_flags, NO_OVERDOSE) ? FALSE : TRUE
		if(!(status_flags & GODMODE)) //godmode doesn't work as intended anyway
			reagents.metabolize(src, overdosable, L ? FALSE : TRUE)

	if(species && !(species.species_flags & ROBOTIC_LIMBS)) //robotic units never go hungry: todo make this a trait
		//Nutrition decrease
		if(nutrition > 0 && stat != DEAD)
			adjust_nutrition(-HUNGER_FACTOR)

	var/leg_tally = 0

	for(var/datum/internal_organ/I as anything in internal_organs)
		I.process()

	var/total_limb_dam = 0
	var/damaged_limb_count = 0
	for(var/datum/limb/E as anything in limbs)
		total_limb_dam += E.brute_dam + E.burn_dam
		if(!(E.limb_status & LIMB_ROBOT) && (E.brute_dam || E.burn_dam || E.surgery_open_stage != 0))
			damaged_limb_count++

	last_dam = total_limb_dam + getToxLoss()

	var/multi_limb_regen_penalty = damaged_limb_count > 1 ? (1 / (damaged_limb_count ** 0.5)) : 1 //Per-limb regen decreases with multiple damaged limbs, but slower than linear
	var/is_standing = !lying_angle
	var/recently_moved = is_standing && (world.time - last_move_time < 15)

	for(var/datum/limb/E as anything in limbs)
		if(is_standing && (E.body_part & (LEG_LEFT|LEG_RIGHT|FOOT_LEFT|FOOT_RIGHT))) //Need to do this before checking need_process in order to catch missing limbs
			if(!E.is_usable() || E.is_malfunctioning() || E.is_broken())
				leg_tally++			//let it fail even if just foot&leg

		if(!E.need_process())
			continue

		E.process(multi_limb_regen_penalty)

		if(recently_moved)
			if(E.is_broken() && E.internal_organs && prob(15))
				var/datum/internal_organ/I = pick(E.internal_organs)
				custom_pain("You feel broken bones moving in your [E.display_name]!", 1)
				I.take_damage(rand(3,5))

			//Moving makes open wounds get infected much faster
			if(!(E.limb_wound_status & LIMB_WOUND_DISINFECTED) && E.brute_dam >= 20)
				if(prob((E.brute_dam - (E.limb_wound_status & LIMB_WOUND_BANDAGED ? 50 : 0)) * 4))
					E.germ_level++

	//Hard to stay upright
	if(leg_tally > 0 && prob(2.5 * leg_tally) && !is_buckled())
		if(!(species.species_flags & NO_PAIN))
			emote("pain")
		visible_message(span_warning("[src] collapses to the ground!"),	\
			span_danger("Your legs give out from under you!"))
		Knockdown(1 SECONDS)
