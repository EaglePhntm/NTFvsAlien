/*
 * Shuttles that only visit. Once they've been landed for a while without flying, they leave and delete themselves.
 * To make any tadpole design temporary, give its template a departs_after. The console then only flies that shuttle,
 * anyone can use it, and it has no hangar to go back to.
 */

/// How often a shuttle that's due to leave checks if everyone is off it.
#define DEPARTURE_RETRY (30 SECONDS)

/// Takes a landed shuttle away for good. Returns FALSE if someone is still aboard. Mobs in the passengers list go with it.
/proc/shuttle_leaves_for_good(obj/docking_port/mobile/shuttle, list/passengers)
	var/list/inside = shuttle.return_turfs()
	for(var/turf/spot AS in inside)
		if(!shuttle.shuttle_areas[spot.loc])
			continue
		for(var/mob/living/occupant in spot.GetAllContents())
			if(!(occupant in passengers) && (occupant.stat != DEAD || occupant.ckey || occupant.mind))
				return FALSE
	playsound(shuttle.loc, 'sound/effects/escape_pod_launch.ogg', 50, TRUE, 20)
	for(var/mob/living/passenger AS in passengers)
		if(!QDELETED(passenger))
			qdel(passenger)
	var/obj/docking_port/stationary/dock = shuttle.get_docked()
	shuttle.jumpToNullSpace()
	// Landing sites picked from a console or made for the shuttle go too. Mapped ones have an id and stay.
	if(!QDELETED(dock) && (dock.type == /obj/docking_port/stationary || istype(dock, /obj/docking_port/stationary/crash_pod)))
		qdel(dock, TRUE)
	return TRUE

/datum/map_template/shuttle/minidropship
	/// If set, shuttles of this design leave for good after being landed this long without flying.
	var/departs_after = 0

/datum/map_template/shuttle/minidropship/post_load(obj/docking_port/mobile/marine_dropship/minidropship/shuttle)
	. = ..()
	if(!departs_after)
		return
	var/static/shuttle_count = 0
	shuttle.departs_after = departs_after
	shuttle.name = display_name
	shuttle.id = "[SHUTTLE_TEMPORARY_TADPOLE][++shuttle_count]"
	for(var/turf/spot AS in shuttle.return_turfs())
		for(var/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/console in spot)
			console.origin_port_id = null
			console.req_access = null
			console.req_one_access = null
			console.faction = null

/datum/map_template/shuttle/minidropship/temporary
	display_name = "Chartered Tadpole"
	description = "A rented Tadpole. It flies itself home a few minutes after its last landing."
	pickable = FALSE
	departs_after = 5 MINUTES

/datum/map_template/shuttle/minidropship/temporary/carrier
	suffix = "_big"
	display_name = "Chartered Carrier"

/datum/map_template/shuttle/minidropship/temporary/hauler
	suffix = "_factorio"
	display_name = "Chartered Hauler"

/datum/map_template/shuttle/minidropship/temporary/van
	suffix = "_clf"
	display_name = "Unmarked Van"

/obj/docking_port/mobile/marine_dropship/minidropship
	/// If set, it leaves for good after being landed this long without flying.
	var/departs_after = 0
	var/departure_timer

/obj/docking_port/mobile/marine_dropship/minidropship/Destroy(force)
	deltimer(departure_timer)
	return ..()

/obj/docking_port/mobile/marine_dropship/minidropship/initiate_docking(obj/docking_port/stationary/new_dock, movement_direction, force = FALSE)
	. = ..()
	if(. != DOCKING_SUCCESS || !departs_after)
		return
	deltimer(departure_timer)
	departure_timer = null
	if(!istype(new_dock, /obj/docking_port/stationary/transit))
		departure_timer = addtimer(CALLBACK(src, PROC_REF(depart_for_good)), departs_after, TIMER_STOPPABLE)

/obj/docking_port/mobile/marine_dropship/minidropship/proc/depart_for_good()
	if(mode == SHUTTLE_IDLE && shuttle_leaves_for_good(src))
		return
	for(var/turf/spot AS in return_turfs())
		for(var/mob/living/occupant in spot)
			to_chat(occupant, span_warning("[name]'s autopilot is waiting to go home. It leaves as soon as everyone is off."))
	departure_timer = addtimer(CALLBACK(src, PROC_REF(depart_for_good)), DEPARTURE_RETRY, TIMER_STOPPABLE)

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/connect_to_shuttle(obj/docking_port/mobile/port, obj/docking_port/stationary/dock, idnum, override)
	. = ..()
	if(port)
		shuttle_port = port

/// Lands a new temporary shuttle with its corner at this turf. Returns it, or null if it doesn't fit.
/proc/land_temporary_shuttle(datum/map_template/shuttle/minidropship/design, turf/site)
	design = SSmapping.shuttle_templates_by_type[design]
	if(!design?.departs_after || !site)
		return null
	var/obj/docking_port/mobile/shuttle = SSshuttle.load_template_to_transit(design)
	if(!shuttle)
		return null
	var/obj/docking_port/stationary/dock = new(site)
	dock.name = "[design.display_name] landing site"
	dock.setDir(shuttle.dir)
	dock.width = shuttle.width
	dock.height = shuttle.height
	dock.dwidth = shuttle.dwidth
	dock.dheight = shuttle.dheight
	if(shuttle.initiate_docking(dock) != DOCKING_SUCCESS)
		shuttle.jumpToNullSpace()
		qdel(dock, TRUE)
		return null
	for(var/turf/spot AS in shuttle.return_turfs())
		for(var/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/console in spot)
			console.fly_state = SHUTTLE_ON_GROUND
			console.next_fly_state = SHUTTLE_ON_GROUND
			console.to_transit = FALSE
	return shuttle

ADMIN_VERB(land_temporary_shuttle, R_FUN, "Land Temporary Shuttle", "Lands a shuttle where you are. It leaves by itself a few minutes after its last landing.", ADMIN_CATEGORY_FUN)
	var/list/designs = list()
	for(var/datum/map_template/shuttle/minidropship/design AS in typesof(/datum/map_template/shuttle/minidropship/temporary))
		designs[initial(design.display_name)] = design
	var/choice = tgui_input_list(user, "Which shuttle?", "Land Temporary Shuttle", designs)
	var/turf/site = get_turf(user.mob)
	if(!choice || !site)
		return
	if(!land_temporary_shuttle(designs[choice], site))
		to_chat(user, span_warning("It couldn't land there."))
		return
	log_admin("[key_name(user)] landed a [choice] at [AREACOORD(site)].")
	message_admins("[ADMIN_TPMONTY(user.mob)] landed a [choice].")

#undef DEPARTURE_RETRY
