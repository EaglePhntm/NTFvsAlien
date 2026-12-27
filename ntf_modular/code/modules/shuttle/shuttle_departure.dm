/*
 * Shuttles that only visit. Once they've been landed for a while without flying, they leave and delete themselves.
 * To make any tadpole design temporary, give its template a departs_after. The console then only flies that shuttle,
 * anyone can use it, and it has no hangar to go back to.
 */

/// How often a shuttle that's due to leave checks if everyone is off it.
#define DEPARTURE_RETRY (30 SECONDS)
/// How long the shadow of a chartered shuttle shows before it lands.
#define CHARTER_WARNING (8 SECONDS)
/// How far from the beacon it can land, in tiles.
#define CHARTER_RANGE 14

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
	description = "A rented Tadpole. It leaves for good a few minutes after its last landing."
	pickable = FALSE
	departs_after = 5 MINUTES

/datum/map_template/shuttle/minidropship/temporary/carrier
	suffix = "_big"
	display_name = "Chartered Carrier"

/datum/map_template/shuttle/minidropship/temporary/hauler
	suffix = "_factorio"
	display_name = "Chartered Hauler"

/// Seats for eight, and nothing aboard to fight with.
/datum/map_template/shuttle/minidropship/temporary/passenger
	suffix = "_col"
	display_name = "Chartered Passenger Shuttle"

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
			to_chat(occupant, span_warning("[name]'s autopilot is waiting to leave. It takes off as soon as everyone is off."))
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
	return shuttle && land_loaded_shuttle(shuttle, site)

/// Lands a shuttle that's waiting in transit. Returns it, or null if it doesn't fit.
/proc/land_loaded_shuttle(obj/docking_port/mobile/shuttle, turf/site)
	var/obj/docking_port/stationary/dock = new(site)
	dock.name = "[shuttle.name] landing site"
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

// ---- Chartering one ----

/// Bought from requisitions. Put it down on open ground, and the shuttle lands next to it.
/obj/item/shuttle_charter
	name = "shuttle charter beacon"
	desc = "Calls in a rented shuttle that anyone can fly. It leaves for good a few minutes after its last landing."
	icon = 'icons/obj/items/radio.dmi'
	icon_state = "beacon"
	w_class = WEIGHT_CLASS_SMALL
	var/calling = FALSE

/obj/item/shuttle_charter/examine(mob/user)
	. = ..()
	. += span_notice("Use it in your hand, outdoors, with a lot of clear ground around you.")

/obj/item/shuttle_charter/attack_self(mob/living/user)
	if(calling)
		return
	var/turf/site = get_turf(src)
	if(!is_ground_level(site.z))
		balloon_alert(user, "only works on the ground")
		return
	var/list/designs = list()
	for(var/datum/map_template/shuttle/minidropship/design AS in typesof(/datum/map_template/shuttle/minidropship/temporary))
		designs[initial(design.display_name)] = design
	var/choice = tgui_input_list(user, "Which shuttle?", "Shuttle Charter", designs)
	if(!choice || calling || !user.is_holding(src) || user.incapacitated())
		return
	call_shuttle(user, designs[choice])

/// Brings a shuttle of this design down near the beacon. The beacon is only used up if it lands.
/obj/item/shuttle_charter/proc/call_shuttle(mob/living/user, design)
	var/turf/center = get_turf(src)
	if(!center || !is_ground_level(center.z)) // It may have been carried off while the list was open.
		return FALSE
	calling = TRUE
	var/obj/docking_port/mobile/shuttle = SSshuttle.load_template_to_transit(SSmapping.shuttle_templates_by_type[design])
	var/turf/site = shuttle && find_charter_site(shuttle, center)
	if(!site)
		shuttle?.jumpToNullSpace()
		calling = FALSE
		balloon_alert(user, "no clear ground nearby")
		return FALSE
	var/list/shadows = list()
	for(var/turf/spot AS in charter_footprint(shuttle, site))
		shadows += new /obj/effect/abstract/ripple(spot, CHARTER_WARNING)
	playsound(site, 'sound/effects/escape_pod_launch.ogg', 50, TRUE, 20)
	visible_message(span_danger("[shuttle] is coming in to land next to [src]. Stay out of its shadow!"))
	sleep(CHARTER_WARNING)
	QDEL_LIST(shadows)
	if(QDELETED(shuttle))
		calling = FALSE
		return FALSE
	if(!can_land_charter(shuttle, site) || !land_loaded_shuttle(shuttle, site))
		if(!QDELETED(shuttle))
			shuttle.jumpToNullSpace()
		calling = FALSE
		visible_message(span_warning("[src] beeps: \"Landing aborted. The site isn't clear.\""))
		return FALSE
	log_game("[key_name(user)] called in a [shuttle.name] at [AREACOORD(site)].")
	qdel(src)
	return TRUE

/// The turfs a shuttle covers with its docking port on this one.
/proc/charter_footprint(obj/docking_port/mobile/shuttle, turf/site)
	var/list/corners = shuttle.return_coords(site.x, site.y)
	var/west = min(corners[1], corners[3])
	var/east = max(corners[1], corners[3])
	var/south = min(corners[2], corners[4])
	var/north = max(corners[2], corners[4])
	if(west < 2 || south < 2 || east >= world.maxx || north >= world.maxy)
		return list()
	return block(locate(west, south, site.z), locate(east, north, site.z))

/// TRUE if everything the shuttle would come down on is clear, open ground.
/proc/can_land_charter(obj/docking_port/mobile/shuttle, turf/site)
	var/list/footprint = charter_footprint(shuttle, site)
	if(!length(footprint))
		return FALSE
	for(var/turf/spot AS in footprint)
		var/area/spot_area = spot.loc
		if(spot_area.ceiling >= CEILING_GLASS || !is_free_job_turf(spot, TRUE) || (locate(/mob/living) in spot))
			return FALSE
	return TRUE

/// The closest place to the beacon where the shuttle fits, or null.
/proc/find_charter_site(obj/docking_port/mobile/shuttle, turf/center)
	for(var/distance in 0 to CHARTER_RANGE)
		for(var/turf/site AS in RANGE_TURFS(distance, center))
			if(get_dist(center, site) == distance && can_land_charter(shuttle, site))
				return site
			CHECK_TICK
	return null

/datum/supply_packs/engineering/shuttle_charter
	name = "Shuttle charter beacon"
	contains = list(/obj/item/shuttle_charter)
	cost = 200

#undef DEPARTURE_RETRY
#undef CHARTER_WARNING
#undef CHARTER_RANGE
