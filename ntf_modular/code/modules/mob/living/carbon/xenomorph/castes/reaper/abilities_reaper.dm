// ***************************************
// *********** Base Reaper ability
// ***************************************

/// Every Reaper ability. Shows the Reaper's flesh on its button and checks the flesh cost.
/datum/action/ability/activable/xeno/reaper
	action_icon = 'ntf_modular/icons/Xeno/actions/reaper.dmi'
	/// Flesh resin spent on use. Plasma is ability_cost, as usual.
	var/flesh_cost = 0

/datum/action/ability/activable/xeno/reaper/give_action(mob/living/L)
	. = ..()
	var/mob/living/carbon/xenomorph/reaper/reaper = L
	if(istype(reaper))
		update_flesh_counter(reaper.flesh)

/datum/action/ability/activable/xeno/reaper/remove_action(mob/living/L)
	if(button)
		button.maptext = null
	return ..()

/// Writes `flesh` in the button's corner: red when there isn't enough for this ability.
/datum/action/ability/activable/xeno/reaper/proc/update_flesh_counter(flesh)
	if(!button)
		return
	var/colour = (flesh_cost && flesh < flesh_cost) ? "#ff6060" : "#ffb0b0"
	button.maptext = MAPTEXT_TINY_UNICODE("<span style='color:[colour]'>[flesh]</span>")
	button.maptext_x = 2
	button.maptext_y = 2
	button.maptext_width = 32

/datum/action/ability/activable/xeno/reaper/proc/get_reaper()
	var/mob/living/carbon/xenomorph/reaper/reaper = owner
	return istype(reaper) ? reaper : null

/datum/action/ability/activable/xeno/reaper/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!. || selecting || !flesh_cost)
		return
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	if(!reaper || !reaper.has_flesh(flesh_cost, silent))
		return FALSE

// ***************************************
// *********** Flesh Harvest
// ***************************************

/datum/action/ability/activable/xeno/reaper/flesh_harvest
	name = "Flesh Harvest"
	action_icon_state = "flesh_harvest"
	desc = "Tear the limbs from a host that can no longer be revived, for 150 flesh. Takes 4 seconds of standing still, once per body."
	ability_cost = REAPER_HARVEST_PLASMA
	cooldown_duration = REAPER_HARVEST_COOLDOWN
	target_flags = ABILITY_MOB_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_REAPER_FLESH_HARVEST,
	)

/datum/action/ability/activable/xeno/reaper/flesh_harvest/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return
	if(!reaper_can_harvest(target, silent))
		return FALSE
	if(!xeno_owner.Adjacent(target))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "get closer!")
		return FALSE

/// Only the permanently dead: no head, no working organs, or marked unrevivable. Each body once.
/datum/action/ability/activable/xeno/reaper/flesh_harvest/proc/reaper_can_harvest(atom/target, silent)
	var/mob/living/carbon/human/corpse = target
	if(!ishuman(corpse) || corpse.stat != DEAD || issynth(corpse) || isrobot(corpse))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "only dead hosts!")
		return FALSE
	if(!reaper_is_permadead(corpse))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "they are not cold enough!")
		return FALSE
	if(HAS_TRAIT(corpse, TRAIT_REAPER_HARVESTED))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "already harvested!")
		return FALSE
	return TRUE

/proc/reaper_is_permadead(mob/living/carbon/human/corpse)
	switch(corpse.check_defib())
		if(DEFIB_FAIL_DECAPITATED, DEFIB_FAIL_BRAINDEAD, DEFIB_FAIL_BAD_ORGANS)
			return TRUE
	if(!corpse.mind) //let em harvest npcs and shit immediately
		return TRUE
	return FALSE

/datum/action/ability/activable/xeno/reaper/flesh_harvest/use_ability(atom/target)
	var/mob/living/carbon/human/corpse = target
	xeno_owner.visible_message(span_danger("[xeno_owner] sinks its claws into [corpse] and starts pulling!"), \
		span_xenowarning("We start harvesting [corpse]..."))
	playsound(corpse, 'sound/effects/blobattack.ogg', 40, TRUE)
	if(!do_after(xeno_owner, REAPER_HARVEST_DELAY, NONE, corpse, BUSY_ICON_DANGER))
		xeno_owner.balloon_alert(xeno_owner, "harvest interrupted!")
		return fail_activate()
	if(!can_use_ability(corpse, FALSE, ABILITY_IGNORE_SELECTED_ABILITY|ABILITY_IGNORE_COOLDOWN))
		return fail_activate()
	finish_harvest(corpse)
	succeed_activate()
	add_cooldown()

