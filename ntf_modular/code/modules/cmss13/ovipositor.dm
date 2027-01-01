// CM-SS13's ovipositor. The Queen roots herself to an egg sac: she lays eggs for free and tends the hive
// from afar, but can't move until she detaches. Numbers are CM's unless a comment says otherwise.

#define OVIPOSITOR_TRAIT "ovipositor"
#define OVIPOSITOR_GROW_TIME (20 SECONDS)
#define OVIPOSITOR_DETACH_TIME (5 SECONDS)
#define OVIPOSITOR_COOLDOWN (5 MINUTES)
#define OVIPOSITOR_DECAY_TIME (50 SECONDS)
/// Part of an egg made every second. CM makes 0.07 every two seconds, so an egg takes about 29 seconds.
#define OVIPOSITOR_EGGS_PER_SECOND 0.035
/// How far from herself she can plant eggs, and how far we look for eggs she already laid
#define OVIPOSITOR_EGG_RANGE 3
/// She stops laying once this many eggs that nobody planted are in range. CM stops at 25 things on her tile.
#define OVIPOSITOR_MAX_EGGS 25
/// Remote building takes this much longer
#define OVIPOSITOR_BUILD_TIME_MULT 1.2
/// Added to the cost multiplier of Plant Weeds, so that a normal node costs CM's 300 plasma instead of 75
#define OVIPOSITOR_WEED_COST_MULT 3
#define OVIPOSITOR_WEED_COOLDOWN (7 SECONDS)
/// The sac's sprite is 96 pixels wide and the Queen's 64. This lines them up, and pixel_w is left alone by animations.
#define OVIPOSITOR_PIXEL_W -13

// ***************************************
// *********** Is the ruler on one?
// ***************************************
/// Whether this hive's ruler is a Queen on her ovipositor
/datum/hive_status/proc/ruler_on_ovipositor()
	return !!living_xeno_ruler?.is_on_ovipositor()

/// Whether we're attached to an ovipositor. Only Queens can be.
/mob/living/carbon/xenomorph/proc/is_on_ovipositor()
	return FALSE

/mob/living/carbon/xenomorph/queen/is_on_ovipositor()
	return ovipositor

// ***************************************
// *********** Attaching and detaching
// ***************************************
/mob/living/carbon/xenomorph/queen
	/// Whether we're attached to an ovipositor
	var/ovipositor = FALSE
	/// How much of the next egg is done, from 0 to 1
	var/egg_progress = 0
	/// Set while a shuttle carries us, as that takes the sac along instead of tearing us off it
	var/carried_by_shuttle = FALSE
	/// What our icon was before we attached
	var/standing_icon
	/// What our move resist was before we attached
	var/standing_move_resist
	/// What we look around with while attached
	var/mob/camera/queen_eye/queen_eye

/// Roots us to a new ovipositor
/mob/living/carbon/xenomorph/queen/proc/attach_ovipositor()
	if(ovipositor || stat == DEAD || QDELETED(src) || !isturf(loc))
		return FALSE
	set_resting(FALSE)
	ovipositor = TRUE
	egg_progress = 0
	ADD_TRAIT(src, TRAIT_IMMOBILE, OVIPOSITOR_TRAIT)
	pulledby?.stop_pulling()
	anchored = TRUE
	standing_move_resist = get_move_resist()
	set_move_resist(MOVE_FORCE_OVERPOWERING)

	standing_icon = icon
	icon = 'ntf_modular/icons/cmss13/ovipositor.dmi'
	pixel_w = OVIPOSITOR_PIXEL_W
	// Flames are drawn for the standing sprite, so they stay over our tile.
	fire_overlay?.pixel_w = -OVIPOSITOR_PIXEL_W
	update_icons()

	update_ovipositor_abilities()
	xeno_message("The Queen has grown an ovipositor.", "xenoannounce", 3, hivenumber)
	return TRUE

