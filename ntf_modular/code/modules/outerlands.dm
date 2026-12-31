/*
 * Outerlands: a map outside the ground map, for modes with MODE_2_OUTERLANDS_TRAVEL.
 * There's a way over land if the ground map got a tunnel to the mountain pass (outerlands_seam.dm). Then staying within a few tiles
 * of the map's edge, or using an outerlands exit, leads to the pass by rope. Or a mapper placed entrances: then the ropes lead to those.
 * Without either, like on a station, people need a shuttle. Every base has one (shuttle/base_shuttles.dm).
 *
 * For mappers:
 * - The road at the northern edge of outerlands.dmm is the way out. People walk from it into the mountain pass.
 * - /obj/structure/outerlands_exit, in outerlands.dmm, is a trail marker with ropes that lead to the pass. It's optional,
 *   but ground maps with placed entrances need one, or nobody can get back to them.
 * - /obj/effect/landmark/outerlands_arrival, in outerlands.dmm, is an entrance to the outerlands.
 * - /obj/effect/landmark/ground_arrival, on a ground map, is an entrance back into it. People can only pick sides that have one.
 *   For both, dir is the side of the ground map it's for. A side without any in the outerlands uses all of them.
 *   Placed entrances always win, even over the mountain pass. Without them, the game settles on a clear spot away from bases.
 * - /obj/effect/spawner/modularmap/outerlands/... places one of the bases, with its bottom left corner on the marker.
 *   The bases are in _maps/modularmaps/outerlands. The SOM ship, the cult's church (clf_base) and the CLF base (clf_cell) have two levels, and use the marker's level and the one above.
 *   The CLF's hideout is the lower level. The upper one is the street above it, where their van is parked.
 */

/area/outerlands
	name = "Outerlands"
	icon_state = "green"
	always_unpowered = TRUE
	power_light = FALSE
	power_equip = FALSE
	power_environ = FALSE
	outside = TRUE
	ceiling = CEILING_NONE
	area_flags = NO_DROPPOD
	ambience = list('sound/ambience/ambimine.ogg')

/area/outerlands/underground
	name = "Outerlands Underground"
	icon_state = "cave"
	outside = FALSE
	ceiling = CEILING_DEEP_UNDERGROUND
	minimap_color = MINIMAP_AREA_CAVES

// Rooms of the CLF base.
/area/antag_ship/clf_base/armory
	name = "CLF Base Armory"
	minimap_color = MINIMAP_AREA_SEC_CAVE

/area/antag_ship/clf_base/bathroom
	name = "CLF Base Bathrooms"

/area/antag_ship/clf_base/hallways/inside
	name = "CLF Base Hallways"

/area/antag_ship/clf_base/hallways/outside
	name = "CLF Base Yard"

/area/antag_ship/clf_base/kitchen
	name = "CLF Base Kitchen"

/area/antag_ship/clf_base/lounge
	name = "CLF Base Lounge"

/area/antag_ship/clf_base/medbay
	name = "CLF Base Clinic"
	minimap_color = MINIMAP_AREA_MEDBAY_CAVE

/area/antag_ship/clf_base/prison
	name = "CLF Base Lock-up"
	minimap_color = MINIMAP_AREA_SEC_CAVE

/area/antag_ship/clf_base/reedroom
	name = "CLF Base Underground"

/area/antag_ship/clf_base/requisition
	name = "CLF Base Requisitions"
	minimap_color = MINIMAP_AREA_REQ_CAVE

/area/antag_ship/clf_base/sleeproom
	name = "CLF Base Dormitories"

/area/antag_ship/clf_base/techroom
	name = "CLF Base Engineering"
	minimap_color = MINIMAP_AREA_ENGI_CAVE

/// How close to the edge of the map you have to be, in tiles.
#define EDGE_DISTANCE 5
#define TRAVEL_TIME (8 SECONDS)
#define RAPPEL_TIME (1.5 SECONDS)
/// How far from any base or defences people land, in tiles.
#define LANDING_GAP 8
/// How many clear spots to check for that. Checking one is slow.
#define LANDING_TRIES 100
/// How far from an outerlands exit they can land.
#define LANDING_RANGE 12

GLOBAL_LIST_EMPTY(outerlands_exits)
GLOBAL_LIST_EMPTY(outerlands_arrivals)
GLOBAL_LIST_EMPTY(ground_arrivals)

