// Drone swarm: suicide drones sweep the colony map, dive at what they find and explode.
// Swarms are mostly hostile to everyone. Some have a friendly factions list: those factions are left alone.
// Targets, in order: people and crewed vehicles in the open, then unmanned vehicles, empty mechs and tanks,
// sentries and other deployables, xeno structures, generators and supply crates.
// Drones only reach things under open sky: a roof keeps you safe. They can be shot down.

/// Every atom some drone is diving at -> how many drones are diving at it, so a swarm spreads its targets.
GLOBAL_LIST_EMPTY(swarm_drone_claims)

/// Chance a natural swarm is friendly to one human faction instead of hostile to all.
#define SWARM_FRIENDLY_CHANCE 10

/datum/round_event_control/colony_disaster/drone_swarm
	name = "Drone swarm"
	typepath = /datum/round_event/drone_swarm
	earliest_start = 45 MINUTES
	/// Set by an admin forcing the event: the factions the swarm leaves alone. An empty list is a fully hostile swarm.
	var/list/admin_friendly_factions

/datum/round_event_control/colony_disaster/drone_swarm/admin_setup(mob/admin)
	admin_friendly_factions = null
	if(!admin?.client)
		return
	if(tgui_alert(admin, "Pick the swarm's friendly factions yourself? No rolls them like a natural swarm (mostly hostile to everyone).", "Drone swarm", list("Yes", "No")) != "Yes")
		return
	var/list/options = colony_disaster_human_factions()
	var/list/picked = tgui_input_checkboxes(admin, "Factions the swarm leaves alone. Pick none for a swarm that attacks everyone.", "Drone swarm", options, 0)
	admin_friendly_factions = islist(picked) ? picked : list()

/datum/round_event/drone_swarm
	/// Factions the swarm leaves alone. Empty: it attacks everyone.
	var/list/friendly_factions = list()
	/// The ground z-level the swarm is on.
	var/z_level
	/// How long the swarm stays before the surviving drones fly off.
	var/swarm_duration = 4 MINUTES
	/// Drones still flying.
	var/list/obj/structure/swarm_drone/drones = list()

/datum/round_event/drone_swarm/start()
	var/list/z_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(z_levels))
		qdel(src)
		return
	z_level = pick(z_levels)
	var/datum/round_event_control/colony_disaster/drone_swarm/swarm_control = control
	if(islist(swarm_control?.admin_friendly_factions))
		friendly_factions = swarm_control.admin_friendly_factions.Copy()
		swarm_control.admin_friendly_factions = null
	else if(prob(SWARM_FRIENDLY_CHANCE))
		friendly_factions = list(pick_present_faction())

	var/drone_count = clamp(round(current_players / 4) + 4, 6, 18)
	for(var/i in 1 to drone_count)
		var/turf/spawn_turf = colony_disaster_random_turf(FALSE, z_level)
		if(spawn_turf)
			new /obj/structure/swarm_drone(spawn_turf, src)
	if(!length(drones))
		qdel(src)
		return
	announce_swarm()
	announce_to_ghosts(drones[1])
	addtimer(CALLBACK(src, PROC_REF(recall)), swarm_duration)

/datum/round_event/drone_swarm/Destroy(force, ...)
	for(var/obj/structure/swarm_drone/drone AS in drones)
		drone.swarm = null
		qdel(drone)
	drones.Cut()
	return ..()

/// A human faction with someone alive on the colony, or any human faction of the mode.
/datum/round_event/drone_swarm/proc/pick_present_faction()
	var/list/human_factions = colony_disaster_human_factions()
	var/list/candidates = list()
	for(var/faction in human_factions)
		for(var/mob/living/carbon/human/member AS in GLOB.alive_human_list_faction[faction])
			var/turf/member_turf = get_turf(member)
			if(member_turf?.z == z_level)
				candidates += faction
				break
	return pick(length(candidates) ? candidates : human_factions)

/// In-character warnings: each faction's radio, and the hiveminds.
/datum/round_event/drone_swarm/proc/announce_swarm()
	var/list/human_factions = colony_disaster_human_factions()
	var/list/hostile_factions = human_factions - friendly_factions
	if(length(friendly_factions))
		colony_disaster_radio(friendly_factions, "Drone Control", "Friendly strike drone swarm entering the AO, IFF keyed to our forces. It will dive on hostiles and xenomorphs caught in the open. Keep clear of its targets, and don't shoot our drones.")
	if(length(hostile_factions))
		colony_disaster_radio(hostile_factions, "Sensor Network", "Warning: [length(friendly_factions) ? "hostile" : "unidentified"] approximately [length(drones)] low-altitude aerial contacts detected on passover with AO. Seek shelter.")
	colony_disaster_hive_message("Buzzing metal things fill the sky. Stay under the roof of the hive or tear them down.")

