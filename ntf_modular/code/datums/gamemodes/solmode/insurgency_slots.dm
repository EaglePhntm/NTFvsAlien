/// How many colonists and CLF members it takes for one more soldier: of the governing faction, and of each of the others.
#define COLONISTS_PER_GOVERNMENT_SOLDIER 1
#define COLONISTS_PER_OUTSIDE_SOLDIER 5
/// How many soldiers there may be with nobody to watch over, and the most the others can ever have.
#define GOVERNMENT_SOLDIERS_MIN 8
#define OUTSIDE_SOLDIERS_MIN 2
#define OUTSIDE_SOLDIERS_MAX 10
/// Before the round starts, this share of the players is expected to join as colonists or CLF.
#define EXPECTED_COLONIST_SHARE 0.5
#define SLOT_UPDATE_INTERVAL (30 SECONDS)

/*
 * Whoever runs the colony comes in strength. Every other faction gets one squad and just enough people to lead it:
 * no exosuits, tanks or pilots, and a single synthetic. Soldiers of all sides depend on how many colonists and CLF members there are.
 */
/datum/game_mode/infestation/secret_of_life/insurgency
	/// The slots of a faction that runs the colony, on top of those in valid_job_types.
	var/static/list/government_slots = list(
		FACTION_TERRAGOV = list(
			/datum/job/terragov/medical/medicalofficer = 6,
			/datum/job/terragov/security/security_officer = 6,
			/datum/job/terragov/medical/researcher = 3,
			/datum/job/terragov/silicon/synthetic = 4,
			/datum/job/terragov/squad/engineer = 8,
			/datum/job/terragov/squad/corpsman = 8,
			/datum/job/terragov/squad/leader = 4,
			/datum/job/terragov/squad/specialist = 4,
			/datum/job/terragov/squad/smartgunner = 4,
			/datum/job/moraleofficer = -1,
			/datum/job/worker = -1,
			/datum/job/terragov/squad/standard = 15,
		),
		FACTION_SOM = list(
			/datum/job/som/command/staffofficer = 4,
			/datum/job/som/security/militarypolice = 6,
			/datum/job/som/engineering/tech = 4,
			/datum/job/som/medical/medicalofficer = 6,
			/datum/job/som/silicon/synthetic/som = 4,
			/datum/job/som/squad/medic = 8,
			/datum/job/som/squad/engineer = 8,
			/datum/job/som/squad/leader = 4,
			/datum/job/som/squad/veteran = 4,
			/datum/job/som/squad/standard = 15,
		),
		FACTION_VSD = list(
			/datum/job/vsd_squad/medic = 8,
			/datum/job/vsd_squad/engineer = 8,
			/datum/job/vsd_squad/spec = 4,
			/datum/job/vsd_squad/escort = 2,
			/datum/job/vsd_squad/leader = 4,
			/datum/job/vsd_squad/medical/ripperdoc = 3,
			/datum/job/vsd_squad/silicon/synthetic = 3,
			/datum/job/vsd_squad/standard = 15,
		),
		FACTION_ICC = list(
			/datum/job/icc_squad/medic = 8,
			/datum/job/icc_squad/tech = 8,
			/datum/job/icc_squad/spec = 4,
			/datum/job/icc_squad/leader = 4,
			/datum/job/icc_squad/standard = 15,
		),
		FACTION_CULT = list(
			/datum/job/cult/medic = 8,
			/datum/job/cult/tech = 8,
			/datum/job/cult/specialist = 4,
			/datum/job/cult/leader = 4,
			/datum/job/cult/standard = 15,
		),
	)
	/// The slots of a faction that doesn't. Jobs that are 0 here are closed to it.
	var/static/list/outsider_slots = list(
		FACTION_TERRAGOV = list(
			/datum/job/terragov/command/ceo = 0,
			/datum/job/terragov/command/corpseccommander = 0,
			/datum/job/terragov/command/staffofficer = 1,
			/datum/job/terragov/command/vanguard = 0,
			/datum/job/terragov/command/pilot = 0,
			/datum/job/terragov/command/transportofficer = 0,
			/datum/job/terragov/command/assault_crewman = 0,
			/datum/job/terragov/command/transport_crewman = 0,
			/datum/job/terragov/command/mech_pilot = 0,
			/datum/job/terragov/engineering/chief = 0,
			/datum/job/terragov/engineering/tech = 0,
			/datum/job/terragov/medical/professor = 0,
			/datum/job/terragov/medical/medicalofficer = 1,
			/datum/job/terragov/medical/researcher = 0,
			/datum/job/terragov/security/security_officer = 0,
			/datum/job/terragov/silicon/synthetic = 1,
			/datum/job/terragov/silicon/ai = 0,
			/datum/job/terragov/squad/engineer = 1,
			/datum/job/terragov/squad/corpsman = 1,
			/datum/job/terragov/squad/leader = 1,
			/datum/job/terragov/squad/specialist = 1,
			/datum/job/terragov/squad/smartgunner = 1,
			/datum/job/moraleofficer = 0,
			/datum/job/terragov/squad/standard = 2,
			/datum/job/worker = 2,
		),
		FACTION_SOM = list(
			/datum/job/som/command/staffofficer = 1,
			/datum/job/som/command/pilot = 0,
			/datum/job/som/command/chiefmp = 0,
			/datum/job/som/security/militarypolice = 1,
			/datum/job/som/command/assault_crewman = 0,
			/datum/job/som/command/mech_pilot = 0,
			/datum/job/som/engineering/chief = 0,
			/datum/job/som/engineering/tech = 1,
			/datum/job/som/medical/professor = 0,
			/datum/job/som/medical/medicalofficer = 1,
			/datum/job/som/silicon/synthetic/som = 1,
			/datum/job/som/squad/medic = 1,
			/datum/job/som/squad/engineer = 1,
			/datum/job/som/squad/leader = 1,
			/datum/job/som/squad/veteran = 1,
			/datum/job/som/squad/standard = 2,
		),
		FACTION_VSD = list(
			/datum/job/vsd_squad/silicon/synthetic = 1,
			/datum/job/vsd_squad/standard = 2,
		),
		FACTION_ICC = list(
			/datum/job/icc_squad/medic = 1,
			/datum/job/icc_squad/tech = 1,
			/datum/job/icc_squad/spec = 1,
			/datum/job/icc_squad/leader = 1,
			/datum/job/icc_squad/standard = 2,
		),
	)
	/// The plain soldiers of each faction, whose number follows the colony's.
	var/static/list/soldier_jobs = list(
		FACTION_TERRAGOV = /datum/job/terragov/squad/standard,
		FACTION_SOM = /datum/job/som/squad/standard,
		FACTION_VSD = /datum/job/vsd_squad/standard,
		FACTION_ICC = /datum/job/icc_squad/standard,
	)

