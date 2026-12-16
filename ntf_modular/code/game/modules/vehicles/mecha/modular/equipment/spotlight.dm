/obj/item/mecha_parts/mecha_equipment/spotlight
	name = "exosuit spotlight"
	desc = "A high-powered light for an exosuit's head or shoulder. Works as a floodlight all round, or as a spotlight thrown ahead."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_floodlight"
	mech_overlay_state = "mech_floodlight"
	equipment_slot = MECHA_UTILITY
	range = MECHA_MELEE | MECHA_RANGED
	modular_hardpoints = list(HARDPOINT_HEAD, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	var/lit = FALSE
	/// MECH_SPOTLIGHT_FLOOD or MECH_SPOTLIGHT_BEAM.
	var/mode = MECH_SPOTLIGHT_FLOOD
	/// The patch of light thrown ahead in spotlight mode.
	var/obj/effect/mech_spotlight_beam/beam

/obj/item/mecha_parts/mecha_equipment/spotlight/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Standard mechs have their own lights.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/spotlight/attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	. = ..()
	if(chassis)
		RegisterSignal(chassis, COMSIG_MOVABLE_MOVED, PROC_REF(on_chassis_moved))
		RegisterSignal(chassis, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_chassis_turned))

/obj/item/mecha_parts/mecha_equipment/spotlight/detach(atom/moveto)
	set_lit(FALSE)
	if(chassis)
		UnregisterSignal(chassis, list(COMSIG_MOVABLE_MOVED, COMSIG_ATOM_DIR_CHANGE))
	return ..()

/obj/item/mecha_parts/mecha_equipment/spotlight/Destroy()
	if(chassis)
		set_lit(FALSE)
	QDEL_NULL(beam)
	return ..()

/obj/item/mecha_parts/mecha_equipment/spotlight/examine(mob/user)
	. = ..()
	. += span_notice("It's set to [mode == MECH_SPOTLIGHT_BEAM ? "spotlight" : "floodlight"] mode.")

/obj/item/mecha_parts/mecha_equipment/spotlight/action(mob/source, atom/target, list/modifiers)
	if(!chassis)
		return FALSE
	hud_toggle(source)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/spotlight/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/spotlight/hud_toggle(mob/user)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!lit && (!istype(mech) || mech.power != MECH_POWER_ON || !mech.get_charge()))
		if(user)
			chassis.balloon_alert(user, "no power!")
		return
	set_lit(!lit)
	if(user)
		chassis.balloon_alert(user, "[mode == MECH_SPOTLIGHT_BEAM ? "spotlight" : "floodlight"] [lit ? "on" : "off"]")
	playsound(chassis, 'sound/mecha/brass_skewer.ogg', 40, TRUE)

/obj/item/mecha_parts/mecha_equipment/spotlight/has_hud_alt_control()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/spotlight/hud_alt_toggle(mob/user)
	set_mode(mode == MECH_SPOTLIGHT_BEAM ? MECH_SPOTLIGHT_FLOOD : MECH_SPOTLIGHT_BEAM, user)

/// Switches between floodlight and spotlight. Returns TRUE if it changed.
/obj/item/mecha_parts/mecha_equipment/spotlight/proc/set_mode(new_mode, mob/user)
	if(mode == new_mode)
		return FALSE
	mode = new_mode
	if(user && chassis)
		chassis.balloon_alert(user, "[mode == MECH_SPOTLIGHT_BEAM ? "spotlight" : "floodlight"] mode")
		playsound(chassis, 'sound/machines/click.ogg', 30, TRUE)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_spotlights()
	return TRUE

/// Switches the light.
/obj/item/mecha_parts/mecha_equipment/spotlight/proc/set_lit(new_lit)
	if(lit == new_lit)
		return
	lit = new_lit
	icon_state = lit ? "mech_floodlight-on" : "mech_floodlight"
	mech_overlay_state = icon_state
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.log_message("Spotlight [lit ? "on" : "off"].", LOG_MECHA)
		mech.update_spotlights()
	else
		update_beam()

/obj/item/mecha_parts/mecha_equipment/spotlight/proc/on_chassis_moved(datum/source)
	SIGNAL_HANDLER
	if(lit && mode == MECH_SPOTLIGHT_BEAM)
		update_beam()

// Sent before the exosuit's dir changes, so aim with the new one.
/obj/item/mecha_parts/mecha_equipment/spotlight/proc/on_chassis_turned(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	if(lit && mode == MECH_SPOTLIGHT_BEAM)
		update_beam(new_dir)

/// Puts the spotlight beam where it should be: lit ahead of the exosuit in spotlight mode, dark otherwise.
/obj/item/mecha_parts/mecha_equipment/spotlight/proc/update_beam(facing)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!lit || mode != MECH_SPOTLIGHT_BEAM || !istype(mech) || !isturf(mech.loc))
		if(beam)
			beam.set_light_on(FALSE)
			beam.moveToNullspace()
		return
	if(!beam)
		beam = new(null)
	facing = facing || mech.dir
	// As far ahead as the light reaches, stopping short of anything that blocks it.
	var/turf/spot = get_turf(mech)
	for(var/i in 1 to MECH_SPOTLIGHT_BEAM_REACH)
		var/turf/next = get_step(spot, facing)
		if(!next || next.opacity)
			break
		var/blocked = FALSE
		for(var/atom/movable/thing as anything in next)
			if(thing.opacity)
				blocked = TRUE
				break
		if(blocked)
			break
		spot = next
	beam.forceMove(spot)
	var/strength = mech.spotlight_brightness / 100
	beam.set_light_color(mech.get_spotlight_color())
	beam.set_light_power(strength * MECH_SPOTLIGHT_BEAM_POWER)
	beam.set_light_range(clamp(round(MECH_SPOTLIGHT_BEAM_RANGE * sqrt(strength)), 2, 8))
	beam.set_light_on(TRUE)

// Wired straight into the exosuit's power: no charge bar of its own, just on or off.
/obj/item/mecha_parts/mecha_equipment/spotlight/get_hud_status_value()
	return null

/obj/item/mecha_parts/mecha_equipment/spotlight/get_hud_state_text()
	if(!lit)
		return "OFF"
	return mode == MECH_SPOTLIGHT_BEAM ? "SPOT" : "FLOOD"

/// The patch of light a spotlight throws ahead of its exosuit.
/obj/effect/mech_spotlight_beam
	name = "spotlight"
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	light_system = MOVABLE_LIGHT
	light_on = FALSE
	light_range = 5
	light_power = 2

/**
 * Lights the exosuit from its spotlights: the exosuit's own light for any lit in floodlight mode,
 * a beam each for those in spotlight mode. Any lit spotlight counts as the lights being on (for
 * the power they draw).
 */
/obj/vehicle/sealed/mecha/modular/proc/update_spotlights()
	var/any_lit = FALSE
	var/flood = FALSE
	for(var/obj/item/mecha_parts/mecha_equipment/spotlight/light in flat_equipment)
		if(light.lit)
			any_lit = TRUE
			if(light.mode == MECH_SPOTLIGHT_FLOOD)
				flood = TRUE
		light.update_beam()
	if(any_lit)
		mecha_flags |= LIGHTS_ON
	else
		mecha_flags &= ~LIGHTS_ON
	set_light_on(flood)
	update_appearance()
	update_hud()
