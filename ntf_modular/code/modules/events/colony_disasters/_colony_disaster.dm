// Colony disasters: round events that only happen on the ground ("colony") map.
// - Drone swarm (drone_swarm.dm): hostile suicide drones sweep the map and dive at people, vehicles and valuables.
// - Artillery barrage (artillery_barrage.dm): shells with big blasts and shrapnel rain on one zone.
//
// They happen on their own, on their own timer (see check_colony_disaster below): the normal random-event pool
// is dominated by events weighted 72 to 432, where these would almost never be picked.
// Admins can also start either one with Fun > Trigger Event, and get to aim/choose when they do.
// Warnings go out in character: over each faction's radio, and to the hives as a hivemind message.

/// Base type for the colony disasters. Has no typepath itself, so SSevents never picks it.
/datum/round_event_control/colony_disaster
	weight = 10
	min_players = 1
	earliest_start = 20 MINUTES
	max_occurrences = 3
	alert_observers = TRUE
	/// TRUE only while the colony disaster timer is starting this event, so the normal event pool never picks it.
	var/disaster_roll = FALSE
	gamemode_whitelist = list(/datum/game_mode/infestation/secret_of_life)

/datum/round_event_control/colony_disaster/can_spawn_event(players_amt, gamemode, force = FALSE)
	if(!length(SSmapping.levels_by_trait(ZTRAIT_GROUND)))
		return FALSE
	if(!force && !disaster_roll)
		return FALSE
	return ..()

/// When the first colony disaster can happen, counted from round start.
#define COLONY_DISASTER_FIRST_MIN 20 MINUTES
#define COLONY_DISASTER_FIRST_MAX 35 MINUTES
/// Time between colony disasters.
#define COLONY_DISASTER_GAP_MIN 15 MINUTES
#define COLONY_DISASTER_GAP_MAX 25 MINUTES

/datum/controller/subsystem/events
	/// world.time the next colony disaster happens. 0 until the round has started.
	var/next_colony_disaster = 0

/datum/controller/subsystem/events/check_event()
	. = ..()
	check_colony_disaster()

/// Starts a colony disaster when its timer runs out.
/datum/controller/subsystem/events/proc/check_colony_disaster()
	set waitfor = FALSE // the admin approval prompt sleeps
	if(!SSticker.round_start_time)
		return
	if(!next_colony_disaster)
		next_colony_disaster = SSticker.round_start_time + rand(COLONY_DISASTER_FIRST_MIN, COLONY_DISASTER_FIRST_MAX)
		return
	if(world.time < next_colony_disaster)
		return
	next_colony_disaster = world.time + rand(COLONY_DISASTER_GAP_MIN, COLONY_DISASTER_GAP_MAX)
	var/gamemode = SSticker.mode?.config_tag
	var/players_amt = get_active_player_count(alive_check = TRUE, afk_check = TRUE)
	var/list/candidates = list()
	for(var/datum/round_event_control/colony_disaster/disaster in control)
		disaster.disaster_roll = TRUE
		if(disaster.can_spawn_event(players_amt, gamemode))
			candidates[disaster] = max(disaster.weight, 1)
		disaster.disaster_roll = FALSE
	if(!length(candidates))
		return
	var/datum/round_event_control/colony_disaster/chosen = pickweight(candidates)
	chosen.disaster_roll = TRUE
	trigger_event(chosen)
	chosen.disaster_roll = FALSE

#undef COLONY_DISASTER_FIRST_MIN
#undef COLONY_DISASTER_FIRST_MAX
#undef COLONY_DISASTER_GAP_MIN
#undef COLONY_DISASTER_GAP_MAX

/// TRUE if the turf is under open sky (or glass), so things flying or falling from above can reach it.
/proc/colony_disaster_open_sky(turf/target)
	var/area/target_area = get_area(target)
	return target_area && target_area.ceiling < CEILING_METAL

/// TRUE if artillery can land on the turf: anything that isn't space or underground.
/proc/colony_disaster_shellable(turf/target)
	if(!target || isspaceturf(target))
		return FALSE
	var/area/target_area = get_area(target)
	return target_area && target_area.ceiling < CEILING_UNDERGROUND

/// A random open turf on a ground z-level (under open sky if asked), or null if none turns up.
/proc/colony_disaster_random_turf(require_open_sky = TRUE, z_level, tries = 300)
	var/list/z_levels = z_level ? list(z_level) : SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(z_levels))
		return null
	for(var/i in 1 to tries)
		var/turf/candidate = locate(rand(1, world.maxx), rand(1, world.maxy), pick(z_levels))
		if(!candidate || isclosedturf(candidate) || isspaceturf(candidate))
			continue
		if(require_open_sky && !colony_disaster_open_sky(candidate))
			continue
		return candidate
	return null

/// The human factions of the current mode, or TerraGov if the mode has none.
/proc/colony_disaster_human_factions()
	var/list/factions = SSticker.mode?.human_factions
	return length(factions) ? factions.Copy() : list(FACTION_TERRAGOV)

/// A hidden radio that speaks once on a faction's general channel and then goes away.
/obj/item/radio/colony_disaster
	name = "Sensor Network"
	freerange = TRUE
	canhear_range = 0
	use_command = TRUE
	invisibility = INVISIBILITY_ABSTRACT
	anchored = TRUE
	resistance_flags = RESIST_ALL

/**
 * Says the message over the general radio channel of each faction given, in character.
 * The broadcast goes out from the colony like any other radio, so it needs the comms to be up.
 * Factions sharing a frequency hear it once.
 */
/proc/colony_disaster_radio(list/factions, speaker_name, message, turf/from)
	from = from || colony_disaster_random_turf(TRUE) || colony_disaster_random_turf(FALSE)
	if(!from || !message)
		return
	var/list/done_frequencies = list()
	for(var/faction in factions)
		var/frequency = GLOB.faction_to_radio[faction] || FREQ_CIV_GENERAL
		if(frequency in done_frequencies)
			continue
		done_frequencies += frequency
		var/obj/item/radio/colony_disaster/radio = new(from)
		radio.name = speaker_name
		radio.set_frequency(frequency)
		radio.talk_into(radio, message)
		QDEL_IN(radio, 5 SECONDS) // the radio falls back to a plain broadcast after 2 seconds if comms are down

/// Sends a hivemind message to every hive with someone alive, with an arrow to the target if there is one.
/proc/colony_disaster_hive_message(message, atom/target)
	var/list/hives = list()
	for(var/mob/living/carbon/xenomorph/xeno AS in GLOB.alive_xeno_list)
		hives |= xeno.get_xeno_hivenumber()
	for(var/hivenumber in hives)
		if(!GLOB.hive_datums[hivenumber])
			continue
		xeno_message(message, "xenoannounce", 5, hivenumber, target = target, sound = 'sound/voice/alien/help1.ogg', arrow_type = target ? /atom/movable/screen/arrow/silo_damaged_arrow : null, arrow_color = "#ff3c00")
