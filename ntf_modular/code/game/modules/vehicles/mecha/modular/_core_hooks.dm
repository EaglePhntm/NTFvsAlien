/*
 * Hooks into the base mech code for modular exosuits.
 *
 * On Daedalus these were small edits to the base mech files. Here they're overrides kept in this
 * file instead, so none of NTF's own mech files need changing.
 */

// Equipment settings for modular exosuits.
/obj/item/mecha_parts/mecha_equipment
	/// Can be mounted on modular exosuits at all.
	var/modular_compatible = TRUE
	/// Hardpoints this can be mounted on. Null means pick from equipment_slot.
	var/list/modular_hardpoints
	/// MECH_SOFTWARE_* class a modular exosuit needs to use this, or null.
	var/required_software
	/// icon_state prefix in mech_overlay_icon, drawn on modular exosuits as "[state]_[hardpoint]".
	var/mech_overlay_state
	/// Icon holding the overlay states.
	var/mech_overlay_icon = 'ntf_modular/icons/mecha/modular/mech_weapon_overlays.dmi'
	/// Can be used while a modular exosuit is toppled, in any direction.
	var/usable_while_down = FALSE
	/// Hardpoint this is mounted on, when on a modular exosuit.
	var/mounted_hardpoint

/*
 * Attaching and detaching. Modular exosuits file equipment by hardpoint (see
 * modular_hardpoints.dm); other mechs use the normal code.
 */

/obj/item/mecha_parts/mecha_equipment/attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	if(!istype(M, /obj/vehicle/sealed/mecha/modular))
		return ..()
	var/obj/vehicle/sealed/mecha/modular/mech = M
	LAZYADD(mech.flat_equipment, src)
	chassis = mech
	forceMove(mech)
	mech.register_equipment(src, attach_right)
	mech.refresh_movement()
	mech.update_icon()
	log_message("[src] initialized.", LOG_MECHA)

/obj/item/mecha_parts/mecha_equipment/detach(atom/moveto)
	if(!istype(chassis, /obj/vehicle/sealed/mecha/modular))
		return ..()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	moveto = moveto || get_turf(mech)
	forceMove(moveto)
	LAZYREMOVE(mech.flat_equipment, src)
	mech.unregister_equipment(src)
	log_message("[src] removed from equipment.", LOG_MECHA)
	chassis = null
	if(!QDELETED(mech))
		mech.refresh_movement()
		mech.update_icon()

/*
 * Weapons. NTF mech weapons fire while the mouse button is held, and stop when the matching
 * button comes up. Shoulder weapons fire from the HUD's FIRE button instead (modular_aim.dm), so
 * any button coming up stops them.
 */

/obj/item/mecha_parts/mecha_equipment/weapon/stop_fire(mob/living/source, atom/object, location, control, params)
	if(!istype(chassis, /obj/vehicle/sealed/mecha/modular) || is_hand_hardpoint(mounted_hardpoint))
		return ..()
	SEND_SIGNAL(src, COMSIG_MECH_STOP_FIRE)
	if(!HAS_TRAIT(src, TRAIT_GUN_BURST_FIRING))
		reset_fire()
	UnregisterSignal(source, list(COMSIG_MOB_MOUSEDRAG, COMSIG_MOB_MOUSEUP))

// The exosuit steers weapons itself while their trigger is held (see modular_trigger.dm). Shoulder
// weapons keep to their set aim: dragging the mouse doesn't steer them.
/obj/item/mecha_parts/mecha_equipment/weapon/change_target(datum/source, atom/src_object, atom/over_object, turf/src_location, turf/over_location, src_control, over_control, params)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && (mech.uses_fixed_aim(src) || LAZYACCESS(mech.held_triggers, src)))
		return
	return ..()

/*
 * Shoulder weapons fire along the hardpoint's aim, so the line follows the exosuit as it turns and
 * walks. Shoulder mounts traverse up to MECH_SHOULDER_AIM_MAX (80 degrees) either side, further than
 * NTF's normal mech firing cone (MECH_FIRE_CONE_ALLOWED, 60 either side), so for them the shot is
 * fired here without the cone check. The rest is NTF's own weapon fire(), unchanged.
 */
