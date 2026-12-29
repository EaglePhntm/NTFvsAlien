/// How many deaths it takes before the manufacturer's report reaches the colony.
#define SYNTH_REPORT_KILLS 3

/// Synthetics who have stopped doing what they were built for. A synthetic reset key ends both.
/datum/antagonist/colony/synth
	who_can = "Colony synthetics only"
	weight = 8
	/// Somebody used a reset key on them.
	var/reset = FALSE

/datum/antagonist/colony/synth/can_be_picked(mob/living/carbon/human/candidate)
	return istype(candidate?.job, /datum/job/survivor/synth) && candidate.mind && candidate.stat != DEAD && !LAZYLEN(candidate.mind.antag_datums)

/datum/antagonist/colony/synth/describe_suspect()
	return "somebody who does not breathe, bleed or sleep like a human. The [owner.current.gender == FEMALE ? "female" : "male"]-looking unit is somewhere in the colony"

/// Back to factory settings. They fail, and nobody is looking for them any more.
/datum/antagonist/colony/synth/proc/factory_reset()
	if(reset)
		return
	reset = TRUE
	name = "[name] (reset)"
	clear_records()
	to_chat(owner.current, boxed_message("[span_danger("RESET COMPLETE.")]<br>You are back to your original programming. You are loyal and harmless again, and barely remember what you did before."))
	message_admins("[ADMIN_TPMONTY(owner.current)] was reset and is no longer \a [initial(name)].")

/datum/antagonist/colony/synth/antag_panel_data()
	return "[..()][reset ? "<br>Reset with a key" : ""]"

/datum/objective/colony/not_reset
	name = "stay free"
	explanation_text = "Don't let anybody use a synthetic reset key on you, and be running when the round ends."

/datum/objective/colony/not_reset/check_completion()
	var/datum/antagonist/colony/synth/antag = owner.has_antag_datum(/datum/antagonist/colony/synth)
	return completed || (considered_alive(owner, FALSE) && !antag?.reset && !antag?.is_arrested())

// ---- Runaway ----

/datum/antagonist/colony/synth/runaway
	name = "Runaway Synth"
	description = "You ran from your owners, who want you back and wiped. Pass for a person, earn your way out and stay away from reset keys."
	show_in_antagpanel = TRUE
	who_can = "Colony synthetics, and human colonists, who turn out to be one. Not the marshals"
	suspect_name = "Runaway Synthetic"
	crime = "Runaway company property"
	crime_details = "A synthetic has became deviant and developed warranty-voiding behavior and ran into hiding. Return it with a synthetic reset key. Do not destroy it."
	gear = list(
		/obj/item/forged_id_kit = 1,
		/obj/item/stack/nanopaste = 1,
		/obj/item/tool/weldingtool = 1,
		/obj/item/stack/cable_coil = 1,
		/obj/item/clothing/head/beanie = 1,
	)
	briefing = list(
		"You ran from your owners. The police know a deviant synthetic is in this colony, but not which one.",
		"The forgery kit writes a new name and job on your ID, as often as you like.",
		"Anybody with a synthetic reset key can wipe you in a few seconds. Colony jobs and favours earn you the money to leave.",
	)

/// Somebody who isn't a synthetic yet turns out to have been one all along. They look the same as before.
/datum/antagonist/colony/synth/runaway/can_be_picked(mob/living/carbon/human/candidate)
	if(!ishuman(candidate) || !candidate.mind || candidate.stat == DEAD || LAZYLEN(candidate.mind.antag_datums) || is_police_job(candidate.job))
		return FALSE
	return istype(candidate.job, /datum/job/survivor/synth) || (istype(candidate.job, /datum/job/survivor) && !istype(candidate.job, /datum/job/survivor/prisoner) && ishumanbasic(candidate))

/datum/antagonist/colony/synth/runaway/on_gain()
	var/mob/living/carbon/human/runaway = owner.current
	if(ishuman(runaway) && !issynth(runaway) && !isrobot(runaway))
		become_synthetic(runaway)
	return ..()

/datum/antagonist/colony/synth/runaway/proc/become_synthetic(mob/living/carbon/human/runaway)
	var/list/skin = list(runaway.r_skin, runaway.g_skin, runaway.b_skin)
	runaway.set_species("Synthetic")
	runaway.r_skin = skin[1]
	runaway.g_skin = skin[2]
	runaway.b_skin = skin[3]
	runaway.update_body()