/// Frees us and drops the sac on sac_turf. Forced is for death and the like, when the hive isn't told.
/mob/living/carbon/xenomorph/queen/proc/detach_ovipositor(forced = FALSE, turf/sac_turf = get_turf(src))
	if(!ovipositor)
		return FALSE
	ovipositor = FALSE
	QDEL_NULL(queen_eye)
	egg_progress = 0
	REMOVE_TRAIT(src, TRAIT_IMMOBILE, OVIPOSITOR_TRAIT)
	anchored = initial(anchored)
	set_move_resist(standing_move_resist)
	if(sac_turf)
		new /obj/structure/ovipositor(sac_turf)
	if(QDELING(src))
		return TRUE

	icon = standing_icon
	pixel_w = initial(pixel_w)
	fire_overlay?.pixel_w = 0
	update_icons()

	var/datum/action/ability/xeno_action/grow_ovipositor/grow_ability = actions_by_path[/datum/action/ability/xeno_action/grow_ovipositor]
	grow_ability?.add_cooldown()
	update_ovipositor_abilities()
	if(!forced)
		xeno_message("The Queen has shed her ovipositor.", "xenoannounce", 3, hivenumber)
	return TRUE

/// Switches our abilities between the standing and the attached set
/mob/living/carbon/xenomorph/queen/proc/update_ovipositor_abilities()
	var/datum/action/ability/activable/xeno/plant_weeds/weed_ability = actions_by_path[/datum/action/ability/activable/xeno/plant_weeds]
	weed_ability?.set_ovipositor_reach(ovipositor)
	var/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal/heal_ability = actions_by_path[/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal]
	heal_ability?.set_ovipositor_reach(ovipositor)
	var/datum/action/ability/activable/xeno/secrete_resin/resin_ability = get_resin_ability()
	for(var/datum/action/ability/design_ability AS in resin_ability?.design_abilities)
		if(istype(design_ability, /datum/action/ability/activable/xeno/place_design))
			var/datum/action/ability/activable/xeno/place_design/place_design = design_ability
			place_design.max_reach = ovipositor ? INFINITY : initial(place_design.max_reach)
	if(selected_ability?.blocked_by_ovipositor())
		selected_ability.deselect()
	update_action_buttons()

/mob/living/carbon/xenomorph/queen/on_death()
	detach_ovipositor(TRUE)
	return ..()

// These two leave remains made from our icon before they kill us.
/mob/living/carbon/xenomorph/queen/gib()
	detach_ovipositor(TRUE)
	return ..()

/mob/living/carbon/xenomorph/queen/dust()
	detach_ovipositor(TRUE)
	return ..()

/mob/living/carbon/xenomorph/queen/Destroy()
	detach_ovipositor(TRUE)
	return ..()

/// The weeds that feed the sac are our old hive's
/mob/living/carbon/xenomorph/queen/remove_from_hive()
	detach_ovipositor(TRUE)
	return ..()

/mob/living/carbon/xenomorph/queen/generic_evolution_checks(forced = FALSE)
	if(ovipositor && !forced)
		balloon_alert(src, "detach first!")
		return FALSE
	return ..()

// ***************************************
// *********** Staying put
// ***************************************
/mob/living/carbon/xenomorph/queen/Move(atom/newloc, direction, glide_size_override)
	if(ovipositor)
		return FALSE
	return ..()

/mob/living/carbon/xenomorph/queen/throw_at(atom/target, range, speed = 5, thrower, spin, flying = FALSE, targetted_throw = TRUE)
	if(ovipositor)
		return FALSE
	return ..()

/mob/living/carbon/xenomorph/queen/set_resting(rest, silent = TRUE)
	if(ovipositor && rest)
		return
	return ..()

/datum/component/jump/can_jump(atom/movable/jumper)
	if(isxeno(jumper))
		var/mob/living/carbon/xenomorph/xeno_jumper = jumper
		if(xeno_jumper.is_on_ovipositor())
			return FALSE
	return ..()

/mob/living/carbon/xenomorph/queen/onShuttleMove(turf/newT, turf/oldT, list/movement_force, move_dir, obj/docking_port/stationary/old_dock, obj/docking_port/mobile/moving_dock)
	carried_by_shuttle = TRUE
	. = ..()
	carried_by_shuttle = FALSE

