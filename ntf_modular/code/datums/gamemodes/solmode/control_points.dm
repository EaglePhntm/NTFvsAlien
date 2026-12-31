/*
 * Control points: three old sensor towers around the colony, that belong to whoever last had people standing next to them.
 * A side holds one until another side takes it, and it earns all that time. Factions get requisitions credits, and hives get psy points.
 * Runs in the same modes as specimens (specimens.dm), so not in Nuclear War.
 */

/// How long after the shutters open the towers come online.
#define CONTROL_POINT_START (10 MINUTES)
/// How long until the next try, if there was nowhere to put them.
#define CONTROL_POINT_RETRY (5 MINUTES)
#define CONTROL_POINT_AMOUNT 3
/// How close people have to be. They have to see it, too.
#define CONTROL_POINT_RANGE 4
/// The least distance between two of them.
#define CONTROL_POINT_SPACING 30
/// How many seconds one person takes to claim one, and to take it away from its holder before that.
#define CONTROL_POINT_CLAIM_SECONDS 45
/// Every person after the first makes it this much faster, up to the maximum.
#define CONTROL_POINT_HELPER_SPEED 0.5
#define CONTROL_POINT_MAX_SPEED 2
/// How many seconds a half finished claim takes to go back when nobody is there.
#define CONTROL_POINT_RESET_SECONDS 100
#define CONTROL_POINT_PAY_INTERVAL (5 MINUTES)
/// What one earns in every interval, before the requisitions multiplier. In an hour that's about one intel disk, which is 350.
#define CONTROL_POINT_VALUE 30
/// The least time between two announcements that the same one is being taken.
#define CONTROL_POINT_WARNING_TIME (1 MINUTES)

SUBSYSTEM_DEF(control_points)
	name = "Control Points"
	wait = 2 SECONDS
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	/// Admins can switch them off. Then nobody can take one, and none of them earn.
	var/enabled = TRUE
	/// When the towers come online. 0 until the first fire.
	var/start_time = 0
	var/next_payday = 0
	var/list/obj/structure/control_point/points = list()
	/// Faction -> what it earned since the last payday.
	var/list/earned = list()
	/// Faction -> what it was paid so far, in credits or psy points.
	var/list/paid = list()

/datum/controller/subsystem/control_points/stat_entry(msg)
	msg = "[enabled ? "On" : "Off"] Points:[length(points)]"
	return ..()

/datum/controller/subsystem/control_points/fire(resumed)
	if(!start_time)
		if(!SSspecimens.mode_has_specimens())
			can_fire = FALSE
			return
		start_time = SSticker.round_start_time + SSticker.mode.shutters_drop_time + CONTROL_POINT_START
		RegisterSignal(SSdcs, COMSIG_GLOB_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(add_status_items))
		RegisterSignal(SSdcs, COMSIG_GLOB_DROPSHIP_HIJACKED, PROC_REF(on_hijack))
		return
	if(!enabled || world.time < start_time)
		return
	if(!length(points))
		if(!open_points())
			start_time = world.time + CONTROL_POINT_RETRY
		return
	for(var/obj/structure/control_point/point AS in points)
		point.check_people(wait / (1 SECONDS))
	if(world.time >= next_payday)
		pay_everybody()

/// The fight has moved to the ship.
/datum/controller/subsystem/control_points/proc/on_hijack(datum/source)
	SIGNAL_HANDLER
	pay_everybody()
	enabled = FALSE

// ---- Placing them ----

/// Puts the towers out and tells everybody. Returns how many there are.
/datum/controller/subsystem/control_points/proc/open_points()
	var/list/places = list()
	for(var/turf/spot AS in pick_spots())
		var/obj/structure/control_point/point = new(spot)
		places += "[point.letter] in [get_area_name(spot, TRUE)]"
	next_payday = world.time + CONTROL_POINT_PAY_INTERVAL
	if(!length(places))
		log_mapping("No spots for control points found on [SSmapping.configs[GROUND_MAP].map_name].")
		return 0
	log_game("Control points came online: [english_list(places)].")
	minor_announce("The colony's old sensor towers are back online: [english_list(places)]. Stand next to one to claim it. It pays into requisitions for as long as it is held.", title = "Colonial Sensor Network")
	xeno_message("The tallhosts' towers have woken up: [english_list(places)]. Stand by one to claim it, and it will feed the hive for as long as we hold it.", size = 3)
	return length(places)

