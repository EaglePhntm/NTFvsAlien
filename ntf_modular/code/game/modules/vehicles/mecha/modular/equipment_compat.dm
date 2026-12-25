/*
 * Modular exosuit settings for NTF's existing mech equipment: which software each needs, which
 * hardpoints it fits, which Bay overlay it draws with, and what can't go on at all.
 */

/// TRUE if this can be mounted on a modular exosuit.
/obj/item/mecha_parts/mecha_equipment/proc/is_modular_compatible()
	if(!modular_compatible)
		return FALSE
	// Equipment made only for greyscale mechs works their limbs directly. Their weapons are fine.
	if(!istype(src, /obj/item/mecha_parts/mecha_equipment/weapon) && (mech_flags & EXOSUIT_MODULE_GREYSCALE) && !(mech_flags & ~(EXOSUIT_MODULE_GREYSCALE|EXOSUIT_MODULE_VENDABLE)))
		return FALSE
	return TRUE

// Software classes.
/obj/item/mecha_parts/mecha_equipment/weapon
	required_software = MECH_SOFTWARE_WEAPONS
	mech_overlay_state = "mech_energy"

/obj/item/mecha_parts/mecha_equipment/drill
	required_software = MECH_SOFTWARE_UTILITY
	mech_overlay_state = "mech_drill"

/obj/item/mecha_parts/mecha_equipment/drill/diamonddrill
	mech_overlay_state = "mech_diamond_drill"

/// 0-1 value for the modular exosuit HUD's status bar, or null for no bar. Integrity by default.
/obj/item/mecha_parts/mecha_equipment/proc/get_hud_status_value()
	return max_integrity ? obj_integrity / max_integrity : null

/// Short state for the HUD label ("ON", "OFF"...), or null.
/obj/item/mecha_parts/mecha_equipment/proc/get_hud_state_text()
	return null

/// TRUE if clicking this equipment's selected hardpoint button on the modular HUD switches it on or off.
/obj/item/mecha_parts/mecha_equipment/proc/can_hud_toggle()
	return FALSE

/// TRUE for plain on/off equipment with nothing to set (spotlights, generators): clicking its HUD
/// button switches it straight away, without selecting the hardpoint first.
/obj/item/mecha_parts/mecha_equipment/proc/hud_instant_toggle()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/generator/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/repair_droid/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/spotlight/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/shield_generator/hud_instant_toggle()
	return TRUE

/// TRUE if hud_toggle() works even when the equipment itself can't be used (broken, no power...).
/obj/item/mecha_parts/mecha_equipment/proc/hud_always_works()
	return FALSE

/// Name shown on its hardpoint button.
/obj/item/mecha_parts/mecha_equipment/proc/get_hud_name()
	return name

/// Switches the equipment on or off from the modular HUD.
/obj/item/mecha_parts/mecha_equipment/proc/hud_toggle(mob/user)
	return

/// TRUE if right-clicking this equipment's hardpoint button does something of its own (hud_alt_toggle()).
/obj/item/mecha_parts/mecha_equipment/proc/has_hud_alt_control()
	return FALSE

/// The right-click control on the modular HUD's hardpoint button (spotlight mode, for one).
/obj/item/mecha_parts/mecha_equipment/proc/hud_alt_toggle(mob/user)
	return

/// Name of what hud_toggle() does, for menus.
/obj/item/mecha_parts/mecha_equipment/proc/get_hud_control_label()
	return "toggle"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/get_hud_control_label()
	return "reload"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/get_hud_status_value()
	var/full = initial(projectiles)
	return full ? projectiles / full : 0

// Overlays.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic
	mech_overlay_state = "mech_ballistic"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/lmg
	mech_overlay_state = "mech_ballistic2"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/minigun
	mech_overlay_state = "mech_ballistic2"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/greyscale_lmg
	mech_overlay_state = "mech_ballistic2"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit_lmg
	mech_overlay_state = "mech_ballistic2"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit_minigun
	mech_overlay_state = "mech_ballistic2"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/launcher
	mech_overlay_state = "mech_launcher"
	mech_overlay_fallback = "mech_ballistic"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit_gl
	mech_overlay_state = "mech_launcher"
	mech_overlay_fallback = "mech_ballistic"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/rpg
	mech_overlay_state = "mech_launcher"
	mech_overlay_fallback = "mech_ballistic"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/missile_rack
	mech_overlay_state = "mech_missile_pod"
	mech_overlay_fallback = "mech_launcher"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/flamethrower
	mech_overlay_state = "mech_flamer"

/obj/item/mecha_parts/mecha_equipment/weapon/energy/laser_rifle
	mech_overlay_state = "mech_lasercarbine"

/obj/item/mecha_parts/mecha_equipment/weapon/energy/exosuit/laser_rifle
	mech_overlay_state = "mech_lasercarbine"

/obj/item/mecha_parts/mecha_equipment/laser_sword
	required_software = MECH_SOFTWARE_WEAPONS
	mech_overlay_state = "mech_blade"
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)

/obj/item/mecha_parts/mecha_equipment/extinguisher
	mech_overlay_state = "mech_exting"

