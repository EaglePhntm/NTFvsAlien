// The Queen's Eye and what else CM-SS13's Queens can do on their ovipositor.
// Ported from CM-SS13's castes/Queen.dm and abilities/queen/queen_powers.dm (AGPL v3).

/// The eye can go this far from our weeds
#define QUEEN_EYE_WEED_RANGE 3
/// Time between two of the eye's steps
#define QUEEN_EYE_MOVE_DELAY (0.1 SECONDS)
/// Heal reaches sisters this far from where we aim it
#define QUEEN_EYE_HEAL_RANGE 4
/// Healing a whole group costs this many times what healing one sister does. That's CM's price of 600 plasma.
#define QUEEN_EYE_HEAL_COST_MULT 4
#define QUEEN_EYE_HEAL_COOLDOWN (8 SECONDS)
/// Plasma to grow our weeds by one tile
#define QUEEN_EYE_SPREAD_COST 50
#define QUEEN_EYE_SPREAD_COOLDOWN (0.5 SECONDS)

// ***************************************
// *********** The eye
// ***************************************
/// What a Queen on her ovipositor sees through. Nobody can see or touch it, and it stays near her hive's weeds.
/mob/camera/queen_eye
	name = "Queen's Eye"
	use_static = FALSE
	var/mob/living/carbon/xenomorph/queen/queen
	/// The sight flags we gave her, to take back later
	var/given_sight = NONE
	COOLDOWN_DECLARE(move_cooldown)

/mob/camera/queen_eye/Initialize(mapload, mob/living/carbon/xenomorph/queen/new_queen)
	. = ..()
	if(!istype(new_queen) || !new_queen.ovipositor || new_queen.queen_eye)
		return INITIALIZE_HINT_QDEL
	queen = new_queen
	queen.queen_eye = src
	given_sight = (SEE_TURFS|SEE_OBJS) & ~queen.sight
	queen.sight |= given_sight
	queen.set_remote_control(src)
	queen.update_action_buttons()

/mob/camera/queen_eye/Destroy()
	if(queen)
		queen.queen_eye = null
		queen.sight &= ~given_sight
		if(queen.remote_control == src)
			queen.remote_control = null
		if(!QDELETED(queen))
			queen.reset_perspective(queen.observed_xeno)
			queen.update_action_buttons()
		queen = null
	return ..()

/mob/camera/queen_eye/GetViewerClient()
	return queen?.client

/// Whether we can be here, which is near our own hive's weeds
/mob/camera/queen_eye/proc/can_look_at(turf/target_turf)
	if(!target_turf || !is_on_connected_level(queen, target_turf))
		return FALSE
	for(var/obj/alien/weeds/nearby_weeds in range(QUEEN_EYE_WEED_RANGE, target_turf))
		if(queen.issamexenohive(nearby_weeds))
			return TRUE
	return FALSE

/// The Queen's own movement comes here instead
/mob/camera/queen_eye/relaymove(mob/user, direction)
	if(user != queen || !COOLDOWN_FINISHED(src, move_cooldown))
		return FALSE
	COOLDOWN_START(src, move_cooldown, QUEEN_EYE_MOVE_DELAY)
	if(queen.observed_xeno)
		var/turf/watched_turf = get_turf(queen.observed_xeno)
		queen.stop_watching_sister()
		if(can_look_at(watched_turf))
			forceMove(watched_turf)
	var/turf/next_turf = get_step_multiz(get_turf(src), direction)
	if(can_look_at(next_turf))
		forceMove(next_turf)
		return TRUE
	// The weeds may have died under us, and then there's no way to walk back.
	if(!can_look_at(get_turf(src)))
		forceMove(get_turf(queen))
	return FALSE

/// Everything that shows us our own body again shows us what the eye sees instead
/mob/living/carbon/xenomorph/queen/reset_perspective(atom/new_eye)
	if(queen_eye && (!new_eye || new_eye == src || new_eye == loc))
		new_eye = queen_eye
	return ..()

