/*
 * Things to find, fight over and earn from in the outerlands. All placed at round start, so nothing here has to be mapped:
 * - Phoron wells, intel computers and dig sites, added until there are enough of each. Ones placed on the map count.
 * - Caverns under the map, with ladders down. Only while its lowest level is still plain rock.
 * - Ore in the rock, for whoever digs through it.
 * - Classified files (an event): crack the case, then sell the disk or feed it to a silo. The faction it belongs to is fined, unless they sell it themselves.
 */

/// How many of each there should be.
#define OUTER_WELLS 2
#define OUTER_PLATINUM_WELLS 3
#define OUTER_COMPUTERS 3
#define OUTER_DIG_SITES 10
#define CAVERN_LADDERS 5
/// The least distance between two of these.
#define SITE_SPACING 25
/// How much rock is left between the caverns and a base on their level.
#define CAVERN_BASE_GAP 4
/// How far they are from any base.
#define BASE_SPACING 8
/// The chance of ore in rock that's dug through.
#define ROCK_ORE_CHANCE 15
#define FILES_VALUE 250
#define FILES_FINE 300
#define FILES_CRACK_TIME (30 SECONDS)
#define FILES_STAY (20 MINUTES)

// ---- Placing ----

/datum/controller/subsystem/colony_jobs
	/// The outerlands' open turfs that can be walked to from a way out.
	var/list/outer_turfs = list()
	/// Where things worth fighting over are in the outerlands.
	var/list/outer_sites = list()

/datum/controller/subsystem/colony_jobs/start_jobs()
	. = ..()
	if(running)
		set_up_outerlands()

/datum/controller/subsystem/colony_jobs/proc/set_up_outerlands()
	if(!length(GLOB.outerlands_exits))
		return
	var/outer_z = world.maxz
	for(var/obj/structure/outerlands_exit/way AS in GLOB.outerlands_exits) // Some are on the open level above.
		outer_z = min(outer_z, way.z)
	find_outer_turfs(outer_z)

	var/list/wells = list()
	var/list/platinum_wells = list()
	for(var/obj/machinery/miner/well AS in GLOB.miner_list)
		if(well.z != outer_z)
			continue
		if(well.is_platinum())
			platinum_wells += well
		else
			wells += well
	var/list/computers = list()
	for(var/obj/machinery/computer/intel_computer/computer AS in GLOB.intel_computers)
		if(computer.z == outer_z)
			computers += computer
	var/list/dig_sites = list()
	for(var/obj/effect/landmark/excavation_site_spawner/site AS in SSexcavation.excavation_site_spawners + SSexcavation.active_spawners)
		if(site.z == outer_z)
			dig_sites += site
	for(var/atom/placed AS in wells + platinum_wells + computers + dig_sites)
		outer_sites += get_turf(placed)

	place_outer_sites(/obj/machinery/miner/damaged/platinum, OUTER_PLATINUM_WELLS - length(platinum_wells))
	place_outer_sites(/obj/machinery/miner/damaged, OUTER_WELLS - length(wells))
	place_outer_sites(/obj/machinery/computer/intel_computer/outerlands, OUTER_COMPUTERS - length(computers))
	place_outer_sites(/obj/effect/landmark/excavation_site_spawner, OUTER_DIG_SITES - length(dig_sites))
	place_cavern_ladders(outer_z)

/// Spreads out from the ways out over everything that can be walked on.
/datum/controller/subsystem/colony_jobs/proc/find_outer_turfs(outer_z)
	var/list/seen = list()
	var/list/queue = list()
	for(var/obj/structure/outerlands_exit/way AS in GLOB.outerlands_exits)
		if(way.z == outer_z)
			queue += get_turf(way)
			seen[get_turf(way)] = TRUE
	for(var/index = 1, index <= length(queue), index++)
		var/turf/spot = queue[index]
		if(spot.loc.type == /area/outerlands)
			outer_turfs += spot
		for(var/direction in GLOB.cardinals)
			var/turf/beside = get_step(spot, direction)
			if(!beside || seen[beside])
				continue
			seen[beside] = TRUE
			if(isopenturf(beside) && !isspaceturf(beside) && !isopenspaceturf(beside) && !istype(beside, /turf/open/liquid))
				queue += beside
		CHECK_TICK

