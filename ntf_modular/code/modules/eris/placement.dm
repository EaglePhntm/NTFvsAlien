/// Random tiles tried for every thing we want to place
#define PLACEMENT_ATTEMPTS 12
/// Tiles creatures keep from faction bases and spawn points
#define CREATURE_GAP 10
/// Chance for a locker or crate that came with the map to hide roaches, on the ground and on the ship
#define LOCKER_ROACH_CHANCE_GROUND 8
#define LOCKER_ROACH_CHANCE_SHIP 2
/// Chance for one on the ground to hold something scavenged
#define LOCKER_LOOT_CHANCE 8

/// Groups of creatures to find in the wild, by weight. Each is a list of who's in it and how many of them.
GLOBAL_LIST_INIT(wildlife_groups, list(
	"roaches" = 10,
	"roach nest" = 4,
	"spiders" = 4,
	"golems" = 3,
	"termites" = 3,
	"golem burrow" = 2,
	"ameridian golems" = 2,
	"vox tribe" = 3,
	"wurms" = 2,
	"greyson robots" = 3,
	"forgotten robots" = 1,
	"psi monsters" = 1,
	"daskvey followers" = 1,
	"church golems" = 1,
	"carp" = 1,
	"beasts" = 5,
	"herd" = 3,
))

/**
 * Scatters scrap piles and wildlife over the ground map and the outerlands once, when the round loads.
 * It only ever adds things to clear floor. Nothing a mapper placed is moved, replaced or built over.
 */
SUBSYSTEM_DEF(scavenging)
	name = "Scavenging"
	flags = SS_NO_FIRE
	/// How many of each were placed
	var/piles_placed = 0
	var/creatures_placed = 0
	var/lockers_filled = 0

/datum/controller/subsystem/scavenging/Initialize()
	RegisterSignal(SSdcs, COMSIG_GLOB_GAMEMODE_LOADED, PROC_REF(on_gamemode_loaded))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/scavenging/stat_entry(msg)
	msg = "Piles:[piles_placed] Creatures:[creatures_placed] Lockers:[lockers_filled]"
	return ..()

/datum/controller/subsystem/scavenging/proc/on_gamemode_loaded(datum/source)
	SIGNAL_HANDLER
	UnregisterSignal(SSdcs, COMSIG_GLOB_GAMEMODE_LOADED)
	INVOKE_ASYNC(src, PROC_REF(scatter_everywhere))

/datum/controller/subsystem/scavenging/proc/scatter_everywhere()
	for(var/z_level in 1 to world.maxz)
		if(is_outerlands_level(z_level))
			scatter_on_level(z_level, 60, 14)
			if(prob(25))
				place_boss(z_level)
		else if(is_ground_level(z_level))
			scatter_on_level(z_level, 25, 4)

/// Places the given amounts of piles and groups of creatures on one level
/datum/controller/subsystem/scavenging/proc/scatter_on_level(z_level, piles, groups)
	for(var/i in 1 to piles)
		var/turf/pile_turf = find_clear_turf(z_level, TRUE)
		if(!pile_turf)
			continue
		// Large piles block the way, so they only go where there's room to walk around them
		var/spawner_type = (prob(30) && has_room(pile_turf)) ? /obj/effect/spawner/random/scrap/large : /obj/effect/spawner/random/scrap
		new spawner_type(pile_turf)
		piles_placed++
		CHECK_TICK
	for(var/i in 1 to groups)
		var/turf/centre = find_clear_turf(z_level)
		if(centre && is_far_from_people(centre))
			place_group(centre, pickweight(GLOB.wildlife_groups))
		CHECK_TICK