/// Teleports and the like still move us, and leave the sac behind
/mob/living/carbon/xenomorph/queen/Moved(atom/old_loc, movement_dir)
	. = ..()
	if(!ovipositor || carried_by_shuttle || loc == old_loc || QDELETED(src))
		return
	to_chat(src, span_xenodanger("We are torn from our ovipositor!"))
	detach_ovipositor(TRUE, get_turf(old_loc))

// ***************************************
// *********** Looks
// ***************************************
/mob/living/carbon/xenomorph/queen/update_icons(state_change = TRUE)
	. = ..()
	// She hangs from the sac even when stunned, so this goes over the lying down sprites too.
	if(ovipositor && state_change)
		icon_state = "Normal Queen Ovipositor"

// ***************************************
// *********** Laying eggs
// ***************************************
/mob/living/carbon/xenomorph/queen/Life(seconds_per_tick, times_fired)
	. = ..()
	if(!ovipositor || notransform || stat != CONSCIOUS || incapacitated(TRUE))
		return
	egg_progress = min(egg_progress + OVIPOSITOR_EGGS_PER_SECOND * seconds_per_tick, 1)
	if(egg_progress >= 1 && lay_ovipositor_egg())
		egg_progress = 0

/// Lays an egg next to us for our sisters to carry off. Returns FALSE if too many already wait.
/mob/living/carbon/xenomorph/queen/proc/lay_ovipositor_egg()
	var/egg_count = 0
	for(var/obj/item/xeno_egg/laid_egg in range(OVIPOSITOR_EGG_RANGE, src))
		egg_count++
	if(egg_count >= OVIPOSITOR_MAX_EGGS)
		return FALSE

	var/list/turf/free_turfs = list()
	for(var/turf/open/nearby_turf in RANGE_TURFS(1, src))
		if(nearby_turf != loc && !isopenspaceturf(nearby_turf) && !is_blocked_turf(nearby_turf) && Adjacent(nearby_turf))
			free_turfs += nearby_turf
	var/turf/egg_turf = length(free_turfs) ? pick(free_turfs) : loc
	new /obj/item/xeno_egg(egg_turf, hivenumber)
	playsound(egg_turf, 'sound/effects/splat.ogg', 15, 1, SHORT_SOUND_RANGE)
	record_traps_created()
	return TRUE

/mob/living/carbon/xenomorph/queen/get_egg_planting_range()
	return ovipositor ? OVIPOSITOR_EGG_RANGE : ..()

/// Whether our own hive's weeds are on this turf
/mob/living/carbon/xenomorph/queen/proc/has_own_weeds(turf/checked_turf)
	var/obj/alien/weeds/found_weeds = locate() in checked_turf
	return found_weeds && !QDESTROYING(found_weeds) && issamexenohive(found_weeds)

// ***************************************
// *********** Grow and detach abilities
// ***************************************
/datum/xeno_caste/queen/New()
	. = ..()
	actions += list(
		/datum/action/ability/xeno_action/grow_ovipositor,
		/datum/action/ability/xeno_action/detach_ovipositor,
	)

/datum/action/ability/xeno_action/grow_ovipositor
	name = "Grow Ovipositor"
	action_icon = 'ntf_modular/icons/cmss13/ovipositor_action.dmi'
	action_icon_state = "grow_ovipositor"
	desc = "Root yourself to our weeds with an egg sac that lays eggs for your sisters to carry and plant. You can plant them up to three tiles away yourself. While attached you help the hive evolve and mature like an evolution tower. You can't move, spit or use your tail, but can look around as the Queen's Eye, and heal, spread weeds and secrete resin wherever our weeds are."
	ability_cost = 500
	cooldown_duration = OVIPOSITOR_COOLDOWN // Starts when we detach

/datum/action/ability/xeno_action/grow_ovipositor/should_show()
	return !xeno_owner?.is_on_ovipositor() && ..()

