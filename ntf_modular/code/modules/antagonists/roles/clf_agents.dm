/// The words that wake the sleepers up. The same for the whole round.
GLOBAL_VAR(clf_code_phrase)

/proc/get_clf_code_phrase()
	if(!GLOB.clf_code_phrase)
		GLOB.clf_code_phrase = "[pick("the river", "the old mine", "my grandmother", "the last train", "the lighthouse", "the harvest")] [pick("sings", "sleeps", "freezes", "waits", "burns", "dances")] [pick("in winter", "at midnight", "under two moons", "when it rains", "before sunrise")]"
	return GLOB.clf_code_phrase

/// Shared by the people the Liberation Force planted among the colonists.
/datum/antagonist/colony/clf
	/// Whether they start out knowing they are with the CLF.
	var/knows_cell = TRUE
	/// Whether they can bring colonists into the cell.
	var/can_recruit = TRUE

/datum/antagonist/colony/clf/apply_innate_effects(mob/living/mob_override)
	var/mob/living/carbon/human/member = mob_override || owner.current
	if(knows_cell && istype(member))
		join_cell(member)

/datum/antagonist/colony/clf/remove_innate_effects(mob/living/mob_override)
	var/mob/living/carbon/human/member = mob_override || owner.current
	if(!istype(member))
		return
	REMOVE_TRAIT(member, TRAIT_CLF, REF(src))
	if(!HAS_TRAIT(member, TRAIT_CLF))
		var/datum/atom_hud/hud = GLOB.huds[DATA_HUD_SQUAD_CLF]
		hud.remove_hud_from(member)
		var/datum/action/innate/clf_recruit/button = locate() in member.actions
		button?.remove_action(member)

/// They can tell who else is in the cell, and find its cache.
/datum/antagonist/colony/clf/proc/join_cell(mob/living/carbon/human/member)
	ADD_TRAIT(member, TRAIT_CLF, REF(src))
	var/datum/atom_hud/hud = GLOB.huds[DATA_HUD_SQUAD_CLF]
	hud.add_hud_to(member)
	if(can_recruit)
		give_clf_recruiting(member)
	get_clf_cache()

// ---- Sleeper ----

/datum/antagonist/colony/clf/sleeper
	name = "CLF Sleeper"
	description = "You are undercover in your position, Once you hear your code phrase near you or over the radio. Then you will be activated."
	who_can = "Any colony or military job outside command and the police"
	show_in_antagpanel = TRUE
	max_count = 2
	weight = 8
	knows_cell = FALSE
	suspect_name = "Unidentified CLF Sleeper"
	crime = "Terrorism"
	crime_details = "An intercepted CLF message mentions a sleeper agent somewhere in the AO or within one of the forces."
	gear = list(/obj/item/sleeper_box = 1)
	briefing = list(
		"You own a locked tin box with equipment you will need once you are activated.",
		"Until you hear the right words, near you or over the radio, live your life as normal and don't draw suspicion. Once you hear them, you will know.",
	)
	var/awake = FALSE
	/// How often the numbers station has called them.
	var/times_called = 0

/datum/antagonist/colony/clf/sleeper/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && !(candidate.job.job_flags & JOB_FLAG_ISCOMMAND)

/datum/antagonist/colony/clf/sleeper/on_gain()
	. = ..()
	// If the cell never says it, a numbers station does in the end.
	addtimer(CALLBACK(src, PROC_REF(numbers_station)), rand(25, 40) MINUTES)

/datum/antagonist/colony/clf/sleeper/apply_innate_effects(mob/living/mob_override)
	. = ..()
	if(!awake)
		RegisterSignal(mob_override || owner.current, COMSIG_MOVABLE_HEAR, PROC_REF(on_hear))

/datum/antagonist/colony/clf/sleeper/remove_innate_effects(mob/living/mob_override)
	. = ..()
	UnregisterSignal(mob_override || owner.current, COMSIG_MOVABLE_HEAR)

/datum/antagonist/colony/clf/sleeper/proc/on_hear(mob/living/source, message, atom/movable/speaker, message_language, raw_message, radio_freq, list/spans, message_mode)
	SIGNAL_HANDLER
	if(awake || speaker == source || source.stat != CONSCIOUS || isdeaf(source))
		return
	if(message_language && !source.has_language(message_language))
		return
	if(findtext(plain_words(raw_message), plain_words(get_clf_code_phrase())))
		INVOKE_ASYNC(src, PROC_REF(wake_up))