/obj/item/mecha_parts/mecha_equipment/weapon/fire()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && fire_mode != GUN_FIREMODE_SEMIAUTO && !mech.uses_fixed_aim(src))
		follow_cursor()
	if(!istype(mech) || !current_target || !mech.uses_fixed_aim(src))
		return ..()
	var/turf/aim = mech.get_aim_target(mounted_hardpoint)
	if(aim)
		set_target(aim)
	if(!action_checks(current_target, TRUE))
		return NONE
	if(windup_checked == WEAPON_WINDUP_CHECKING)
		return

	var/type_to_spawn = CHECK_BITFIELD(initial(ammotype.ammo_behavior_flags), AMMO_HITSCAN) ? /atom/movable/projectile/hitscan : /atom/movable/projectile
	var/atom/movable/projectile/projectile_to_fire = new type_to_spawn(get_turf(src), initial(ammotype.hitscan_effect_icon))
	projectile_to_fire.generate_bullet(GLOB.ammo_list[ammotype])

	apply_weapon_modifiers(projectile_to_fire, current_firer)
	var/proj_scatter = variance
	if(istype(chassis, /obj/vehicle/sealed/mecha/combat/greyscale))
		var/obj/vehicle/sealed/mecha/combat/greyscale/grey = chassis
		var/datum/mech_limb/arm/holding
		if(grey.equip_by_category[MECHA_R_ARM] == src)
			holding = grey.limbs[MECH_GREY_R_ARM]
		else
			holding = grey.limbs[MECH_GREY_L_ARM]
		proj_scatter += holding.scatter_mod //todo: we can probably just make the scatter_modmod apply directly to the gun like attachments do
	var/firing_angle = get_angle_with_scatter(chassis, current_target, max(proj_scatter, 0), projectile_to_fire.p_x, projectile_to_fire.p_y)

	playsound(chassis, fire_sound, 25, TRUE)
	projectile_to_fire.fire_at(current_target, current_firer, chassis, projectile_to_fire.ammo.max_range, projectile_to_fire.projectile_speed, firing_angle, suppress_light = HAS_TRAIT(src, TRAIT_GUN_SILENCED))

	chassis.use_power(energy_drain)
	chassis.log_message("Fired from [name], targeting [current_target] at [AREACOORD(current_target)].", LOG_ATTACK)

	if(!muzzle_flash || muzzle_flash.applied)
		return AUTOFIRE_CONTINUE|AUTOFIRE_SUCCESS

	var/prev_light = light_range
	if(!light_on && (light_range <= muzzle_flash_lum))
		set_light_range(muzzle_flash_lum)
		set_light_color(muzzle_flash_color)
		set_light_on(TRUE)
		addtimer(CALLBACK(src, PROC_REF(reset_light_range), prev_light), 0.1 SECONDS)

	var/mech_slot = chassis.equip_by_category[MECHA_R_ARM] == src ? MECHA_R_ARM : MECHA_L_ARM
	if(istype(chassis, /obj/vehicle/sealed/mecha/combat/greyscale/core))
		//snowflake sprites mean snowflake offsets, wheeeeeeeeeeeeeeeeeeeeee
		var/obj/vehicle/sealed/mecha/combat/greyscale/core/core = chassis
		if(core.swapped_to_backweapons)
			mech_slot = mech_slot == MECHA_R_ARM ? MECHA_R_BACK : MECHA_L_BACK
		muzzle_flash.pixel_w = flash_offsets_core[mech_slot][dir2text_short(chassis.dir)][1]
		muzzle_flash.pixel_z = flash_offsets_core[mech_slot][dir2text_short(chassis.dir)][2]
		// more or less all the same changes cus arm icons. feel free to make it more accurate or make boosting use pixel offsets
		if(core.leg_overload_mode)
			muzzle_flash.pixel_z -= 2
	else
		muzzle_flash.pixel_w = flash_offsets[mech_slot][dir2text_short(chassis.dir)][1]
		muzzle_flash.pixel_z = flash_offsets[mech_slot][dir2text_short(chassis.dir)][2]
	switch(chassis.dir)
		if(NORTH)
			muzzle_flash.layer = initial(muzzle_flash.layer)
		if(SOUTH, EAST, WEST)
			muzzle_flash.layer = ABOVE_ALL_MOB_LAYER+0.01
	muzzle_flash.transform = null
	muzzle_flash.transform = turn(muzzle_flash.transform, firing_angle)
	chassis.vis_contents += muzzle_flash
	muzzle_flash.applied = TRUE

	addtimer(CALLBACK(src, PROC_REF(remove_flash), muzzle_flash), 0.2 SECONDS)
	if(smoke_effect)
		var/x_component = sin(firing_angle) * 40
		var/y_component = cos(firing_angle) * 40
		var/obj/effect/abstract/particle_holder/gun_smoke = new(get_turf(src), /particles/firing_smoke)
		gun_smoke.particles.velocity = list(x_component, y_component)
		gun_smoke.particles.position = list(muzzle_flash.pixel_w - 16, muzzle_flash.pixel_z)
		addtimer(VARSET_CALLBACK(gun_smoke.particles, count, 0), 5)
		addtimer(VARSET_CALLBACK(gun_smoke.particles, drift, 0), 3)
		QDEL_IN(gun_smoke, 0.6 SECONDS)
	return AUTOFIRE_CONTINUE|AUTOFIRE_SUCCESS

