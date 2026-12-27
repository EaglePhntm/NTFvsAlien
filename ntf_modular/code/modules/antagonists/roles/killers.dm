// ---- Serial killer ----

/datum/antagonist/colony/serial_killer
	name = "Serial Killer"
	description = "Kill people one at a time and leave a calling card on each body, without being recognised."
	who_can = "Any colony or faction job outside command and the police"
	show_in_antagpanel = TRUE
	weight = 6
	suspect_name = "Unidentified Serial Killer"
	crime = "Murder"
	crime_details = "Wanted for a series of murders on other colonies. The killer leaves a playing card on each body."
	gear = list(
		/obj/item/tool/kitchen/knife/butcher = 1,
		/obj/item/calling_card = 4,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/clothing/gloves/black = 1,
		/obj/item/reagent_containers/hypospray/autoinjector/sleeptoxin = 1,
	)
	briefing = list(
		"You have done this before, on other colonies. The police know of you, but not who you are.",
		"Kill people yourself, one at a time, then press a calling card on the body. Only victims who carry your card count.",
		"Take your time. Get to know people, and get them alone.",
	)

/datum/antagonist/colony/serial_killer/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && !(candidate.job.job_flags & JOB_FLAG_ISCOMMAND)

/datum/antagonist/colony/serial_killer/make_objectives()
	add_objective(/datum/objective/colony/signed_kills)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/signed_kills
	name = "signed kills"
	target_amount = 3
	/// The minds of the dead, so nobody counts twice.
	var/list/victims = list()

/datum/objective/colony/signed_kills/New(text)
	explanation_text = "Kill [target_amount] people and leave your calling card on their bodies."
	return ..()

/obj/item/calling_card
	name = "black playing card"
	desc = "The queen of spades, with the eyes scratched out."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "calling_card"
	w_class = WEIGHT_CLASS_TINY

/obj/item/calling_card/attack(mob/living/target, mob/living/user)
	var/mob/living/carbon/human/body = target
	if(!istype(body))
		return ..()
	var/datum/antagonist/colony/serial_killer/killer = user.mind?.has_antag_datum(/datum/antagonist/colony/serial_killer)
	if(!killer)
		return ..()
	if(body.stat != DEAD)
		balloon_alert(user, "still breathing!")
		return TRUE
	var/datum/objective/colony/signed_kills/goal = locate() in killer.objectives
	if(body.get_killer() != user || (body.mind && (body.mind in goal?.victims)))
		balloon_alert(user, "not your work!")
		return TRUE
	if(!do_after(user, 3 SECONDS, NONE, body, BUSY_ICON_HOSTILE) || !user.is_holding(src) || (body.mind && (body.mind in goal?.victims)))
		return TRUE
	if(body.mind)
		goal?.victims += body.mind
	user.temporarilyRemoveItemFromInventory(src)
	forceMove(get_turf(body))
	name = "bloodstained playing card"
	desc = "The queen of spades, with the eyes scratched out. It was left on the body of [body.real_name]."
	to_chat(user, span_notice("You tuck the card under [body]'s hand."))
	goal?.add_progress()
	killer.add_to_record("[body.real_name] found dead in [get_area_name(body, TRUE)] with a black playing card.")
	return TRUE

// ---- Kidnapper ----

/datum/antagonist/colony/kidnapper
	name = "Kidnapper"
	description = "Take one person alive, hold them at your hideout and make your demands over the radio."
	show_in_antagpanel = TRUE
	weight = 8
	suspect_name = "Unidentified Kidnapper"
	crime = "Kidnapping"
	crime_details = "Suspected of planning an abduction in the colony. Has done it before."
	gear = list(
		/obj/item/restraints/handcuffs/zip = 3,
		/obj/item/weapon/baton/nolock = 3,
		/obj/item/weapon/gun/energy/taser = 1,
		/obj/item/cell/lasgun/taser = 1,
		/obj/item/clothing/head/head_sack = 1,
		/obj/item/clothing/head/head_sack/light = 1,
		/obj/item/reagent_containers/hypospray/autoinjector/sleeptoxin = 2,
		/obj/item/hideout_kit = 1,
		/obj/item/ransom_radio = 1,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/explosive/grenade/smokebomb = 1,
	)
	briefing = list(
		"You are a kidnapper by trade, you kidnap people for ransom or whatever else you wish to do.",
		"Lay out your hideout kit somewhere nobody goes. While your victim is alive and tied up next to it, the clock runs for your objective.",
		"The voice changer reaches every civilian radio without giving you away. Use it to make your demands if you wish.",
		"You may want to find a gun to protect yourself if things go bad, though."
	)

