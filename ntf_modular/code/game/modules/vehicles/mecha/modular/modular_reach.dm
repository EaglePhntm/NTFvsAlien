/*
 * Reaching out of the cockpit. With the hatch open (or no hatch at all) and the HANDS toggle on,
 * the pilot's clicks go to their own hands instead of the exosuit: they can open doors, pick things
 * up, use consoles and hand things over on the tiles next to the exosuit (and its own tile).
 * The crawler's open seat faces into its armour: its pilot can never reach anything in front.
 * While reaching out, the exosuit's own hands and weapons don't answer clicks.
 */

/obj/vehicle/sealed/mecha/modular
	/// The pilot is using their own hands (HANDS toggle). Only works with the hatch open.
	var/reaching_out = FALSE

/// TRUE if the pilot can use their own hands right now: HANDS is on and the cockpit's open.
/obj/vehicle/sealed/mecha/modular/proc/can_reach_out()
	return reaching_out && !hatch_closed

/**
 * TRUE if a pilot reaching out can get at `target`: on the exosuit's tile or next to it, and for
 * the crawler (no hatch, armoured in front) not in front of it.
 */
/obj/vehicle/sealed/mecha/modular/proc/pilot_can_reach(atom/target)
	if(!can_reach_out() || QDELETED(target))
		return FALSE
	var/turf/here = get_turf(src)
	var/turf/there = get_turf(target)
	if(!here || !there || there.z != here.z || get_dist(here, there) > 1)
		return FALSE
	if(is_in_front_blind_spot(there))
		return FALSE
	return TRUE

/// TRUE if `spot` is in front of an exosuit whose pilot can't reach forwards (the crawler).
/obj/vehicle/sealed/mecha/modular/proc/is_in_front_blind_spot(turf/spot)
	if(!body || body.has_hatch || spot == get_turf(src))
		return FALSE
	var/towards = get_dir(src, spot)
	return towards && (towards & dir)

/// Switches HANDS. Returns TRUE if it changed.
/obj/vehicle/sealed/mecha/modular/proc/set_reaching_out(new_reaching, mob/user)
	if(reaching_out == new_reaching)
		return FALSE
	reaching_out = new_reaching
	if(user)
		if(reaching_out && hatch_closed)
			balloon_alert(user, "open the [body?.hatch_descriptor || "hatch"] to reach out")
		else
			balloon_alert(user, reaching_out ? "reaching out" : "hands inside")
	update_pilot_hands()
	update_hud()
	return TRUE

/// Frees or blocks the pilots' own hands to match can_reach_out().
/obj/vehicle/sealed/mecha/modular/proc/update_pilot_hands()
	var/free = can_reach_out()
	for(var/mob/living/pilot in occupants)
		if(free)
			REMOVE_TRAIT(pilot, TRAIT_HANDS_BLOCKED, VEHICLE_TRAIT)
		else
			ADD_TRAIT(pilot, TRAIT_HANDS_BLOCKED, VEHICLE_TRAIT)

/obj/vehicle/sealed/mecha/modular/after_add_occupant(mob/M)
	. = ..()
	update_pilot_hands()

/obj/vehicle/sealed/mecha/modular/set_hatch(closed, mob/user)
	. = ..()
	if(.)
		update_pilot_hands()

// Clicks from a pilot reaching out reach the world (see /mob/living/Adjacent below).
/obj/vehicle/sealed/mecha/modular/AllowClick()
	return can_reach_out()

// A pilot leaning out of the cockpit is next to whatever they can reach.
/mob/living/Adjacent(atom/neighbor, atom/target, atom/movable/mover)
	var/obj/vehicle/sealed/mecha/modular/mech = loc
	if(istype(mech) && mech.can_reach_out())
		return mech.pilot_can_reach(neighbor)
	return ..()