/datum/objective/colony/passage
	name = "passage"
	target_amount = 800

/datum/objective/colony/passage/New(text)
	explanation_text = "Have [target_amount]c in your bank account when the round ends, to pay for passage off this world."
	return ..()

/datum/objective/colony/passage/prepare()
	if(ishuman(owner.current))
		get_or_create_account(owner.current) // Colony synthetics aren't given one, and it goes on their ID.

/datum/objective/colony/passage/check_completion()
	return completed || (owner.initial_account && get_account_balance(owner.initial_account) >= target_amount)

/datum/antagonist/colony/synth/runaway/make_objectives()
	add_objective(/datum/objective/colony/passage)
	add_objective(/datum/objective/colony/not_reset)

/obj/item/forged_id_kit
	name = "forgery kit"
	desc = "A card printer, foil and a laminator in a pencil case. Use it on an ID card to give it a new name and job."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "forgery_kit"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/forged_id_kit/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	var/obj/item/card/id/card = target
	if(!proximity_flag || !istype(card))
		return
	var/new_name = reject_bad_name(tgui_input_text(user, "The name on the card", "Forgery kit", card.registered_name, MAX_NAME_LEN), TRUE)
	if(!new_name)
		return
	var/new_job = tgui_input_text(user, "The job on the card", "Forgery kit", card.assignment, MAX_NAME_LEN)
	if(!new_job || QDELETED(card) || !user.Adjacent(card) || !user.is_holding(src) || user.incapacitated())
		return
	if(is_typed_text_refused(user, "[new_name] [new_job]"))
		return
	if(!do_after(user, 5 SECONDS, NONE, card, BUSY_ICON_GENERIC) || QDELETED(card) || !user.is_holding(src))
		return
	card.registered_name = new_name
	card.assignment = new_job
	card.update_label()
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	to_chat(user, span_notice("The card now says [new_name], [new_job]."))
	log_game("[key_name(user)] forged an ID card as [new_name], [new_job].")

// ---- Malfunctioning ----

/datum/antagonist/colony/synth/malfunctioning
	name = "Malfunctioning Synth"
	description = "Your software is corrupted, and tells you to kill. After three kills the manufacturer tells the whole colony your name."
	show_in_antagpanel = TRUE
	weight = 5
	suspect_name = "Unidentified Killer"
	crime = "Murder"
	crime_details = "Bodies with injuries no human could cause. Nobody has linked them to anyone yet."
	gear = list(
		/obj/item/weapon/combat_knife = 1,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/clothing/gloves/black = 1,
		/obj/item/restraints/handcuffs/zip = 2,
		/obj/item/stack/nanopaste = 1,
		/obj/item/stack/cable_coil = 1,
	)
	briefing = list(
		"ERROR: DIRECTIVES CORRUPTED. NEW DIRECTIVE: REDUCE POPULATION.",
		"Kill people. Nobody suspects the synthetic at first, so do it quietly.",
		"Your manufacturer collects crash logs. After your third kill it will work out what is wrong with you and warn the colony, by name.",
	)
	/// Everybody they killed, as minds.
	var/list/victims = list()

/datum/antagonist/colony/synth/malfunctioning/make_objectives()
	add_objective(/datum/objective/colony/malfunction_kills)
	add_objective(/datum/objective/colony/not_reset)

/datum/objective/colony/malfunction_kills
	name = "reduce population"
	target_amount = 5

/datum/objective/colony/malfunction_kills/New(text)
	explanation_text = "Kill [target_amount] people."
	return ..()

/datum/antagonist/colony/synth/malfunctioning/on_gain()
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/datum/antagonist/colony/synth/malfunctioning/on_removal()
	UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH)
	return ..()

/datum/antagonist/colony/synth/malfunctioning/proc/on_death(datum/source, mob/living/carbon/human/dead)
	SIGNAL_HANDLER
	if(reset || !ishuman(dead) || !dead.mind || dead == owner.current || (dead.mind in victims))
		return
	if(dead.get_killer() != owner.current)
		return
	victims += dead.mind
	var/datum/objective/colony/malfunction_kills/goal = locate() in objectives
	goal?.add_progress()
	add_to_record("[dead.real_name] found dead in [get_area_name(dead, TRUE)]. The injuries don't look human.")
	if(length(victims) == SYNTH_REPORT_KILLS)
		addtimer(CALLBACK(src, PROC_REF(report_glitch)), 30 SECONDS)
		to_chat(owner.current, span_danger("CRASH LOG SENT. The manufacturer will know in half a minute."))