// Wind-ups on shoulder weapons don't break off for being outside the normal firing cone either.
/obj/item/mecha_parts/mecha_equipment/weapon/do_after_checks(atom/target)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	// Letting go of the trigger stops an automatic weapon winding up.
	if(istype(mech) && is_automatic() && !LAZYACCESS(mech.held_triggers, src))
		return FALSE
	if(istype(mech) && mech.uses_fixed_aim(src))
		return TRUE
	return ..()

/*
 * Vision. Sensor vision modes (see modular_hud.dm) are added on top of the pilot's own sight.
 */

/mob/living/carbon/human/update_sight()
	. = ..()
	var/obj/vehicle/sealed/mecha/modular/mech = loc
	if(!client || !istype(mech) || !mech.sees_through_sensors(src))
		clear_fullscreen("modular_mech_lens", 0.3 SECONDS)
		clear_fullscreen("modular_mech_static", 0.3 SECONDS)
		set_light_tint(null)
		return
	mech.head.apply_vision(src)

/// Turns all the light this mob sees the colour of `tint`, as list(red, green, blue) out of 1. Null puts it back.
/mob/living/proc/set_light_tint(list/tint)
	for(var/atom/movable/screen/plane_master/rendering_plate/lighting/light as anything in hud_used?.get_true_plane_masters(RENDER_PLANE_LIGHTING))
		light.remove_filter("mech_light_tint")
		if(!tint)
			continue
		var/list/matrix = list()
		for(var/weight in list(0.3, 0.59, 0.11)) // How bright red, green and blue look.
			matrix += list(tint[1] * weight, tint[2] * weight, tint[3] * weight, 0)
		matrix += list(0,0,0,1, 0,0,0,0)
		// Before the night vision filters (3 and 4), so dark areas keep their colour.
		light.add_filter("mech_light_tint", 2, color_matrix_filter(matrix))

/// Adds the sensors' vision to `pilot`'s own.
/obj/item/mech_part/sensors/proc/apply_vision(mob/living/pilot)
	pilot.set_sight(pilot.sight | vision_flags)
	// Darkens the edges to a fifth of the night vision colour.
	var/atom/movable/screen/fullscreen/lens = pilot.overlay_fullscreen("modular_mech_lens", /atom/movable/screen/fullscreen/damage/brute/nvg/mech_lens, 4)
	lens.color = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, night_vision[1] / 500, night_vision[2] / 500, night_vision[3] / 500, 0)
	if(has_static)
		pilot.overlay_fullscreen("modular_mech_static", /atom/movable/screen/fullscreen/flash/noise/mech_static)
	else
		pilot.clear_fullscreen("modular_mech_static", 0)
	pilot.set_light_tint(light_tint)
	pilot.lighting_color_cutoffs = blend_cutoff_colors(pilot.lighting_color_cutoffs, night_vision)
	pilot.sync_lighting_plane_cutoff()

/// Dark rim around the view while sensor night vision is on.
/atom/movable/screen/fullscreen/damage/brute/nvg/mech_lens
	alpha = 190

