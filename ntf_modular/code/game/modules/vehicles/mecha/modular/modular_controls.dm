/*
 * Power and the cockpit hatch.
 *
 * Hatch: the HATCH and LOCK buttons, or left-click the exosuit from inside to open or close it, right-click (or alt-click) to lock or unlock it. From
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
	/// The hatch was forced by a xeno and can't be shut yet.
	COOLDOWN_DECLARE(hatch_jam)

/*
 * Where power goes. Each part's power_use is cell charge, like equipment's energy_drain:
 * - chassis: per second while the exosuit is on (get_passive_drain()).
 * - sensors: per second while their vision modes work (sensors_working()).
 * - arms: per punch or click with what the arm holds (use_arm_power()).
 * - legs: per step, each leg (update_part_values() in _modular.dm sets step_energy_drain).
 * Equipment pays its own energy_drain on top.
 */

/// Power drained per second while on: the chassis, plus the sensors while their vision modes work.
/obj/vehicle/sealed/mecha/modular/proc/get_passive_drain()
	. = body?.power_use || 0
	if(sensors_working())
		. += head.power_use

/// Power `hand`'s arm takes for one use. 0 for other hardpoints.
/obj/vehicle/sealed/mecha/modular/proc/get_arm_use_cost(hand)
	var/obj/item/mech_part/arms/arm = get_arm_for_hand(hand)
	return arm?.power_use || 0

/// Pays for one use of `hand`'s arm. Returns FALSE, and takes nothing, if the cell can't cover it.
/obj/vehicle/sealed/mecha/modular/proc/use_arm_power(hand)
	var/cost = get_arm_use_cost(hand)
	return !cost || use_power(cost)

/obj/vehicle/sealed/mecha/modular/process(delta_time)
	. = ..()
	check_wiring(delta_time)
	if(power == MECH_POWER_ON && (!is_complete() || !use_power(get_passive_drain() * delta_time)))
		power_down("Power failure!")
	update_hud()

/// Starts powering up. Returns TRUE if the exosuit ends up on.
/obj/vehicle/sealed/mecha/modular/proc/power_up(mob/user)
	if(power != MECH_POWER_OFF)
		return FALSE
	if(!is_complete())
		to_chat(user, "[icon2html(src, user)][span_warning("ERROR: Chassis I/O not found")]")
		return FALSE
	if(!is_wired())
		to_chat(user, "[icon2html(src, user)][span_warning("ERROR: No power. Wiring harness [body.harness ? "broken" : "missing"]")]")
		return FALSE
	if(!has_power_to_start())
		to_chat(user, "[icon2html(src, user)][span_warning("ERROR: Insufficient voltage, charge or replace power pack")]")
		return FALSE
	power = MECH_POWER_TRANSITION
	update_hud()
	playsound(src, 'sound/machines/terminal_on.ogg', 50, TRUE)
	if(!do_after(user, power_up_time, NONE, src, BUSY_ICON_GENERIC) || power != MECH_POWER_TRANSITION || !has_power_to_start())
		if(power == MECH_POWER_TRANSITION)
			power = MECH_POWER_OFF
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("ERROR: Unknown error")]")
		update_hud()
		return FALSE
	switch_on()
	if(!internal_damage)
		SEND_SOUND(occupants, sound('sound/mecha/nominal.ogg', volume = 50))
	log_message("Powered up by [key_name(user)].", LOG_MECHA)
	for(var/mob/pilot as anything in occupants)
		schedule_auto_close(pilot)
		break
	return TRUE

/// The power comes on.
/obj/vehicle/sealed/mecha/modular/proc/switch_on()
	power = MECH_POWER_ON
	update_all_pilot_vision()
	// Batons in armed hands light up again.
	for(var/obj/item/mecha_parts/mecha_equipment/stun_baton/baton in flat_equipment)
		if(armed_hands[baton.mounted_hardpoint])
			baton.set_active(TRUE)
	update_hud()

