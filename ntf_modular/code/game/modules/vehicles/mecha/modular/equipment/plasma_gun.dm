/**
 * # Mounted plasma gun
 *
 * Three modes, picked with its hardpoint button:
 * - Rapid: light bolts for as long as the trigger is held.
 * - Blast: one bursting shot per press.
 * - Wind-up: holding the trigger gathers plasma at the muzzle, and letting go fires it. The longer
 *   it's held the bigger the blast and the faster it drains the cell. Held past
 *   MECH_PLASMA_SAFE_TIME, containment starts to fail and the gun may blow up on its mount.
 *
 * If a wind-up is cut short (the power runs out, the gun breaks, the pilot passes out or climbs out)
 * the plasma bleeds off without a shot.
 */

/// How often a wind-up grows.
#define MECH_PLASMA_TICK (0.2 SECONDS)
/// Held this long, it's as big as it gets.
#define MECH_PLASMA_FULL_TIME (8 SECONDS)
/// Held longer than this, it can blow up.
#define MECH_PLASMA_SAFE_TIME (6 SECONDS)
/// Chance of that each tick, per second past the safe time.
#define MECH_PLASMA_RUPTURE_CHANCE 4
/// Power each tick of a wind-up takes, and how much more it takes for each second held.
#define MECH_PLASMA_TICK_POWER 12
#define MECH_PLASMA_TICK_POWER_RISE 8

/datum/ammo/energy/plasma/exosuit_rapid
	name = "plasma bolt"
	damage = 20
	penetration = 15
	sundering = 0.75
	accurate_range = 6
	max_range = 12

/**
 * A wound-up shot. These come in sizes, each a type of its own as the blast is part of the ammo.
 * The damage of the bolt itself grows smoothly (see apply_weapon_modifiers()).
 */
/datum/ammo/energy/plasma/blast/windup
	name = "plasma globe"
	hud_state = "plasma_sphere"
	icon_state = "plasma_ball_small"
	damage = 30
	penetration = 20
	max_range = 14
	/// Seconds held to get this size.
	var/seconds_held = 0
	var/heavy_range = 0
	var/light_range = 0
	var/weak_range = 2

/datum/ammo/energy/plasma/blast/windup/drop_nade(turf/target_turf, atom/movable/projectile/proj)
	explosion(target_turf, heavy_impact_range = heavy_range, light_impact_range = light_range, weak_impact_range = weak_range, throw_range = 0, color = COLOR_DISABLER_BLUE, explosion_cause = src, blame_mob = proj.firer)

/datum/ammo/energy/plasma/blast/windup/medium
	seconds_held = 1.5
	light_range = 1
	weak_range = 3

/datum/ammo/energy/plasma/blast/windup/large
	icon_state = "plasma_ball_big"
	seconds_held = 3.5
	sundering = 6
	light_range = 3
	weak_range = 4

/datum/ammo/energy/plasma/blast/windup/huge
	icon_state = "plasma_ball_big"
	seconds_held = 5.5
	sundering = 10
	heavy_range = 1
	light_range = 4
	weak_range = 6

/datum/ammo/energy/plasma/blast/windup/full
	icon_state = "plasma_ball_big"
	seconds_held = 8
	sundering = 15
	heavy_range = 2
	light_range = 5
	weak_range = 7

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun
	name = "mounted plasma gun"
	desc = "A plasma accelerator with its magnetic bottle left adjustable. Fires quick bolts or bursting shots, or gathers as much plasma as its bottle will hold before letting go. The warning label covers the entire underside."
	icon_state = "mech_pulse"
	mech_overlay_state = "mech_energy"
	fire_mode = GUN_FIREMODE_AUTOMATIC
	fire_sound = 'sound/weapons/guns/fire/plasma_fire_fast.ogg'
	muzzle_flash_color = COLOR_DISABLER_BLUE
	projectile_delay = 0.25 SECONDS
	max_integrity = 100
	variance = 4
	ammotype = /datum/ammo/energy/plasma/exosuit_rapid
	energy_drain = POWER_USAGE_MED
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// MECH_PLASMA_RAPID, MECH_PLASMA_BLAST or MECH_PLASMA_WINDUP.
	var/plasma_mode = MECH_PLASMA_RAPID
	/// How long the current wind-up has been held, or 0.
	var/held_time = 0
	/// The held time of the shot being fired.
	var/shot_held_time = 0
	/// Winding up.
	var/winding_up = FALSE
	/// Whoever's holding the trigger of a wind-up.
	var/mob/living/winder
	var/windup_timer
	/// The ball of plasma growing at the muzzle.
	var/obj/effect/overlay/plasma_globe/globe

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/Initialize(mapload)
	. = ..()
	globe = new

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/Destroy()
	stop_windup()
	QDEL_NULL(globe)
	return ..()

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/examine(mob/user)
	. = ..()
	. += span_notice("It's in [plasma_mode] mode.")