/// Static for basic sensors. Goggles start at 20.
/atom/movable/screen/fullscreen/flash/noise/mech_static
	alpha = 12

/*
 * Helpers.
 */

/// TRUE if this mob can work on `target` with their hands right now: conscious and next to it.
/mob/proc/modular_mech_can_reach(atom/target)
	if(incapacitated() || !target)
		return FALSE
	return Adjacent(target)

/*
 * Clicks. The base mech's on_mouseclick() always uses the arm slots and punches with any arm.
 * Modular exosuits ask which hardpoint a click uses and whether the arm can punch, so they run
 * this copy of it, with those hooks, instead (see on_mouseclick() in modular_aim.dm).
 */

/// Returns the equipment a click should use, or null to punch. See modular_hardpoints.dm.
/obj/vehicle/sealed/mecha/modular/proc/get_click_equipment(mob/living/user, list/modifiers)
	if(LAZYACCESS(modifiers, RIGHT_CLICK))
		return equip_by_category[MECHA_R_ARM]
	return equip_by_category[MECHA_L_ARM]

/// Returns TRUE if the exosuit can currently punch. Called during click handling, must not sleep.
/obj/vehicle/sealed/mecha/modular/proc/can_use_hands(mob/living/user)
	return TRUE

/// Returns TRUE if the exosuit can currently use this equipment. Called during click handling, must not sleep.
/obj/vehicle/sealed/mecha/modular/proc/can_use_equipment(mob/living/user, obj/item/mecha_parts/mecha_equipment/equip)
	return TRUE

/// Files equipment under its hardpoint. See modular_hardpoints.dm.
/obj/vehicle/sealed/mecha/modular/proc/register_equipment(obj/item/mecha_parts/mecha_equipment/equip, attach_right = FALSE)
	return

/obj/vehicle/sealed/mecha/modular/proc/unregister_equipment(obj/item/mecha_parts/mecha_equipment/equip)
	return

/// The base mech's click handling, with the modular hooks. `modifiers` is a list.
/obj/vehicle/sealed/mecha/modular/proc/modular_mouseclick(mob/user, atom/target, turf/location, control, list/modifiers)
	// Ground hidden by smoke, darkness or walls. NTF goes by the click catcher's plane here, but that's
	// different on maps with more than one level.
	if(istype(target, /atom/movable/screen/click_catcher))
		target = get_mech_cursor_target(target, location, user, modifiers)
		modifiers["icon-x"] = num2text(ABS_PIXEL_TO_REL(text2num(modifiers["icon-x"])))
		modifiers["icon-y"] = num2text(ABS_PIXEL_TO_REL(text2num(modifiers["icon-y"])))
	else if(target && !isturf(target.loc) && !isturf(target) && isturf(location))
		target = location // Drawn there, but not on a tile itself.
	if(!target)
		return
	if(LAZYACCESS(modifiers, SHIFT_CLICK)) //Allows things to be examined.
		return target.mech_shift_click(src, user)
	if(weapons_safety)
		return
	if(isAI(user))
		. = COMSIG_MOB_CLICK_CANCELED
	if(!isturf(target) && !isturf(target.loc)) // Prevents inventory from being drilled
		return
	if(completely_disabled || is_currently_ejecting || (mecha_flags & CANNOT_INTERACT))
		return
	if(phasing)
		balloon_alert(user, "not while [phasing]!")
		return
	if(user.incapacitated(TRUE))
		return
	if(construction_state)
		balloon_alert(user, "maintenance panel open!")
		if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(user, "[icon2html(src, user)][span_warning("Equipment and arms are locked out while the maintenance panel is open. [get_maintenance_steps()]")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return
	if(!get_charge())
		return
	if(src == target)
		return
	var/dir_to_target = get_dir(src, target)
	if(!(mecha_flags & OMNIDIRECTIONAL_ATTACKS) && dir_to_target && !(dir_to_target & dir))//wrong direction
		var/obj/item/mecha_parts/mecha_equipment/aimed = get_click_equipment(user, modifiers)
		// An automatic weapon can be held ready while the exosuit turns to face the target.
		if(!(flipped && aimed?.usable_while_down) && !can_hold_fire_for(aimed, target))
			return
	var/mob/living/livinguser = user
	if(!is_equipment_controller(user))
		balloon_alert(user, "wrong seat for equipment!")
		return
	var/obj/item/mecha_parts/mecha_equipment/selected = get_click_equipment(livinguser, modifiers)
	// No equipment for the clicked button falls through to punching.
	if(selected)
		if(!can_use_equipment(livinguser, selected))
			return
		if(!Adjacent(target) && (selected.range & MECHA_RANGED))
			if(SEND_SIGNAL(src, COMSIG_MECHA_EQUIPMENT_CLICK, livinguser, target) & COMPONENT_CANCEL_EQUIPMENT_CLICK)
				return
			INVOKE_ASYNC(selected, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment, action), user, target, modifiers)
			return
		if((selected.range & MECHA_MELEE) && Adjacent(target))
			if(SEND_SIGNAL(src, COMSIG_MECHA_EQUIPMENT_CLICK, livinguser, target) & COMPONENT_CANCEL_EQUIPMENT_CLICK)
				return
			INVOKE_ASYNC(selected, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment, action), user, target, modifiers)
			return
	if(!(livinguser in return_controllers_with_flag(VEHICLE_CONTROL_MELEE)))
		to_chat(livinguser, span_warning("You're in the wrong seat to interact with your hands."))
		return
	if(!can_use_hands(livinguser))
		return
	var/on_cooldown = TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MELEE_ATTACK)
	var/adjacent = Adjacent(target)
	if(SEND_SIGNAL(src, COMSIG_MECHA_MELEE_CLICK, livinguser, target, on_cooldown, adjacent) & COMPONENT_CANCEL_MELEE_CLICK)
		return
	if(on_cooldown || !adjacent)
		return
	if(!has_charge(melee_energy_drain))
		return
	use_power(melee_energy_drain)
	if(force)
		target.mech_melee_attack(src, user)
		TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MELEE_ATTACK, melee_cooldown)