/// Time's up: the surviving drones fly off.
/datum/round_event/drone_swarm/proc/recall()
	for(var/obj/structure/swarm_drone/drone AS in drones.Copy())
		drone.fly_away()

/obj/structure/swarm_drone
	name = "strike drone"
	desc = "A small flying drone packed with explosives. It circles overhead, then dives at its target and blows up."
	icon = 'icons/obj/machines/fob.dmi'
	icon_state = "drone"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_TREE_LAYER
	pixel_z = 10
	max_integrity = 30
	// Shooting at the drone hits it; stray fire passing under it only sometimes does.
	coverage = 20
	obj_flags = CAN_BE_HIT|PROJ_IGNORE_DENSITY
	allow_pass_flags = PASS_PROJECTILE|PASS_LOW_STRUCTURE|PASS_AIR|PASS_MOB|PASS_THROW
	resistance_flags = XENO_DAMAGEABLE
	destroy_sound = 'sound/effects/meteorimpact.ogg'
	/// The swarm this drone belongs to, if any. An admin-spawned drone has none.
	var/datum/round_event/drone_swarm/swarm
	/// Factions this drone leaves alone. Empty: it attacks everyone.
	var/list/friendly_factions = list()
	/// What the drone is diving at.
	var/atom/movable/target
	/// Where the drone is patrolling to while it has no target.
	var/turf/waypoint
	/// How far the drone looks for people and vehicles.
	var/scan_range = 9
	/// How far the drone looks for valuables when there are no people or vehicles around.
	var/valuable_scan_range = 7
	/// Deciseconds per tile while patrolling.
	var/cruise_delay = 2
	/// Deciseconds per tile while diving. Below the fast-process tick, so it can take more than one step a tick.
	var/dive_delay = 1
	/// world.time of the drone's next step.
	var/next_move = 0
	/// world.time of the drone's next look for people and vehicles.
	var/next_scan = 0
	/// world.time of the drone's next look for valuables.
	var/next_valuable_scan = 0
	/// world.time the drone starts diving after locking on, so its target hears the beep first.
	var/dive_start = 0
	/// world.time the drone gives up on a target it couldn't reach.
	var/lock_expires = 0
	/// world.time an admin-spawned drone (no swarm) flies off.
	var/lifetime_end = 0
	/// TRUE once the drone has blown up, so it doesn't blow up twice.
	var/detonated = FALSE
	/// TRUE while it flies off at the end of the swarm.
	var/leaving = FALSE

/obj/structure/swarm_drone/Initialize(mapload, datum/round_event/drone_swarm/new_swarm)
	. = ..()
	if(istype(new_swarm))
		swarm = new_swarm
		swarm.drones += src
		friendly_factions = swarm.friendly_factions.Copy()
	else
		lifetime_end = world.time + 5 MINUTES
	if(length(friendly_factions) == 1)
		name = "[friendly_factions[1]] strike drone"
	add_filter("drone_shadow", 1, drop_shadow_filter(x = 0, y = -10, size = 3, color = "#00000066"))
	// Swoops in from above.
	alpha = 0
	pixel_z = 48
	animate(src, alpha = 255, pixel_z = initial(pixel_z), time = 1 SECONDS, easing = SINE_EASING)
	next_move = world.time + 1 SECONDS
	START_PROCESSING(SSfastprocess, src)

/obj/structure/swarm_drone/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	lose_target()
	waypoint = null
	if(swarm)
		swarm.drones -= src
		if(!length(swarm.drones) && !QDELETED(swarm))
			qdel(swarm)
		swarm = null
	return ..()

