/obj/effect/temp_visual/behemoth
	name = "Behemoth"
	duration = 10 SECONDS


// ***************************************
// *********** Earth Pillar
// ***************************************
#define COMSIG_EARTH_PILLAR_DESTROY "earth_pillar_destroy"
#define EARTH_PILLAR_CLIMB_DELAY 1.5 SECONDS
#define EARTH_PILLAR_REPAIR_DELAY 1.4 SECONDS
#define EARTH_PILLAR_REPAIR_AMOUNT 0.1 // percent

/obj/structure/xeno/earth_pillar
	name = "earth pillar"
	icon = 'icons/effects/effects.dmi'
	icon_state = "earth_pillar"
	layer = MOB_BELOW_PIGGYBACK_LAYER
	density = TRUE
	coverage = INFINITY
	max_integrity = 500
	soft_armor = list(MELEE = 40, BULLET = 40, LASER = 40, ENERGY = 40, BOMB = 0, BIO = 100, FIRE = 100, ACID = 0)
	hit_sound = SFX_BEHEMOTH_EARTH_PILLAR_HIT
	destroy_sound = 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg'
	obj_flags = CAN_BE_HIT|BLOCKS_CONSTRUCTION
	xeno_structure_flags = IGNORE_WEED_REMOVAL|DEPART_DESTRUCTION_IMMUNE
	allow_pass_flags = PASS_LOW_STRUCTURE|PASS_THROW|PASS_AIR|PASS_WALKOVER
	hud_possible = list(HEALTH_HUD_XENO)
	/// The xeno owner that created this object. NOT the holder.
	var/mob/living/carbon/xenomorph/xeno_owner
	/// The atom that's currently holding this object.
	var/mob/living/carbon/xenomorph/current_holder
	/// References the dummy item created when this object is held.
	var/obj/item/pillar_item/dummy_item
	/// Visual overlay applied over this object. Mostly used for warning flashes.
	var/obj/effect/pillar_flash/flash_visual
	/// Cooldown for exploding so that we don't get infinite loops.
	COOLDOWN_DECLARE(explosion_cooldown)

/obj/structure/xeno/earth_pillar/Initialize(mapload, _hivenumber, mob/living/carbon/xenomorph/new_owner, health_reduction)
	. = ..()
	if(health_reduction)
		max_integrity -= floor(max_integrity * health_reduction)
		obj_integrity = max_integrity
	transform = matrix(rand(1, 360), MATRIX_ROTATE) // Variety is the spice of life.
	xeno_owner = new_owner
	flash_visual = new
	flash_visual.alpha = 0
	flash_visual.layer = layer + 0.01
	vis_contents += flash_visual
	AddComponent(/datum/component/climbable, EARTH_PILLAR_CLIMB_DELAY)
	setup_connections()
	RegisterSignal(src, COMSIG_MOVABLE_PRE_THROW, PROC_REF(pre_throw))
	prepare_huds()
	// We add this to ALL player huds. Everyone can see its health.
	for(var/datum/atom_hud/player_hud in GLOB.huds)
		player_hud.add_to_hud(src)
	update_visuals()
	RegisterSignals(src, list(COMSIG_ATOM_BULLET_ACT, COMSIG_ATOM_EX_ACT, COMSIG_ATOM_ATTACK_HAND, COMSIG_ATOM_ATTACK_HAND_ALTERNATE, COMSIG_ATOM_ATTACKBY), PROC_REF(update_visuals))

/obj/structure/xeno/earth_pillar/Destroy()
	vis_contents -= flash_visual
	QDEL_NULL(flash_visual)
	playsound(loc, 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg', 40, TRUE)
	new /obj/effect/temp_visual/behemoth/earth_pillar/creation/destruction(loc)
	if(xeno_owner)
		xeno_owner = null
	if(current_holder)
		force_drop()
	if(dummy_item)
		QDEL_NULL(dummy_item)
	return ..()

// Adds interactions specifically for Behemoths.
/obj/structure/xeno/earth_pillar/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = xeno_attacker.xeno_caste.melee_damage_type, armor_type = xeno_attacker.xeno_caste.melee_damage_armor, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	// If you're not a Behemoth, then you're unworthy of the rock. Begone, pleb.
	if(!isxenobehemoth(xeno_attacker))
		return
	// Using grab intent on a rock will let us grab it.
	if(xeno_attacker.a_intent == INTENT_GRAB)
		when_grabbed(xeno_attacker)
		return
	// Repairs the rock if it's damaged.
	if(xeno_attacker.a_intent == INTENT_HELP)
		// If it's at full integrity, then we don't need to do this.
		if(obj_integrity >= max_integrity)
			balloon_alert(xeno_attacker, "No repairs needed")
			return
		// While loop to make this repeat until we cancel it or finish repairing it.
		while(do_after(xeno_attacker, EARTH_PILLAR_REPAIR_DELAY, NONE, src, BUSY_ICON_CLOCK))
			var/repair_amount = max_integrity * EARTH_PILLAR_REPAIR_AMOUNT
			repair_damage(repair_amount, xeno_attacker)
			var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_attacker.ckey]
			xeno_stats.earth_pillar_repairs += repair_amount
			playsound(src, SFX_BEHEMOTH_EARTH_PILLAR_HIT, 15, TRUE, 5)
			// If it's back to full integrity, we can stop.
			if(obj_integrity >= max_integrity)
				balloon_alert(xeno_attacker, "Fully repaired ([obj_integrity]/[max_integrity])")
				return
			balloon_alert(xeno_attacker, "+[repair_amount] ([obj_integrity]/[max_integrity])")
	// Otherwise, we just get a cute little fluff interaction of the Behemoth eating rock.
	xeno_attacker.do_attack_animation(src)
	do_jitter_animation(jitter_loops = 1)
	playsound(src, 'sound/effects/alien/behemoth/earth_pillar_eating.ogg', 30, TRUE)
	xeno_attacker.visible_message(span_xenowarning("\The [xeno_attacker] eats away at the [src.name]!"), \
	span_xenonotice(BEHEMOTH_ROCK_EATING_MESSAGES), null, 5)
	return TRUE

// This isn't caught by signals, so we just add this to make sure the visuals update correctly.
/obj/structure/xeno/earth_pillar/take_damage(damage_amount, damage_type, armor_type, effects, attack_dir, armour_penetration, mob/living/blame_mob)
	. = ..()
	update_visuals()

/// Enables connections used to check for climbing and other stuff.
/obj/structure/xeno/earth_pillar/proc/setup_connections()
	var/static/list/connections = list(
		COMSIG_OBJ_TRY_ALLOW_THROUGH = PROC_REF(can_climb_over),
		COMSIG_FIND_FOOTSTEP_SOUND = TYPE_PROC_REF(/atom/movable, footstep_override),
		COMSIG_TURF_CHECK_COVERED = TYPE_PROC_REF(/atom/movable, turf_cover_check),
	)
	AddElement(/datum/element/connect_loc, connections)

/// Prepares this object to be thrown.
/obj/structure/xeno/earth_pillar/proc/pre_throw(datum/source)
	SIGNAL_HANDLER
	pixel_y = initial(pixel_y)
	RemoveElement(/datum/element/connect_loc)
	RegisterSignal(src, COMSIG_MOVABLE_POST_THROW, PROC_REF(post_throw))

/// Cleans up after this object is thrown.
/obj/structure/xeno/earth_pillar/proc/post_throw(datum/source)
	SIGNAL_HANDLER
	setup_connections()
	// COMSIG_MOVABLE_MOVED is used when Geocrush hits an Earth Pillar.
	// Refer to the geocrush_act proc further below in this file.
	UnregisterSignal(src, list(COMSIG_MOVABLE_POST_THROW, COMSIG_MOVABLE_MOVED))

/// Applies various changes when this object is held.
/obj/structure/xeno/earth_pillar/proc/when_grabbed(mob/grabber)
	anchored = FALSE
	density = FALSE
	obj_flags = NONE
	resistance_flags = RESIST_ALL
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	pixel_y = 20
	current_holder = grabber
	current_holder.held_pillar = src
	RegisterSignals(current_holder, list(COMSIG_QDELETING, COMSIG_MOB_DEATH), PROC_REF(force_drop))
	RegisterSignal(current_holder, COMSIG_MOVABLE_UPDATE_GLIDE_SIZE, PROC_REF(update_glide))
	RegisterSignal(current_holder, COMSIG_MOVABLE_MOVED, PROC_REF(holder_moved))
	forceMove(current_holder.loc)
	dummy_item = new(current_holder.loc)
	RegisterSignal(dummy_item, COMSIG_ITEM_ATTACK_TURF, PROC_REF(dummy_attack))
	RegisterSignal(dummy_item, COMSIG_ITEM_REMOVED_INVENTORY, PROC_REF(force_drop))
	current_holder.put_in_active_hand(dummy_item)

/// Resets all changes made when this object is dropped.
/obj/structure/xeno/earth_pillar/proc/when_dropped(datum/source, turf/dropped_turf)
	SIGNAL_HANDLER
	alpha = initial(alpha) // Changed by Earth Riser.
	anchored = initial(anchored)
	density = initial(density)
	obj_flags = initial(obj_flags)
	resistance_flags = initial(resistance_flags)
	layer = initial(layer)
	mouse_opacity = initial(mouse_opacity)
	pixel_y = initial(pixel_y)
	reset_glide_size()
	UnregisterSignal(current_holder, list(COMSIG_QDELETING, COMSIG_MOB_DEATH, COMSIG_MOVABLE_UPDATE_GLIDE_SIZE, COMSIG_MOVABLE_MOVED))
	forceMove(dropped_turf ? dropped_turf : current_holder.loc)
	current_holder.held_pillar = null
	current_holder = null
	if(dummy_item)
		QDEL_NULL(dummy_item)

/// Forces the object to be dropped.
/obj/structure/xeno/earth_pillar/proc/force_drop(datum/source)
	SIGNAL_HANDLER
	when_dropped(current_holder)

/// Updates the glide size to match our current holder's. Results in SMOOTH movement.
/obj/structure/xeno/earth_pillar/proc/update_glide(datum/source, target)
	SIGNAL_HANDLER
	set_glide_size(target)

/// Whenever the current holder moves, this object will follow.
/obj/structure/xeno/earth_pillar/proc/holder_moved(datum/source, atom/old_loc, movement_dir, forced, list/old_locs)
	SIGNAL_HANDLER
	forceMove(current_holder.loc)

/// When the dummy item is used to attack a turf, this object will be dropped on it.
/obj/structure/xeno/earth_pillar/proc/dummy_attack(datum/source, turf/attacked_turf, atom/user)
	SIGNAL_HANDLER
	if(current_holder.a_intent != INTENT_GRAB)
		return
	when_dropped(current_holder, attacked_turf)

/// Updates appearances, and the HUD elements.
/obj/structure/xeno/earth_pillar/proc/update_visuals(datum/source)
	SIGNAL_HANDLER
	update_appearance()
	var/image/holder = hud_list[HEALTH_HUD_XENO]
	if(!holder)
		return
	holder.pixel_x = -8
	holder.icon = 'icons/mob/hud/xeno_health.dmi'
	holder.icon_state = "health[obj_integrity ? max(round(obj_integrity * 100 / max_integrity, 10), 1) : 0]"

/// Makes the overlay flash to warn of an incoming action.
/obj/structure/xeno/earth_pillar/proc/warning_flash()
	animate(flash_visual, 0, flags = ANIMATION_END_NOW, alpha = initial(alpha))
	animate(0.2 SECONDS, alpha = 0)

/obj/item/pillar_item
	name = "Earth Pillar"
	icon = 'icons/effects/effects.dmi'
	icon_state = "earth_pillar_held"
	item_flags = NOBLUDGEON|DELONDROP|ITEM_ABSTRACT

/obj/effect/pillar_flash
	icon = 'icons/effects/effects.dmi'
	icon_state = "pillar_flash"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = TILE_BOUND


// ***************************************
// *********** Seize
// ***************************************
#define SEIZE_PASS_FLAGS (PASS_LOW_STRUCTURE|PASS_MOB|PASS_XENO)
#define SEIZE_SPEED 1

/datum/action/ability/activable/xeno/behemoth_seize
	name = "Seize"
	desc = "Dash towards a target Earth Pillar and grab it. Alternate use finds the nearest one for this purpose."
	action_icon = 'icons/Xeno/actions/runner.dmi'
	action_icon_state = "pounce"
	ability_cost = 40
	cooldown_duration = 12 SECONDS
	use_state_flags = ABILITY_USE_BUCKLED
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_BEHEMOTH_SEIZE,
		KEYBINDING_ALTERNATE = COMSIG_XENOABILITY_BEHEMOTH_SEIZE_ALTERNATE,
	)
	/// The range of this action, in tiles.
	var/action_range = 3

/datum/action/ability/activable/xeno/behemoth_seize/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	// Shouldn't be able to use this ability if you can't move.
	if(!xeno_owner.canmove)
		return FALSE

/datum/action/ability/activable/xeno/behemoth_seize/use_ability(atom/target)
	. = ..()
	// If it's not an Earth Pillar, we don't care about it.
	if(!isearthpillar(target))
		xeno_owner.balloon_alert(xeno_owner, "Not an Earth Pillar")
		return
	if(!line_of_sight(xeno_owner, target, WORLD_VIEW_NUM))
		xeno_owner.balloon_alert(xeno_owner, "No line of sight")
		return
	// Using this ability will automatically unbuckle us, to ensure it can happen.
	if(xeno_owner.buckled)
		xeno_owner.buckled.unbuckle_mob(xeno_owner, TRUE, FALSE)
	dash_to_pillar(target)

/// This ability's alternate use will try to find the nearest target and seize it.
/datum/action/ability/activable/xeno/behemoth_seize/alternate_action_activate()
	// Make sure we can actually use this ability before moving on.
	if(!can_use_action(TRUE))
		return
	var/obj/structure/xeno/earth_pillar/pillar_target
	for(var/turf/turf_checked AS in RANGE_TURFS(action_range, xeno_owner))
		if(!line_of_sight(xeno_owner, turf_checked, action_range))
			continue
		for(var/atom/movable/movable_checked in turf_checked)
			if(!isearthpillar(movable_checked))
				continue
			var/obj/structure/xeno/earth_pillar/pillar_checked = movable_checked
			// If someone's already holding this pillar, then it's an invalid target. Keep looking.
			if(pillar_checked.current_holder)
				continue
			// We got a target, so we can move on.
			pillar_target = pillar_checked
			break
	// If we don't have a target at this point, then the ability fails.
	if(!pillar_target)
		xeno_owner.balloon_alert(xeno_owner, "No pillar within range")
		return
	dash_to_pillar(pillar_target)

/// Dashes towards the nearest Earth Pillar in range and tries to grab it.
/datum/action/ability/activable/xeno/behemoth_seize/proc/dash_to_pillar(obj/structure/xeno/earth_pillar/target)
	// If we're already holding a pillar, drop it so we can grab the one we're targeting.
	if(xeno_owner.held_pillar)
		// If we're holding a pillar, but don't have the dummy item given by it, then it means we threw it.
		// In this scenario, we're not ready for grabbing another pillar, so we abort.
		if(!xeno_owner.held_pillar.dummy_item)
			return
		xeno_owner.held_pillar.when_dropped(xeno_owner)
	xeno_owner.add_pass_flags(SEIZE_PASS_FLAGS, XENO_TRAIT)
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(pre_move))
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_POST_THROW, PROC_REF(post_throw))
	xeno_owner.throw_at(target, action_range, SEIZE_SPEED, xeno_owner, targetted_throw = TRUE)
	target.warning_flash()
	var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
	xeno_stats.seize_uses++
	add_cooldown()
	succeed_activate()

