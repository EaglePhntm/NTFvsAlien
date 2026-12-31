/*
 * Colony jobs: ways to earn money on the ground, besides wages.
 * - Logging (logging.dm): trees grow on open grass. Chop them and sell the logs at an export pad.
 * - Maintenance (maintenance.dm): potholes, broken lights, tripped APCs, leaks and frayed wiring that pay whoever fixes them.
 * - Mining (mineshaft.dm): a mine under the ground map, reached by digging down with a pickaxe.
 * - Mine work (mine_jobs.dm): sewer repairs, ceilings that need propping up, and lost cargo to haul out.
 * - Civilian work (civilian_jobs.dm): chores for maids, scientists, roboticists, guards, archaeologists and chaplains.
 * - Orders (courier_drones.dm): drones that want a meal, a drink, produce, medicine, a parcel, music or a survey.
 * - Ship work (ship_jobs.dm): some of the same chores, faults and orders, aboard the ship.
 * - Rescue (crash_patient.dm): injured people crash-land and pay to be treated, or can be captured and sold.
 */

/// The share of a sale that goes to the person who dug or chopped the goods up and sold them.
#define SELLER_SHARE 0.3
#define MAX_POTHOLES 4
/// Maps with fewer road turfs than this get sinkholes in the open instead of potholes.
#define MIN_ROAD_TURFS 40
#define MAX_FAULTS 4
#define MAX_JOB_LIGHTS 4
#define FIRST_PATIENT_TIME (15 MINUTES)
#define PATIENT_INTERVAL_MIN (20 MINUTES)
#define PATIENT_INTERVAL_MAX (35 MINUTES)
#define WORK_INTERVAL_MIN (5 MINUTES)
#define WORK_INTERVAL_MAX (10 MINUTES)

/mob/living/carbon/human
	/// TRUE for people who are here to give out work. Examining them says that nobody is playing them.
	var/is_colony_npc = FALSE

SUBSYSTEM_DEF(colony_jobs)
	name = "Colony Jobs"
	wait = 1 MINUTES
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	/// FALSE until the first fire, and forever in modes without colony jobs.
	var/running = FALSE
	var/ground_z
	/// Z level of the mine, if one was generated.
	var/mine_z
	/// The ground map's open turfs, and the grass and road among them. Maps without roads have their open ground as road.
	var/list/ground_turfs = list()
	var/list/grass_turfs = list()
	var/list/road_turfs = list()
	/// Open turfs in the mine: the tunnels and the sewer lines.
	var/list/tunnel_turfs = list()
	var/list/sewer_turfs = list()
	var/list/potholes = list()
	var/list/faults = list()
	var/list/broken_lights = list()
	/// Faults and lost cargo in the mine.
	var/list/mine_faults = list()
	var/list/lost_cargo = list()
	/// Crashed pods that are still here, with their patients.
	var/list/crash_landings = list()
	var/next_patient = 0
	var/next_work = 0
	/// Work that turned up since the last radio report: description -> where.
	var/list/new_work = list()

/datum/controller/subsystem/colony_jobs/stat_entry(msg)
	msg = "Potholes:[length(potholes)] Faults:[length(faults)] Lights:[length(broken_lights)] Mine:[length(mine_faults)]"
	return ..()

/datum/controller/subsystem/colony_jobs/fire(resumed)
	if(!istype(SSticker.mode, /datum/game_mode/infestation/secret_of_life))
		can_fire = FALSE
		return
	// These look for free spots across the whole map, so they can sleep.
	if(!running)
		INVOKE_ASYNC(src, PROC_REF(start_jobs))
	else
		INVOKE_ASYNC(src, PROC_REF(make_work))

/// Adds a little new work. Runs every minute.
/datum/controller/subsystem/colony_jobs/proc/make_work()
	if(world.time >= next_patient && !length(crash_landings))
		next_patient = world.time + rand(PATIENT_INTERVAL_MIN, PATIENT_INTERVAL_MAX)
		crash_land_patients()
	if(world.time <= next_work)
		next_work = world.time + rand(WORK_INTERVAL_MIN, WORK_INTERVAL_MAX)
		return
	grow_trees(1)
	make_maintenance_work()
	make_mine_work()
	make_civilian_work()
	make_ship_work()
	report_new_work()