/// Where mappers put sensor towers comes first, and sheltered places with some room around them after that.
/datum/controller/subsystem/control_points/proc/pick_spots()
	. = list()
	for(var/turf/spot AS in shuffle(GLOB.sensor_towers))
		if(length(.) >= CONTROL_POINT_AMOUNT)
			return
		if(is_ground_level(spot.z) && isopenturf(spot) && is_far_from(spot, .))
			. += spot
	if(!length(SSspecimens.spots))
		return
	for(var/i in 1 to 300)
		if(length(.) >= CONTROL_POINT_AMOUNT)
			return
		var/turf/spot = pick(SSspecimens.spots)
		if(is_free_job_turf(spot) && is_far_from(spot, .) && has_room(spot))
			. += spot

/datum/controller/subsystem/control_points/proc/is_far_from(turf/spot, list/others)
	for(var/turf/other AS in others)
		if(other.z == spot.z && get_dist(other, spot) < CONTROL_POINT_SPACING)
			return FALSE
	return TRUE

/// Whether people can fight around it, instead of sitting in a closet with it.
/datum/controller/subsystem/control_points/proc/has_room(turf/center)
	var/free = 0
	for(var/turf/around AS in RANGE_TURFS(2, center))
		if(isopenturf(around) && !is_blocked_turf(around))
			free++
	return free >= 18

// ---- Paying ----

/// The hive that goes by this faction, if it is one.
/proc/get_hive_of_faction(faction)
	for(var/hivenumber in GLOB.hives_to_factions)
		if(GLOB.hives_to_factions[hivenumber] == faction)
			return hivenumber
	return null

/// Whether a side can hold points. Others can only get in the way.
/datum/controller/subsystem/control_points/proc/can_hold(faction)
	return (faction in SSticker.mode?.human_factions) || !!get_hive_of_faction(faction)

/datum/controller/subsystem/control_points/proc/pay_everybody()
	next_payday = world.time + CONTROL_POINT_PAY_INTERVAL
	for(var/faction in earned)
		pay(faction, round(earned[faction]))
	earned.Cut()

/// Pays like an intel disk of the same value would. Hives get neither ambrosia nor larvae for it.
/datum/controller/subsystem/control_points/proc/pay(faction, value)
	if(value <= 0)
		return 0
	var/hivenumber = get_hive_of_faction(faction)
	if(hivenumber)
		. = value / 2
		SSpoints.add_strategic_psy_points(hivenumber, .)
		SSpoints.add_tactical_psy_points(hivenumber, . / 2)
	else
		. = SSpoints.add_supply_points(faction, value * REQUISITION_COST_MULTIPLIER, FALSE, TRUE)
	paid[faction] += .
	log_game("[faction] earned [.] [hivenumber ? "psy points" : "credits"] with its control points.")
	tell_faction(faction, "The towers we hold earned us [.] [hivenumber ? "psy points" : "credits"].")

/// Tells one side something, whether it is a hive or not.
/datum/controller/subsystem/control_points/proc/tell_faction(faction, message, urgent = FALSE)
	var/hivenumber = get_hive_of_faction(faction)
	if(hivenumber)
		xeno_message(message, size = urgent ? 3 : 2, hivenumber = hivenumber)
	else
		faction_announce(message, "Colonial Sensor Network", should_play_sound = urgent, to_faction = faction)

// ---- Showing them ----

/datum/controller/subsystem/control_points/proc/add_status_items(datum/source, mob/viewer, list/items)
	SIGNAL_HANDLER
	for(var/obj/structure/control_point/point AS in points)
		items += "Tower [point.letter] ([get_area_name(point, TRUE)]): [point.state_text()]"

/obj/machinery/computer/objectives/ui_data(mob/user)
	. = ..()
	var/total = length(SScontrol_points.points)
	if(!total)
		return
	var/held = 0
	var/list/details = list()
	for(var/obj/structure/control_point/point AS in SScontrol_points.points)
		details += "Tower [point.letter] in [get_area_name(point, TRUE)]: [point.state_text()]"
		if(point.holder == faction)
			held++
	details += "Earned so far: [SScontrol_points.paid[faction] || 0] credits."
	.["tasks"] += list(list(
		"title" = "Hold the sensor towers",
		"text" = "Stand next to a tower to claim it. Each one pays [CONTROL_POINT_VALUE * REQUISITION_COST_MULTIPLIER] credits to requisitions every [DisplayTimeText(CONTROL_POINT_PAY_INTERVAL)], before tax, for as long as we hold it.",
		"count" = "[held] of [total] held",
		"done" = held == total,
		"share" = held / total,
		"details" = details,
	))