/// Checks if there's an Earth Pillar in the tile we're about to move into, and grabs it if so, allowing movement to continue uninterrupted.
/datum/action/ability/activable/xeno/behemoth_seize/proc/pre_move(datum/source, atom/new_loc, direction)
	SIGNAL_HANDLER
	for(var/atom/movable/movable_checked AS in new_loc)
		if(!isearthpillar(movable_checked))
			continue
		var/obj/structure/xeno/earth_pillar/pillar_grabbed = movable_checked
		pillar_grabbed.when_grabbed(xeno_owner)
		xeno_owner.stop_throw() // We already have a pillar, so this ability should stop.

/// Cleans up after a throw is done.
/datum/action/ability/activable/xeno/behemoth_seize/proc/post_throw(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(xeno_owner, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_POST_THROW))
	xeno_owner.remove_pass_flags(SEIZE_PASS_FLAGS, XENO_TRAIT)


// ***************************************
// *********** Earth Riser
// ***************************************
#define EARTH_RISER_CREATION_RANGE 2 // tiles
#define EARTH_RISER_CREATION_COST 100
#define EARTH_RISER_THROW_DURATION 1.2 SECONDS
#define EARTH_RISER_THROW_RANGE 5 // tiles
#define EARTH_RISER_THROW_RADIUS 2 // tiles
#define EARTH_RISER_THROW_KNOCKDOWN 1 SECONDS
#define EARTH_RISER_THROW_STAGGER 5 // stacks
#define EARTH_RISER_THROW_SLOWDOWN 5 // stacks
#define EARTH_RISER_THROW_COOLDOWN 10 SECONDS
#define EARTH_RISER_THROW_COST 20

/datum/action/ability/activable/xeno/earth_riser
	name = "Earth Riser"
	desc = "Create or interact with an Earth Pillar. If holding one, you will instead throw it."
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	action_icon_state = "earth_riser"
	cooldown_duration = 45 SECONDS
	use_state_flags = ABILITY_USE_LYING|ABILITY_USE_BUCKLED|ABILITY_IGNORE_PLASMA|ABILITY_IGNORE_COOLDOWN
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_EARTH_RISER,
		KEYBINDING_ALTERNATE = COMSIG_XENOABILITY_EARTH_RISER_ALTERNATE,
	)
	/// List containing all currently active pillars created by this ability.
	var/list/obj/structure/xeno/earth_pillar/active_pillars
	/// The maximum amount of pillars that we can have active.
	/// Anything above the initial amount is assumed to be the result of a Shell mutation.
	var/creation_limit = 1

/datum/action/ability/activable/xeno/earth_riser/give_action(mob/living/L)
	. = ..()
	LAZYINITLIST(active_pillars)
	RegisterSignal(xeno_owner, COMSIG_MOB_DEATH, PROC_REF(clear_pillars))
	visual_references[VREF_MUTABLE_EARTH_PILLAR] = mutable_appearance(null, null, ACTION_LAYER_MAPTEXT, appearance_flags = RESET_COLOR)

/datum/action/ability/activable/xeno/earth_riser/remove_action(mob/living/L)
	clear_pillars()
	return ..()

/datum/action/ability/activable/xeno/earth_riser/clean_action()
	clear_pillars()
	return ..()

/datum/action/ability/activable/xeno/earth_riser/update_button_icon()
	. = ..()
	if(!. || !visual_references[VREF_MUTABLE_EARTH_PILLAR])
		return
	var/mutable_appearance/counter = visual_references[VREF_MUTABLE_EARTH_PILLAR]
	button.cut_overlay(counter)
	if(!creation_limit)
		return
	var/condition = creation_limit > 2 ? TRUE : FALSE
	counter.icon = condition ? null : action_icon
	counter.icon_state = condition ? null : "pillar_counter_[creation_limit][LAZYLEN(active_pillars)]" // for example, pillar_counter_11 means we have 1 pillar as a limit and 1 active pillar.
	counter.pixel_x = condition ? 16 : initial(counter.pixel_x)
	counter.pixel_y = condition ? -4 : initial(counter.pixel_y)
	counter.maptext = condition ? MAPTEXT("["[LAZYLEN(active_pillars)]/[creation_limit]"]") : null
	visual_references[VREF_MUTABLE_EARTH_PILLAR] = counter
	button.add_overlay(counter)

// Handles ability checks instead, mostly because we need the final target in the event of target correction.
// We also check for plasma costs and cooldowns here because some parts of this ability ignore them.
/datum/action/ability/activable/xeno/earth_riser/use_ability(atom/target)
	. = ..()
	if(!xeno_owner.incapacitated())
		// If we're holding an Earth Pillar, then we want to throw it.
		if(xeno_owner.held_pillar)
			if(xeno_owner.plasma_stored < EARTH_RISER_THROW_COST)
				xeno_owner.balloon_alert(xeno_owner, "Need [EARTH_RISER_THROW_COST - xeno_owner.plasma_stored] more plasma")
				return
			if(!action_cooldown_finished())
				xeno_owner.balloon_alert(xeno_owner, "Wait [cooldown_remaining()] seconds!")
				return
			if(!line_of_sight(xeno_owner, target, WORLD_VIEW_NUM))
				xeno_owner.balloon_alert(xeno_owner, "No line of sight")
				return
			throw_pillar(get_turf(target))
			return
		// If our target is an Earth Pillar, then we want to grab it. Plasma and cooldown are irrelevant for this.
		if(isearthpillar(target) && xeno_owner.Adjacent(target))
			var/obj/structure/xeno/earth_pillar/target_pillar = target
			target_pillar.when_grabbed(xeno_owner)
			return
	if(length(active_pillars) >= creation_limit)
		xeno_owner.balloon_alert(xeno_owner, "Creation limit reached ([creation_limit])")
		return
	if(xeno_owner.plasma_stored < EARTH_RISER_CREATION_COST)
		xeno_owner.balloon_alert(xeno_owner, "Need [EARTH_RISER_CREATION_COST - xeno_owner.plasma_stored] more plasma")
		return
	if(!action_cooldown_finished())
		xeno_owner.balloon_alert(xeno_owner, "Wait [cooldown_remaining()] seconds!")
		return
	target = get_turf(target)
	if((xeno_owner.client?.prefs?.toggles_gameplay & DIRECTIONAL_ATTACKS) && get_dist(xeno_owner, target) > EARTH_RISER_CREATION_RANGE) // When directional attacks are enabled, if the distance to our target exceeds the range, we correct the target.
		var/list/turf/line_to_target = get_line(xeno_owner, target)
		target = line_to_target[EARTH_RISER_CREATION_RANGE + 1] // Gives us the intended tile.
	if(!line_of_sight(xeno_owner, target, WORLD_VIEW_NUM)) // Check it again after correcting the target.
		xeno_owner.balloon_alert(xeno_owner, "No line of sight")
		return
	for(var/atom/atom_checked AS in target)
		if(!isobj(atom_checked))
			continue
		var/obj/object_checked = atom_checked
		if(object_checked.density && !(object_checked.allow_pass_flags & (PASS_MOB|PASS_XENO)) || object_checked.obj_flags & BLOCKS_CONSTRUCTION)
			xeno_owner.balloon_alert(xeno_owner, "Blocked")
			return
	create_pillar(target)

/// If there are any active pillars, destroys the oldest one.
/datum/action/ability/activable/xeno/earth_riser/alternate_action_activate()
	if(!can_use_action(FALSE))
		return
	if(!length(active_pillars))
		xeno_owner.balloon_alert(xeno_owner, "No active pillars")
		return
	var/obj/structure/xeno/earth_pillar/oldest_pillar = popleft(active_pillars)
	qdel(oldest_pillar)

/// Deletes all active pillars.
/datum/action/ability/activable/xeno/earth_riser/proc/clear_pillars(datum/source)
	SIGNAL_HANDLER
	if(length(active_pillars))
		QDEL_LAZYLIST(active_pillars)
	update_button_icon()

/// Creates an Earth Pillar at the target location.
/datum/action/ability/activable/xeno/earth_riser/proc/create_pillar(turf/target)
	for(var/atom/atom_checked AS in target)
		if(!isliving(atom_checked))
			continue
		step_away(atom_checked, target, 1, 1) // Displaced by a pillar spawning underneath.
	var/obj/structure/xeno/earth_pillar/new_pillar = new(target, xeno_owner.hivenumber, xeno_owner, creation_limit > initial(creation_limit) ? FOUNDATIONS_HEALTH_REDUCTION : FALSE)
	active_pillars += new_pillar
	RegisterSignal(new_pillar, COMSIG_QDELETING, PROC_REF(pillar_deleted))
	var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
	xeno_stats.earth_pillars_created++
	var/animation_time = 0.6 SECONDS
	animate(new_pillar, animation_time / 2, easing = SINE_EASING|EASE_OUT, pixel_z = new_pillar.pixel_z + 15)
	animate(animation_time / 2, easing = SINE_EASING|EASE_IN, flags = ANIMATION_CONTINUE, pixel_z = initial(new_pillar.pixel_z))
	playsound(xeno_owner, 'sound/effects/alien/behemoth/earth_pillar_landing.ogg', 30, TRUE)
	new /obj/effect/temp_visual/behemoth/earth_pillar/creation(target)
	add_cooldown(1 SECONDS)
	succeed_activate(EARTH_RISER_CREATION_COST)

/// Removes our reference to a pillar when it is deleted.
/datum/action/ability/activable/xeno/earth_riser/proc/pillar_deleted(datum/source)
	SIGNAL_HANDLER
	active_pillars -= source
	add_cooldown()

/// 'Throws' our currently held pillar towards a target.
/datum/action/ability/activable/xeno/earth_riser/proc/throw_pillar(turf/target)
	xeno_owner.held_pillar.alpha = 0
	QDEL_NULL(xeno_owner.held_pillar.dummy_item)
	var/obj/effect/temp_visual/behemoth/earth_pillar/thrown/throw_visual = new(xeno_owner.loc)
	var/animation_time = EARTH_RISER_THROW_DURATION - 0.21 SECONDS // For some reason the animation sequence below is taking longer than the given duration. BYOND fuckery?
	animate(throw_visual, animation_time / 2, easing = CIRCULAR_EASING|EASE_OUT, pixel_z = xeno_owner.held_pillar.y + 40 - get_dist(xeno_owner.held_pillar, target) * 6)
	animate(animation_time / 2, easing = CIRCULAR_EASING|EASE_IN, flags = ANIMATION_CONTINUE, pixel_z = (target.y - xeno_owner.held_pillar.y) * ICON_SIZE_Y)
	animate(animation_time, flags = ANIMATION_PARALLEL, pixel_w = (target.x - xeno_owner.held_pillar.x) * ICON_SIZE_X)
	var/list/turf/affected_turfs = filled_circle_turfs(target, EARTH_RISER_THROW_RADIUS)
	for(var/turf/turf_checked AS in affected_turfs)
		for(var/atom/movable/movable_checked AS in turf_checked)
			if(!isearthpillar(movable_checked))
				continue
			affected_turfs += filled_circle_turfs(turf_checked, EARTH_RISER_THROW_RADIUS) // Other pillars will mirror the explosion, and we'd like to include them in warnings.
			var/obj/structure/xeno/earth_pillar/affected_pillar = movable_checked
			affected_pillar.warning_flash()
	var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
	xeno_stats.earth_pillars_thrown++
	xeno_warning(affected_turfs, EARTH_RISER_THROW_DURATION, COLOR_DARK_MODERATE_ORANGE)
	addtimer(CALLBACK(src, PROC_REF(pillar_post_throw), target), EARTH_RISER_THROW_DURATION)
	add_cooldown(EARTH_RISER_THROW_COOLDOWN)
	succeed_activate(EARTH_RISER_THROW_COST)

/// Handles anything that should happen after the pillar's throw concludes.
/datum/action/ability/activable/xeno/earth_riser/proc/pillar_post_throw(turf/target)
	playsound(xeno_owner, 'sound/effects/alien/behemoth/earth_pillar_landing.ogg', 30, TRUE)
	new /obj/effect/temp_visual/behemoth/earth_pillar/landing(target)
	pillar_landing(target, list(xeno_owner.held_pillar))
	xeno_owner.held_pillar.when_dropped(xeno_owner, target)

/// When the pillar lands after being thrown, it will apply various effects around it.
/datum/action/ability/activable/xeno/earth_riser/proc/pillar_landing(turf/target, list/pillars_hit)
	for(var/turf/turf_checked AS in filled_circle_turfs(target, EARTH_RISER_THROW_RADIUS))
		for(var/atom/movable/movable_checked AS in turf_checked)
			if(isearthpillar(movable_checked) && movable_checked.density && !(movable_checked in pillars_hit))
				pillars_hit += movable_checked
				pillar_landing(movable_checked.loc, pillars_hit) // Pillars hit by this will mirror this proc. pillars_hit ensures this doesn't repeat infinitely.
				continue
			if(!isliving(movable_checked) || xeno_owner.issamexenohive(movable_checked))
				continue
			var/mob/living/hit_living = movable_checked
			if(hit_living.stat == DEAD)
				continue
			if(hit_living.loc == get_turf(target)) // Additional effects if a pillar lands on top of someone.
				hit_living.AdjustKnockdown(EARTH_RISER_THROW_KNOCKDOWN)
				hit_living.apply_damage(xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier, BRUTE, xeno_owner.zone_selected, NONE, FALSE, FALSE, TRUE, xeno_owner.xeno_caste.melee_ap, xeno_owner)
			hit_living.adjust_stagger(EARTH_RISER_THROW_STAGGER)
			hit_living.slowdown(EARTH_RISER_THROW_SLOWDOWN)
			hit_living.apply_damage(xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier, STAMINA, xeno_owner.zone_selected, NONE, FALSE, FALSE, TRUE, xeno_owner.xeno_caste.melee_ap, xeno_owner)
			step_towards(hit_living, target, get_dist(hit_living, target) - 1) // Drags you in.

/obj/effect/temp_visual/behemoth/earth_pillar
	name = "Earth Pillar"
	icon = 'icons/effects/effects.dmi'
	layer = ABOVE_MOB_LAYER

/obj/effect/temp_visual/behemoth/earth_pillar/creation
	icon = 'icons/effects/96x96.dmi'
	icon_state = "pillar_creation"
	duration = 0.4 SECONDS
	pixel_w = -32
	pixel_z = -32

/obj/effect/temp_visual/behemoth/earth_pillar/creation/Initialize(mapload)
	. = ..()
	animate(src, duration, alpha = 0)
	for(var/i in 1 to rand(6, 10))
		new /obj/effect/temp_visual/behemoth/earth_pillar/debris(loc)

/obj/effect/temp_visual/behemoth/earth_pillar/creation/destruction
	pixel_z = -24

/obj/effect/temp_visual/behemoth/earth_pillar/debris
	icon_state = "pillar_debris"
	layer = TANK_DECORATION_LAYER
	duration = 4 SECONDS

/obj/effect/temp_visual/behemoth/earth_pillar/debris/Initialize(mapload)
	. = ..() // I fucking hate matrices so much holy SHIT
	var/matrix/m1 = matrix(randfloat(0.4, 0.8), MATRIX_SCALE)
	var/matrix/m2 = m1.Multiply(matrix(rand(1, 360), MATRIX_ROTATE))
	transform = m2
	var/new_z = pixel_z + rand(-10, 10)
	animate(src, 0.4 SECONDS, easing = SINE_EASING|EASE_IN, pixel_z = new_z + rand(10, 40))
	animate(0.6 SECONDS, easing = BOUNCE_EASING, flags = ANIMATION_CONTINUE, pixel_z = new_z)
	animate(1 SECONDS, flags = ANIMATION_PARALLEL, pixel_w = pixel_w + rand(-50, 50), transform = m2.Multiply(matrix(rand(60, 1080), MATRIX_ROTATE)))
	animate(2.5 SECONDS, flags = ANIMATION_CONTINUE)
	animate(0.5 SECONDS, flags = ANIMATION_CONTINUE, alpha = 0)

/obj/effect/temp_visual/behemoth/earth_pillar/thrown
	icon_state = "earth_pillar"
	duration = EARTH_RISER_THROW_DURATION

