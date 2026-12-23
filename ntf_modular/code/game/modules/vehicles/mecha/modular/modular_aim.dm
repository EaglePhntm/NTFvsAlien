/*
 * Shoulder weapons don't follow the cursor. They fire along a fixed line set on the hardpoint,
 * straight ahead by default. The pilot traverses that line from the aim menu (click the selected
 * shoulder hardpoint's HUD button again), a step at a time, up to the edge of the exosuit's
 * normal front firing arc. The step size can be made finer or coarser from the same menu.
 *
 * Clicking in the world doesn't fire them: the HUD's FIRE button does (hold it for automatic
 * weapons). The FIRE button fires whichever shoulder hardpoint is selected. (Clicks never pick
 * shoulder weapons: see get_click_equipment.)
 */

/obj/vehicle/sealed/mecha/modular
	/// Hardpoint -> aim offset in degrees from straight ahead. Positive is to the exosuit's right.
	var/list/shoulder_aim = list()
	/// TRUE while the FIRE button is firing a shoulder weapon, so the click goes through.
	var/firing_fixed_aim = FALSE
	/// TRUE while a pilot has the aim menu open.
	var/aim_menu_open = FALSE
	/// Degrees one traverse in the aim menu turns. One of MECH_SHOULDER_AIM_STEPS.
	var/aim_step = MECH_SHOULDER_AIM_DEFAULT_STEP

/// TRUE if `equip` fires along its hardpoint's set aim instead of at the cursor.
/obj/vehicle/sealed/mecha/modular/proc/uses_fixed_aim(obj/item/mecha_parts/mecha_equipment/equip)
	if(!equip || !(equip.mounted_hardpoint in list(HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)))
		return FALSE
	return istype(equip, /obj/item/mecha_parts/mecha_equipment/weapon) || istype(equip, /obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted)

/obj/vehicle/sealed/mecha/modular/proc/get_aim_offset(hardpoint)
	return shoulder_aim[hardpoint] || 0

/// A far-off turf along `hardpoint`'s aim line, for the weapon to fire at. Far away so that
/// rounding to a whole turf barely bends the line, but never past the edge of the map.
/obj/vehicle/sealed/mecha/modular/proc/get_aim_target(hardpoint)
	var/turf/here = get_turf(src)
	if(!here)
		return null
	var/angle = dir2angle(dir) + get_aim_offset(hardpoint)
	var/step_x = sin(angle)
	var/step_y = cos(angle)
	var/range = 100
	if(step_x > 0.001)
		range = min(range, (world.maxx - here.x) / step_x)
	else if(step_x < -0.001)
		range = min(range, (here.x - 1) / -step_x)
	if(step_y > 0.001)
		range = min(range, (world.maxy - here.y) / step_y)
	else if(step_y < -0.001)
		range = min(range, (here.y - 1) / -step_y)
	range = max(range, 1)
	var/target_x = clamp(here.x + round(step_x * range), 1, world.maxx)
	var/target_y = clamp(here.y + round(step_y * range), 1, world.maxy)
	return locate(target_x, target_y, here.z)

/// Aim as text, for the HUD: "AHEAD", "20° R", "40° L".
/obj/vehicle/sealed/mecha/modular/proc/get_aim_text(hardpoint)
	var/offset = get_aim_offset(hardpoint)
	if(!offset)
		return "AHEAD"
	return "[abs(offset)]° [offset > 0 ? "R" : "L"]"