/// The plasma ball held at the muzzle.
/obj/effect/overlay/plasma_globe
	icon = 'icons/obj/items/projectiles.dmi'
	icon_state = "plasma_ball_big"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	appearance_flags = KEEP_APART|RESET_COLOR|RESET_TRANSFORM|PIXEL_SCALE
	blend_mode = BLEND_ADD
	vis_flags = VIS_INHERIT_PLANE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/set_plasma_mode(new_mode, mob/user)
	if(new_mode == plasma_mode)
		return FALSE
	stop_windup()
	if(current_firer)
		reset_fire()
	plasma_mode = new_mode
	switch(plasma_mode)
		if(MECH_PLASMA_RAPID)
			fire_mode = GUN_FIREMODE_AUTOMATIC
			ammotype = /datum/ammo/energy/plasma/exosuit_rapid
			fire_sound = initial(fire_sound)
			energy_drain = POWER_USAGE_MED
			equip_cooldown = projectile_delay
			variance = initial(variance)
		if(MECH_PLASMA_BLAST)
			fire_mode = GUN_FIREMODE_SEMIAUTO
			ammotype = /datum/ammo/energy/plasma/blast/melting
			fire_sound = 'sound/weapons/guns/fire/plasma_fire_blast.ogg'
			energy_drain = POWER_USAGE_HIGH * 6
			equip_cooldown = 1.5 SECONDS
			variance = 0
		if(MECH_PLASMA_WINDUP)
			fire_mode = GUN_FIREMODE_SEMIAUTO
			ammotype = /datum/ammo/energy/plasma/blast/windup
			fire_sound = 'sound/weapons/guns/fire/plasma_fire_heavy.ogg'
			energy_drain = MECH_PLASMA_TICK_POWER
			equip_cooldown = 1.5 SECONDS
			variance = 0
	SEND_SIGNAL(src, COMSIG_GUN_FIRE_MODE_TOGGLE, fire_mode)
	playsound(chassis || src, 'sound/mecha/mechanical_toggle.ogg', 40, TRUE)
	if(user)
		chassis?.balloon_alert(user, "plasma: [plasma_mode]")
	update_mech_hud()
	return TRUE

// The exosuit's burst setting would put it back into automatic fire.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/set_full_auto(full_auto)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/update_mech_hud()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && !QDELING(mech))
		mech.update_hud()

/*
 * Winding up.
 */

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/action(mob/source, atom/target, list/modifiers)
	if(plasma_mode != MECH_PLASMA_WINDUP)
		return ..()
	if(winding_up)
		return FALSE
	current_firer = source
	if(!action_checks(target))
		current_firer = null
		return FALSE
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!istype(mech))
		return FALSE
	winding_up = TRUE
	winder = source
	held_time = 0
	LAZYSET(mech.held_triggers, src, source)
	note_cursor(target, source)
	set_target(get_turf(target))
	place_globe()
	chassis.vis_contents |= globe
	RegisterSignal(chassis, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_chassis_turned))
	playsound(chassis, 'sound/weapons/guns/fire/laser_charge_up.ogg', 40, TRUE)
	chassis.visible_message(span_danger("Plasma gathers at the muzzle of [chassis]'s [name]!"))
	windup_timer = addtimer(CALLBACK(src, PROC_REF(grow_windup)), MECH_PLASMA_TICK, TIMER_STOPPABLE|TIMER_LOOP)
	return TRUE

