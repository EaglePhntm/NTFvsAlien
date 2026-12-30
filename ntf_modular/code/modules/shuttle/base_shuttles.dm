/*
 * Every faction with a base in the outerlands has a small shuttle like the Tadpole, so nobody depends on a way over land.
 * The NTC ship and the SOM base have theirs on the map. For the other bases a pad is found when the round starts, and nothing on the map has to make room for it:
 * in the base's own yard or hangar if it has one, or else on the clear ground that takes the fewest steps to reach from inside.
 * A base in the sky gets a landing deck by one of its airlocks, and one that's sealed in rock gets a bay dug into the rock by its yard.
 * To give another base one, make a subtype of /datum/base_shuttle.
 */

/// How far from the base's floor to look for a pad, in tiles walked past.
#define PAD_SEARCH_LIMIT 12000
/// How much room there has to be between a pad and any base.
#define PAD_BASE_GAP 2

/// Where the bases in the outerlands were placed: marker type -> list(corner turf, width, height).
GLOBAL_LIST_EMPTY(outerlands_bases)

/obj/effect/spawner/modularmap/outerlands/Initialize(mapload)
	GLOB.outerlands_bases[type] = list(get_turf(src), spawner_width, spawner_height)
	return ..()

/datum/base_shuttle
	var/faction
	/// What people read on the sign by the pad.
	var/owner_name
	/// The marker of the base it belongs to.
	var/base
	/// How many levels the base has. The marker is on the lowest.
	var/levels = 1
	var/datum/map_template/shuttle/minidropship/design
	/// The area of the base where shuttles belong, if it has one.
	var/yard
	/// The kind of floor in the yard that suits it best.
	var/yard_floor = /turf/open/floor
	/// TRUE if the base is up in the air.
	var/needs_deck = FALSE
	/// TRUE if the base has no way out on foot, and no room in the yard.
	var/needs_bay = FALSE
	/// The deck or bay that was built for it.
	var/list/turf/built
	/// Where that touches the base.
	var/turf/built_entrance
	/// Whether it can fly before the ships are in range of the colony. For those who are at home here.
	var/flies_early = FALSE

/datum/base_shuttle/cult
	faction = FACTION_CULT
	owner_name = "the Cult of Evolution"
	base = /obj/effect/spawner/modularmap/outerlands/coe_base
	levels = 2
	design = /datum/map_template/shuttle/minidropship/cult
	yard = /area/antag_ship/cult_base/facade/parklot
	yard_floor = /turf/open/urban/street/asphalt
	needs_bay = TRUE

/datum/base_shuttle/militia
	faction = FACTION_ICC
	owner_name = "the Colonial Militia"
	base = /obj/effect/spawner/modularmap/outerlands/icc_base
	design = /datum/map_template/shuttle/minidropship/colmil
	yard = /area/antag_ship/icc/hangar/west
	flies_early = TRUE

/datum/base_shuttle/kurogane
	faction = FACTION_VSD
	owner_name = "Kurogane Neuro-Kinetics"
	base = /obj/effect/spawner/modularmap/outerlands/vsd_ship
	design = /datum/map_template/shuttle/minidropship/based/kurogane
	needs_deck = TRUE

/datum/base_shuttle/clf
	faction = FACTION_CLF
	owner_name = "nobody in particular"
	base = /obj/effect/spawner/modularmap/outerlands/clf_cell
	levels = 2
	design = /datum/map_template/shuttle/minidropship/based/clf
	yard = /area/antag_ship/clf_base/hallways/outside
	yard_floor = /turf/open/urban/street/asphalt
	flies_early = TRUE

// ---- Designs for factions without one of their own ----

/datum/map_template/shuttle/minidropship/based
	pickable = FALSE
	/// Its own id, and the faction its computer belongs to.
	var/own_id
	var/own_faction

/datum/map_template/shuttle/minidropship/based/kurogane
	suffix = "_standard"
	display_name = "KN Tadpole"
	own_id = SHUTTLE_KNTADPOLE
	own_faction = FACTION_VSD

/datum/map_template/shuttle/minidropship/based/clf
	suffix = "_clf"
	display_name = "Unmarked hover-van"
	own_id = SHUTTLE_CLFTADPOLE
	own_faction = FACTION_CLF