/// Lower case and without punctuation, so it doesn't matter how a sentence was typed.
/proc/plain_words(text)
	var/static/regex/punctuation = regex(@"[^a-z0-9 ]", "g")
	var/static/regex/spaces = regex(@" +", "g")
	return spaces.Replace(punctuation.Replace(LOWER_TEXT(text), " "), " ")

/datum/antagonist/colony/clf/sleeper/proc/wake_up()
	if(awake || !owner?.current)
		return
	awake = TRUE
	GLOB.clf_cell.sleepers_woken++
	knows_cell = TRUE
	var/mob/living/carbon/human/agent = owner.current
	UnregisterSignal(agent, COMSIG_MOVABLE_HEAR)
	join_cell(agent)
	agent.flash_act(1, TRUE)
	SEND_SOUND(agent, sound('sound/effects/alert.ogg', volume = 60))
	briefing = list(
		"<b>\"[capitalize(get_clf_code_phrase())].\"</b> You are activated.",
		"You are an agent of the Colonial Liberation Force. It is time to get your gear from the tin box: open it.",
		"You recognise other members when you look at them. The key in the box fits any headset and reaches the cell on [RADIO_TOKEN_CLF].",
	)
	add_objective(/datum/objective/colony/kill_target/authority)
	add_objective(/datum/objective/colony/sabotage/small)
	add_objective(/datum/objective/colony/survive)
	greet()
	message_admins("[ADMIN_TPMONTY(agent)] heard the code phrase and are activated as a CLF sleeper.")

/datum/antagonist/colony/clf/sleeper/proc/numbers_station()
	if(awake || !owner?.current || owner.current.stat == DEAD)
		return
	// They may have been out of range, or without a radio. After three calls it comes back to them on its own.
	if(times_called >= 3)
		wake_up()
		return
	times_called++
	broadcast_anonymously("[rand(10, 99)]. [rand(10, 99)]. [rand(10, 99)]. [capitalize(get_clf_code_phrase())]. [rand(10, 99)]. End.", "Numbers Station")
	addtimer(CALLBACK(src, PROC_REF(numbers_station)), 5 MINUTES)

/datum/antagonist/colony/clf/sleeper/antag_panel_data()
	return "[..()]<br>[awake ? "Awake" : "Asleep"]. The phrase is \"[get_clf_code_phrase()]\"."

/datum/antagonist/colony/clf/sleeper/get_admin_commands()
	. = ..()
	if(!awake)
		.["Wake them up"] = CALLBACK(src, PROC_REF(wake_up))

/// Says something to every radio on a frequency, from nobody in particular.
/proc/broadcast_anonymously(message, voice_name, frequency = FREQ_CIV_GENERAL)
	var/obj/item/radio/anonymous/transmitter = new
	transmitter.set_frequency(frequency)
	transmitter.name = voice_name
	transmitter.talk_into(transmitter, message)
	QDEL_IN(transmitter, 10 SECONDS)

/// Transmits to every radio on its frequency, towers or no towers.
/obj/item/radio/anonymous
	frequency = FREQ_CIV_GENERAL

/obj/item/radio/anonymous/Initialize(mapload)
	. = ..()
	set_frequency(FREQ_CIV_GENERAL)

/obj/item/radio/anonymous/talk_into_impl(atom/movable/talking_movable, message, channel, list/spans, datum/language/language, list/message_mods)
	var/atom/movable/virtualspeaker/speaker = new(null, talking_movable, src)
	var/datum/signal/subspace/vocal/signal = new(src, frequency, speaker, language, message, spans)
	signal.data["compression"] = 0
	signal.transmission_method = TRANSMISSION_SUBSPACE // Received by every radio, not just independent ones.
	signal.levels = list()
	for(var/z in 1 to world.maxz)
		signal.levels += z
	signal.broadcast()

