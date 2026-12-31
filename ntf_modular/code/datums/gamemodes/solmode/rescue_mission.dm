/*
 * Rescuing survivors: now and then a few colonists turn out to be stranded, hidden in rooms and caves far from the landing zones.
 * Whoever brings one home alive gets credits for their faction's requisitions fund, like for an intel disk.
 * The colonists themselves are in rescue_survivor.dm, and what keeps them out of the player counts is in rescue_counts.dm.
 */

/// When the first ones are heard from, and how long it takes until there can be more.
#define FIRST_RESCUE_TIME (20 MINUTES)
#define RESCUE_INTERVAL_MIN (30 MINUTES)
#define RESCUE_INTERVAL_MAX (40 MINUTES)
/// How long until the next try, if they had nowhere to be.
#define RESCUE_RETRY_TIME (5 MINUTES)
/// There's one of them for this many players, within the limits below. Those who are still out there count towards it.
#define PLAYERS_PER_SURVIVOR 12
#define MIN_SURVIVORS 2
#define MAX_SURVIVORS 4
/// What one is worth, before REQUISITION_COST_MULTIPLIER. An intel disk is 350.
#define RESCUE_REWARD 175
/// How far they are from the landing zones, from each other, and from players when they show up.
#define LZ_DISTANCE 35
#define SURVIVOR_DISTANCE 20
#define PLAYER_DISTANCE 12
/// The air pressure they need, in kPa.
#define MIN_HIDING_PRESSURE 50
#define HIDING_SPOT_TRIES 1000

SUBSYSTEM_DEF(rescue)
	name = "Rescue"
	wait = 5 SECONDS
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	/// Admins can switch it off. Then there are no new colonists, but the ones who are out there can still be saved.
	var/enabled = TRUE
	/// When there will be more of them. 0 until the first fire.
	var/next_wave = 0
	/// TRUE while it looks for places to put them.
	var/placing = FALSE
	/// Every turf where one can hide. Null until the first wave.
	var/list/turf/hiding_spots
	/// How many there have been.
	var/total_stranded = 0
	/// Faction -> how many it brought home.
	var/list/brought_home = list()

/datum/controller/subsystem/rescue/stat_entry(msg)
	msg = "[enabled ? "On" : "Off"] Out there:[count_stranded()] Total:[total_stranded]"
	return ..()

/datum/controller/subsystem/rescue/fire(resumed)
	if(!mode_has_rescues())
		can_fire = FALSE
		return
	if(!next_wave)
		next_wave = SSticker.round_start_time + FIRST_RESCUE_TIME
		RegisterSignal(SSdcs, COMSIG_GLOB_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(add_status_tab_items))
	for(var/mob/living/carbon/human/rescue_survivor/survivor AS in GLOB.rescue_survivors.Copy())
		INVOKE_ASYNC(survivor, TYPE_PROC_REF(/mob/living/carbon/human/rescue_survivor, check_up)) // Talking can sleep.
	if(enabled && world.time >= next_wave && SSmonitor.gamestate != SHIPSIDE)
		next_wave = world.time + rand(RESCUE_INTERVAL_MIN, RESCUE_INTERVAL_MAX)
		INVOKE_ASYNC(src, PROC_REF(strand_colonists)) // It reads the whole map, so it sleeps.

/// Whether colonists get stranded in this mode. Not in Nuclear War, where they would be too distracting.
/proc/mode_has_rescues()
	var/datum/game_mode/mode = SSticker.mode
	if(!mode || (mode.round_type_flags2 & MODE_2_SURVIVAL) || istype(mode, /datum/game_mode/infestation/secret_of_life/alienonly))
		return FALSE
	return istype(mode, /datum/game_mode/infestation/secret_of_life) || istype(mode, /datum/game_mode/infestation/sovl_war)

/// How many are alive and not home yet.
/datum/controller/subsystem/rescue/proc/count_stranded()
	. = 0
	for(var/mob/living/carbon/human/rescue_survivor/survivor AS in GLOB.rescue_survivors)
		if(survivor.stat != DEAD && !survivor.rescued)
			.++

