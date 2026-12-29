/*
 * Arrivals: every so often a small group of new people flies in, played by ghosts. Runs in modes with MODE_2_ARRIVALS.
 * Ghosts pick the roles they want in the Ghost Roles window, and lots are drawn for each (arrival_raffles.dm).
 * They come on a temporary shuttle and land it wherever they like, as with a Tadpole. It leaves by itself once they're off.
 * Whoever joins keeps their old body, and can go back to it: see left_behind.dm.
 *
 * To add a group, make a subtype of /datum/arrival_group with a name and roles (arrival_groups.dm).
 */

/// When the first group arrives, and how long there is between groups.
#define FIRST_ARRIVAL_MIN (20 MINUTES)
#define FIRST_ARRIVAL_MAX (30 MINUTES)
#define ARRIVAL_INTERVAL_MIN (20 MINUTES)
#define ARRIVAL_INTERVAL_MAX (35 MINUTES)
/// How long to wait after a group that nobody wanted to join.
#define ARRIVAL_RETRY (5 MINUTES)
/// How long a group waits for somebody to join, and how long others have to join after that.
#define FIRST_VOLUNTEER_TIME (3 MINUTES)
#define VOLUNTEER_TIME (45 SECONDS)
/// How long the pilot has to pick a place to land. After that the autopilot does it.
#define AUTOPILOT_DELAY (8 MINUTES)
#define AUTOPILOT_RETRY (1 MINUTES)
/// How long the shadow of the shuttle shows before the autopilot lands it.
#define AUTOPILOT_WARNING (8 SECONDS)

SUBSYSTEM_DEF(arrivals)
	name = "Arrivals"
	wait = 1 MINUTES
	flags = SS_NO_INIT | SS_BACKGROUND
	runlevels = RUNLEVEL_GAME
	/// When the next group may come. It also needs ghosts.
	var/next_group = 0
	/// The group that ghosts can join right now.
	var/datum/arrival_group/boarding
	/// The type of every group so far that had members.
	var/list/arrived = list()

/datum/controller/subsystem/arrivals/stat_entry(msg)
	msg = "Groups:[length(arrived)] Boarding:[boarding ? boarding.name : "none"]"
	return ..()

/datum/controller/subsystem/arrivals/fire(resumed)
	if(!(SSticker.mode.round_type_flags2 & MODE_2_ARRIVALS))
		return
	if(!next_group)
		next_group = world.time + rand(FIRST_ARRIVAL_MIN, FIRST_ARRIVAL_MAX)
		return
	if(world.time < next_group || boarding)
		return
	var/datum/arrival_group/group = pick_group(length(waiting_ghosts()))
	group?.ask_ghosts()

/// Ghosts who could join a group.
/datum/controller/subsystem/arrivals/proc/waiting_ghosts()
	. = list()
	for(var/mob/dead/observer/ghost AS in GLOB.observer_list)
		if(ghost?.client && !isaghost(ghost))
			. += ghost

/// A random group that fits this mode and this many ghosts. Null if there's none.
/datum/controller/subsystem/arrivals/proc/pick_group(ghost_count, datum/arrival_group/arrival_types = /datum/arrival_group)
	var/list/options = list()
	for(var/group_type in subtypesof(arrival_types))
		var/datum/arrival_group/group = new group_type
		if(group.name && group.weight && group.can_arrive(ghost_count))
			options[group] = group.weight
	return length(options) ? pickweight(options) : null

/datum/controller/subsystem/arrivals/proc/group_finished(datum/arrival_group/group, succeeded)
	if(boarding == group)
		boarding = null
	if(succeeded)
		arrived += group.type
	next_group = world.time + (succeeded ? rand(ARRIVAL_INTERVAL_MIN, ARRIVAL_INTERVAL_MAX) : ARRIVAL_RETRY)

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
	/// It needs at least this many ghosts.
	var/min_players = 1
	/// If set, it only comes in modes where this faction plays.
	var/needed_faction
	/// Role types, in the order they're filled. The first member is the pilot.
	var/list/roles = list()
	var/shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	/// Read out on the colony's radio when they're on their way. Leave it empty for people who don't want to be noticed.
	var/radio_message
	var/list/mob/dead/observer/volunteers = list()
	/// When it leaves. 0 until somebody joins.
	var/leaves_at = 0
	var/list/mob/living/members = list()
	var/obj/docking_port/mobile/marine_dropship/minidropship/shuttle