/obj/structure/swarm_drone/process()
	if(leaving)
		return
	if(!swarm && lifetime_end && world.time >= lifetime_end)
		fly_away()
		return
	if(target && !can_target(target))
		lose_target()
	if(!target && world.time >= next_scan)
		next_scan = world.time + 0.6 SECONDS
		acquire_target()
	if(target)
		if(world.time < dive_start)
			return
		if(world.time >= lock_expires)
			lose_target()
			return
		// Several steps a tick if the dive is faster than the tick.
		while(world.time >= next_move && !QDELETED(src) && target)
			if(get_dist(src, target) <= strike_range(target) && try_detonate())
				return
			if(!fly_toward(get_turf(target), dive_delay))
				break
		if(target && !QDELETED(src) && get_dist(src, target) <= strike_range(target))
			try_detonate()
		return
	if(world.time < next_move)
		return
	if(!waypoint || get_dist(src, waypoint) <= 1)
		waypoint = colony_disaster_random_turf(FALSE, z)
	if(waypoint)
		fly_toward(waypoint, cruise_delay)

/// One step toward the destination; drones fly over walls and everything else. Returns FALSE if it didn't move.
/obj/structure/swarm_drone/proc/fly_toward(turf/destination, delay)
	var/turf/next_turf = get_step_towards(src, destination)
	next_move = max(next_move, world.time - delay) + delay
	if(!next_turf || next_turf == loc)
		return FALSE
	set_glide_size(DELAY_TO_GLIDE_SIZE(max(delay, world.tick_lag)))
	setDir(get_dir(src, next_turf))
	forceMove(next_turf)
	return TRUE

/obj/structure/swarm_drone/proc/is_friendly_faction(faction_to_check)
	return faction_to_check && (faction_to_check in friendly_factions)

/// Is this something the drone may dive at? Only enemies and valuables under open sky on the drone's z-level.
/obj/structure/swarm_drone/proc/can_target(atom/movable/candidate)
	if(QDELETED(candidate) || !isturf(candidate.loc) || candidate.z != z)
		return FALSE
	if(!colony_disaster_open_sky(candidate.loc))
		return FALSE
	if(isliving(candidate))
		var/mob/living/living_candidate = candidate
		if(living_candidate.stat == DEAD)
			return FALSE
		if(isxeno(living_candidate))
			return TRUE
		if(ishuman(living_candidate))
			return !is_friendly_faction(living_candidate.faction)
		return FALSE
	if(isarmoredvehicle(candidate))
		var/obj/vehicle/sealed/armored/tank = candidate
		if(tank.armored_flags & ARMORED_IS_WRECK)
			return FALSE
	if(istype(candidate, /obj/vehicle/sealed))
		var/obj/vehicle/sealed/vehicle = candidate
		for(var/mob/occupant AS in vehicle.occupants)
			if(is_friendly_faction(occupant.faction))
				return FALSE
	return !is_friendly_faction(candidate.faction)

/// TRUE for people and crewed vehicles, the drone's first choice.
/obj/structure/swarm_drone/proc/is_primary_target(atom/movable/candidate)
	if(isliving(candidate))
		return TRUE
	if(istype(candidate, /obj/vehicle/sealed))
		var/obj/vehicle/sealed/vehicle = candidate
		return length(vehicle.occupants) > 0
	return FALSE

/// People and vehicles near the drone.
/obj/structure/swarm_drone/proc/targets_near(scan_dist)
	. = cheap_get_humans_near(src, scan_dist)
	. += cheap_get_xenos_near(src, scan_dist)
	. += cheap_get_mechs_near(src, scan_dist)
	. += cheap_get_tanks_near(src, scan_dist)

/// Valuables near the drone, for when there are no people or crewed vehicles about.
/obj/structure/swarm_drone/proc/valuables_near(scan_dist)
	. = cheap_get_unmanned_vehicles_near(src, scan_dist)
	. += cheap_get_sentries_near(src, scan_dist)
	. += cheap_get_mechs_near(src, scan_dist)
	. += cheap_get_tanks_near(src, scan_dist)
	for(var/obj/thing in range(scan_dist, src))
		if(istype(thing, /obj/machinery/deployable) || istype(thing, /obj/structure/xeno) || istype(thing, /obj/machinery/power/geothermal) || istype(thing, /obj/structure/closet/crate))
			. |= thing

/obj/structure/swarm_drone/proc/acquire_target()
	var/atom/movable/best = pick_closest(targets_near(scan_range), TRUE)
	if(!best && world.time >= next_valuable_scan)
		next_valuable_scan = world.time + 3 SECONDS
		best = pick_closest(valuables_near(valuable_scan_range), FALSE)
	if(best)
		lock_on(best)