/// Tops up the number of stranded colonists, and tells everybody about the new ones. Returns how many there are.
/datum/controller/subsystem/rescue/proc/strand_colonists()
	if(placing)
		return 0
	var/wanted = clamp(CEILING(get_active_player_count(alive_check = TRUE, afk_check = TRUE) / PLAYERS_PER_SURVIVOR, 1), MIN_SURVIVORS, MAX_SURVIVORS) - count_stranded()
	if(wanted <= 0)
		return 0
	placing = TRUE
	if(!hiding_spots)
		hiding_spots = find_hiding_spots()
		if(!length(hiding_spots))
			log_mapping("No hiding spots found for stranded colonists.")
	. = 0
	var/list/places = list()
	for(var/i in 1 to wanted)
		var/turf/spot = pick_hiding_spot()
		if(!spot)
			break
		var/mob/living/carbon/human/rescue_survivor/survivor = new(spot)
		places |= get_area_name(spot, TRUE)
		log_game("[survivor.real_name] is stranded at [AREACOORD(spot)].")
		.++
	placing = FALSE
	total_stranded += .
	if(!.)
		next_wave = min(next_wave, world.time + RESCUE_RETRY_TIME)
		return
	minor_announce("Weak distress signals suggest that colonists may still be alive around: [english_list(places)]. Bring them home alive, and there is a reward for each.", title = "Colonial Distress Monitor")
	for(var/hivenumber in GLOB.hive_datums)
		GLOB.hive_datums[hivenumber].xeno_message("We sense frightened hosts, hiding around [english_list(places)]. The tallhosts will come for them.", size = 3)

// ---- Places to hide ----

/// Every turf in a room or a cave that people can walk to from a landing zone, but that isn't close to one.
/datum/controller/subsystem/rescue/proc/find_hiding_spots()
	. = list()
	var/list/zones = list()
	var/list/reached = list()
	for(var/obj/docking_port/stationary/marine_dropship/dock in SSshuttle.stationary)
		if((dock.id != "lz1" && dock.id != "lz2") || !is_ground_level(dock.z))
			continue
		zones += get_turf(dock)
		var/list/corners = dock.return_coords()
		for(var/turf/spot AS in block(min(corners[1], corners[3]) - 1, min(corners[2], corners[4]) - 1, dock.z, max(corners[1], corners[3]) + 1, max(corners[2], corners[4]) + 1))
			if(can_walk_through(spot))
				reached[spot] = TRUE
	// The list grows while it goes through it.
	var/checked = 0
	while(checked < length(reached))
		var/turf/spot = reached[++checked]
		for(var/direction in GLOB.cardinals)
			var/turf/next = get_step(spot, direction)
			if(next && !reached[next] && can_walk_through(next))
				reached[next] = TRUE
		if(is_hiding_area(spot.loc) && !get_home_faction(spot))
			var/far_away = TRUE
			for(var/turf/zone AS in zones)
				if(zone.z == spot.z && get_dist(zone, spot) < LZ_DISTANCE)
					far_away = FALSE
					break
			if(far_away)
				. += spot
		CHECK_TICK

/// Whether people can get past here, even if they have to open or break something.
/proc/can_walk_through(turf/spot)
	if(!isopenturf(spot) || spot.density || isspaceturf(spot) || isopenspaceturf(spot) || istype(spot, /turf/open/liquid/lava))
		return FALSE
	for(var/obj/thing in spot)
		if(thing.density && (thing.resistance_flags & INDESTRUCTIBLE) && !istype(thing, /obj/machinery/door))
			return FALSE
	return TRUE

/// Whether it's a room or a cave of the colony.
/proc/is_hiding_area(area/place)
	if(istype(place, /area/shuttle) || istype(place, /area/antag_ship) || istype(place, /area/outerlands) || istype(place, /area/space))
		return FALSE
	return !place.outside || place.ceiling >= CEILING_METAL

/datum/controller/subsystem/rescue/proc/pick_hiding_spot()
	if(!length(hiding_spots))
		return null
	for(var/i in 1 to HIDING_SPOT_TRIES)
		var/turf/spot = pick(hiding_spots)
		if(is_hiding_spot(spot))
			return spot
		CHECK_TICK
	return null

/// Whether one can hide here right now: next to a wall, out of the way and with nobody around.
/datum/controller/subsystem/rescue/proc/is_hiding_spot(turf/spot)
	if(!is_free_job_turf(spot) || !is_safe_spot(spot) || (locate(/obj/alien) in spot) || (locate(/mob/living) in spot) || spot.return_pressure() < MIN_HIDING_PRESSURE)
		return FALSE
	for(var/mob/living/carbon/human/rescue_survivor/survivor AS in GLOB.rescue_survivors)
		if(survivor.z == spot.z && get_dist(survivor, spot) < SURVIVOR_DISTANCE)
			return FALSE
	return !are_players_near(spot, PLAYER_DISTANCE)

/proc/are_players_near(atom/center, distance)
	var/turf/middle = get_turf(center)
	for(var/mob/living/player in GLOB.player_list)
		var/turf/where = get_turf(player)
		if(where && where.z == middle.z && get_dist(where, middle) <= distance)
			return TRUE
	return FALSE

// ---- Home ----

