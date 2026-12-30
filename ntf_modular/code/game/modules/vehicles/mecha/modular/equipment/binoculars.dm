/**
 * Exosuit binoculars: a long view ahead for whoever switches them on. The view swings round as the
 * exosuit turns. Weapons and the sensors' vision modes work through them as usual; the exosuit can
 * turn on the spot but not walk while they're in use.
 */
/obj/item/mecha_parts/mecha_equipment/binoculars
	name = "exosuit binoculars"
	desc = "A stabilised optic for an exosuit's shoulder. Shows its pilot what's far ahead. Weapons and sensor vision work through it, but the exosuit has to stand still."
	icon = 'ntf_modular/icons/mecha/modular/eris_equipment.dmi'
	icon_state = "mech_binoculars"
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/eris_weapon_overlays.dmi'
	mech_overlay_state = "mech_binoculars"
	equipment_slot = MECHA_UTILITY
	range = MECHA_MELEE | MECHA_RANGED
	mech_flags = NONE
	max_integrity = 75
	modular_hardpoints = list(HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	/// Who's looking through them, or null while they're off.
	var/mob/living/viewer

/obj/item/mecha_parts/mecha_equipment/binoculars/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Needs a modular exosuit's hardpoints.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/binoculars/detach(atom/moveto)
	stop_zoom()
	return ..()

/obj/item/mecha_parts/mecha_equipment/binoculars/Destroy()
	stop_zoom()
	return ..()

/obj/item/mecha_parts/mecha_equipment/binoculars/update_component()
	if(is_component_broken())
		stop_zoom()
	return ..()

/obj/item/mecha_parts/mecha_equipment/binoculars/action(mob/source, atom/target, list/modifiers)
	if(!chassis)
		return FALSE
	hud_toggle(source)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/binoculars/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/binoculars/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/binoculars/get_hud_state_text()
	return viewer ? "ON" : "OFF"

/obj/item/mecha_parts/mecha_equipment/binoculars/hud_toggle(mob/user)
	if(viewer)
		stop_zoom()
	else if(!start_zoom(user))
		return
	playsound(chassis, 'sound/mecha/imag_enh.ogg', 40, TRUE)

/// Gives `user` the long view. Returns TRUE if they have it.
/obj/item/mecha_parts/mecha_equipment/binoculars/proc/start_zoom(mob/living/user)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(viewer || !istype(mech) || !(user in mech.occupants) || !mech.can_use_equipment(user, src))
		return FALSE
	if(mech.zoom_mode)
		to_chat(user, "[icon2html(mech, user)][span_warning("Your view is already zoomed in.")]")
		return FALSE
	var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars = mech.get_binoculars_in_use(user)
	binoculars?.stop_zoom()
	viewer = user
	RegisterSignal(user, COMSIG_MOB_LOGOUT, PROC_REF(stop_zoom))
	RegisterSignal(mech, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_chassis_turned))
	user.client?.view_size.set_view_radius_to(MECH_BINOCULARS_RADIUS)
	point_view(mech.dir)
	mech.update_hud()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/binoculars/proc/stop_zoom()
	SIGNAL_HANDLER
	if(!viewer)
		return
	UnregisterSignal(viewer, COMSIG_MOB_LOGOUT)
	if(chassis)
		UnregisterSignal(chassis, COMSIG_ATOM_DIR_CHANGE)
	if(viewer.client)
		viewer.client.view_size.reset_to_default()
		animate(viewer.client, pixel_x = 0, pixel_y = 0, time = MECH_BINOCULARS_SWING_TIME)
	viewer = null
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_hud()

// Sent before the exosuit's dir changes, so point the new way.
/obj/item/mecha_parts/mecha_equipment/binoculars/proc/on_chassis_turned(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	if(old_dir != new_dir)
		point_view(new_dir)

/// Swings the view out ahead of an exosuit facing `facing`.
/obj/item/mecha_parts/mecha_equipment/binoculars/proc/point_view(facing)
	if(!viewer?.client)
		return
	var/reach = MECH_BINOCULARS_OFFSET * world.icon_size
	animate(viewer.client, pixel_x = (facing & EAST) ? reach : ((facing & WEST) ? -reach : 0), pixel_y = (facing & NORTH) ? reach : ((facing & SOUTH) ? -reach : 0), time = MECH_BINOCULARS_SWING_TIME)

/// The binoculars in use, by `user` if given, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_binoculars_in_use(mob/user)
	for(var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars in flat_equipment)
		if(binoculars.viewer && (!user || binoculars.viewer == user))
			return binoculars
	return null

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars = get_binoculars_in_use(M)
	binoculars?.stop_zoom()
	return ..()

/// While binoculars are in use the exosuit only turns on the spot.
/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(!get_binoculars_in_use())
		return ..()
	if(!direction || construction_state || completely_disabled || !COOLDOWN_FINISHED(src, cooldown_vehicle_move) || !get_working_leg_sides() || check_legs_locked(user))
		return FALSE
	var/facing = ISDIAGONALDIR(direction) ? (direction & ~(NORTH|SOUTH)) : direction
	if(facing == dir)
		if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(user, "[icon2html(src, user)][span_warning("Unable to walk while the binoculars are in use.")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	if(step_energy_drain && !use_power(step_energy_drain))
		return FALSE
	setDir(facing)
	playsound(src, turnsound, 40, TRUE)
	COOLDOWN_START(src, cooldown_vehicle_move, turn_delay)
	return TRUE

// NTF's zoom module sets the same view: it takes over from the binoculars.
/datum/action/vehicle/sealed/mecha/mech_zoom/action_activate(trigger_flags)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && owner)
		var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars = mech.get_binoculars_in_use(owner)
		binoculars?.stop_zoom()
	return ..()
