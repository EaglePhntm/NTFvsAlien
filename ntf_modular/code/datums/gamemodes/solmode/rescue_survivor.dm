/// How healthy they have to be to walk, from 0 to 1.
#define WALKING_HEALTH 0.6
#define HURT_CHANCE 40
/// How long they wait when they lose sight of whoever they follow.
#define LOST_LEADER_TIME (1 MINUTES)
/// They're gone if nobody has found or helped them for this long.
#define GIVE_UP_TIME (60 MINUTES)
/// How long they stay once they're home.
#define HOME_STAY_TIME (10 SECONDS)
/// How long they cower when they see a threat, and how long until they do it again.
#define COWER_TIME (5 SECONDS)
#define PANIC_COOLDOWN (20 SECONDS)

/// A colonist who is hiding, and follows whoever finds them. Nobody plays them.
/mob/living/carbon/human/rescue_survivor
	faction = FACTION_NEUTRAL
	is_colony_npc = TRUE
	/// Whoever they follow.
	var/datum/weakref/leader_ref
	/// When they lost sight of them.
	var/lost_since = 0
	/// TRUE once somebody talked to them.
	var/found = FALSE
	/// TRUE from the moment they got home. Their faction has been paid then.
	var/rescued = FALSE
	/// When they go, once they're home.
	var/leaves_at
	/// TRUE while they fade away.
	var/leaving = FALSE
	/// When somebody last found, carried or led them.
	var/last_contact

/mob/living/carbon/human/rescue_survivor/Initialize(mapload)
	. = ..()
	GLOB.rescue_survivors += src
	leave_player_lists()
	last_contact = world.time
	age = rand(21, 55)
	set_skills(getSkillsType(/datum/skills/civilian))
	INVOKE_ASYNC(src, PROC_REF(dress))
	ASYNC
		if(prob(HURT_CHANCE))
			adjustBruteLoss(40)
			adjustFireLoss(15)
			updatehealth()
	set_resting(TRUE)

/mob/living/carbon/human/rescue_survivor/Destroy()
	GLOB.rescue_survivors -= src
	leader_ref = null
	for(var/obj/item/alien_embryo/embryo in src) // It updates their HUD on its way out, so it has to go first.
		qdel(embryo)
	return ..()

/// Nothing that goes by these lists should take them for a player.
/mob/living/carbon/human/rescue_survivor/proc/leave_player_lists()
	GLOB.human_mob_list -= src
	GLOB.alive_human_list -= src
	GLOB.dead_human_list -= src
	LAZYREMOVE(GLOB.alive_human_list_faction[faction], src)

/mob/living/carbon/human/rescue_survivor/proc/dress()
	var/list/outfits = list(
		"Colonist" = /datum/outfit/job/civindep/civilian,
		"Office Worker" = /datum/outfit/job/civindep/officeworker,
		"Assistant" = /datum/outfit/job/civindep/assistant,
		"Chef" = /datum/outfit/job/civindep/chef,
		"Botanist" = /datum/outfit/job/civindep/botanist,
		"Technician" = /datum/outfit/job/civindep/atmos,
		"Scientist" = /datum/outfit/job/civindep/scientist,
	)
	var/work = pick(outfits)
	equipOutfit(outfits[work])
	var/obj/item/card/id/card = wear_id
	if(!istype(card))
		card = new(src)
		equip_to_slot_or_del(card, SLOT_WEAR_ID)
	card.registered_name = real_name
	card.assignment = work
	card.update_label()
	if(SSmapping.configs[GROUND_MAP].environment_traits[MAP_COLD])
		QDEL_NULL(wear_suit)
		QDEL_NULL(head)
		equip_to_slot_or_del(new /obj/item/clothing/suit/storage/snow_suit(src), SLOT_WEAR_SUIT)
		equip_to_slot_or_del(new /obj/item/clothing/head/ushanka(src), SLOT_HEAD)
	name = get_visible_name()