/// Rips the arms and legs off and flings them out in a ring, then feeds the Reaper.
/datum/action/ability/activable/xeno/reaper/flesh_harvest/proc/finish_harvest(mob/living/carbon/human/corpse)
	ADD_TRAIT(corpse, TRAIT_REAPER_HARVESTED, TRAIT_REAPER_HARVESTED)
	var/turf/origin = get_turf(corpse)
	var/list/before = list()
	for(var/obj/item/limb/limb_item in origin)
		before += limb_item
	for(var/limb_name in list("l_arm", "r_arm", "l_leg", "r_leg"))
		var/datum/limb/limb = corpse.get_limb(limb_name)
		limb?.droplimb(FALSE, FALSE, FALSE, TRUE)
	var/list/torn = list()
	for(var/obj/item/limb/limb_item in range(1, origin))
		if(!(limb_item in before))
			torn += limb_item
	var/list/directions = GLOB.alldirs.Copy()
	for(var/obj/item/limb/limb_item AS in torn)
		var/direction = length(directions) ? pick_n_take(directions) : pick(GLOB.alldirs)
		limb_item.throw_at(get_ranged_target_turf(origin, direction, 2), 2, 1, xeno_owner, TRUE)
	corpse.visible_message(span_danger("[xeno_owner] tears [corpse] apart!"))
	corpse.set_undefibbable() //for npcs we early-killed
	playsound(origin, 'sound/effects/gib.ogg', 50, TRUE)
	gibs(origin)
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	reaper?.add_flesh(REAPER_HARVEST_GAIN)

// ***************************************
// *********** Rapture
// ***************************************

/datum/action/ability/activable/xeno/reaper/rapture
	name = "Rapture"
	action_icon_state = "rapture"
	desc = "Lunge at a target up to 3 tiles away, tearing into it and slowing it. Feeds us 60 flesh."
	cooldown_duration = REAPER_RAPTURE_COOLDOWN
	target_flags = ABILITY_MOB_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_REAPER_RAPTURE,
	)

/datum/action/ability/activable/xeno/reaper/rapture/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return
	var/mob/living/victim = target
	if(!isliving(victim) || victim.stat == DEAD || xeno_owner.issamexenohive(victim))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "can't rapture that!")
		return FALSE
	if(get_dist(xeno_owner, victim) > REAPER_RAPTURE_RANGE)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "too far!")
		return FALSE
	if(!line_of_sight(xeno_owner, victim, REAPER_RAPTURE_RANGE))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "no line of sight!")
		return FALSE

/datum/action/ability/activable/xeno/reaper/rapture/use_ability(atom/target)
	var/mob/living/victim = target
	xeno_owner.face_atom(victim)
	xeno_owner.do_attack_animation(victim, ATTACK_EFFECT_REDSLASH)
	playsound(victim, SFX_ALIEN_CLAW_FLESH, 40, TRUE)
	victim.visible_message(span_danger("[xeno_owner] lunges and rips into [victim]!"), \
		span_userdanger("[xeno_owner] lunges and rips into us!"))
	var/zone = ran_zone()
	victim.apply_damage(REAPER_RAPTURE_BRUTE, BRUTE, zone, MELEE, TRUE, FALSE, FALSE, 0, xeno_owner)
	victim.apply_damage(REAPER_RAPTURE_CLONE, CLONE, zone, 0, FALSE, FALSE, TRUE, 0, xeno_owner)
	victim.adjust_slowdown(REAPER_RAPTURE_SLOWDOWN)
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	if(reaper?.reaper_can_feed_on(victim))
		reaper.add_flesh(REAPER_RAPTURE_GAIN)
	succeed_activate()
	add_cooldown()

// ***************************************
// *********** Flesh Bloom
// ***************************************

/datum/action/ability/activable/xeno/reaper/flesh_bloom
	name = "Flesh Bloom"
	action_icon_state = "flesh_bloom"
	desc = "Spend 100 flesh to grow a 3x3 bloom up to 7 tiles away after a short, telegraphed wind-up. For 8 seconds it poisons and slows enemies on it, and heals our sisters."
	flesh_cost = REAPER_BLOOM_COST
	cooldown_duration = REAPER_BLOOM_COOLDOWN
	target_flags = ABILITY_TURF_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_REAPER_FLESH_BLOOM,
	)