/// TRUE if the cell can run the exosuit for a while: at least ten seconds of idle drain.
/// Stops a nearly flat cell from starting up only to cut out a moment later.
/obj/vehicle/sealed/mecha/modular/proc/has_power_to_start()
	var/charge = get_charge()
	return charge && charge >= max(get_passive_drain() * 10, 1)

/obj/vehicle/sealed/mecha/modular/proc/power_down(reason)
	if(power == MECH_POWER_OFF)
		return
	power = MECH_POWER_OFF
	deactivate_mounted_equipment()
	// The hardpoint clamps are held shut electrically: no power, no lock.
	if(hardpoints_locked)
		hardpoints_locked = FALSE
		to_chat(occupants, "[icon2html(src, occupants)][span_warning("Hardpoint locks released")]")
	update_all_pilot_vision()
	if(reason)
		to_chat(occupants, "[icon2html(src, occupants)][span_danger(reason)]")
	SEND_SOUND(occupants, sound('sound/machines/terminal_off.ogg', volume = 50))
	log_message("Powered down. [reason]", LOG_MECHA)
	update_hud()

/// Ends sustained fire and switches off powered gear while leaving the power setting to the caller.
/obj/vehicle/sealed/mecha/modular/proc/deactivate_mounted_equipment()
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/weapon in flat_equipment)
		if(weapon.current_firer)
			weapon.reset_fire()
	for(var/obj/item/mecha_parts/mecha_equipment/spotlight/spotlight in flat_equipment)
		spotlight.set_lit(FALSE)
	for(var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/plate in flat_equipment)
		plate.set_raised(FALSE)
	for(var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars in flat_equipment)
		binoculars.stop_zoom()
	for(var/obj/item/mecha_parts/mecha_equipment/shield_generator/field in flat_equipment)
		field.set_raised(FALSE)
	for(var/obj/item/mecha_parts/mecha_equipment/stun_baton/baton in flat_equipment)
		baton.set_active(FALSE)

