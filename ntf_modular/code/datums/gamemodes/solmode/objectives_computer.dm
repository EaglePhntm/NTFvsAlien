/// How far from a faction's communications console its objectives computer may stand.
#define OBJECTIVES_COMPUTER_RANGE 6
/// How long an outsider has to work at a CLF objectives computer to pull its cell's original roster.
#define CLF_ROSTER_PRINT_TIME (30 SECONDS)

/// Shows a faction's people what they are here to do, how it is going, and what is known about it.
/obj/machinery/computer/objectives
	name = "objectives computer"
	desc = "Orders from above, and how well they are being followed."
	icon_state = "computer_small"
	screen_overlay = "command"
	interaction_flags = INTERACT_MACHINE_TGUI
	resistance_flags = RESIST_ALL
	faction = FACTION_TERRAGOV
	/// Whether an outsider has already pulled the CLF cell's original roster from this computer.
	var/clf_roster_printed = FALSE

/obj/machinery/computer/objectives/som
	faction = FACTION_SOM

/obj/machinery/computer/objectives/cm
	faction = FACTION_ICC

/obj/machinery/computer/objectives/coe
	faction = FACTION_CULT

/obj/machinery/computer/objectives/kn
	faction = FACTION_VSD

/obj/machinery/computer/objectives/clf
	faction = FACTION_CLF

/obj/machinery/computer/objectives/Initialize(mapload, new_faction)
	. = ..()
	if(new_faction)
		faction = new_faction
	name = "[GLOB.faction_to_acronym[faction] || faction] [initial(name)]"

/// Whether they may read it. Somebody disguised as one of this faction's people gets away with it.
/obj/machinery/computer/objectives/proc/can_read(mob/user)
	if(isobserver(user))
		return TRUE
	if(!isliving(user))
		return FALSE
	var/mob/living/reader = user
	if(reader.faction != faction && reader.get_true_faction() != faction)
		return FALSE
	return faction != FACTION_ICC || !ishuman(reader) || is_faction_fighter(reader) // Colonists live under the militia, but don't work for it.

/obj/machinery/computer/objectives/can_interact(mob/user)
	. = ..()
	if(. && !can_read(user))
		if(isliving(user))
			balloon_alert(user, "not one of [GLOB.faction_to_acronym[faction] || faction]!")
		return FALSE

/obj/machinery/computer/objectives/attack_hand(mob/living/user)
	. = ..()
	if(. || faction != FACTION_CLF || clf_roster_printed || can_read(user))
		return
	// Somebody who isn't one of them can't read it, but can spend a long while prying its cell roster out, once.
	if(!ishuman(user) || user.do_actions || !can_pull_roster(user))
		return TRUE
	user.visible_message(span_warning("[user] starts digging through [src]'s personnel files!"), span_notice("You start working through [src]'s security for its roster of original cell members. This will take a while."))
	if(!do_after(user, CLF_ROSTER_PRINT_TIME, NONE, src, BUSY_ICON_HOSTILE) || QDELETED(src) || !is_operational())
		return TRUE
	if(clf_roster_printed)
		balloon_alert(user, "already printed!")
		return TRUE
	clf_roster_printed = TRUE
	print_clf_roster(user)
	return TRUE

/obj/machinery/computer/objectives/examine(mob/user)
	. = ..()
	if(faction == FACTION_CLF && !clf_roster_printed && !can_read(user))
		. += span_notice("Its roster of original cell members is locked to the CLF. Digging it out without a login takes [CLF_ROSTER_PRINT_TIME / (1 SECONDS)] seconds.")

/// Whether an outsider is close enough and in a fit state to work at the computer.
/obj/machinery/computer/objectives/proc/can_pull_roster(mob/living/user)
	if(!is_operational() || !isturf(loc) || !user.can_interact_with(src))
		return FALSE
	if(iscarbon(user) && !in_range(src, user))
		return FALSE
	if((interaction_flags & INTERACT_REQUIRES_DEXTERITY) && !user.dextrous)
		return FALSE
	if((interaction_flags & INTERACT_CHECK_INCAPACITATED) && user.incapacitated())
		return FALSE
	return TRUE

/// Prints the original members of the CLF cell onto a sheet at the user's feet.
/obj/machinery/computer/objectives/proc/print_clf_roster(mob/user)
	var/list/lines = list("<center><b>Colonial Liberation Force</b></center>", "<center><b>Original Cell Roster</b></center><hr>")
	for(var/datum/mind/member AS in GLOB.clf_cell.members)
		lines += "- [member.name]"
	if(!length(GLOB.clf_cell.members))
		lines += "No names on record."
	var/obj/item/paper/printout = new(get_turf(user))
	printout.name = "CLF cell roster"
	printout.info = lines.Join("<br>")
	printout.update_icon()
	printout.updateinfolinks()
	playsound(src, 'sound/machines/dotprinter.ogg', 25, FALSE)
	log_game("[key_name(user)] printed the original CLF cell roster from [src] at [AREACOORD(src)].")

/obj/machinery/computer/objectives/ui_status(mob/user, datum/ui_state/state)
	return can_read(user) ? ..() : UI_CLOSE

/obj/machinery/computer/objectives/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "FactionObjectives", name)
		ui.open()

