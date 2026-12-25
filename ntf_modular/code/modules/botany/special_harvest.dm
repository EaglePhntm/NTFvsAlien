// Plants that do something else than dropping fruit

/datum/seed
	/// What happens when this is harvested, null for ordinary fruit. See HARVEST_ORGANS and friends
	var/harvest_style
	/// The tray we are being harvested from, only set while that happens
	var/obj/machinery/hydroponics/harvest_tray
	/// Whose blood was put in the seeds of a replica pod
	var/datum/pod_donor/donor

/datum/seed/diverge(modified)
	var/datum/seed/new_seed = ..()
	if(!new_seed)
		return
	new_seed.harvest_style = harvest_style
	new_seed.donor = donor
	return new_seed

/// Is this a plant for the soil that grows in a tray?
/datum/seed/proc/needs_soil(obj/machinery/hydroponics/tray)
	return tray && !istype(tray, /obj/machinery/hydroponics/soil) && get_gene_datum(/datum/plant_gene/trait/soil_lover)

/obj/machinery/hydroponics/harvest(mob/user)
	var/datum/seed/harvested = seed
	harvested?.harvest_tray = src
	. = ..()
	harvested?.harvest_tray = null
	if(!seed)
		sap_taken = FALSE

/datum/seed/harvest(mob/user, yield_mod, harvest_sample)
	if(!user || harvest_sample || yield <= 0)
		return ..()
	if(!harvest_style)
		if(!needs_soil(harvest_tray))
			return ..()
		var/full_yield = yield
		yield = max(1, round(yield * SOIL_LOVER_YIELD_MULTIPLIER))
		. = ..()
		yield = full_yield
		return
	register_line()
	var/turf/spot = get_turf(user)
	switch(harvest_style)
		if(HARVEST_ORGANS)
			harvest_organs(spot)
		if(HARVEST_SEEDS)
			drop_seeds(spot, yield)
		if(HARVEST_SEEDLING)
			var/pet_type = pick(products)
			var/mob/living/simple_animal/hostile/seedling/pet = new pet_type(spot)
			pet.befriend(user)
		if(HARVEST_POD_PERSON)
			var/mob/living/carbon/human/pod_person = donor?.grow_body(harvest_tray ? get_turf(harvest_tray) : spot)
			if(pod_person)
				pod_person.visible_message(span_notice("The pod opens, and [pod_person] tumbles out!"))
				return
			if(donor)
				to_chat(user, span_warning("The pod is devoid of soul. All you find are seeds."))
			drop_seeds(spot, prob(yield * 20) ? 2 : 1)
	to_chat(user, span_notice("You harvest from the [display_name]."))

/datum/seed/proc/drop_seeds(turf/spot, amount)
	for(var/i in 1 to amount)
		var/obj/item/seeds/packet = new(spot, FALSE)
		packet.seed_type = name
		packet.update_seed()

// ---- Organ trees ----

/datum/seed/proc/harvest_organs(turf/spot)
	var/list/possible = list(
		/obj/item/limb/l_arm = 2,
		/obj/item/limb/r_arm = 2,
		/obj/item/limb/l_leg = 2,
		/obj/item/limb/r_leg = 2,
		/obj/item/reagent_containers/food/snacks/meat/human = 3,
		/obj/item/organ/appendix = 1,
		/obj/item/organ/brain = 1,
		/obj/item/organ/eyes = 1,
		/obj/item/organ/heart = 1,
		/obj/item/organ/kidneys = 1,
		/obj/item/organ/liver = 1,
		/obj/item/organ/lungs = 1,
	)
	for(var/i in 1 to yield)
		if(!length(possible))
			return
		var/picked = pickweight(possible)
		if(prob(66)) // So that you don't get five left arms
			possible -= picked
		var/obj/item/grown_part = new picked(spot)
		grown_part.color = "#a5d38a"

// ---- Replica pods ----

/// Everything that is needed to grow a new body for somebody
/datum/pod_donor
	var/datum/mind/mind
	var/real_name
	var/gender
	var/age
	var/faction
	var/blood_type
	var/datum/skills/skills
	var/datum/job/job

/// The player if they are dead and could still come back, or null
/datum/pod_donor/proc/get_player()
	if(QDELETED(mind) || !mind.key)
		return
	for(var/mob/candidate AS in GLOB.player_list)
		if(candidate.mind != mind || !candidate.client)
			continue
		if(isobserver(candidate))
			var/mob/dead/observer/ghost = candidate
			return ghost.can_reenter_corpse ? ghost : null
		return candidate.stat == DEAD ? candidate : null

/// Puts the donor in a new body, returns null if that isn't possible
/datum/pod_donor/proc/grow_body(turf/spot)
	if(!get_player())
		return
	var/mob/living/carbon/human/pod_person = new(spot)
	pod_person.gender = gender
	pod_person.age = age
	pod_person.set_species("Podperson")
	pod_person.h_style = random_hair_style(gender)
	pod_person.real_name = real_name
	pod_person.name = real_name
	pod_person.faction = faction
	pod_person.blood_type = blood_type
	if(skills)
		pod_person.set_skills(skills)
	pod_person.job = job
	pod_person.regenerate_icons()
	log_game("[key_name(mind.key)] was grown a new body as a pod person at [AREACOORD(spot)].")
	mind.transfer_to(pod_person, TRUE)
	to_chat(pod_person, span_userdanger("You wake up in a pod, with leaves where your hair used to be. You remember everything."))
	return pod_person

/// Blood remembers who it came from
/mob/living/carbon/human/get_blood_data()
	. = ..()
	var/mob/dead/observer/ghost = get_ghost(TRUE)
	if(!. || !mind && !ghost?.mind)
		return
	var/datum/pod_donor/donor = new
	donor.mind = mind || ghost.mind
	donor.real_name = real_name
	donor.gender = gender
	donor.age = age
	donor.faction = faction
	donor.blood_type = blood_type
	donor.skills = skills
	donor.job = job
	.["pod_donor"] = donor

/obj/item/seeds/examine(mob/user)
	. = ..()
	if(seed?.harvest_style == HARVEST_POD_PERSON)
		. += span_notice(seed.donor ? "There is a blood sample of [seed.donor.real_name] in it." : "It takes a blood sample, from a syringe.")

/obj/item/seeds/attackby(obj/item/I, mob/user, params)
	if(seed?.harvest_style != HARVEST_POD_PERSON || !istype(I, /obj/item/reagent_containers/syringe))
		return ..()
	var/datum/reagent/blood/sample = I.reagents.get_reagent(/datum/reagent/blood)
	if(!sample)
		balloon_alert(user, "no blood!")
		return TRUE
	var/list/blood_data = sample.data
	var/datum/pod_donor/donor = islist(blood_data) ? blood_data["pod_donor"] : null
	if(!donor)
		to_chat(user, span_warning("[src] rejects the sample!"))
		return TRUE
	var/datum/seed/line = seed.make_unique()
	if(!line)
		return TRUE
	line.donor = donor
	line.register_line()
	seed = line
	seed_type = line.name
	I.reagents.remove_reagent(/datum/reagent/blood, 5)
	I.update_appearance()
	to_chat(user, span_notice("You inject [src] with a fresh blood sample."))
	log_game("[key_name(user)] put the blood of [donor.real_name] in replica pod seeds.")
	return TRUE