/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(power != MECH_POWER_ON)
		if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, "[icon2html(src, occupants)][span_warning("ERROR: Insufficient voltage, check power supply")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/can_use_hands(mob/living/user)
	if(power != MECH_POWER_ON)
		if(user && !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(user, "[icon2html(src, user)][span_warning("ERROR: Insufficient voltage, check power supply")]")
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
	if(closed && !COOLDOWN_FINISHED(src, hatch_jam))
		if(user)
			to_chat(user, span_warning("[src]'s [body?.hatch_descriptor || "hatch"] is jammed open! It'll take another [CEILING(COOLDOWN_TIMELEFT(src, hatch_jam) / 10, 1)] second\s to work free."))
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

// A locked hatch keeps the pilot in. Forced exits (destruction, death) ignore it. Getting out takes
// as long as climbing in.
/obj/vehicle/sealed/mecha/modular/resisted_against(mob/living/user)
	exit_delay = body ? body.climb_time : initial(exit_delay)
	if(hatch_locked)
		to_chat(user, span_warning("The [body?.hatch_descriptor || "hatch"] is locked."))
		return FALSE
	return ..()

/// Getting out without the HUD, for when it fails to load: in the Object tab, or typed as Exit-Exosuit.
/obj/vehicle/sealed/mecha/modular/verb/exit_exosuit()
	set name = "Exit Exosuit"
	set category = "Object"
	set src = usr.loc
	var/mob/living/pilot = usr
	if(!istype(pilot) || !(pilot in occupants) || (is_currently_ejecting && !flipped))
		return
	resisted_against(pilot)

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

/**
 * NTF lets a crowbar pry any mech's pilots out in two seconds, but only with the maintenance panel
 * locked. Here it works whenever the panel is bolted shut (open or unbolted, the crowbar works the
 * panel instead), so a pilot who dies inside can always be got out. A locked hatch holds out much
 * longer, and the pilots hear it coming. A locked hatch on an empty exosuit (its pilot gone some
 * other way than climbing out) is forced open the same way.
 */
/obj/vehicle/sealed/mecha/modular/crowbar_act(mob/living/user, obj/item/tool)
	if(!can_pry_open() || (user in occupants))
		return ..()
	. = TRUE
	var/hatch_word = body?.hatch_descriptor || "hatch"
	var/was_locked = hatch_locked
	if(was_locked && !LAZYLEN(occupants))
		user.visible_message(span_warning("[user] jams [tool] into [src]'s locked [hatch_word] and starts forcing it open!"), span_warning("You jam [tool] into [src]'s locked [hatch_word] and start forcing it open. This will take a while..."))
		playsound(src, 'sound/effects/metal_creaking.ogg', 50, TRUE)
	else if(was_locked)
		user.visible_message(span_warning("[user] jams [tool] into [src]'s locked [hatch_word] and starts forcing it open!"), span_warning("You jam [tool] into [src]'s locked [hatch_word] and start forcing it open. This will take a while..."))
		to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("Someone is forcing the [hatch_word] open!")]")
		playsound(src, 'sound/effects/metal_creaking.ogg', 50, TRUE)
	else
		user.visible_message(span_warning("[user] starts prying [src]'s [hatch_word] open!"), span_notice("You start prying [src]'s [hatch_word] open."))
		to_chat(occupants, "[icon2html(src, occupants)][span_danger("Someone is prying the [hatch_word] open!")]")
	if(!tool.use_tool(src, user, was_locked ? MECH_LOCKED_HATCH_PRY_TIME : MECH_HATCH_PRY_TIME, volume = 50) || !can_pry_open() || (hatch_locked && !was_locked))
		return
	user.visible_message(span_warning("[user] wrenches [src]'s [body?.hatch_descriptor || "hatch"] open!"), span_warning("You wrench [src]'s [body?.hatch_descriptor || "hatch"] open!"))
	log_message("Hatch forced open by [key_name(user)].", LOG_MECHA)
	if(!LAZYLEN(occupants))
		hatch_locked = FALSE
		set_hatch(FALSE)
		update_hud()
		return
	for(var/mob/ejectee as anything in occupants.Copy())
		mob_exit(ejectee, TRUE, TRUE)

/// TRUE if a crowbar from outside can pry the cockpit open: someone's inside or the hatch is locked,
/// it's standing, and the maintenance panel is bolted shut (otherwise the crowbar works the panel).
/obj/vehicle/sealed/mecha/modular/proc/can_pry_open()
	return (LAZYLEN(occupants) || hatch_locked) && !flipped && (construction_state == MECHA_LOCKED || construction_state == MECHA_SECURE_BOLTS)

/*
 * Xenos grabbing the exosuit, by ctrl-clicking it or clicking it on grab intent.
 */

/obj/vehicle/sealed/mecha/modular/CtrlClick(mob/user)
	if(isxeno(user) && xeno_grab(user))
		return
	return ..()

/// Pulls someone out if the hatch is open, or forces it if it's shut. Returns FALSE if there's nothing to grab.
/obj/vehicle/sealed/mecha/modular/proc/xeno_grab(mob/living/carbon/xenomorph/xeno)
	if(!can_xeno_grab(xeno) || (!hatch_closed && !get_grabbed_occupant()))
		return FALSE
	if(xeno.do_actions)
		return TRUE
	if(cockpit_is_pinned())
		balloon_alert(xeno, "pinned against the ground!")
		return TRUE
	if(hatch_closed)
		INVOKE_ASYNC(src, PROC_REF(xeno_force_hatch), xeno)
	else
		INVOKE_ASYNC(src, PROC_REF(xeno_pull_out), xeno)
	return TRUE

/obj/vehicle/sealed/mecha/modular/proc/can_xeno_grab(mob/living/carbon/xenomorph/xeno)
	return Adjacent(xeno) && !isxenolarva(xeno) && !xeno.handcuffed && !(xeno.status_flags & INCORPOREAL) && !xeno.incapacitated()