/obj/effect/temp_visual/behemoth/earth_pillar/landing
	icon = 'icons/effects/96x96.dmi'
	icon_state = "pillar_landing"
	duration = 0.53 SECONDS
	pixel_w = -32
	pixel_z = -42

/obj/effect/temp_visual/behemoth/earth_pillar/landing/Initialize(mapload)
	. = ..()
	transform = matrix(0.7, MATRIX_SCALE)
	animate(src, duration, alpha = 0)


// ***************************************
// *********** Landslide
// ***************************************
#define LANDSLIDE_RANGE 5
#define LANDSLIDE_WIND_UP 0.5 SECONDS
#define LANDSLIDE_SPEED 1
#define LANDSLIDE_DAMAGE_MECHA_MODIFIER 1.5
#define LANDSLIDE_DAMAGE_VEHICLE_MODIFIER 10
#define LANDSLIDE_DAMAGE_LIVING_MULTIPLIER 0.8 // percent
#define LANDSLIDE_KNOCKDOWN_DURATION 0.7 SECONDS

/datum/action/ability/activable/xeno/landslide
	name = "Landslide"
	desc = "Charge forward in the nearest cardinal direction, affecting eligible targets in a wide path."
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	action_icon_state = "landslide"
	ability_cost = 40
	cooldown_duration = 20 SECONDS
	keybind_flags = ABILITY_KEYBIND_USE_ABILITY
	target_flags = ABILITY_TURF_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_LANDSLIDE,
		KEYBINDING_ALTERNATE = COMSIG_XENOABILITY_LANDSLIDE_SELECT,
	)
	/// List of atoms we've hit with Landslide, so that we don't affect them multiple times.
	var/list/atoms_hit
	/// Stores the visual effect for when we're charging.
	var/obj/effect/landslide_charge/charge_visual

/datum/action/ability/activable/xeno/landslide/on_cooldown_finish()
	. = ..()
	if(xeno_owner.stat >= DEAD)
		return
	xeno_owner.playsound_local(xeno_owner, 'sound/effects/alien/new_larva.ogg', 20, 0)
	xeno_owner.balloon_alert(xeno_owner, "[initial(name)] ready")

/datum/action/ability/activable/xeno/landslide/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(!xeno_owner.canmove)
		return FALSE
	return TRUE

/datum/action/ability/activable/xeno/landslide/use_ability(atom/target)
	. = ..()
	if(!target)
		return
	var/direction = get_cardinal_dir(xeno_owner, target)
	target = get_ranged_target_turf(target, direction, LANDSLIDE_RANGE)
	// If the tile in front of us is blocked, or if we're targeting the tile we're on, we abort.
	if(LinkBlocked(xeno_owner.loc, get_step(xeno_owner, direction), pass_flags_checked = PASS_AIR) || xeno_owner.loc == get_turf(target))
		xeno_owner.balloon_alert(xeno_owner, "No space!")
		return
	xeno_owner.set_canmove(FALSE)
	xeno_owner.face_atom(target)
	playsound(xeno_owner, 'sound/effects/alien/behemoth/landslide_roar.ogg', 40, TRUE)
	new /obj/effect/temp_visual/behemoth/landslide/dust(xeno_owner.loc, direction)
	xeno_warning(get_affected_turfs(direction), LANDSLIDE_WIND_UP + 0.5 SECONDS, COLOR_ORANGE)
	addtimer(CALLBACK(src, PROC_REF(start_charge), target, direction), LANDSLIDE_WIND_UP)
	succeed_activate()
	add_cooldown()

/// Gets a list of the turfs affected by this ability.
/datum/action/ability/activable/xeno/landslide/proc/get_affected_turfs(direction)
	var/list/turf/affected_turfs = list()
	for(var/angle in list(-90, 0, 90))
		var/step = angle ? get_step(xeno_owner, turn(direction, angle)) : xeno_owner.loc
		var/list/turf/turf_line = get_line(step, check_path(step, get_ranged_target_turf(step, direction, LANDSLIDE_RANGE + 1), pass_flags_checked = PASS_AIR))
		affected_turfs += turf_line
		for(var/turf/turf_checked AS in turf_line)
			for(var/atom/movable/movable_checked AS in turf_checked)
				if(!isearthpillar(movable_checked))
					continue
				// Pillars extend the range of the ability, and should have warnings too.
				affected_turfs += get_line(movable_checked, check_path(movable_checked, get_ranged_target_turf(movable_checked, direction, LANDSLIDE_RANGE), pass_flags_checked = PASS_AIR))
				var/obj/structure/xeno/earth_pillar/hit_pillar = movable_checked
				hit_pillar.warning_flash()
	return affected_turfs

/// Throws the user towards a target after setting them up.
/datum/action/ability/activable/xeno/landslide/proc/start_charge(target, direction)
	var/animation_time = (LANDSLIDE_RANGE - (LANDSLIDE_SPEED - 1)) * 0.8 // This is a Hail Mary, by the way.
	animate(xeno_owner, animation_time / 2, easing = CIRCULAR_EASING|EASE_OUT, flags = ANIMATION_END_NOW, pixel_z = xeno_owner.pixel_y + LANDSLIDE_RANGE)
	animate(animation_time / 2, easing = CIRCULAR_EASING|EASE_IN, pixel_z = initial(xeno_owner.pixel_y))
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(owner_pre_move))
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_move))
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_IMPACT, PROC_REF(owner_impact))
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_POST_THROW, PROC_REF(end_charge))
	LAZYINITLIST(atoms_hit)
	on_move(xeno_owner, xeno_owner.loc, direction) // Needed to catch things right next to us when we start our charge.
	playsound(xeno_owner.loc, 'sound/effects/alien/behemoth/landslide_charge.ogg', 30, TRUE)
	xeno_owner.throw_at(target, LANDSLIDE_RANGE, LANDSLIDE_SPEED, xeno_owner)
	charge_visual = new(null, direction)
	xeno_owner.vis_contents += charge_visual
	animate(charge_visual, animation_time, alpha = 0)

/// Checks if the tile we're about to move into doesn't have anything that can block us.
/datum/action/ability/activable/xeno/landslide/proc/owner_pre_move(datum/source, atom/newloc, direction)
	SIGNAL_HANDLER
	for(var/atom/movable/movable_checked AS in get_turf(newloc))
		if(movable_checked in atoms_hit)
			continue
		if(istype(movable_checked, /obj/structure/razorwire) && movable_checked.anchored) // Razorwire will stop our charge and entangle us. Effects partially mirrored from Crusher's charge.
			end_charge()
			var/obj/structure/razorwire/hit_razorwire = movable_checked
			playsound(hit_razorwire.loc, 'sound/effects/barbed_wire_movement.ogg', 25, 1, MEDIUM_SOUND_RANGE)
			var/razorwire_damage = xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier
			hit_razorwire.take_damage(razorwire_damage, xeno_owner.xeno_caste.melee_damage_type, xeno_owner.xeno_caste.melee_damage_armor, TRUE, get_dir(hit_razorwire, xeno_owner), xeno_owner.xeno_caste.melee_ap, xeno_owner)
			var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
			xeno_stats.melee_damage += razorwire_damage
			xeno_stats.landslide_damage += razorwire_damage
			hit_razorwire.update_icon()
			xeno_owner.forceMove(hit_razorwire.loc) // This automatically entangles us. Refer to razorwire's on_cross proc.
			xeno_owner.Paralyze(0.5 SECONDS)
			INVOKE_ASYNC(xeno_owner, TYPE_PROC_REF(/mob/living/carbon/xenomorph, apply_damage), RAZORWIRE_BASE_DAMAGE * RAZORWIRE_MIN_DAMAGE_MULT_MED, BRUTE, sharp = TRUE, updating_health = TRUE)
			return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
		if(istype(movable_checked, /obj/machinery/vending))
			var/obj/machinery/vending/hit_vending = movable_checked
			playsound(hit_vending.loc, 'sound/effects/meteorimpact.ogg', 30, TRUE)
			hit_vending.tip_over()

/datum/action/ability/activable/xeno/landslide/on_move(atom/source, atom/old_loc, move_dir, forced)
	new /obj/effect/temp_visual/after_image(get_turf(old_loc), xeno_owner)
	var/list/turf/target_turfs = list()
	// Get the turfs we're affecting with our charge.
	for(var/angle in list(-90, 45, 0, 45, 90))
		target_turfs += get_step(xeno_owner, angle ? turn(move_dir, angle) : move_dir)
	// Then we start checking those turfs and applying effects.
	for(var/turf/target_turf AS in target_turfs)
		for(var/atom/movable/target_movable AS in target_turf)
			if(target_movable in atoms_hit)
				continue
			if(isliving(target_movable))
				var/mob/living/target_living = target_movable
				if(target_living.stat == DEAD || target_living.lying_angle || xeno_owner.issamexenohive(target_living))
					continue
				living_hit(target_living)
				continue
			if(isobj(target_movable))
				if(istype(target_movable, /obj/structure/mineral_door/resin) || istype(target_movable, /obj/structure/razorwire)) // Exclusions. We go through resin doors, and razorwire stops us.
					continue
				var/obj/target_object = target_movable
				if(!target_object.density || target_object.allow_pass_flags & PASS_MOB || target_object.resistance_flags & INDESTRUCTIBLE)
					continue
				if(isearthpillar(target_object)) // Pillars get thrown in the direction we're charging.
					var/obj/structure/xeno/earth_pillar/target_pillar = target_object
					RegisterSignal(target_pillar, COMSIG_MOVABLE_IMPACT, PROC_REF(pillar_hit))
					target_pillar.throw_at(get_ranged_target_turf(target_pillar, move_dir, LANDSLIDE_RANGE), LANDSLIDE_RANGE, 1, xeno_owner)
					atoms_hit += target_pillar
					var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
					xeno_stats.earth_pillars_thrown++
					continue
				if(isvehicle(target_object)) // Vehicles take increased damage.
					var/obj/vehicle/target_vehicle = target_object
					var/vehicle_damage = xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier * (ismecha(target_vehicle) ? LANDSLIDE_DAMAGE_MECHA_MODIFIER : LANDSLIDE_DAMAGE_VEHICLE_MODIFIER)
					target_vehicle.take_damage(vehicle_damage, xeno_owner.xeno_caste.melee_damage_type, xeno_owner.xeno_caste.melee_damage_armor, null, get_dir(target_vehicle, xeno_owner), xeno_owner.xeno_caste.melee_ap, xeno_owner)
					var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
					xeno_stats.melee_damage += vehicle_damage
					xeno_stats.landslide_damage += vehicle_damage
					atoms_hit += target_vehicle
					continue

/// Adds effects for when we make impact against something.
/datum/action/ability/activable/xeno/landslide/proc/owner_impact(datum/source, atom/hit_atom, speed)
	SIGNAL_HANDLER
	var/turf/hit_turf = get_turf(hit_atom)
	playsound(hit_turf, 'sound/effects/alien/behemoth/landslide_impact.ogg', 30, TRUE)
	new /obj/effect/temp_visual/behemoth/landslide/impact(hit_turf, get_dir(hit_turf, xeno_owner))

/// Adds effects for when we hit a living target.
/datum/action/ability/activable/xeno/landslide/proc/living_hit(mob/living/hit_living)
	SIGNAL_HANDLER
	if(hit_living.buckled)
		hit_living.buckled.unbuckle_mob(hit_living, TRUE)
	playsound(hit_living.loc, 'sound/effects/alien/behemoth/landslide_hit.ogg', 30, TRUE)
	INVOKE_ASYNC(hit_living, TYPE_PROC_REF(/mob, emote), "pain")
	hit_living.Knockdown(LANDSLIDE_KNOCKDOWN_DURATION)
	var/damage = xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier * LANDSLIDE_DAMAGE_LIVING_MULTIPLIER
	hit_living.apply_damage(damage, xeno_owner.xeno_caste.melee_damage_type, ran_zone(), xeno_owner.xeno_caste.melee_damage_armor, FALSE, FALSE, TRUE, xeno_owner.xeno_caste.melee_ap, xeno_owner)
	var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
	xeno_stats.melee_damage += damage
	xeno_stats.landslide_damage += damage
	atoms_hit += hit_living

/// Pillars making impact with an atom will mirror Landslide's effects.
/datum/action/ability/activable/xeno/landslide/proc/pillar_hit(datum/source, atom/hit_atom, speed)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_MOVABLE_IMPACT)
	owner_impact(source, hit_atom, speed)
	if(!isliving(hit_atom) || xeno_owner.issamexenohive(hit_atom))
		return
	var/mob/living/hit_living = hit_atom
	if(hit_living.stat == DEAD)
		return
	hit_living.knockback(xeno_owner, 1, 1)
	living_hit(hit_living)

/// Handles any events that should happen when hitting a living target.
/datum/action/ability/activable/xeno/landslide/proc/end_charge(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(xeno_owner, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_IMPACT, COMSIG_MOVABLE_POST_THROW))
	if(xeno_owner.throwing)
		xeno_owner.stop_throw()
	xeno_owner.set_canmove(TRUE)
	xeno_owner.vis_contents -= charge_visual
	QDEL_NULL(charge_visual)
	LAZYNULL(atoms_hit)

/obj/effect/temp_visual/behemoth/landslide/dust
	icon = 'icons/effects/effects.dmi'
	icon_state = "landslide_dust"
	layer = MOB_BELOW_PIGGYBACK_LAYER
	duration = 1.1 SECONDS

/obj/effect/temp_visual/behemoth/landslide/dust/Initialize(mapload, direction)
	. = ..()
	var/variant = pick(0, 1)
	var/pixel_mod = 10
	var/animation_time = duration - duration * 0.2
	switch(direction) // Hand picked offsets. Will need adjustments if Behemoth's sprite ever changes.
		if(NORTH)
			pixel_w += variant ? -12 : 12
			pixel_z -= 2
			animate(src, animation_time, easing = CIRCULAR_EASING|EASE_OUT, alpha = 0, pixel_z = pixel_z - pixel_mod)
		if(SOUTH)
			pixel_w += variant ? -11 : 11
			pixel_z -= 13
			animate(src, animation_time, easing = CIRCULAR_EASING|EASE_OUT, alpha = 0, pixel_z = pixel_z + pixel_mod)
		if(WEST)
			pixel_w += variant ? -25 : -12
			pixel_z -= 13
			animate(src, animation_time, easing = CIRCULAR_EASING|EASE_OUT, alpha = 0, pixel_w = pixel_w + pixel_mod)
		if(EAST)
			pixel_w += variant ? 18 : 31
			pixel_z -= 13
			animate(src, animation_time, easing = CIRCULAR_EASING|EASE_OUT, alpha = 0, pixel_w = pixel_w - pixel_mod)

/obj/effect/temp_visual/behemoth/landslide/impact
	icon = 'icons/effects/96x96.dmi'
	icon_state = "landslide_impact"
	layer = MOB_BELOW_PIGGYBACK_LAYER
	duration = 0.5 SECONDS
	pixel_w = -32
	pixel_z = -32

/obj/effect/temp_visual/behemoth/landslide/impact/Initialize(mapload, direction)
	. = ..()
	transform = matrix(dir2angle(ISDIAGONALDIR(direction) ? closest_cardinal_dir(direction) : direction), MATRIX_ROTATE)
	animate(src, duration, alpha = 0)
	switch(direction) // Hand picked offsets.
		if(NORTH)
			pixel_w += 1
			pixel_z += 12
		if(SOUTH)
			pixel_w += 1
			pixel_z -= 12
		if(WEST)
			pixel_w -= 12
			pixel_z += 1
		if(EAST)
			pixel_w += 12
			pixel_z += 1

/obj/effect/temp_visual/behemoth/landslide/dust/charge/do_animation(direction)
	animate(src, alpha = 0, time = duration - duration * 0.2, easing = CIRCULAR_EASING|EASE_OUT)

/obj/effect/temp_visual/behemoth/landslide/hit
	icon = 'icons/effects/effects.dmi'
	icon_state = "landslide_hit"
	duration = 0.21 SECONDS
	layer = RIPPLE_LAYER

