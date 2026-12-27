// The K-99: a robot dog that sniffs out drugs. A ghost plays it. Understands people, but speaks in the machines' language.

/// How long it takes to sniff someone.
#define SNIFF_TIME (2 SECONDS)
/// Damage repaired by each go with a welder.
#define K99_WELD_REPAIR 30

/datum/reagent
	/// Drug dogs can smell this.
	var/narcotic = FALSE

/datum/reagent/space_drugs
	narcotic = TRUE

/datum/reagent/impedrezene
	narcotic = TRUE

/datum/reagent/toxin/mindbreaker
	narcotic = TRUE

/datum/reagent/consumable/psilocybin
	narcotic = TRUE

/// Adds every drug on or inside something to a list of reagent name => units. Sealed evidence bags keep the smell in.
/proc/find_narcotics(atom/thing, list/found = list())
	if(istype(thing, /obj/item/evidencebag))
		return found
	if(istype(thing, /obj/item/reagent_containers/pill/zoom)) // Made of ordinary medicine, but illegal.
		found["Zoom"] += 1
	for(var/datum/reagent/reagent as anything in thing.reagents?.reagent_list)
		if(reagent.narcotic)
			found[reagent.name] += reagent.volume
	for(var/atom/inside as anything in thing.contents)
		find_narcotics(inside, found)
	return found

/datum/language_holder/k99
	languages = list(/datum/language/machine)
	shadow_languages = list(/datum/language/common)

/obj/item/radio/headset/k99
	name = "\improper K-99 radio"
	keyslot = /obj/item/encryptionkey/cmb
	frequency = FREQ_ICC
	freqlock = TRUE

/mob/living/simple_animal/k99
	name = "\improper K-99"
	desc = "A cyborg-police-dog, all the good parts of a dog and none of the bad parts of a dog."
	icon = 'ntf_modular/icons/colony_police.dmi'
	icon_state = "k99"
	icon_living = "k99"
	icon_dead = "k99_dead"
	faction = FACTION_ICC
	health = 150
	maxHealth = 150
	speed = 0
	status_flags = CANPUSH|CANSTUN|CANKNOCKDOWN
	healable = FALSE
	wander = FALSE
	initial_language_holder = /datum/language_holder/k99
	speech_span = SPAN_ROBOT
	speak_emote = list("beeps", "whirrs")
	emote_see = list("tilts its head.", "sits down with a whirr.", "wags its antenna tail.")
	speak_chance = 1
	response_help = "pats"
	response_disarm = "pushes"
	response_harm = "kicks"
	attacktext = "clamps its jaws on"
	attack_sound = 'sound/weapons/bite.ogg'
	melee_damage = 25
	obj_damage = 5
	damage_coeff = list(BRUTE = 0.8, BURN = 1, TOX = 0, CLONE = 0, STAMINA = 0, OXY = 0)
	/// The CMB radio in its head.
	var/obj/item/radio/headset/k99/radio

/mob/living/simple_animal/k99/Initialize(mapload)
	. = ..()
	radio = new(src)
	access_card = new(src)
	var/datum/job/icc/security/deputy/depjob = SSjob.GetJobType(/datum/job/icc/security/deputy)
	access_card.access = depjob?.get_access()
	if(name == initial(name))
		name = "K-99 \"[pick("Rex", "Ranger", "Sarge", "Bolt", "Diesel", "Ace", "Scout", "Rusty", "Gizmo", "Tracker")]\""
		real_name = name
	var/datum/atom_hud/hudmaxx = GLOB.huds[DATA_HUD_SECURITY_ADVANCED]
	hudmaxx.add_hud_to(src)
	update_appearance(UPDATE_OVERLAYS)

/mob/living/simple_animal/k99/Destroy()
	QDEL_NULL(radio)
	QDEL_NULL(access_card)
	return ..()

/mob/living/simple_animal/k99/update_overlays()
	. = ..()
	if(stat != DEAD)
		. += emissive_appearance(icon, "k99_eyes", src)

/mob/living/simple_animal/k99/Login()
	. = ..()
	if(!client)
		return
	to_chat(src, span_notice("<b>You are a K-99, a cyborg police dog of the Colonial Marshals.</b><br>\
		Click someone or something next to you to sniff it for drugs. Right-click to bite.<br>\
		You understand people, but only your handler and other machines understand you. Everyone else hears beeps.<br>\
		Say <b>[RADIO_TOKEN_CMB]</b> first to talk on the marshals' radio. You can see who is wanted, and your ID opens the doors a deputy's does."))

/mob/living/simple_animal/k99/examine(mob/user)
	. = ..()
	if(stat == DEAD)
		. += span_warning("It's shut down. Welding it back together would restart it.")
	else if(health < maxHealth)
		. += span_warning("It's damaged. A welding tool can repair it.")
	if(isobserver(user) && can_be_claimed())
		. += span_notice("Nobody is playing it. Click it to take over.")

/mob/living/simple_animal/k99/get_status_tab_items()
	. = ..()
	. += "Handlers understand you, even on the radio."

/mob/living/simple_animal/k99/radio(message, message_mode, list/spans, language)
	. = ..()
	if(.)
		return
	if(message_mode == MODE_HEADSET)
		radio.talk_into(src, message, null, spans, language)
		return ITALICS | REDUCE_RANGE
	if(message_mode == MODE_DEPARTMENT || (message_mode in GLOB.radiochannels))
		radio.talk_into(src, message, message_mode, spans, language)
		return ITALICS | REDUCE_RANGE
	return NONE

