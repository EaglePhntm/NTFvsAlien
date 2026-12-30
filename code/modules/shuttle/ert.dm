// small ert shuttles
/obj/docking_port/stationary/ert
	name = "ert shuttle"
	id = SHUTTLE_DISTRESS
	dir = SOUTH
	dwidth = 3
	width = 7
	height = 13

/obj/docking_port/stationary/ert/target
	id = "distress_target"

/obj/docking_port/mobile/ert
	name = "ert shuttle"
	dir = SOUTH
	dwidth = 5
	width = 11
	height = 21
	var/list/mob_spawns = list()
	var/list/item_spawns = list()
	var/list/shutters = list()
	var/departing = FALSE
	/// The response team this shuttle was sent for.
	var/datum/emergency_call/team
	ignitionTime = 10 SECONDS
	prearrivalTime = 10 SECONDS
	rechargeTime = 3 MINUTES
	callTime = 1 MINUTES

	shuttle_flags = GAMEMODE_IMMUNE

/obj/docking_port/mobile/ert/proc/get_destinations()
	var/list/docks = list()
	for(var/obj/docking_port/stationary/S in SSshuttle.stationary)
		if(istype(S, /obj/docking_port/stationary/ert/target))
			if(canDock(S) == SHUTTLE_CAN_DOCK) // discards occupied docks
				docks += S
	for(var/i in SSshuttle.ert_shuttles)
		var/obj/docking_port/mobile/ert/E = i
		if(E.destination in docks)
			docks -= E.destination // another shuttle already headed there
	return docks

/obj/docking_port/mobile/ert/proc/auto_launch()
	var/list/docks = get_destinations()
	if(!length(docks))
		return land_in_the_open() // NTF EDIT: Only the ships have landing sites for them.
	var/obj/docking_port/stationary/S = pick(docks)
	SSshuttle.moveShuttle(id, S.id, TRUE)
	return TRUE

/obj/docking_port/mobile/ert/proc/open_shutters()
	for(var/i in shutters)
		var/obj/machinery/door/poddoor/shutters/transit/T = i
		if(T.density)
			T.open()

/obj/docking_port/mobile/ert/proc/close_shutters()
	for(var/i in shutters)
		var/obj/machinery/door/poddoor/shutters/transit/T = i
		if(!T.density)
			T.close()

/obj/docking_port/mobile/ert/afterShuttleMove()
	. = ..()
	var/obj/docking_port/stationary/dock = get_docked()
	if(dock && !istype(dock, /obj/docking_port/stationary/transit)) // NTF EDIT: They can land anywhere now.
		open_shutters()
		team?.cleanup_unused_bodies()
	else
		close_shutters()

/obj/docking_port/mobile/ert/Destroy(force)
	if(team?.shuttle == src)
		team.shuttle = null
	team = null
	var/obj/docking_port/stationary/dock = force ? get_docked() : null
	if(dock?.type == /obj/docking_port/stationary) // NTF EDIT: Made for this landing. Mapped ones stay.
		qdel(dock, TRUE)
	. = ..()
	if(force)
		SSshuttle.ert_shuttles -= src

/obj/docking_port/mobile/ert/register()
	. = ..()
	SSshuttle.ert_shuttles += src
	for(var/t in return_turfs())
		var/turf/T = t
		for(var/atom/movable/O in T.GetAllContents())
			if(istype(O, /obj/effect/landmark/distress))
				mob_spawns += O
			else if(istype(O, /obj/effect/landmark/distress_item))
				item_spawns += O
			else if(istype(O, /obj/machinery/door/poddoor/shutters/transit))
				shutters += O
	close_shutters()

// NTF EDIT: Their console is in ntf_modular/code/modules/shuttle/response_team_shuttles.dm.

/obj/docking_port/mobile/ert/check()
	if(departing)
		intoTheSunset()
		return
	return ..()

