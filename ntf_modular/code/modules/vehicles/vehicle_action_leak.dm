/*
 * Fix: every vehicle (mech, tank, ...) leaked itself and its action buttons each time someone got out.
 *
 * When a mob enters a vehicle, the vehicle makes a fresh /datum/action/vehicle for each button and
 * gives it to the mob. When the mob leaves, remove_action_type_from_mob() and
 * cleanup_actions_for_mob() take the action off the mob and drop it, but never delete it. An action
 * and its button (/atom/movable/screen/action_button) point at each other, so the dropped action is
 * never garbage collected, and it keeps its vehicle_target / vehicle_entered_target / chassis
 * references. The vehicle can then never be garbage collected either: it's hard deleted instead (a
 * full reference scan, which stalls the server).
 *
 * This deletes each action once the vehicle has taken it away, and clears the vehicle references
 * when an action is deleted.
 */
/obj/vehicle/remove_action_type_from_mob(actiontype, mob/take_from)
	var/list/mob_actions = LAZYACCESS(occupant_actions, take_from)
	var/datum/action/action = mob_actions ? mob_actions[actiontype] : null
	. = ..()
	if(!action || QDELETED(action))
		return
	mob_actions = LAZYACCESS(occupant_actions, take_from)
	if(mob_actions && mob_actions[actiontype] == action)
		return // still granted
	qdel(action)

/obj/vehicle/cleanup_actions_for_mob(mob/M)
	var/list/leftover = list()
	var/list/mob_actions = istype(M) ? LAZYACCESS(occupant_actions, M) : null
	for(var/path in mob_actions)
		leftover += mob_actions[path]
	. = ..()
	for(var/datum/action/action AS in leftover)
		if(!QDELETED(action))
			qdel(action)

/datum/action/vehicle/Destroy()
	vehicle_target = null
	return ..()

/datum/action/vehicle/sealed/Destroy()
	vehicle_entered_target = null
	return ..()

#if defined(UNIT_TESTS)
/// Getting out of a vehicle deletes the action buttons it gave you, so the vehicle can be garbage collected.
/datum/unit_test/vehicle_action_leak

/datum/unit_test/vehicle_action_leak/Run()
	var/obj/vehicle/sealed/mecha/combat/gygax/mech = allocate(/obj/vehicle/sealed/mecha/combat/gygax)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	var/list/granted = list()
	for(var/path in mech.occupant_actions[pilot])
		granted += mech.occupant_actions[pilot][path]
	if(!(length(granted)))
		return Fail("The pilot wasn't given any mech actions")
	mech.remove_occupant(pilot)
	pilot.forceMove(run_loc_floor_bottom_left)
	for(var/datum/action/vehicle/action AS in granted)
		if(!(QDELETED(action)))
			return Fail("[action.type] wasn't deleted after its pilot got out")
		if(!isnull(action.vehicle_target))
			return Fail("[action.type] still points at the mech")
#endif
