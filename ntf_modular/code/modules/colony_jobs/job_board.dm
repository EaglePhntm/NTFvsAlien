/*
 * The job board: every paid job, on a board in the colony and one aboard the ship, and on tablets that people carry.
 * Work isn't called in over the radio. A tablet tells whoever is next to it about new jobs, unless it's muted.
 * Colonists who live off this work start with a tablet. Anyone can take one from a board.
 */

#define JOB_BOARD_RANGE 9
/// New jobs a tablet reads out at once. It only counts the rest.
#define JOBS_READ_OUT 3

/// One job. It's taken off the board when what has to be worked on is gone, or by close_colony_job().
/datum/colony_job
	var/title
	/// One of the JOB_ defines, which are also the names of its map marker.
	var/category
	/// What to do, and with what.
	var/details
	/// 0 if it depends on something else, which the details explain.
	var/pay
	/// When it goes away by itself, or 0.
	var/expires_at
	/// Whether it's aboard the ship. The ship and the colony each have their own list.
	var/aboard

/datum/controller/subsystem/colony_jobs
	/// Every job that can be done right now: what has to be worked on -> its /datum/colony_job, oldest first.
	var/list/open_jobs = list()
	/// Jobs the tablets haven't read out yet.
	var/list/datum/colony_job/unannounced = list()
	var/list/obj/item/job_tablet/job_tablets = list()
	/// The ckeys of everyone who took a tablet from a board.
	var/list/took_tablet = list()

/**
 * Puts a job on the board and on everyone's map.
 * Potholes and the like outside of the colony, its mine and the ship aren't Colony Works' business, unless it's told that this one is.
 */
/proc/post_colony_job(atom/target, title, category, details, pay = 0, expires_at = 0, anywhere = FALSE)
	var/turf/where = get_turf(target)
	if(!where || !(anywhere || is_ground_level(where.z) || is_mainship_level(where.z) || where.z == SScolony_jobs.mine_z))
		return
	var/datum/colony_job/job = new
	job.title = title
	job.category = category
	job.details = details
	job.pay = pay
	job.expires_at = expires_at
	job.aboard = is_mainship_level(where.z)
	SScolony_jobs.open_jobs[target] = job
	SScolony_jobs.unannounced += job
	mark_colony_job(target, category)
	SScolony_jobs.RegisterSignal(target, COMSIG_QDELETING, TYPE_PROC_REF(/datum/controller/subsystem/colony_jobs, on_job_target_gone), override = TRUE)
	addtimer(CALLBACK(SScolony_jobs, TYPE_PROC_REF(/datum/controller/subsystem/colony_jobs, announce_jobs)), 3 SECONDS, TIMER_UNIQUE)

/// Takes a job off the board and the map.
/proc/close_colony_job(atom/target)
	var/datum/colony_job/job = SScolony_jobs.open_jobs[target]
	if(!job)
		return
	SScolony_jobs.open_jobs -= target
	SScolony_jobs.unannounced -= job
	SScolony_jobs.UnregisterSignal(target, COMSIG_QDELETING)
	SSminimaps.remove_marker(target)

/datum/controller/subsystem/colony_jobs/proc/on_job_target_gone(atom/source)
	SIGNAL_HANDLER
	close_colony_job(source)

/// Every tablet that isn't muted reads out the new jobs of the place it's in.
/datum/controller/subsystem/colony_jobs/proc/announce_jobs()
	var/list/new_jobs = unannounced
	unannounced = list()
	var/list/colony_lines = list()
	var/list/ship_lines = list()
	for(var/target in open_jobs)
		var/datum/colony_job/job = open_jobs[target]
		if(!(job in new_jobs))
			continue
		var/line = "[job.title], [get_area_name(target)][job.pay ? ", [job.pay]c" : ""]"
		if(job.aboard)
			ship_lines += line
		else
			colony_lines += line
	if(!length(colony_lines) && !length(ship_lines))
		return
	var/list/told = list() // Two tablets next to each other only tell somebody once.
	for(var/obj/item/job_tablet/tablet AS in job_tablets)
		var/turf/spot = get_turf(tablet)
		if(tablet.muted || !spot)
			continue
		tablet.read_out(is_mainship_level(spot.z) ? ship_lines : colony_lines, told)

/// What a board or tablet here shows to this person.
/datum/controller/subsystem/colony_jobs/proc/get_board_data(mob/user, atom/source)
	. = list()
	var/turf/here = get_turf(source)
	.["aboard"] = here && is_mainship_level(here.z)
	var/list/shown = list()
	for(var/atom/target AS in open_jobs)
		var/datum/colony_job/job = open_jobs[target]
		var/turf/there = get_turf(target)
		if(!there)
			continue
		var/half_pay = job.category == JOB_REPAIR && isliving(user) && !is_trained_repairer(user)
		shown += list(list(
			"id" = REF(job),
			"title" = job.title,
			"category" = job.category,
			"details" = job.details,
			"pay" = half_pay ? job.pay / 2 : job.pay,
			"half_pay" = half_pay,
			"aboard" = job.aboard,
			"place" = get_area_name(there),
			"level" = there.z == mine_z ? "in the mine" : null,
			"x" = there.x,
			"y" = there.y,
			"distance" = here?.z == there.z ? max(0, get_dist(here, there)) : null,
			"direction" = here?.z == there.z && here != there ? dir2text(get_dir(here, there)) : null,
			"minutes_left" = job.expires_at ? max(1, round((job.expires_at - world.time) / (1 MINUTES))) : null,
		))
	.["jobs"] = shown