/datum/action/ability/xeno_action/grow_ovipositor/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(xeno_owner.is_on_ovipositor())
		return FALSE

/datum/action/ability/xeno_action/grow_ovipositor/on_cooldown_finish()
	if(owner && owner.stat != DEAD)
		to_chat(owner, span_xenonotice("We are ready to grow an ovipositor again."))
	return ..()

/datum/action/ability/xeno_action/grow_ovipositor/action_activate()
	var/mob/living/carbon/xenomorph/queen/queen = owner
	if(!istype(queen) || !can_grow_here(queen))
		return fail_activate()
	var/turf/growth_turf = queen.loc
	queen.visible_message(span_xenowarning("\The [queen] starts to grow an ovipositor."), \
		span_xenowarning("We start to grow an ovipositor. We must hold still for [OVIPOSITOR_GROW_TIME / 10] seconds."))
	if(!do_after(queen, OVIPOSITOR_GROW_TIME, NONE, growth_turf, BUSY_ICON_BUILD))
		return fail_activate()
	// Our hive, plasma and weeds may have changed in the meantime.
	if(QDELETED(src) || owner != queen || !can_use_action() || !can_grow_here(queen))
		return fail_activate()
	if(!queen.attach_ovipositor())
		return fail_activate()
	queen.visible_message(span_xenowarning("\The [queen] has grown an ovipositor!"), span_xenowarning("We have grown an ovipositor!"))
	succeed_activate()

/// Whether there are weeds and room for a sac under the Queen. Tells her what's wrong.
/datum/action/ability/xeno_action/grow_ovipositor/proc/can_grow_here(mob/living/carbon/xenomorph/queen/queen)
	var/turf/growth_turf = queen.loc
	if(!istype(growth_turf))
		return FALSE
	if(!queen.has_own_weeds(growth_turf))
		queen.balloon_alert(queen, "needs our weeds!")
		return FALSE
	return growth_turf.check_disallow_alien_fortification(queen) && growth_turf.check_alien_construction(queen)

/datum/action/ability/xeno_action/detach_ovipositor
	name = "Detach Ovipositor"
	action_icon = 'ntf_modular/icons/cmss13/ovipositor_action.dmi'
	action_icon_state = "grow_ovipositor"
	desc = "Leave your egg sac behind. It takes five minutes before you can grow another."

/datum/action/ability/xeno_action/detach_ovipositor/should_show()
	return xeno_owner?.is_on_ovipositor() && ..()

/datum/action/ability/xeno_action/detach_ovipositor/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(!xeno_owner.is_on_ovipositor())
		return FALSE

/datum/action/ability/xeno_action/detach_ovipositor/action_activate()
	var/mob/living/carbon/xenomorph/queen/queen = owner
	if(tgui_alert(queen, "Are you sure you want to remove your ovipositor? It takes 5 minutes before you can grow a new one.", "Detach Ovipositor", list("Yes", "No")) != "Yes")
		return fail_activate()
	if(QDELETED(src) || owner != queen || !can_use_action())
		return fail_activate()
	queen.visible_message(span_xenowarning("\The [queen] starts detaching itself from its ovipositor!"), \
		span_xenowarning("We start detaching ourselves from our ovipositor."))
	if(!do_after(queen, OVIPOSITOR_DETACH_TIME, NONE, null, BUSY_ICON_DANGER))
		return fail_activate()
	if(QDELETED(src) || owner != queen || !can_use_action())
		return fail_activate()
	flick("ovipositor_dismount", queen)
	// Lets the animation play. She may die or be moved during it, after which there's nothing to detach from.
	sleep(0.5 SECONDS)
	if(QDELETED(queen))
		return
	queen.detach_ovipositor()