/datum/action/ability/activable/xeno/reaper/flesh_bloom/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return
	var/turf/center = get_turf(target)
	if(!center || isclosedturf(center))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "can't grow there!")
		return FALSE
	if(get_dist(xeno_owner, center) > REAPER_BLOOM_RANGE)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "too far!")
		return FALSE
	if(!line_of_sight(xeno_owner, center, REAPER_BLOOM_RANGE))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "no line of sight!")
		return FALSE

/datum/action/ability/activable/xeno/reaper/flesh_bloom/use_ability(atom/target)
	var/turf/center = get_turf(target)
	var/list/turf/area_turfs = reaper_bloom_turfs(center)
	var/list/telegraphs = list()
	for(var/turf/bloom_turf AS in area_turfs)
		telegraphs += new /obj/effect/temp_visual/telegraphing/reaper_bloom(bloom_turf)
	playsound(center, 'sound/effects/blobattack.ogg', 40, TRUE)
	xeno_owner.visible_message(span_warning("Fleshy tendrils start creeping out from under [xeno_owner]!"), \
		span_xenowarning("We push our flesh outward..."))
	var/success = do_after(xeno_owner, REAPER_BLOOM_DELAY, NONE, xeno_owner, BUSY_ICON_DANGER)
	QDEL_LIST(telegraphs)
	if(!success)
		xeno_owner.balloon_alert(xeno_owner, "bloom interrupted!")
		return fail_activate()
	// The flesh is only spent once the wind-up finishes.
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	if(!reaper?.use_flesh(flesh_cost))
		return fail_activate()
	spawn_bloom(center)
	succeed_activate()
	add_cooldown()

/datum/action/ability/activable/xeno/reaper/flesh_bloom/proc/spawn_bloom(turf/center)
	for(var/turf/bloom_turf AS in reaper_bloom_turfs(center))
		var/obj/effect/xenomorph/reaper_bloom/existing = locate() in bloom_turf
		if(existing)
			qdel(existing)
		new /obj/effect/xenomorph/reaper_bloom(bloom_turf, xeno_owner)
	playsound(center, 'sound/effects/splat.ogg', 50, TRUE)

/// The open turfs of the 3x3 around `center`.
/proc/reaper_bloom_turfs(turf/center)
	. = list()
	for(var/turf/bloom_turf AS in RANGE_TURFS(1, center))
		if(isclosedturf(bloom_turf))
			continue
		. += bloom_turf

/obj/effect/temp_visual/telegraphing/reaper_bloom
	color = "#c02040"
	duration = REAPER_BLOOM_DELAY + 1 SECONDS

// ***************************************
// *********** Carrion Mantle
// ***************************************

/datum/action/ability/activable/xeno/reaper/carrion_mantle
	name = "Carrion Mantle"
	action_icon_state = "carrion_mantle"
	desc = "Spend 100 flesh to wrap ourselves or a sister within 5 tiles in flesh for 8 seconds: a 200 point shield that wears away, more armor and no knockdowns, but a little slower."
	flesh_cost = REAPER_MANTLE_COST
	cooldown_duration = REAPER_MANTLE_COOLDOWN
	target_flags = ABILITY_MOB_TARGET
	use_state_flags = ABILITY_TARGET_SELF
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_REAPER_CARRION_MANTLE,
	)

/datum/action/ability/activable/xeno/reaper/carrion_mantle/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/xenomorph/sister = target
	if(!isxeno(sister) || sister.stat == DEAD || !xeno_owner.issamexenohive(sister))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "only living sisters!")
		return FALSE
	if(sister == xeno_owner)
		return TRUE
	if(get_dist(xeno_owner, sister) > REAPER_MANTLE_RANGE)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "too far!")
		return FALSE
	if(!line_of_sight(xeno_owner, sister, REAPER_MANTLE_RANGE))
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "no line of sight!")
		return FALSE

/datum/action/ability/activable/xeno/reaper/carrion_mantle/use_ability(atom/target)
	var/mob/living/carbon/xenomorph/sister = target
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	if(!reaper?.use_flesh(flesh_cost))
		return fail_activate()
	sister.apply_status_effect(/datum/status_effect/reaper_carrion_mantle)
	playsound(sister, 'sound/effects/blobattack.ogg', 50, TRUE)
	if(sister != xeno_owner)
		xeno_owner.beam(sister, "medbeam", time = 0.5 SECONDS)
	sister.balloon_alert(xeno_owner, "mantled")
	succeed_activate()
	add_cooldown()

// ***************************************
// *********** Red Gas
// ***************************************

