/*
 * In some game modes the colony is closed at first. Only the militia, the colonists and the CLF, who know their way around, may come in until it opens.
 * Shuttles, drop pods, teleporters, rappels and the ways in from the outerlands ask is_refused_entry() and say why they don't work.
 * Whoever still gets there from a ship or the outerlands some other way is put back.
 */

/datum/game_mode
	/// How long after the round starts the colony is closed to outsiders. 0 if it never is.
	var/colony_closed_for = 0

/// How much longer the colony is closed to outsiders. 0 once it's open.
/proc/colony_closed_time_left()
	if(!SSticker.mode?.colony_closed_for || !SSticker.HasRoundStarted())
		return 0
	return max(0, SSticker.round_start_time + SSticker.mode.colony_closed_for - world.time)

/// Whether somebody of this faction may come into the colony right now.
/proc/is_faction_cleared(faction)
	return !colony_closed_time_left() || (faction in list(FACTION_ICC, FACTION_NEUTRAL, FACTION_CLF))

/// Whether this person may not come into the colony yet. Tells whoever is trying, if given.
/proc/is_refused_entry(mob/living/person, mob/user)
	if(!isliving(person) || !(person.ckey || person.mind) || person.stat == DEAD || is_faction_cleared(person.get_true_faction()))
		return FALSE
	if(user)
		tell_not_cleared(user)
	return TRUE

/proc/tell_not_cleared(mob/user)
	to_chat(user, span_warning("Colony traffic control: you are not cleared to enter the colony. It opens to outsiders in [DisplayTimeText(colony_closed_time_left(), 1)]."))

/// The first of these things, or of what is inside them, that may not come in.
/proc/find_refused(list/things)
	if(!colony_closed_time_left())
		return null
	for(var/atom/thing AS in things)
		if(is_refused_entry(thing))
			return thing
		for(var/mob/living/person in thing.GetAllContents())
			if(is_refused_entry(person))
				return person

/// Whether this would bring something from elsewhere to the colony.
/proc/is_way_in(turf/origin, turf/destination)
	return origin && destination && is_ground_level(destination.z) && !is_ground_level(origin.z)

// ---- Shuttles ----

/obj/docking_port/mobile
	/// When the people aboard were last told that they can't land.
	var/last_refusal = 0

/// Whether it can't go there because of who is on it, or who is sending it.
/obj/docking_port/mobile/proc/is_refused_at(obj/docking_port/stationary/dock, mob/living/pilot)
	if(!colony_closed_time_left() || !istype(dock) || istype(dock, /obj/docking_port/stationary/transit) || !is_way_in(get_turf(src), get_turf(dock)))
		return FALSE
	if(is_refused_entry(pilot))
		return TRUE
	for(var/mob/living/person AS in GLOB.mob_living_list)
		if((get_area(person) in shuttle_areas) && is_refused_entry(person))
			return TRUE
	return FALSE

/obj/docking_port/mobile/marine_dropship/is_refused_at(obj/docking_port/stationary/dock, mob/living/pilot)
	. = ..()
	if(!. && pilot_faction && !is_faction_cleared(pilot_faction)) // The autopilot flies for whoever switched it on.
		return is_way_in(get_turf(src), get_turf(dock)) && !istype(dock, /obj/docking_port/stationary/transit)

/obj/docking_port/mobile/canDock(obj/docking_port/stationary/S)
	. = ..()
	if(. == SHUTTLE_CAN_DOCK && is_refused_at(S))
		return SHUTTLE_RESERVED

/datum/controller/subsystem/shuttle/moveShuttleToDock(shuttleId, obj/docking_port/stationary/D, timed)
	var/obj/docking_port/mobile/shuttle = colony_closed_time_left() ? getShuttle(shuttleId) : null
	if(shuttle?.is_refused_at(D, isliving(usr) ? usr : null))
		if(usr)
			tell_not_cleared(usr)
		return 2
	return ..()

/// Somebody can still climb aboard while it is taking off. It waits above the colony then.
/obj/docking_port/mobile/initiate_docking(obj/docking_port/stationary/new_dock, movement_direction, force = FALSE)
	if(!force && is_refused_at(new_dock))
		if(world.time > last_refusal + 1 MINUTES)
			last_refusal = world.time
			for(var/mob/living/person AS in GLOB.mob_living_list)
				if(person.client && (get_area(person) in shuttle_areas))
					tell_not_cleared(person)
		return DOCKING_BLOCKED
	return ..()