// Another mech's hydraulic clamp can pull a toppled modular exosuit back up (modular_flip.dm).
/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp/action(mob/source, atom/target, list/modifiers)
	if(action_checks(target) && mech_clamp_right_exosuit(src, source, target))
		return
	return ..()

/*
 * Equipment do_afters. NTF's do_after_mecha() and do_after_cooldown() check the facing with
 * do_after_checks(target) but never pass it the target, so on its own the check always fails and
 * the do_after stops on its first tick. On modular exosuits the target is passed.
 */

/obj/item/mecha_parts/mecha_equipment/do_after_mecha(atom/target, mob/user, delay)
	if(!istype(chassis, /obj/vehicle/sealed/mecha/modular))
		return ..()
	return do_after(user, delay, NONE, target, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(do_after_checks), target))

/obj/item/mecha_parts/mecha_equipment/do_after_cooldown(atom/target, mob/user, interaction_key)
	if(!istype(chassis, /obj/vehicle/sealed/mecha/modular))
		return ..()
	chassis.use_power(energy_drain)
	return do_after(user, equip_cooldown, NONE, target, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(do_after_checks), target))

/*
 * Open cockpits. NTF's mech process() tips the pilot of an open cockpit out when they're
 * incapacitated(), and that counts the hands every mech pilot has blocked, so every pilot of an
 * open-cockpit exosuit (power loader, crawler...) fell out within a second. Here they only fall out
 * when they really are out of it (unconscious, dead).
 */
/obj/vehicle/sealed/mecha/modular/process(delta_time)
	var/open_cockpit = !enclosed
	enclosed = TRUE
	. = ..()
	enclosed = !open_cockpit
	if(!open_cockpit)
		return
	for(var/mob/living/occupant as anything in occupants)
		if(occupant.incapacitated(TRUE))
			visible_message(span_warning("[occupant] tumbles out of the cockpit!"))
			mob_exit(occupant)

/*
 * Full auto or bursts, from the exosuit's settings (see burst_weapons_full_auto in
 * modular_settings.dm). Full auto: every gun that isn't single-shot fires full auto, burst guns at
 * about the same average rate as their bursts. Bursts: burst guns fire their own bursts, full-auto
 * guns MECH_BURST_SHOTS at a time, at their own rate, then pause as long as a burst takes. Taken off,
 * a gun fires its own way again. Single-shot guns are never changed.
 */

