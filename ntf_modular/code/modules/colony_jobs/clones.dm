/*
 * Who the crash patients are: clones, grown to fill jobs. Their background, names, jobs and lines are all in this file.
 * They say these lines by themselves, and never wait for an answer.
 */

/// What everyone reads when they look at one. JOB is replaced with their job.
#define CLONE_DESCRIPTION "The holographic tag over their head marks them as a clone, grown and trained as a JOB."
/// The tag over their head.
#define CLONE_TAG "CLONE"

/// Clone jobs by faction: job name -> outfit.
GLOBAL_LIST_INIT(clone_jobs, list(
	FACTION_NEUTRAL = list(
		"miner" = /datum/outfit/job/civindep/miner,
		"chef" = /datum/outfit/job/civindep/chef,
		"botanist" = /datum/outfit/job/civindep/botanist,
		"technician" = /datum/outfit/job/civindep/atmos,
		"labourer" = /datum/outfit/job/civindep/civilian,
	),
	FACTION_TERRAGOV = list("rifleman" = /datum/outfit/job/marine/standard),
	FACTION_SOM = list("militia recruit" = /datum/outfit/job/som/militia/standard),
))

GLOBAL_LIST_INIT_TYPED(clone_personalities, /datum/clone_personality, init_clone_personalities())

/proc/init_clone_personalities()
	. = list()
	for(var/personality_type in subtypesof(/datum/clone_personality))
		. += new personality_type

/datum/clone_personality
	/// Over the radio, after they've said who they are.
	var/distress
	/// When someone starts to treat them.
	var/helped
	var/healed
	/// When nobody came.
	var/gave_up

/datum/clone_personality/cheerful
	distress = "Bit of a rough landing, but the view's lovely!"
	helped = "Oh, wonderful, a friendly face!"
	healed = "Good as new! Well, good as the last one of me."
	gave_up = "Never mind! I'll walk it off."

/datum/clone_personality/grumpy
	distress = "The pod's a wreck, and so am I."
	helped = "About time."
	healed = "That'll do. Back to work, I suppose."
	gave_up = "Typical. I'll see to it myself."

/datum/clone_personality/nervous
	distress = "There's a lot of blood, and I think it's mine!"
	helped = "Is it bad? Don't tell me."
	healed = "I'm alive? I'm alive! Thank you!"
	gave_up = "I'm not staying out here on my own!"

/datum/clone_personality/dramatic
	distress = "Remember me! Or remember the next one, we look alike."
	helped = "A hero, in my darkest hour!"
	healed = "I return from the brink, and I shall never forget you!"
	gave_up = "Abandoned! So be it. I limp on alone."

/datum/clone_personality/deadpan
	distress = "My legs are facing the wrong way. This is not ideal."
	helped = "Ow. Carry on."
	healed = "I appear to be fixed. Thanks."
	gave_up = "Nobody came. Noted."

/mob/living/carbon/human/crash_patient
	var/clone_job
	var/datum/clone_personality/personality

/// Gives them a body, a name like "Clone Mira-417", a job in their faction and a personality.
/mob/living/carbon/human/crash_patient/proc/become_clone(new_faction)
	faction = new_faction
	for(var/i in 1 to 20)
		randomize_species_and_appearance()
		if(!(species.species_flags & ROBOTIC_LIMBS))
			break
	if(species.species_flags & ROBOTIC_LIMBS) // They need a body that can be operated on.
		set_species("Human")
		randomize_appearance()
	personality = pick(GLOB.clone_personalities)
	real_name = "Clone [splittext(species.random_name(gender), " ")[1]]-[rand(100, 999)]"
	name = real_name
	clone_job = pick(GLOB.clone_jobs[faction])
	equipOutfit(GLOB.clone_jobs[faction][clone_job])
	var/obj/item/card/id/card = wear_id
	if(!istype(card)) // Some of them wear masks, and would show up as "Unknown" without one.
		card = new(src)
		equip_to_slot_or_del(card, SLOT_WEAR_ID)
	card.registered_name = real_name
	card.assignment = clone_job
	card.update_label()
	name = get_visible_name()

	var/mutable_appearance/holo_tag = mutable_appearance(layer = ABOVE_MOB_LAYER, appearance_flags = RESET_COLOR|RESET_TRANSFORM|KEEP_APART)
	holo_tag.maptext = MAPTEXT_GRAND9K("<center><font color='#7fe0ff'>[CLONE_TAG]</font></center>")
	holo_tag.maptext_width = 64
	holo_tag.maptext_x = -16
	holo_tag.maptext_y = 30
	add_overlay(holo_tag)

/mob/living/carbon/human/crash_patient/examine(mob/user)
	. = ..()
	. += span_notice(replacetextEx(CLONE_DESCRIPTION, "JOB", clone_job))

#undef CLONE_DESCRIPTION
#undef CLONE_TAG