// ***************************************
// *********** What we can't do while attached
// ***************************************
/// Whether our owner is on an ovipositor and can't use this from there. As in CM, that's fighting, resting
/// and anything done to a body or under our own feet. She can still slash what's next to her.
/datum/action/ability/proc/blocked_by_ovipositor()
	var/mob/living/carbon/xenomorph/queen/queen = owner
	if(!istype(queen) || !queen.ovipositor)
		return FALSE
	var/static/list/blocked_abilities = typecacheof(list(
		/datum/action/ability/xeno_action/xeno_resting,
		/datum/action/ability/xeno_action/place_acidwell,
		/datum/action/ability/xeno_action/place_jelly_pod,
		/datum/action/ability/xeno_action/place_stew_pod,
		/datum/action/ability/xeno_action/ready_charge,
		/datum/action/ability/activable/xeno/cocoon,
		/datum/action/ability/activable/xeno/corrosive_acid,
		/datum/action/ability/activable/xeno/devour,
		/datum/action/ability/activable/xeno/larval_growth_sting,
		/datum/action/ability/activable/xeno/neurotox_sting,
		/datum/action/ability/activable/xeno/psydrain,
		/datum/action/ability/activable/xeno/tail_stab,
		/datum/action/ability/activable/xeno/xeno_spit,
	))
	return is_type_in_typecache(src, blocked_abilities)

/// We must still be able to let go of someone we were carrying when we attached
/datum/action/ability/activable/xeno/devour/blocked_by_ovipositor()
	return !xeno_owner?.eaten_mob && ..()

/datum/action/ability/should_show()
	return ..() && !blocked_by_ovipositor()

/datum/action/ability/can_use_action(silent, override_flags, selecting)
	if(blocked_by_ovipositor())
		if(!silent)
			owner.balloon_alert(owner, "not on our ovipositor!")
		return FALSE
	return ..()

/// Nobody can feed plasma to a Queen on her ovipositor
/datum/action/ability/activable/xeno/transfer_plasma/can_use_ability(atom/A, silent = FALSE, override_flags)
	if(isxeno(A))
		var/mob/living/carbon/xenomorph/receiver = A
		if(receiver.is_on_ovipositor())
			if(!silent)
				to_chat(owner, span_warning("We can't give plasma to a Queen on her ovipositor."))
			return FALSE
	return ..()

// ***************************************
// *********** What we can do from afar
// ***************************************
/// Lets a Queen on her ovipositor plant nodes on any of our weeds, at CM's price
/datum/action/ability/activable/xeno/plant_weeds
	/// Whether we're being used from an ovipositor
	var/ovipositor_reach = FALSE

/datum/action/ability/activable/xeno/plant_weeds/proc/set_ovipositor_reach(new_reach)
	if(ovipositor_reach == new_reach)
		return
	ovipositor_reach = new_reach
	max_range = new_reach ? INFINITY : initial(max_range)
	cost_multiplier += new_reach ? OVIPOSITOR_WEED_COST_MULT : -OVIPOSITOR_WEED_COST_MULT
	cooldown_duration = new_reach ? OVIPOSITOR_WEED_COOLDOWN : initial(cooldown_duration)
	if(!new_reach && toggled)
		deselect()
	update_ability_cost()

/datum/action/ability/activable/xeno/plant_weeds/can_use_ability(atom/A, silent = FALSE, override_flags)
	. = ..()
	if(!. || !ovipositor_reach)
		return
	var/mob/living/carbon/xenomorph/queen/queen = owner
	var/turf/target_turf = get_turf(A)
	if(!is_on_connected_level(queen, target_turf))
		if(!silent)
			queen.balloon_alert(queen, "too far!")
		return FALSE
	if(!queen.has_own_weeds(target_turf) && !find_node_to_spread(target_turf))
		if(!silent)
			queen.balloon_alert(queen, "not next to our weeds!")
		return FALSE
	return target_turf.check_disallow_alien_fortification(queen, silent)