/// They already have a face, and shouldn't get another one when they start to walk.
/mob/living/carbon/human/rescue_survivor/npc_characterise()
	return

/// Selling them, dead or alive, isn't worth anything.
/mob/living/carbon/human/rescue_survivor/get_export_value()
	return list(0, 0)

/mob/living/carbon/human/rescue_survivor/on_death()
	. = ..()
	SSminimaps.remove_marker(src)
	GLOB.round_statistics.total_human_deaths[faction]-- // They don't count.
	SSblackbox.record_feedback("tally", "round_statistics", -1, "total_human_deaths[faction]")
	GLOB.dead_human_list -= src
	stop_following()

/mob/living/carbon/human/rescue_survivor/on_revive()
	. = ..()
	leave_player_lists()

/// Only an admin can put somebody in their body. They're an ordinary person from then on.
/mob/living/carbon/human/rescue_survivor/Login()
	. = ..()
	if(!(src in GLOB.rescue_survivors))
		return
	GLOB.rescue_survivors -= src
	is_colony_npc = FALSE
	stop_following()
	GLOB.human_mob_list |= src
	if(stat == DEAD)
		GLOB.dead_human_list |= src
		return
	GLOB.alive_human_list |= src
	LAZYOR(GLOB.alive_human_list_faction[get_true_faction()], src)

/mob/living/carbon/human/rescue_survivor/examine(mob/user)
	. = ..()
	if(stat == DEAD || rescued || !(src in GLOB.rescue_survivors))
		return
	if(can_walk())
		. += span_notice("A stranded colonist. Click them with an empty hand on help intent to have them follow you, or to have them wait.")
	else
		. += span_notice("A stranded colonist, too hurt to walk. Treat them first, or carry them.")

// ---- Following ----

/mob/living/carbon/human/rescue_survivor/proc/can_walk()
	return stat == CONSCIOUS && !buckled && health >= maxHealth * WALKING_HEALTH

/// Whether this click is somebody talking to them, and not helping them with something more urgent.
/mob/living/carbon/human/rescue_survivor/proc/is_talking(mob/living/user)
	if(!ishuman(user) || !user.ckey || user.a_intent != INTENT_HELP || user.incapacitated() || !(src in GLOB.rescue_survivors))
		return FALSE
	if(stat != CONSCIOUS || rescued || buckled || is_on_fire() || has_status_effect(STATUS_EFFECT_MELTING_FIRE))
		return FALSE
	if(istype(wear_mask, /obj/item/clothing/mask/facehugger) || istype(w_underwear, /obj/item/clothing/mask/facehugger))
		return FALSE
	return user.faction in SSticker.mode?.human_factions

/mob/living/carbon/human/rescue_survivor/attack_hand(mob/living/user)
	if(!is_talking(user))
		return ..()
	user.changeNext_move(CLICK_CD_UNARMED)
	talk_to(user)
	return TRUE

/mob/living/carbon/human/rescue_survivor/proc/talk_to(mob/living/carbon/human/user)
	last_contact = world.time
	if(!found)
		found = TRUE
		log_game("[key_name(user)] found [real_name] at [AREACOORD(src)].")
		var/side = objective_side_name(user.faction)
		var/place = get_area_name(src, TRUE)
		announce_objective("[capitalize(side)] has found [real_name] alive in [place], and has to bring them home.", "[capitalize(side)] has found a frightened host in [place]. Don't let them leave with it!", "Colonial Distress Monitor", src)
		show_on_map(user.faction)
	face_atom(user)
	if(!can_walk())
		say(pick("I can't walk like this. Can you patch me up?", "I'm hurt. You'll have to carry me.", "My wounds... please, do something."))
		balloon_alert(user, "too hurt to walk!")
		return
	var/mob/living/leader = leader_ref?.resolve()
	if(leader == user)
		stop_following()
		say(pick("Alright, I'll wait here.", "I'll stay put. Don't forget about me."))
		balloon_alert(user, "waits here")
		return
	if(leader && leader.stat == CONSCIOUS && leader.faction != user.faction && leader.z == z && get_dist(src, leader) <= 5)
		say("I'm with [leader.get_visible_name()].")
		return
	start_following(user)
	balloon_alert(user, "follows you")