/datum/map_template/shuttle/minidropship/based/post_load(obj/docking_port/mobile/marine_dropship/minidropship/shuttle)
	. = ..()
	shuttle.name = display_name
	shuttle.id = own_id
	for(var/turf/spot AS in shuttle.return_turfs())
		for(var/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/console in spot)
			console.name = "[display_name] navigation computer"
			console.shuttleId = own_id
			console.origin_port_id = own_id
			console.req_access = null
			console.req_one_access = null
			console.networks = null
			console.faction = own_faction

// ---- Parking them ----

/datum/controller/subsystem/ticker/setup()
	. = ..()
	if(.)
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(place_base_shuttles))

/proc/place_base_shuttles()
	for(var/shuttle_type in subtypesof(/datum/base_shuttle))
		var/datum/base_shuttle/shuttle = new shuttle_type
		if((shuttle.faction in SSticker.mode.factions) && GLOB.outerlands_bases[shuttle.base])
			shuttle.place()

/// Loads the shuttle and parks it. Returns its dock, or null if there's no room for one.
/datum/base_shuttle/proc/place()
	var/obj/docking_port/mobile/marine_dropship/minidropship/shuttle = SSshuttle.load_template_to_transit(SSmapping.shuttle_templates_by_type[design])
	if(!shuttle)
		return null
	var/turf/site = make_room(shuttle)
	if(!site)
		log_world("Base shuttles: no room for [shuttle.name] by its base.")
		shuttle.jumpToNullSpace()
		return null
	if(flies_early)
		shuttle.shuttle_flags |= GAMEMODE_IMMUNE
	var/list/pad = charter_footprint(shuttle, site)
	for(var/turf/spot AS in pad)
		for(var/obj/structure/flora/plant in spot)
			qdel(plant)
	var/obj/docking_port/stationary/marine_dropship/minidropship/based/dock = new(site)
	dock.name = "[shuttle.name] pad"
	dock.id = shuttle.id
	dock.setDir(shuttle.dir)
	dock.width = shuttle.width
	dock.height = shuttle.height
	dock.dwidth = shuttle.dwidth
	dock.dheight = shuttle.dheight
	if(shuttle.initiate_docking(dock) != DOCKING_SUCCESS)
		log_world("Base shuttles: [shuttle.name] couldn't dock at [AREACOORD(site)].")
		shuttle.jumpToNullSpace()
		qdel(dock, TRUE)
		return null
	mark_pad(pad, shuttle, dock)
	if(needs_deck)
		add_rails()
	log_world("Base shuttles: [shuttle.name] is at [AREACOORD(site)].")
	return dock

/obj/docking_port/stationary/marine_dropship/minidropship/based
	name = "shuttle pad"

/// Lights at the corners and a sign, so people find the pad and don't build on it while the shuttle is away.
/datum/base_shuttle/proc/mark_pad(list/pad, obj/docking_port/mobile/shuttle, obj/docking_port/stationary/marine_dropship/dock)
	var/turf/first = pad[1]
	var/turf/last = pad[length(pad)]
	for(var/turf/corner AS in list(locate(first.x - 1, first.y - 1, first.z), locate(first.x - 1, last.y + 1, first.z), locate(last.x + 1, first.y - 1, first.z), locate(last.x + 1, last.y + 1, first.z)))
		if(!is_free_job_turf(corner))
			continue
		var/obj/machinery/landinglight/light = new(corner)
		light.id = shuttle.id
		light.linked_port = dock
		light.use_power = NO_POWER_USE // There's nothing to plug it into out here.
	for(var/turf/spot AS in with_margin(pad) - pad)
		if(!is_free_job_turf(spot) || (locate(/obj/machinery/landinglight) in spot))
			continue
		var/obj/structure/pad_sign/sign = new(spot)
		sign.desc = "This pad belongs to [owner_name]. The shuttle comes back here when its pilot sends it home."
		var/map_flag = GLOB.faction_to_minimap_flag[faction]
		if(map_flag) // The CLF keeps quiet about its own.
			SSminimaps.add_marker(sign, map_flag, image('icons/UI_icons/map_blips.dmi', null, "pilot", MINIMAP_BLIPS_LAYER))
		return

/obj/structure/pad_sign
	name = "shuttle pad sign"
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "trail_marker"
	anchored = TRUE
	density = FALSE
	resistance_flags = RESIST_ALL

