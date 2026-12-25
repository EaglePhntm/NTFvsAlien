// Chemicals that come out of the rarer plants

/datum/reagent/gunpowder
	name = "Gunpowder"
	description = "Explodes. Violently. Don't let it get hot."
	color = COLOR_BLACK
	taste_description = "salt"

/datum/reagent/gunpowder/reaction_turf(turf/T, volume)
	return

/datum/chemical_reaction/gunpowder_heat
	name = "Heated gunpowder"
	required_reagents = list(/datum/reagent/gunpowder = 1)
	required_temp = 474

/datum/chemical_reaction/gunpowder_heat/on_reaction(datum/reagents/holder, created_volume)
	var/turf/epicenter = get_turf(holder.get_holder())
	holder.clear_reagents()
	explosion(epicenter, light_impact_range = clamp(round(sqrt(created_volume * 0.5), 1), 1, 5), explosion_cause = "gunpowder")

/datum/reagent/bluespace
	name = "Bluespace Dust"
	description = "A dust composed of microscopic bluespace crystals, with minor space-warping properties."
	color = "#0000CC"
	taste_description = "fizzling blue"

/datum/reagent/bluespace/reaction_mob(mob/living/L, method = TOUCH, volume, show_message = TRUE, touch_protection = 0)
	. = ..()
	if(method == TOUCH || method == VAPOR)
		INVOKE_ASYNC(L, TYPE_PROC_REF(/mob/living, bluespace_shuffle), clamp(round(volume / 5), 1, 6))

/datum/reagent/bluespace/on_mob_life(mob/living/L, metabolism)
	if(current_cycle > 10 && prob(15))
		to_chat(L, span_warning("You feel unstable..."))
		L.jitter(2)
		current_cycle = 1
		addtimer(CALLBACK(L, TYPE_PROC_REF(/mob/living, bluespace_shuffle), 5), 3 SECONDS)
	return ..()

/// Jumps to a random spot nearby that can be reached on foot, so this doesn't get anybody through a wall
/mob/living/proc/bluespace_shuffle(distance = 5)
	if(!isturf(loc) || buckled || stat == DEAD)
		return
	var/list/spots = list()
	for(var/turf/open/spot in view(distance, get_turf(src)))
		if(spot != loc && !isspaceturf(spot) && !is_blocked_turf(spot))
			spots += spot
	if(!length(spots))
		return
	do_sparks(3, TRUE, src)
	playsound(src, 'sound/effects/phasein.ogg', 25, TRUE)
	forceMove(pick(spots))
	do_sparks(3, TRUE, src)

/datum/reagent/kronkus_extract
	name = "Kronkus Extract"
	description = "A frothy extract made from fermented kronkus vine pulp. Highly bitter due to the presence of a variety of kronkamines."
	color = "#228f63"
	taste_description = "bitterness"
	overdose_threshold = REAGENTS_OVERDOSE

/datum/reagent/kronkus_extract/on_mob_life(mob/living/L, metabolism)
	L.adjustStaminaLoss(-3 * effect_str)
	L.adjustToxLoss(0.1 * effect_str)
	return ..()

/datum/reagent/kronkus_extract/overdose_process(mob/living/L, metabolism)
	L.adjustToxLoss(effect_str)
	L.jitter(3)

/datum/reagent/medicine/silibinin
	name = "Silibinin"
	description = "A thistle derrived hepatoprotective flavolignan mixture that help reverse damage to the liver."
	color = "#FFFFD0"
	taste_description = "thistles"
	overdose_threshold = REAGENTS_OVERDOSE
	overdose_crit_threshold = REAGENTS_OVERDOSE_CRITICAL

/datum/reagent/medicine/silibinin/on_mob_life(mob/living/L, metabolism)
	if(ishuman(L))
		var/mob/living/carbon/human/patient = L
		var/datum/internal_organ/liver/liver = patient.get_organ_slot(ORGAN_SLOT_LIVER)
		liver?.heal_organ_damage(effect_str)
	return ..()

/datum/reagent/medicine/polypyr
	name = "Polypyrylium Oligomers"
	description = "A purple mixture of short polyelectrolyte chains not easily synthesized in the laboratory. It mends lungs and bruises, and stains your hair."
	color = "#9423FF"
	taste_description = "numbing bitterness"
	custom_metabolism = REAGENTS_METABOLISM * 0.25
	overdose_threshold = REAGENTS_OVERDOSE
	overdose_crit_threshold = REAGENTS_OVERDOSE_CRITICAL

/datum/reagent/medicine/polypyr/on_mob_life(mob/living/L, metabolism)
	L.heal_overall_damage(0.7 * effect_str, 0)
	if(ishuman(L))
		var/mob/living/carbon/human/patient = L
		var/datum/internal_organ/lungs/lungs = patient.get_organ_slot(ORGAN_SLOT_LUNGS)
		lungs?.heal_organ_damage(0.5 * effect_str)
	return ..()

/datum/reagent/medicine/polypyr/overdose_process(mob/living/L, metabolism)
	L.adjustOxyLoss(effect_str)

/datum/reagent/medicine/polypyr/reaction_mob(mob/living/L, method = TOUCH, volume, show_message = TRUE, touch_protection = 0)
	. = ..()
	var/mob/living/carbon/human/victim = L
	if(!istype(victim) || !(method == TOUCH || method == VAPOR) || volume < 1)
		return
	victim.r_hair = 148
	victim.g_hair = 35
	victim.b_hair = 255
	victim.r_facial = 153
	victim.g_facial = 34
	victim.b_facial = 255
	victim.update_hair()

/datum/reagent/consumable/liquidelectricity
	name = "Liquid Electricity"
	description = "The blood of Ethereals, and the stuff that keeps them going. Great for them, horrid for anyone else."
	color = "#97ee63"
	taste_description = "pure electricity"

/datum/reagent/royal_bee_jelly
	name = "Royal Bee Jelly"
	description = "If injected into a queen bee, said bee will split into two bees."
	color = "#00ff80"
	taste_description = "strange honey"

/datum/reagent/royal_bee_jelly/on_mob_life(mob/living/L, metabolism)
	if(prob(2))
		L.say(pick("Bzzz...", "BZZ BZZ", "Bzzzzzzzzzzz..."), forced = "royal bee jelly")
	return ..()

/datum/chemical_reaction/royal_bee_jelly
	name = "Royal Bee Jelly"
	results = list(/datum/reagent/royal_bee_jelly = 5)
	required_reagents = list(/datum/reagent/toxin/mutagen = 10, /datum/reagent/consumable/honey = 40)

// ---- Special fertilizer ----

/datum/reagent/toxin/fertilizer/endurogrow
	name = "Enduro Grow"
	description = "A specialized nutriment, which decreases product quantity and potency, but strengthens the plants endurance."
	color = "#a06fa7"

/datum/reagent/toxin/fertilizer/liquidearthquake
	name = "Liquid Earthquake"
	description = "A specialized nutriment, which increases the plant's production speed, as well as it's susceptibility to weeds."
	color = "#912e00"

/obj/machinery/hydroponics/Initialize(mapload)
	. = ..()
	nutrient_reagents[/datum/reagent/toxin/fertilizer/endurogrow] = 1
	nutrient_reagents[/datum/reagent/toxin/fertilizer/liquidearthquake] = 1