/mob/living/carbon/human/rescue_survivor/proc/start_following(mob/living/carbon/human/leader)
	stop_following()
	leader_ref = WEAKREF(leader)
	// Their rescuers' sentries and barricades should know them. They stay out of the faction's list of people.
	faction = leader.faction
	show_on_map(faction)
	var/obj/item/card/id/card = get_idcard()
	if(card)
		card.iff_signal = GLOB.faction_to_iff[faction] || NONE
	AddComponent(/datum/component/ai_controller, /datum/ai_behavior/human/civilian/rescue_survivor, leader)

/// Puts them on the map of whoever found them, so that others can come and help.
/mob/living/carbon/human/rescue_survivor/proc/show_on_map(for_faction)
	SSminimaps.remove_marker(src)
	var/flag = GLOB.faction_to_minimap_flag[for_faction] || MINIMAP_FLAG_SURVIVOR
	SSminimaps.add_marker(src, flag, image('icons/UI_icons/map_blips.dmi', null, "campaign_objective", MINIMAP_BLIPS_LAYER_HIGH))

/mob/living/carbon/human/rescue_survivor/proc/stop_following()
	leader_ref = null
	lost_since = 0
	qdel(GetComponent(/datum/component/ai_controller))

/// Whether they can see whoever they follow, or could catch up.
/mob/living/carbon/human/rescue_survivor/proc/is_near_leader()
	var/mob/living/leader = leader_ref?.resolve()
	return leader && leader.stat != DEAD && leader.z == z && get_dist(src, leader) <= AI_ESCORTING_BREAK_DISTANCE

// ---- What the subsystem does with them ----

/// Runs every few seconds.
/mob/living/carbon/human/rescue_survivor/proc/check_up()
	if(leaving || stat == DEAD)
		return
	if(rescued)
		if(world.time >= leaves_at && can_leave())
			leave()
		return
	if(!is_captive_of_xenos())
		var/home = get_home_faction(get_turf(src))
		if(home)
			be_rescued(home)
			return
	if(ishuman(pulledby) || ishuman(buckled) || is_near_leader())
		last_contact = world.time
	if(!found)
		hold_on()
	if(leader_ref)
		if(is_near_leader())
			lost_since = 0
		else if(!lost_since)
			lost_since = world.time
		else if(world.time >= lost_since + LOST_LEADER_TIME)
			stop_following()
			say(pick("Hello? Where did you go?", "Don't leave me here!"))
	if(world.time >= last_contact + GIVE_UP_TIME && can_leave() && !are_players_near(src, 10))
		log_game("[real_name] was never rescued, and left from [AREACOORD(src)].")
		qdel(src)

/mob/living/carbon/human/rescue_survivor/proc/is_captive_of_xenos()
	return isxeno(pulledby) || isxeno(loc) || istype(buckled, /obj/structure/bed/nest)

/// They don't die of an old wound or the cold before anybody had a chance to find them.
/mob/living/carbon/human/rescue_survivor/proc/hold_on()
	if(getOxyLoss() > 20)
		setOxyLoss(20)
	if(getToxLoss() > 20)
		setToxLoss(20)
	if(get_blood_volume() < BLOOD_VOLUME_OKAY)
		set_blood_volume(BLOOD_VOLUME_OKAY)
	bodytemperature = get_standard_bodytemperature()