/obj/effect/temp_visual/behemoth/landslide/hit/Initialize(mapload)
	. = ..()
	layer += 0.01
	var/list/pixel_modifier = rand(-3, 3)
	pixel_x += pixel_modifier
	pixel_y += pixel_modifier

/datum/action/ability/activable/xeno/landslide
	name = "Landslide"
	action_icon_state = "landslide"
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	desc = "Rush forward in the selected direction, damaging enemies caught in a wide path."
	ability_cost = 3 // This is deducted per step taken during the ability.
	cooldown_duration = 20 SECONDS
	target_flags = ABILITY_TURF_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_LANDSLIDE,
		KEYBINDING_ALTERNATE = COMSIG_XENOABILITY_CANCEL_LANDSLIDE,
	)
	/// Whether this ability is currently active or not.
	var/ability_active = FALSE
	/// The amount of charges we currently have.
	var/current_charges = 1
	/// The maximum amount of charges we can have.
	var/maximum_charges = 1

/datum/action/ability/activable/xeno/landslide/alternate_action_activate()
	if(can_use_ability(null, FALSE, ABILITY_IGNORE_SELECTED_ABILITY))
		INVOKE_ASYNC(src, PROC_REF(use_ability))

/datum/action/ability/activable/xeno/landslide/give_action(mob/living/L)
	. = ..()
	var/mutable_appearance/counter_maptext = mutable_appearance(icon = null, icon_state = null, layer = ACTION_LAYER_MAPTEXT)
	counter_maptext.pixel_x = 16
	counter_maptext.pixel_y = -4
	counter_maptext.maptext = MAPTEXT("[current_charges]/[maximum_charges]")
	visual_references[VREF_MUTABLE_LANDSLIDE] = counter_maptext

/datum/action/ability/activable/xeno/landslide/remove_action(mob/living/carbon/xenomorph/X)
	. = ..()
	button.cut_overlay(visual_references[VREF_MUTABLE_LANDSLIDE])
	visual_references[VREF_MUTABLE_LANDSLIDE] = null

/datum/action/ability/activable/xeno/landslide/update_button_icon()
	button.cut_overlay(visual_references[VREF_MUTABLE_LANDSLIDE])
	var/mutable_appearance/number = visual_references[VREF_MUTABLE_LANDSLIDE]
	number.maptext = MAPTEXT("[current_charges]/[maximum_charges]")
	visual_references[VREF_MUTABLE_LANDSLIDE] = number
	button.add_overlay(visual_references[VREF_MUTABLE_LANDSLIDE])
	return ..()

/datum/action/ability/activable/xeno/landslide/can_use_action(silent, override_flags, selecting)
	if(ability_active)
		if(cooldown_timer)
			return FALSE
		return TRUE
	if(cooldown_timer && current_charges > 0)
		return TRUE
	return ..()

/datum/action/ability/activable/xeno/landslide/on_cooldown_finish()
	if(ability_active)
		owner.balloon_alert(owner, "use [lowertext(initial(name))] again to cancel")
		return ..()
	current_charges = clamp(current_charges+1, 0, maximum_charges)
	owner.balloon_alert(owner, "[lowertext(initial(name))] ready[current_charges > 1 ? " ([current_charges]/[maximum_charges])" : ""]")
	update_button_icon()
	if(current_charges < maximum_charges)
		cooldown_timer = addtimer(CALLBACK(src, PROC_REF(on_cooldown_finish)), cooldown_duration, TIMER_STOPPABLE)
		return
	return ..()

/datum/action/ability/activable/xeno/landslide/use_ability(atom/target)
	if(ability_active)
		end_charge(LANDSLIDE_ENDED_CANCELLED)
		return
	if(!target)
		return
	var/turf/owner_turf = get_turf(owner)
	var/direction = get_cardinal_dir(owner, target)
	if(LinkBlocked(owner_turf, get_step(owner, direction)) || owner_turf == get_turf(target))
		owner.balloon_alert(owner, "no space!")
		return
	var/datum/action/ability/xeno_action/ready_charge/behemoth_roll/behemoth_roll_action = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/ready_charge/behemoth_roll]
	if(behemoth_roll_action?.charge_ability_on)
		behemoth_roll_action.charge_off()
	ability_active = TRUE
	current_charges--
	update_button_icon()
	xeno_owner.face_atom(target)
	xeno_owner.set_canmove(FALSE)
	xeno_owner.behemoth_charging = TRUE
	ADD_TRAIT(xeno_owner, TRAIT_SILENT_FOOTSTEPS, XENO_TRAIT)
	playsound(xeno_owner, 'sound/effects/alien/behemoth/landslide_roar.ogg', 40, TRUE)
	var/which_step = pick(0, 1)
	new /obj/effect/temp_visual/behemoth/landslide/dust(owner_turf, direction, which_step)
	do_warning(xeno_owner, get_affected_turfs(owner_turf, direction, LANDSLIDE_RANGE), LANDSLIDE_WIND_UP + 0.5 SECONDS)
	var/charge_damage = (xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier) * LANDSLIDE_DAMAGE_MULTIPLIER
	var/datum/action/ability/xeno_action/primal_wrath/primal_wrath_action = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	if(primal_wrath_action?.ability_active)
		var/animation_time = LANDSLIDE_RANGE * LANDSLIDE_ENHANCED_STEP_DELAY
		addtimer(CALLBACK(src, PROC_REF(enhanced_do_charge), direction, charge_damage, LANDSLIDE_ENHANCED_STEP_DELAY, LANDSLIDE_RANGE), LANDSLIDE_ENHANCED_WIND_UP)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), xeno_owner, 'sound/effects/alien/behemoth/landslide_enhanced_charge.ogg', 30, TRUE), LANDSLIDE_ENHANCED_WIND_UP)
		animate(xeno_owner, time = LANDSLIDE_ENHANCED_WIND_UP, flags = ANIMATION_END_NOW)
		animate(pixel_y = xeno_owner.pixel_y + (LANDSLIDE_RANGE / 2), time = animation_time / 2, easing = CIRCULAR_EASING|EASE_OUT)
		animate(pixel_y = initial(xeno_owner.pixel_y), time = animation_time / 2, easing = CIRCULAR_EASING|EASE_IN)
		return
	add_cooldown(LANDSLIDE_WIND_UP)
	addtimer(CALLBACK(src, PROC_REF(do_charge), owner_turf, direction, charge_damage, which_step), LANDSLIDE_WIND_UP)

/**
 * Gets a list of the turfs affected by this ability, based on direction and range.
 * * origin_turf: The origin turf from which to start checking.
 * * direction: The direction to check in.
 * * range: The range in tiles to limit our checks to.
*/
/datum/action/ability/activable/xeno/landslide/proc/get_affected_turfs(turf/origin_turf, direction, range)
	if(!origin_turf || !direction || !range)
		return
	var/turf/end_turf = check_path(origin_turf, get_ranged_target_turf(origin_turf, direction, range), pass_flags_checked = NONE)
	var/list/turf/turfs_list = get_traversal_line(origin_turf, end_turf)
	for(var/turf/turf_to_check AS in turfs_list)
		turfs_list |= get_adjacent_open_turfs(turf_to_check)
	return turfs_list

/**
 * Moves the user in the specified direction. This simulates movement by using step() and repeatedly calling itself.
 * Will repeatedly check a 3x1 rectangle in front of the user, applying its effects to valid targets and stopping early if the path is blocked.
 * * owner_turf: The turf where the owner is.
 * * direction: The direction to move in.
 * * damage: The damage we will deal to valid targets.
 * * which_step: Used to determine the initial positioning of visual effects.
*/
/datum/action/ability/activable/xeno/landslide/proc/do_charge(turf/owner_turf, direction, damage, which_step)
	if(!ability_active || !direction)
		return
	if(owner.stat || owner.lying_angle)
		end_charge()
		return
	if(owner.pulling)
		owner.stop_pulling()
	if(xeno_owner.plasma_stored < ability_cost)
		end_charge(LANDSLIDE_ENDED_NO_PLASMA)
		return
	succeed_activate()
	var/turf/direct_turf = get_step(owner, direction)
	var/list/turf/target_turfs = list(direct_turf)
	target_turfs += get_step(xeno_owner, turn(direction, 45))
	target_turfs += get_step(xeno_owner, turn(direction, -45))
	for(var/turf/target_turf AS in target_turfs)
		for(var/atom/movable/affected_atom AS in target_turf)
			if(isliving(affected_atom))
				var/mob/living/affected_living = affected_atom
				if(affected_living.stat == DEAD)
					continue
				if(xeno_owner.issamexenohive(affected_living) && !affected_living.lying_angle)
					if(affected_living in direct_turf)
						step_away(affected_living, xeno_owner, 2, 1)
					continue
				hit_living(affected_living, damage)
			if(isobj(affected_atom))
				if(isearthpillar(affected_atom))
					var/obj/structure/earth_pillar/affected_pillar = affected_atom
					affected_pillar.throw_pillar(get_ranged_target_turf(xeno_owner, xeno_owner.dir, 7), TRUE)
					continue
				if(isvehicle(affected_atom))
					var/obj/vehicle/veh_victim = affected_atom
					if(ismecha(veh_victim))
						veh_victim.take_damage(damage * LANDSLIDE_DAMAGE_MECH_MODIFIER, MELEE)
						continue
					veh_victim.take_damage(damage * LANDSLIDE_DAMAGE_VEHICLE_MODIFIER, MELEE)
					continue
				var/obj/affected_object = affected_atom
				if(!affected_object.density || affected_object.allow_pass_flags & PASS_MOB || affected_object.resistance_flags & INDESTRUCTIBLE)
					continue
				hit_object(affected_object)
	if(LinkBlocked(owner_turf, direct_turf))
		playsound(direct_turf, 'sound/effects/alien/behemoth/stomp.ogg', 40, TRUE)
		xeno_owner.do_attack_animation(direct_turf)
		addtimer(CALLBACK(src, PROC_REF(end_charge)), LANDSLIDE_ENDING_COLLISION_DELAY)
		return
	which_step = !which_step
	step(xeno_owner, direction, 1)
	playsound(owner_turf, SFX_BEHEMOTH_STEP_SOUNDS, 40)
	new /obj/effect/temp_visual/behemoth/crack/landslide(owner_turf, direction, which_step)
	new /obj/effect/temp_visual/behemoth/landslide/dust/charge(owner_turf, direction)
	addtimer(CALLBACK(src, PROC_REF(do_charge), get_turf(xeno_owner), direction, damage, which_step), LANDSLIDE_STEP_DELAY)

/**
 * Moves the user in the specified direction. This simulates movement by using step() and repeatedly calling itself.
 * Will repeatedly check a 3x1 rectangle in front of the user, applying its effects to valid targets and stopping early if the path is blocked.
 * * direction: The direction to move in.
 * * damage: The damage we will deal to valid targets.
 * * speed: The speed at which we move. This is reduced when we're nearing our destination, to simulate a slow-down effect.
 * * steps_to_take: The amount of steps needed to reach our destination. This is used to determine when to end the charge,
*/
/datum/action/ability/activable/xeno/landslide/proc/enhanced_do_charge(direction, damage, speed, steps_to_take)
	if(!ability_active || !direction)
		return
	if(owner.stat || owner.lying_angle)
		end_charge()
		return
	if(owner.pulling)
		owner.stop_pulling()
	var/owner_turf = get_turf(owner)
	var/direct_turf = get_step(owner, direction)
	if(steps_to_take <= 0 || xeno_owner.wrath_stored < ability_cost)
		if(LinkBlocked(owner_turf, direct_turf))
			playsound(direct_turf, 'sound/effects/alien/behemoth/stomp.ogg', 40, TRUE)
			xeno_owner.do_attack_animation(direct_turf)
		new /obj/effect/temp_visual/behemoth/crack/landslide(get_turf(owner), direction, pick(1, 2))
		end_charge()
		return
	succeed_activate()
	var/list/turf/target_turfs = list(direct_turf)
	target_turfs += get_step(xeno_owner, turn(direction, 45))
	target_turfs += get_step(xeno_owner, turn(direction, -45))
	for(var/turf/target_turf AS in target_turfs)
		for(var/atom/movable/affected_atom AS in target_turf)
			if(isliving(affected_atom))
				var/mob/living/affected_living = affected_atom
				if(xeno_owner.issamexenohive(affected_living) || affected_living.stat == DEAD)
					continue
				hit_living(affected_living, damage)
			if(isobj(affected_atom))
				if(isearthpillar(affected_atom))
					var/obj/structure/earth_pillar/affected_pillar = affected_atom
					affected_pillar.throw_pillar(get_ranged_target_turf(xeno_owner, xeno_owner.dir, 7), TRUE)
					continue
				if(isvehicle(affected_atom))
					var/obj/vehicle/veh_victim = affected_atom
					if(ismecha(veh_victim))
						veh_victim.take_damage(damage * LANDSLIDE_DAMAGE_MECH_MODIFIER, MELEE)
						continue
					veh_victim.take_damage(damage * LANDSLIDE_DAMAGE_VEHICLE_MODIFIER, MELEE)
					continue
				var/obj/affected_object = affected_atom
				if(!affected_object.density || affected_object.allow_pass_flags & PASS_MOB || affected_object.resistance_flags & INDESTRUCTIBLE)
					continue
				hit_object(affected_object)
	steps_to_take--
	step(xeno_owner, direction, 1)
	if(steps_to_take <= 2)
		speed += 0.5
		new /obj/effect/temp_visual/behemoth/landslide/dust/charge(owner_turf, direction)
	addtimer(CALLBACK(src, PROC_REF(enhanced_do_charge), direction, damage, speed, steps_to_take), speed)

/**
 * Ends the charge.
 * * reason: If specified, determines the reason why the charge ended, and does the respective balloon alert. Leave empty for no reason.
*/
/datum/action/ability/activable/xeno/landslide/proc/end_charge(reason)
	ability_active = FALSE
	REMOVE_TRAIT(owner, TRAIT_SILENT_FOOTSTEPS, XENO_TRAIT)
	xeno_owner.behemoth_charging = FALSE
	if(!xeno_owner.lying_angle)
		xeno_owner.set_canmove(TRUE)
	add_cooldown()
	switch(reason)
		if(LANDSLIDE_ENDED_CANCELLED) // The user manually cancelled the ability at some point during its use.
			xeno_owner.balloon_alert(xeno_owner, "cancelled!")
		if(LANDSLIDE_ENDED_NO_PLASMA) // During the charge, the user did not have enough plasma to maintain the ability.
			xeno_owner.balloon_alert(xeno_owner, "insufficient plasma!")

/**
 * Applies several effects to a living target.
 * * living_target: The targeted living mob.
 * * damage: The damage inflicted by related effects.
*/
/datum/action/ability/activable/xeno/landslide/proc/hit_living(mob/living/living_target, damage)
	if(!living_target || !damage)
		return
	if(living_target.buckled)
		living_target.buckled.unbuckle_mob(living_target, TRUE)
	if(!living_target.lying_angle)
		living_target.Knockdown(LANDSLIDE_KNOCKDOWN_DURATION)
		new /obj/effect/temp_visual/behemoth/landslide/hit(get_turf(living_target))
		playsound(living_target, 'sound/effects/alien/behemoth/landslide_hit_mob.ogg', 30, TRUE)
	living_target.emote("scream")
	shake_camera(living_target, 1, 0.8)
	living_target.apply_damage(damage, BRUTE, blocked = MELEE, attacker = owner)

