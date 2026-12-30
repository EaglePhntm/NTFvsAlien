/// Nothing is decided until the colony has been open for a bit, and one side has to stay beaten for this long.
#define INSURGENCY_GRACE (2 MINUTES)

/*
 * The colony's government against the Liberation Force, with the other factions and antagonists in between.
 * The colony is closed to outsiders for the first 20 minutes, which the CLF can use to prepare. The CLF wins by driving every faction out, the government by
 * killing or capturing all of the CLF's original members. Every faction also gets tasks of its own (faction_tasks.dm).
 */
/datum/game_mode/infestation/secret_of_life/insurgency
	name = "Insurgency"
	config_tag = "Insurgency"
	colony_closed_for = 20 MINUTES
	round_type_flags = MODE_INFESTATION|MODE_PSY_POINTS|MODE_PSY_POINTS_ADVANCED|MODE_HIJACK_POSSIBLE|MODE_SILO_RESPAWN|MODE_ALLOW_XENO_QUICKBUILD|MODE_MUTATIONS_OBTAINABLE|MODE_XENO_GRAB_DEAD_ALLOWED|MODE_ALLOW_MARINE_QUICKBUILD|MODE_SILOS_SPAWN_MINIONS
	round_type_flags2 = MODE_2_CAMPAIGN_LITE_SUPPORT|MODE_2_NO_ABDUCT|MODE_2_SINGLE_USE_NUKE_DISK_GENERATOR|MODE_2_CHILL_RULES|MODE_2_ANTAGS|MODE_2_OUTERLANDS_TRAVEL|MODE_2_ARRIVALS|MODE_2_DISALLOW_RECLONE
	/// The side that is winning right now, and since when.
	var/leading_side
	var/leading_since = 0
	//unaltered job list before colony governing faction slot alterations and auto balance due pop
	valid_job_types = list(
		/datum/job/terragov/command/ceo = 1,
		// /datum/job/terragov/command/nm_ceo = 1,
		/datum/job/terragov/command/captain = 1,
		/datum/job/terragov/command/fieldcommander = 1,
		/datum/job/terragov/command/corpseccommander = 1,
		/datum/job/terragov/command/staffofficer = 4,
		/datum/job/terragov/command/vanguard = 2,
		/datum/job/terragov/command/pilot = 1,
		/datum/job/terragov/command/transportofficer = 2,
		/datum/job/terragov/command/assault_crewman = 2,
		/datum/job/terragov/command/transport_crewman = 2,
		/datum/job/terragov/command/mech_pilot = 1,
		/datum/job/terragov/engineering/chief = 1,
		/datum/job/terragov/engineering/tech = 2,
		/datum/job/terragov/requisitions/officer = 1,
		/datum/job/terragov/medical/professor = 1,
		/datum/job/terragov/medical/medicalofficer = 3,
		/datum/job/terragov/security/security_officer = 4,
		/datum/job/terragov/medical/researcher = 2,
		/datum/job/terragov/civilian/liaison = 1,
		/datum/job/terragov/silicon/synthetic = 2,
		/datum/job/terragov/silicon/ai = 1,
		/datum/job/terragov/squad/engineer = 2,
		/datum/job/terragov/squad/corpsman = 2,
		/datum/job/terragov/squad/leader = 2,
		/datum/job/terragov/squad/specialist = 2,
		/datum/job/terragov/squad/smartgunner = 2,
		/datum/job/terragov/squad/standard = 6,
		/datum/job/moraleofficer = 2,
		/datum/job/worker = 5,
		/datum/job/survivor/civilian = -1,
		/datum/job/survivor/scientist = 2,
		/datum/job/survivor/doctor = 6,
		/datum/job/survivor/liaison = 1,
		/datum/job/survivor/security = 3,
		/datum/job/survivor/civilian = -1,
		/datum/job/survivor/chef = 1,
		/datum/job/survivor/botanist = 1,
		/datum/job/survivor/atmos = 2,
		/datum/job/survivor/chaplain = 1,
		/datum/job/survivor/miner = 2,
		/datum/job/survivor/salesman = 1,
		/datum/job/survivor/non_deployed_operative = 2,
		/datum/job/survivor/prisoner = 2,
		/datum/job/survivor/maid = 3,
		/datum/job/survivor/bartender = 1,
		/datum/job/survivor/chemist = 1,
		/datum/job/survivor/roboticist = 1,
		/datum/job/survivor/synth = 2,
		/datum/job/som/silicon/synthetic/som = 2,
		/datum/job/som/command/commander = 1,
		/datum/job/som/command/fieldcommander = 1,
		/datum/job/som/command/staffofficer = 2,
		/datum/job/som/command/pilot = 1,
		/datum/job/som/command/chiefmp = 1,
		/datum/job/som/security/militarypolice = 4,
		/datum/job/som/command/assault_crewman = 2,
		/datum/job/som/command/mech_pilot = 1,
		/datum/job/som/requisitions/officer = 1,
		/datum/job/som/engineering/chief = 1,
		/datum/job/som/engineering/tech = 2,
		/datum/job/som/medical/professor = 1,
		/datum/job/som/medical/medicalofficer = 2,
		/datum/job/som/squad/standard = 6,
		/datum/job/som/squad/medic = 2,
		/datum/job/som/squad/engineer = 2,
		/datum/job/som/squad/leader = 2,
		/datum/job/som/squad/veteran = 2,
		/datum/job/clf/standard = 5,
		/datum/job/clf/medic = 2,
		/datum/job/clf/tech = 2,
		/datum/job/clf/leader = 1,
		/datum/job/vsd_squad/standard = 2,
		/datum/job/vsd_squad/medic = 1,
		/datum/job/vsd_squad/engineer = 1,
		/datum/job/vsd_squad/spec = 1,
		/datum/job/vsd_squad/escort = 1,
		/datum/job/vsd_squad/silicon/synthetic = 1,
		/datum/job/vsd_squad/leader = 1,
		/datum/job/vsd_squad/medical/ripperdoc = 1,
		/datum/job/icc_squad/standard = 4,
		/datum/job/icc_squad/medic = 2,
		/datum/job/icc_squad/tech = 2,
		/datum/job/icc_squad/spec = 2,
		/datum/job/icc_squad/leader = 2,
		/datum/job/icc/commander = 1,
		/datum/job/icc/fieldcommander = 1,
		/datum/job/terragov/civilian/liaison_archercorp = 1,
		/datum/job/terragov/civilian/liaison_novamed = 1,
		/datum/job/terragov/civilian/liaison_transco = 1,
		/datum/job/icc/liaison_cm = 1,
		/datum/job/cult/liaison_cult = 1,
		/datum/job/som/civilian/liaison_som = 1,
		/datum/job/vsd_squad/liaison_kurogane = 1,
		/datum/job/icc/department_head = 4,
		/datum/job/icc/security/marshal = 1,
		/datum/job/icc/security/investigator = 2,
		/datum/job/icc/security/deputy = 6,
		/datum/job/icc/security/paramedic = 2,
		/datum/job/icc/security/prison_guard = 3,
	)