/datum/game_mode/infestation/secret_of_life/insurgency/set_valid_job_types()
	var/governing = get_governing_faction()
	for(var/faction in soldier_jobs)
		var/list/slots = faction == governing ? government_slots[faction] : outsider_slots[faction]
		for(var/job_type in slots)
			if(slots[job_type])
				valid_job_types[job_type] = slots[job_type]
			else
				valid_job_types -= job_type
		valid_job_types[soldier_jobs[faction]] = soldier_slots(faction, length(GLOB.ready_players) * EXPECTED_COLONIST_SHARE)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(update_soldier_slots)), SLOT_UPDATE_INTERVAL, TIMER_LOOP|TIMER_UNIQUE)

/// How many plain soldiers a faction may have with this many colonists and CLF members around.
/datum/game_mode/infestation/secret_of_life/insurgency/proc/soldier_slots(faction, colonists)
	if(faction == get_governing_faction())
		return GOVERNMENT_SOLDIERS_MIN + round(colonists / COLONISTS_PER_GOVERNMENT_SOLDIER)
	return min(OUTSIDE_SOLDIERS_MIN + round(colonists / COLONISTS_PER_OUTSIDE_SOLDIER), OUTSIDE_SOLDIERS_MAX)

/// Everybody alive who lives in the colony or fights for the CLF.
/datum/game_mode/infestation/secret_of_life/insurgency/proc/count_colonists()
	. = 0
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		if(person.ckey && (person.get_true_faction() == FACTION_CLF || istype(person.job, /datum/job/survivor)))
			.++

/// Follows the number of colonists. Slots that are taken stay.
/datum/game_mode/infestation/secret_of_life/insurgency/proc/update_soldier_slots()
	if(!SSticker.HasRoundStarted() || (SSjob.ssjob_flags & SSJOB_OVERRIDE_JOBS_START))
		return
	var/colonists = count_colonists()
	for(var/faction in soldier_jobs)
		var/datum/job/soldier = SSjob.GetJobType(soldier_jobs[faction])
		if(!soldier || faction_has_withdrawn(faction))
			continue
		var/slots = max(soldier_slots(faction, colonists), soldier.current_positions)
		if(slots && slots != soldier.total_positions)
			soldier.set_job_positions(slots)

#undef COLONISTS_PER_GOVERNMENT_SOLDIER
#undef COLONISTS_PER_OUTSIDE_SOLDIER
#undef GOVERNMENT_SOLDIERS_MIN
#undef OUTSIDE_SOLDIERS_MIN
#undef OUTSIDE_SOLDIERS_MAX
#undef EXPECTED_COLONIST_SHARE
#undef SLOT_UPDATE_INTERVAL