/**
 * Attempts to deconstruct the object in question if possible.
 * * object_target: The targeted object.
*/
/datum/action/ability/activable/xeno/landslide/proc/hit_object(obj/object_target)
	if(!object_target)
		return
	var/object_turf = get_turf(object_target)
	if(istype(object_target, /obj/machinery/vending))
		var/obj/machinery/vending/vending_target = object_target
		playsound(object_turf, 'sound/effects/meteorimpact.ogg', 30, TRUE)
		new /obj/effect/temp_visual/behemoth/landslide/hit(object_turf)
		vending_target.tip_over()
		return
	if(istype(object_target, /obj/structure/reagent_dispensers/fueltank))
		var/obj/structure/reagent_dispensers/fueltank/tank_target = object_target
		tank_target.explode()
		return
	if(istype(object_target, /obj/structure/mineral_door/resin))
		if(object_target.issamexenohive(xeno_owner))
			var/obj/structure/mineral_door/resin/resin_door = object_target
			resin_door.toggle_state()
			return
	if(object_target.obj_integrity <= LANDSLIDE_OBJECT_INTEGRITY_THRESHOLD || istype(object_target, /obj/structure/closet))
		playsound(object_turf, 'sound/effects/meteorimpact.ogg', 30, TRUE)
		new /obj/effect/temp_visual/behemoth/landslide/hit(object_turf)
		if(istype(object_target, /obj/structure/window/framed))
			var/obj/structure/window/framed/framed_window = object_target
			framed_window.deconstruct(FALSE, FALSE)
			return
		object_target.deconstruct(FALSE)

/**
 * Changes the maximum amount of charges the ability can have.
 * This will also adjust the current amount of charges to account for the new difference, be it positive or negative.
 * * amount: The new amount of maximum charges.
*/
/datum/action/ability/activable/xeno/landslide/proc/change_maximum_charges(amount)
	if(!amount)
		return
	maximum_charges = amount
	current_charges = maximum_charges
	clear_cooldown()


// ***************************************
// *********** Earth Riser
// ***************************************
#define EARTH_RISER_WIND_UP 1.6 SECONDS
#define EARTH_RISER_ENHANCED_WIND_UP 1 SECONDS
#define EARTH_RISER_RANGE 3
#define EARTH_RISER_ENHANCED_RANGE 5
#define EARTH_RISER_ENHANCED_RADIUS 1
#define EARTH_RISER_ENHANCED_KNOCKDOWN_DURATION 0.8 SECONDS
#define EARTH_RISER_PRIMAL_WRATH_COOLDOWN 2 SECONDS
#define EARTH_RISER_KNOCKBACK_DISTANCE 1
#define EARTH_RISER_KNOCKBACK_SPEED 1

/obj/effect/temp_visual/behemoth/crack/earth_riser/Initialize(mapload, direction)
	. = ..()
	switch(direction)
		if(NORTH)
			pixel_x += 13
			pixel_y -= 11
		if(SOUTH)
			pixel_x -= 10
			pixel_y -= 11
		if(WEST)
			pixel_x -= 26
			pixel_y -= 12
		if(EAST)
			pixel_x += 32
			pixel_y -= 13

/datum/action/ability/activable/xeno/earth_riser
	name = "Earth Riser"
	action_icon_state = "earth_riser"
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	desc = "Raise a pillar of earth at the selected location. This solid structure can be used for defense, and it interacts with other abilities for offensive usage. The pillar can be launched by click-dragging it in a direction. Alternate use destroys active pillars, starting with the oldest one."
	ability_cost = 20
	cooldown_duration = 10 SECONDS
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_EARTH_RISER,
		KEYBINDING_ALTERNATE = COMSIG_XENOABILITY_EARTH_RISER_ALTERNATE,
	)
	/// The maximum amount of Earth Pillars that can be active at once.
	var/maximum_pillars = 3
	/// List that contains all Earth Pillars created by this ability.
	var/list/obj/structure/earth_pillar/active_pillars = list()
	var/obj/structure/earth_pillar/pillar_type = /obj/structure/earth_pillar

/datum/action/ability/activable/xeno/earth_riser/on_cooldown_finish()
	owner.balloon_alert(owner, "[lowertext(initial(name))] ready[maximum_pillars > 1 ? " ([length(active_pillars)]/[maximum_pillars])" : ""]")
	return ..()

/datum/action/ability/activable/xeno/earth_riser/give_action(mob/living/L)
	. = ..()
	var/mutable_appearance/counter_maptext = mutable_appearance(icon = null, icon_state = null, layer = ACTION_LAYER_MAPTEXT)
	counter_maptext.pixel_x = 16
	counter_maptext.pixel_y = -4
	counter_maptext.maptext = MAPTEXT("[length(active_pillars)]/[maximum_pillars]")
	visual_references[VREF_MUTABLE_EARTH_PILLAR] = counter_maptext

/datum/action/ability/activable/xeno/earth_riser/remove_action(mob/living/carbon/xenomorph/X)
	. = ..()
	button.cut_overlay(visual_references[VREF_MUTABLE_EARTH_PILLAR])
	visual_references[VREF_MUTABLE_EARTH_PILLAR] = null
	for(var/pillar in active_pillars)
		UnregisterSignal(pillar, list(COMSIG_QDELETING, COMSIG_XENOABILITY_EARTH_PILLAR_THROW))
	QDEL_LIST(active_pillars)

/datum/action/ability/activable/xeno/earth_riser/update_button_icon()
	button.cut_overlay(visual_references[VREF_MUTABLE_EARTH_PILLAR])
	var/mutable_appearance/number = visual_references[VREF_MUTABLE_EARTH_PILLAR]
	number.maptext = MAPTEXT("[maximum_pillars ? "[length(active_pillars)]/[maximum_pillars]" : ""]")
	visual_references[VREF_MUTABLE_EARTH_PILLAR] = number
	button.add_overlay(visual_references[VREF_MUTABLE_EARTH_PILLAR])
	return ..()

/datum/action/ability/activable/xeno/earth_riser/alternate_action_activate()
	if(!length(active_pillars))
		xeno_owner.balloon_alert(xeno_owner, "no active pillars!")
		return
	add_cooldown(1.5 SECONDS)
	var/obj/structure/earth_pillar/oldest_pillar = popleft(active_pillars)
	qdel(oldest_pillar)
	update_button_icon()

/datum/action/ability/activable/xeno/earth_riser/use_ability(atom/target)
	. = ..()
	if(maximum_pillars && length(active_pillars) >= maximum_pillars)
		owner.balloon_alert(owner, "too many pillars!")
		return
	var/turf/owner_turf = get_turf(owner)
	var/turf/target_turf = get_turf(target)
	var/datum/action/ability/xeno_action/primal_wrath/primal_wrath_action = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	if(!line_of_sight(owner, target, primal_wrath_action?.ability_active? EARTH_RISER_ENHANCED_RANGE : EARTH_RISER_RANGE))
		owner.balloon_alert(owner, "out of range!")
		return
	var/datum/action/ability/xeno_action/ready_charge/behemoth_roll/behemoth_roll_action = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/ready_charge/behemoth_roll]
	if(behemoth_roll_action?.charge_ability_on)
		behemoth_roll_action.charge_off()
	playsound(target_turf, 'sound/effects/alien/behemoth/stomp.ogg', 30, TRUE)
	new /obj/effect/temp_visual/behemoth/stomp/west(owner_turf, owner.dir)
	new /obj/effect/temp_visual/behemoth/crack(owner_turf, owner.dir)
	var/wind_up_duration = EARTH_RISER_WIND_UP
	var/list/turf/affected_turfs = list(target_turf)
	if(primal_wrath_action?.ability_active)
		wind_up_duration = EARTH_RISER_ENHANCED_WIND_UP
		affected_turfs = RANGE_TURFS(EARTH_RISER_ENHANCED_RADIUS, target_turf)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(behemoth_area_attack), xeno_owner, affected_turfs), wind_up_duration + 0.5 SECONDS)
	do_warning(xeno_owner, affected_turfs, wind_up_duration)
	addtimer(CALLBACK(src, PROC_REF(do_ability), target_turf, primal_wrath_action?.ability_active), wind_up_duration)
	add_cooldown(primal_wrath_action?.ability_active? EARTH_RISER_PRIMAL_WRATH_COOLDOWN : wind_up_duration + 0.1 SECONDS)
	succeed_activate()

/// Checks if there's any living mobs in the target turf, displaces them if so, then creates a new Earth Pillar and adds it to the list of active pillars.
/datum/action/ability/activable/xeno/earth_riser/proc/do_ability(turf/target_turf, enhanced)
	if(!target_turf)
		return
	var/new_pillar = new pillar_type(target_turf, xeno_owner, enhanced)
	RegisterSignal(new_pillar, COMSIG_XENOABILITY_EARTH_PILLAR_THROW, PROC_REF(pillar_thrown))
	RegisterSignal(new_pillar, COMSIG_QDELETING, PROC_REF(pillar_destroyed))
	active_pillars += new_pillar
	update_button_icon()
	if(enhanced)
		return
	for(var/mob/living/affected_living in target_turf)
		if(xeno_owner.issamexenohive(affected_living) || affected_living.stat == DEAD)
			continue
		affected_living.knockback(xeno_owner, EARTH_RISER_KNOCKBACK_DISTANCE, EARTH_RISER_KNOCKBACK_SPEED)

///Handles the cooldown when a pillar is actually thrown
/datum/action/ability/activable/xeno/earth_riser/proc/pillar_thrown(obj/structure/earth_pillar/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_XENOABILITY_EARTH_PILLAR_THROW)
	deltimer(cooldown_timer)
	cooldown_timer = null
	add_cooldown()

///removes the pillar from active_pillars
/datum/action/ability/activable/xeno/earth_riser/proc/pillar_destroyed(obj/structure/earth_pillar/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_QDELETING, COMSIG_XENOABILITY_EARTH_PILLAR_THROW))
	active_pillars -= source

/**
 * Changes the maximum amount of Earth Pillars that can be had.
 * If the user has more Earth Pillars active than the new maximum, it will destroy them, from oldest to newest, until meeting the new amount.
*/
/datum/action/ability/activable/xeno/earth_riser/proc/change_maximum_pillars(amount)
	maximum_pillars = amount ? amount : null
	if(!length(active_pillars))
		return
	while(length(active_pillars) > maximum_pillars)
		var/obj/structure/earth_pillar/oldest_pillar = popleft(active_pillars)
		new /obj/effect/temp_visual/behemoth/earth_pillar/broken(oldest_pillar.loc)
		playsound(oldest_pillar.loc, 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg', 30, TRUE)
		qdel(oldest_pillar)
	update_button_icon()


// ***************************************
// *********** Seismic Fracture
// ***************************************
#define SEISMIC_FRACTURE_WIND_UP 1.3 SECONDS
#define SEISMIC_FRACTURE_ATTACK_RADIUS 3
#define SEISMIC_FRACTURE_ATTACK_RADIUS_ENHANCED 5
#define SEISMIC_FRACTURE_ENHANCED_DELAY 1 SECONDS

/obj/effect/temp_visual/behemoth/seismic_fracture
	icon = 'icons/effects/64x64.dmi'
	icon_state = "landslide_charge"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = TILE_BOUND
	layer = ABOVE_MOB_LAYER
	pixel_z = -16

/obj/effect/landslide_charge/Initialize(mapload, direction)
	. = ..()
	transform = matrix(dir2angle(direction), MATRIX_ROTATE)
	switch(direction) // Hand picked offsets. Will need adjustments if Behemoth's sprite ever changes.
		if(NORTH)
			pixel_w += 12
			pixel_z += 16
		if(SOUTH)
			pixel_w += 12
			pixel_z -= 8
		if(WEST)
			pixel_w -= 18
			pixel_z += 3
		if(EAST)
			pixel_w += 52
			pixel_z += 3


// ***************************************
// *********** Geocrush
// ***************************************
#define GEOCRUSH_RANGE 1 // tiles
#define GEOCRUSH_STAMINA_DAMAGE_MODIFIER 1.0 // percent
#define GEOCRUSH_OBJECT_DAMAGE_MODIFIER 4.0 // percent
#define GEOCRUSH_SLOWDOWN 5 // stacks
#define GEOCRUSH_STAGGER 5 // stacks
#define GEOCRUSH_KNOCKDOWN 1 SECONDS
#define GEOCRUSH_KNOCKBACK 2 // tiles

/datum/action/ability/activable/xeno/geocrush
	name = "Geocrush"
	desc = "Attack a target, dealing heavy damage and applying various debuffs."
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	action_icon_state = "geocrush"
	ability_cost = 40
	cooldown_duration = 12 SECONDS
	use_state_flags = ABILITY_USE_BUCKLED
	keybind_flags = ABILITY_KEYBIND_USE_ABILITY
	target_flags = ABILITY_HUMAN_TARGET
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_GEOCRUSH,
		KEYBINDING_ALTERNATE = COMSIG_XENOABILITY_LANDSLIDE_SELECT,
	)
	/// Whether the Spur mutation is currently enabled.
	var/spur_mutation = FALSE

/datum/action/ability/activable/xeno/geocrush/on_cooldown_finish()
	. = ..()
	if(xeno_owner.stat >= DEAD)
		return
	xeno_owner.playsound_local(xeno_owner, 'sound/effects/alien/new_larva.ogg', 20, 0)
	xeno_owner.balloon_alert(xeno_owner, "[initial(name)] ready")


// This handles target acquisition, as well as related checks, before actually doing the ability.
/datum/action/ability/activable/xeno/geocrush/use_ability(atom/target)
	. = ..()
///////////////////// TARGET ACQUISITION /////////////////////
	if(!target.Adjacent(xeno_owner))
		// If our target isn't adjacent, and we have directional attacks enabled, we can attempt to find a valid target.
		if((xeno_owner.client?.prefs?.toggles_gameplay & DIRECTIONAL_ATTACKS))
			var/turf/turf_to_check = get_step(xeno_owner, get_dir(xeno_owner, target))
			var/new_target
			// We prioritize living atoms when adjusting our target.
			for(var/mob/living/living_checked in turf_to_check)
				new_target = living_checked
				break
			// If we don't have a new target by now, we'll grab the first thing we find.
			if(!new_target)
				for(var/atom/movable/movable_checked AS in turf_to_check)
					new_target = movable_checked
					break
			// If we STILL don't have a new target at this point, we assume there's nothing valid, so we stop.
			if(!new_target)
				xeno_owner.balloon_alert(xeno_owner, "Invalid target")
				return
			// Otherwise, we replace the target and keep going.
			target = new_target
		// If we don't have directional attacks enabled, then we just stop.
		else
			xeno_owner.balloon_alert(xeno_owner, "Not in range")
			return

///////////////////// TARGET CHECKS /////////////////////
	if(!isliving(target) && !isstructure(target) && !ismachinery(target) && !isvehicle(target))
		xeno_owner.balloon_alert(xeno_owner, "Invalid target")
		return
	if(target.resistance_flags & (INDESTRUCTIBLE|CRUSHER_IMMUNE))
		xeno_owner.balloon_alert(xeno_owner, "Cannot damage")
		return
	if(isliving(target))
		var/mob/living/living_target = target
		if(xeno_owner.issamexenohive(living_target))
			xeno_owner.balloon_alert(xeno_owner, "Cannot use on allies")
			return
		if(living_target.stat == DEAD)
			xeno_owner.balloon_alert(xeno_owner, "Target is dead")
			return

///////////////////// THE ACTUAL ABILITY /////////////////////
	var/ability_damage = xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier
	// If we have a spur mutation, using this ability while we have a pillar will make us deal additional damage.
	if(spur_mutation && xeno_owner.held_pillar)
		playsound(target.loc, 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)
		new /obj/effect/temp_visual/behemoth/earth_pillar/creation/destruction(target.loc)
		xeno_owner.held_pillar.take_damage(xeno_owner.held_pillar.max_integrity * EARTH_MIGHT_PILLAR_DAMAGE, xeno_owner.xeno_caste.melee_damage_type, xeno_owner.xeno_caste.melee_damage_armor, TRUE, xeno_owner.dir, 100, xeno_owner)
		xeno_owner.held_pillar.when_dropped(xeno_owner, target.loc)
		ability_damage *= EARTH_MIGHT_ADDITIONAL_DAMAGE
	var/target_turf = get_turf(target) // We save this in case the target gets deleted after taking damage.
	// geocrush_act can return FALSE to prevent the rest of the effects from happening.
	// This usually happens when our target shouldn't be affected by Geocrush.
	if(!target.geocrush_act(xeno_owner, ability_damage, xeno_owner.xeno_caste.melee_damage_type, xeno_owner.xeno_caste.melee_damage_armor, xeno_owner.xeno_caste.melee_ap))
		return
	xeno_owner.do_attack_animation(target_turf)
	new /obj/effect/temp_visual/behemoth/geocrush(target_turf)
	new /obj/effect/temp_visual/shockwave(target_turf, 4, get_dir(target_turf, xeno_owner))
	playsound(target_turf, 'sound/effects/alien/behemoth/geocrush.ogg', 40, TRUE, 40) // You can hear someone getting clapped from a long distance.
	add_cooldown()
	succeed_activate()