/mob/living/simple_animal/k99/UnarmedAttack(atom/A, has_proximity, modifiers)
	if(!has_proximity || A == src || HAS_TRAIT(src, TRAIT_HANDS_BLOCKED))
		return
	if(modifiers?[RIGHT_CLICK] || a_intent == INTENT_HARM)
		changeNext_move(CLICK_CD_MELEE)
		if(isliving(A))
			do_attack_animation(A, ATTACK_EFFECT_BITE)
		A.attack_animal(src)
		return
	if(isliving(A) || isitem(A) || istype(A, /obj/structure/closet) || istype(A, /obj/structure/largecrate))
		INVOKE_ASYNC(src, PROC_REF(sniff), A)
		return
	if(istype(A, /obj/machinery/door))
		var/obj/machinery/door/door = A
		door.try_to_activate_door(src)

/// Fills in the drugs on something, and in the blood of someone, as reagent name => units.
/mob/living/simple_animal/k99/proc/smell(atom/target, list/carried, list/in_blood)
	if(!isliving(target))
		find_narcotics(target, carried)
		return
	for(var/datum/reagent/reagent as anything in target.reagents?.reagent_list)
		if(reagent.narcotic)
			in_blood[reagent.name] += reagent.volume
	for(var/atom/inside as anything in target.contents)
		find_narcotics(inside, carried)

/// Sniffs someone or something for drugs. Only the dog finds out, and has to tell its handler.
/mob/living/simple_animal/k99/proc/sniff(atom/target)
	if(LAZYLEN(do_actions))
		return
	visible_message(span_notice("[src] sniffs [target]."), span_notice("You sniff [target]..."))
	if(isliving(target))
		to_chat(target, span_warning("[src] sniffs you!"))
	if(!do_after(src, SNIFF_TIME, NONE, target, BUSY_ICON_GENERIC) || !Adjacent(target))
		return
	playsound(src, 'sound/machines/twobeep.ogg', 20, TRUE, SHORT_SOUND_RANGE)
	var/list/carried = list()
	var/list/in_blood = list()
	smell(target, carried, in_blood)
	log_game("[key_name(src)] sniffed [key_name(target)] for drugs and found [length(carried) ? english_list(carried) : "none"] on them, [length(in_blood) ? english_list(in_blood) : "none"] in them.")
	if(!length(in_blood) && !length(carried))
		to_chat(src, span_notice("[target] smells clean."))
		return
	if(length(carried))
		to_chat(src, span_boldwarning("You smell [english_list(carried)] on [target]!"))
	if(length(in_blood))
		to_chat(src, span_boldwarning("[target] has taken [english_list(in_blood)]!"))

/mob/living/simple_animal/k99/welder_act(mob/living/user, obj/item/tool)
	if(user.a_intent == INTENT_HARM)
		return FALSE
	if(bruteloss + fireloss <= 0)
		balloon_alert(user, "not damaged")
		return TRUE
	if(user.do_actions)
		balloon_alert(user, "busy!")
		return TRUE
	if(!tool.tool_use_check(user, 1))
		return TRUE
	balloon_alert_to_viewers("starting repair...")
	while(bruteloss + fireloss > 0)
		if(!tool.use_tool(src, user, 2 SECONDS, 1, 25, null, BUSY_ICON_FRIENDLY))
			return TRUE
		var/left_over = max(K99_WELD_REPAIR - bruteloss, 0)
		adjustBruteLoss(-K99_WELD_REPAIR)
		adjustFireLoss(-left_over)
		updatehealth()
		if(stat == DEAD && health >= maxHealth * 0.5)
			reboot()
	balloon_alert_to_viewers("repaired")
	return TRUE

/mob/living/simple_animal/k99/proc/reboot()
	var/brute = bruteloss
	var/burn = fireloss
	revive()
	setBruteLoss(brute)
	setFireLoss(burn)
	updatehealth()
	visible_message(span_notice("[src]'s visor lights up again."))
	playsound(src, 'sound/machines/twobeep.ogg', 40, TRUE)
	var/mob/dead/observer/ghost = get_ghost()
	if(ghost)
		to_chat(ghost, span_boldnotice("Your K-99 was repaired. Re-enter your body to keep playing it."))
	else if(!key)
		offer_mob()

/mob/living/simple_animal/k99/death(gibbing, deathmessage = "whirrs to a stop as its visor goes dark.", silent)
	return ..()

/mob/living/simple_animal/k99/on_death()
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/mob/living/simple_animal/k99/revive(admin_revive = FALSE)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/mob/living/simple_animal/k99/emp_act(severity)
	. = ..()
	visible_message(span_warning("[src] twitches and sparks!"), span_userdanger("Your circuits overload!"))
	do_sparks(3, TRUE, src)
	adjustFireLoss(40 / severity)
	Paralyze(6 SECONDS / severity)
	updatehealth()

/mob/living/simple_animal/k99/proc/can_be_claimed()
	return !QDELETED(src) && !key && stat != DEAD

/// Ghosts can click one that nobody is playing to take it over.
/mob/living/simple_animal/k99/attack_ghost(mob/dead/observer/user)
	. = ..()
	if(. || !can_be_claimed())
		return
	if(is_banned_from(user.ckey, CMB_DEPUTY))
		to_chat(user, span_warning("You are jobbanned from the colony's police."))
		return TRUE
	if(tgui_alert(user, "Play as [src], a robot police dog?", "K-99", list("Yes", "No")) != "Yes")
		return TRUE
	if(QDELETED(user) || !isobserver(user) || !user.client)
		return TRUE
	if(!can_be_claimed())
		to_chat(user, span_warning("Someone else was quicker."))
		return TRUE
	take_over(user)
	return TRUE

#undef SNIFF_TIME
#undef K99_WELD_REPAIR