/datum/controller/subsystem/scavenging/proc/place_group(turf/centre, group)
	var/list/breeds
	var/amount
	switch(group)
		if("roaches")
			breeds = GLOB.roach_breeds
			amount = rand(2, 4)
		if("roach nest")
			breeds = GLOB.roach_breeds
			amount = rand(3, 5)
			new /obj/structure/roach_burrow(centre)
		if("spiders")
			breeds = GLOB.spider_breeds
			amount = rand(1, 3)
		if("golems")
			breeds = GLOB.golem_breeds
			amount = rand(1, 3)
		if("termites")
			breeds = GLOB.termite_breeds
			amount = rand(2, 4)
		if("golem burrow")
			new /obj/structure/golem_burrow/heart(centre)
			return
		if("ameridian golems")
			breeds = GLOB.ameridian_breeds
			amount = rand(1, 3)
		if("vox tribe")
			breeds = GLOB.vox_breeds
			amount = rand(3, 5)
		if("wurms")
			breeds = GLOB.wurm_breeds
			amount = rand(1, 3)
		if("greyson robots")
			breeds = GLOB.greyson_breeds
			amount = rand(2, 4)
		if("forgotten robots")
			breeds = GLOB.forgotten_breeds
			amount = rand(1, 3)
		if("psi monsters")
			breeds = GLOB.psi_breeds
			amount = rand(1, 3)
		if("daskvey followers")
			breeds = GLOB.daskvey_breeds
			amount = rand(2, 3)
		if("church golems")
			breeds = GLOB.church_golem_breeds
			amount = rand(1, 2)
		if("carp")
			breeds = GLOB.carp_breeds
			amount = rand(2, 4)
		if("beasts") // Of one kind, or they'd be at each other's throats
			breeds = list(pickweight(GLOB.beast_breeds) = 1)
			amount = rand(1, 2)
		if("herd")
			breeds = list(pickweight(GLOB.herd_breeds) = 1)
			amount = rand(2, 4)
	var/list/spots = list()
	for(var/turf/spot AS in RANGE_TURFS(2, centre))
		if(is_clear_turf(spot))
			spots += spot
	for(var/i in 1 to min(amount, length(spots)))
		var/breed = pickweight(breeds)
		new breed(pick_n_take(spots))
		creatures_placed++

/// Whether the level of wildlife still allows for more
/datum/controller/subsystem/scavenging/proc/has_room_for_more()
	return length(GLOB.eris_wildlife) < WILDLIFE_BREEDING_LIMIT

/// Now and then something big lives out there
/datum/controller/subsystem/scavenging/proc/place_boss(z_level)
	for(var/i in 1 to PLACEMENT_ATTEMPTS)
		var/turf/spot = find_clear_turf(z_level)
		if(!spot || !has_room(spot) || !is_far_from_people(spot))
			continue
		var/boss_type = pickweight(GLOB.wildlife_bosses)
		new boss_type(spot)
		creatures_placed++
		return

/// Returns a random clear floor tile, or null if none turned up. Can prefer tiles against a wall, where junk would gather.
/datum/controller/subsystem/scavenging/proc/find_clear_turf(z_level, prefer_walls = FALSE)
	var/turf/fallback
	for(var/i in 1 to PLACEMENT_ATTEMPTS)
		var/turf/candidate = locate(rand(8, world.maxx - 8), rand(8, world.maxy - 8), z_level)
		if(!is_clear_turf(candidate))
			continue
		if(!prefer_walls)
			return candidate
		for(var/direction in GLOB.cardinals)
			if(isclosedturf(get_step(candidate, direction)))
				return candidate
		fallback = candidate
	return fallback

/// Whether every tile around this one is clear
/datum/controller/subsystem/scavenging/proc/has_room(turf/centre)
	for(var/turf/neighbour AS in RANGE_TURFS(1, centre))
		if(!is_clear_turf(neighbour))
			return FALSE
	return TRUE