// ---- The tablet ----

/obj/item/job_tablet
	name = "job board tablet"
	desc = "Lists the paid work around you, and reads out new jobs to whoever is next to it."
	icon = 'ntf_modular/icons/job_board.dmi'
	icon_state = "job_tablet_off"
	equip_slot_flags = ITEM_SLOT_POCKET
	w_class = WEIGHT_CLASS_SMALL
	item_flags = NOBLUDGEON
	interaction_flags = INTERACT_MACHINE_TGUI
	var/muted = FALSE

/obj/item/job_tablet/Initialize(mapload)
	. = ..()
	SScolony_jobs.job_tablets += src

/obj/item/job_tablet/Destroy()
	SScolony_jobs.job_tablets -= src
	return ..()

/obj/item/job_tablet/examine(mob/user)
	. = ..()
	. += span_notice("It's [muted ? "muted" : "reading out new jobs"]. Alt-click it to [muted ? "unmute" : "mute"] it.")

/obj/item/job_tablet/AltClick(mob/user)
	if(!can_interact(user) || !user.Adjacent(src))
		return ..()
	set_muted(!muted, user)

/obj/item/job_tablet/proc/set_muted(new_muted, mob/user)
	if(muted == new_muted)
		return
	muted = new_muted
	balloon_alert(user, muted ? "muted" : "unmuted")
	playsound(src, 'sound/machines/click.ogg', 15, TRUE)

/// Tells everyone within a tile about these jobs, except those who were told already.
/obj/item/job_tablet/proc/read_out(list/lines, list/told)
	if(!length(lines))
		return
	var/list/read = lines.Copy(1, min(length(lines), JOBS_READ_OUT) + 1)
	if(length(lines) > length(read))
		read += "and [length(lines) - length(read)] more"
	var/turf/spot = get_turf(src)
	for(var/mob/listener in hearers(1, spot))
		if(!listener.client || (listener in told))
			continue
		told += listener
		listener.playsound_local(spot, 'sound/machines/twobeep.ogg', 20)
		to_chat(listener, span_notice("[icon2html(src, listener)] [src] reads out: \"New work. [jointext(read, "; ")].\""))

/obj/item/job_tablet/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/job_tablet/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "JobBoard", "Job Board")
		ui.open()
	update_appearance(UPDATE_ICON_STATE)

// Called just before the window is taken off the list of open ones.
/obj/item/job_tablet/ui_close(mob/user)
	. = ..()
	for(var/datum/tgui/ui as anything in open_uis)
		if(!ui.closing)
			return
	icon_state = "job_tablet_off"

/// Flipped open while someone has its window up.
/obj/item/job_tablet/update_icon_state()
	. = ..()
	icon_state = length(open_uis) ? "job_tablet" : "job_tablet_off"

/obj/item/job_tablet/ui_data(mob/user)
	. = SScolony_jobs.get_board_data(user, src)
	.["is_tablet"] = TRUE
	.["muted"] = muted

/obj/item/job_tablet/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action == "mute")
		set_muted(!muted, ui.user)
		return TRUE

// ---- The board ----

/obj/structure/job_board
	name = "job board"
	desc = "Everything Colony Works pays for, and a stack of tablets to take along."
	icon = 'ntf_modular/icons/job_board.dmi'
	icon_state = "job_board"
	anchored = TRUE
	density = FALSE
	layer = ABOVE_WINDOW_LAYER
	resistance_flags = RESIST_ALL
	interaction_flags = INTERACT_MACHINE_TGUI

/obj/structure/job_board/Initialize(mapload)
	. = ..()
	mark_colony_job(src, "job_board")

/obj/structure/job_board/Destroy()
	SSminimaps.remove_marker(src)
	return ..()

/obj/structure/job_board/ui_state(mob/user)
	return GLOB.human_adjacent_state

/obj/structure/job_board/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "JobBoard", "Job Board")
		ui.open()

/obj/structure/job_board/ui_data(mob/user)
	. = SScolony_jobs.get_board_data(user, src)
	.["is_tablet"] = FALSE
	.["took_tablet"] = (user.ckey in SScolony_jobs.took_tablet)

/obj/structure/job_board/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action == "take_tablet")
		return take_tablet(ui.user)

/// Hands out a tablet, one to each player.
/obj/structure/job_board/proc/take_tablet(mob/living/user)
	if(!isliving(user) || !user.ckey || (user.ckey in SScolony_jobs.took_tablet))
		return FALSE
	SScolony_jobs.took_tablet += user.ckey
	user.put_in_hands(new /obj/item/job_tablet(user.loc))
	balloon_alert(user, "took a tablet")
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	return TRUE