/datum/game_mode/infestation/secret_of_life/insurgency/announce()
	to_chat(world, "<b>The current game mode is - Insurgency!</b>")
	to_chat(world, "<b>[get_governing_faction()] is affiliated to this colony, surely it is another peaceful week...</b>")

/datum/game_mode/infestation/secret_of_life/insurgency/post_setup()
	. = ..()
	INVOKE_ASYNC(GLOB.faction_tasks, TYPE_PROC_REF(/datum/faction_task_list, assign), human_factions + FACTION_XENO_NORMAL)
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(place_objectives_computers), human_factions.Copy())
	addtimer(CALLBACK(src, PROC_REF(open_colony)), colony_closed_for)

/datum/game_mode/infestation/secret_of_life/insurgency/proc/open_colony()
	for(var/factionsies in SSticker.mode.human_factions)
		faction_announce("[factionsies] is now authorized to deploy into the [SSmapping.configs[GROUND_MAP].map_name].", "[factionsies] High Command", "Operation is a go.", to_faction = factionsies)
	var/sound/sound = sound(get_sfx(SFX_QUEEN), channel = CHANNEL_ANNOUNCEMENTS, volume = 50)
	for(var/mob/hearer in GLOB.alive_xeno_list_hive[XENO_HIVE_NORMAL])
		SEND_SOUND(hearer, sound)
		to_chat(hearer, assemble_alert(
			title = "Queen Mother Report",
			subtitle = "The Queen Mother reaches into your mind...",

			message = "To my children and their Queen,<br>The path is clear now towards the nearby tall nest.",

			color_override = "purple"
		))
	toggle_pop_locks()


/datum/game_mode/infestation/secret_of_life/insurgency/get_status_tab_items(datum/dcs, mob/source, list/items)
	. = ..()
	var/closed = colony_closed_time_left()
	items += closed ? "Colony opens to outsiders in: [DisplayTimeText(closed, 1)]" : "The colony is open"
	if(!isxeno(source)) // Everybody else has a computer for it.
		return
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
