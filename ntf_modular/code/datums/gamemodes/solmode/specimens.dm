/*
 * Specimens: heavy sample containers that turn up around the ground map in waves, for the factions and the hive to fight over.
 * - Humans carry one in both hands to an export pad or the supply elevator. It pays into requisitions like an intel disk, at under a third of one.
 * - Xenomorphs tear one apart, or drag it to their silo for psy points.
 * Runs in the infestation modes that have intel computers, except Nuclear War. The items are in specimen_items.dm.
 */

/// How long after the shutters open the first wave comes.
#define FIRST_SPECIMEN_WAVE (5 MINUTES)
#define SPECIMEN_WAVE_INTERVAL (20 MINUTES)
#define MIN_WAVE_SPECIMENS 2
#define MAX_WAVE_SPECIMENS 5
/// Every this many players add a specimen to each wave.
#define PLAYERS_PER_SPECIMEN 12
/// No more waves come while this many waves' worth of specimens are still around.
#define MAX_WAVES_UNCLAIMED 2
/// The least distance between two specimens.
#define SPECIMEN_SPACING 15
/// They don't appear this close to a person.
#define SPECIMEN_SIGHT_DISTANCE 9
#define SPECIMEN_PLACE_ATTEMPTS 400

/datum/round_statistics
	var/specimens_sold = 0
	var/specimens_claimed = 0
	var/specimens_destroyed = 0
	var/points_from_specimens = 0
	var/strategic_psypoints_from_specimens = 0

SUBSYSTEM_DEF(specimens)
	name = "Specimens"
	wait = 1 MINUTES
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	/// Admins can switch the waves off.
	var/enabled = TRUE
	/// Whether the first fire has been.
	var/started = FALSE
	/// Whether the map has been searched for spots.
	var/searched = FALSE
	var/next_wave = 0
	/// Every specimen that is still around, wherever it is.
	var/list/obj/item/specimen/specimens = list()
	/// Sheltered turfs that can be walked to from somewhere that matters.
	var/list/turf/spots = list()

/datum/controller/subsystem/specimens/stat_entry(msg)
	msg = "[enabled ? "On" : "Off"] Out:[length(specimens)] Spots:[length(spots)]"
	return ..()

/datum/controller/subsystem/specimens/fire(resumed)
	if(!started)
		started = TRUE
		if(!mode_has_specimens())
			can_fire = FALSE
			return
		next_wave = SSticker.round_start_time + SSticker.mode.shutters_drop_time + FIRST_SPECIMEN_WAVE
		RegisterSignal(SSdcs, COMSIG_GLOB_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(add_status_items))
		RegisterSignal(SSdcs, COMSIG_GLOB_DROPSHIP_HIJACKED, PROC_REF(on_hijack))
		INVOKE_ASYNC(src, PROC_REF(find_spots)) // Early, before resin walls close anything off.
		return
	if(!enabled || world.time < next_wave)
		return
	next_wave = world.time + SPECIMEN_WAVE_INTERVAL
	INVOKE_ASYNC(src, PROC_REF(spawn_wave))

/// Whether specimens turn up in this mode.
/datum/controller/subsystem/specimens/proc/mode_has_specimens()
	var/static/list/without = typecacheof(list(
		/datum/game_mode/infestation/crash,
		/datum/game_mode/infestation/colony_fall,
		/datum/game_mode/infestation/nuclear_war, // Too distracting there.
		/datum/game_mode/infestation/secret_of_life/alienonly/whiskey_outpost,
	))
	return istype(SSticker.mode, /datum/game_mode/infestation) && !is_type_in_typecache(SSticker.mode, without)

/// The fight has moved to the ship, so nothing more turns up on the ground.
/datum/controller/subsystem/specimens/proc/on_hijack(datum/source)
	SIGNAL_HANDLER
	enabled = FALSE

/datum/controller/subsystem/specimens/proc/add_status_items(datum/source, mob/viewer, list/items)
	SIGNAL_HANDLER
	var/datum/round_statistics/stats = GLOB.round_statistics
	if(length(specimens) || stats.specimens_sold || stats.specimens_claimed || stats.specimens_destroyed)
		items += "Specimens: [length(specimens)] out there, [stats.specimens_sold] sold, [stats.specimens_claimed + stats.specimens_destroyed] lost to xenomorphs"

// ---- Finding spots ----