/// The closest valid, not-overclaimed target in the list. With primary_only, only people and crewed vehicles.
/obj/structure/swarm_drone/proc/pick_closest(list/candidates, primary_only)
	var/best_distance = INFINITY
	for(var/atom/movable/candidate AS in candidates)
		if(GLOB.swarm_drone_claims[candidate] >= 2)
			continue
		if(primary_only != is_primary_target(candidate))
			continue
		if(!can_target(candidate))
			continue
		var/distance = get_dist(src, candidate)
		if(distance < best_distance)
			. = candidate
			best_distance = distance

/obj/structure/swarm_drone/proc/lock_on(atom/movable/new_target)
	target = new_target
	GLOB.swarm_drone_claims[target] += 1
	RegisterSignal(target, COMSIG_QDELETING, PROC_REF(lose_target))
	dive_start = world.time + 0.3 SECONDS
	lock_expires = world.time + 12 SECONDS
	waypoint = null
	playsound(src, 'sound/machines/beepalert.ogg', 50, FALSE, 3)
	visible_message(span_danger("[src] beeps and dives toward [target]!"))
	for(var/obj/machinery/deployable/mounted/sentry/ads_system/ads in range(GLOB.ads_intercept_range,blast_turf))
		if(!COOLDOWN_FINISHED(ads, intercept_cooldown))
			continue
		if(ads.try_intercept(blast_turf, src))
			obj_destruction()
			return

/obj/structure/swarm_drone/proc/lose_target(datum/source)
	SIGNAL_HANDLER
	if(!target)
		return
	UnregisterSignal(target, COMSIG_QDELETING)
	GLOB.swarm_drone_claims[target] -= 1
	if(GLOB.swarm_drone_claims[target] <= 0)
		GLOB.swarm_drone_claims -= target
	target = null

/// How close the drone has to get before it blows up: big vehicles are several tiles wide.
/obj/structure/swarm_drone/proc/strike_range(atom/movable/strike_target)
	if(isarmoredvehicle(strike_target))
		return 2
	return 1

/// Blows up on the target, unless friendlies are close to it. Returns TRUE if it blew up.
/obj/structure/swarm_drone/proc/try_detonate()
	var/turf/blast_turf = isliving(target) ? get_turf(target) : get_turf(src)
	if(friendlies_near(blast_turf, 2))
		return FALSE
	detonate(blast_turf)
	return TRUE

/obj/structure/swarm_drone/proc/friendlies_near(turf/center, range)
	if(!length(friendly_factions))
		return FALSE
	for(var/mob/living/carbon/human/nearby AS in cheap_get_humans_near(center, range))
		if(nearby.stat != DEAD && is_friendly_faction(nearby.faction))
			return TRUE
	return FALSE

/obj/structure/swarm_drone/proc/detonate(turf/blast_turf)
	if(detonated)
		return
	for(var/obj/machinery/deployable/mounted/sentry/ads_system/ads in range(GLOB.ads_intercept_range,blast_turf))
		if(!COOLDOWN_FINISHED(ads, intercept_cooldown))
			continue
		if(ads.try_intercept(blast_turf, src))
			obj_destruction()
			return
	detonated = TRUE
	explosion(blast_turf || get_turf(src), 0, 1, 2, 3, 3, adminlog = FALSE)
	qdel(src)

/// Flies up and away, then deletes itself.
/obj/structure/swarm_drone/proc/fly_away()
	if(leaving)
		return
	leaving = TRUE
	lose_target()
	STOP_PROCESSING(SSfastprocess, src)
	animate(src, alpha = 0, pixel_z = 64, time = 2 SECONDS, easing = SINE_EASING)
	QDEL_IN(src, 2 SECONDS)

/obj/structure/swarm_drone/ex_act(severity)
	switch(severity)
		if(EXPLODE_DEVASTATE)
			take_damage(max_integrity, BRUTE, BOMB)
		if(EXPLODE_HEAVY)
			take_damage(max_integrity * 0.8, BRUTE, BOMB)
		if(EXPLODE_LIGHT)
			take_damage(max_integrity * 0.5, BRUTE, BOMB)
		if(EXPLODE_WEAK)
			take_damage(max_integrity * 0.2, BRUTE, BOMB)

/// Shot down: it goes off, but smaller than a proper strike.
/obj/structure/swarm_drone/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	if(!detonated)
		detonated = TRUE
		explosion(get_turf(src), 0, 0, 1, 2, 2, adminlog = FALSE)
	return ..()

#undef SWARM_FRIENDLY_CHANCE