/// The tadpole changes its state before it asks for a dock, so it has to be stopped earlier.
/datum/action/innate/shuttledocker_land/Activate()
	var/mob/pilot = target
	var/mob/camera/aiEye/remote/eye = pilot?.remote_control
	var/obj/machinery/computer/camera_advanced/shuttle_docker/console = istype(eye) ? eye.origin : null
	var/turf/site = get_turf(eye)
	if(istype(console) && site && is_ground_level(site.z) && colony_closed_time_left())
		var/obj/docking_port/mobile/shuttle = SSshuttle.getShuttle(console.shuttleId)
		if(is_refused_entry(pilot, owner))
			return
		if(shuttle)
			for(var/mob/living/person AS in GLOB.mob_living_list)
				if((get_area(person) in shuttle.shuttle_areas) && is_refused_entry(person))
					to_chat(owner, span_warning("Colony traffic control: not everybody aboard is cleared to enter the colony. It opens to outsiders in [DisplayTimeText(colony_closed_time_left(), 1)]."))
					return
	return ..()

/// A response team's shuttle waits until it has somewhere to land.
/obj/docking_port/mobile/ert/auto_launch()
	if(colony_closed_time_left() && !length(get_destinations()))
		addtimer(CALLBACK(src, PROC_REF(auto_launch)), min(colony_closed_time_left() + 1 SECONDS, 1 MINUTES))
		if(world.time > last_refusal + 5 MINUTES)
			last_refusal = world.time
			for(var/mob/living/person AS in GLOB.mob_living_list)
				if(person.client && (get_area(person) in shuttle_areas))
					tell_not_cleared(person)
		return TRUE
	return ..()

// ---- Other ways in ----

/obj/structure/droppod/start_launch_pod(mob/user, commanded_drop = FALSE)
	if(is_way_in(get_turf(src), locate(target_x, target_y, target_z)))
		if((isliving(user) && is_refused_entry(user, user)) || find_refused(buckled_mobs + contents))
			if(user && !is_refused_entry(user))
				tell_not_cleared(user)
			balloon_alert_to_viewers("not cleared to land!")
			return
	return ..()

/obj/machinery/deployable/teleporter/attempt_teleport(mob/living/user)
	var/obj/item/teleporter_kit/kit = get_internal_item()
	if(kit?.linked_teleporter && is_way_in(get_turf(src), get_turf(kit.linked_teleporter)) && find_refused(loc.contents))
		tell_not_cleared(user)
		return
	return ..()

/datum/controller/subsystem/outerlands/return_to_ground(mob/living/traveller, edge)
	if(find_refused(traveller.get_z_move_affected(ZMOVE_ALLOW_BUCKLED|ZMOVE_INCLUDE_PULLED)))
		tell_not_cleared(traveller)
		return FALSE
	return ..()

/obj/structure/outerlands_exit/leave(mob/living/user)
	if(find_refused(user.get_z_move_affected(ZMOVE_ALLOW_BUCKLED|ZMOVE_INCLUDE_PULLED)))
		tell_not_cleared(user)
		return
	return ..()

/obj/structure/dropship_equipment/shuttle/rappel_system/attack_hand(mob/living/user)
	if(is_way_in(get_turf(src), get_turf(rope)) && is_refused_entry(user, user))
		return TRUE
	return ..()

/// Anything else that takes somebody straight from a ship or the outerlands to the colony.
/mob/living/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents = TRUE)
	. = ..()
	if(!is_way_in(old_turf, new_turf) || !colony_closed_time_left() || !is_refused_entry(src))
		return
	if(istype(new_turf.loc, /area/shuttle) || (!is_mainship_level(old_turf.z) && !is_antagmainship_level(old_turf.z)))
		return
	addtimer(CALLBACK(src, PROC_REF(turned_back), old_turf), 0.1 SECONDS)

/mob/living/proc/turned_back(turf/back_to)
	if(!is_ground_level(z) || !is_refused_entry(src, src))
		return
	log_game("[key_name(src)] was turned back from the colony, which is still closed.")
	forceMove(back_to)

/// Walking over the line is a way into a closed colony too, also inside a crate that someone else drags.
/datum/controller/subsystem/outerlands_seam/may_cross(atom/movable/who, turf/target)
	if(!is_ground_level(target.z) || is_ground_level(who.z))
		return ..()
	var/mob/living/refused = find_refused(list(who))
	if(!refused)
		return ..()
	if(TIMER_COOLDOWN_FINISHED(refused, "refused_at_line")) // They may keep walking against it.
		TIMER_COOLDOWN_START(refused, "refused_at_line", 3 SECONDS)
		tell_not_cleared(refused)
	return FALSE