/// The pilot, or a passenger if there's no pilot.
/obj/vehicle/sealed/mecha/modular/proc/get_grabbed_occupant()
	for(var/mob/living/carbon/pilot in return_drivers())
		return pilot
	return locate(/mob/living/carbon) in occupants

/obj/vehicle/sealed/mecha/modular/proc/xeno_pull_out(mob/living/carbon/xenomorph/xeno)
	var/mob/living/carbon/victim = get_grabbed_occupant()
	xeno.visible_message(span_danger("[xeno] reaches into [src] and grabs [victim]!"), span_danger("We reach into [src] and grab [victim]!"))
	to_chat(victim, span_userdanger("[xeno] grabs you!"))
	playsound(src, 'sound/weapons/thudswoosh.ogg', 25, TRUE, 7)
	// No target, as do_after() stops if the target moves. The checks only need the two adjacent.
	if(!do_after(xeno, MECH_XENO_PULL_TIME, NONE, null, BUSY_ICON_HOSTILE, extra_checks = CALLBACK(src, PROC_REF(can_xeno_pull_out), xeno, victim), ignore_turf_checks = TRUE))
		return
	mob_exit(victim, TRUE, TRUE)
	if(isturf(xeno.loc))
		victim.forceMove(xeno.loc)
	victim.Knockdown(1 SECONDS)
	xeno.visible_message(span_danger("[xeno] drags [victim] out of [src]!"), span_danger("We drag [victim] out of [src]!"))
	log_combat(xeno, victim, "pulled out of an exosuit", src)

/obj/vehicle/sealed/mecha/modular/proc/can_xeno_pull_out(mob/living/carbon/xenomorph/xeno, mob/living/carbon/victim)
	return can_xeno_grab(xeno) && !hatch_closed && (victim in occupants) && !cockpit_is_pinned()

/obj/vehicle/sealed/mecha/modular/proc/xeno_force_hatch(mob/living/carbon/xenomorph/xeno)
	var/hatch_word = body?.hatch_descriptor || "hatch"
	xeno.visible_message(span_danger("[xeno] digs its claws into [src]'s [hatch_word] and starts forcing it open!"), span_danger("We dig our claws into [src]'s [hatch_word] and start forcing it open."))
	to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("[xeno] is forcing the [hatch_word] open! Get away from it!")]")
	playsound(src, 'sound/effects/metal_creaking.ogg', 50, TRUE)
	if(!do_after(xeno, hatch_locked ? MECH_XENO_FORCE_LOCKED_TIME : MECH_XENO_FORCE_TIME, NONE, null, BUSY_ICON_HOSTILE, extra_checks = CALLBACK(src, PROC_REF(can_xeno_force_hatch), xeno), ignore_turf_checks = TRUE))
		return
	hatch_locked = FALSE
	set_hatch(FALSE)
	COOLDOWN_START(src, hatch_jam, MECH_XENO_JAM_TIME)
	xeno.visible_message(span_danger("[xeno] tears [src]'s [hatch_word] open and bends it out of shape!"), span_danger("We tear [src]'s [hatch_word] open!"))
	log_message("Hatch forced open by [key_name(xeno)].", LOG_MECHA)

/obj/vehicle/sealed/mecha/modular/proc/can_xeno_force_hatch(mob/living/carbon/xenomorph/xeno)
	return can_xeno_grab(xeno) && hatch_closed && !cockpit_is_pinned()

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	if(!COOLDOWN_FINISHED(src, hatch_jam))
		. += span_warning("Its [body?.hatch_descriptor || "hatch"] is jammed open.")
	if(hatch_locked)
		. += span_notice("Its [body?.hatch_descriptor || "hatch"] is locked. It could be forced open with a crowbar[construction_state == MECHA_LOCKED || construction_state == MECHA_SECURE_BOLTS ? "" : ", once the maintenance panel is bolted shut"].")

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
