/*
 * Power and the cockpit hatch.
 *
 * Hatch: the HATCH and LOCK buttons, or click the exosuit from inside (alt-click to lock). From
 * outside, click (or right-click) it with an empty hand to open or close it, if it's unlocked.
 *
 * Exosuits start powered off. The pilot powers up (a short delay); while on, every part drains
 * power each second. Powered-off exosuits can't move, punch or use equipment.
 *
 * The hatch must be open to climb in. The pilot can close and lock it; an open hatch leaves the
 * pilot exposed. People outside can open or close an unlocked hatch with right-click.
 */

/obj/vehicle/sealed/mecha/modular
	/// One of the MECH_POWER_* states.
	var/power = MECH_POWER_OFF
	/// Time to power up.
	var/power_up_time = 1.5 SECONDS
	var/hatch_closed = FALSE
	var/hatch_locked = FALSE

/// Total power the parts drain per second while on.
/obj/vehicle/sealed/mecha/modular/proc/get_passive_drain()
	. = 0
	for(var/obj/item/mech_part/part as anything in get_parts())
		. += part.power_use
	. *= MODULAR_MECH_IDLE_DRAIN_MULT

/obj/vehicle/sealed/mecha/modular/process(delta_time)
	. = ..()
	if(power == MECH_POWER_ON && (!is_complete() || !use_power(get_passive_drain() * delta_time)))
		power_down("Power failure!")
	update_hud()

/// Starts powering up. Returns TRUE if the exosuit ends up on.
/obj/vehicle/sealed/mecha/modular/proc/power_up(mob/user)
	if(power != MECH_POWER_OFF)
		return FALSE
	if(!is_complete())
		to_chat(user, "[icon2html(src, user)][span_warning("Missing parts. Unable to power up.")]")
		return FALSE
	if(!has_power_to_start())
		to_chat(user, "[icon2html(src, user)][span_warning("Not enough power to start up. Check the cell.")]")
		return FALSE
	power = MECH_POWER_TRANSITION
	update_hud()
	to_chat(occupants, "[icon2html(src, occupants)][span_notice("Powering up...")]")
	playsound(src, 'sound/machines/terminal_on.ogg', 50, TRUE)
	if(!do_after(user, power_up_time, NONE, src, BUSY_ICON_GENERIC) || power != MECH_POWER_TRANSITION || !has_power_to_start())
		if(power == MECH_POWER_TRANSITION)
			power = MECH_POWER_OFF
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Power-up aborted.")]")
		update_hud()
		return FALSE
	power = MECH_POWER_ON
	update_all_pilot_vision()
	if(!internal_damage)
		SEND_SOUND(occupants, sound('sound/mecha/nominal.ogg', volume = 50))
	to_chat(occupants, "[icon2html(src, occupants)][span_notice("All systems nominal.")]")
	log_message("Powered up by [key_name(user)].", LOG_MECHA)
	// Batons in armed hands light up again.
	for(var/obj/item/mecha_parts/mecha_equipment/stun_baton/baton in flat_equipment)
		if(armed_hands[baton.mounted_hardpoint])
			baton.set_active(TRUE)
	update_hud()
	for(var/mob/pilot as anything in occupants)
		schedule_auto_close(pilot)
		break
	return TRUE

/// TRUE if the cell can run the exosuit for a while: at least ten seconds of idle drain.
/// Stops a nearly flat cell from starting up only to cut out a moment later.
/obj/vehicle/sealed/mecha/modular/proc/has_power_to_start()
	var/charge = get_charge()
	return charge && charge >= max(get_passive_drain() * 10, 1)

/obj/vehicle/sealed/mecha/modular/proc/power_down(reason)
	if(power == MECH_POWER_OFF)
		return
	power = MECH_POWER_OFF
	for(var/obj/item/mecha_parts/mecha_equipment/spotlight/spotlight in flat_equipment)
		spotlight.set_lit(FALSE)
	// Ballistic shields fold away without power to hold the mechanism open.
	for(var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/shield in flat_equipment)
		shield.set_raised(FALSE)
	for(var/obj/item/mecha_parts/mecha_equipment/stun_baton/baton in flat_equipment)
		baton.set_active(FALSE)
	// The hardpoint clamps are held shut electrically: no power, no lock.
	if(hardpoints_locked)
		hardpoints_locked = FALSE
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Hardpoint clamps released.")]")
	update_all_pilot_vision()
	if(reason)
		to_chat(occupants, "[icon2html(src, occupants)][span_danger(reason)]")
	SEND_SOUND(occupants, sound('sound/machines/terminal_off.ogg', volume = 50))
	log_message("Powered down. [reason]", LOG_MECHA)
	update_hud()