/datum/antagonist/colony/kidnapper/make_objectives()
	add_objective(/datum/objective/colony/hold_hostage)
	add_objective(/datum/objective/colony/ransom)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/hold_hostage
	name = "hold hostage"
	/// Seconds they have to be held.
	target_amount = 300
	explanation_text = "Hold somebody, tied up and alive, at your hideout for 5 minutes."

/datum/objective/colony/hold_hostage/prepare()
	var/datum/antagonist/colony/antag = owner.has_antag_datum(/datum/antagonist/colony)
	var/mob/living/carbon/human/victim = antag?.pick_victim()
	if(!victim)
		return
	watch(victim)
	explanation_text = "Hold [victim.real_name], the [victim.job.title], tied up and alive at your hideout for 5 minutes."

/datum/objective/colony/hold_hostage/watch(mob/living/carbon/human/person)
	if(watched)
		UnregisterSignal(watched, COMSIG_MOB_DEATH)
	. = ..()
	if(watched)
		RegisterSignal(watched, COMSIG_MOB_DEATH, PROC_REF(on_victim_death))

/datum/objective/colony/hold_hostage/proc/on_victim_death(datum/source)
	SIGNAL_HANDLER
	addtimer(CALLBACK(src, PROC_REF(replace_victim)), 5 MINUTES, TIMER_UNIQUE|TIMER_OVERRIDE)

/// Picks somebody else if the victim wasn't revived.
/datum/objective/colony/hold_hostage/proc/replace_victim()
	if(watched?.stat != DEAD || check_completion())
		return
	var/dead_name = watched.real_name
	watch(null)
	retarget(dead_name)

/datum/objective/colony/ransom
	name = "ransom"
	explanation_text = "Make your demands over the voice changer while you hold a hostage."

/obj/item/hideout_kit
	name = "rolled-up blanket"
	desc = "A blanket with a chain and a padlock wrapped up in it. Use it in your hand to lay it out."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "hideout_kit"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/hideout_kit/attack_self(mob/user)
	. = ..()
	var/turf/here = get_turf(user)
	if(!isopenturf(here) || (locate(/obj/structure/hideout) in here))
		balloon_alert(user, "no room!")
		return
	if(!do_after(user, 4 SECONDS, NONE, here, BUSY_ICON_BUILD) || !user.is_holding(src) || (locate(/obj/structure/hideout) in here))
		return
	var/obj/structure/hideout/hideout = new(here)
	hideout.keeper = WEAKREF(user.mind)
	qdel(src)

/// Where a kidnapper keeps people. Counts the time a hostage spends here.
/obj/structure/hideout
	name = "blanket and chain"
	desc = "A dirty blanket on the floor, and a chain with a padlock."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "hideout"
	anchored = TRUE
	density = FALSE
	layer = LOW_OBJ_LAYER
	var/datum/weakref/keeper

/obj/structure/hideout/Initialize(mapload)
	. = ..()
	START_PROCESSING(SSslowprocess, src)

/obj/structure/hideout/Destroy()
	STOP_PROCESSING(SSslowprocess, src)
	return ..()

/obj/structure/hideout/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_GENERIC) || QDELETED(src))
		return
	var/obj/item/hideout_kit/kit = new(get_turf(src))
	user.put_in_hands(kit)
	qdel(src)
	return TRUE