/mob/living/carbon/human/rescue_survivor/proc/be_rescued(home)
	if(rescued || stat == DEAD)
		return
	rescued = TRUE // First, so that nobody can be paid twice.
	leaves_at = world.time + HOME_STAY_TIME
	stop_following()
	SSminimaps.remove_marker(src)
	SSrescue.reward(home, src)
	if(stat == CONSCIOUS)
		say(pick("I made it. I actually made it. Thank you!", "We're safe? Oh, thank you!", "I never thought I'd get out of there."))

/// Whether they can go without taking anybody or breaking anything.
/mob/living/carbon/human/rescue_survivor/proc/can_leave()
	if(!isturf(loc) || is_captive_of_xenos() || (locate(/obj/item/alien_embryo) in src))
		return FALSE
	for(var/mob/living/inside in GetAllContents())
		if(inside != src)
			return FALSE
	return TRUE

/mob/living/carbon/human/rescue_survivor/proc/leave()
	leaving = TRUE
	pulledby?.stop_pulling()
	buckled?.unbuckle_mob(src, TRUE)
	unbuckle_all_mobs(TRUE)
	visible_message(span_notice("[src] is led away to safety."))
	animate(src, alpha = 0, time = 2 SECONDS)
	QDEL_IN(src, 2 SECONDS)

// ---- Behavior ----

/// Follows one person and nobody else. Doesn't fight, heal, loot or break anything.
/datum/ai_behavior/human/civilian/rescue_survivor
	base_action = IDLE
	medical_rating = AI_MED_SELFISH
	human_ai_behavior_flags = HUMAN_AI_NO_FF|HUMAN_AI_AVOID_HAZARDS
	new_move_chat = list("Wait for me!", "Coming!")
	new_follow_chat = list("Following you.", "I'm right behind you!", "Take the lead.", "Get me out of here.")
	new_target_chat = list("Help!", "Get away!", "It's one of them!", "Please, no!", "They're here!")
	COOLDOWN_DECLARE(cower_time)
	COOLDOWN_DECLARE(panic_cooldown)

/datum/ai_behavior/human/civilian/rescue_survivor/should_hold()
	if(!COOLDOWN_FINISHED(src, cower_time) || ishuman(mob_parent.pulledby))
		return TRUE
	return ..()

/datum/ai_behavior/human/civilian/rescue_survivor/get_atom_to_escort()
	var/mob/living/carbon/human/rescue_survivor/survivor = mob_parent
	return survivor?.is_near_leader() ? survivor.leader_ref.resolve() : null

/// They wait where they are when there's nobody to follow.
/datum/ai_behavior/human/civilian/rescue_survivor/look_for_next_node(blacklist_node = current_node, should_reset_goal_nodes = FALSE)
	if(!escorted_atom)
		change_action(IDLE)
		return
	return ..()

/// What the nearest hostile is comes from the parent's process().
/datum/ai_behavior/human/civilian/rescue_survivor/state_process(atom/next_target)
	if(isxeno(next_target))
		panic()

/datum/ai_behavior/human/civilian/rescue_survivor/proc/panic()
	if(!COOLDOWN_FINISHED(src, panic_cooldown))
		return
	COOLDOWN_START(src, panic_cooldown, PANIC_COOLDOWN)
	COOLDOWN_START(src, cower_time, COWER_TIME)
	try_speak(pick(new_target_chat))
	mob_parent.set_resting(TRUE)

/// This is how they'd react to being attacked.
/datum/ai_behavior/human/civilian/rescue_survivor/set_combat_target(atom/new_target)
	panic()
	return FALSE

/datum/ai_behavior/human/civilian/rescue_survivor/set_interact_target(atom/new_target)
	return FALSE

/datum/ai_behavior/human/civilian/rescue_survivor/melee_interact(datum/source, atom/interactee, melee_tool)
	return FALSE

#undef WALKING_HEALTH
#undef HURT_CHANCE
#undef LOST_LEADER_TIME
#undef GIVE_UP_TIME
#undef HOME_STAY_TIME
#undef COWER_TIME
#undef PANIC_COOLDOWN
