// A fresh server (no saved next-map files, so it started on the config's default maps) asks the players which
// maps to play before the first round, then restarts to load them if they changed.
//
// - The lobby countdown is held while it waits for someone to connect (fresh_start_wait_for_players, 5 minutes),
//   then runs the ship map
//   vote and the ground map vote. A vote with only one possible map is skipped.
// - If the vote picked a different map, the server restarts after 10 seconds to load it. The maps are saved in
//   data/next_map.json and next_ship.json first, so the restart loads them and doesn't vote again.
// - If nothing changed, or nobody connected, the current maps are saved the same way and the lobby countdown
//   starts as normal.
//
// Also: a map vote with no maps to choose from (the current ground map isn't votable, so with one ground map in
// rotation there's nothing left) is now closed cleanly instead of hitting a runtime error.

/// How long a fresh server waits in the lobby for someone to connect before giving up on the vote. 0 runs the vote
/// straight away, even with nobody on.
GLOBAL_VAR_INIT(fresh_start_wait_for_players, 5 MINUTES)

/proc/fresh_start_map_vote()
	set waitfor = FALSE
	UNTIL(SSticker.current_state >= GAME_STATE_PREGAME)
	if(SSticker.current_state != GAME_STATE_PREGAME)
		return
	var/list/to_vote = list()
	for(var/maptype in list(SHIP_MAP, GROUND_MAP))
		if(!(maptype in GLOB.fresh_start_map_types))
			continue
		if(fresh_start_vote_choice_count(maptype) >= (maptype == SHIP_MAP ? 2 : 1))
			to_vote += maptype
	if(!length(to_vote))
		fresh_start_save_current_maps()
		return
	SSticker.SetTimeLeft(-1) // hold the lobby countdown
	log_game("Fresh server start: holding the lobby for a map vote ([to_vote.Join(", ")]).")
	to_chat(world, span_boldannounce("Fresh server start: the maps are put to a vote first. The round starts once the vote is done."))
	var/give_up = world.time + GLOB.fresh_start_wait_for_players
	UNTIL(length(GLOB.clients) || world.time >= give_up)
	if(length(GLOB.clients) || !GLOB.fresh_start_wait_for_players)
		for(var/maptype in to_vote)
			fresh_start_run_vote(maptype == SHIP_MAP ? "shipmap" : "groundmap")
	var/changed = FALSE
	for(var/maptype in list(SHIP_MAP, GROUND_MAP))
		var/datum/map_config/voted = SSmapping.next_map_configs?[maptype]
		if(voted && voted.map_name != SSmapping.configs[maptype].map_name)
			changed = TRUE
	fresh_start_save_current_maps()
	if(changed)
		log_game("Fresh server start: the vote changed the maps, restarting to load them.")
		SSticker.Reboot("Loading the voted maps.", 10 SECONDS)
		return
	SSticker.SetTimeLeft(CONFIG_GET(number/lobby_countdown) * 10)
	to_chat(world, span_boldannounce("The maps stay as they are. The round starts in [CONFIG_GET(number/lobby_countdown)] seconds."))

/// How many maps of a type the vote could offer (before player-count limits).
/proc/fresh_start_vote_choice_count(maptype)
	. = 0
	for(var/map_name in config.maplist?[maptype])
		var/datum/map_config/candidate = config.maplist[maptype][map_name]
		if(!candidate.voteweight)
			continue
		if(maptype == GROUND_MAP && candidate.map_name == SSmapping.configs[GROUND_MAP].map_name)
			continue // the vote leaves out the current ground map
		.++

/// Starts a map vote and waits for it to finish.
/proc/fresh_start_run_vote(vote_type)
	if(!SSvote.initiate_vote(vote_type, null, TRUE, TRUE))
		return
	var/give_up = world.time + CONFIG_GET(number/vote_period) + 30 SECONDS
	UNTIL(!SSvote.mode || world.time > give_up)

/// Saves each map type that has no next-map file yet, so the next boot (and a restart) isn't treated as fresh.
/proc/fresh_start_save_current_maps()
	for(var/maptype in GLOB.fresh_start_map_types)
		if(fexists(MAP_TO_FILENAME[maptype]))
			continue
		var/datum/map_config/current = SSmapping.next_map_configs?[maptype] || SSmapping.configs[maptype]
		current?.MakeNextMap(maptype)

/// A map vote with nothing to choose from closes cleanly instead of picking from an empty list.
/datum/controller/subsystem/vote/announce_result()
	if((mode == "shipmap" || mode == "groundmap") && !length(choices))
		var/text = "<b>[capitalize(mode)] vote: there are no other maps to choose from.</b>"
		cleanup_vote(text, text)
		return
	return ..()