/datum/controller/subsystem/colony_jobs/proc/place_outer_sites(site_type, amount)
	for(var/i in 1 to amount)
		var/turf/spot = find_ground_turf(CALLBACK(src, PROC_REF(is_outer_site)), outer_turfs, thorough = TRUE)
		if(!spot)
			return
		new site_type(spot)
		outer_sites += spot

/// TRUE for a clear spot away from bases and from the other sites.
/datum/controller/subsystem/colony_jobs/proc/is_outer_site(turf/candidate)
	for(var/turf/site AS in outer_sites)
		if(get_dist(site, candidate) < SITE_SPACING)
			return FALSE
	for(var/turf/beside AS in RANGE_TURFS(1, candidate))
		if(beside != candidate && !is_free_job_turf(beside))
			return FALSE
	for(var/turf/nearby AS in RANGE_TURFS(BASE_SPACING, candidate))
		if(!istype(nearby.loc, /area/outerlands))
			return FALSE
	return TRUE

/// There's no power out here, so this one brings its own.
/obj/machinery/computer/intel_computer/outerlands
	desc = "A field terminal with its own battery, left behind by some survey. NTC Intel division will occasionally request remote data retrieval from these computers."
	use_power = NO_POWER_USE

/obj/machinery/computer/intel_computer/outerlands/powered(chan)
	return TRUE

// ---- Caverns ----

/datum/controller/subsystem/mapping
	/// The level of the caverns under the outerlands, if they were made.
	var/cavern_z

/datum/controller/subsystem/mapping/loadWorld()
	. = ..()
	carve_caverns()

/// Makes tunnels and old sewer lines while the maps load. They keep clear of bases, and of the whole level once anything else is mapped on it.
/datum/controller/subsystem/mapping/proc/carve_caverns()
	var/list/outer_levels = levels_by_trait(ZTRAIT_ANTAG_MAIN_SHIP)
	if(length(outer_levels) < 2)
		return
	var/lowest = outer_levels[1]
	var/list/keep_clear = list()
	for(var/turf/spot AS in Z_TURFS(lowest))
		var/obj/effect/spawner/modularmap/marker = locate() in spot // The bases themselves load later.
		if(marker)
			for(var/turf/covered AS in block(locate(max(1, spot.x - CAVERN_BASE_GAP), max(1, spot.y - CAVERN_BASE_GAP), lowest), locate(min(world.maxx, spot.x + marker.spawner_width + CAVERN_BASE_GAP), min(world.maxy, spot.y + marker.spawner_height + CAVERN_BASE_GAP), lowest)))
				keep_clear[covered] = TRUE
	for(var/turf/spot AS in Z_TURFS(lowest))
		if(!keep_clear[spot] && (spot.type != /turf/closed/mineral || spot.loc.type != /area/outerlands/underground || length(spot.contents)))
			return
	var/list/layout = mineshaft_layout(world.maxx, world.maxy, world.maxx * world.maxy / 2)
	for(var/index in 1 to length(layout))
		var/kind = layout[index]
		if(!kind) // Rock.
			continue
		var/turf/spot = locate((index - 1) % world.maxx + 1, round((index - 1) / world.maxx) + 1, lowest)
		if(keep_clear[spot])
			continue
		if(kind == 1)
			new /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft(spot)
		else
			new /turf/open/floor/plating/mine_sewer(spot)
		CHECK_TICK
	cavern_z = lowest

/datum/controller/subsystem/colony_jobs/proc/place_cavern_ladders(outer_z)
	if(!SSmapping.cavern_z || SSmapping.cavern_z != outer_z - 1)
		return
	var/list/ladders = list()
	for(var/i in 1 to CAVERN_LADDERS)
		var/turf/spot = find_ground_turf(CALLBACK(src, PROC_REF(is_cavern_entrance), ladders), outer_turfs, attempts = 2000, thorough = TRUE)
		if(!spot)
			return
		ladders += spot
		var/obj/structure/ladder/mineshaft/bottom = new(locate(spot.x, spot.y, SSmapping.cavern_z))
		var/obj/structure/ladder/mineshaft/top = new(spot, null, bottom)
		for(var/obj/structure/ladder/mineshaft/ladder in list(top, bottom))
			ladder.name = "cavern entrance"
			ladder.desc = "A ladder in a natural shaft, between the outerlands and the caverns below."
			ladder.permanent = TRUE
		mark_colony_job(top, "ladder")

