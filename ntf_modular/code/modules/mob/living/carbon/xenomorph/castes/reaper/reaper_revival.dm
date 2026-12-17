// ***************************************
// *********** Reanimate Xeno (CMU14's addition)
// ***************************************

/// Hivenumber = world.time the hive's shared reanimation cooldown ends.
GLOBAL_LIST_EMPTY(reaper_revive_cooldown_until)

/proc/reaper_revive_cooldown_left(hivenumber)
	return max(0, (GLOB.reaper_revive_cooldown_until["[hivenumber]"] || 0) - world.time)

/datum/action/ability/activable/xeno/reaper/reanimate
	name = "Reanimate Xeno"
	action_icon_state = "reanimate"
	desc = "Spend 500 flesh to raise a sister."
	flesh_cost = REAPER_REVIVE_COST
	cooldown_duration = REAPER_REVIVE_COOLDOWN
	target_flags = ABILITY_MOB_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_REAPER_REVIVE,
	)
	/// The body being raised, while the ritual runs.
	var/mob/living/carbon/xenomorph/ritual_target

/// A Reaper that joins the hive mid-cooldown starts on it too.
/datum/action/ability/activable/xeno/reaper/reanimate/give_action(mob/living/L)
	. = ..()
	var/left = reaper_revive_cooldown_left(L.get_xeno_hivenumber())
	if(left > 0)
		add_cooldown(left)

/datum/action/ability/activable/xeno/reaper/reanimate/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return
	if(reaper_revive_cooldown_left(xeno_owner.get_xeno_hivenumber()) > 0)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "the hive's reanimation is on cooldown!")
		return FALSE
	var/mob/living/carbon/xenomorph/corpse = target
	if(!isxeno(corpse) || corpse.stat != DEAD || !xeno_owner.issamexenohive(corpse))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "need a dead sister!")
		return FALSE
	if(!reaper_can_revive_caste(corpse))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "she can't be raised!")
		return FALSE
	if(HAS_TRAIT(corpse, TRAIT_REAPER_REVIVING))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "already being raised!")
		return FALSE
	if(world.time - corpse.timeofdeath > REAPER_REVIVE_MAX_DEATH_AGE)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "dead too long!")
		return FALSE
	if(!xeno_owner.Adjacent(corpse))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "get closer!")
		return FALSE

/// A dead queen stays dead: the hive has to raise a new ruler. The same goes for the other tier fours,
/// the hivemind and minions.
/proc/reaper_can_revive_caste(mob/living/carbon/xenomorph/corpse)
	if(!corpse.xeno_caste)
		return FALSE
	if(istype(corpse.xeno_caste, /datum/xeno_caste/queen) || istype(corpse.xeno_caste, /datum/xeno_caste/hivemind))
		return FALSE
	if(corpse.tier == XENO_TIER_FOUR || corpse.tier == XENO_TIER_MINION)
		return FALSE
	return TRUE

/datum/action/ability/activable/xeno/reaper/reanimate/use_ability(atom/target)
	var/mob/living/carbon/xenomorph/corpse = target
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	if(!reaper?.use_flesh(flesh_cost))
		return fail_activate()
	// Paid up front, so a second ritual can't be started with the same flesh or by another Reaper. A broken
	// ritual gives both back.
	var/hivenumber = reaper.get_xeno_hivenumber()
	start_hive_cooldown(hivenumber)
	ADD_TRAIT(corpse, TRAIT_REAPER_REVIVING, REF(src))
	ritual_target = corpse
	succeed_activate()
	var/datum/beam/vessels = reaper.beam(corpse, "medbeam", time = REAPER_REVIVE_CHARGE + 1 SECONDS)
	vessels?.visuals.color = "#c02040"
	corpse.add_filter("reaper_ritual", 2, outline_filter(1, "#c02040"))
	reaper.visible_message(span_danger("[reaper] drives fleshy vessels into [corpse]'s body!"), \
		span_xenowarning("We bind our fallen sister. We must stay still, and unhurt, for [DisplayTimeText(REAPER_REVIVE_CHARGE)]."))
	playsound(corpse, 'sound/effects/blobattack.ogg', 50, TRUE)
	xeno_message("[reaper] has begun to reanimate [corpse] at [AREACOORD_NO_Z(corpse)].", "xenoannounce", 3, hivenumber)
	var/start_health = reaper.health
	var/success = do_after(reaper, REAPER_REVIVE_CHARGE, NONE, corpse, BUSY_ICON_MEDICAL, BUSY_ICON_MEDICAL, extra_checks = CALLBACK(src, PROC_REF(ritual_holds), corpse, start_health))
	QDEL_NULL(vessels)
	if(!QDELETED(corpse))
		corpse.remove_filter("reaper_ritual")
		REMOVE_TRAIT(corpse, TRAIT_REAPER_REVIVING, REF(src))
	ritual_target = null
	if(!success || !finish_revive(corpse))
		ritual_broken(reaper, hivenumber)
		return

