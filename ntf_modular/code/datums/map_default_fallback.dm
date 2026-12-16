// When there's no data/next_map.json (or next_ship.json / next_antag.json), NTF used to load a hard-coded
// fallback: Vapor Processing for the ground map, Debugdalus for the ship and the antag map. That
// happens whenever a round ends without a map vote, so the server kept starting on Vapor Processing
// even with another map marked `default` in config/maps.txt.
//
// Now a missing next-map file means "use the `default` map from the config": maps.txt, shipmaps.txt or
// antagmaps.txt. Map types with no `default` in their config keep the old hard-coded fallback.
//
// SSmapping reads the next-map files in PreInit, before the config is loaded, so the swap happens in
// SSmapping's Initialize, once the config's defaults are known.
//
// The rule this adds up to: every round is the default maps unless players voted for others at the end of the
// round before. The saved next-map files are used once and deleted (consume_next_map_files), and a map vote
// with no votes picks the default (fresh_start_map_vote.dm).

/// Set when this config is the hard-coded fallback, loaded because the next-map file was missing.
/datum/map_config/var/builtin_fallback = FALSE

/datum/map_config/LoadConfig(filename, error_if_missing, maptype, load_default)
	if(load_default && maptype && !fexists(filename))
		. = ..()
		builtin_fallback = TRUE
		return
	return ..()

/datum/controller/subsystem/mapping/Initialize()
	if(!initialized)
		use_config_default_maps(configs)
		consume_next_map_files()
	return ..()

/**
 * The saved next maps (data/next_map.json, next_ship.json) are for one round only. Once this round has loaded
 * them they're deleted, so the round after goes back to the default maps unless a map vote (or an admin) picks
 * others. Without this, a round that ended with no map vote (an admin restart, a crash) kept the old map forever.
 */
/proc/consume_next_map_files()
#ifndef UNIT_TESTS
	for(var/maptype in list(GROUND_MAP, SHIP_MAP))
		var/filename = MAP_TO_FILENAME[maptype]
		if(!fexists(filename))
			continue
		fdel(filename)
		log_world("Loaded [filename] for this round and removed it: the next round uses the default map unless a vote picks another.")
#endif

/// Swaps each hard-coded fallback in `map_configs` for the config's `default` map of that type, if it has one.
/proc/use_config_default_maps(list/map_configs)
	if(!map_configs)
		return
	for(var/maptype in map_configs)
		var/datum/map_config/current = map_configs[maptype]
		if(!current?.builtin_fallback)
			continue
		var/datum/map_config/default_map = global.config?.defaultmaps?[maptype]
		if(!default_map || default_map.defaulted)
			continue
		log_world("No [MAP_TO_FILENAME[maptype]]: using the default [maptype] from the map config, [default_map.map_name], instead of [current.map_name].")
		map_configs[maptype] = default_map

#if defined(UNIT_TESTS)
/// A missing next-map file falls back to the config's default map, if it has one.
/datum/unit_test/map_default_fallback
#ifdef MAP_FALLBACK_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/map_default_fallback/Run()
	var/missing = "data/claude_missing_next_map.json"
	if(fexists(missing))
		fdel(missing)
	var/datum/map_config/fallback = new
	fallback.LoadConfig(missing, FALSE, GROUND_MAP, TRUE)
	if(!fallback.builtin_fallback || fallback.map_name != "Vapor Processing")
		return Fail("A missing next_map.json didn't load the marked built-in fallback")
	var/datum/map_config/normal = new
	if(!normal.LoadConfig("_maps/lv624.json", FALSE, GROUND_MAP, TRUE) || normal.builtin_fallback)
		return Fail("An existing map json loaded as a fallback")

	var/datum/map_config/saved = global.config.defaultmaps?[GROUND_MAP]
	LAZYINITLIST(global.config.defaultmaps)
	global.config.defaultmaps[GROUND_MAP] = normal
	var/list/map_configs = list(GROUND_MAP = fallback)
	use_config_default_maps(map_configs)
	if(map_configs[GROUND_MAP] != normal)
		Fail("The fallback wasn't swapped for the config's default map")

	global.config.defaultmaps[GROUND_MAP] = null
	map_configs = list(GROUND_MAP = fallback)
	use_config_default_maps(map_configs)
	if(map_configs[GROUND_MAP] != fallback)
		Fail("With no config default, the built-in fallback was replaced")

	map_configs = list(GROUND_MAP = normal)
	global.config.defaultmaps[GROUND_MAP] = fallback
	use_config_default_maps(map_configs)
	if(map_configs[GROUND_MAP] != normal)
		Fail("A real next map was replaced by the default")

	global.config.defaultmaps[GROUND_MAP] = saved
	qdel(fallback)
	qdel(normal)
#endif