/datum/game_mode/announce_round_stats()
	. = ..()
	var/list/lines = list()
	for(var/faction in SScontrol_points.paid)
		lines += "[faction] earned [SScontrol_points.paid[faction]] [get_hive_of_faction(faction) ? "psy points" : "credits"] with the sensor towers."
	if(length(lines))
		. += "<div class='panel stationborder'>[lines.Join("<br>")]</div>"

// ---- The towers ----

/obj/structure/control_point
	name = "sensor tower"
	desc = "A tall tower with a sensor array at the top. It works for whoever controls the ground around it."
	icon = 'icons/obj/structures/sensor.dmi'
	icon_state = "sensor"
	density = TRUE
	anchored = TRUE
	obj_flags = NONE
	layer = BELOW_OBJ_LAYER
	resistance_flags = RESIST_ALL
	maptext_width = 96
	maptext_x = -32
	maptext_y = 92
	var/letter = "A"
	/// The faction it belongs to.
	var/holder
	/// The faction that is claiming it, while it belongs to nobody.
	var/claimant
	/// How firmly it is held or claimed, from 0 to 100.
	var/progress = 0
	/// TRUE while enemies stand around it together. Nothing changes then, and it earns nothing.
	var/contested = FALSE
	/// The faction that is taking it from its holder or claiming it right now. The map flashes then.
	var/taker
	/// What the tower and the map show now.
	var/shown_state
	COOLDOWN_DECLARE(warning_cooldown)

/obj/structure/control_point/Initialize(mapload)
	. = ..()
	SScontrol_points.points += src
	letter = ascii2text(64 + length(SScontrol_points.points))
	name = "sensor tower [letter]"
	update_looks()

/obj/structure/control_point/Destroy()
	SScontrol_points.points -= src
	return ..()

/obj/structure/control_point/examine(mob/user)
	. = ..()
	. += span_notice("It is [state_text()].")
	. += span_notice("Stay within [CONTROL_POINT_RANGE] tiles of it, on foot and in sight, to claim it. More people are faster, and any enemy who is there stops it.")

/obj/structure/control_point/attack_hand(mob/living/user)
	. = ..()
	if(!.)
		balloon_alert(user, state_text())

/obj/structure/control_point/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	balloon_alert(xeno_attacker, state_text())
	return FALSE

/obj/structure/control_point/proc/state_text()
	var/owner = holder ? "held by [short_name(holder)]" : "unclaimed"
	if(contested)
		return "[owner], contested"
	if(holder)
		return progress < 100 ? "[owner], [round(progress)]%" : owner
	return claimant ? "being claimed by [short_name(claimant)], [round(progress)]%" : owner

/obj/structure/control_point/proc/short_name(faction)
	return objective_side_name(faction)

/// Goes by who is around it, and lets it earn.
/obj/structure/control_point/proc/check_people(seconds)
	advance(count_people(), seconds)
	if(holder && !contested)
		SScontrol_points.earned[holder] += CONTROL_POINT_VALUE * seconds / (CONTROL_POINT_PAY_INTERVAL / (1 SECONDS))
	update_looks()

/// Faction -> how many of its players stand around it, able to fight.
/obj/structure/control_point/proc/count_people()
	. = list()
	for(var/mob/living/carbon/person AS in cheap_get_humans_near(src, CONTROL_POINT_RANGE) + cheap_get_xenos_near(src, CONTROL_POINT_RANGE))
		if(can_claim(person))
			.[person.faction]++

/obj/structure/control_point/proc/can_claim(mob/living/carbon/person)
	if(!person.client || person.stat != CONSCIOUS || person.handcuffed || !isturf(person.loc) || (person.status_flags & INCORPOREAL))
		return FALSE
	if(isxenohivemind(person))
		return FALSE
	// Counting somebody in disguise for either side would give them away.
	if(ishuman(person) && (!is_faction_fighter(person) || person.get_true_faction() != person.faction))
		return FALSE
	return line_of_sight(person, src, CONTROL_POINT_RANGE)