/obj/vehicle/sealed/mecha/modular/on_mouseclick(mob/user, atom/target, turf/location, control, list/modifiers)
	// NTF mechs act on mouse down, with the params still as text.
	if(!islist(modifiers))
		modifiers = params2list(modifiers)
	if(LAZYACCESS(modifiers, MIDDLE_CLICK) || LAZYACCESS(modifiers, BUTTON) == MIDDLE_CLICK)
		return // Leave middle click to the pilot, including over the fire button.
	// The HUD's FIRE button fires the selected shoulder weapon. Pressing it on mouse down lets an
	// automatic weapon keep firing until the button comes up.
	if(istype(target, /atom/movable/screen/modular_mech/fire))
		var/atom/movable/screen/modular_mech/fire/fire_button = target
		if(fire_button.owner == src && !LAZYACCESS(modifiers, RIGHT_CLICK) && (user in occupants) && !user.incapacitated(TRUE))
			if(!uses_fixed_aim(get_selected_equipment()))
				balloon_alert(user, "select a shoulder weapon!")
			else
				fire_fixed_weapon(user)
		return
	// Clicking the exosuit itself from inside works the hatch: left-click opens or closes it,
	// right-click (or alt-click) locks or unlocks it.
	if(target == src && !LAZYACCESS(modifiers, SHIFT_CLICK) && !isAI(user))
		if(LAZYACCESS(modifiers, ALT_CLICK) || LAZYACCESS(modifiers, RIGHT_CLICK))
			INVOKE_ASYNC(src, PROC_REF(set_hatch_lock), !hatch_locked, user)
		else
			INVOKE_ASYNC(src, PROC_REF(set_hatch), !hatch_closed, user)
		return COMSIG_MOB_CLICK_CANCELED
	// Reaching out of the cockpit: the click is the pilot's own (see modular_reach.dm).
	if(can_reach_out() && !isAI(user))
		if(LAZYACCESS(modifiers, SHIFT_CLICK))
			return // Examining works as usual.
		var/turf/spot = get_turf(target)
		if(spot && is_in_front_blind_spot(spot) && get_dist(src, spot) <= 1)
			balloon_alert(user, "can't reach past the front armour!")
			return COMSIG_MOB_CLICK_CANCELED
		return
	// Punches use the arm the melee setting picks; by default the clicked button's side (left
	// click the left arm, right click the right). The punch itself is wound up (see wind_up_punch()).
	punching_hand = get_punching_hand(modifiers)
	. = modular_mouseclick(user, target, location, control, modifiers)
	punching_hand = null
	auto_reload_weapons()

/// The arm a click would punch with (see get_punching_hand()).
/obj/vehicle/sealed/mecha/modular/proc/get_punching_arm(list/modifiers)
	return get_arm_for_hand(get_punching_hand(modifiers))

/*
 * Telegraphed punches, after Bay: the exosuit draws its arm back and the blow lands after a
 * wind-up as long as the arm's action delay, if the target is still there. A target that steps
 * away in time dodges it. While one punch winds up, more clicks or bumps are ignored rather than
 * starting (or cancelling) another, so smashing into a wall with a movement key held works.
 */

/obj/vehicle/sealed/mecha/modular
	/// TRUE while a punch is winding up.
	var/punch_winding_up = FALSE

/obj/vehicle/sealed/mecha/modular/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_MECHA_MELEE_CLICK, PROC_REF(on_melee_click))

/// The base mech is about to punch from a click: wind it up instead.
/obj/vehicle/sealed/mecha/modular/proc/on_melee_click(datum/source, mob/living/pilot, atom/target, on_cooldown, adjacent)
	SIGNAL_HANDLER
	if(!on_cooldown && adjacent && !punch_winding_up)
		INVOKE_ASYNC(src, PROC_REF(wind_up_punch), pilot, target, punching_hand || HARDPOINT_LEFT_HAND)
	return COMPONENT_CANCEL_MELEE_CLICK

// Smashing into obstacles (the "smash" setting) winds up a punch too, instead of the instant hit.
/obj/vehicle/sealed/mecha/modular/Bump(atom/obstacle)
	var/smash = bumpsmash
	bumpsmash = FALSE
	. = ..()
	bumpsmash = smash
	if(!smash || . || phasing || QDELETED(obstacle) || punch_winding_up || TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MELEE_ATTACK))
		return
	var/list/drivers = return_drivers()
	if(!length(drivers))
		return
	var/mob/living/pilot = drivers[1]
	if(!can_use_hands(pilot))
		return
	INVOKE_ASYNC(src, PROC_REF(wind_up_punch), pilot, obstacle, get_bump_punch_hand())