SUBSYSTEM_DEF(outerlands)
	name = "Outerlands Travel"
	wait = 1 SECONDS
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	var/ground_z
	/// The furthest open turfs of the ground map in each direction: dir -> x or y.
	var/list/edges
	/// Everyone seen so far: mob -> when they leave, 0 if they have to step away from the edge first, or null if they aren't by it.
	var/list/travellers = list()
	/// The entrance that was settled on for each side without a placed one: "ground" or "outer" and the dir -> turf.
	var/list/entrances = list()
	/// The end of the outerlands' road.
	var/turf/road_end

/datum/controller/subsystem/outerlands/stat_entry(msg)
	msg = "Travellers:[length(travellers)]"
	return ..()

/datum/controller/subsystem/outerlands/fire(resumed)
	if(!(SSticker.mode.round_type_flags2 & MODE_2_OUTERLANDS_TRAVEL) || !length(ways_out()) || !has_way_over_land())
		return
	if(!edges)
		find_edges()
	for(var/mob/living/traveller in GLOB.player_list)
		check_traveller(traveller)

/// Where people leave the outerlands from: the trail markers, or the end of the road if there aren't any. Empty without an outerlands map.
/datum/controller/subsystem/outerlands/proc/ways_out()
	. = list()
	for(var/obj/structure/outerlands_exit/way AS in GLOB.outerlands_exits)
		. += get_turf(way)
	if(length(.))
		return
	var/area/outerlands/land = GLOB.areas_by_type[/area/outerlands]
	if(!road_end && land)
		for(var/z in SSmapping.levels_by_trait(ZTRAIT_ANTAG_MAIN_SHIP)) // The lowest one is the ground. The caves below it are an area of their own.
			if(length(land.get_turfs_by_zlevel(z)))
				road_end = locate(SSouterlands_seam.road_x, world.maxy - 1, z)
				break
	if(road_end)
		. += road_end

/// Whether people can get to this map and back without a shuttle.
/datum/controller/subsystem/outerlands/proc/has_way_over_land()
	if(isnull(SSouterlands_seam.ready)) // Not built yet.
		return SSouterlands_seam.building || SSouterlands_seam.laid_out || length(GLOB.ground_arrivals)
	return SSouterlands_seam.ready || SSouterlands_seam.building || length(GLOB.ground_arrivals)

/// Works out where the ground map ends. Rock and space at the sides don't count.
/datum/controller/subsystem/outerlands/proc/find_edges()
	edges = list("[NORTH]" = 1, "[EAST]" = 1, "[SOUTH]" = world.maxy, "[WEST]" = world.maxx)
	ground_z = SSmapping.levels_by_trait(ZTRAIT_GROUND)[1]
	for(var/turf/open/spot in Z_TURFS(ground_z))
		if(isspaceturf(spot))
			continue
		edges["[NORTH]"] = max(edges["[NORTH]"], spot.y)
		edges["[EAST]"] = max(edges["[EAST]"], spot.x)
		edges["[SOUTH]"] = min(edges["[SOUTH]"], spot.y)
		edges["[WEST]"] = min(edges["[WEST]"], spot.x)

/// The edge of the map this turf is next to, or 0.
/datum/controller/subsystem/outerlands/proc/edge_near(turf/spot)
	if(!spot || spot.z != ground_z)
		return 0
	if(edges["[NORTH]"] - spot.y < EDGE_DISTANCE)
		return NORTH
	if(spot.y - edges["[SOUTH]"] < EDGE_DISTANCE)
		return SOUTH
	if(edges["[EAST]"] - spot.x < EDGE_DISTANCE)
		return EAST
	if(spot.x - edges["[WEST]"] < EDGE_DISTANCE)
		return WEST
	return 0