/datum/action/ability/activable/xeno/reaper/red_gas
	name = "Red Gas"
	action_icon_state = "red_gas"
	desc = "Send a line of red gas marching up to 7 tiles toward a point, widening as it goes. Each tile of gas costs 20 flesh, and the line stops where our flesh runs out."
	flesh_cost = REAPER_GAS_COST
	cooldown_duration = REAPER_GAS_COOLDOWN
	target_flags = ABILITY_TURF_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_REAPER_RED_GAS,
	)

/datum/action/ability/activable/xeno/reaper/red_gas/can_use_ability(atom/target, silent = FALSE, override_flags)
	. = ..()
	if(!.)
		return
	if(!get_turf(target))
		return FALSE

/datum/action/ability/activable/xeno/reaper/red_gas/use_ability(atom/target)
	var/list/turf/path = reaper_gas_path(get_turf(xeno_owner), get_turf(target))
	if(!length(path))
		return fail_activate()
	xeno_owner.visible_message(span_danger("[xeno_owner] exhales a stream of red gas!"), \
		span_xenowarning("We breathe out the red."))
	succeed_activate()
	add_cooldown()
	gas_step(path, 1, reaper_gas_side_dir(path))

/// The tiles of the line, from the Reaper outward, up to the range and stopping at walls.
/proc/reaper_gas_path(turf/start, turf/target)
	. = list()
	if(!start || !target)
		return
	if(start == target)
		. += start
		return
	for(var/turf/step_turf AS in get_line(start, target))
		if(get_dist(start, step_turf) > REAPER_GAS_RANGE)
			break
		if(isclosedturf(step_turf))
			break
		. += step_turf

/// The cardinal direction the line widens to: across the line's general direction.
/proc/reaper_gas_side_dir(list/turf/path)
	if(length(path) < 2)
		return NORTH
	var/turf/first = path[1]
	var/turf/last = path[length(path)]
	var/dx = last.x - first.x
	var/dy = last.y - first.y
	if(abs(dx) >= abs(dy))
		return NORTH
	return EAST

/// The line's width at `index`: 1 for the first third, 2 for the middle, 3 for the last.
/proc/reaper_gas_width(index, count)
	if(count <= 1)
		return 1
	var/progress = (index - 1) / (count - 1)
	if(progress >= 2 / 3)
		return 3
	if(progress >= 1 / 3)
		return 2
	return 1

/datum/action/ability/activable/xeno/reaper/red_gas/proc/gas_step(list/turf/path, index, side_dir)
	var/mob/living/carbon/xenomorph/reaper/reaper = get_reaper()
	if(!reaper || reaper.stat == DEAD || index > length(path))
		return
	var/turf/center = path[index]
	var/list/turf/gas_turfs = list(center)
	var/width = reaper_gas_width(index, length(path))
	if(width >= 2)
		gas_turfs += get_step(center, side_dir)
	if(width >= 3)
		gas_turfs += get_step(center, REVERSE_DIR(side_dir))
	for(var/turf/gas_turf AS in gas_turfs)
		if(!gas_turf || isclosedturf(gas_turf))
			continue
		if(!reaper.use_flesh(REAPER_GAS_COST, TRUE))
			reaper.balloon_alert(reaper, "out of flesh!")
			return
		var/obj/effect/xenomorph/reaper_gas/old_gas = locate() in gas_turf
		if(old_gas)
			qdel(old_gas)
		new /obj/effect/xenomorph/reaper_gas(gas_turf, reaper)
	playsound(center, 'sound/effects/smoke.ogg', 15, TRUE)
	if(index < length(path))
		addtimer(CALLBACK(src, PROC_REF(gas_step), path, index + 1, side_dir), REAPER_GAS_STEP)

/datum/action/ability/activable/xeno/tail_stab/reaper
	name = "Tail Stab"
	desc = "Strike a target within two tiles with a sharp tail for armor-piercing damage, stagger and slowdown. Deals more AP, damage, stagger and slowdown to grappled targets, structures and machinery. This steals a little bit of flesh."
	stab_description = "carving tail-jab!"

/mob/living/tail_stab_act(mob/living/carbon/xenomorph/xeno, damage, target_zone, penetration, structure_damage_multiplier, stab_description = "carving tail-stab!", disorientamount, can_hit_turf)
	. = ..()
	if(isxenoreaper(xeno) && ishuman(src) && !issynth(src) && !isrobot(src))
		var/mob/living/carbon/xenomorph/reaper/reppy = xeno
		reppy?.add_flesh(15)