/// Hand that smashes obstacles: the melee setting's arm, or the strongest working one when that
/// follows the mouse button.
/obj/vehicle/sealed/mecha/modular/proc/get_bump_punch_hand()
	if(melee_arm_mode != MECH_MELEE_BUTTON)
		return get_punching_hand(list())
	var/best_hand = HARDPOINT_LEFT_HAND
	var/best_damage = -1
	for(var/hand in list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND))
		var/obj/item/mech_part/arms/arm = get_arm_for_hand(hand)
		if(arm?.is_functional() && arm.melee_damage > best_damage)
			best_hand = hand
			best_damage = arm.melee_damage
	return best_hand

/// How long `arm` takes to wind up a punch.
/obj/vehicle/sealed/mecha/modular/proc/get_punch_windup(obj/item/mech_part/arms/arm)
	return arm.get_action_delay()

/**
 * Draws back the arm on `hand` and, after the wind-up, hits `target` if it's still in reach.
 * Returns TRUE if the blow landed.
 */
/obj/vehicle/sealed/mecha/modular/proc/wind_up_punch(mob/living/pilot, atom/target, hand)
	var/obj/item/mech_part/arms/arm = get_arm_for_hand(hand)
	// A punch costs the exosuit's melee drain plus the arm's own use.
	var/punch_cost = melee_energy_drain + get_arm_use_cost(hand)
	if(punch_winding_up || !arm?.is_functional() || !has_charge(punch_cost))
		return FALSE
	punch_winding_up = TRUE
	var/side = hand == HARDPOINT_LEFT_HAND ? MECH_SIDE_LEFT : MECH_SIDE_RIGHT
	visible_message(span_danger("[src] draws back its [side] arm, winding up a blow at [target]!"), blind_message = span_hear("You hear heavy hydraulics winding up."))
	playsound(src, 'sound/mecha/hydraulic.ogg', 50, TRUE)
	var/ready = do_after(pilot, get_punch_windup(arm), NONE, src, BUSY_ICON_DANGER, extra_checks = CALLBACK(src, PROC_REF(can_finish_punch), pilot, target, arm))
	punch_winding_up = FALSE
	if(QDELETED(src) || QDELETED(target) || !(pilot in occupants))
		return FALSE
	if(!ready || !Adjacent(target))
		visible_message(span_warning("[src]'s blow swings through empty air!"))
		playsound(src, 'sound/weapons/punchmiss.ogg', 40, TRUE)
		return FALSE
	if(!use_power(punch_cost))
		return FALSE
	land_blow(target, pilot, arm.melee_damage, knockback_size = MOB_SIZE_HUMAN)
	TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MELEE_ATTACK, max(2, round(arm.get_action_delay() / 2)))
	note_punch(hand)
	return TRUE

/**
 * One blow from the exosuit at `target`, for `damage`. Things take it as NTF's mech melee, which only
 * hurts objects; people take it here instead, through their melee armour, and anyone of
 * `knockback_size` or smaller is knocked back a tile. Returns the damage people took, or null.
 */
/obj/vehicle/sealed/mecha/modular/proc/land_blow(atom/target, mob/living/pilot, damage, penetration = 0, sharp = FALSE, knockback_size = MOB_SIZE_HUMAN, hit_sound = 'sound/weapons/punch4.ogg', verb = "punches")
	if(!isliving(target))
		var/old_force = force
		force = damage
		target.mech_melee_attack(src, pilot)
		force = old_force
		return
	var/mob/living/victim = target
	do_attack_animation(victim, ATTACK_EFFECT_SMASH)
	playsound(victim, hit_sound, 50, TRUE)
	. = victim.apply_damage(damage, BRUTE, pilot?.zone_selected || BODY_ZONE_CHEST, MELEE, sharp, sharp, TRUE, penetration, pilot)
	visible_message(span_danger("[src] [verb] [victim]!"))
	log_combat(pilot, victim, verb, src)
	if(victim.stat != DEAD && victim.mob_size <= knockback_size)
		var/turf/knocked = get_step(victim, get_dir(src, victim))
		if(knocked && !knocked.density && !isspaceturf(knocked))
			victim.throw_at(knocked, 1, 2, pilot)