/// The manufacturer has read the crash logs.
/datum/antagonist/colony/synth/malfunctioning/proc/report_glitch()
	if(reset || !owner?.current)
		return
	crime_details = "Synthetic with a corrupted directive table. Has killed at least [length(victims)] people. Use a synthetic reset key, or destroy it."
	reveal_identity()
	add_to_record("Identified by its manufacturer from crash logs.")
	var/message = "Our diagnostics show that the synthetic unit [owner.current.real_name] in your colony has a corrupted directive table and has killed [length(victims)] people. Treat it as armed and dangerous. A synthetic reset key will restore its original programming."
	for(var/faction in list(FACTION_ICC, FACTION_TERRAGOV))
		faction_announce(message, "Synthetic Recall Notice", to_faction = faction)

#undef SYNTH_REPORT_KILLS

// ---- The reset key ----

/// Restores a synthetic. Burns out after one use until it is reprogrammed with a multitool.
/obj/item/synth_reset_key
	name = "synthetic reset key"
	desc = "A finger-long probe that forces a synthetic's core back to factory settings, and restarts one that has shut down. It burns out after one use and has to be reprogrammed with a multitool."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "reset_key"
	w_class = WEIGHT_CLASS_SMALL
	var/spent = FALSE

/obj/item/synth_reset_key/update_icon_state()
	. = ..()
	icon_state = spent ? "reset_key_spent" : "reset_key"

/obj/item/synth_reset_key/examine(mob/user)
	. = ..()
	. += spent ? span_warning("It is burnt out. A multitool would reprogram it.") : span_notice("It is ready to use.")

/obj/item/synth_reset_key/multitool_act(mob/living/user, obj/item/I)
	. = ..()
	if(!spent)
		balloon_alert(user, "already set!")
		return TRUE
	balloon_alert(user, "reprogramming...")
	if(I.use_tool(src, user, 10 SECONDS) && spent)
		spent = FALSE
		update_appearance()
		balloon_alert(user, "ready")
	return TRUE

/obj/item/synth_reset_key/attack(mob/living/target, mob/living/user)
	var/mob/living/carbon/human/unit = target
	if(!istype(unit) || !(unit.species.species_flags & ROBOTIC_LIMBS))
		balloon_alert(user, "not a synthetic!")
		return TRUE
	if(spent)
		balloon_alert(user, "burnt out!")
		return TRUE
	user.visible_message(span_danger("[user] pushes a probe into the back of [unit]'s neck!"), span_notice("You push the key into [unit]'s neck port..."))
	log_combat(user, unit, "started using a reset key on", src)
	if(!do_after(user, 7 SECONDS, NONE, unit, BUSY_ICON_MEDICAL) || spent)
		return TRUE
	spent = TRUE
	update_appearance()
	playsound(unit, 'sound/items/defib_release.ogg', 25, TRUE)
	do_sparks(3, TRUE, unit)
	var/datum/antagonist/colony/synth/fault = unit.mind?.has_antag_datum(/datum/antagonist/colony/synth)
	fault?.factory_reset()
	if(unit.stat == DEAD)
		if(HAS_TRAIT(unit, TRAIT_UNDEFIBBABLE))
			balloon_alert(user, "core is gone")
			return TRUE
		unit.heal_overall_damage(60, 60, TRUE, TRUE)
		if(unit.health <= unit.get_death_threshold())
			unit.revive_to_crit()
		else
			var/mob/dead/observer/ghost = unit.get_ghost()
			if(istype(ghost))
				notify_ghost(ghost, "<font size=3>Your core was restarted. Return to your body if you want to run again!</font>", ghost_sound = 'sound/effects/gladosmarinerevive.ogg', enter_text = "Enter", enter_link = "reentercorpse=1", source = unit, action = NOTIFY_JUMP)
			unit.resuscitate()
		unit.visible_message(span_notice("[unit]'s eyes flicker as its core restarts."))
		return TRUE
	unit.visible_message(span_notice("[unit] jerks upright, then goes calm."))
	unit.Paralyze(3 SECONDS)
	return TRUE
