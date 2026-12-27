/datum/antagonist/colony/fugitive
	name = "Fugitive"
	description = "The police know your name, your face and what you did. You have a forgery kit for a new ID, a gun that fits in a bag, and some ammunition."
	who_can = "Colonists only, except the marshals and prisoners"
	show_in_antagpanel = TRUE
	weight = 10
	max_count = 2
	wanted = ANTAG_WANTED_NAMED
	gear = list(
		/obj/item/weapon/gun/smg/skorpion = 1,
		/obj/item/ammo_magazine/smg/skorpion = 3,
		/obj/item/forged_id_kit = 1,
		/obj/item/clothing/head/beanie = 1,
	)
	/// What they may have done, with the details in their record.
	var/static/list/pasts = list(
		"Bank robbery" = "Walked out of a colony bank with the payroll of a whole mine. Armed.",
		"Murder" = "Shot a company manager in front of witnesses and got away in a freight shuttle. Armed.",
		"Prison escape" = "Broke out of a labour prison with a guard's gun. The guard didn't make it.",
		"Arson" = "Burned down a processing plant after being fired from it. Six dead. Armed.",
		"Hijacking" = "Took over a supply shuttle with a gun and sold it for parts. The crew was never found.",
	)

/datum/antagonist/colony/fugitive/New()
	. = ..()
	crime = pick(pasts)
	crime_details = pasts[crime]
	briefing = list(
		"You are wanted for <b>[LOWER_TEXT(crime)]</b>, and this is where you ran out of money to run. The police here have your name and your face.",
		"Use the forgery kit on your ID card to give it another name and job. A mask or a new haircut does the rest.",
		"There is a gun in your bag for when that isn't enough.",
	)

/datum/antagonist/colony/fugitive/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/fugitive/make_objectives()
	add_objective(/datum/objective/colony/survive)