/mob/living/carbon/xenomorph/queen/proc/stop_watching_sister()
	var/datum/action/ability/xeno_action/watch_xeno/watch_ability = actions_by_path[/datum/action/ability/xeno_action/watch_xeno]
	if(watch_ability?.overwatch_active)
		watch_ability.stop_overwatch()

/// As the eye, ctrl-clicking a sister watches her, and ctrl-clicking anything else goes there
/mob/living/carbon/xenomorph/queen/CtrlClickOn(atom/A)
	if(!queen_eye)
		return ..()
	if(isxeno(A) && A != src && issamexenohive(A))
		var/datum/action/ability/xeno_action/watch_xeno/watch_ability = actions_by_path[/datum/action/ability/xeno_action/watch_xeno]
		watch_ability?.start_overwatch(A)
		return
	var/turf/target_turf = get_turf(A)
	if(!queen_eye.can_look_at(target_turf))
		balloon_alert(src, "too far from our weeds!")
		return
	stop_watching_sister()
	queen_eye.forceMove(target_turf)

// ***************************************
// *********** Abilities
// ***************************************
/datum/xeno_caste/queen/New()
	. = ..()
	actions += list(
		/datum/action/ability/xeno_action/queen_eye,
		/datum/action/ability/xeno_action/queen_order,
	)

/// The caste is shared by every mode and may have been filled before this one was picked
/datum/game_mode/infestation/nuclear_war/pre_setup()
	for(var/upgrade in GLOB.xeno_caste_datums[/datum/xeno_caste/queen])
		var/datum/xeno_caste/caste = GLOB.xeno_caste_datums[/datum/xeno_caste/queen][upgrade]
		caste?.actions -= list(/datum/action/ability/xeno_action/queen_eye, /datum/action/ability/xeno_action/queen_order)
	return ..()

/datum/action/ability/xeno_action/queen_eye
	name = "Queen's Eye"
	action_icon = 'ntf_modular/icons/cmss13/queen_eye.dmi'
	action_icon_state = "queen_eye"
	desc = "Look around wherever our weeds are, and use your powers there. Ctrl-click a sister to watch her, or a tile to go there. Use this again to return to your body."
	use_state_flags = ABILITY_USE_LYING

/datum/action/ability/xeno_action/queen_eye/should_show()
	return xeno_owner?.is_on_ovipositor() && ..()

/datum/action/ability/xeno_action/queen_eye/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(!xeno_owner.is_on_ovipositor())
		return FALSE

/datum/action/ability/xeno_action/queen_eye/update_button_icon()
	var/mob/living/carbon/xenomorph/queen/queen = owner
	action_icon_state = istype(queen) && queen.queen_eye ? "queen_exit" : "queen_eye"
	return ..()

/datum/action/ability/xeno_action/queen_eye/action_activate()
	var/mob/living/carbon/xenomorph/queen/queen = owner
	if(queen.queen_eye)
		qdel(queen.queen_eye)
	else
		new /mob/camera/queen_eye(get_turf(queen), queen)
	update_button_icon()
	succeed_activate()

/datum/action/ability/xeno_action/queen_order
	name = "Queen's Order"
	action_icon = 'ntf_modular/icons/cmss13/queen_eye.dmi'
	action_icon_state = "queen_word"
	desc = "Send a message that only the sister you are watching can hear."
	ability_cost = 100
	use_state_flags = ABILITY_USE_LYING

/datum/action/ability/xeno_action/queen_order/should_show()
	return xeno_owner?.is_on_ovipositor() && ..()

/datum/action/ability/xeno_action/queen_order/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(!xeno_owner.is_on_ovipositor())
		return FALSE
	if(!xeno_owner.observed_xeno)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "watch a sister first!")
		return FALSE