/// Handles anything that should happen when this ability hits a given atom.
/// Outside of specific cases, this calls the Warrior's punch_act proc since it's already doing what we need.
/atom/proc/geocrush_act(mob/living/carbon/xenomorph/xeno_owner, damage, damage_type, armor_type, armor_penetration)
	return punch_act(xeno_owner, damage, FALSE)

// Movable targets will be pushed back if possible.
/atom/movable/geocrush_act(mob/living/carbon/xenomorph/xeno_owner, ...)
	knockback(xeno_owner, GEOCRUSH_KNOCKBACK, 1)
	return ..()

// For living targets, we just damage them and apply effects.
/mob/living/geocrush_act(mob/living/carbon/xenomorph/xeno_owner, damage, damage_type, armor_type, armor_penetration)
	INVOKE_ASYNC(src, TYPE_PROC_REF(/mob, emote), "scream")
	apply_damage(damage, damage_type, ran_zone(), armor_type, FALSE, FALSE, TRUE, armor_penetration, xeno_owner)
	apply_damage(damage * GEOCRUSH_STAMINA_DAMAGE_MODIFIER, STAMINA, xeno_owner.zone_selected, NONE, FALSE, FALSE, TRUE, armor_penetration, xeno_owner)
	var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
	xeno_stats.melee_damage += damage
	xeno_stats.geocrush_damage += damage
	Knockdown(GEOCRUSH_KNOCKDOWN)
	slowdown(GEOCRUSH_SLOWDOWN)
	adjust_stagger(GEOCRUSH_STAGGER)
	knockback(xeno_owner, GEOCRUSH_KNOCKBACK, 1)
	return TRUE

// Most xeno structures, including resin doors, shouldn't be valid targets.
/obj/structure/mineral_door/resin/geocrush_act(...)
	return FALSE

// All xeno structures should also be invalid.
/obj/structure/xeno/geocrush_act(...)
	return FALSE

// Except for Earth Pillars. We can knock these around for funsies.
/obj/structure/xeno/earth_pillar/geocrush_act(mob/living/carbon/xenomorph/xeno_owner, damage, damage_type, armor_type, armor_penetration)
	throw_at(get_ranged_target_turf(src, get_dir(xeno_owner, src), GEOCRUSH_KNOCKBACK), GEOCRUSH_KNOCKBACK, 1, xeno_owner)
	return ..()

/obj/effect/temp_visual/behemoth/geocrush
	name = "Geocrush"
	icon = 'icons/effects/160x160.dmi'
	icon_state = "geocrush"
	layer = ABOVE_ALL_MOB_LAYER
	duration = 0.5 SECONDS
	pixel_w = -53
	pixel_z = -54
	var/possible_angles = list(0, 90, 180, 270)

/obj/effect/temp_visual/behemoth/geocrush/Initialize(mapload)
	. = ..()
	animate(src, duration, easing = CIRCULAR_EASING|EASE_OUT, alpha = 0)
	var/picked_angle = pick(possible_angles)
	transform = matrix(picked_angle, MATRIX_ROTATE)
	switch(picked_angle) // Hand picked offsets.
		if(90)
			pixel_w -= 1
			pixel_z -= 30
		if(180)
			pixel_w -= 28
			pixel_z -= 16
		if(270)
			pixel_w -= 21
			pixel_z += 8


// ***************************************
// *********** Primal Wrath
// ***************************************
#define PRIMAL_WRATH_ACTIVATION_DURATION 3 SECONDS // Timed with the sound played.
#define PRIMAL_WRATH_RANGE 12
#define PRIMAL_WRATH_DAMAGE_MULTIPLIER 1.2
#define PRIMAL_WRATH_SPEED_BONUS -0.3
#define PRIMAL_WRATH_DECAY_MULTIPLIER 0.5
#define PRIMAL_WRATH_ACTIVE_DECAY_DIVISION 40
#define PRIMAL_WRATH_GAIN_MULTIPLIER 1
#define PRIMAL_WRATH_LANDSLIDE_CHARGES 3

/datum/action/ability/xeno_action/primal_wrath
	name = "Primal Wrath"
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	action_icon_state = "primal_wrath"
	desc = "Recover all damage recently received, and gain a brief moment of invulnerability, in exchange for a stacking debuff."
	ability_cost = 100
	cooldown_duration = 90 SECONDS
	action_type = ACTION_TOGGLE
	use_state_flags = ABILITY_USE_BUCKLED|ABILITY_USE_STAGGERED
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_PRIMAL_WRATH,
	)
	/// Visual effect that is used to indicate various things.
	var/obj/effect/primal_wrath/visual_effect
	/// List containing another list that specifies damage taken, and includes a timer that will remove it.
	var/list/damage_taken
	/// Counter reflecting the amount of stacks for this action's debuff.
	var/debuff_counter = 0

/datum/action/ability/xeno_action/primal_wrath/give_action(mob/living/L)
	. = ..()
	visual_references[VREF_MUTABLE_PRIMAL_WRATH] = mutable_appearance(null, null, ACTION_LAYER_MAPTEXT, appearance_flags = RESET_COLOR)
	var/mutable_appearance/counter = visual_references[VREF_MUTABLE_PRIMAL_WRATH]
	counter.pixel_x = 16
	counter.pixel_y = -4
	prepare_action()

/datum/action/ability/xeno_action/primal_wrath/remove_action(mob/living/L)
	clean_up()
	return ..()

/datum/action/ability/xeno_action/primal_wrath/clean_action()
	clean_up()
	return ..()

/datum/action/ability/xeno_action/primal_wrath/update_button_icon()
	. = ..()
	if(!. || !visual_references[VREF_MUTABLE_PRIMAL_WRATH])
		return
	var/mutable_appearance/counter = visual_references[VREF_MUTABLE_PRIMAL_WRATH]
	button.cut_overlay(counter)
	if(!debuff_counter)
		return
	counter.maptext = MAPTEXT("x[debuff_counter]")
	visual_references[VREF_MUTABLE_PRIMAL_WRATH] = counter
	button.add_overlay(counter)

/datum/action/ability/xeno_action/primal_wrath/on_cooldown_finish()
	. = ..()
	if(xeno_owner.stat >= DEAD)
		return
	xeno_owner.playsound_local(xeno_owner, 'sound/effects/alien/new_larva.ogg', 20, 0)
	xeno_owner.balloon_alert(xeno_owner, "[initial(name)] ready")
	RegisterSignals(xeno_owner, list(COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE), PROC_REF(on_damage))

/datum/action/ability/xeno_action/primal_wrath/can_use_action(silent, override_flags, selecting)
	. = ..()
	if(!.)
		return
	if(debuff_counter >= PRIMAL_WRATH_DEBUFF_LIMIT)
		if(!silent)
			xeno_owner.balloon_alert(xeno_owner, "[initial(name)]'s limit reached")
		return FALSE

/datum/action/ability/xeno_action/primal_wrath/action_activate()
	. = ..()
	UnregisterSignal(xeno_owner, list(COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE))
	toggled = TRUE
	set_toggle(TRUE)
	xeno_owner.status_flags |= GODMODE
	xeno_owner.set_canmove(FALSE)
	xeno_owner.fortify = TRUE
	playsound(xeno_owner.loc, 'sound/effects/alien/behemoth/primal_wrath_roar.ogg', 65, TRUE, 40)
	do_roar()
	addtimer(CALLBACK(src, PROC_REF(end_roar)), PRIMAL_WRATH_ACTIVATION_DURATION)
	var/heal_amount = 0
	for(var/i in damage_taken) // Could also have been a backward loop using length but I'm way too lazy to figure it out.
		var/list/params = params2list(i)
		if(text2num(params["time"]) + PRIMAL_WRATH_DAMAGE_TIME < world.time)
			LAZYREMOVE(damage_taken, i)
			continue
		heal_amount += text2num(params["damage"])
	xeno_owner.balloon_alert(xeno_owner, "+[heal_amount]")
	HEAL_XENO_DAMAGE(xeno_owner, heal_amount, FALSE)
	xeno_owner.updatehealth()
	var/datum/personal_statistics/xeno_stats = GLOB.personal_statistics_list[xeno_owner.ckey]
	xeno_stats.self_heals++
	xeno_stats.primal_wrath_healing += heal_amount
	handle_debuff()
	addtimer(CALLBACK(src, PROC_REF(handle_debuff), FALSE), PRIMAL_WRATH_DEBUFF_DURATION)
	succeed_activate()
	add_cooldown()

/datum/action/ability/xeno_action/primal_wrath/process()
	if(!visual_effect)
		return
	animate(visual_effect, 0, alpha = 230)
	animate(0.8 SECONDS, easing = CUBIC_EASING|EASE_OUT, alpha = 0)

/// Prepares the action for its usage.
/datum/action/ability/xeno_action/primal_wrath/proc/prepare_action()
	visual_effect = new(null, xeno_owner)
	xeno_owner.vis_contents += visual_effect
	LAZYINITLIST(damage_taken)
	RegisterSignal(xeno_owner, COMSIG_MOB_DEATH, PROC_REF(on_death))
	RegisterSignals(xeno_owner, list(COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE), PROC_REF(on_damage))

/// Cleans up signals and vars.
/datum/action/ability/xeno_action/primal_wrath/proc/clean_up()
	UnregisterSignal(xeno_owner, list(COMSIG_MOB_DEATH, COMSIG_MOB_REVIVE, COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE))
	handle_debuff(cleaning = TRUE)
	LAZYNULL(damage_taken)
	xeno_owner.vis_contents -= visual_effect
	QDEL_NULL(visual_effect)

/// Cleans up on death, and starts listening in case of revival, so that we can prepare the action again.
/datum/action/ability/xeno_action/primal_wrath/proc/on_death(datum/source, gibbing)
	SIGNAL_HANDLER
	clean_up()
	RegisterSignal(xeno_owner, COMSIG_MOB_REVIVE, PROC_REF(on_revive))

/// Prepares the action again after being revived.
/datum/action/ability/xeno_action/primal_wrath/proc/on_revive(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(xeno_owner, COMSIG_MOB_REVIVE)
	prepare_action()

/// Registers the amount of damage taken, and the current time. Also cleans up older entries.
/datum/action/ability/xeno_action/primal_wrath/proc/on_damage(datum/source, amount, list/amount_mod, passive)
	SIGNAL_HANDLER
	LAZYADD(damage_taken, list2params(list(time = world.time, damage = amount)))

/// Distorts the screen of nearby enemies. Huge shoutout to Tivi for providing this code a while back.
/datum/action/ability/xeno_action/primal_wrath/proc/do_roar()
	if(!toggled)
		return
	new /obj/effect/temp_visual/shockwave/primal_wrath(xeno_owner.loc, 4, xeno_owner.dir)
	for(var/mob/living/carbon/human/target_human AS in cheap_get_humans_near(xeno_owner, PRIMAL_WRATH_ROAR_RANGE))
		if(!target_human.hud_used)
			continue
		var/atom/movable/plane_master_controller/game_plane = target_human.hud_used.plane_master_controllers[PLANE_MASTERS_GAME]
		var/filter_size = 0.01
		game_plane.add_filter("primal_wrath", 2, radial_blur_filter(filter_size))
		for(var/dm_filter/filter AS in game_plane.get_filters("primal_wrath"))
			animate(filter, size = filter_size * 2, time = 0.5 SECONDS, loop = -1)
		roar_check(target_human, game_plane)
	addtimer(CALLBACK(src, PROC_REF(do_roar)), 0.1 SECONDS)

/// Checks if the victim's screen should still be distorted.
/datum/action/ability/xeno_action/primal_wrath/proc/roar_check(mob/living/carbon/human/target_human, atom/movable/plane_master_controller/game_plane)
	if(!game_plane.get_filter("primal_wrath"))
		return
	if(!toggled || get_dist(target_human, xeno_owner) > PRIMAL_WRATH_ROAR_RANGE)
		var/resolve_time = 0.2 SECONDS
		for(var/dm_filter/filter AS in game_plane.get_filters("primal_wrath"))
			animate(filter, size = 0, time = resolve_time, flags = ANIMATION_PARALLEL)
		addtimer(CALLBACK(game_plane, TYPE_PROC_REF(/datum, remove_filter), "primal_wrath"), resolve_time)
		return
	addtimer(CALLBACK(src, PROC_REF(roar_check), target_human, game_plane), 0.2 SECONDS)

/// Resets changes made to accomodate for roaring.
/datum/action/ability/xeno_action/primal_wrath/proc/end_roar()
	toggled = FALSE // This stops the roar loop.
	set_toggle(FALSE)
	xeno_owner.status_flags &= ~GODMODE
	xeno_owner.set_canmove(TRUE)
	xeno_owner.fortify = FALSE

/// Handles the addition or removal of any changes related to this action's debuff.
/// Uses a lot of conditionals to cut down on coding lines at the expense of readability. Might be a bad idea?
/datum/action/ability/xeno_action/primal_wrath/proc/handle_debuff(applying = TRUE, cleaning = FALSE)
	debuff_counter = cleaning ? initial(debuff_counter) : debuff_counter + (applying ? 1 : -1)
	xeno_owner.xeno_melee_damage_modifier = cleaning ? initial(xeno_owner.xeno_melee_damage_modifier) : xeno_owner.xeno_melee_damage_modifier + (applying ? -PRIMAL_WRATH_DAMAGE_REDUCTION : PRIMAL_WRATH_DAMAGE_REDUCTION)
	xeno_owner.xeno_caste.max_health = cleaning ? initial(xeno_owner.xeno_caste.max_health) : xeno_owner.xeno_caste.max_health + (applying ? -PRIMAL_WRATH_HEALTH_REDUCTION : PRIMAL_WRATH_HEALTH_REDUCTION)
	xeno_owner.maxHealth = xeno_owner.xeno_caste.max_health
	xeno_owner.health = min(xeno_owner.health, xeno_owner.xeno_caste.max_health)
	if(xeno_owner.has_movespeed_modifier(MOVESPEED_ID_PRIMAL_WRATH) && (cleaning || !applying && xeno_owner.get_movespeed_modifier(MOVESPEED_ID_PRIMAL_WRATH) <= PRIMAL_WRATH_SLOWDOWN))
		xeno_owner.remove_movespeed_modifier(MOVESPEED_ID_PRIMAL_WRATH)
		STOP_PROCESSING(SSslowprocess, src)
		return
	xeno_owner.add_movespeed_modifier(MOVESPEED_ID_PRIMAL_WRATH, TRUE, 0, NONE, TRUE, PRIMAL_WRATH_SLOWDOWN * debuff_counter)
	if(!(datum_flags & DF_ISPROCESSING))
		START_PROCESSING(SSslowprocess, src)

/obj/effect/temp_visual/shockwave/primal_wrath/Initialize(mapload, radius, direction, speed_rate=1, easing_type = LINEAR_EASING, y_offset=0, x_offset=0)
	. = ..()
	switch(direction)
		if(NORTH)
			pixel_y += 16
		if(WEST)
			pixel_x -= 34
			pixel_y += 6
		if(EAST)
			pixel_x += 39
			pixel_y += 6

/atom/movable/vis_obj/wrath_block
	icon = 'ntf_modular/icons/Xeno/castes/behemoth.dmi'
	icon_state = "Behemoth Flashing"

/datum/action/ability/xeno_action/primal_wrath
	name = "Primal Wrath"
	action_icon_state = "primal_wrath"
	action_icon = 'icons/Xeno/actions/behemoth.dmi'
	desc = "Unleash your wrath. Enhances your abilities, changing their functionality and allowing them to apply a damage over time debuff."
	cooldown_duration = 1 SECONDS
	keybind_flags = ABILITY_KEYBIND_USE_ABILITY|ABILITY_IGNORE_SELECTED_ABILITY
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_PRIMAL_WRATH,
	)
	/// Whether Primal Wrath is active or not.
	var/ability_active = FALSE
	/// Whether we are currently roaring or not.
	var/currently_roaring = FALSE
	/// Used for particles. Holds the particles instead of the mob. See particle_holder for documentation.
	var/obj/effect/abstract/particle_holder/particle_holder
	/// Timer that determines when Wrath will start decaying.
	var/decay_time = 3 MINUTES
	/// Base amount of Wrath lost every valid tick.
	var/decay_amount = 10
	/// The overlay used when Primal Wrath blocks fatal damage.
	var/atom/movable/vis_obj/block_overlay
	/// The length in deciseconds that Earth Riser's cooldown duration was added by this ability. This is changed back when the ability ends.
	var/earth_riser_cooldown_changed = 0 SECONDS
	/// The amount that Earth Riser's maximum pillars was added by this ability. This is changed back when the ability ends.
	var/earth_riser_pillars_changed = 0