/datum/controller/subsystem/outerlands/proc/check_traveller(mob/living/traveller)
	var/edge = isturf(traveller.loc) && traveller.stat == CONSCIOUS ? edge_near(traveller.loc) : 0
	if(!edge)
		if(travellers[traveller])
			to_chat(traveller, span_notice("You turn back from the edge of the area."))
		if(!(traveller in travellers))
			RegisterSignal(traveller, COMSIG_QDELETING, PROC_REF(stop_tracking), override = TRUE)
		travellers[traveller] = null // The next time they reach the edge, they mean to.
		return
	if(!(traveller in travellers))
		travellers[traveller] = 0 // They spawned or came back here.
		RegisterSignal(traveller, COMSIG_QDELETING, PROC_REF(stop_tracking), override = TRUE)
		return
	if(isnull(travellers[traveller]))
		travellers[traveller] = world.time + TRAVEL_TIME
		to_chat(traveller, span_userdanger("You're at the edge of the area. Stay here for [TRAVEL_TIME / (1 SECONDS)] seconds to head [dir2text(edge)] into the outerlands."))
		return
	if(travellers[traveller] && world.time >= travellers[traveller])
		travellers[traveller] = 0
		INVOKE_ASYNC(src, PROC_REF(leave_ground), traveller, edge)

/datum/controller/subsystem/outerlands/proc/stop_tracking(mob/living/traveller)
	SIGNAL_HANDLER
	UnregisterSignal(traveller, COMSIG_QDELETING)
	travellers -= traveller

/datum/controller/subsystem/outerlands/proc/leave_ground(mob/living/traveller, edge)
	var/turf/arrival = find_arrival(edge, traveller.x)
	if(!arrival)
		return FALSE
	log_game("[key_name(traveller)] travelled to the outerlands from [AREACOORD(traveller)].")
	return rappel_travel(traveller, arrival)

/// Where someone who left by this edge arrives.
/datum/controller/subsystem/outerlands/proc/find_arrival(edge, near_x)
	var/turf/placed = placed_entrance(GLOB.outerlands_arrivals, edge) || placed_entrance(GLOB.outerlands_arrivals)
	if(placed)
		return placed
	var/list/ways = ways_out()
	if(!length(ways))
		return null
	var/list/spots = list()
	for(var/turf/way AS in ways)
		for(var/turf/open/spot in RANGE_TURFS(LANDING_RANGE, way))
			if(istype(spot.loc, /area/outerlands))
				spots += spot
	return settle_entrance("outer[edge]", spots) || find_landing_near(pick(ways))

/// A clear spot at a placed entrance, for one side or for any. Null if there isn't one.
/datum/controller/subsystem/outerlands/proc/placed_entrance(list/placed, edge)
	var/list/matching = list()
	for(var/obj/effect/landmark/entrance AS in placed)
		if(!edge || entrance.dir == edge)
			matching += entrance
	return length(matching) ? find_landing_near(get_turf(pick(matching))) : null

/// Picks a safe one of these spots and keeps using it for as long as it stays safe. If it finds none, a clear one has to do, outdoors if possible.
/datum/controller/subsystem/outerlands/proc/settle_entrance(key, list/spots)
	var/turf/settled = entrances[key]
	if(settled && is_safe_place(settled)) // Somebody may still be standing there.
		return find_landing_near(settled)
	var/tries = LANDING_TRIES
	var/turf/clear
	var/turf/outdoors
	for(var/turf/spot AS in shuffle(spots))
		if(!isopenturf(spot) || !can_land_on(spot))
			continue
		clear ||= spot
		var/area/place = spot.loc
		if(!place.outside)
			continue
		outdoors ||= spot
		if(is_safe_place(spot))
			entrances[key] = spot
			return spot
		if(!--tries)
			break
	entrances["unsafe [key]"] ||= outdoors || clear
	return entrances["unsafe [key]"] && find_landing_near(entrances["unsafe [key]"])

/// TRUE outdoors, away from bases and from defences people put up.
/datum/controller/subsystem/outerlands/proc/is_safe_place(turf/spot)
	var/area/outside_area = spot.loc
	if(!outside_area.outside)
		return FALSE
	for(var/turf/nearby AS in RANGE_TURFS(LANDING_GAP, spot))
		if(istype(nearby.loc, /area/antag_ship))
			return FALSE
		for(var/obj/thing in nearby)
			if(istype(thing, /obj/structure/barricade/handrail) || istype(thing, /obj/structure/barricade/guardrail) || istype(thing, /obj/structure/barricade/railing))
				continue // Part of the scenery.
			if(istype(thing, /obj/structure/barricade) || istype(thing, /obj/machinery/deployable/mounted/sentry) || istype(thing, /obj/structure/xeno/silo))
				return FALSE
	return TRUE