/// The place in the yard with the most of the floor it belongs on. Null if there's no yard, or no room in it.
/datum/base_shuttle/proc/find_yard_pad(obj/docking_port/mobile/shuttle)
	if(!yard)
		return null
	var/most_floor = -1
	for(var/turf/open/site in base_turfs())
		if(!istype(site.loc, yard))
			continue
		var/list/pad = charter_footprint(shuttle, site)
		if(!length(pad) || !fits_in_yard(pad))
			continue
		var/matching = 0
		for(var/turf/spot AS in pad)
			if(istype(spot, yard_floor))
				matching++
		if(matching > most_floor)
			most_floor = matching
			. = site
		CHECK_TICK

/// Whether this part of the yard is clear, with room to walk around the shuttle.
/datum/base_shuttle/proc/fits_in_yard(list/pad)
	for(var/turf/spot AS in pad)
		if(!istype(spot.loc, yard) || !is_free_job_turf(spot, TRUE) || (locate(/mob/living) in spot))
			return FALSE
	for(var/turf/spot AS in with_margin(pad))
		if(!isopenturf(spot) || spot.density)
			return FALSE
	return TRUE

/// The pad and a tile around it.
/datum/base_shuttle/proc/with_margin(list/pad)
	var/turf/first = pad[1]
	var/turf/last = pad[length(pad)]
	return block(locate(first.x - 1, first.y - 1, first.z), locate(last.x + 1, last.y + 1, last.z))

/datum/base_shuttle/proc/base_turfs()
	var/list/base_info = GLOB.outerlands_bases[base]
	var/turf/corner = base_info[1]
	. = list()
	for(var/level in 1 to levels)
		. += block(corner, locate(min(world.maxx, corner.x + base_info[2] - 1), min(world.maxy, corner.y + base_info[3] - 1), corner.z))
		corner = GET_TURF_ABOVE(corner)
		if(!corner)
			return

/// Finds or builds a place for it. Returns where it docks, or null.
/datum/base_shuttle/proc/make_room(obj/docking_port/mobile/shuttle)
	if(needs_deck)
		return build_deck(shuttle)
	. = find_yard_pad(shuttle)
	if(!. && needs_bay)
		. = build_bay(shuttle)
	if(!.)
		. = find_pad(shuttle)

/// Builds a landing deck in the air by one of the base's airlocks.
/datum/base_shuttle/proc/build_deck(obj/docking_port/mobile/shuttle)
	for(var/turf/spot AS in base_turfs())
		var/obj/machinery/door/airlock/external/airlock = locate() in spot
		if(!airlock)
			continue
		for(var/direction in GLOB.cardinals)
			var/turf/outside = get_step(spot, direction)
			var/turf/site = can_build_on(outside) ? find_built_site(shuttle, outside) : null
			if(!site)
				continue
			for(var/turf/air AS in built)
				if(isopenspaceturf(air))
					air.ChangeTurf(/turf/open/floor/mainship/mono, /turf/open/openspace)
			airlock.locked = FALSE
			airlock.update_icon()
			return site
	return null

/// Digs a bay into the rock where the yard's floor ends.
/datum/base_shuttle/proc/build_bay(obj/docking_port/mobile/shuttle)
	var/list/turf/ends = list()
	for(var/turf/spot AS in base_turfs())
		if(!istype(spot, yard_floor) || !istype(spot.loc, yard))
			continue
		for(var/direction in GLOB.cardinals)
			var/turf/outside = get_step(spot, direction)
			if(can_build_on(outside))
				ends += outside
	if(!length(ends))
		return null
	. = find_built_site(shuttle, ends[round(length(ends) / 2) + 1]) // The middle of the lane.
	if(!.)
		return
	for(var/turf/rock AS in built)
		rock.ChangeTurf(yard_floor)

/// Whether the deck or bay can take up this turf: only empty air, floor that's there already, or bare rock.
/datum/base_shuttle/proc/can_build_on(turf/spot)
	if(!spot || spot.loc.type != /area/outerlands)
		return FALSE
	if(needs_bay)
		return istype(spot, /turf/closed/mineral) && !(locate(/obj/structure) in spot)
	return isopenspaceturf(spot) || is_free_job_turf(spot)

/// Where the shuttle has to be so that the room for it touches this turf, and is all on turfs that can be built on.
/// The more the turf is in the middle of a side, the better. Remembers the room in "built".
/datum/base_shuttle/proc/find_built_site(obj/docking_port/mobile/shuttle, turf/outside)
	var/reach = max(shuttle.width, shuttle.height) + 1
	var/shortest = INFINITY
	for(var/turf/site AS in RANGE_TURFS(reach, outside))
		var/list/pad = charter_footprint(shuttle, site)
		if(!length(pad))
			continue
		var/list/room = with_margin(pad)
		if(!(outside in room) || (outside in pad))
			continue
		var/turf/first = pad[1]
		var/turf/last = pad[length(pad)]
		var/distance = abs(outside.x - (first.x + last.x) / 2) + abs(outside.y - (first.y + last.y) / 2)
		if(distance >= shortest)
			continue
		var/in_the_way = FALSE
		for(var/turf/spot AS in room)
			if(!can_build_on(spot))
				in_the_way = TRUE
				break
		if(in_the_way)
			continue
		shortest = distance
		built = room
		built_entrance = outside
		. = site