/// Moves it along, with these people around it for this many seconds.
/obj/structure/control_point/proc/advance(list/people, seconds)
	contested = FALSE
	taker = null
	if(!length(people))
		var/drift = 100 / CONTROL_POINT_RESET_SECONDS * seconds
		progress = holder ? min(100, progress + drift) : max(0, progress - drift)
		if(!progress)
			claimant = null
		return
	var/leader
	var/most = 0
	var/total = 0
	for(var/faction in people)
		for(var/other in people)
			if(other != faction && !factions_are_mutually_allied(faction, other))
				contested = TRUE
				return
		total += people[faction]
		if(SScontrol_points.can_hold(faction) && people[faction] > most)
			leader = faction
			most = people[faction]
	if(!leader)
		return
	var/step = 100 / CONTROL_POINT_CLAIM_SECONDS * seconds * min(1 + CONTROL_POINT_HELPER_SPEED * (total - 1), CONTROL_POINT_MAX_SPEED)
	var/current = holder || claimant
	if(current && current != leader && !factions_are_mutually_allied(current, leader))
		progress = max(0, progress - step)
		taker = leader
		announce_taking()
		if(!progress)
			claimant = null
			set_holder(null, leader)
		return
	if(!current)
		claimant = leader
	if(!holder)
		taker = claimant
		announce_taking()
	progress = min(100, progress + step)
	if(!holder && progress >= 100)
		taker = null
		set_holder(claimant)

/// Lets everybody know that somebody is going for it, while there's still time to do something about it.
/obj/structure/control_point/proc/announce_taking()
	if(!COOLDOWN_FINISHED(src, warning_cooldown))
		return
	COOLDOWN_START(src, warning_cooldown, CONTROL_POINT_WARNING_TIME)
	var/place = "tower [letter] in [get_area_name(src, TRUE)]"
	var/side = short_name(taker)
	var/from = holder ? " from [short_name(holder)]" : ""
	announce_objective("[capitalize(side)] is taking [place][from]!", "[capitalize(side)] is taking [place][from]!", "Colonial Sensor Network", src)
	if(!holder)
		return
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		if(person.faction == holder && person.client)
			person.play_screen_text(HUD_ANNOUNCEMENT_FORMATTING("<u>TOWER [letter] IS UNDER ATTACK</u>", "[get_area_name(src, TRUE)]", CENTER_ALIGN_TEXT), /atom/movable/screen/text/screen_text/command_order)

/obj/structure/control_point/proc/set_holder(new_holder, new_taker)
	if(holder == new_holder)
		return
	var/place = "[letter] in [get_area_name(src, TRUE)]"
	if(holder)
		SScontrol_points.tell_faction(holder, "We have lost tower [place].", TRUE)
		log_game("[holder] lost control point [place] to [new_taker].")
	holder = new_holder
	claimant = null
	if(holder)
		playsound(src, 'sound/machines/ping.ogg', 40, FALSE)
		COOLDOWN_RESET(src, warning_cooldown) // Whoever goes for it next is news.
		var/news = "Tower [place] now belongs to [short_name(holder)]."
		announce_objective(news, news, "Colonial Sensor Network", src)
		log_game("[holder] took control point [place].")

/// Shows its state on the tower, in the light around it and on everybody's map.
/obj/structure/control_point/proc/update_looks()
	var/side = holder || claimant
	var/colour = side ? side_colour(side) : COLOR_WHITE
	maptext = MAPTEXT("<center><span style='color: [contested ? COLOR_YELLOW : colour]'>[letter]: [contested ? "contested" : side ? "[uppertext(short_name(side))] [round(progress)]%" : "unclaimed"]</span></center>")
	var/new_state = "[holder]-[claimant]-[taker]-[contested]"
	if(new_state == shown_state)
		return
	shown_state = new_state
	set_light(CONTROL_POINT_RANGE + 1, 1, contested ? COLOR_YELLOW : colour)
	update_appearance(UPDATE_ICON_STATE)
	update_marker()

/obj/structure/control_point/proc/side_colour(faction)
	if(get_hive_of_faction(faction))
		return "#B266FF"
	switch(faction)
		if(FACTION_TERRAGOV, FACTION_NANOTRASEN)
			return COLOR_BLUE_LIGHT
		if(FACTION_SOM)
			return COLOR_ORANGE
		if(FACTION_CLF)
			return COLOR_LIME
		if(FACTION_CULT)
			return COLOR_PINK
	return COLOR_CYAN