/// The faction whose base this is, if it's in the round. The ship is the Ninetails'.
/proc/get_home_faction(turf/spot)
	var/static/list/bases = list(
		/area/antag_ship/som = FACTION_SOM,
		/area/mainship/patrol_base/som = FACTION_SOM,
		/area/antag_ship/cult_base = FACTION_CULT,
		/area/antag_ship/clf_base = FACTION_CLF,
		/area/antag_ship/icc = FACTION_ICC,
		/area/antag_ship/vsd = FACTION_VSD,
		/area/antag_ship/pmc_ntf = FACTION_NANOTRASEN,
	)
	if(!spot || isspaceturf(spot) || !SSticker.mode)
		return null
	var/owner
	for(var/base in bases)
		if(istype(spot.loc, base))
			owner = bases[base]
			break
	if(!owner && is_mainship_level(spot.z))
		owner = FACTION_TERRAGOV
	if(!owner && is_ground_level(spot.z)) // The classic map has the cult's base in the colony.
		for(var/turf/start in GLOB.latejoincult)
			if(start.loc == spot.loc)
				owner = FACTION_CULT
				break
	return (owner in SSticker.mode.human_factions) ? owner : null

/// Pays a faction for somebody it brought home. Only be_rescued() calls this, once for each of them.
/datum/controller/subsystem/rescue/proc/reward(faction, mob/living/carbon/human/rescue_survivor/survivor)
	brought_home[faction]++
	var/credited = SSpoints.add_supply_points(faction, RESCUE_REWARD * REQUISITION_COST_MULTIPLIER, FALSE, TRUE)
	faction_announce("[survivor.real_name] is safe with us. [credited] credits were added to the requisitions budget.", "Colonial Distress Monitor", should_play_sound = FALSE, to_faction = faction)
	var/left = count_stranded()
	var/side = capitalize(objective_side_name(faction))
	announce_objective("[side] has brought [survivor.real_name] home alive. [left] still out there.", "[side] has taken a host away from us. [left] still out there.", "Colonial Distress Monitor")
	log_game("[faction] rescued [survivor.real_name] for [credited] credits.")

// ---- Progress ----

/datum/controller/subsystem/rescue/proc/add_status_tab_items(datum/source, mob/reader, list/items)
	SIGNAL_HANDLER
	if(!total_stranded || (!ishuman(reader) && !isobserver(reader)))
		return
	var/saved = 0
	if(ishuman(reader))
		saved = brought_home[reader.faction]
	else
		for(var/faction in brought_home)
			saved += brought_home[faction]
	items += "Stranded colonists: [count_stranded()] out there, [saved || 0] brought home"

/obj/machinery/computer/objectives/ui_data(mob/user)
	. = ..()
	if(!SSrescue.total_stranded)
		return
	var/saved = SSrescue.brought_home[faction] || 0
	var/out_there = SSrescue.count_stranded()
	.["tasks"] += list(list(
		"title" = "Rescue stranded colonists",
		"text" = "Find colonists who are hiding in the colony, and bring them here alive. Each is worth [RESCUE_REWARD * REQUISITION_COST_MULTIPLIER] credits to requisitions, before tax.",
		"count" = "[saved] brought home",
		"done" = saved && !out_there,
		"share" = saved / SSrescue.total_stranded,
		"details" = list("[out_there] still out there.", "Talk to them and they'll follow you. If they're too hurt to walk, treat or carry them."),
	))

ADMIN_VERB(rescue_objective, R_FUN, "Rescue Objective", "Strand more colonists for people to rescue, or switch the objective on or off.", ADMIN_CATEGORY_FUN)
	if(!mode_has_rescues())
		to_chat(user, span_warning("This game mode has no stranded colonists."))
		return
	var/toggle = SSrescue.enabled ? "Switch off" : "Switch on"
	switch(tgui_alert(user, "There are [SSrescue.count_stranded()] colonists out there. Switching it off stops new ones, and leaves these.", "Rescue Objective", list("Strand more", toggle, "Cancel")))
		if("Strand more")
			var/amount = SSrescue.strand_colonists()
			to_chat(user, span_notice(amount ? "Stranded [amount] more." : "Nobody was stranded. There are enough already, or there was nowhere to put them."))
			if(amount)
				message_admins("[key_name_admin(user)] stranded [amount] colonists.")
				log_admin("[key_name(user)] stranded [amount] colonists.")
		if("Switch off", "Switch on")
			SSrescue.enabled = toggle == "Switch on"
			message_admins("[key_name_admin(user)] switched the rescue objective [SSrescue.enabled ? "on" : "off"].")
			log_admin("[key_name(user)] switched the rescue objective [SSrescue.enabled ? "on" : "off"].")

#undef FIRST_RESCUE_TIME
#undef RESCUE_INTERVAL_MIN
#undef RESCUE_INTERVAL_MAX
#undef RESCUE_RETRY_TIME
#undef PLAYERS_PER_SURVIVOR
#undef MIN_SURVIVORS
#undef MAX_SURVIVORS
#undef RESCUE_REWARD
#undef LZ_DISTANCE
#undef SURVIVOR_DISTANCE
#undef PLAYER_DISTANCE
#undef MIN_HIDING_PRESSURE
#undef HIDING_SPOT_TRIES