/obj/structure/hideout/process(seconds_per_tick)
	var/datum/mind/keeper_mind = keeper?.resolve()
	var/datum/antagonist/colony/kidnapper/kidnapper = keeper_mind?.has_antag_datum(/datum/antagonist/colony/kidnapper)
	var/datum/objective/colony/hold_hostage/goal = kidnapper ? (locate(/datum/objective/colony/hold_hostage) in kidnapper.objectives) : null
	if(!goal || goal.progress >= goal.target_amount || !get_hostage(goal))
		return
	var/before = goal.progress
	goal.progress = min(goal.progress + seconds_per_tick, goal.target_amount)
	if(goal.progress >= goal.target_amount)
		to_chat(keeper_mind.current, span_greentext("Objective done: [goal.explanation_text] What happens to them now is up to you."))
	else if(before == 0)
		to_chat(keeper_mind.current, span_notice("Your hostage is at the hideout."))
		kidnapper.add_to_record("Somebody has been abducted.")
	else if(FLOOR(before / 60, 1) != FLOOR(goal.progress / 60, 1))
		to_chat(keeper_mind.current, span_notice("[FLOOR(goal.progress / 60, 1)] of [goal.target_amount / 60] minutes."))

/// The hostage held here, or null: anybody the goal accepts, alive and tied up within two steps.
/obj/structure/hideout/proc/get_hostage(datum/objective/colony/hold_hostage/goal)
	for(var/mob/living/carbon/human/captive in range(2, src))
		if(captive.stat == DEAD || !captive.handcuffed || !captive.mind || captive.mind == goal.owner)
			continue
		if(!goal.target || captive.mind == goal.target)
			return captive
	return null

/obj/item/ransom_radio
	name = "voice changer"
	desc = "A radio handset with a toy voice changer glued to it. Use it in your hand to speak on every civilian radio in a distorted voice."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "voice_changer"
	w_class = WEIGHT_CLASS_SMALL
	COOLDOWN_DECLARE(next_message)

/obj/item/ransom_radio/attack_self(mob/user)
	. = ..()
	if(!COOLDOWN_FINISHED(src, next_message))
		balloon_alert(user, "still cooling down!")
		return
	var/message = tgui_input_text(user, "What do you say?", "Voice changer", max_length = 200)
	if(!message || QDELETED(src) || !user.is_holding(src) || user.incapacitated() || !COOLDOWN_FINISHED(src, next_message))
		return
	var/mob/living/speaker = user
	if(!istype(speaker) || !speaker.can_speak_basic(message) || is_typed_text_refused(user, message))
		return
	COOLDOWN_START(src, next_message, 30 SECONDS)
	broadcast_anonymously(message, "Distorted Voice")
	log_game("[key_name(user)] used a voice changer to say: [message]")
	var/datum/antagonist/colony/kidnapper/kidnapper = user.mind?.has_antag_datum(/datum/antagonist/colony/kidnapper)
	var/datum/objective/colony/hold_hostage/hostage_goal = kidnapper ? (locate(/datum/objective/colony/hold_hostage) in kidnapper.objectives) : null
	var/datum/objective/colony/ransom/goal = kidnapper ? (locate(/datum/objective/colony/ransom) in kidnapper.objectives) : null
	if(hostage_goal?.progress)
		goal?.add_progress()

// ---- Vigilante ----

/datum/antagonist/colony/vigilante
	name = "Vigilante"
	description = "Work out who the colony's other antagonists are, and see them dead or in prison."
	show_in_antagpanel = TRUE
	weight = 8
	suspect_name = "Unidentified Vigilante"
	crime = "Assault"
	crime_details = "Suspected of causing excessive harm to criminals before the police could get to them. Extremely persistent."
	gear = list(
		/obj/item/case_file = 1,
		/obj/item/weapon/telebaton = 1,
		/obj/item/restraints/handcuffs/zip = 3,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/synth_reset_key = 1,
	)
	briefing = list(
		"There are criminals in this colony, and you are going to find them. The police are looking for you too.",
		"Your case file holds everything the police know about their unknown suspects. Use it on somebody to compare them with it.",
		"Once you have identified somebody, make sure they end up in a cell or a coffin. Let justice be done.",
	)