/// Spreads out from the intel computers, wells and hive sites over everything that can be walked on, and keeps the sheltered turfs.
/datum/controller/subsystem/specimens/proc/find_spots()
	if(searched)
		return
	searched = TRUE
	var/list/found = list()
	var/list/seen = list()
	var/list/queue = list()
	for(var/atom/place AS in GLOB.intel_computers + GLOB.miner_list + GLOB.xeno_resin_silo_turfs)
		var/turf/start = get_turf(place)
		if(!start || seen[start] || !is_ground_level(start.z) || start.z == SSmapping.upper_level_z)
			continue
		seen[start] = TRUE
		queue += start
	for(var/index = 1, index <= length(queue), index++)
		var/turf/spot = queue[index]
		if(is_sheltered_turf(spot))
			found += spot
		for(var/direction in GLOB.cardinals)
			var/turf/beside = get_step(spot, direction)
			if(!beside || seen[beside])
				continue
			seen[beside] = TRUE
			if(is_walkable_turf(beside))
				queue += beside
		CHECK_TICK
	spots = found
	if(!length(spots))
		log_mapping("No spots for specimens found on [SSmapping.configs[GROUND_MAP].map_name].")

/// Whether somebody could get across it, if only by opening or breaking what's in the way.
/datum/controller/subsystem/specimens/proc/is_walkable_turf(turf/candidate)
	if(!isopenturf(candidate) || is_space_or_openspace(candidate) || istype(candidate, /turf/open/liquid/lava))
		return FALSE
	for(var/obj/thing in candidate)
		if(thing.density && (thing.resistance_flags & INDESTRUCTIBLE) && !istype(thing, /obj/machinery/door))
			return FALSE
	return TRUE

/// Whether it is in a building or a cave, but not in a faction's base. Some maps only give their rooms a ceiling, and never say that they're indoors.
/datum/controller/subsystem/specimens/proc/is_sheltered_turf(turf/candidate)
	var/area/place = candidate.loc
	var/static/list/bases = typecacheof(list(
		/area/shuttle,
		/area/mainship,
		/area/antag_ship,
		/area/outerlands,
	))
	if(is_type_in_typecache(place, bases))
		return FALSE
	return !place.outside || place.ceiling != CEILING_NONE

/// Whether a specimen can appear here right now.
/datum/controller/subsystem/specimens/proc/is_free_spot(turf/candidate)
	if(!is_free_job_turf(candidate) || (locate(/obj/machinery/door) in candidate) || (locate(/obj/effect/forcefield) in candidate))
		return FALSE
	for(var/obj/item/specimen/other AS in specimens)
		var/turf/other_turf = get_turf(other)
		if(other_turf?.z == candidate.z && get_dist(other_turf, candidate) < SPECIMEN_SPACING)
			return FALSE
	return !length(cheap_get_humans_near(candidate, SPECIMEN_SIGHT_DISTANCE))

/datum/controller/subsystem/specimens/proc/pick_spot()
	if(!length(spots))
		return null
	for(var/i in 1 to SPECIMEN_PLACE_ATTEMPTS)
		var/turf/candidate = pick(spots)
		if(is_free_spot(candidate))
			return candidate
		CHECK_TICK
	return null

// ---- Waves ----

/// How many specimens a wave has with this many players.
/datum/controller/subsystem/specimens/proc/wave_size(players)
	return clamp(1 + round(players / PLAYERS_PER_SPECIMEN), MIN_WAVE_SPECIMENS, MAX_WAVE_SPECIMENS)

/// Puts out a wave, up to the cap unless forced, and returns how many specimens it had.
/datum/controller/subsystem/specimens/proc/spawn_wave(forced = FALSE)
	find_spots()
	var/amount = wave_size(get_active_player_count(alive_check = TRUE, afk_check = TRUE))
	if(!forced)
		amount = min(amount, amount * MAX_WAVES_UNCLAIMED - length(specimens))
	. = 0
	var/list/places = list()
	for(var/i in 1 to amount)
		var/turf/spot = pick_spot()
		if(!spot)
			break
		var/specimen_type = pick(subtypesof(/obj/item/specimen))
		new specimen_type(spot)
		places |= get_area_name(spot, TRUE)
		.++
	if(!.)
		return
	log_game("A wave of [.] specimens appeared in [english_list(places)].")
	minor_announce("Survey drones have tagged [.] specimen\s in [english_list(places)]. Carry them to an export pad or a supply elevator to be paid. The xenomorphs will want them too.", title = "NTC Research Division")
	xeno_message("The talls are after remains in [english_list(places)]. Tear them apart, or drag them to a silo to feed the hive.", size = 3)

// ---- What became of them ----