/// Brings someone back to a clear spot by this edge of the ground map. Returns FALSE if there isn't one.
/datum/controller/subsystem/outerlands/proc/return_to_ground(mob/living/traveller, edge)
	if(!edges)
		find_edges()
	var/turf/landing = placed_entrance(GLOB.ground_arrivals, edge)
	if(!landing && !length(GLOB.ground_arrivals))
		landing = settle_entrance("ground[edge]", edge_turfs(edge))
	if(!landing)
		return FALSE
	travellers[traveller] = 0 // Don't send them straight back.
	RegisterSignal(traveller, COMSIG_QDELETING, PROC_REF(stop_tracking), override = TRUE)
	log_game("[key_name(traveller)] came back from the outerlands by the [dir2text(edge)] edge.")
	return rappel_travel(traveller, landing)

/datum/controller/subsystem/outerlands/proc/edge_turfs(edge)
	var/west = edges["[WEST]"]
	var/east = edges["[EAST]"]
	var/south = edges["[SOUTH]"]
	var/north = edges["[NORTH]"]
	switch(edge)
		if(NORTH)
			south = north - EDGE_DISTANCE + 1
		if(SOUTH)
			north = south + EDGE_DISTANCE - 1
		if(EAST)
			west = east - EDGE_DISTANCE + 1
		if(WEST)
			east = west + EDGE_DISTANCE - 1
	return block(locate(west, south, ground_z), locate(east, north, ground_z))

/datum/controller/subsystem/outerlands/proc/can_land_on(turf/open/spot)
	if(isspaceturf(spot) || isopenspaceturf(spot) || istype(spot, /turf/open/liquid) || istype(spot.loc, /area/shuttle))
		return FALSE
	return !is_blocked_turf(spot)

/datum/controller/subsystem/outerlands/proc/find_landing_near(turf/center)
	var/list/landings = list()
	for(var/turf/open/spot in RANGE_TURFS(2, center))
		if(spot != center && can_land_on(spot))
			landings += spot
	if(can_land_on(center) || !length(landings))
		return center
	return pick(landings)

/// Climbs away on a rope and comes down on another at the destination, along with whatever they're pulling or riding.
/proc/rappel_travel(mob/living/traveller, turf/destination)
	if(!destination || QDELETED(traveller) || traveller.notransform)
		return FALSE
	var/list/group = traveller.get_z_move_affected(ZMOVE_ALLOW_BUCKLED|ZMOVE_INCLUDE_PULLED)
	var/atom/movable/pulled = traveller.pulling
	for(var/mob/living/member in group)
		member.notransform = TRUE
	show_rappel_rope(get_turf(traveller))
	for(var/atom/movable/member AS in group)
		animate(member, pixel_z = member.pixel_z + 96, alpha = 0, time = RAPPEL_TIME, easing = SINE_EASING|EASE_IN)
	sleep(RAPPEL_TIME)
	if(!QDELETED(traveller))
		show_rappel_rope(destination)
	for(var/atom/movable/member AS in group)
		if(QDELETED(member))
			continue
		member.forceMove(destination)
		animate(member, pixel_z = member.pixel_z - 96, alpha = initial(member.alpha), time = RAPPEL_TIME, easing = SINE_EASING|EASE_OUT)
	sleep(RAPPEL_TIME)
	for(var/mob/living/member in group)
		if(!QDELETED(member))
			member.notransform = FALSE
	if(!QDELETED(traveller) && !QDELETED(pulled) && !traveller.pulling)
		usr = traveller // Nothing can be pulled without one.
		traveller.start_pulling(pulled)
	return !QDELETED(traveller)

/proc/show_rappel_rope(turf/spot)
	var/obj/effect/temp_visual/travel_rope/rope = new(spot)
	flick("rope_deploy", rope)
	playsound(spot, 'sound/effects/rappel.ogg', 50, TRUE)

/obj/effect/temp_visual/travel_rope
	name = "rope"
	icon = 'icons/obj/structures/prop/mainship.dmi'
	icon_state = "rope"
	layer = ABOVE_MOB_LAYER
	duration = RAPPEL_TIME + 0.5 SECONDS
	randomdir = FALSE

// ---- Coming back ----

/// An entrance to the outerlands. See the top of this file.
/obj/effect/landmark/outerlands_arrival
	name = "entrance to the outerlands"
	icon_state = "x2"