/obj/item/mecha_parts/mecha_equipment/generator
	mech_overlay_state = "mech_power"

// Can't go on modular exosuits.
/obj/item/mecha_parts/mecha_equipment/hydraulic_clamp
	// Loads into a Ripley's cargo hold. Modular exosuits get their own clamp.
	modular_compatible = FALSE

/obj/item/mecha_parts/mecha_equipment/passenger_compartment
	// Needs a mech built to carry passengers.
	modular_compatible = FALSE

/*
 * HUD controls for NTF equipment. On other mechs these settings live in the tgui panel, which
 * modular exosuits don't have. Click the selected hardpoint's HUD button to use them.
 */

// On/off equipment: generator, repair droid.
/obj/item/mecha_parts/mecha_equipment/generator/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/generator/hud_toggle(mob/user)
	activated = !activated
	if(activated)
		to_chat(user, "[icon2html(src, user)][span_notice("Power generation enabled.")]")
		START_PROCESSING(SSobj, src)
		log_message("Activated.", LOG_MECHA)
	else
		to_chat(user, "[icon2html(src, user)][span_notice("Power generation disabled.")]")
		STOP_PROCESSING(SSobj, src)
		log_message("Deactivated.", LOG_MECHA)

/obj/item/mecha_parts/mecha_equipment/generator/get_hud_state_text()
	return activated ? "ON" : "OFF"

/obj/item/mecha_parts/mecha_equipment/repair_droid/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/repair_droid/hud_toggle(mob/user)
	activated = !activated
	chassis.cut_overlay(droid_overlay)
	if(activated)
		START_PROCESSING(SSobj, src)
		droid_overlay = image(icon, icon_state = "repair_droid_a")
		log_message("Activated.", LOG_MECHA)
	else
		STOP_PROCESSING(SSobj, src)
		droid_overlay = image(icon, icon_state = "repair_droid")
		log_message("Deactivated.", LOG_MECHA)
	chassis.add_overlay(droid_overlay)
	chassis.balloon_alert(user, "repair droid [activated ? "on" : "off"]")

/obj/item/mecha_parts/mecha_equipment/repair_droid/get_hud_state_text()
	return activated ? "ON" : "OFF"

/**
 * On a modular exosuit the droid slowly mends everything: the chassis's frame and, at the same
 * rate, whichever part is most damaged (wrecked ones included). It switches itself off once
 * there's nothing left to fix, or when the cell can't pay for it.
 */
/obj/item/mecha_parts/mecha_equipment/repair_droid/process(delta_time)
	var/obj/vehicle/sealed/mecha/modular/exosuit = chassis
	if(!istype(exosuit))
		return ..()
	var/amount = health_boost * delta_time
	var/repaired = FALSE
	if(exosuit.obj_integrity < exosuit.max_integrity)
		exosuit.repair_damage(amount)
		repaired = TRUE
	var/obj/item/mech_part/worst
	for(var/obj/item/mech_part/part as anything in exosuit.get_parts())
		if(part.get_total_damage() > 0 && (!worst || part.get_total_damage() > worst.get_total_damage()))
			worst = part
	if(worst)
		worst.repair_part_damage(amount)
		repaired = TRUE
	if(repaired && exosuit.use_power(energy_drain))
		exosuit.hud_set_mecha_health()
		return
	// Nothing left to fix, or no power.
	switch_off()
	exosuit.update_hud()
	return PROCESS_KILL

/obj/item/mecha_parts/mecha_equipment/repair_droid/proc/switch_off()
	activated = FALSE
	chassis.cut_overlay(droid_overlay)
	droid_overlay = image(icon, icon_state = "repair_droid")
	chassis.add_overlay(droid_overlay)

// Ballistic weapons reload from their ammo cache.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/hud_toggle(mob/user)
	if(projectiles >= initial(projectiles))
		chassis?.balloon_alert(user, "already loaded")
		return
	if(!rearm())
		chassis?.balloon_alert(user, "no spare ammo!")
		return
	chassis?.balloon_alert(user, "reloaded")
	playsound(chassis, 'sound/weapons/guns/interact/rifle_reload.ogg', 50, TRUE)

// Extinguisher refills from a water tank in front of the exosuit (spraying is a normal click).
/obj/item/mecha_parts/mecha_equipment/extinguisher/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/extinguisher/hud_toggle(mob/user)
	attempt_refill(user)

/obj/item/mecha_parts/mecha_equipment/extinguisher/get_hud_control_label()
	return "refill"

/obj/item/mecha_parts/mecha_equipment/extinguisher/get_hud_status_value()
	return reagents?.maximum_volume ? reagents.total_volume / reagents.maximum_volume : 0

// Sleeper: the control menu (inject, CPR, cryostasis, status, eject). See equipment/sleeper.dm.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/hud_toggle(mob/user)
	open_control_menu(user)

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/get_hud_control_label()
	return "controls"

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/get_hud_state_text()
	if(patient && cryostasis)
		return "CRYO"
	return patient ? "IN USE" : "EMPTY"

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/get_hud_status_value()
	if(!patient)
		return 0
	return clamp(patient.health / patient.maxHealth, 0, 1)