/// Another tick held: draws power, swells, and maybe fails.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/grow_windup()
	if(!winding_up)
		return
	if(!can_keep_winding())
		fizzle()
		return
	var/seconds = held_time / (1 SECONDS)
	if(!chassis.use_power(MECH_PLASMA_TICK_POWER + MECH_PLASMA_TICK_POWER_RISE * seconds))
		to_chat(winder, "[icon2html(src, winder)][span_warning("Not enough power to hold the plasma.")]")
		fizzle()
		return
	var/was_safe = held_time <= MECH_PLASMA_SAFE_TIME
	held_time += MECH_PLASMA_TICK
	animate(globe, transform = matrix() * (0.3 + 1.7 * min(held_time / MECH_PLASMA_FULL_TIME, 1)), time = MECH_PLASMA_TICK)
	set_light_range(min(1 + held_time / (1 SECONDS), 6))
	set_light_color(COLOR_DISABLER_BLUE)
	set_light_on(TRUE)
	update_mech_hud()
	if(held_time <= MECH_PLASMA_SAFE_TIME)
		return
	if(was_safe)
		to_chat(winder, "[icon2html(src, winder)][span_userdanger("WARNING: Plasma containment failing!")]")
		playsound(chassis, 'sound/mecha/internaldmgalarm.ogg', 60)
		globe.color = "#ff9a80"
	if(prob(MECH_PLASMA_RUPTURE_CHANCE * (held_time - MECH_PLASMA_SAFE_TIME) / (1 SECONDS)))
		rupture()

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/can_keep_winding()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!istype(mech) || QDELETED(winder) || !(winder in mech.occupants) || winder.incapacitated(TRUE))
		return FALSE
	if(mech.weapons_safety || mech.construction_state || mech.equipment_disabled || mech.is_currently_ejecting || mech.power != MECH_POWER_ON)
		return FALSE
	return !is_component_broken() && mech.can_use_equipment(null, src)

/// The trigger's been let go.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/release_windup()
	if(!winding_up)
		return
	var/mob/living/firer = winder
	var/list/offset = cursor_offset
	shot_held_time = held_time
	var/usable = can_keep_winding()
	stop_windup()
	if(!usable)
		reset_fire()
		return
	ammotype = get_windup_ammo(shot_held_time)
	current_firer = firer
	cursor_offset = offset
	var/turf/aim = get_cursor_turf(firer)
	if(aim)
		set_target(aim)
	// The arm can't reach round behind: it goes off straight ahead instead.
	if(!current_target || !in_fire_cone(current_target))
		set_target(get_ranged_target_turf(chassis, chassis.dir, 7))
	// It's been paid for already.
	energy_drain = 0
	fire()
	energy_drain = MECH_PLASMA_TICK_POWER
	shot_held_time = 0
	reset_fire()

/// The biggest wind-up ammo `time` held earns.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/get_windup_ammo(time)
	. = /datum/ammo/energy/plasma/blast/windup
	for(var/datum/ammo/energy/plasma/blast/windup/size as anything in list(/datum/ammo/energy/plasma/blast/windup/medium, /datum/ammo/energy/plasma/blast/windup/large, /datum/ammo/energy/plasma/blast/windup/huge, /datum/ammo/energy/plasma/blast/windup/full))
		if(time >= initial(size.seconds_held) * (1 SECONDS))
			. = size

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/apply_weapon_modifiers(atom/movable/projectile/projectile_to_fire, mob/firer)
	. = ..()
	if(shot_held_time)
		projectile_to_fire.damage *= 1 + 0.6 * min(shot_held_time, MECH_PLASMA_FULL_TIME) / (1 SECONDS)

/// Clears a wind-up away, shot or no shot.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/stop_windup()
	if(!winding_up)
		return
	winding_up = FALSE
	held_time = 0
	winder = null
	deltimer(windup_timer)
	windup_timer = null
	set_light_on(FALSE)
	if(chassis)
		UnregisterSignal(chassis, COMSIG_ATOM_DIR_CHANGE)
		chassis.vis_contents -= globe
		var/obj/vehicle/sealed/mecha/modular/mech = chassis
		LAZYREMOVE(mech.held_triggers, src)
	if(globe)
		animate(globe)
		globe.color = null
		globe.transform = matrix() * 0.3
	update_mech_hud()

