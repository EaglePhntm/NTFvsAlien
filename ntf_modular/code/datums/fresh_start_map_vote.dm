// Votes nobody voted in go back to the defaults, so nothing sticks from round to round.
//
// - Map votes: nobody voted, or there was nothing to choose from: the map marked `default` in the config
//   (config/maps.txt for the ground map, config/shipmaps.txt for the ship). TGMC used to pick a random choice, or
//   hit a runtime error on an empty list.
// - Game mode vote: nobody voted: the default mode (GLOB.default_vote_game_mode, Secret of Life - Main). TGMC used to
//   keep the last mode, so a mode that only allows certain maps (Secret of Life - Classic and LV624 Bases) stayed
//   on, round after round, and dragged its maps with it.
// - Somebody voted: the winner, as before.
//
// (This file once held a "vote before the first round on a fresh server" feature. That was taken out.)

/// The game mode an unvoted game mode vote goes back to.
GLOBAL_VAR_INIT(default_vote_game_mode, "Secret of Life - Main")

/datum/controller/subsystem/vote/announce_result()
	if(mode == "gamemode" && !length(get_result()) && GLOB.default_vote_game_mode)
		var/mode_text = "<b>Gamemode vote: nobody voted, so it's the default mode, [GLOB.default_vote_game_mode].</b>"
		cleanup_vote(mode_text, mode_text)
		return GLOB.default_vote_game_mode
	if(mode != "shipmap" && mode != "groundmap")
		return ..()
	if(length(choices) && length(get_result()))
		return ..()
	var/maptype = mode == "shipmap" ? SHIP_MAP : GROUND_MAP
	var/vote_name = capitalize(mode == "shipmap" ? "ship map" : "ground map")
	var/datum/map_config/default_map = global.config.defaultmaps?[maptype]
	if(!default_map || !global.config.maplist?[maptype]?[default_map.map_name])
		if(!length(choices))
			var/empty_text = "<b>[vote_name] vote: there are no maps to choose from.</b>"
			cleanup_vote(empty_text, empty_text)
			return
		return ..()
	var/text = "<b>[vote_name] vote: [length(choices) ? "nobody voted" : "no maps to choose from"], so it's the default map, [default_map.map_name].</b>"
	cleanup_vote(text, text)
	return default_map.map_name

#if defined(UNIT_TESTS)
/// An unvoted or empty map vote picks the config's default map; a vote with votes is left to TGMC.
/datum/unit_test/map_vote_defaults
#ifdef MAP_VOTE_DEFAULTS_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/map_vote_defaults/Run()
	var/datum/controller/subsystem/vote/vote = SSvote
	var/datum/map_config/default_ground = global.config.defaultmaps?[GROUND_MAP]
	if(!default_ground)
		return Fail("No default ground map in the config to test with")
	var/old_mode = vote.mode
	vote.mode = "groundmap"
	vote.choices = list("Some Other Map" = 0, "[default_ground.map_name]" = 0)
	var/result = vote.announce_result()
	if(result != default_ground.map_name)
		Fail("With no votes, the ground vote picked [result || "nothing"] instead of the default, [default_ground.map_name]")
	vote.mode = "groundmap"
	vote.choices = list("Some Other Map" = 2, "[default_ground.map_name]" = 0)
	result = vote.announce_result()
	if(result != "Some Other Map")
		Fail("A ground vote with votes picked [result || "nothing"] instead of the winner")
	vote.mode = "groundmap"
	vote.choices = list()
	result = vote.announce_result()
	if(result != default_ground.map_name)
		Fail("A ground vote with nothing to choose from picked [result || "nothing"] instead of the default")
	vote.mode = "groundmap"
	vote.choices = list("Some Other Map" = 0)
	result = vote.announce_result()
	if(result != default_ground.map_name)
		Fail("An unvoted ground vote that didn't offer the default picked [result || "nothing"] instead of the default")
	vote.mode = "gamemode"
	vote.choices = list("Secret of Life - Classic" = 0, "Crash" = 0)
	result = vote.announce_result()
	if(result != GLOB.default_vote_game_mode)
		Fail("An unvoted game mode vote picked [result || "nothing"] instead of [GLOB.default_vote_game_mode]")
	vote.mode = "gamemode"
	vote.choices = list("Secret of Life - Classic" = 0, "Crash" = 3)
	result = vote.announce_result()
	if(result != "Crash")
		Fail("A game mode vote with votes picked [result || "nothing"] instead of the winner")
	vote.reset()
	vote.mode = old_mode
#endif