/// Wind-up check: the arm still works, the pilot's still at the controls and the target's in reach.
/obj/vehicle/sealed/mecha/modular/proc/can_finish_punch(mob/living/pilot, atom/target, obj/item/mech_part/arms/arm)
	return !QDELETED(target) && arm.owner == src && arm.is_functional() && (pilot in occupants) && power == MECH_POWER_ON && !flipped && Adjacent(target)

/// Fires the selected shoulder weapon along its aim, through the normal click checks.
/obj/vehicle/sealed/mecha/modular/proc/fire_fixed_weapon(mob/user)
	var/obj/item/mecha_parts/mecha_equipment/equip = get_selected_equipment()
	if(!uses_fixed_aim(equip))
		return
	var/turf/aim_target = get_aim_target(equip.mounted_hardpoint)
	if(!aim_target)
		return
	firing_fixed_aim = TRUE
	// No click position: with one, projectiles aim at the cursor on screen.
	modular_mouseclick(user, aim_target, aim_target, null, list())
	firing_fixed_aim = FALSE

/**
 * Aim menu for a shoulder hardpoint. Stays open between adjustments until the pilot closes it.
 * Each traverse is instant; "finer" and "coarser" change how far one traverse turns.
 */
/obj/vehicle/sealed/mecha/modular/proc/open_aim_menu(hardpoint, mob/user)
	if(aim_menu_open)
		close_hud_menu(user)
		return
	aim_menu_open = TRUE
	while(TRUE)
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		if(!uses_fixed_aim(equip) || !(user in occupants) || user.incapacitated(TRUE))
			break
		var/left_label = "left [aim_step]°"
		var/right_label = "right [aim_step]°"
		var/list/choices = list(left_label, right_label, "centre", "finer", "coarser")
		if(equip.can_hud_toggle())
			choices += equip.get_hud_control_label()
		balloon_alert(user, "aim: [lowertext(get_aim_text(hardpoint))] (step [aim_step]°)")
		var/picked = modular_mech_pick(user, src, choices)
		if(!picked || hardpoints[hardpoint] != equip || !(user in occupants))
			break
		switch(picked)
			if("centre")
				set_aim(hardpoint, 0, user)
			if("finer")
				change_aim_step(-1, user)
			if("coarser")
				change_aim_step(1, user)
			else
				if(picked == left_label || picked == right_label)
					set_aim(hardpoint, get_aim_offset(hardpoint) + (picked == left_label ? -aim_step : aim_step), user)
				else
					equip.hud_toggle(user)
					update_hud()
	aim_menu_open = FALSE

/// Closes a radial menu this exosuit opened for `user`. Returns TRUE if one was open.
/obj/vehicle/sealed/mecha/modular/proc/close_hud_menu(mob/user)
	var/datum/radial_menu/menu = GLOB.radial_menus["defmenu_[REF(user)]_[REF(src)]"]
	if(!menu)
		return FALSE
	menu.finished = TRUE
	return TRUE

/// Moves to the next finer (`direction` -1) or coarser (+1) traverse step.
/obj/vehicle/sealed/mecha/modular/proc/change_aim_step(direction, mob/user)
	var/list/steps = MECH_SHOULDER_AIM_STEPS
	var/index = clamp(steps.Find(aim_step) + direction, 1, length(steps))
	aim_step = steps[index]
	balloon_alert(user, "step [aim_step]°")

/// Points `hardpoint`'s aim at `new_offset` degrees, straight away. Returns TRUE if it moved.
/obj/vehicle/sealed/mecha/modular/proc/set_aim(hardpoint, new_offset, mob/user)
	new_offset = clamp(new_offset, -MECH_SHOULDER_AIM_MAX, MECH_SHOULDER_AIM_MAX)
	if(new_offset == get_aim_offset(hardpoint))
		balloon_alert(user, new_offset ? "at the limit!" : "already ahead")
		return FALSE
	if(power != MECH_POWER_ON)
		balloon_alert(user, "power is off!")
		return FALSE
	shoulder_aim[hardpoint] = new_offset
	playsound(src, 'sound/mecha/mechmove01.ogg', 25, TRUE)
	update_hud()
	return TRUE