/datum/controller/subsystem/specimens/proc/on_sold(obj/item/specimen/sold, faction, credited)
	GLOB.round_statistics.specimens_sold++
	GLOB.round_statistics.points_from_specimens += credited
	log_game("[sold] was sold by [faction] for [credited] credits.")
	var/side = capitalize(objective_side_name(faction))
	announce_objective("[side] has sold \a [sold].", "[side] has carried off \a [sold].", "NTC Research Division", should_play_sound = FALSE)
	advance_tasks(faction)

/datum/controller/subsystem/specimens/proc/on_claimed(obj/item/specimen/claimed, mob/living/carbon/xenomorph/claimer, psy_points)
	GLOB.round_statistics.specimens_claimed++
	GLOB.round_statistics.strategic_psypoints_from_specimens += psy_points
	log_game("[key_name(claimer)] fed [claimed] to a silo at [AREACOORD(claimer)].")
	advance_tasks(claimer.get_true_faction())

/datum/controller/subsystem/specimens/proc/on_torn_apart(mob/living/carbon/xenomorph/attacker)
	GLOB.round_statistics.specimens_destroyed++
	log_game("[key_name(attacker)] tore a specimen apart at [AREACOORD(attacker)].")
	advance_tasks(attacker.get_true_faction())

/datum/controller/subsystem/specimens/proc/advance_tasks(faction)
	for(var/datum/faction_task/haul_specimens/task in GLOB.faction_tasks.tasks_of(faction))
		task.add_progress()

/datum/game_mode/announce_round_stats()
	. = ..()
	var/datum/round_statistics/stats = GLOB.round_statistics
	var/list/parts = list()
	if(stats.specimens_sold)
		parts += "[stats.specimens_sold] specimens were sold, for [stats.points_from_specimens] credits."
	if(stats.specimens_claimed)
		parts += "[stats.specimens_claimed] specimens were fed to silos, for [stats.strategic_psypoints_from_specimens] strategic psy points."
	if(stats.specimens_destroyed)
		parts += "[stats.specimens_destroyed] specimens were torn apart by xenomorphs."
	if(length(parts))
		. += "<div class='panel stationborder'>[parts.Join("<br>")]</div>"

// ---- Insurgency ----

/datum/faction_task_list/suited_tasks(faction)
	. = ..()
	if(SSspecimens.enabled && SSspecimens.mode_has_specimens())
		. += /datum/faction_task/haul_specimens

/datum/faction_task/haul_specimens
	amount = 2

/datum/faction_task/haul_specimens/prepare()
	if(faction == FACTION_XENO_NORMAL)
		text = "Keep [amount] specimens from the talls. Drag them to a silo, or tear them apart."
		short_text = "take specimens from the talls"
	else
		text = "Sell [amount] of the specimens that turn up around the colony, on an export pad or a supply elevator."
		short_text = "sell specimens"

/datum/faction_task/haul_specimens/details()
	return list("[length(SSspecimens.specimens)] out there right now. More turn up every [SPECIMEN_WAVE_INTERVAL / (1 MINUTES)] minutes.")

// ---- Admins ----

ADMIN_VERB(toggle_specimens, R_FUN, "Toggle Specimen Waves", "Switches the waves of specimens on or off. Ones that are already out stay.", ADMIN_CATEGORY_FUN)
	SSspecimens.enabled = !SSspecimens.enabled
	message_admins("[key_name_admin(user)] has switched specimen waves [SSspecimens.enabled ? "on" : "off"].")
	log_admin("[key_name(user)] has switched specimen waves [SSspecimens.enabled ? "on" : "off"].")

ADMIN_VERB(spawn_specimens, R_FUN, "Spawn Specimen Wave", "Puts out a wave of specimens now, even over the limit.", ADMIN_CATEGORY_FUN)
	var/amount = SSspecimens.spawn_wave(forced = TRUE)
	if(!amount)
		to_chat(user, span_warning("No free spots were found on this map. If the round has only just started, try again in a minute."))
		return
	message_admins("[key_name_admin(user)] has spawned a wave of [amount] specimens.")
	log_admin("[key_name(user)] has spawned a wave of [amount] specimens.")

#undef FIRST_SPECIMEN_WAVE
#undef SPECIMEN_WAVE_INTERVAL
#undef MIN_WAVE_SPECIMENS
#undef MAX_WAVE_SPECIMENS
#undef PLAYERS_PER_SPECIMEN
#undef MAX_WAVES_UNCLAIMED
#undef SPECIMEN_SPACING
#undef SPECIMEN_SIGHT_DISTANCE
#undef SPECIMEN_PLACE_ATTEMPTS