/// Reads the map and sets up what's there from the start of the round.
/datum/controller/subsystem/colony_jobs/proc/start_jobs()
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(ground_levels))
		can_fire = FALSE
		return
	running = TRUE
	ground_z = ground_levels[1]
	for(var/turf/open/spot in Z_TURFS(ground_z))
		if(isspaceturf(spot))
			continue
		ground_turfs += spot
		if(istype(spot, /turf/open/ground/grass))
			grass_turfs += spot
		else if(is_road_turf(spot))
			road_turfs += spot
		CHECK_TICK
	if(length(road_turfs) < MIN_ROAD_TURFS) // Without proper roads, the open ground caves in instead.
		road_turfs.Cut()
		for(var/turf/open/spot AS in ground_turfs)
			var/area/spot_area = spot.loc
			if(spot_area.outside && spot_area.ceiling == CEILING_NONE && !istype(spot, /turf/open/liquid))
				road_turfs += spot
			CHECK_TICK
	find_ship_turfs()
	next_patient = world.time + FIRST_PATIENT_TIME
	grow_trees(INITIAL_TREES)
	if(mine_z)
		open_mine()
	colony_radio("Colony Works Dispatch", "Automated dispatch online. Repairs, deliveries and odd jobs are called in on this channel and marked on your map, and they pay straight into your account. Ore and logs sell on the export pads.")

/// A random turf from one of the lists above that passes the check, or null. If thorough, it goes through all of them when guessing doesn't find one.
/datum/controller/subsystem/colony_jobs/proc/find_ground_turf(datum/callback/check, list/candidates = ground_turfs, attempts = 300, thorough = FALSE)
	if(!length(candidates))
		return null
	for(var/i in 1 to attempts)
		var/turf/candidate = pick(candidates)
		if(is_free_job_turf(candidate) && check.Invoke(candidate))
			return candidate
		CHECK_TICK
	if(!thorough)
		return null
	var/start = rand(1, length(candidates))
	for(var/i in 0 to length(candidates) - 1)
		var/turf/candidate = candidates[(start + i) % length(candidates) + 1]
		if(is_free_job_turf(candidate) && check.Invoke(candidate))
			return candidate
		CHECK_TICK
	return null

/// TRUE for an open turf away from bases, landing zones and anything solid. With crush_plants, trees and bushes don't count. With allow_water, neither does water.
/proc/is_free_job_turf(turf/candidate, crush_plants = FALSE, allow_water = FALSE)
	if(!isopenturf(candidate) || candidate.density || isspaceturf(candidate))
		return FALSE
	if(istype(candidate, /turf/open/liquid) && !(allow_water && istype(candidate, /turf/open/liquid/water)))
		return FALSE
	var/area/candidate_area = candidate.loc
	if(istype(candidate_area, /area/shuttle) || (candidate_area.area_flags & (MARINE_BASE|NEAR_FOB|NO_CONSTRUCTION)))
		return FALSE
	if(SSouterlands_seam?.is_covered(candidate))
		return FALSE
	for(var/obj/thing in candidate)
		if(crush_plants && istype(thing, /obj/structure/flora))
			continue
		if(thing.density || istype(thing, /obj/structure/ladder))
			return FALSE
	for(var/obj/docking_port/stationary/dock AS in SSshuttle.stationary)
		if(dock.z != candidate.z || (istype(dock, /obj/docking_port/stationary/crashmode) && !dock.get_docked())) // Every clearing has one of these, for Crash mode and escape pods.
			continue
		var/list/corners = dock.return_coords()
		if(candidate.x >= min(corners[1], corners[3]) && candidate.x <= max(corners[1], corners[3]) && candidate.y >= min(corners[2], corners[4]) && candidate.y <= max(corners[2], corners[4]))
			return FALSE
	return TRUE

/// Says something on the colony's radio channel.
/proc/colony_radio(speaker_name, message, turf/from)
	colony_disaster_radio(list(FACTION_NEUTRAL), speaker_name, message, from)

/// Reads out the work that turned up since the last report, all in one message.
/datum/controller/subsystem/colony_jobs/proc/report_new_work()
	if(length(new_work))
		colony_radio("Colony Works Dispatch", new_work_message(new_work))
		new_work.Cut()
	if(length(new_ship_work))
		colony_disaster_radio(list(FACTION_TERRAGOV), "Ship Services", new_work_message(new_ship_work), pick(ship_turfs))
		new_ship_work.Cut()

/proc/new_work_message(list/work)
	var/list/told = work.Copy(1, min(length(work), 6) + 1) // A longer message would be cut off.
	if(length(work) > length(told))
		told += "[length(work) - length(told)] more"
	return "New jobs: [english_list(told)]. They're marked on your map."