/// The binding broke (the Reaper moved, was hurt, or the body was moved or destroyed): the flesh comes
/// back, and the hive's cooldown is lifted so any Reaper can try again.
/datum/action/ability/activable/xeno/reaper/reanimate/proc/ritual_broken(mob/living/carbon/xenomorph/reaper/reaper, hivenumber)
	clear_hive_cooldown(hivenumber)
	if(QDELETED(reaper))
		return
	reaper.add_flesh(flesh_cost)
	reaper.balloon_alert(reaper, "the binding breaks!")
	to_chat(reaper, span_xenowarning("The binding breaks. Our flesh flows back into us, and we may try again."))

/// The ritual breaks if the Reaper is hurt, or the body is gone or no longer dead.
/datum/action/ability/activable/xeno/reaper/reanimate/proc/ritual_holds(mob/living/carbon/xenomorph/corpse, start_health)
	if(QDELETED(corpse) || corpse.stat != DEAD || QDELETED(xeno_owner) || xeno_owner.stat != CONSCIOUS)
		return FALSE
	if(xeno_owner.health < start_health)
		return FALSE
	return xeno_owner.Adjacent(corpse)

/// Raises the body with its caste and its player, who gets the usual call back to their body.
/datum/action/ability/activable/xeno/reaper/reanimate/proc/finish_revive(mob/living/carbon/xenomorph/corpse)
	if(QDELETED(corpse) || corpse.stat != DEAD)
		return FALSE
	corpse.revive()
	corpse.apply_damage(corpse.getMaxHealth()*0.9)
	if(corpse.stat == DEAD)
		return FALSE
	corpse.visible_message(span_danger("[corpse] twitches, then heaves itself up as the vessels withdraw!"))
	playsound(corpse, 'sound/voice/alien/4_xeno_roars.ogg', 50, TRUE)
	if(!corpse.client)
		var/mob/dead/observer/ghost = corpse.get_ghost()
		if(istype(ghost))
			notify_ghost(ghost, "<font size=3>A Reaper has raised your body! Return to it to fight again.</font>", ghost_sound = 'sound/effects/gladosmarinerevive.ogg', enter_text = "Enter", enter_link = "reentercorpse=1", source = corpse, action = NOTIFY_JUMP)
	xeno_message("[corpse] has been reanimated by [xeno_owner].", "xenoannounce", 3, xeno_owner.get_xeno_hivenumber())
	return TRUE

/// Starts the cooldown on every Reaper in the hive.
/datum/action/ability/activable/xeno/reaper/reanimate/proc/start_hive_cooldown(hivenumber)
	GLOB.reaper_revive_cooldown_until["[hivenumber]"] = world.time + REAPER_REVIVE_COOLDOWN
	for(var/mob/living/carbon/xenomorph/reaper/other_reaper in GLOB.alive_xeno_list)
		if(other_reaper.get_xeno_hivenumber() != hivenumber)
			continue
		var/datum/action/ability/activable/xeno/reaper/reanimate/other = other_reaper.actions_by_path[/datum/action/ability/activable/xeno/reaper/reanimate]
		other?.add_cooldown(REAPER_REVIVE_COOLDOWN)

/// Lifts the cooldown from every Reaper in the hive.
/datum/action/ability/activable/xeno/reaper/reanimate/proc/clear_hive_cooldown(hivenumber)
	GLOB.reaper_revive_cooldown_until -= "[hivenumber]"
	for(var/mob/living/carbon/xenomorph/reaper/other_reaper in GLOB.alive_xeno_list)
		if(other_reaper.get_xeno_hivenumber() != hivenumber)
			continue
		var/datum/action/ability/activable/xeno/reaper/reanimate/other = other_reaper.actions_by_path[/datum/action/ability/activable/xeno/reaper/reanimate]
		other?.clear_cooldown()