/// Marines, SOM and hives have their own looks. For everybody else, the light and the text have to do.
/obj/structure/control_point/update_icon_state()
	. = ..()
	var/side = holder || claimant
	var/look = get_hive_of_faction(side) ? "xeno" : GLOB.faction_to_formatted_text[side]
	icon_state = look ? "sensor_[holder ? "" : "cap_"][look]" : "sensor"
	var/taker_look = get_hive_of_faction(taker) ? "xeno" : GLOB.faction_to_formatted_text[taker]
	if(holder && look && taker_look && look != taker_look)
		icon_state += "_decap_[taker_look]"

/obj/structure/control_point/proc/update_marker()
	SSminimaps.remove_marker(src)
	if(!SSminimaps.minimaps_by_z["[z]"])
		return
	// Flashes between their colour and nobody's while somebody claims it, and blinks while it's being taken or fought over.
	var/side = holder || claimant
	var/look = get_hive_of_faction(side) ? "Xeno" : GLOB.faction_to_formatted_text[side]
	var/blinking = contested || taker
	var/state = "campaign_objective"
	if(contested || (side && !look))
		state += blinking ? "_decap_tgmc" : "_tgmc"
	else if(side)
		state += "[holder ? (taker ? "_decap" : "") : (taker ? "_capturing" : "_decap")]_[look]"
	var/image/blip = image('icons/UI_icons/map_blips.dmi', null, state, MINIMAP_BLIPS_LAYER_HIGH)
	if(contested || (side && !look))
		blip.color = recolour(contested ? COLOR_YELLOW : side_colour(side))
	SSminimaps.add_marker(src, MINIMAP_FLAG_ALL, blip)

/// A colour matrix that turns the blue map icon into this colour.
/obj/structure/control_point/proc/recolour(colour)
	var/list/parts = rgb2num(colour)
	var/red = parts[1] / 255
	var/green = parts[2] / 255
	var/blue = parts[3] / 255
	return list(red * 0.2, green * 0.2, blue * 0.2, red * 0.4, green * 0.4, blue * 0.4, red * 0.5, green * 0.5, blue * 0.5)

// ---- Admins ----

ADMIN_VERB(control_points, R_FUN, "Control Points", "Put the sensor towers out now, or switch the objective on or off.", ADMIN_CATEGORY_FUN)
	var/toggle = SScontrol_points.enabled ? "Switch off" : "Switch on"
	var/list/options = list(toggle, "Cancel")
	if(!length(SScontrol_points.points))
		options.Insert(1, "Put them out now")
	switch(tgui_alert(user, "There are [length(SScontrol_points.points)] towers. While it's switched off, nobody can take one and none of them earn.", "Control Points", options))
		if("Put them out now")
			if(!SSspecimens.mode_has_specimens())
				to_chat(user, span_warning("This game mode has no control points."))
				return
			if(length(SScontrol_points.points) || !SScontrol_points.open_points())
				to_chat(user, span_warning("They're out already, or no spots were found on this map."))
				return
			SScontrol_points.start_time = world.time
			message_admins("[key_name_admin(user)] put out the control points.")
			log_admin("[key_name(user)] put out the control points.")
		if("Switch off", "Switch on")
			SScontrol_points.enabled = toggle == "Switch on"
			message_admins("[key_name_admin(user)] switched control points [SScontrol_points.enabled ? "on" : "off"].")
			log_admin("[key_name(user)] switched control points [SScontrol_points.enabled ? "on" : "off"].")

#undef CONTROL_POINT_START
#undef CONTROL_POINT_RETRY
#undef CONTROL_POINT_AMOUNT
#undef CONTROL_POINT_RANGE
#undef CONTROL_POINT_SPACING
#undef CONTROL_POINT_CLAIM_SECONDS
#undef CONTROL_POINT_HELPER_SPEED
#undef CONTROL_POINT_MAX_SPEED
#undef CONTROL_POINT_RESET_SECONDS
#undef CONTROL_POINT_PAY_INTERVAL
#undef CONTROL_POINT_VALUE
#undef CONTROL_POINT_WARNING_TIME
