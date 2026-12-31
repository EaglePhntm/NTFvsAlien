/*
 * Arrivals: every so often a small group of new people can fly in, played by ghosts. Runs in modes with MODE_2_ARRIVALS.
 * A group waits in the Ghost Roles window until enough ghosts are interested. Only then are its shuttle and its people made,
 * and each of them has a raffle. That part is in ghost_raffle/ghost_party.dm.
 * They come on a temporary shuttle and land it wherever they like, as with a Tadpole. It leaves by itself once they're off.
 * Whoever joins keeps their old body, and can go back to it: see left_behind.dm.
 *
 * To add a group, make a subtype of /datum/arrival_group with a name and roles (arrival_groups.dm).
 */

/// When the first group can be picked, and how long there is between groups.
#define FIRST_ARRIVAL_MIN (20 MINUTES)
#define FIRST_ARRIVAL_MAX (30 MINUTES)
#define ARRIVAL_INTERVAL_MIN (20 MINUTES)
#define ARRIVAL_INTERVAL_MAX (35 MINUTES)
/// How many groups can wait for ghosts at the same time. No new ones are picked until one of them comes.
#define MAX_WAITING_GROUPS 3
/// How long the pilot has to pick a place to land. After that the autopilot does it.
#define AUTOPILOT_DELAY (8 MINUTES)
#define AUTOPILOT_RETRY (1 MINUTES)
/// How long the shadow of the shuttle shows before the autopilot lands it.
#define AUTOPILOT_WARNING (8 SECONDS)

SUBSYSTEM_DEF(arrivals)
	name = "Arrivals"
	wait = 10 SECONDS
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	/// When the next group is picked.
	var/next_group = 0
	/// The groups that wait until enough ghosts are interested.
	var/list/datum/arrival_group/waiting = list()
	/// The type of every group so far that came.
	var/list/arrived = list()

/datum/controller/subsystem/arrivals/stat_entry(msg)
	msg = "Groups:[length(arrived)] Waiting:[length(waiting)]"
	return ..()

/datum/controller/subsystem/arrivals/fire(resumed)
	for(var/datum/arrival_group/group AS in waiting.Copy())
		if(!group.can_arrive())
			group.withdraw()
	for(var/datum/ghost_party/party AS in GLOB.ghost_raffles.parties.Copy()) // Response teams too.
		party.check_interest()
	if(!(SSticker.mode.round_type_flags2 & MODE_2_ARRIVALS))
		return
	if(!next_group)
		next_group = world.time + rand(FIRST_ARRIVAL_MIN, FIRST_ARRIVAL_MAX)
		return
	if(world.time < next_group || length(waiting) >= MAX_WAITING_GROUPS)
		return
	var/datum/arrival_group/group = pick_group()
	if(!group)
		return
	next_group = world.time + rand(ARRIVAL_INTERVAL_MIN, ARRIVAL_INTERVAL_MAX)
	group.ask_ghosts()

/// A random group that fits this mode and isn't waiting already. Null if there's none.
/datum/controller/subsystem/arrivals/proc/pick_group(datum/arrival_group/arrival_types = /datum/arrival_group)
	var/list/options = list()
	for(var/group_type in subtypesof(arrival_types))
		var/datum/arrival_group/group = new group_type
		if(group.name && group.weight && group.can_arrive() && !is_waiting(group_type))
			options[group] = group.weight
	return length(options) ? pickweight(options) : null

/// Whether a group of this type is waiting for ghosts.
/datum/controller/subsystem/arrivals/proc/is_waiting(group_type)
	for(var/datum/arrival_group/group AS in waiting)
		if(group.type == group_type)
			return TRUE
	return FALSE

/datum/arrival_group
	var/name
	/// What ghosts are told before they join.
	var/description = ""
	/// What the members are told once they're on board, a line each.
	var/list/briefing = list()
	/// How likely this group is, compared to the others. 0 means only admins can send it.
	var/weight = 10
	/// TRUE if it can only come once a round.
	var/once = FALSE
	/// How many ghosts have to be interested before it comes.
	var/min_players = 1
	/// If set, it only comes in modes where this faction plays.
	var/needed_faction
	/// Role types. The first one is the pilot.
	var/list/roles = list()
	var/shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	/// Read out on the colony's radio when they're on their way. Leave it empty for people who don't want to be noticed.
	var/radio_message
	/// What ghosts see of it. Null once it has landed.
	var/datum/ghost_party/arrivals/party
	/// Everybody who was made for it: body -> /datum/arrival_role.
	var/list/crew = list()
	/// The bodies that somebody plays.
	var/list/mob/living/members = list()
	var/mob/living/pilot
	var/obj/docking_port/mobile/marine_dropship/minidropship/shuttle