/datum/arrival_group/proc/can_arrive(ghost_count)
	if(ghost_count < min_players)
		return FALSE
	if(needed_faction && !(needed_faction in SSticker.mode.factions))
		return FALSE
	return !once || !(type in SSarrivals.arrived)

/// Lets ghosts join. The group leaves a while after the first one does.
/datum/arrival_group/proc/ask_ghosts()
	SSarrivals.boarding = src
	open_raffles()
	log_game("Arrivals: ghosts can join \"[name]\".")
	message_admins("Arrivals: ghosts can now join \"[name]\".")
	for(var/mob/dead/observer/ghost AS in SSarrivals.waiting_ghosts())
		to_chat(ghost, assemble_alert(
			title = "New arrivals: [name]",
			message = "[description]<br><br>You keep your current body and can go back to it if it exists. <a href='byond://?src=[REF(src)];join=1'>Pick a role</a>, or use the Ghost Roles button. They leave [DisplayTimeText(VOLUNTEER_TIME)] after the first person joins.",
			color_override = "blue"
		))
		SEND_SOUND(ghost, sound('sound/effects/alert.ogg', volume = 40))
		window_flash(ghost.client)
	addtimer(CALLBACK(src, PROC_REF(give_up)), FIRST_VOLUNTEER_TIME)

/datum/arrival_group/proc/start_countdown()
	if(leaves_at)
		return
	leaves_at = world.time + VOLUNTEER_TIME
	for(var/datum/ghost_raffle/arrival/raffle AS in raffles)
		raffle.draw_time = leaves_at
	addtimer(CALLBACK(src, PROC_REF(board)), VOLUNTEER_TIME)

/// Nobody wants to come.
/datum/arrival_group/proc/give_up()
	if(leaves_at || SSarrivals.boarding != src)
		return
	close_raffles()
	SSarrivals.group_finished(src, FALSE)

/// Links normally only work on things within reach. The raffles check who may join.
/datum/arrival_group/can_interact(mob/user)
	return isobserver(user)

/datum/arrival_group/Topic(href, href_list)
	. = ..()
	if(.)
		return
	if(href_list["join"])
		GLOB.ghost_raffles.open(usr)

/// Takes a ghost along in whichever place is left, without a raffle.
/datum/arrival_group/proc/add_volunteer(mob/dead/observer/ghost)
	if(SSarrivals.boarding != src)
		to_chat(ghost, span_warning("This group isn't looking for anyone anymore."))
		return FALSE
	if(!can_join(ghost))
		return FALSE
	if(ghost in volunteers)
		to_chat(ghost, span_notice("You've already joined. They leave soon."))
		return FALSE
	volunteers += ghost
	start_countdown()
	to_chat(ghost, span_boldnotice("You've joined: [name]. If there's room, you'll be aboard their shuttle in a moment."))
	return TRUE

/// Whether they can still come along. Tells them if not.
/datum/arrival_group/proc/can_join(mob/dead/observer/ghost)
	if(QDELETED(ghost) || !istype(ghost) || !ghost.client)
		return FALSE
	if(isaghost(ghost))
		to_chat(ghost, span_warning("You're an admin ghost, so you'd leave your body without a player. Ghost properly first."))
		return FALSE
	if(is_banned_from(ghost.ckey, ROLE_ERT))
		to_chat(ghost, span_warning("You're banned from response teams, which includes these groups."))
		return FALSE
	return TRUE

/mob/dead/observer/verb/join_arrivals()
	set category = "Ghost"
	set name = "Join Arrivals"
	set desc = "Join a group that's about to fly in."

	if(!SSarrivals.boarding)
		to_chat(src, span_warning("Nobody is about to arrive. You'll get a message when somebody is."))
		return
	GLOB.ghost_raffles.open(src)

