/// How long somebody who refused or didn't answer is left alone.
#define ENLIST_ASK_AGAIN_DELAY (5 MINUTES)

/// What each faction hands its new soldiers, and the job they get.
GLOBAL_LIST_INIT(enlistment_offers, list(
	FACTION_TERRAGOV = list(
		"job" = /datum/job/terragov/squad/standard,
		"kit" = list(/obj/item/radio/headset/mainship/marine, /obj/item/clothing/under/marine, /obj/item/weapon/gun/pistol/m1911, /obj/item/ammo_magazine/pistol/m1911, /obj/item/ammo_magazine/pistol/m1911),
	),
	FACTION_SOM = list(
		"job" = /datum/job/som/squad/standard,
		"kit" = list(/obj/item/radio/headset/mainship/som, /obj/item/clothing/under/som, /obj/item/weapon/gun/pistol/som, /obj/item/ammo_magazine/pistol/som, /obj/item/ammo_magazine/pistol/som),
	),
	FACTION_ICC = list(
		"job" = /datum/job/icc_squad/standard,
		"kit" = list(/obj/item/radio/headset/mainship/marine/icc, /obj/item/clothing/under/icc, /obj/item/weapon/gun/pistol/icc_dpistol, /obj/item/ammo_magazine/pistol/icc_dpistol, /obj/item/ammo_magazine/pistol/icc_dpistol),
	),
	FACTION_VSD = list(
		"job" = /datum/job/vsd_squad/standard,
		"kit" = list(/obj/item/radio/headset/mainship/vsd, /obj/item/clothing/under/vsd, /obj/item/weapon/gun/pistol/vsd_pistol, /obj/item/ammo_magazine/pistol/vsd_pistol, /obj/item/ammo_magazine/pistol/vsd_pistol),
	),
	FACTION_CULT = list(
		"job" = /datum/job/cult/standard,
		"kit" = list(/obj/item/radio/headset/distress/dutch, /obj/item/clothing/suit/modular/cult/cultist_robe, /obj/item/weapon/gun/smg/skorpion, /obj/item/ammo_magazine/smg/skorpion, /obj/item/ammo_magazine/smg/skorpion),
	),
))

/datum/antagonist/colony/recruiter
	name = "Faction Recruiter"
	description = "You are employed by a random faction as a civilian to sign people up as its soldiers. You may get arrested if the governing faction is an enemy of that faction however."
	who_can = "Colonists only, except marshals"
	show_in_antagpanel = TRUE
	weight = 9
	wanted = ANTAG_NOT_WANTED
	/// The faction they work for.
	var/employer

/datum/antagonist/colony/recruiter/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/// Factions in this round that take soldiers, other than the one they are in themselves.
/datum/antagonist/colony/recruiter/proc/possible_employers(mob/living/carbon/human/candidate)
	. = list()
	for(var/faction in GLOB.enlistment_offers)
		if(faction != candidate.get_true_faction() && (faction in SSticker.mode?.human_factions))
			. += faction

/datum/antagonist/colony/recruiter/on_gain()
	if(!employer)
		var/list/employers = possible_employers(owner.current)
		employer = length(employers) ? pick(employers) : FACTION_SOM
	crime_details = "Somebody here signs people up to fight for [employer]."
	briefing = list(
		"<b>[employer]</b> pays you to find it soldiers here..",
		"Use one of your enlistment forms on somebody to offer them the job. If they sign, they fight for [employer] from then on, and get a bag with a uniform, a headset and a gun.",
		"You may promise them anything. Nobody has to sign.",
	)
	return ..()

/datum/antagonist/colony/recruiter/make_objectives()
	var/datum/objective/colony/enlist/goal = add_objective(/datum/objective/colony/enlist)
	goal.explanation_text = "Sign up [goal.target_amount] people as soldiers of [employer]."
	add_objective(/datum/objective/colony/survive)

/datum/antagonist/colony/recruiter/give_gear()
	var/obj/item/enlistment_forms/forms = new(get_turf(owner.current))
	forms.faction = employer
	forms.name = "[employer] enlistment forms"
	give_item(forms)

/datum/antagonist/colony/recruiter/antag_panel_data()
	return "[..()]. Recruits for [employer]."

/datum/objective/colony/enlist
	name = "sign up soldiers"
	target_amount = 3