/// TRUE if this gun bursts by default.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/is_burst_weapon()
	return initial(fire_mode) == GUN_FIREMODE_BURSTFIRE || initial(fire_mode) == GUN_FIREMODE_AUTOBURST

/// Sets the gun to full auto (TRUE), bursts (FALSE), or its own way of firing (null). Returns TRUE
/// if it changed.
/obj/item/mecha_parts/mecha_equipment/weapon/proc/set_full_auto(full_auto)
	if(initial(fire_mode) == GUN_FIREMODE_SEMIAUTO)
		return FALSE
	var/new_mode = initial(fire_mode)
	var/shots = initial(burst_amount)
	var/shot_delay = initial(projectile_burst_delay)
	var/auto_delay = initial(projectile_delay)
	var/burst_pause = initial(projectile_delay)
	if(full_auto)
		new_mode = GUN_FIREMODE_AUTOMATIC
		if(is_burst_weapon())
			// One shot every (burst + pause) / shots: the same rounds per second as bursting.
			auto_delay = max(shot_delay, round((auto_delay + (shots - 1) * shot_delay) / max(shots, 1), 0.05 SECONDS))
	else if(!isnull(full_auto) && !is_burst_weapon())
		new_mode = GUN_FIREMODE_AUTOBURST
		shots = MECH_BURST_SHOTS
		shot_delay = initial(projectile_delay)
		burst_pause = initial(projectile_delay) * MECH_BURST_SHOTS
	if(fire_mode == new_mode && burst_amount == shots)
		return FALSE
	if(current_firer) // Mid-burst: stop first.
		reset_fire()
	fire_mode = new_mode
	burst_amount = shots
	projectile_burst_delay = shot_delay
	SEND_SIGNAL(src, COMSIG_GUN_FIRE_MODE_TOGGLE, new_mode)
	SEND_SIGNAL(src, COMSIG_GUN_AUTOFIREDELAY_MODIFIED, auto_delay)
	SEND_SIGNAL(src, COMSIG_GUN_BURST_SHOTS_TO_FIRE_MODIFIED, shots)
	SEND_SIGNAL(src, COMSIG_GUN_BURST_SHOT_DELAY_MODIFIED, shot_delay)
	SEND_SIGNAL(src, COMSIG_GUN_AUTO_BURST_SHOT_DELAY_MODIFIED, burst_pause)
	return TRUE

/*
 * Reloading. NTF's ballistic mech guns start reloading themselves the moment they run dry. On
 * modular exosuits that's left to the auto-reload setting (see auto_reload_weapons()), and to the
 * pilot's reload buttons and hotkeys.
 */
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/attempt_rearm(mob/living/user)
	if(istype(chassis, /obj/vehicle/sealed/mecha/modular))
		return FALSE
	return ..()

/*
 * Exosuits are solid to xenos. NTF lets a xeno on help intent swap places with any mech it bumps,
 * which let them walk straight through exosuits. Here that swap is skipped for modular exosuits:
 * the bump still counts (charges and the like still hit), the xeno just doesn't trade places.
 */
/mob/living/carbon/xenomorph/Bump(atom/A)
	if(!istype(A, /obj/vehicle/sealed/mecha/modular) || a_intent != INTENT_HELP)
		return ..()
	a_intent = INTENT_HARM
	. = ..()
	a_intent = INTENT_HELP

/obj/vehicle/sealed/mecha/modular/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(. && density && isxeno(mover) && !(mover in buckled_mobs))
		return FALSE

/*
 * NTF shows every mech's health and battery as bars beside it on the squad HUD. Modular exosuits
 * keep that to their own pilot HUD: the bars are left blank.
 */
/obj/vehicle/sealed/mecha/modular/hud_set_mecha_health()
	var/image/holder = hud_list[MACHINE_HEALTH_HUD]
	if(holder)
		holder.icon_state = null

/obj/vehicle/sealed/mecha/modular/hud_set_mecha_battery()
	var/image/holder = hud_list[MACHINE_AMMO_HUD]
	if(holder)
		holder.icon_state = null