/obj/item/sleeper_box
	name = "old tin box"
	desc = "A dented tin box with a combination lock."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "tin_box"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/sleeper_box/attack_self(mob/user)
	. = ..()
	var/datum/antagonist/colony/clf/sleeper/agent = user.mind?.has_antag_datum(/datum/antagonist/colony/clf/sleeper)
	if(!agent?.awake)
		to_chat(user, span_notice("It is not the time yet..."))
		return
	to_chat(user, span_notice("You open the box. It is time."))
	playsound(src, 'sound/machines/door_open.ogg', 25, TRUE)
	var/turf/here = get_turf(src)
	for(var/item_type in list(/obj/item/weapon/gun/pistol/m1911/custom/specops, /obj/item/ammo_magazine/pistol/m1911, /obj/item/ammo_magazine/pistol/m1911, /obj/item/explosive/grenade/pipe_bomb, /obj/item/sabotage_charge, /obj/item/sabotage_charge, /obj/item/encryptionkey/clf, /obj/item/clf_map))
		new item_type(here)
	qdel(src)

// ---- Saboteur ----

/datum/antagonist/colony/clf/saboteur
	name = "CLF Saboteur"
	description = "You have a job here, but work for the Liberation Force. Turn the colony against the factions that run it: wreck what they depend on, and win people over."
	who_can = "Colonists and military jobs outside command, but no police or Colonial Militia soldiers"
	show_in_antagpanel = TRUE
	weight = 8
	suspect_name = "Unidentified CLF Saboteur"
	crime = "Sabotage"
	crime_details = "Suspected of planting CLF sabotage charges on vital machines. Probably somebody with a job here."
	gear = list(
		/obj/item/sabotage_charge = 5,
		/obj/item/clothing/gloves/insulated = 1,
		/obj/item/tool/multitool = 1,
		/obj/item/tool/wirecutters = 1,
		/obj/item/encryptionkey/clf = 1,
		/obj/item/clf_map = 1,
	)

/datum/antagonist/colony/clf/saboteur/New()
	. = ..()
	briefing = list(
		"You work for the Colonial Liberation Force. The police know there is a saboteur, but not that it is you.",
		"Hurt the factions and win the colonists over, however you see fit. Nobody gave you a list. <b>Recruit to the CLF</b> asks a colonist next to you to join.",
		"Fix a sabotage charge to a power controller, generator, telecomms machine, console or vendor. A minute later the machine is wrecked.",
		"The encryption key fits any headset and reaches the cell on [RADIO_TOKEN_CLF]. Members recognise each other on sight.",
	)

/datum/antagonist/colony/clf/saboteur/can_be_picked(mob/living/carbon/human/candidate)
	if(!..() || (candidate.job.job_flags & JOB_FLAG_ISCOMMAND))
		return FALSE
	return candidate.job.faction != FACTION_ICC || istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/clf/saboteur/on_gain()
	briefing += "Sleeper agents wake up when they hear the words \"[get_clf_code_phrase()]\"."
	return ..()

/// They have no list of goals to pass or fail.
/datum/antagonist/colony/clf/saboteur/roundend_report()
	return printplayer(owner)

/datum/objective/colony/sabotage
	name = "sabotage"
	target_amount = 4

/datum/objective/colony/sabotage/New(text)
	explanation_text = "Wreck [target_amount] machines with sabotage charges."
	return ..()

/datum/objective/colony/sabotage/small
	target_amount = 2

/// What a sabotage charge can be fixed to.
GLOBAL_LIST_INIT(sabotage_targets, typecacheof(list(
	/obj/machinery/power,
	/obj/machinery/telecomms,
	/obj/machinery/computer,
	/obj/machinery/vending,
)))

/obj/item/sabotage_charge
	name = "sabotage charge"
	desc = "A homemade shaped charge, just strong enough to ruin one machine. Use it on a power controller, generator, telecomms machine, console or vendor and get away from it."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "sabotage"
	w_class = WEIGHT_CLASS_TINY
	/// How long until it goes off once it is planted.
	var/fuse = 1 MINUTES

/obj/item/sabotage_charge/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	var/obj/machinery/machine = target
	if(!proximity_flag || !istype(machine))
		return
	if(!is_type_in_typecache(machine, GLOB.sabotage_targets) || (machine.resistance_flags & INDESTRUCTIBLE))
		balloon_alert(user, "wouldn't do anything!")
		return
	if(machine.machine_stat & BROKEN)
		balloon_alert(user, "already broken!")
		return
	if(machine.GetComponent(/datum/component/sabotaged))
		balloon_alert(user, "already rigged!")
		return
	balloon_alert(user, "planting...")
	if(!do_after(user, 6 SECONDS, NONE, machine, BUSY_ICON_HOSTILE) || !user.is_holding(src) || machine.GetComponent(/datum/component/sabotaged))
		return
	balloon_alert(user, "planted, [fuse / 10] seconds")
	log_combat(user, machine, "planted a sabotage charge on")
	machine.AddComponent(/datum/component/sabotaged, user.mind, fuse)
	qdel(src)