/// Hangs a board where colonists arrive, and one near where people wake up on the ship.
/datum/controller/subsystem/colony_jobs/proc/place_job_boards()
	var/list/starts = list()
	for(var/turf/start in GLOB.latejoinsurvivor)
		if(start.z == ground_z)
			starts += start
	if(!length(starts))
		for(var/job_type in typesof(/datum/job/survivor))
			for(var/atom/start AS in GLOB.spawns_by_job[job_type])
				if(start.z == ground_z)
					starts += get_turf(start)
	// In a building where they arrive, in any other building, or in the open if there's nothing else.
	var/turf/colony_spot = find_board_spot(starts, TRUE)
	colony_spot ||= find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_board_inside)), attempts = 1500, thorough = TRUE)
	colony_spot ||= find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_board)), attempts = 1500, thorough = TRUE)
	if(colony_spot)
		hang_job_board(colony_spot)
	if(length(ship_turfs))
		var/turf/ship_spot = find_board_spot(GLOB.latejoin) || find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_board)), ship_turfs, thorough = TRUE)
		if(ship_spot)
			hang_job_board(ship_spot)

/// The free floor by a wall that is closest to one of these.
/datum/controller/subsystem/colony_jobs/proc/find_board_spot(list/starts, in_a_building = FALSE)
	for(var/turf/start in shuffle(starts))
		var/turf/closest
		for(var/turf/open/spot in view(JOB_BOARD_RANGE, start))
			if(!(in_a_building ? can_have_board_inside(spot) : can_have_board(spot)) || (closest && get_dist(start, spot) >= get_dist(start, closest)))
				continue
			closest = spot
		if(closest)
			return closest
	return null

/// TRUE for a free floor below a wall, which is where a board can be seen from.
/proc/can_have_board(turf/candidate)
	var/turf/wall = get_step(candidate, NORTH)
	if(!iswallturf(wall) || !istype(candidate, /turf/open/floor) || is_blocked_turf(candidate) || istype(candidate.loc, /area/shuttle))
		return FALSE
	for(var/obj/thing in candidate.contents + wall.contents)
		if(isstructure(thing) || ismachinery(thing) || thing.pixel_y >= 16)
			return FALSE
	return TRUE

/// The same, but only in a building and not in a cave.
/proc/can_have_board_inside(turf/candidate)
	var/area/candidate_area = candidate.loc
	return !candidate_area.outside && !istype(candidate, /turf/open/floor/plating/ground) && can_have_board(candidate)

/proc/hang_job_board(turf/spot)
	var/obj/structure/job_board/board = new(spot)
	board.pixel_y = 28
	return board

// ---- Who starts with a tablet ----

/datum/job/survivor
	/// Whether they live off the work on the job board.
	var/gets_job_tablet = FALSE

/datum/job/survivor/assistant
	gets_job_tablet = TRUE

/datum/job/survivor/civilian
	gets_job_tablet = TRUE

/datum/job/survivor/scientist
	gets_job_tablet = TRUE

/datum/job/survivor/doctor
	gets_job_tablet = TRUE

/datum/job/survivor/chemist
	gets_job_tablet = TRUE

/datum/job/survivor/chef
	gets_job_tablet = TRUE

/datum/job/survivor/bartender
	gets_job_tablet = TRUE

/datum/job/survivor/botanist
	gets_job_tablet = TRUE

/datum/job/survivor/atmos
	gets_job_tablet = TRUE

/datum/job/survivor/roboticist
	gets_job_tablet = TRUE

/datum/job/survivor/miner
	gets_job_tablet = TRUE

/datum/job/survivor/salesman
	gets_job_tablet = TRUE

/datum/job/survivor/chaplain
	gets_job_tablet = TRUE

/datum/job/survivor/maid
	gets_job_tablet = TRUE

/datum/job/survivor/security
	gets_job_tablet = TRUE

/datum/job/survivor/after_spawn(mob/living/carbon/spawned_carbon, mob/M, latejoin = FALSE)
	. = ..()
	if(!gets_job_tablet || QDELETED(spawned_carbon) || !SScolony_jobs.can_fire)
		return
	var/obj/item/job_tablet/tablet = new(spawned_carbon.loc)
	for(var/slot in list(SLOT_IN_BACKPACK, SLOT_L_STORE, SLOT_R_STORE))
		if(spawned_carbon.equip_to_slot_if_possible(tablet, slot, warning = FALSE))
			return
	if(spawned_carbon.put_in_hands(tablet))
		return
	// Some start with everything full, so then it's squeezed into their bag.
	var/mob/living/carbon/human/colonist = spawned_carbon
	if(istype(colonist))
		colonist.back?.storage_datum?.handle_item_insertion(tablet, TRUE)

#undef JOB_BOARD_RANGE
#undef JOBS_READ_OUT