/obj/effect/landmark/outerlands_arrival/Initialize(mapload)
	. = ..()
	GLOB.outerlands_arrivals += src

/obj/effect/landmark/outerlands_arrival/Destroy()
	GLOB.outerlands_arrivals -= src
	return ..()

/// An entrance from the outerlands back into a ground map. See the top of this file.
/obj/effect/landmark/ground_arrival
	name = "entrance from the outerlands"
	icon_state = "x2"

/obj/effect/landmark/ground_arrival/Initialize(mapload)
	. = ..()
	GLOB.ground_arrivals += src

/obj/effect/landmark/ground_arrival/Destroy()
	GLOB.ground_arrivals -= src
	return ..()

/obj/structure/outerlands_exit
	name = "trail marker"
	desc = "Ropes and a signpost, left by whoever came this way first."
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "trail_marker"
	anchored = TRUE
	density = FALSE
	resistance_flags = RESIST_ALL

/obj/structure/outerlands_exit/Initialize(mapload)
	. = ..()
	GLOB.outerlands_exits += src
	SSminimaps.add_marker(src, MINIMAP_FLAG_ALL, image('icons/UI_icons/map_blips.dmi', null, "rappel", MINIMAP_BLIPS_LAYER))

/obj/structure/outerlands_exit/Destroy()
	GLOB.outerlands_exits -= src
	return ..()

/obj/structure/outerlands_exit/attack_hand(mob/living/user)
	. = ..()
	if(!.)
		leave(user)

/obj/structure/outerlands_exit/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	leave(xeno_attacker)

/obj/structure/outerlands_exit/proc/leave(mob/living/user)
	if(!SSouterlands.has_way_over_land())
		to_chat(user, span_warning("The trail ends here. The colony can't be reached on foot, so you need a shuttle."))
		return
	if(user.do_actions)
		return
	var/list/choices = list("North" = NORTH, "East" = EAST, "South" = SOUTH, "West" = WEST)
	if(length(GLOB.ground_arrivals)) // Only the sides with a placed entrance.
		for(var/side in choices)
			if(!SSouterlands.placed_entrance(GLOB.ground_arrivals, choices[side]))
				choices -= side
	var/choice = tgui_input_list(user, "Which side of the area do you want to come back to?", "Head Back", choices)
	if(!choice || !Adjacent(user) || user.incapacitated())
		return
	travel_back(user, choices[choice])

/obj/structure/outerlands_exit/proc/travel_back(mob/living/user, edge)
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return FALSE
	if(!SSouterlands.return_to_ground(user, edge))
		to_chat(user, span_warning("There's no way in from the [dir2text(edge)]. Try another side."))
		return FALSE
	return TRUE

// ---- Bases to place ----

/datum/map_template/modular/outerlands
	mappath = "_maps/modularmaps/outerlands"
	keepcentered = FALSE

/obj/effect/spawner/modularmap/outerlands
	name = "outerlands base"

#define OUTERLANDS_BASE(base, w, h) \
/datum/map_template/modular/outerlands/##base { \
	name = #base; \
	mappath = "_maps/modularmaps/outerlands/" + #base + ".dmm"; \
	modular_id = "outerlands_" + #base; \
	template_width = w; \
	template_height = h; \
} \
/obj/effect/spawner/modularmap/outerlands/##base { \
	name = #base; \
	mapid = "outerlands_" + #base; \
	spawner_width = w; \
	spawner_height = h; \
}

OUTERLANDS_BASE(som_ship, 75, 36)
OUTERLANDS_BASE(vsd_ship, 26, 43)
OUTERLANDS_BASE(icc_base, 57, 51)
OUTERLANDS_BASE(coe_base, 48, 59)
OUTERLANDS_BASE(clf_cell, 40, 35)
OUTERLANDS_BASE(ntf_lz, 59, 48)

#undef OUTERLANDS_BASE
#undef EDGE_DISTANCE
#undef TRAVEL_TIME
#undef RAPPEL_TIME
#undef LANDING_GAP
#undef LANDING_RANGE
#undef LANDING_TRIES

/// Both the outerlands and the base on top of it can bring a ladder for the same tile, and only one of them would lead anywhere.
/obj/structure/ladder/LateInitialize()
	for(var/obj/structure/ladder/other in loc)
		if(other != src && other.type == type && type == /obj/structure/ladder)
			qdel(other)
	return ..()