/datum/arrival_group/proc/can_arrive()
	if(needed_faction && !(needed_faction in SSticker.mode.factions))
		return FALSE
	return !once || !(type in SSarrivals.arrived)

/// Puts the group on the list in the Ghost Roles window. It comes once enough ghosts are interested, however long that takes.
/datum/arrival_group/proc/ask_ghosts()
	SSarrivals.waiting += src
	party = new(src)
	log_game("Arrivals: \"[name]\" waits for [min_players] interested ghosts.")
	message_admins("Arrivals: \"[name]\" waits until [min_players] ghosts are interested.")
	party.invite()

/// They aren't coming anymore.
/datum/arrival_group/proc/withdraw()
	SSarrivals.waiting -= src
	QDEL_NULL(party)

/mob/dead/observer/verb/join_arrivals()
	set category = "Ghost"
	set name = "Join Arrivals"
	set desc = "Show your interest in people who could fly in, or pick one of those who are on their way."

	GLOB.ghost_raffles.open(src)

/// Loads the shuttle and puts everybody on it, without players.
/datum/arrival_group/proc/board()
	SSarrivals.waiting -= src
	shuttle = SSshuttle.load_template_to_transit(SSmapping.shuttle_templates_by_type[shuttle_design])
	if(!shuttle)
		return FALSE
	shuttle.arrivals = src
	prepare_console()
	var/list/spots = free_spots()
	for(var/role_type in roles)
		var/datum/arrival_role/role = new role_type
		var/mob/living/body = role.create_body(pick(spots), src)
		crew[body] = role
		pilot ||= body
		party.add_body(body, role.get_name(), role.get_text(body, src))
	after_boarding()
	SSarrivals.arrived += type
	log_game("Arrivals: \"[name]\" is waiting above the colony with [length(crew)] places.")
	message_admins("Arrivals: \"[name]\" is waiting above the colony with [length(crew)] places.")
	return TRUE

/// Called once everybody is made, before anybody plays them.
/datum/arrival_group/proc/after_boarding()
	return

/// Lets a ghost play one of them. The first one who joins sets them on their way.
/datum/arrival_group/proc/join(mob/dead/observer/ghost, mob/living/body)
	var/datum/arrival_role/role = crew[body]
	members += body
	log_game("Arrivals: [key_name(ghost)] joined \"[name]\" as [role.get_name()].")
	role.join(ghost, body, src)
	role.brief(body, src)
	if(length(members) > 1)
		return
	if(radio_message)
		colony_radio("Colony Traffic Control", radio_message)
	addtimer(CALLBACK(src, PROC_REF(land_by_autopilot)), AUTOPILOT_DELAY)

/// The shuttle has landed. Whoever nobody plays by now is gone.
/datum/arrival_group/proc/landed()
	if(!party)
		return
	for(var/mob/living/body AS in party.bodies.Copy())
		if(!stays_without_player(body))
			continue
		party.remove_body(body)
		body.offer_mob()
	party.close()

/// Whether somebody that nobody plays stays after landing, and is offered to ghosts like any other body.
/datum/arrival_group/proc/stays_without_player(mob/living/body)
	return FALSE

/// Makes the console think it has just taken off, so the pilot can pick where to land.
/datum/arrival_group/proc/prepare_console()
	shuttle.assigned_transit.reserved_area.set_turf_type(/turf/open/space/transit/atmos)
	for(var/turf/spot AS in shuttle.return_turfs())
		for(var/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/console in spot)
			console.fly_state = SHUTTLE_IN_ATMOSPHERE
			console.next_fly_state = SHUTTLE_IN_ATMOSPHERE
			console.destination_fly_state = SHUTTLE_IN_ATMOSPHERE
			console.to_transit = FALSE
			console.open_prompt = TRUE

