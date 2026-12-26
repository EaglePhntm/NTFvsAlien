/// Nothing is decided until the colony has been open for a bit, and one side has to stay beaten for this long.
#define INSURGENCY_GRACE (2 MINUTES)

/*
 * The colony's government against the Liberation Force, with the other factions and antagonists in between.
 * The colony is closed to outsiders for the first 20 minutes. The CLF wins by driving every faction out, the government by
 * killing or capturing all of the CLF's original members. Every faction also gets tasks of its own (faction_tasks.dm).
 */
/datum/game_mode/infestation/secret_of_life/insurgency
	name = "Insurgency"
	config_tag = "Insurgency"
	colony_closed_for = 20 MINUTES
	/// The side that is winning right now, and since when.
	var/leading_side
	var/leading_since = 0

/datum/game_mode/infestation/secret_of_life/insurgency/New()
	valid_job_types = valid_job_types.Copy()
	valid_job_types[/datum/job/clf/standard] = 6
	valid_job_types[/datum/job/clf/medic] = 2
	valid_job_types[/datum/job/clf/tech] = 2
	return ..()

/datum/game_mode/infestation/secret_of_life/insurgency/announce()
	to_chat(world, "<b>The current game mode is - Insurgency!</b>")
	to_chat(world, "<b>[get_governing_faction()] runs this colony. The Colonial Liberation Force wants it, and everybody else, gone.</b>")

/datum/game_mode/infestation/secret_of_life/insurgency/post_setup()
	. = ..()
	INVOKE_ASYNC(GLOB.faction_tasks, TYPE_PROC_REF(/datum/faction_task_list, assign), human_factions + FACTION_XENO_NORMAL)
	addtimer(CALLBACK(src, PROC_REF(announce_closed)), 10 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(open_colony)), colony_closed_for)

/datum/game_mode/infestation/secret_of_life/insurgency/proc/announce_closed()
	priority_announce("Insurgents are active in [SSmapping.configs[GROUND_MAP].map_name]. The colony is closed to everybody but its residents and the Colonial Militia for the next [DisplayTimeText(colony_closed_time_left(), 60)].", "Colony Traffic Control", "By order of [get_governing_faction()].")

/datum/game_mode/infestation/secret_of_life/insurgency/proc/open_colony()
	priority_announce("[SSmapping.configs[GROUND_MAP].map_name] is open to all traffic.", "Colony Traffic Control", "By order of [get_governing_faction()].")

/datum/game_mode/infestation/secret_of_life/insurgency/get_status_tab_items(datum/dcs, mob/source, list/items)
	. = ..()
	var/closed = colony_closed_time_left()
	items += closed ? "Colony opens to outsiders in: [DisplayTimeText(closed, 1)]" : "The colony is open"
	for(var/datum/faction_task/task AS in GLOB.faction_tasks.tasks_of(source.get_true_faction()))
		items += "Task: [task.status_text()]"

/// A round here isn't decided by the main factions leaving.
/datum/game_mode/infestation/secret_of_life/insurgency/check_last_faction_standing()
	return FALSE

/datum/game_mode/infestation/secret_of_life/insurgency/check_finished()
	. = ..()
	if(. || round_finished)
		return
	if(colony_closed_time_left())
		return FALSE
	var/side
	if(GLOB.clf_cell.is_beaten())
		side = get_governing_faction()
	else if(length(GLOB.clf_cell.members) && GLOB.clf_cell.has_won())
		side = FACTION_CLF
	if(side != leading_side)
		leading_side = side
		leading_since = world.time
	if(!side || world.time < leading_since + INSURGENCY_GRACE)
		return FALSE
	round_finished = "[side] Major Victory"
	message_admins("Round finished: [round_finished]")
	to_chat(world, span_round_body(side == FACTION_CLF ? "Every faction has been driven out of [SSmapping.configs[GROUND_MAP].map_name]. The colony belongs to the Colonial Liberation Force." : "The last of the Colonial Liberation Force's cell is dead or behind bars. [side] keeps [SSmapping.configs[GROUND_MAP].map_name]."))
	return TRUE

/datum/game_mode/infestation/secret_of_life/insurgency/antag_report()
	return "[..()][GLOB.faction_tasks.report()]"

#undef INSURGENCY_GRACE