/datum/action/ability/xeno_action/primal_wrath/give_action(mob/living/L)
	. = ..()
	block_overlay = new(null, src)
	owner.vis_contents += block_overlay
	START_PROCESSING(SSprocessing, src)
	RegisterSignals(owner, list(COMSIG_MOB_DEATH, COMSIG_XENOMORPH_EVOLVED, COMSIG_XENOMORPH_DEEVOLVED), PROC_REF(stop_ability))
	RegisterSignals(owner, list(COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE), PROC_REF(taking_damage))

/datum/action/ability/xeno_action/primal_wrath/process()
	if(!owner)
		return PROCESS_KILL
	if(xeno_owner.get_xeno_hivenumber() == XENO_HIVE_FALLEN)
		if(xeno_owner.wrath_stored < xeno_owner.xeno_caste.wrath_max)
			xeno_owner.wrath_stored = xeno_owner.xeno_caste.wrath_max
		return
	owner = target
	icon = owner.icon
	icon_state = owner.icon_state
	layer = owner.layer + 0.4 // Layers over wounds.
	dir = owner.dir
	RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_FLOORED), SIGNAL_REMOVETRAIT(TRAIT_FLOORED)), PROC_REF(copy_state))
	RegisterSignal(owner, COMSIG_ATOM_DIR_CHANGE, PROC_REF(copy_dir))
	add_filter("primal_wrath_overlay", 2, radial_blur_filter(0.04))

/datum/action/ability/xeno_action/primal_wrath/action_activate()
	if(xeno_owner.get_xeno_hivenumber() != XENO_HIVE_FALLEN)
		if(ability_active || currently_roaring)
			return
		if(xeno_owner.wrath_stored < xeno_owner.xeno_caste.wrath_max - (xeno_owner.xeno_caste.wrath_max * 0.2))
			xeno_owner.balloon_alert(xeno_owner, "not enough wrath!")
			return
	else if(ability_active)
		toggle_buff(FALSE)
		return
	toggle_buff(TRUE)
	currently_roaring = TRUE
	xeno_owner.status_flags |= GODMODE
	xeno_owner.fortify = TRUE
	xeno_owner.face_atom(target)
	xeno_owner.set_canmove(FALSE)
	var/owner_turf = get_turf(xeno_owner)
	playsound(owner_turf, 'sound/effects/alien/behemoth/primal_wrath_roar.ogg', 75, TRUE)
	do_ability(owner_turf)
	addtimer(CALLBACK(src, PROC_REF(end_ability)), PRIMAL_WRATH_ACTIVATION_DURATION)
	succeed_activate()
	add_cooldown()

/**
 * Distorts the view of every valid living mob in range.
 * * origin_turf: The source location of this ability.
*/
/datum/action/ability/xeno_action/primal_wrath/proc/do_ability()
	if(!currently_roaring)
		return
	new /obj/effect/temp_visual/shockwave/primal_wrath(get_turf(owner), 4, owner.dir)
	for(var/mob/living/affected_living in cheap_get_humans_near(owner, PRIMAL_WRATH_RANGE) + owner)
		if(!affected_living.hud_used)
			continue
		var/atom/movable/plane_master_controller/game_plane_master_controller = affected_living.hud_used.plane_master_controllers[PLANE_MASTERS_GAME]
		var/filter_size = 0.01
		game_plane_master_controller.add_filter("primal_wrath", 2, radial_blur_filter(filter_size))
		for(var/dm_filter/filt AS in game_plane_master_controller.get_filters("primal_wrath"))
			animate(filt, size = filter_size * 2, time = 0.5 SECONDS, loop = -1)
		ability_check(affected_living, owner)
	addtimer(CALLBACK(src, PROC_REF(do_ability)), 0.1 SECONDS)

/// Ends the ability.
/datum/action/ability/xeno_action/primal_wrath/proc/end_ability()
	currently_roaring = FALSE
	owner.status_flags &= ~GODMODE
	xeno_owner.fortify = FALSE
	xeno_owner.set_canmove(TRUE)

/**
 * Checks if the affected target should no longer be affected by the ability.
 * * affected_living: The affected living mob.
 * * xeno_source: The source of the effects.
*/
/datum/action/ability/xeno_action/primal_wrath/proc/ability_check(mob/living/affected_living, mob/living/carbon/xenomorph/xeno_source)
	if(!affected_living || !xeno_source)
		return
	var/atom/movable/plane_master_controller/game_plane_master_controller = affected_living.hud_used.plane_master_controllers[PLANE_MASTERS_GAME]
	if(!game_plane_master_controller.get_filter("primal_wrath"))
		return
	if(!currently_roaring || get_dist(affected_living, xeno_source) > PRIMAL_WRATH_RANGE)
		var/resolve_time = 0.2 SECONDS
		for(var/dm_filter/filt AS in game_plane_master_controller.get_filters("primal_wrath"))
			animate(filt, size = 0, time = resolve_time, flags = ANIMATION_PARALLEL)
		addtimer(CALLBACK(game_plane_master_controller, TYPE_PROC_REF(/datum, remove_filter), "primal_wrath"), resolve_time)
		return
	addtimer(CALLBACK(src, PROC_REF(ability_check), affected_living, xeno_source), 0.1 SECONDS)

/// Changes the cost of all actions to use Wrath instead of plasma.
/datum/action/ability/xeno_action/primal_wrath/proc/change_cost(datum/source, datum/action/source_action, action_cost)
	SIGNAL_HANDLER
	if(!ability_active || source_action == src)
		return
	xeno_owner.wrath_stored = clamp(xeno_owner.wrath_stored - (action_cost / 2), 0, xeno_owner.xeno_caste.wrath_max)
	return SUCCEED_ACTIVATE_CANCEL

/**
 * When taking damage, resets decay and returns an amount of Wrath proportional to the damage.
 * If damage taken would kill the user, it is instead reduced, and
 * * source: The source of this proc.
 * * amount: The RAW amount of damage taken.
 * * amount_mod: If provided, this list includes modifiers applied to the damage. This, for example, can be useful for reducing the damage.
*/
/datum/action/ability/xeno_action/primal_wrath/proc/taking_damage(datum/source, amount, list/amount_mod)
	SIGNAL_HANDLER
	if(amount <= 0 || owner.stat || owner.lying_angle)
		return
	if(ability_active)
		if(amount >= xeno_owner.health)
			var/damage_amount = (amount - xeno_owner.health)
			xeno_owner.wrath_stored = clamp(xeno_owner.wrath_stored - damage_amount, 0, xeno_owner.xeno_caste.wrath_max)
			amount_mod += damage_amount + 1
		if(xeno_owner.wrath_stored <= 0)
			toggle_buff(FALSE)
		return
	decay_time = initial(decay_time)
	decay_amount = initial(decay_amount)
	if(xeno_owner.wrath_stored < xeno_owner.xeno_caste.wrath_max)
		xeno_owner.wrath_stored = clamp(xeno_owner.wrath_stored + (amount * PRIMAL_WRATH_GAIN_MULTIPLIER), 0, xeno_owner.xeno_caste.wrath_max)

/**
 * Toggles the buff, which increases the owner's damage based on a multiplier, and gives them a particle effect.
 * * toggle: Whether to toggle it on or off.
 * * multiplier: The multiplier applied to the owner's damage.
*/
/datum/action/ability/xeno_action/primal_wrath/proc/toggle_buff(toggle)
	ability_active = !ability_active
	var/datum/action/ability/activable/xeno/landslide/landslide_action = xeno_owner.actions_by_path[/datum/action/ability/activable/xeno/landslide]
	var/datum/action/ability/activable/xeno/earth_riser/earth_riser_action = xeno_owner.actions_by_path[/datum/action/ability/activable/xeno/earth_riser]
	if(!toggle)
		set_toggle(FALSE)
		QDEL_NULL(particle_holder)
		decay_time = initial(decay_time)
		xeno_owner.xeno_melee_damage_modifier -= (PRIMAL_WRATH_DAMAGE_MULTIPLIER - 1)
		xeno_owner.remove_movespeed_modifier(MOVESPEED_ID_BEHEMOTH_PRIMAL_WRATH)
		landslide_action?.change_maximum_charges(initial(landslide_action.maximum_charges))
		if(earth_riser_action)
			earth_riser_action.change_maximum_pillars(earth_riser_action.maximum_pillars - earth_riser_pillars_changed)
			earth_riser_pillars_changed = 0
			earth_riser_action.cooldown_duration -= earth_riser_cooldown_changed
			earth_riser_cooldown_changed = 0
		owner.balloon_alert(owner, "primal wrath ended")
		UnregisterSignal(xeno_owner, COMSIG_ABILITY_SUCCEED_ACTIVATE)
		return
	set_toggle(TRUE)
	decay_time = 4 SECONDS
	decay_amount = initial(decay_amount)
	particle_holder = new(xeno_owner, /particles/primal_wrath)
	particle_holder.pixel_x = 3
	particle_holder.pixel_y = -20
	xeno_owner.xeno_melee_damage_modifier += (PRIMAL_WRATH_DAMAGE_MULTIPLIER - 1)
	xeno_owner.add_movespeed_modifier(MOVESPEED_ID_BEHEMOTH_PRIMAL_WRATH, TRUE, 0, NONE, TRUE, PRIMAL_WRATH_SPEED_BONUS)
	landslide_action?.change_maximum_charges(PRIMAL_WRATH_LANDSLIDE_CHARGES)
	landslide_action?.clear_cooldown()
	if(earth_riser_action)
		earth_riser_pillars_changed -= earth_riser_action.maximum_pillars
		earth_riser_action.change_maximum_pillars()
		earth_riser_cooldown_changed -= earth_riser_action.cooldown_duration - EARTH_RISER_PRIMAL_WRATH_COOLDOWN
		earth_riser_action.cooldown_duration += earth_riser_cooldown_changed
		earth_riser_action.clear_cooldown()
	var/datum/action/ability/xeno_action/seismic_fracture/seismic_fracture_action = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/seismic_fracture]
	seismic_fracture_action?.clear_cooldown()
	RegisterSignal(xeno_owner, COMSIG_ABILITY_SUCCEED_ACTIVATE, PROC_REF(change_cost))

/// Stops processing, and unregisters related signals.
/datum/action/ability/xeno_action/primal_wrath/proc/stop_ability(datum/source)
	SIGNAL_HANDLER
	if(ability_active)
		toggle_buff(FALSE)
	STOP_PROCESSING(SSprocessing, src)
	if(owner)
		UnregisterSignal(owner, list(COMSIG_QDELETING, COMSIG_MOB_DEATH, COMSIG_XENOMORPH_EVOLVED, COMSIG_XENOMORPH_DEEVOLVED, COMSIG_XENOMORPH_BRUTE_DAMAGE, COMSIG_XENOMORPH_BURN_DAMAGE))


// ***************************************
// *********** Earth Pillar (also see: Earth Riser)
// ***************************************
#define EARTH_PILLAR_SPREAD_RADIUS 2
#define EARTH_PILLAR_SPREAD_DAMAGE_MULTIPLIER 1.2

/particles/earth_pillar
	icon = 'icons/effects/particles/generic_particles.dmi'
	icon_state = "behemoth_smoke"
	width = 100
	height = 100
	count = 1000
	spawning = 3
	gravity = list(0, 0.15)
	lifespan = 15
	fade = 15
	position = generator(GEN_SPHERE, 0, 17, UNIFORM_RAND)
	velocity = list(0, 0.2)
	scale = generator(GEN_NUM, 0.3, 0.5, UNIFORM_RAND)
	grow = 0.05
	spin = generator(GEN_NUM, 10, 20)

/obj/effect/temp_visual/behemoth/earth_pillar
	duration = 2 SECONDS
	layer = ABOVE_ALL_MOB_LAYER

/obj/effect/temp_visual/behemoth/earth_pillar/projectile
	icon = 'icons/effects/128x128.dmi'
	icon_state = "earth_pillar_exploded"
	duration = 1.6 SECONDS
	layer = ABOVE_ALL_MOB_LAYER
	pixel_x = -48
	pixel_y = -41

/obj/effect/temp_visual/behemoth/earth_pillar/projectile/Initialize(mapload)
	. = ..()
	animate(src, time = duration - 0.5 SECONDS)
	animate(alpha = 0, time = 0.5 SECONDS, easing = CIRCULAR_EASING|EASE_OUT)

/obj/effect/temp_visual/behemoth/earth_pillar/destroyed
	icon = 'icons/effects/128x128.dmi'
	icon_state = "earth_pillar_destroyed"
	duration = 1 SECONDS
	pixel_x = -49
	pixel_y = -38

/obj/effect/temp_visual/behemoth/earth_pillar/destroyed/Initialize(mapload)
	. = ..()
	animate(src, time = 0.3 SECONDS)
	animate(alpha = 0, time = 0.7 SECONDS, easing = CIRCULAR_EASING|EASE_OUT)

/obj/effect/temp_visual/behemoth/earth_pillar/broken
	icon = 'icons/effects/96x96.dmi'
	icon_state = "earth_pillar_broken"
	duration = 0.9 SECONDS
	pixel_x = -32
	pixel_y = -29

/obj/effect/temp_visual/behemoth/earth_pillar/broken/Initialize(mapload)
	. = ..()
	animate(src, alpha = 0, time = duration, easing = CIRCULAR_EASING|EASE_OUT)

/obj/structure/earth_pillar
	name = "earth pillar"
	icon = 'icons/effects/effects.dmi'
	icon_state = "earth_pillar_0"
	base_icon_state = "earth_pillar_0"
	layer = MOB_BELOW_PIGGYBACK_LAYER
	interaction_flags = INTERACT_CHECK_INCAPACITATED
	density = TRUE
	max_integrity = 200
	soft_armor = list(MELEE = 25, BULLET = 50, LASER = 50, ENERGY = 50, BOMB = 0, BIO = 100, FIRE = 100, ACID = 0)
	destroy_sound = 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg'
	coverage = 128
	/// The xeno owner of this object.
	var/mob/living/carbon/xenomorph/xeno_owner
	/// Used for particles. Holds the particles instead of the mob. See particle_holder for documentation.
	var/obj/effect/abstract/particle_holder/particle_holder
	/// The amount of times a xeno needs to attack this to destroy it.
	var/attacks_to_destroy = 2
	/// The amount of times an Earth Pillar flashes before executing its interaction with Seismic Fracture.
	var/warning_flashes = 2