/// TRUE over an open bit of the caverns, away from the other entrances.
/datum/controller/subsystem/colony_jobs/proc/is_cavern_entrance(list/ladders, turf/candidate)
	if(!isopenturf(locate(candidate.x, candidate.y, SSmapping.cavern_z)))
		return FALSE
	for(var/turf/ladder AS in ladders)
		if(get_dist(ladder, candidate) < SITE_SPACING)
			return FALSE
	return TRUE

// ---- Ore in rock ----

/// Drops ore now and then where rock was dug through. Rock in the mine already knows what's in it.
/proc/maybe_drop_rock_ore(turf/spot)
	drop_mined_ore(spot, prob(ROCK_ORE_CHANCE) ? pickweight(GLOB.geo_major_ore_weights) : null)

/turf/closed/mineral/plasmacutter_act(mob/user, obj/item/tool)
	var/has_own_ore = istype(src, /turf/closed/mineral/smooth/mineshaft)
	var/turf/spot = locate(x, y, z)
	. = ..()
	if(. && !has_own_ore)
		maybe_drop_rock_ore(spot)

/// In the outerlands a pickaxe gets through rock too.
/turf/closed/mineral/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	if(. || !istype(loc, /area/outerlands) || !istype(I, /obj/item/tool/pickaxe) || isplasmacutter(I) || user.do_actions)
		return
	if(istype(src, /turf/closed/mineral/smooth/mineshaft) || (resistance_flags & INDESTRUCTIBLE))
		return
	if(x <= 2 || y <= 2 || x >= world.maxx - 1 || y >= world.maxy - 1)
		balloon_alert(user, "too hard")
		return
	for(var/turf/beside AS in RANGE_TURFS(1, src)) // Bases dug into the rock keep their walls.
		if(!istype(beside.loc, /area/outerlands))
			balloon_alert(user, "too hard")
			return
	var/obj/item/tool/pickaxe/pickaxe = I
	playsound(src, pickaxe.drill_sound, 25, TRUE)
	if(!do_after(user, pickaxe.digspeed, NONE, src, BUSY_ICON_BUILD) || !istype(src, /turf/closed/mineral))
		return TRUE
	var/turf/spot = ChangeTurf(open_turf_type)
	maybe_drop_rock_ore(spot)
	return TRUE

// ---- Classified files ----

GLOBAL_DATUM(classified_case, /obj/structure/classified_case)

/datum/round_event_control/classified_files
	name = "Classified files"
	typepath = /datum/round_event/classified_files
	weight = 200 // The intel computers have 432.
	earliest_start = 20 MINUTES
	min_players = 2
	gamemode_whitelist = list("Secret of Life - Main", "Secret of Life - Classic", "Secret of Life - Faction Bloat")

/datum/round_event_control/classified_files/can_spawn_event(players_amt, gamemode, force = FALSE)
	return ..() && length(SScolony_jobs.outer_turfs) && !GLOB.classified_case

/datum/round_event/classified_files/start()
	var/list/owners = list()
	for(var/faction in list(FACTION_TERRAGOV, FACTION_SOM))
		if(get_department_fund(faction, COMMAND_DEPARTMENT))
			owners += faction
	if(!length(owners) || GLOB.classified_case)
		return
	var/turf/spot = SScolony_jobs.find_ground_turf(CALLBACK(SScolony_jobs, TYPE_PROC_REF(/datum/controller/subsystem/colony_jobs, is_files_spot)), SScolony_jobs.outer_turfs, thorough = TRUE)
	if(spot)
		new /obj/structure/classified_case(spot, pick(owners))

/// TRUE for a clear spot away from bases.
/datum/controller/subsystem/colony_jobs/proc/is_files_spot(turf/candidate)
	for(var/turf/nearby AS in RANGE_TURFS(BASE_SPACING, candidate))
		if(!istype(nearby.loc, /area/outerlands))
			return FALSE
	return TRUE

/// Lost by a courier. Whoever gets it open first gets a disk out of it, and nobody does once its lock wipes it.
/obj/structure/classified_case
	name = "courier case"
	desc = "A locked case of classified files."
	icon = 'icons/obj/structures/crates.dmi'
	icon_state = "case_small"
	anchored = TRUE
	resistance_flags = RESIST_ALL
	/// The faction the files belong to.
	var/owner