/// A charge ticking away on a machine. Wirecutters take it off again.
/datum/component/sabotaged
	var/datum/weakref/planter

/datum/component/sabotaged/Initialize(datum/mind/planted_by, fuse)
	if(!ismachinery(parent))
		return COMPONENT_INCOMPATIBLE
	planter = WEAKREF(planted_by)
	addtimer(CALLBACK(src, PROC_REF(go_off)), fuse)

/datum/component/sabotaged/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(parent, COMSIG_ATOM_ATTACKBY, PROC_REF(on_attackby))

/datum/component/sabotaged/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ATOM_EXAMINE, COMSIG_ATOM_ATTACKBY))

/datum/component/sabotaged/proc/on_examine(datum/source, mob/user, list/details)
	SIGNAL_HANDLER
	details += span_warning("Something is ticking behind it. Wirecutters would stop that.")

/datum/component/sabotaged/proc/on_attackby(datum/source, obj/item/tool, mob/user)
	SIGNAL_HANDLER
	if(!iswirecutter(tool))
		return
	to_chat(user, span_notice("You cut the charge off [parent]."))
	playsound(parent, 'sound/items/wirecutter.ogg', 25, TRUE)
	new /obj/item/sabotage_charge(get_turf(user))
	qdel(src)
	return COMPONENT_NO_AFTERATTACK

/datum/component/sabotaged/proc/go_off()
	var/obj/machinery/machine = parent
	var/datum/mind/planter_mind = planter?.resolve()
	var/datum/antagonist/colony/antag = planter_mind?.has_antag_datum(/datum/antagonist/colony)
	var/datum/objective/colony/sabotage/goal = antag ? (locate(/datum/objective/colony/sabotage) in antag.objectives) : null
	machine.visible_message(span_danger("[machine] bursts in a shower of sparks!"))
	antag?.add_to_record("[capitalize(machine.name)] destroyed in [get_area_name(machine, TRUE)].")
	explosion(get_turf(machine), light_impact_range = 1, flash_range = 1)
	if(!QDELETED(machine))
		machine.machine_stat |= BROKEN
		machine.update_appearance()
	goal?.add_progress()
	if(planter_mind?.current && HAS_TRAIT(planter_mind.current, TRAIT_CLF))
		GLOB.clf_cell.machine_wrecked()
	if(!QDELETED(src))
		qdel(src)

// ---- Veteran ----

/datum/antagonist/colony/clf/veteran
	name = "CLF Veteran"
	description = "You fought for the Liberation Force, and the police know your name. You still have your gun, and a way to reach the cell. You have no way back to a normal life, no choice but to keep running or fighting."
	who_can = "Colonists only, except marshals"
	show_in_antagpanel = TRUE
	weight = 8
	wanted = ANTAG_WANTED_NAMED
	crime = "Terrorism"
	crime_details = "Known member of the Colonial Liberation Force. Armed. Do not approach alone."
	gear = list(
		/obj/item/weapon/gun/smg/uzi = 1,
		/obj/item/ammo_magazine/smg/uzi = 4,
		/obj/item/explosive/grenade/smokebomb = 1,
		/obj/item/explosive/grenade/pipe_bomb = 1,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/encryptionkey/clf = 1,
		/obj/item/clf_map = 1,
	)

/datum/antagonist/colony/clf/veteran/New()
	. = ..()
	briefing = list(
		"You fought for the Colonial Liberation Force, and the police know your name and face. Stay out of sight, or wear a mask.",
		"The encryption key fits any headset and reaches the cell on [RADIO_TOKEN_CLF]. Your scrap of map leads to its weapons.",
	)

/datum/antagonist/colony/clf/veteran/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/clf/veteran/on_gain()
	briefing += "Sleeper agents wake up when they hear the words \"[get_clf_code_phrase()]\"."
	return ..()

/datum/antagonist/colony/clf/veteran/make_objectives()
	add_objective(/datum/objective/colony/kill_target/authority)
	add_objective(/datum/objective/colony/survive)