/// Puts a new job in the next radio report.
/proc/report_colony_job(atom/job, description)
	var/turf/where = get_turf(job)
	var/text = "[description] at [get_area_name(where)] ([where.x], [where.y])"
	if(is_mainship_level(where.z))
		SScolony_jobs.new_ship_work += text
	else
		SScolony_jobs.new_work += text

/// Shows a job on everyone's map.
/proc/mark_colony_job(atom/job, icon_state)
	SSminimaps.add_marker(job, MINIMAP_FLAG_ALL, image('icons/UI_icons/map_blips.dmi', null, icon_state, MINIMAP_BLIPS_LAYER))

/// Pays someone for a job, into their personal account.
/proc/pay_colony_job(mob/living/carbon/human/worker, amount, purpose)
	if(!istype(worker) || !worker.ckey)
		return FALSE
	var/datum/money_account/account = get_or_create_account(worker)
	if(!deposit_to_account(account, amount, "Service", purpose, "Colony Works"))
		return FALSE
	to_chat(worker, span_notice("(N-UI) Transaction: You've been paid [amount]c: [purpose]."))
	worker.playsound_local(worker, 'sound/effects/perk_unlock.ogg', 60)
	return TRUE

// ---- Selling ----

/// What the goods on an export pad that came from a colony job will sell for.
/proc/colony_goods_value(atom/movable/goods)
	. = 0
	if(istype(goods, /obj/item/ore))
		var/obj/item/ore/ore = goods
		if(ore.assay_site == MINESHAFT_SITE)
			. = ore.assay_value * REQUISITION_COST_MULTIPLIER
	else if(istype(goods, /obj/item/grown/log))
		. = LOG_VALUE * REQUISITION_COST_MULTIPLIER
	else if(istype(goods, /obj/item/research_product/refined_ingots))
		var/obj/item/research_product/refined_ingots/ingots = goods
		. = ingots.export_points
	else if(istype(goods, /obj/structure/closet/crate/lost_cargo))
		var/obj/structure/closet/crate/lost_cargo/cargo = goods
		. = cargo.value * REQUISITION_COST_MULTIPLIER
	else if(istype(goods, /obj/structure/closet/crate/ore_haul))
		for(var/atom/movable/thing AS in goods)
			. += colony_goods_value(thing)

/obj/machinery/exportpad/attack_hand(mob/living/user)
	if(!anchored || !powered() || !COOLDOWN_FINISHED(src, selling_cooldown))
		return ..()
	var/turf/pad_turf = get_turf(src)
	for(var/mob/living/carbon/human/crash_patient/captive in pad_turf)
		if(captive.sell_captive(user))
			do_sparks(5, TRUE, src)
			COOLDOWN_START(src, selling_cooldown, 30 SECONDS)
			return TRUE

	// The pad doesn't take loose logs, so bundle them up.
	var/obj/structure/closet/crate/ore_haul/log_bundle
	for(var/obj/item/grown/log/log in pad_turf)
		if(!log_bundle)
			log_bundle = new(pad_turf)
			log_bundle.name = "log bundle"
		log.forceMove(log_bundle)

	// Ore boxes stay, and only what's in them is sold.
	for(var/obj/structure/ore_box/box in pad_turf)
		if(!length(box.contents))
			continue
		var/obj/structure/closet/crate/ore_haul/ore_load = new(pad_turf)
		for(var/obj/item/ore/ore in box)
			ore.forceMove(ore_load)

	var/list/goods = list()
	for(var/atom/movable/thing AS in pad_turf)
		var/value = colony_goods_value(thing)
		if(value)
			goods[thing] = value
	. = ..()
	var/sold_value = 0
	for(var/atom/movable/thing AS in goods)
		if(QDELETED(thing))
			sold_value += goods[thing]
	var/share = round(sold_value * SELLER_SHARE, 0.01)
	if(share <= 0 || !ishuman(user))
		return
	// The faction got the full price, so the seller's share comes out of that.
	if(transfer_between_accounts(get_requisitions_fund(user.faction), get_or_create_account(user), share, "Seller's share of colony goods", "Export Pad"))
		to_chat(user, span_notice("(N-UI) Transaction: You've been paid [share]c: Seller share."))
		user.playsound_local(user, 'sound/effects/perk_unlock.ogg', 60)