/datum/action/ability/activable/xeno/secrete_resin/use_ability(atom/A)
	if(!xeno_owner.is_on_ovipositor())
		return ..()
	// Quick building before the marines land already has no range.
	if(SSmonitor.gamestate == SHUTTERS_CLOSED && CHECK_BITFIELD(SSticker.mode?.round_type_flags, MODE_ALLOW_XENO_QUICKBUILD) && SSresinshaping.active)
		return ..()
	var/turf/target_turf = get_turf(A)
	if(!is_on_connected_level(xeno_owner, target_turf))
		xeno_owner.balloon_alert(xeno_owner, "too far!")
		return fail_activate()
	build_resin(target_turf, WEED_TAKES_TIME|WEED_USES_PLASMA|WEED_NOTIFY)

/datum/action/ability/activable/xeno/secrete_resin/get_wait()
	. = ..()
	if(xeno_owner.is_on_ovipositor())
		. *= OVIPOSITOR_BUILD_TIME_MULT

/datum/action/ability/activable/xeno/psychic_cure/queen_give_heal/check_distance(atom/target, silent)
	if(!xeno_owner.is_on_ovipositor())
		return ..()
	if(is_on_connected_level(xeno_owner, target))
		return TRUE
	if(!silent)
		xeno_owner.balloon_alert(xeno_owner, "too far!")
	return FALSE

// ***************************************
// *********** The shed sac
// ***************************************
/// What a Queen leaves behind when she detaches. Withers by itself, or bursts when broken.
/obj/structure/ovipositor
	name = "egg sac"
	desc = "A swollen sac of eggs and slime, torn from its Queen."
	icon = 'ntf_modular/icons/cmss13/ovipositor.dmi'
	icon_state = "ovipositor"
	pixel_x = -29 // Where it was while the Queen was attached
	density = FALSE
	anchored = FALSE
	max_integrity = 50
	obj_flags = CAN_BE_HIT|PROJ_IGNORE_DENSITY
	resistance_flags = UNACIDABLE|XENO_DAMAGEABLE
	destroy_sound = 'sound/effects/alien/egg_burst.ogg'

/obj/structure/ovipositor/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(decay)), OVIPOSITOR_DECAY_TIME)

/// Withers away into a dry husk
/obj/structure/ovipositor/proc/decay()
	new /obj/effect/decal/cleanable/ovipositor(loc)
	qdel(src)

/obj/structure/ovipositor/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	if(!disassembled && isturf(loc))
		new /obj/effect/decal/cleanable/ovipositor/burst(loc)
	return ..()

/obj/structure/ovipositor/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(xeno_attacker.a_intent != INTENT_HELP)
		return ..()
	xeno_attacker.visible_message(span_notice("\The [xeno_attacker] caresses \the [src] with its claws."), \
		span_notice("We caress \the [src] with our claws."))
	return FALSE

/// What's left of a sac. CM paints this onto the floor for good, ours can be washed off.
/obj/effect/decal/cleanable/ovipositor
	name = "withered egg sac"
	desc = "The dry husk of an egg sac."
	icon = 'ntf_modular/icons/cmss13/ovipositor.dmi'
	icon_state = "ovipositor_molted"
	pixel_x = -29
	layer = ABOVE_WEEDS_LAYER
	/// Played once, when we appear
	var/appear_animation = "ovipositor_decay"

/obj/effect/decal/cleanable/ovipositor/Initialize(mapload)
	. = ..()
	flick(appear_animation, src)

/obj/effect/decal/cleanable/ovipositor/burst
	name = "burst egg sac"
	desc = "The shredded remains of an egg sac."
	icon_state = "ovipositor_gibbed"
	appear_animation = "ovipositor_explosion"

#undef OVIPOSITOR_TRAIT
#undef OVIPOSITOR_GROW_TIME
#undef OVIPOSITOR_DETACH_TIME
#undef OVIPOSITOR_COOLDOWN
#undef OVIPOSITOR_DECAY_TIME
#undef OVIPOSITOR_EGGS_PER_SECOND
#undef OVIPOSITOR_EGG_RANGE
#undef OVIPOSITOR_MAX_EGGS
#undef OVIPOSITOR_BUILD_TIME_MULT
#undef OVIPOSITOR_WEED_COST_MULT
#undef OVIPOSITOR_WEED_COOLDOWN
#undef OVIPOSITOR_PIXEL_W