/obj/structure/earth_pillar/Initialize(mapload, mob/living/carbon/xenomorph/new_owner, enhanced)
	. = ..()
	xeno_owner = new_owner
	RegisterSignal(xeno_owner, COMSIG_QDELETING, PROC_REF(owner_deleted))
	AddComponent(/datum/component/climbable, 1.5 SECONDS)
	if(enhanced)
		icon_state = "[icon_state]e"
		var/random_x = generator("num", -100, 100, NORMAL_RAND)
		animate(src, pixel_x = random_x, pixel_y = 500, time = 0)
		animate(pixel_x = 0, pixel_y = 0, time = 0.5 SECONDS)
		return
	playsound(src, 'sound/effects/alien/behemoth/earth_pillar_rising.ogg', 40, TRUE)
	particle_holder = new(src, /particles/earth_pillar)
	particle_holder.pixel_y = -4
	animate(particle_holder, pixel_y = 4, time = 1.0 SECONDS)
	animate(alpha = 0, time = 0.6 SECONDS)
	QDEL_NULL_IN(src, particle_holder, 1.6 SECONDS)
	do_jitter_animation(jitter_loops = 5)
	RegisterSignals(src, list(COMSIG_ATOM_BULLET_ACT, COMSIG_ATOM_EX_ACT, COMSIG_ATOM_ATTACK_HAND, COMSIG_ATOM_ATTACK_HAND_ALTERNATE, COMSIG_ATOM_ATTACKBY), PROC_REF(call_update_icon_state))

/obj/structure/earth_pillar/Destroy()
	playsound(loc, 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg', 40, TRUE)
	new /obj/effect/temp_visual/behemoth/earth_pillar/broken(loc)
	xeno_owner = null
	return ..()

/obj/structure/earth_pillar/update_icon_state()
	. = ..()
	if(obj_integrity <= max_integrity * 0.25)
		icon_state = "earth_pillar_3"
		return
	if(obj_integrity <= max_integrity * 0.5)
		icon_state = "earth_pillar_2"
		return
	if(obj_integrity <= max_integrity * 0.75)
		icon_state = "earth_pillar_1"
		return

/obj/structure/earth_pillar/attacked_by(obj/item/I, mob/living/user, def_zone)
	. = ..()
	playsound(src, SFX_BEHEMOTH_EARTH_PILLAR_HIT, 40)
	new /obj/effect/temp_visual/behemoth/landslide/hit(get_turf(src))

// Attacking an Earth Pillar as a xeno has a few possible interactions, based on intent:
// - Harm intent will reduce a counter in this structure. When the counter hits zero, the structure is destroyed, meaning it is much easier to break it as a xeno.
// - Help intent as a Behemoth will trigger an easter egg. Does nothing, just fluff.
/obj/structure/earth_pillar/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	var/current_turf = get_turf(src)
	switch(xeno_attacker.a_intent)
		if(INTENT_DISARM, INTENT_GRAB, INTENT_HARM)
			if(attacks_to_destroy <= 1)
				xeno_attacker.do_attack_animation(src)
				new /obj/effect/temp_visual/behemoth/landslide/hit(current_turf)
				qdel(src)
				return TRUE
			attacks_to_destroy--
			xeno_attacker.do_attack_animation(src)
			do_jitter_animation(jitter_loops = 1)
			playsound(src, SFX_BEHEMOTH_EARTH_PILLAR_HIT, 40)
			xeno_attacker.balloon_alert(xeno_attacker, "attack [attacks_to_destroy] more time\s to destroy")
			new /obj/effect/temp_visual/behemoth/landslide/hit(current_turf)
			return TRUE
		if(INTENT_HELP)
			if(isxenobehemoth(xeno_attacker))
				xeno_attacker.do_attack_animation(src)
				do_jitter_animation(jitter_loops = 1)
				playsound(src, 'sound/effects/alien/behemoth/earth_pillar_eating.ogg', 30, TRUE)
				xeno_attacker.visible_message(span_xenowarning("\The [xeno_attacker] eats away at the [src.name]!"), \
				span_xenonotice(pick(
					"We eat away at the stone. It tastes good, as expected of our primary diet.",
					"Mmmmm... Delicious rock. A fitting meal for the hardiest of creatures.",
					"This boulder—its flavor fills us with glee. Our palate is thoroughly satisfied.",
					"These minerals are tasty! We want more!",
					"Eating this stone makes us think; is our hide tougher? It is. It must be...",
					"A delectable flavor. Just one bite is not enough...",
					"One bite, two bites... why not just finish the whole rock?",
					"The stone. The rock. The boulder. The crag. Its name matters not when we consume it.",
					"We're eating this boulder. It has other uses... Is this really a good idea?",
					"Delicious, delectable, simply exquisite. Just a few more minerals and it'd be perfect...")), null, 5)
				return TRUE
		else return FALSE

/obj/structure/earth_pillar/ex_act(severity)
	switch(severity)
		if(EXPLODE_DEVASTATE)
			qdel(src)
		if(EXPLODE_HEAVY)
			take_damage(max_integrity / 2)
		if(EXPLODE_LIGHT)
			take_damage(max_integrity / 3)

// When clickdragging an Earth Pillar, it fires it as a projectile to whatever we clickdragged it to.
/obj/structure/earth_pillar/MouseDrop(atom/over_atom)
	throw_pillar(over_atom)

/// Called when the registered xeno_owner is deleted and cleans up the var.
/obj/structure/earth_pillar/proc/owner_deleted()
	SIGNAL_HANDLER
	icon_state = owner.icon_state

/// Copies the target's dir.
/obj/effect/primal_wrath/proc/copy_dir(datum/source, dir, newdir)
	SIGNAL_HANDLER
	update_appearance()

/// Deletes the pillar and creates a projectile on the same tile, to be fired at the target atom.
/obj/structure/earth_pillar/proc/throw_pillar(atom/target_atom, landslide)
	if(!isxeno(usr) || !in_range(src, usr) || target_atom == src || warning_flashes < initial(warning_flashes))
		return
	SEND_SIGNAL(src, COMSIG_XENOABILITY_EARTH_PILLAR_THROW)
	var/source_turf = get_turf(src)
	playsound(source_turf, SFX_BEHEMOTH_EARTH_PILLAR_HIT, 40)
	new /obj/effect/temp_visual/behemoth/landslide/hit(source_turf)
	qdel(src)
	var/datum/ammo/xeno/earth_pillar/projectile = landslide? GLOB.ammo_list[/datum/ammo/xeno/earth_pillar/landslide] : GLOB.ammo_list[/datum/ammo/xeno/earth_pillar]
	var/atom/movable/projectile/new_projectile = new /atom/movable/projectile(source_turf)
	new_projectile.generate_bullet(projectile)
	new_projectile.fire_at(get_turf(target_atom), usr, source_turf, new_projectile.ammo.max_range)

/// Seismic Fracture (as in the ability) has a special interaction with any Earth Pillars caught in its attack range.
/// Those Earth Pillars will reflect the same attack in a similar range around it, destroying itself afterwards.
/obj/structure/earth_pillar/proc/call_area_attack()
	if(warning_flashes <= 0)
		new /obj/effect/temp_visual/behemoth/earth_pillar/destroyed(loc)
		var/datum/action/ability/activable/xeno/earth_riser/earth_riser_action = xeno_owner?.actions_by_path[/datum/action/ability/activable/xeno/earth_riser]
		earth_riser_action?.add_cooldown()
		qdel(src)
		return
	warning_flashes--
	addtimer(CALLBACK(src, PROC_REF(call_area_attack)), 1 SECONDS)
	animate(src, color = COLOR_TAN_ORANGE, time = 0.5 SECONDS, easing = CIRCULAR_EASING|EASE_OUT, flags = ANIMATION_PARALLEL)
	animate(color = COLOR_WHITE, time = 0.5 SECONDS, easing = CIRCULAR_EASING|EASE_IN, flags = ANIMATION_PARALLEL)

// Earth Riser is capable of interacting with existing Earth Pillars to fire a projectile.
// See the Earth Riser ability for specifics.
/datum/ammo/xeno/earth_pillar
	name = "earth pillar"
	icon_state = "earth_pillar"
	ping = null
	damage = 40
	bullet_color = COLOR_LIGHT_ORANGE
	ammo_behavior_flags = AMMO_XENO|AMMO_SKIPS_ALIENS
	shell_speed = 1
	max_range = 10
	damage_falloff = 0
	damage_type = BRUTE
	armor_type = MELEE

/datum/ammo/xeno/earth_pillar/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	return rock_broke(target_turf, proj)

/datum/ammo/xeno/earth_pillar/on_hit_turf(turf/target_turf, atom/movable/projectile/proj)
	return rock_broke(target_turf, proj)

/datum/ammo/xeno/earth_pillar/on_hit_obj(obj/target_obj, atom/movable/projectile/proj)
	if(istype(target_obj, /obj/structure/reagent_dispensers/fueltank))
		var/obj/structure/reagent_dispensers/fueltank/hit_tank = target_obj
		hit_tank.explode()
	if(ishitbox(target_obj) || ismecha(target_obj)) // These don't hit the vehicles, but rather their hitboxes, so isarmored will not work here
		return on_hit_anything(get_turf(target_obj), proj)
	return rock_broke(get_turf(target_obj), proj)

/datum/ammo/xeno/earth_pillar/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(!isxeno(proj.firer) || !isliving(target_mob))
		return
	var/mob/living/carbon/xenomorph/xeno_firer = proj.firer
	var/mob/living/hit_living = target_mob
	if(xeno_firer.issamexenohive(hit_living) || hit_living.stat == DEAD)
		return on_hit_anything(get_turf(target_mob), proj)
	step_away(hit_living, proj, 1, 1)
	return on_hit_anything(get_turf(target_mob), proj)

/// VFX + SFX for when the rock doesn't hit anything.
/datum/ammo/xeno/earth_pillar/proc/rock_broke(turf/hit_turf, atom/movable/projectile/proj)
	new /obj/effect/temp_visual/behemoth/earth_pillar/broken(hit_turf)
	playsound(hit_turf, 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg', 30, TRUE)

/// Does some stuff if the rock DOES hit something.
/datum/ammo/xeno/earth_pillar/proc/on_hit_anything(turf/hit_turf, atom/movable/projectile/proj)
	playsound(hit_turf, 'sound/effects/alien/behemoth/earth_pillar_destroyed.ogg', 40, TRUE)
	new /obj/effect/temp_visual/behemoth/earth_pillar/destroyed(hit_turf)
	var/list/turf/affected_turfs = filled_turfs(hit_turf, EARTH_PILLAR_SPREAD_RADIUS, include_edge = FALSE, pass_flags_checked = PASS_GLASS|PASS_PROJECTILE)
	behemoth_area_attack(proj.firer, affected_turfs, damage_multiplier = EARTH_PILLAR_SPREAD_DAMAGE_MULTIPLIER)

/datum/ammo/xeno/earth_pillar/landslide/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	return on_hit_anything(target_turf, proj)

/datum/ammo/xeno/earth_pillar/landslide/on_hit_turf(turf/target_turf, atom/movable/projectile/proj)
	return on_hit_anything(target_turf, proj)

/datum/ammo/xeno/earth_pillar/landslide/on_hit_obj(obj/target_obj, atom/movable/projectile/proj)
	. = ..()
	return on_hit_anything(get_turf(target_obj), proj)


// ***************************************
// *********** Global Procs
// ***************************************
#define AREA_ATTACK_DAMAGE_VEHICLE_MODIFIER 0.4

/**
 * Checks for any atoms caught in the attack's range, and applies several effects based on the atom's type.
 * * turfs_to_attack: The turfs affected by this proc.
 * * enhanced: Whether this is enhanced or not.
 * * instant: Whether this is done instantly or not.
*/
/proc/behemoth_area_attack(owner, list/turf/affected_turfs, enhanced, damage_multiplier = 1.5, paralyze_duration = 0.8 SECONDS)
	if(!owner || !length(affected_turfs))
		CRASH("behemoth_area_attack([owner], [length(affected_turfs)], ...) called with improper arguments")
	if(!isxeno(owner))
		return
	var/mob/living/carbon/xenomorph/xeno_owner = owner
	var/attack_damage = (xeno_owner.xeno_caste.melee_damage * xeno_owner.xeno_melee_damage_modifier) * damage_multiplier
	for(var/turf/affected_turf AS in affected_turfs)
		new /obj/effect/temp_visual/behemoth/crack(affected_turf)
		playsound(affected_turf, 'sound/effects/alien/behemoth/seismic_fracture_explosion.ogg', 15)
		var/attack_vfx = enhanced? /obj/effect/temp_visual/behemoth/seismic_fracture/enhanced : /obj/effect/temp_visual/behemoth/seismic_fracture
		new attack_vfx(affected_turf, enhanced? FALSE : null)
		for(var/atom/movable/affected_atom AS in affected_turf)
			if(isliving(affected_atom))
				var/mob/living/affected_living = affected_atom
				if(xeno_owner.issamexenohive(affected_living) || affected_living.stat == DEAD || CHECK_BITFIELD(affected_living.status_flags, INCORPOREAL|GODMODE))
					continue
				affected_living.emote("scream")
				shake_camera(affected_living, 1, 0.8)
				affected_living.Paralyze(paralyze_duration)
				affected_living.apply_damage(attack_damage, BRUTE, blocked = MELEE, attacker = owner)
				GLOB.round_statistics.behemoth_rock_victims++
				SSblackbox.record_feedback("tally", "round_statistics", 1, "behemoth_rock_victims")
			else if(isearthpillar(affected_atom) || isvehicle(affected_atom) || ishitbox(affected_atom) || istype(affected_atom, /obj/structure/reagent_dispensers/fueltank))
				affected_atom.do_jitter_animation()
				new /obj/effect/temp_visual/behemoth/landslide/hit(affected_atom.loc)
				playsound(affected_atom.loc, SFX_BEHEMOTH_EARTH_PILLAR_HIT, 40)
				if(isearthpillar(affected_atom))
					var/obj/structure/earth_pillar/affected_pillar = affected_atom
					if(affected_pillar.warning_flashes < initial(affected_pillar.warning_flashes))
						continue
					affected_pillar.call_area_attack()
					var/list/turf/spread_turfs = filled_turfs(affected_pillar.loc, EARTH_PILLAR_SPREAD_RADIUS, include_edge = FALSE, pass_flags_checked = PASS_GLASS|PASS_PROJECTILE)
					var/wind_up_duration = initial(affected_pillar.warning_flashes) * 10
					do_warning(xeno_owner, spread_turfs, wind_up_duration)
					addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(behemoth_area_attack), xeno_owner, spread_turfs, enhanced), wind_up_duration)
					continue
				if(isvehicle(affected_atom) || ishitbox(affected_atom))
					var/obj/obj_victim = affected_atom
					var/damage_add = 0
					if(ismecha(obj_victim))
						damage_add = 1.6
					obj_victim.take_damage(attack_damage * (AREA_ATTACK_DAMAGE_VEHICLE_MODIFIER + damage_add), MELEE)
					continue
				if(istype(affected_atom, /obj/structure/reagent_dispensers/fueltank))
					var/obj/structure/reagent_dispensers/fueltank/affected_tank = affected_atom
					affected_tank.explode()
					continue

/// Warns nearby players, in any way or form, of the incoming ability and the range it will affect.
/proc/do_warning(owner, list/turf/target_turfs, duration)
	if(!owner || !length(target_turfs) || !duration)
		CRASH("do_warning([owner], [length(target_turfs)], [duration]) called with improper arguments")
	if(!isxeno(owner))
		return
	var/mob/living/carbon/xenomorph/xeno_owner = owner
	var/datum/action/ability/xeno_action/primal_wrath/primal_wrath_action = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	var/warning_type = primal_wrath_action?.ability_active? /obj/effect/temp_visual/behemoth/warning/enhanced : /obj/effect/temp_visual/behemoth/warning
	for(var/turf/target_turf AS in target_turfs)
		new warning_type(target_turf, duration)
		playsound(target_turf, 'sound/effects/alien/behemoth/rumble.ogg', 15, TRUE)
		for(var/mob/living/target_living in target_turf)
			if(xeno_owner.issamexenohive(target_living) || target_living.stat == DEAD || CHECK_BITFIELD(target_living.status_flags, INCORPOREAL|GODMODE))
				continue