/// The plasma bleeds off without a shot.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/fizzle()
	if(!winding_up)
		return
	stop_windup()
	if(!chassis)
		return
	playsound(chassis, 'sound/effects/sparks4.ogg', 50, TRUE)
	chassis.visible_message(span_warning("The plasma at [chassis]'s [name] sputters out."))
	reset_fire()

/// Containment fails: the gun goes up on its mount, taking a good part of the arm holding it along.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/rupture()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	var/mob/living/holder = winder
	var/power = min(held_time / MECH_PLASMA_FULL_TIME, 1)
	var/obj/item/mech_part/mount = mech.get_part_for_hardpoint(mounted_hardpoint)
	stop_windup()
	reset_fire()
	mech.visible_message(span_userdanger("[mech]'s [name] ruptures in a ball of blue fire!"))
	log_combat(holder, mech, "blew up", src, "by overcharging it")
	var/turf/here = get_turf(mech)
	qdel(src)
	if(mount)
		mech.hit_limb(mount, round(mount.max_damage * (0.35 + 0.35 * power)), BURN)
	explosion(here, light_impact_range = 1 + round(2 * power), weak_impact_range = 4, color = COLOR_DISABLER_BLUE, explosion_cause = mech, blame_mob = holder)

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/reset_fire()
	if(winding_up)
		// Whatever stopped the shooting (a power cut, the gun coming off) stops a wind-up too.
		stop_windup()
	return ..()

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/update_component()
	if(is_component_broken())
		fizzle()
	return ..()

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/on_chassis_turned(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	place_globe(new_dir)

/// Puts the globe at the muzzle for the way the exosuit faces.
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/proc/place_globe(facing = chassis.dir)
	var/right_hand = mounted_hardpoint == HARDPOINT_RIGHT_HAND
	// 8 is the exosuit's own icon offset (it's 48 wide, centred on its tile).
	globe.pixel_w = 8
	globe.pixel_z = 12
	globe.layer = facing == NORTH ? BELOW_MOB_LAYER : ABOVE_ALL_MOB_LAYER + 0.02
	switch(facing)
		if(NORTH)
			globe.pixel_w += right_hand ? 14 : -14
			globe.pixel_z += 6
		if(SOUTH)
			globe.pixel_w += right_hand ? -14 : 14
			globe.pixel_z -= 8
		if(EAST)
			globe.pixel_w += 18
		if(WEST)
			globe.pixel_w -= 18
	if(!winding_up || !held_time)
		globe.transform = matrix() * 0.3

// Letting go of the button fires a wind-up.
/obj/vehicle/sealed/mecha/modular/on_pilot_mouse_up(mob/source, atom/object, turf/location, control, params)
	. = ..()
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/gun in flat_equipment)
		if(gun.winder == source && !(gun in held_triggers))
			INVOKE_ASYNC(gun, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun, release_windup))

/*
 * HUD.
 */

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/get_hud_state_text()
	switch(plasma_mode)
		if(MECH_PLASMA_RAPID)
			return "RAPID"
		if(MECH_PLASMA_BLAST)
			return "BLAST"
	return winding_up ? "[round(100 * min(held_time / MECH_PLASMA_FULL_TIME, 1))]%" : "WINDUP"

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/get_hud_status_value()
	return winding_up ? min(held_time / MECH_PLASMA_FULL_TIME, 1) : ..()

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/get_hud_control_label()
	return "mode"

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun/hud_toggle(mob/user)
	var/picked = modular_mech_pick(user, chassis, list("rapid" = MECH_PLASMA_RAPID, "blast" = MECH_PLASMA_BLAST, "wind-up" = MECH_PLASMA_WINDUP))
	if(picked && chassis && (user in chassis.occupants))
		set_plasma_mode(picked, user)

#undef MECH_PLASMA_TICK
#undef MECH_PLASMA_FULL_TIME
#undef MECH_PLASMA_SAFE_TIME
#undef MECH_PLASMA_RUPTURE_CHANCE
#undef MECH_PLASMA_TICK_POWER
#undef MECH_PLASMA_TICK_POWER_RISE
