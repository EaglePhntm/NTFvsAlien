/*
 * Holding down the trigger of an automatic weapon.
 *
 * NTF's mech guns aim at the thing or tile that was under the cursor when the mouse last moved, and
 * give up for good the first time they can't fire. In an exosuit the gun follows the cursor's place
 * on the screen instead, so walking forward doesn't leave the aim behind, and for as long as the
 * button is held a gun that had to stop (reloaded, still cooling down, the power flickered) starts
 * again by itself.
 */

/// How often a held trigger that isn't firing is tried again.
#define MECH_TRIGGER_RETRY (0.1 SECONDS)

/obj/vehicle/sealed/mecha/modular
	/// Weapon -> the pilot holding its trigger down.
	var/list/held_triggers

/obj/item/mecha_parts/mecha_equipment/weapon
	/// The cursor's place on the firer's screen, as list(x, y) in tiles from its centre.
	var/list/cursor_offset

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	if(!.)
		return
	RegisterSignal(M, COMSIG_MOB_MOUSEUP, PROC_REF(on_pilot_mouse_up), override = TRUE)
	RegisterSignal(M, COMSIG_MOB_MOUSEDRAG, PROC_REF(on_pilot_mouse_drag), override = TRUE)

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	UnregisterSignal(M, list(COMSIG_MOB_MOUSEUP, COMSIG_MOB_MOUSEDRAG))
	for(var/weapon in held_triggers?.Copy())
		if(held_triggers[weapon] == M)
			LAZYREMOVE(held_triggers, weapon)
	return ..()

/obj/vehicle/sealed/mecha/modular/unregister_equipment(obj/item/mecha_parts/mecha_equipment/equip)
	LAZYREMOVE(held_triggers, equip)
	return ..()

/// Hands let go with their own mouse button, everything else with any.
/obj/vehicle/sealed/mecha/modular/proc/on_pilot_mouse_up(mob/source, atom/object, turf/location, control, params)
	SIGNAL_HANDLER
	var/button = params2list(params)[BUTTON]
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/weapon as anything in held_triggers?.Copy())
		if(held_triggers[weapon] != source)
			continue
		if(is_hand_hardpoint(weapon.mounted_hardpoint) && button != (weapon.mounted_hardpoint == HARDPOINT_LEFT_HAND ? LEFT_CLICK : RIGHT_CLICK))
			continue
		LAZYREMOVE(held_triggers, weapon)

/obj/vehicle/sealed/mecha/modular/proc/on_pilot_mouse_drag(mob/source, atom/src_object, atom/over_object, turf/src_location, turf/over_location, src_control, over_control, params)
	SIGNAL_HANDLER
	var/atom/aimed
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/weapon as anything in held_triggers)
		if(held_triggers[weapon] != source || uses_fixed_aim(weapon))
			continue
		aimed ||= get_mech_cursor_target(over_object, over_location, source, params2list(params))
		// Off the map, or on the exosuit itself: keep the last aim.
		if(!aimed || aimed == src)
			return
		weapon.note_cursor(aimed, source)
		if(weapon.is_trigger_working())
			weapon.set_target(aimed)

/**
 * What the cursor points at in the world. Ground the pilot can't see (smoke, darkness, walls) and the
 * HUD count as the tile behind them, and things drawn in the world without a tile of their own as the
 * tile they're drawn on. Null if there's nothing there.
 */
/proc/get_mech_cursor_target(atom/over, turf/location, mob/user, list/modifiers)
	if(istype(over, /atom/movable/screen))
		return params2turf(modifiers["screen-loc"], get_turf(user.client?.eye || user), user.client)
	if(isturf(over) || isturf(over?.loc))
		return over
	return location

/// Tries every held trigger that isn't firing again, for as long as any are held.
/obj/vehicle/sealed/mecha/modular/proc/check_held_triggers()
	if(!LAZYLEN(held_triggers) || QDELING(src))
		return
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/weapon as anything in held_triggers.Copy())
		if(!weapon.is_trigger_working())
			resume_fire(weapon, held_triggers[weapon])
	addtimer(CALLBACK(src, PROC_REF(check_held_triggers)), MECH_TRIGGER_RETRY, TIMER_UNIQUE)

