/*
 * Who the crash patients are: their jobs, clothes and lines.
 * They say these lines by themselves, and never wait for an answer.
 */

/// Patients' jobs by faction: job name -> outfit.
GLOBAL_LIST_INIT(patient_jobs, list(
	FACTION_NEUTRAL = list(
		"miner" = /datum/outfit/job/civindep/miner,
		"chef" = /datum/outfit/job/civindep/chef,
		"botanist" = /datum/outfit/job/civindep/botanist,
		"technician" = /datum/outfit/job/civindep/atmos,
		"labourer" = /datum/outfit/job/civindep/civilian,
	),
	FACTION_TERRAGOV = list("rifleman" = /datum/outfit/crashed_rifleman),
	FACTION_SOM = list("militia recruit" = /datum/outfit/job/som/militia/standard),
))

/// Real marines spawn with only a dogtag, and get dressed at their vendors.
/datum/outfit/crashed_rifleman
	name = "Crashed Rifleman"
	id = /obj/item/card/id/dogtag
	w_uniform = /obj/item/clothing/under/marine
	shoes = /obj/item/clothing/shoes/marine/full
	gloves = /obj/item/clothing/gloves/marine
	ears = /obj/item/radio/headset/mainship/marine
	back = /obj/item/storage/backpack/marine/satchel

GLOBAL_LIST_INIT_TYPED(patient_personalities, /datum/patient_personality, init_patient_personalities())

/proc/init_patient_personalities()
	. = list()
	for(var/personality_type in subtypesof(/datum/patient_personality))
		. += new personality_type

/datum/patient_personality
	/// Over the radio, after they've said who they are.
	var/distress
	/// When someone starts to treat them.
	var/helped
	var/healed
	/// When nobody came.
	var/gave_up

/datum/patient_personality/cheerful
	distress = "Bit of a rough landing, but the view's lovely!"
	helped = "Oh, wonderful, a friendly face!"
	healed = "Good as new! Thank you!"
	gave_up = "Never mind! I'll walk it off."

/datum/patient_personality/grumpy
	distress = "The pod's a wreck, and so am I."
	helped = "About time."
	healed = "That'll do. Back to work, I suppose."
	gave_up = "Typical. I'll see to it myself."

/datum/patient_personality/nervous
	distress = "There's a lot of blood, and I think it's mine!"
	helped = "Is it bad? Don't tell me."
	healed = "I'm alive? I'm alive! Thank you!"
	gave_up = "I'm not staying out here on my own!"

/datum/patient_personality/dramatic
	distress = "Should I perish here, remember me!"
	helped = "A hero, in my darkest hour!"
	healed = "I return from the brink, and I shall never forget you!"
	gave_up = "Abandoned! So be it. I limp on alone."

/datum/patient_personality/deadpan
	distress = "My legs are facing the wrong way. This is not ideal."
	helped = "Ow. Carry on."
	healed = "I appear to be fixed. Thanks."
	gave_up = "Nobody came. Noted."

/mob/living/carbon/human/crash_patient
	var/patient_job
	var/datum/patient_personality/personality

/// Gives them a body, a name, a job in their faction, its clothes and a personality.
/mob/living/carbon/human/crash_patient/proc/become_someone(new_faction)
	faction = new_faction
	for(var/i in 1 to 20)
		randomize_species_and_appearance()
		if(!(species.species_flags & ROBOTIC_LIMBS))
			break
	if(species.species_flags & ROBOTIC_LIMBS) // They need a body that can be operated on.
		set_species("Human")
		randomize_appearance()
	personality = pick(GLOB.patient_personalities)
	real_name = species.random_name(gender)
	name = real_name
	patient_job = pick(GLOB.patient_jobs[faction])
	equipOutfit(GLOB.patient_jobs[faction][patient_job])
	var/obj/item/card/id/card = wear_id
	if(!istype(card)) // Some of them wear masks, and would show up as "Unknown" without one.
		card = new(src)
		equip_to_slot_or_del(card, SLOT_WEAR_ID)
	card.registered_name = real_name
	card.assignment = patient_job
	card.update_label()
	name = get_visible_name()