/// Whether something can be put here without touching anything that's already there
/datum/controller/subsystem/scavenging/proc/is_clear_turf(turf/candidate)
	if(!isopenturf(candidate) || candidate.density || isspaceturf(candidate) || istype(candidate, /turf/open/liquid) || istype(candidate, /turf/open/openspace))
		return FALSE
	if(SSouterlands_seam.is_covered(candidate))
		return FALSE
	var/area/turf_area = candidate.loc
	// The bases out there belong to someone
	if(is_outerlands_level(candidate.z) && (!istype(turf_area, /area/outerlands) || istype(turf_area, /area/outerlands/seam) || istype(turf_area, /area/outerlands/pass)))
		return FALSE
	if(istype(turf_area, /area/antag_ship))
		return FALSE
	if(turf_area.area_flags & (MARINE_BASE|NEAR_FOB))
		return FALSE
	for(var/atom/movable/occupant AS in candidate)
		if(isobj(occupant) || ismob(occupant))
			return FALSE
	return TRUE

/// Whether this level is the outerlands
/datum/controller/subsystem/scavenging/proc/is_outerlands_level(z_level)
	// Not by its road exits. A map without them would get nothing, and lockers ask before those are ready.
	var/datum/map_config/antag_map = SSmapping.configs?[ANTAG_MAP]
	return antag_map?.map_file == "outerlands.dmm" && SSmapping.level_trait(z_level, ZTRAIT_ANTAG_MAIN_SHIP)

/// Whether creatures can be put here without greeting people at their own door
/datum/controller/subsystem/scavenging/proc/is_far_from_people(turf/candidate)
	for(var/turf/nearby AS in RANGE_TURFS(CREATURE_GAP, candidate))
		if(istype(nearby.loc, /area/antag_ship))
			return FALSE
	for(var/job in GLOB.spawns_by_job)
		for(var/atom/spawn_point AS in GLOB.spawns_by_job[job])
			if(spawn_point.z == candidate.z && get_dist(spawn_point, candidate) <= CREATURE_GAP)
				return FALSE
	return TRUE

// ***************************************
// *********** Lockers
// ***************************************
/obj/structure/closet
	/// Creature types that come out the first time we're opened. They don't exist before that, so nobody hears them coming
	var/list/stowaways

/obj/structure/closet/LateInitialize()
	. = ..()
	add_scavenging_surprise()

/// Lockers and crates that came with the map sometimes hide roaches or scavenged goods
/obj/structure/closet/proc/add_scavenging_surprise()
	if(opened || locked || welded || wall_mounted || istype(get_area(src), /area/antag_ship))
		return
	var/on_ground = is_ground_level(z) || SSscavenging.is_outerlands_level(z)
	if(prob(on_ground ? LOCKER_ROACH_CHANCE_GROUND : LOCKER_ROACH_CHANCE_SHIP))
		stowaways = list()
		for(var/i in 1 to rand(1, 3))
			// On the ship it's only the small ones
			stowaways += on_ground ? pickweight(GLOB.roach_breeds - /mob/living/simple_animal/hostile/eris/roach/fuhrer) : pick(/mob/living/simple_animal/hostile/eris/roach, /mob/living/simple_animal/hostile/eris/roach/roachling)
		SSscavenging.lockers_filled++
	else if(on_ground && prob(LOCKER_LOOT_CHANCE))
		var/loot_type = pick(/obj/effect/spawner/random/makeshift_tool, /obj/effect/spawner/random/gun_part, /obj/effect/spawner/random/gun_frame, /obj/item/gun_part, /obj/item/armor_part, /obj/item/duct_tape)
		new loot_type(src)
		SSscavenging.lockers_filled++

/obj/structure/closet/bodybag/add_scavenging_surprise()
	return

/obj/structure/closet/dump_contents()
	. = ..()
	if(!stowaways)
		return
	var/list/coming_out = stowaways
	stowaways = null
	visible_message(span_danger("Something crawls out of [src]!"))
	playsound(src, 'ntf_modular/sound/eris/insect_battle_screeching.ogg', 40, TRUE)
	for(var/stowaway_type in coming_out)
		new stowaway_type(drop_location())

#undef PLACEMENT_ATTEMPTS
#undef CREATURE_GAP
#undef LOCKER_ROACH_CHANCE_GROUND
#undef LOCKER_ROACH_CHANCE_SHIP
#undef LOCKER_LOOT_CHANCE
