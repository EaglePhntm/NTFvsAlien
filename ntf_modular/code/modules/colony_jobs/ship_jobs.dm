// Paid odd jobs aboard the ship, for workers, morale officers, cooks, medics and anyone else who stays behind. They're reported on the ship's own radio.

#define MAX_SHIP_WORK 4
#define SHIP_WORK_CHANCE 25

/datum/controller/subsystem/colony_jobs
	/// Open floors on the ship's decks, where anyone aboard can go.
	var/list/ship_turfs = list()
	/// Chores, faults and courier drones aboard.
	var/list/ship_work = list()
	/// Work that turned up aboard since the last radio report.
	var/list/new_ship_work = list()

/// Halls and shared rooms, but nobody's quarters.
/proc/get_shared_ship_areas()
	var/static/list/shared
	if(!shared)
		shared = typecacheof(list(
			/area/mainship/hallways,
			/area/mainship/living,
			/area/mainship/medical/lounge,
			/area/mainship/newhorizon/hallways,
			/area/mainship/squads/general,
		)) - typecacheof(list(
			/area/mainship/hallways/exoarmor,
			/area/mainship/hallways/mission_planner,
			/area/mainship/hallways/sd_hallway,
			/area/mainship/hallways/synthdorms,
			/area/mainship/living/bridgebunks,
			/area/mainship/living/cafeteria_officer,
			/area/mainship/living/captain_mess,
			/area/mainship/living/commandbunks,
			/area/mainship/living/field_command_bunks,
			/area/mainship/living/mechpilotquarters,
			/area/mainship/living/numbertwobunks,
			/area/mainship/living/officer_rnr,
			/area/mainship/living/officer_study,
			/area/mainship/living/offices,
			/area/mainship/living/pilotbunks,
			/area/mainship/living/tankerbunks,
		))
	return shared

/datum/controller/subsystem/colony_jobs/proc/find_ship_turfs()
	var/list/shared = get_shared_ship_areas()
	for(var/level in SSmapping.levels_by_trait(ZTRAIT_MARINE_MAIN_SHIP))
		for(var/turf/open/floor/spot in Z_TURFS(level))
			if(shared[spot.loc.type])
				ship_turfs += spot
			CHECK_TICK

/// A deck turf that nothing is standing on, or null.
/datum/controller/subsystem/colony_jobs/proc/find_ship_turf(near_wall = FALSE)
	if(!length(ship_turfs))
		return null
	for(var/i in 1 to 500)
		var/turf/spot = pick(ship_turfs)
		if(isopenturf(spot) && !spot.density && can_have_indoor_job(spot) && !is_blocked_turf(spot) && (!near_wall || adjacent_wall_dir(spot)))
			return spot
		CHECK_TICK
	return null

/datum/controller/subsystem/colony_jobs/proc/make_ship_work()
	if(!prob(SHIP_WORK_CHANCE) || length(ship_work) >= MAX_SHIP_WORK)
		return
	switch(pickweight(list("chore" = 4, "courier" = 4, "fault" = 2)))
		if("chore")
			var/turf/spot = find_ship_turf()
			if(spot)
				var/chore_type = pick(/obj/structure/maintenance_fault/chore/mess, /obj/structure/maintenance_fault/chore/mess, /obj/structure/maintenance_fault/chore/robot)
				new chore_type(spot)
		if("fault")
			var/turf/spot = find_ship_turf(near_wall = TRUE)
			if(spot)
				make_wall_fault(spot)
		if("courier")
			for(var/obj/structure/job_drone/courier/other in ship_work)
				return // One at a time.
			var/turf/spot = find_ship_turf()
			if(!spot)
				return
			var/courier_type = pick(
				/obj/structure/job_drone/courier/meal,
				/obj/structure/job_drone/courier/drink,
				/obj/structure/job_drone/courier/medicine,
				/obj/structure/job_drone/courier/comfort,
				/obj/structure/job_drone/courier/parcel,
				/obj/structure/job_drone/courier/music,
				/obj/structure/job_drone/courier/survey,
			)
			new courier_type(null, null, spot, find_ship_turf())

/// Says something on the radio of whoever lives where the job is.
/proc/job_radio(speaker_name, message, turf/from)
	if(from && is_mainship_level(from.z))
		colony_disaster_radio(list(FACTION_TERRAGOV), speaker_name, message, from)
	else
		colony_radio(speaker_name, message, from)

#undef MAX_SHIP_WORK
#undef SHIP_WORK_CHANCE