/// Loads the shuttle and puts everyone who joined on it.
/datum/arrival_group/proc/board()
	SSarrivals.boarding = null // No more volunteers.
	var/list/crew = joinable_volunteers()
	if(length(crew) < min_players)
		for(var/mob/dead/observer/ghost AS in crew)
			to_chat(ghost, span_warning("Too few people joined \"[name]\", so they aren't coming."))
		close_raffles()
		SSarrivals.group_finished(src, FALSE)
		return FALSE
	shuttle = SSshuttle.load_template_to_transit(SSmapping.shuttle_templates_by_type[shuttle_design])
	crew = joinable_volunteers() // Loading takes a moment.
	if(!shuttle || !length(crew))
		shuttle?.jumpToNullSpace()
		close_raffles()
		SSarrivals.group_finished(src, FALSE)
		return FALSE
	prepare_console()
	var/list/spots = free_spots()
	var/list/places = assign_places()
	close_raffles()
	crew -= places
	for(var/i in 1 to length(roles))
		if(!places[i])
			continue
		var/role_type = roles[i]
		var/datum/arrival_role/role = new role_type
		var/mob/living/member = role.create_member(places[i], pick(spots), src)
		members += member
		role.brief(member, src, length(members) == 1)
	after_boarding()
	for(var/mob/dead/observer/ghost AS in crew)
		to_chat(ghost, span_warning("There was no room left in \"[name]\". Better luck next time!"))
	volunteers.Cut()
	if(radio_message)
		colony_radio("Colony Traffic Control", radio_message)
	log_game("Arrivals: \"[name]\" is on its way with [length(members)] aboard.")
	message_admins("Arrivals: \"[name]\" is on its way with [length(members)] aboard.")
	addtimer(CALLBACK(src, PROC_REF(land_by_autopilot)), AUTOPILOT_DELAY)
	SSarrivals.group_finished(src, TRUE)
	return TRUE

/// Called once everybody is aboard, before the shuttle leaves.
/datum/arrival_group/proc/after_boarding()
	return

/datum/arrival_group/proc/joinable_volunteers()
	. = list()
	for(var/mob/dead/observer/ghost AS in volunteers)
		if(can_join(ghost))
			. |= ghost
	for(var/datum/ghost_raffle/arrival/raffle AS in raffles)
		. |= raffle.get_candidates()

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
	if(shuttle.mode != SHUTTLE_IDLE || !can_land_charter(shuttle, site) || !land_loaded_shuttle(shuttle, site))
		addtimer(CALLBACK(src, PROC_REF(land_by_autopilot)), AUTOPILOT_RETRY)

/// Open ground on the colony's level that the shuttle fits on, away from bases and landing zones.
/datum/arrival_group/proc/find_landing_site()
	var/list/ground = SScolony_jobs.ground_turfs
	if(!length(ground))
		return null
	for(var/i in 1 to 1000)
		var/turf/site = pick(ground)
		if(can_land_charter(shuttle, site))
			return site
		CHECK_TICK
	// Few maps have much room for a shuttle, so go through all of it.
	var/start = rand(1, length(ground))
	for(var/i in 1 to length(ground))
		var/turf/site = ground[(start + i) % length(ground) + 1]
		if(can_land_charter(shuttle, site))
			return site
		CHECK_TICK
	return null

ADMIN_VERB(send_arrivals, R_FUN, "Send Arrivals", "Lets ghosts join a group of new people who fly in on a shuttle.", ADMIN_CATEGORY_FUN)
	if(SSarrivals.boarding)
		to_chat(user, span_warning("\"[SSarrivals.boarding.name]\" is still waiting for ghosts."))
		return
	var/list/groups = list()
	for(var/datum/arrival_group/group AS in subtypesof(/datum/arrival_group))
		if(initial(group.name))
			groups[initial(group.name)] = group
	var/choice = tgui_input_list(user, "Which group?", "Send Arrivals", groups)
	if(!choice || SSarrivals.boarding)
		return
	var/group_type = groups[choice]
	var/datum/arrival_group/group = new group_type
	log_admin("[key_name(user)] sent the arrivals \"[choice]\".")
	message_admins("[ADMIN_TPMONTY(user.mob)] sent the arrivals \"[choice]\".")
	group.ask_ghosts()

#undef FIRST_ARRIVAL_MIN
#undef FIRST_ARRIVAL_MAX
#undef ARRIVAL_INTERVAL_MIN
#undef ARRIVAL_INTERVAL_MAX
#undef ARRIVAL_RETRY
#undef FIRST_VOLUNTEER_TIME
#undef VOLUNTEER_TIME
#undef AUTOPILOT_DELAY
#undef AUTOPILOT_RETRY
#undef AUTOPILOT_WARNING