/obj/item/enlistment_forms
	name = "enlistment forms"
	desc = "A pad of contracts with a dotted line at the bottom of each."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "paper_words"
	w_class = WEIGHT_CLASS_TINY
	/// Who the contracts are with.
	faction = FACTION_SOM
	/// Contracts left on the pad.
	var/forms_left = 10
	/// Whether somebody is reading one.
	var/asking = FALSE
	/// Minds of the people who refused, and when they can be asked again. The same for every pad of forms.
	var/static/list/refused = list()

/obj/item/enlistment_forms/examine(mob/user)
	. = ..()
	. += span_notice("[forms_left] left. Whoever signs one becomes a soldier of [faction].")

/obj/item/enlistment_forms/proc/can_enlist(mob/living/carbon/human/person, mob/living/user)
	if(!ishuman(person) || !person.ckey || !person.mind || person.stat != CONSCIOUS)
		balloon_alert(user, "can't sign!")
	else if(!user.mind?.has_antag_datum(/datum/antagonist/colony/recruiter))
		balloon_alert(user, "you can't hire anybody!")
	else if(person.get_true_faction() == faction)
		balloon_alert(user, "already fights for them!")
	else if(issynth(person) || istype(person.job, /datum/job/clf))
		balloon_alert(user, "not wanted as a soldier!")
	else if(forms_left < 1)
		balloon_alert(user, "no forms left!")
	else
		return TRUE
	return FALSE

/obj/item/enlistment_forms/attack(mob/living/carbon/human/person, mob/living/user)
	if(asking || person == user || !can_enlist(person, user))
		return TRUE
	var/datum/mind/asked = person.mind
	if(world.time < refused[asked])
		balloon_alert(user, "already refused!")
		return TRUE
	refused[asked] = world.time + ENLIST_ASK_AGAIN_DELAY // Closing the window is a no as well.
	asking = TRUE
	user.visible_message(span_notice("[user] shows [person] a form."), span_notice("You offer [person] a contract with [faction]."), vision_distance = 3)
	var/answer = tgui_alert(person, "[user] offers you a contract as a soldier of [faction]. If you sign, you leave your own faction and fight for them for the rest of the round.", "Enlistment", list("Sign", "Refuse"), 30 SECONDS)
	asking = FALSE
	if(QDELETED(src) || QDELETED(person) || QDELETED(user) || person.mind != asked)
		return TRUE
	if(answer != "Sign")
		to_chat(user, span_warning("[person] doesn't sign."))
		return TRUE
	refused -= asked
	if(loc != user || !user.Adjacent(person) || !can_enlist(person, user))
		to_chat(person, span_warning("The form is out of reach."))
		return TRUE
	forms_left--
	playsound(src, 'sound/items/write1.ogg', 20, TRUE)
	enlist_soldier(person, faction)
	var/datum/antagonist/colony/recruiter/role = user.mind.has_antag_datum(/datum/antagonist/colony/recruiter)
	var/datum/objective/colony/enlist/goal = locate() in role.objectives
	goal?.add_progress()
	role.add_to_record("[person.real_name] has been seen with [faction].")
	log_game("[key_name(user)] signed [key_name(person)] up for [faction].")
	message_admins("[ADMIN_TPMONTY(user)] signed [ADMIN_TPMONTY(person)] up for [faction].")
	return TRUE

/// Makes somebody an ordinary soldier of a faction, with a bag of basic kit.
/proc/enlist_soldier(mob/living/carbon/human/person, faction)
	var/list/offer = GLOB.enlistment_offers[faction]
	var/datum/job/job = SSjob.GetJobType(offer?["job"])
	if(!job)
		return FALSE
	var/obj/item/card/id/card = person.get_idcard()
	person.job = job
	person.comm_title = job.comm_title
	person.cover_title = null
	person.set_skills(getSkillsType(job.return_skills_type()))
	if(islist(job.job_traits))
		person.add_traits(job.job_traits, INNATE_TRAIT)
	if(card)
		card.access |= job.access
		card.assignment = job.title
		card.rank = job.title
		card.paygrade = job.paygrade
		card.update_label()
	change_human_faction(person, faction)
	var/obj/item/storage/backpack/satchel/norm/bag = new(get_turf(person))
	bag.name = "[GLOB.faction_to_acronym[faction]] kit bag"
	for(var/item_type in offer["kit"])
		new item_type(bag)
	if(!person.put_in_hands(bag))
		to_chat(person, span_notice("Your kit bag is at your feet."))
	to_chat(person, "<div class='boxed_message'><b>[span_role_header("You are a [job.title] of [faction] now.")]</b><br>Put on the headset in your kit bag to hear from your new comrades. Your old faction isn't your friend any more.</div>")
	return TRUE

#undef ENLIST_ASK_AGAIN_DELAY