/// Where people can stand on the shuttle.
/datum/arrival_group/proc/free_spots()
	. = list()
	for(var/turf/open/spot in shuttle.return_turfs())
		if(shuttle.shuttle_areas[spot.loc] && !isspaceturf(spot) && !is_blocked_turf(spot))
			. += spot

/datum/arrival_group/proc/is_flying()
	return !QDELETED(shuttle) && is_reserved_level(shuttle.z)

/// Brings the shuttle down somewhere open if nobody has landed it by now.
/datum/arrival_group/proc/land_by_autopilot()
	if(!is_flying())
		return
	var/turf/site = shuttle.mode == SHUTTLE_IDLE ? find_landing_site() : null
	if(!site || !is_flying())
		addtimer(CALLBACK(src, PROC_REF(land_by_autopilot)), AUTOPILOT_RETRY)
		return
	for(var/mob/living/member AS in members)
		if(!QDELETED(member))
			to_chat(member, span_userdanger("The autopilot is landing the shuttle at [get_area_name(site, TRUE)]. Brace yourself!"))
	var/list/shadows = list()
	for(var/turf/spot AS in charter_footprint(shuttle, site))
		shadows += new /obj/effect/abstract/ripple(spot, AUTOPILOT_WARNING)
	playsound(site, 'sound/effects/escape_pod_launch.ogg', 50, TRUE, 20)
	sleep(AUTOPILOT_WARNING)
	QDEL_LIST(shadows)
	if(!is_flying())
		return
	// The site may have been built on. Trying to land there anyway would delete the shuttle and everyone in it.
	if(shuttle.mode != SHUTTLE_IDLE || !can_land_charter(shuttle, site, TRUE) || !land_loaded_shuttle(shuttle, site))
		addtimer(CALLBACK(src, PROC_REF(land_by_autopilot)), AUTOPILOT_RETRY)

/// Where the autopilot brings this group down.
/datum/arrival_group/proc/find_landing_site()
	return find_open_landing_site(shuttle)

/// Open ground on the colony's level that the shuttle fits on, away from bases and landing zones. If there's none, it can be in the water. Null if there's no room at all.
/proc/find_open_landing_site(obj/docking_port/mobile/shuttle)
	var/list/ground = SScolony_jobs.ground_turfs
	if(!length(ground)) // Only modes with colony jobs have this list.
		ground = list()
		for(var/turf/open/spot in Z_TURFS(SSmapping.levels_by_trait(ZTRAIT_GROUND)[1]))
			ground += spot
			CHECK_TICK
	if(!length(ground))
		return null
	for(var/i in 1 to 1000)
		var/turf/site = pick(ground)
		if(can_land_charter(shuttle, site))
			return site
		CHECK_TICK
	// Few maps have much room for a shuttle, so go through all of it.
	for(var/allow_water in list(FALSE, TRUE))
		var/start = rand(1, length(ground))
		for(var/i in 1 to length(ground))
			var/turf/site = ground[(start + i) % length(ground) + 1]
			if(can_land_charter(shuttle, site, allow_water))
				return site
			CHECK_TICK
	return null

ADMIN_VERB(send_arrivals, R_FUN, "Send Arrivals", "Lets ghosts join a group of new people who fly in on a shuttle.", ADMIN_CATEGORY_FUN)
	var/list/groups = list()
	for(var/datum/arrival_group/group AS in subtypesof(/datum/arrival_group))
		if(initial(group.name))
			groups[initial(group.name)] = group
	var/choice = tgui_input_list(user, "Which group?", "Send Arrivals", groups)
	if(!choice)
		return
	var/group_type = groups[choice]
	if(SSarrivals.is_waiting(group_type))
		to_chat(user, span_warning("\"[choice]\" is already waiting for ghosts."))
		return
	var/datum/arrival_group/group = new group_type
	log_admin("[key_name(user)] sent the arrivals \"[choice]\".")
	message_admins("[ADMIN_TPMONTY(user.mob)] sent the arrivals \"[choice]\".")
	group.ask_ghosts()

#undef FIRST_ARRIVAL_MIN
#undef FIRST_ARRIVAL_MAX
#undef ARRIVAL_INTERVAL_MIN
#undef ARRIVAL_INTERVAL_MAX
#undef MAX_WAITING_GROUPS
#undef AUTOPILOT_DELAY
#undef AUTOPILOT_RETRY
#undef AUTOPILOT_WARNING