/obj/structure/classified_case/Initialize(mapload, new_owner)
	. = ..()
	owner = new_owner
	GLOB.classified_case = src
	SSminimaps.add_marker(src, MINIMAP_FLAG_ALL, image('ntf_modular/icons/UI_icons/map_blips.dmi', null, "intel_off", MINIMAP_BLIPS_LAYER))
	addtimer(CALLBACK(src, PROC_REF(wipe)), FILES_STAY)
	var/place = "the outerlands ([x], [y])"
	minor_announce("An Auxiliary IO has lost a case of classified [owner] files in [place]. Its lock wipes it in [DisplayTimeText(FILES_STAY)]. The files will sell on any export pad, and [owner] will be fined if anyone else sells them.", title = "Intel Division")
	xeno_message("The talls have lost something precious in [place]. We could take it from them.", size = 3)

/obj/structure/classified_case/Destroy()
	SSminimaps.remove_marker(src)
	if(GLOB.classified_case == src)
		GLOB.classified_case = null
	return ..()

/obj/structure/classified_case/examine(mob/user)
	. = ..()
	. += span_notice("It belongs to [owner]. It would take [DisplayTimeText(FILES_CRACK_TIME)] to get it open.")

/obj/structure/classified_case/attack_hand(mob/living/user)
	. = ..()
	if(!.)
		crack(user)

/obj/structure/classified_case/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	crack(xeno_attacker)

/obj/structure/classified_case/proc/crack(mob/living/user)
	if(user.do_actions)
		return
	user.visible_message(span_warning("[user] starts to force [src] open!"), span_notice("You start to force [src] open."))
	if(!do_after(user, FILES_CRACK_TIME, NONE, src, BUSY_ICON_HOSTILE) || QDELETED(src))
		return
	var/obj/item/disk/intel_disk/classified/files = new(loc, FILES_VALUE, 0, owner, get_area(src), 0)
	user.put_in_hands(files)
	playsound(src, 'sound/machines/ding.ogg', 25)
	minor_announce("The lost [owner] files have been taken. They show up on the map until they're sold.", title = "Intel Division")
	log_game("[key_name(user)] took the classified [owner] files at [AREACOORD(src)].")
	qdel(src)

/obj/structure/classified_case/proc/wipe()
	minor_announce("The lock on the lost case has wiped the [owner] files.", title = "Intel Division")
	qdel(src)

/obj/item/disk/intel_disk/classified
	name = "classified files"
	desc = "Classified files on a disk."

/obj/item/disk/intel_disk/classified/Initialize(mapload, supply_reward, dropship_reward, who_printed, where_printed, max_chain)
	. = ..()
	name = "\improper classified [who_printed] files ([stationTimestamp("hh:mm", printed_at + duration)])"
	desc = "Files that [who_printed] would rather keep to itself. They sell on any export pad until [stationTimestamp("hh:mm", printed_at + duration)]. If anyone else sells them, [who_printed] is fined."

/obj/item/disk/intel_disk/classified/supply_export(faction_selling, mob/user)
	. = ..()
	if(. && faction_selling != who_printed)
		fine_for_lost_files(who_printed, faction_selling)

/obj/structure/xeno/silo/attackby(obj/item/I, mob/user, params)
	var/obj/item/disk/intel_disk/classified/files = I
	var/owner = istype(files) ? files.who_printed : null
	. = ..()
	if(owner && QDELETED(files))
		fine_for_lost_files(owner, "the xenomorphs")

/proc/fine_for_lost_files(owner, taker)
	var/datum/money_account/fined = get_department_fund(owner, COMMAND_DEPARTMENT)
	var/fine = min(FILES_FINE, fined?.money)
	if(fine <= 0)
		return
	withdraw_from_account(fined, fine, "Security", "Fine for lost classified files", "[owner] High Command")
	minor_announce("[owner] has been fined [fine] credits for losing its files to [taker].", title = "Intel Division")

#undef OUTER_WELLS
#undef OUTER_PLATINUM_WELLS
#undef OUTER_COMPUTERS
#undef OUTER_DIG_SITES
#undef CAVERN_LADDERS
#undef SITE_SPACING
#undef CAVERN_BASE_GAP
#undef BASE_SPACING
#undef ROCK_ORE_CHANCE
#undef FILES_VALUE
#undef FILES_FINE
#undef FILES_CRACK_TIME
#undef FILES_STAY