/// Starts a held weapon again if nothing stops it. Quiet: the pilot was told why when they pressed.
/obj/vehicle/sealed/mecha/modular/proc/resume_fire(obj/item/mecha_parts/mecha_equipment/weapon/weapon, mob/living/pilot)
	if(!weapon.is_automatic() || !(pilot in occupants) || pilot.incapacitated(TRUE) || !is_equipment_controller(pilot))
		return
	if(weapons_safety || completely_disabled || equipment_disabled || is_currently_ejecting || phasing || construction_state || (mecha_flags & CANNOT_INTERACT) || can_reach_out())
		return
	if(is_hand_hardpoint(weapon.mounted_hardpoint) ? !armed_hands[weapon.mounted_hardpoint] : selected_hardpoint != weapon.mounted_hardpoint)
		return
	if(!can_use_equipment(null, weapon) || TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_EQUIPMENT(weapon.cooldown_key)) || !weapon.can_resume())
		return
	var/turf/target = uses_fixed_aim(weapon) ? get_aim_target(weapon.mounted_hardpoint) : weapon.get_cursor_turf(pilot)
	if(!target || (weapon.windup_delay && !uses_fixed_aim(weapon) && !weapon.in_fire_cone(target)))
		return
	if(SEND_SIGNAL(src, COMSIG_MECHA_EQUIPMENT_CLICK, pilot, target) & COMPONENT_CANCEL_EQUIPMENT_CLICK)
		return
	// Left over from before it stopped. Firing registers them again.
	weapon.UnregisterSignal(pilot, list(COMSIG_MOB_MOUSEDRAG, COMSIG_MOB_MOUSEUP))
	INVOKE_ASYNC(weapon, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment, action), pilot, target, list())

/// TRUE if it keeps firing for as long as the trigger is held.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/is_automatic()
	return fire_mode == GUN_FIREMODE_AUTOMATIC || fire_mode == GUN_FIREMODE_AUTOBURST

/// TRUE while it's firing or winding up.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/is_trigger_working()
	var/datum/component/automatedfire/autofire/autofire = GetComponent(/datum/component/automatedfire/autofire)
	return autofire?.shooting || windup_checked == WEAPON_WINDUP_CHECKING

/// TRUE if it has what it needs to fire.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/can_resume()
	return activated && !is_component_broken() && !HAS_TRAIT(chassis, TRAIT_MELEE_CORE) && (!energy_drain || chassis.has_charge(energy_drain))

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/can_resume()
	return projectiles > 0 && ..()

/obj/item/mecha_parts/mecha_equipment/weapon/action(mob/source, atom/target, list/modifiers)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && fire_mode != GUN_FIREMODE_SEMIAUTO)
		LAZYSET(mech.held_triggers, src, source)
		note_cursor(target, source)
		addtimer(CALLBACK(mech, TYPE_PROC_REF(/obj/vehicle/sealed/mecha/modular, check_held_triggers)), MECH_TRIGGER_RETRY, TIMER_UNIQUE)
	return ..()

/// How far binoculars have shifted `user`'s view, as list(x, y) in tiles.
/proc/get_view_shift(mob/user)
	return list(round((user?.client?.pixel_x || 0) / world.icon_size), round((user?.client?.pixel_y || 0) / world.icon_size))

/// Remembers where on `user`'s screen `aimed` is.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/note_cursor(atom/aimed, mob/user)
	var/turf/here = get_turf(chassis)
	var/turf/there = get_turf(aimed)
	if(!here || !there)
		return
	var/list/shift = get_view_shift(user)
	cursor_offset = list(there.x - here.x - shift[1], there.y - here.y - shift[2])

/// The tile under the cursor now, wherever the exosuit has moved to since.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/get_cursor_turf(mob/user)
	var/turf/here = get_turf(chassis)
	if(!here || !cursor_offset)
		return null
	var/list/shift = get_view_shift(user)
	var/turf/there = locate(clamp(here.x + cursor_offset[1] + shift[1], 1, world.maxx), clamp(here.y + cursor_offset[2] + shift[2], 1, world.maxy), here.z)
	// Pointing at the exosuit itself is straight ahead.
	return there == here ? get_step(here, chassis.dir) : there

/// Keeps the aim under the cursor. A living target is tracked for as long as it's in the firing arc.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/follow_cursor()
	var/turf/there = get_cursor_turf(current_firer)
	if(!there)
		return
	var/mob/living/victim = current_target
	if(isliving(victim))
		if(!QDELETED(victim) && victim.stat != DEAD && victim.z == there.z && in_fire_cone(victim))
			return
	else if(current_target && get_turf(current_target) == there)
		return
	set_target(there)

/// TRUE if `target` is inside the normal firing arc.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/in_fire_cone(atom/target)
	return get_between_angles(Get_Angle(chassis, target), dir2angle(chassis.dir)) <= MECH_FIRE_CONE_ALLOWED / 2

/// TRUE if a press outside the arc should hold this weapon's fire until the exosuit turns to face it.
/obj/vehicle/sealed/mecha/modular/proc/can_hold_fire_for(obj/item/mecha_parts/mecha_equipment/weapon/weapon, atom/target)
	return istype(weapon) && !flipped && !weapon.windup_delay && weapon.is_automatic() && !uses_fixed_aim(weapon) && !Adjacent(target)

#undef MECH_TRIGGER_RETRY