/// There has to be somebody to hunt, so the roll never makes them the first.
/datum/antagonist/colony/vigilante/can_be_picked(mob/living/carbon/human/candidate)
	if(!..())
		return FALSE
	for(var/datum/antagonist/colony/antag in GLOB.antagonists)
		if(antag.owner?.current)
			return TRUE
	return FALSE

/datum/antagonist/colony/vigilante/make_objectives()
	add_objective(/datum/objective/colony/justice)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/justice
	name = "justice"
	target_amount = 2
	explanation_text = "Identify the colony's criminals with your case file and see them dead or in prison: two of them, or all if there are fewer. Those wanted by name need no identifying."
	/// The antagonists they found out, as minds.
	var/list/identified = list()

/datum/objective/colony/justice/check_completion()
	if(completed)
		return TRUE
	var/others = 0
	var/punished = 0
	for(var/datum/antagonist/colony/antag in GLOB.antagonists)
		if(!antag.owner || antag.owner == owner)
			continue
		// Those wanted by name need no identifying.
		var/known = (antag.owner in identified) || antag.wanted == ANTAG_WANTED_NAMED
		// Whoever left before being found out can't be brought to justice.
		if(!known && !antag.owner.current)
			continue
		others++
		if(!known)
			continue
		if(!antag.owner.current || antag.owner.current.stat == DEAD || antag.is_arrested())
			punished++
	return punished >= max(1, min(target_amount, others))

/obj/item/case_file
	name = "case file"
	desc = "A folder of stolen police reports, fingerprint powder and swabs. Read it in your hand, or use it on somebody to compare them with the suspects in it."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "folder_red"
	w_class = WEIGHT_CLASS_SMALL
	COOLDOWN_DECLARE(next_swab)

/// The antagonists the police want without knowing who they are.
/obj/item/case_file/proc/open_cases()
	. = list()
	for(var/datum/antagonist/colony/antag in GLOB.antagonists)
		if(antag.owner && antag.general_record && antag.security_record)
			. += antag

/obj/item/case_file/attack_self(mob/user)
	. = ..()
	var/list/lines = list("<b>Open cases</b>")
	for(var/datum/antagonist/colony/antag AS in open_cases())
		if(antag.owner == user.mind)
			continue
		var/list/fields = antag.security_record.fields
		lines += "<b>[fields["name"]]</b> - [fields["ma_crim"]]. [fields["ma_crim_d"]]<br>[fields["notes"]]"
	if(length(lines) == 1)
		lines += "Nobody. The colony is clean, for now."
	to_chat(user, boxed_message(lines.Join("<br><br>")))

/obj/item/case_file/attack(mob/living/target, mob/living/user)
	var/mob/living/carbon/human/person = target
	if(!istype(person) || person == user)
		return ..()
	if(!COOLDOWN_FINISHED(src, next_swab))
		balloon_alert(user, "swab still drying!")
		return TRUE
	user.visible_message(span_notice("[user] dabs at [person]'s sleeve with a swab."), span_notice("You take a swab from [person]'s sleeve..."))
	if(!do_after(user, 5 SECONDS, NONE, person, BUSY_ICON_GENERIC) || !user.is_holding(src) || !COOLDOWN_FINISHED(src, next_swab))
		return TRUE
	COOLDOWN_START(src, next_swab, 45 SECONDS)
	for(var/datum/antagonist/colony/antag AS in open_cases())
		if(antag.owner != person.mind)
			continue
		to_chat(user, span_boldwarning("It matches. [person] is the [antag.suspect_name] from the file."))
		var/datum/antagonist/colony/vigilante/vigilante = user.mind?.has_antag_datum(/datum/antagonist/colony/vigilante)
		var/datum/objective/colony/justice/goal = vigilante ? (locate(/datum/objective/colony/justice) in vigilante.objectives) : null
		if(goal)
			goal.identified |= person.mind
		return TRUE
	to_chat(user, span_notice("No match. [person] isn't anybody in your file."))
	return TRUE