/obj/machinery/computer/objectives/ui_data(mob/user)
	var/list/data = list(
		"faction" = faction,
		"colony" = SSmapping.configs[GROUND_MAP].map_name,
		"government" = get_governing_faction(),
		"closed_for" = colony_closed_time_left() ? DisplayTimeText(colony_closed_time_left(), 1) : null,
		"cleared" = is_faction_cleared(faction),
		"tasks" = list(),
	)
	for(var/datum/faction_task/task AS in GLOB.faction_tasks.tasks_of(faction))
		data["tasks"] += list(list(
			"title" = capitalize(task.short_text),
			"text" = task.text,
			"count" = task.count_text(),
			"done" = task.is_done(),
			"share" = task.is_done() ? 1 : task.progress_share(),
			"details" = task.details(),
		))
	var/datum/clf_cell/cell = GLOB.clf_cell
	if(!length(cell.members) && !length(cell.enemies))
		return data
	if(faction == FACTION_CLF)
		data["goal"] = cell.goals_text()
		data["enemies"] = list()
		for(var/enemy in cell.factions_present())
			var/list/losses = cell.faction_losses(enemy)
			data["enemies"] += list(list("name" = enemy, "out" = losses[1], "total" = losses[2], "withdrawn" = faction_has_withdrawn(enemy), "finished" = cell.is_driven_out(enemy)))
		data["leaders"] = cell.officials_killed
	else if(faction == get_governing_faction() || faction == FACTION_ICC)
		data["goal"] = "Kill or capture every member of the Colonial Liberation Force's cell to topple their chain of command. People may have recruited from the colony does not immediately matter."
	return data

// ---- What the tasks know ----

/// How much of it is done, from 0 to 1.
/datum/faction_task/proc/progress_share()
	return amount ? clamp(progress / amount, 0, 1) : 0

/// What is known about it, a line each.
/datum/faction_task/proc/details()
	return list()

/datum/faction_task/take_prisoners/details()
	. = list("They have to be alive, and one of you has to stand close by. Each person counts once.")
	for(var/datum/mind/prisoner AS in taken)
		. += "Taken: [prisoner.name]"

/datum/faction_task/kill_enemies/details()
	return list("Only fighters count, not colonists.")

/datum/faction_task/get_leader/details()
	if(!wanted_name)
		return list("Nobody seems to be in charge of them yet.")
	return list("Name: [wanted_name]", "Role: [wanted?.assigned_role?.title || "unknown"]", is_done() ? "They are dead or were captured." : "They are still free.")

/datum/faction_task/steal_files/progress_share()
	return amount ? clamp(count_files(faction) / amount, 0, 1) : 0

/datum/faction_task/steal_files/details()
	. = list("Forcing a safe is slow, and sets off an alarm. The files count while one of you carries them, or once they are away from the colony.")
	for(var/obj/item/sensitive_file/file AS in GLOB.sensitive_files)
		if(file.is_held_by(faction))
			var/mob/living/carrier = file.get_carrier()
			. += "[capitalize(file.name)]: [carrier ? "with [carrier.real_name]" : "safe, away from the colony"]"

/datum/faction_task/guard_files/progress_share()
	return is_done() ? 1 : 0

/datum/faction_task/guard_files/details()
	. = list()
	for(var/obj/item/sensitive_file/file AS in GLOB.sensitive_files)
		if(istype(file.loc, /obj/structure/file_safe))
			. += "[capitalize(file.name)]: in its safe in [get_area_name(file, TRUE)]"
		else if(file.is_held_by(faction))
			. += "[capitalize(file.name)]: in our hands"
		else
			. += "[capitalize(file.name)]: missing"

// ---- Where they stand ----

/// Puts a computer in the base of every one of these factions that has none.
/proc/place_objectives_computers(list/factions)
	for(var/obj/machinery/computer/objectives/computer in GLOB.machines)
		factions -= computer.faction
	for(var/faction in factions)
		var/turf/spot = find_objectives_computer_spot(faction)
		if(!spot)
			log_mapping("No place found for the objectives computer of [faction].")
			continue
		var/obj/machinery/computer/objectives/computer = new(spot, faction)
		// It faces away from the wall behind it.
		for(var/direction in list(NORTH, SOUTH, EAST, WEST))
			if(isclosedturf(get_step(spot, direction)))
				computer.setDir(REVERSE_DIR(direction))
				break

/// Close to where the faction talks to its superiors, or else where its people start.
/proc/find_objectives_computer_spot(faction)
	var/list/home = list()
	var/list/elsewhere = list()
	for(var/obj/machinery/computer/communications/console in GLOB.machines)
		if(console.faction != faction || istype(get_area(console), /area/shuttle))
			continue
		// Colonies are full of consoles that are nobody's in particular.
		if(is_ground_level(console.z))
			elsewhere += console
		else
			home += console
	var/list/starts = list()
	for(var/job_type in SSticker.mode.valid_job_types)
		var/datum/job/job = SSjob.GetJobType(job_type)
		if(job?.faction == faction && !istype(job, /datum/job/survivor))
			starts += GLOB.spawns_by_job[job_type]
	for(var/list/centers in list(home, starts, elsewhere))
		for(var/atom/center AS in shuffle(centers))
			var/list/spots = list()
			for(var/turf/open/spot in view(OBJECTIVES_COMPUTER_RANGE, get_turf(center)))
				if(!istype(spot.loc, /area/shuttle) && is_safe_spot(spot) && !(locate(/obj/structure) in spot) && !(locate(/obj/machinery) in spot))
					spots[spot] = get_dist(spot, center)
			if(length(spots))
				sortTim(spots, GLOBAL_PROC_REF(cmp_numeric_asc), associative = TRUE)
				return spots[1]
	return null

#undef OBJECTIVES_COMPUTER_RANGE
#undef CLF_ROSTER_PRINT_TIME
