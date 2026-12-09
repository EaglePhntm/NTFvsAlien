/**
 * # Exosuit spotlight
 *
 * Modular exosuits have no built-in lights. This mounts a floodlight on the head or a shoulder.
 * Switched on and off with one click on its hardpoint button. Runs off the exosuit's power, and
 * goes dark when the exosuit powers down.
 */
/obj/item/mecha_parts/mecha_equipment/spotlight
	name = "exosuit spotlight"
	desc = "A high-powered floodlight for an exosuit's head or shoulder."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_floodlight"
	mech_overlay_state = "mech_floodlight"
	equipment_slot = MECHA_UTILITY
	range = MECHA_MELEE | MECHA_RANGED
	modular_hardpoints = list(HARDPOINT_HEAD, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	var/lit = FALSE

/obj/item/mecha_parts/mecha_equipment/spotlight/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Standard mechs have their own lights.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/spotlight/detach(atom/moveto)
	set_lit(FALSE)
	return ..()

/obj/item/mecha_parts/mecha_equipment/spotlight/Destroy()
	if(chassis)
		set_lit(FALSE)
	return ..()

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
		chassis.balloon_alert(user, "spotlight [lit ? "on" : "off"]")
	playsound(chassis, 'sound/mecha/brass_skewer.ogg', 40, TRUE)

/// Switches the light. The exosuit's own light (and its power drain) does the lighting.
/obj/item/mecha_parts/mecha_equipment/spotlight/proc/set_lit(new_lit)
	if(lit == new_lit)
		return
	lit = new_lit
	icon_state = lit ? "mech_floodlight-on" : "mech_floodlight"
	mech_overlay_state = icon_state
	if(chassis)
		if(lit)
			chassis.mecha_flags |= LIGHTS_ON
		else
			// Another lit spotlight keeps the exosuit lit.
			var/still_lit = FALSE
			for(var/obj/item/mecha_parts/mecha_equipment/spotlight/other in chassis.flat_equipment)
				if(other != src && other.lit)
					still_lit = TRUE
			if(!still_lit)
				chassis.mecha_flags &= ~LIGHTS_ON
		chassis.set_light_on(chassis.mecha_flags & LIGHTS_ON)
		chassis.log_message("Spotlight [lit ? "on" : "off"].", LOG_MECHA)
		chassis.update_appearance()
		var/obj/vehicle/sealed/mecha/modular/mech = chassis
		if(istype(mech))
			mech.update_hud()

// Wired straight into the exosuit's power: no charge bar of its own, just on or off.
/obj/item/mecha_parts/mecha_equipment/spotlight/get_hud_status_value()
	return null

/obj/item/mecha_parts/mecha_equipment/spotlight/get_hud_state_text()
	return lit ? "ON" : "OFF"
