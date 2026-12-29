/// The share of the colonists who have to sign, and the fewest signatures it ever takes.
#define SIGNATURE_SHARE 0.4
#define MIN_SIGNATURES 3
/// How long somebody who refused or didn't answer is left alone.
#define PETITION_ASK_AGAIN_DELAY (5 MINUTES)

/datum/antagonist/colony/strike_organizer
	name = "Strike Organizer"
	description = "Get enough people to sign your petition, by asking or by force, and call a strike that stops all purchases and exports. This is completely illegal however."
	show_in_antagpanel = TRUE
	weight = 9
	who_can = "Colonists only, except marshals"
	suspect_name = "Unidentified Agitator"
	crime = "Incitement"
	crime_details = "Somebody is going around with a petition for a general strike. This is completely unlawful and will seriously damage the colony and government."
	gear = list(
		/obj/item/strike_petition = 1,
		/obj/item/tool/pen = 1,
		/obj/item/weapon/baseballbat = 1,
		/obj/item/clothing/mask/bandanna/black = 1,
	)
	briefing = list(
		"The people who do the work here have had enough, and you are the one who will say so.",
		"Hold your petition out to people by using it on them, or leave it with them. When it has enough signatures, use it in your hand to call the strike: all purchases and exports stop, for every faction, for 20 minutes.",
		"Colonists who sign become strikers, and will stand by you. The more colonists there are, the more signatures it takes. How you get them to sign is your business. Some people only listen to a baseball bat.",
	)

/datum/antagonist/colony/strike_organizer/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/strike_organizer/make_objectives()
	add_objective(/datum/objective/colony/call_strike)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/call_strike
	name = "call a strike"
	explanation_text = "Fill your petition with signatures and call the strike."

/obj/item/strike_petition
	name = "strike petition"
	desc = "A sheet of paper with a long list of complaints, and lines below for people to sign."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "paper_words"
	w_class = WEIGHT_CLASS_TINY
	/// Who signed: mind -> name.
	var/list/signatures = list()
	/// Whether the strike was called with it.
	var/used = FALSE
	/// Minds who are looking at it right now.
	var/list/asking = list()
	/// Minds of the people who refused, and when they can be asked again. The same for every petition.
	var/static/list/refused = list()

/// How many signatures the strike takes. Goes up and down with the number of colonists.
/obj/item/strike_petition/proc/signatures_needed()
	var/colonists = 0
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		if(person.ckey && istype(person.job, /datum/job/survivor) && !is_organizer(person))
			colonists++
	return max(MIN_SIGNATURES, CEILING(colonists * SIGNATURE_SHARE, 1))

/obj/item/strike_petition/examine(mob/user)
	. = ..()
	. += "It has [length(signatures)] of the [signatures_needed()] signatures it takes."
	var/list/names = list()
	for(var/datum/mind/signer AS in signatures)
		names += signatures[signer]
	if(length(names))
		. += "Signed by [english_list(names)]."
	if(used)
		. += "The strike has been called."
	else
		. += span_notice("Use a pen on it to sign.")

/obj/item/strike_petition/proc/is_organizer(mob/user)
	return !!user.mind?.has_antag_datum(/datum/antagonist/colony/strike_organizer)

/// Whether this person's name would be worth something on it. Tells the one holding it if not.
/obj/item/strike_petition/proc/can_sign(mob/living/carbon/human/signer, mob/user)
	if(used)
		balloon_alert(user, "strike already called!")
	else if(!ishuman(signer) || !signer.ckey || !signer.mind || signer.stat != CONSCIOUS)
		balloon_alert(user, "can't sign!")
	else if(is_organizer(signer))
		balloon_alert(user, "your own name won't do!")
	else if(signer.mind in signatures)
		balloon_alert(user, "already signed!")
	else if(!(signer.mind in asking))
		return TRUE
	return FALSE

/obj/item/strike_petition/proc/add_signature(mob/living/carbon/human/signer)
	signatures[signer.mind] = signer.real_name
	playsound(src, 'sound/items/write1.ogg', 20, TRUE)
	signer.visible_message(span_notice("[signer] signs [src]."), span_notice("You sign [src]. That makes [length(signatures)] of [signatures_needed()]."))
	log_game("[key_name(signer)] signed the strike petition ([length(signatures)]/[signatures_needed()]).")
	if(can_be_striker(signer))
		signer.mind.add_antag_datum(/datum/antagonist/colony/striker)

/// Holding it out to somebody.
/obj/item/strike_petition/attack(mob/living/carbon/human/person, mob/living/user)
	if(person == user || !can_sign(person, user))
		return TRUE
	var/datum/mind/asked = person.mind
	if(world.time < refused[asked])
		balloon_alert(user, "already refused!")
		return TRUE
	refused[asked] = world.time + PETITION_ASK_AGAIN_DELAY // Closing the window is a no as well.
	asking |= asked
	user.visible_message(span_notice("[user] holds out [src] to [person]."), span_notice("You hold out [src] to [person]."))
	var/answer = tgui_alert(person, "[user] wants you to sign a petition. With [signatures_needed()] signatures it stops all purchases and exports in the region for 20 minutes.[can_be_striker(person) ? " If you sign, you're one of the strikers." : ""]", "Strike Petition", list("Sign", "Refuse"), 30 SECONDS)
	asking -= asked
	if(QDELETED(src) || QDELETED(person) || QDELETED(user) || person.mind != asked)
		return TRUE
	if(answer != "Sign")
		user.visible_message(span_notice("[person] doesn't sign [src]."))
		return TRUE
	refused -= asked
	if(loc != user || !user.Adjacent(person) || !can_sign(person, user))
		to_chat(person, span_warning("The petition is out of reach."))
		return TRUE
	add_signature(person)
	return TRUE

/obj/item/strike_petition/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/tool/pen))
		return ..()
	if(can_sign(user, user))
		add_signature(user)
	return TRUE

/obj/item/strike_petition/attack_self(mob/user)
	. = ..()
	if(used)
		balloon_alert(user, "strike already called!")
		return
	if(!is_organizer(user))
		to_chat(user, span_notice("It has [length(signatures)] of the [signatures_needed()] signatures it takes. Use a pen on it to sign."))
		return
	var/needed = signatures_needed()
	if(length(signatures) < needed)
		balloon_alert(user, "[needed - length(signatures)] signature\s short!")
		return
	if(!start_strike())
		balloon_alert(user, "there is a strike already!")
		return
	used = TRUE
	GLOB.strikers.tell("The strike is on!")
	log_game("[key_name(user)] called the strike with [length(signatures)] signatures.")
	message_admins("[ADMIN_TPMONTY(user)] called a strike. Purchases and exports are stopped.")
	var/datum/antagonist/colony/strike_organizer/role = user.mind.has_antag_datum(/datum/antagonist/colony/strike_organizer)
	var/datum/objective/colony/call_strike/goal = locate() in role.objectives
	goal?.add_progress()
	role.add_to_record("The strike was called.")

#undef SIGNATURE_SHARE
#undef MIN_SIGNATURES
#undef PETITION_ASK_AGAIN_DELAY