/datum/action/ability/xeno_action/queen_order/action_activate()
	var/mob/living/carbon/xenomorph/target = xeno_owner.observed_xeno
	var/input = tgui_input_text(xeno_owner, "Only [target] will hear this.", "Queen's Order", max_length = MAX_MESSAGE_LEN)
	if(!input || QDELETED(src) || !can_use_action() || xeno_owner.observed_xeno != target || target.stat == DEAD)
		return fail_activate()
	if(is_ic_filtered(input))
		to_chat(xeno_owner, span_warning("That message contained a word prohibited in IC chat! Consider reviewing the server rules."))
		return fail_activate()
	to_chat(target, span_xenoannounce("[xeno_owner] reaches us: \"[input]\""))
	to_chat(xeno_owner, span_xenonotice("We order [target]: \"[input]\""))
	log_directed_talk(xeno_owner, target, input, LOG_SAY, "queen's order")
	succeed_activate()

// ***************************************
// *********** Healing a group
// ***************************************
/// On her ovipositor, a Queen heals everyone around the place she aims at
/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal
	/// Whether we're being used from an ovipositor
	var/ovipositor_reach = FALSE

/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal/proc/set_ovipositor_reach(new_reach)
	if(ovipositor_reach == new_reach)
		return
	ovipositor_reach = new_reach
	ability_cost = new_reach ? ability_cost * QUEEN_EYE_HEAL_COST_MULT : ability_cost / QUEEN_EYE_HEAL_COST_MULT
	desc = new_reach ? "Apply a minor heal to every sister within [QUEEN_EYE_HEAL_RANGE] tiles of the target." : initial(desc)
	update_button_icon()

/// The sisters we would heal, closest to the aim first
/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal/proc/get_patients(atom/target)
	. = list()
	for(var/distance in 0 to QUEEN_EYE_HEAL_RANGE)
		for(var/mob/living/carbon/xenomorph/sister in range(distance, get_turf(target)))
			if(sister != owner && sister.stat != DEAD && sister.issamexenohive(owner) && !HAS_TRAIT(sister, TRAIT_HAULED))
				. |= sister

/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal/can_use_ability(atom/target, silent = FALSE, override_flags)
	if(!ovipositor_reach)
		return ..()
	var/list/patients = get_patients(target)
	if(!length(patients))
		if(!silent)
			owner.balloon_alert(owner, "nobody to heal there!")
		return FALSE
	return ..(patients[1], silent, override_flags)

/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal/use_ability(atom/target)
	if(!ovipositor_reach)
		return ..()
	var/turf/target_turf = get_turf(target)
	if(owner.do_actions || !do_after(owner, 1 SECONDS, NONE, target_turf, BUSY_ICON_MEDICAL))
		return FALSE
	if(!ovipositor_reach || !can_use_ability(target_turf, TRUE))
		return FALSE
	for(var/mob/living/carbon/xenomorph/patient AS in get_patients(target_turf))
		patient.salve_healing()
		to_chat(patient, span_xenonotice("The Queen mends our wounds from afar."))
		new /obj/effect/temp_visual/telekinesis(get_turf(patient))
		if(owner.client)
			var/datum/personal_statistics/personal_statistics = GLOB.personal_statistics_list[owner.ckey]
			personal_statistics.heals++
	playsound(target_turf, SFX_ALIEN_DROOL, 25, FALSE, MEDIUM_SOUND_RANGE)
	to_chat(owner, span_xenonotice("We channel our plasma to heal our sisters' wounds around this area."))
	succeed_activate()
	add_cooldown(QUEEN_EYE_HEAL_COOLDOWN)