/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(power != MECH_POWER_ON)
		if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, "[icon2html(src, occupants)][span_warning("Power is off.")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/can_use_hands(mob/living/user)
	if(power != MECH_POWER_ON)
		if(user && !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(user, "[icon2html(src, user)][span_warning("Power is off.")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	return ..()

/*
 * Hatch.
 */

/obj/vehicle/sealed/mecha/modular/is_hatch_closed()
	return hatch_closed

/// Opens or closes the hatch. Returns TRUE if it changed.
/obj/vehicle/sealed/mecha/modular/proc/set_hatch(closed, mob/user)
	if(hatch_closed == closed)
		return FALSE
	if(closed && body && !body.has_hatch)
		if(user)
			to_chat(user, span_warning("[src]'s [body.hatch_descriptor] is open to the air: there's no hatch to close."))
		return FALSE
	if(hatch_locked)
		if(user)
			to_chat(user, span_warning("[src]'s [body?.hatch_descriptor || "hatch"] is locked."))
		return FALSE
	hatch_closed = closed
	playsound(src, 'sound/machines/windowdoor.ogg', 50, TRUE)
	if(user)
		user.visible_message(span_notice("[user] [closed ? "closes" : "opens"] [src]'s [body?.hatch_descriptor || "hatch"]."), span_notice("You [closed ? "close" : "open"] [src]'s [body?.hatch_descriptor || "hatch"]."))
	update_appearance()
	update_all_pilot_vision()
	update_hud()
	return TRUE

/obj/vehicle/sealed/mecha/modular/proc/set_hatch_lock(locked, mob/user)
	if(locked && body && !body.has_hatch)
		if(user)
			to_chat(user, span_warning("[src] has no hatch to lock."))
		return FALSE
	if(locked && !hatch_closed)
		if(user)
			to_chat(user, span_warning("Close the [body?.hatch_descriptor || "hatch"] first."))
		return FALSE
	hatch_locked = locked
	playsound(src, locked ? 'sound/machines/boltsdown.ogg' : 'sound/machines/boltsup.ogg', 50, TRUE)
	if(user)
		balloon_alert(user, "hatch [locked ? "locked" : "unlocked"]")
	update_hud()
	return TRUE

// An empty hand outside opens or closes an unlocked hatch. On harm intent it's a punch as usual.
/obj/vehicle/sealed/mecha/modular/attack_hand(mob/living/user, list/modifiers)
	if(!(user in occupants) && user.a_intent != INTENT_HARM)
		set_hatch(!hatch_closed, user)
		return TRUE
	return ..()

/obj/vehicle/sealed/mecha/modular/attack_hand_alternate(mob/living/user)
	if(user in occupants)
		return ..()
	set_hatch(!hatch_closed, user)
	return TRUE

/obj/vehicle/sealed/mecha/modular/mob_try_enter(mob/entering_mob, mob/user, loc_override = FALSE)
	if(hatch_closed)
		to_chat(entering_mob, span_warning("[src]'s [body?.hatch_descriptor || "hatch"] is closed."))
		return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/get_enter_delay(mob/M)
	return body ? body.climb_time : ..()

// A locked hatch keeps the pilot in. Forced exits (destruction, death) ignore it.
/obj/vehicle/sealed/mecha/modular/resisted_against(mob/living/user)
	if(hatch_locked)
		to_chat(user, span_warning("The [body?.hatch_descriptor || "hatch"] is locked. Unlock it first."))
		return FALSE
	return ..()

// Pilots drag the exosuit onto a tile next to it to climb out there.
/obj/vehicle/sealed/mecha/modular/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	var/mob/living/pilot = usr
	var/turf/landing = get_turf(over)
	if(istype(pilot) && (pilot in occupants) && landing && landing != get_turf(src) && get_dist(src, landing) <= 1)
		INVOKE_ASYNC(src, PROC_REF(climb_out_to), pilot, landing)
		return
	return ..()

/// Gets out (the usual exit, with its delays and locks), then steps onto `landing` if there's room.
/obj/vehicle/sealed/mecha/modular/proc/climb_out_to(mob/living/pilot, turf/landing)
	resisted_against(pilot)
	if(pilot in occupants)
		return
	if(get_dist(pilot, landing) <= 1 && !is_blocked_turf(landing))
		pilot.forceMove(landing)

/obj/vehicle/sealed/mecha/modular/mob_exit(mob/M, silent, forced)
	// Getting out opens the hatch. Only a forced exit gets through a locked one.
	if(forced)
		hatch_locked = FALSE
	set_hatch(FALSE)
	return ..()

/*
 * Controls. Modular exosuits are run entirely from their own HUD (see modular_hud.dm), so none of
 * the base mech's action buttons are given out. Lights come from a mounted spotlight.
 */

/obj/vehicle/sealed/mecha/modular/generate_actions()
	return