/// Puts a handrail along every side of the deck that isn't by the airlock.
/datum/base_shuttle/proc/add_rails()
	var/turf/first = built[1]
	var/turf/last = built[length(built)]
	for(var/turf/spot AS in built)
		if(spot.x == first.x && built_entrance.x != first.x)
			add_rail(spot, WEST)
		if(spot.x == last.x && built_entrance.x != last.x)
			add_rail(spot, EAST)
		if(spot.y == first.y && built_entrance.y != first.y)
			add_rail(spot, SOUTH)
		if(spot.y == last.y && built_entrance.y != last.y)
			add_rail(spot, NORTH)

/datum/base_shuttle/proc/add_rail(turf/spot, side)
	var/obj/structure/barricade/handrail/rail = new(spot)
	rail.setDir(side)
	rail.update_appearance(UPDATE_ICON)

/// Walks out from the floor of the base, and takes the first place where the shuttle fits.
/datum/base_shuttle/proc/find_pad(obj/docking_port/mobile/shuttle)
	var/list/seen = list()
	var/list/queue = list()
	for(var/turf/open/floor in base_turfs())
		if(!istype(floor.loc, /area/antag_ship) || isspaceturf(floor) || isopenspaceturf(floor))
			continue
		queue += floor
		seen[floor] = TRUE
	var/indoors = length(queue)
	for(var/index = 1, index <= length(queue) && index <= indoors + PAD_SEARCH_LIMIT, index++)
		var/turf/spot = queue[index]
		if(is_pad_site(shuttle, spot))
			return spot
		var/list/next = list()
		for(var/direction in GLOB.cardinals)
			next += get_step(spot, direction)
		for(var/obj/structure/ladder/ladder in spot)
			next += get_turf(ladder.up)
			next += get_turf(ladder.down)
		if(locate(/obj/structure/stairs) in spot)
			var/turf/upstairs = GET_TURF_ABOVE(spot)
			for(var/direction in GLOB.cardinals)
				next += get_step(upstairs, direction)
		for(var/turf/beside AS in next)
			beside = floor_below(beside)
			if(!beside || seen[beside])
				continue
			seen[beside] = TRUE
			if(!istype(beside, /turf/open/liquid))
				queue += beside
		CHECK_TICK
	return null

/// Where somebody who steps on this ends up, as the tops of ramps are open. Null if they can't, or if there's nothing below.
/datum/base_shuttle/proc/floor_below(turf/spot)
	while(spot && (isopenspaceturf(spot) || isspaceturf(spot)))
		spot = GET_TURF_BELOW(spot)
	return isopenturf(spot) ? spot : null

/// Whether the shuttle fits here, outdoors, with room to walk around it and away from every base.
/datum/base_shuttle/proc/is_pad_site(obj/docking_port/mobile/shuttle, turf/site)
	if(!istype(site.loc, /area/outerlands))
		return FALSE
	var/list/pad = charter_footprint(shuttle, site)
	if(!length(pad))
		return FALSE
	var/turf/first = pad[1]
	var/turf/last = pad[length(pad)]
	if(first.x <= PAD_BASE_GAP + 1 || first.y <= PAD_BASE_GAP + 1 || last.x >= world.maxx - PAD_BASE_GAP || last.y >= world.maxy - PAD_BASE_GAP)
		return FALSE
	for(var/turf/spot AS in block(locate(first.x - PAD_BASE_GAP, first.y - PAD_BASE_GAP, first.z), locate(last.x + PAD_BASE_GAP, last.y + PAD_BASE_GAP, first.z)))
		if(!istype(spot.loc, /area/outerlands))
			return FALSE
	for(var/turf/spot AS in with_margin(pad))
		if(!isopenturf(spot) || isopenspaceturf(spot) || spot.density)
			return FALSE
	return can_land_charter(shuttle, site)

#undef PAD_SEARCH_LIMIT
#undef PAD_BASE_GAP