// ***************************************
// *********** Spreading weeds
// ***************************************
/// The node of our weeds next to this bare tile, if they can grow onto it from there
/datum/action/ability/activable/xeno/plant_weeds/proc/find_node_to_spread(turf/target_turf)
	if(isclosedturf(target_turf) || isspaceturf(target_turf) || isopenspaceturf(target_turf) || !target_turf.is_weedable() || (locate(/obj/alien/weeds) in target_turf))
		return null
	for(var/direction in GLOB.cardinals)
		var/turf/next_turf = get_step(target_turf, direction)
		var/obj/alien/weeds/next_weeds = locate() in next_turf
		if(!next_weeds || !next_weeds.issamexenohive(owner) || LinkBlocked(next_turf, target_turf))
			continue
		if(istype(next_weeds, /obj/alien/weeds/node))
			return next_weeds
		if(next_weeds.parent_node)
			return next_weeds.parent_node
	return null

/datum/action/ability/activable/xeno/plant_weeds/use_ability(atom/A)
	if(!ovipositor_reach)
		return ..()
	var/turf/target_turf = get_turf(A)
	var/obj/alien/weeds/node/node = find_node_to_spread(target_turf)
	if(!node)
		return ..()
	new /obj/alien/weeds(target_turf, node.hivenumber, node)
	playsound(target_turf, SFX_ALIEN_RESIN_BUILD, 25, FALSE, MEDIUM_SOUND_RANGE)
	succeed_activate(QUEEN_EYE_SPREAD_COST)
	add_cooldown(QUEEN_EYE_SPREAD_COOLDOWN)

// Growing by a tile is far cheaper than a new node, so the price of a node isn't what we need for it.
/datum/action/ability/activable/xeno/plant_weeds/can_use_ability(atom/A, silent = FALSE, override_flags)
	if(!ovipositor_reach || !find_node_to_spread(get_turf(A)))
		return ..()
	if(xeno_owner.plasma_stored < QUEEN_EYE_SPREAD_COST)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "need [QUEEN_EYE_SPREAD_COST - xeno_owner.plasma_stored] more plasma")
		return FALSE
	return ..(A, silent, override_flags|ABILITY_IGNORE_PLASMA)

// ***************************************
// *********** Evolution
// ***************************************
// The sac does for the hive what an evolution tower does.
/datum/hive_status/get_evolution_boost()
	. = ..()
	if(ruler_on_ovipositor())
		. += /obj/structure/xeno/evotower::boost_amount

/datum/hive_status/get_upgrade_boost()
	. = ..()
	if(ruler_on_ovipositor())
		. += /obj/structure/xeno/evotower::maturty_boost_amount

// ***************************************
// *********** Building marks from afar
// ***************************************
// CM's Queens fill building nodes by themselves while attached. Ours do it with Follow Marks, without the walking.
/datum/action/ability/xeno_action/follow_marks/find_next_node()
	if(!xeno_owner.is_on_ovipositor())
		return ..()
	var/obj/alien/resin/design/construct_node/found
	for(var/obj/alien/resin/design/construct_node/node AS in GLOB.construct_nodes_by_hive["[xeno_owner.get_xeno_hivenumber()]"])
		if(node.building || (node in skipped_nodes) || !is_on_connected_level(xeno_owner, node))
			continue
		if(node.claimed_by && node.claimed_by != xeno_owner && !QDELETED(node.claimed_by) && node.claimed_by.stat != DEAD)
			continue
		// Walls hold up doors, so they come first.
		if(ispath(node.build_type, /turf))
			return node
		found ||= node
	return found

/datum/action/ability/xeno_action/follow_marks/walk_to_node(obj/alien/resin/design/construct_node/node)
	if(xeno_owner.is_on_ovipositor())
		return !QDELETED(node)
	return ..()

#undef QUEEN_EYE_WEED_RANGE
#undef QUEEN_EYE_MOVE_DELAY
#undef QUEEN_EYE_HEAL_RANGE
#undef QUEEN_EYE_HEAL_COST_MULT
#undef QUEEN_EYE_HEAL_COOLDOWN
#undef QUEEN_EYE_SPREAD_COST
#undef QUEEN_EYE_SPREAD_COOLDOWN
