/*
 * Colonial Liberation Force: a poorly equipped cell of terrorists that looks like any other group of colonists.
 * They arrive at their base if the map has one and where colonists arrive if not, carry a forged colony ID, and show up in the records under a made-up job.
 * Their guns are old and few. One crate of extra weapons is hidden somewhere on the ground (clf_cache.dm).
 */
/datum/job/clf
	access = list(ACCESS_CLF, ACCESS_CIVILIAN_PUBLIC, ACCESS_ICC_CARGO, ACCESS_CIVILIAN_LOGISTICS) //icc cargo cause they still have colonist ids from days bygone
	minimal_access = list(ACCESS_CLF, ACCESS_CIVILIAN_PUBLIC, ACCESS_ICC_CARGO, ACCESS_CIVILIAN_LOGISTICS)
	paygrade = "CLNST"
	comm_title = "CLF"
	faction = FACTION_CLF
	job_category = JOB_CAT_CLF
	selection_color = "#00ab0bbe"
	supervisors = "your cell leader"
	skills_type = /datum/skills/civilian/survivor/clf
	job_traits = list(TRAIT_CLF)
	display_order = JOB_DISPLAY_ORDER_SURVIVOR
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)
	/// What their forged ID and records say they do for a living.
	var/list/cover_titles = list("Colonist")

/datum/job/clf/return_spawn_turf()
	var/list/spots = GLOB.spawns_by_job[type]
	if(!length(spots))
		spots = length(GLOB.latejoinclfcell) ? GLOB.latejoinclfcell : GLOB.latejoinsurvivor
	return length(spots) ? pick(spots) : null

/datum/job/clf/after_spawn(mob/living/L, mob/M, latejoin = FALSE)
	. = ..()
	if(!ishuman(L))
		return
	var/mob/living/carbon/human/member = L
	member.comm_title = "" // Spoken aloud on the radio, unlike their job.
	SSminimaps.add_marker(member, MINIMAP_FLAG_SURVIVOR, image('ntf_modular/icons/UI_icons/map_blips_job.dmi', null, "survivor"))
	var/datum/action/minimap/survivor/mini = new
	mini.give_action(member)
	var/datum/atom_hud/hud = GLOB.huds[DATA_HUD_SQUAD_CLF]
	hud.add_hud_to(member)
	give_clf_recruiting(member)
	if(!M.mind)
		return
	GLOB.clf_cell.members |= M.mind
	M.mind.store_memory("<b>What the cell wants done:</b> [GLOB.clf_cell.goals_text()]")
	M.mind.store_memory("<b>Sleeper agents</b> among the colonists wake up when they hear the words \"[get_clf_code_phrase()]\", near them or over the radio.")
	var/obj/structure/closet/crate/clf_cache/cache = get_clf_cache()
	if(cache)
		M.mind.store_memory("<b>The cell's weapons cache</b> is hidden in [get_area_name(cache, TRUE)]. Your scrap of map points the way.")

/datum/job/clf/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"You are with the Colonial Liberation Force, a cell of insurgent forces who want every corporation, aliens, government and militia off their home in this planet.
You have a editable colony ID and look like anybody else. Keep it that way until it is time to strike: you have stolen guns, little ammunition and armor. You and your brothers and sisters should source some gear and recruits first.
Your headset has a private channel, <b>[RADIO_TOKEN_CLF]</b>. You recognise other members when you look at them. A crate of weapons is hidden outside, and your scrap of map leads to it.
<b>What the cell wants done:</b> [GLOB.clf_cell.goals_text()]
Sabotage, steal, recruit and ambush. You are not friends with the Cult of Evolution, the xenomorphs or the militia.<br><br>

Your cell recently got an air-drop of unmarked supplies into the colony by a nearby cell, marked on various paper maps as pre-planned, you must hurry and recover it before it is stolen."}
	if(length(GLOB.latejoinclfcell) && SSouterlands.get_road_end())
		. += "\nYour base is underground, out in the outerlands. "
		if(SSouterlands.has_way_over_land())
			. += "Up its ladders, the road that leaves the map to the north leads to the colony, and a tunnel at the southern edge of the colony takes you back."
		else
			. += "Nobody can walk to this colony, so take the van that's parked up its ladders."

/datum/job/clf/standard
	title = "CLF Fighter"
	outfit = /datum/outfit/job/clf/fighter/sawn_off
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	multiple_outfits = TRUE
	outfits = list(
		/datum/outfit/job/clf/fighter/sawn_off,
		/datum/outfit/job/clf/fighter/hunting_rifle,
		/datum/outfit/job/clf/fighter/revolver,
		/datum/outfit/job/clf/fighter/holdout,
		/datum/outfit/job/clf/fighter/machete,
	)

/datum/job/clf/medic
	title = "CLF Medic"
	comm_title = "CLFM"
	outfit = /datum/outfit/job/clf/medic
	skills_type = /datum/skills/civilian/survivor/clf/medic
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	access = list(ACCESS_CLF, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_LOGISTICS, ACCESS_CIVILIAN_MEDICAL)
	minimal_access = list(ACCESS_CLF, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_LOGISTICS, ACCESS_CIVILIAN_MEDICAL)
	cover_titles = list("Doctor Colonist", "Pharmacy Technician Colonist")

/datum/job/clf/tech
	title = "CLF Technician"
	outfit = /datum/outfit/job/clf/tech
	skills_type = /datum/skills/civilian/survivor/clf/tech
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	access = list(ACCESS_CLF, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_LOGISTICS, ACCESS_CIVILIAN_ENGINEERING)
	minimal_access = list(ACCESS_CLF, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_LOGISTICS, ACCESS_CIVILIAN_ENGINEERING)
	cover_titles = list("Technician Colonist", "Miner Colonist")

/datum/job/clf/leader
	title = "CLF Cell Leader"
	comm_title = "CLFL"
	outfit = /datum/outfit/job/clf/leader
	skills_type = /datum/skills/civilian/survivor/clf/leader
	supervisors = "nobody but the people"
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_BOLD_NAME_ON_SELECTION|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	cover_titles = list("Colonist")


/datum/skills/civilian/survivor/clf
	name = "CLF Fighter"
	unarmed = SKILL_UNARMED_DEFAULT
	melee_weapons = SKILL_MELEE_DEFAULT

/datum/skills/civilian/survivor/clf/medic
	name = "CLF Medic"
	medical = SKILL_MEDICAL_PRACTICED
	surgery = SKILL_SURGERY_EXPERT

/datum/skills/civilian/survivor/clf/tech
	name = "CLF Technician"
	construction = SKILL_CONSTRUCTION_EXPERT
	engineer = SKILL_ENGINEER_EXPERT

/datum/skills/civilian/survivor/clf/leader
	name = "CLF Cell Leader"
	leadership = SKILL_LEAD_EXPERT

// Rooms of the CLF's base are defined with the outerlands.
/area/antag_ship/clf_base
	name = "CLF Base"
	requires_power = TRUE
	always_unpowered = FALSE

/obj/effect/landmark/start/job/clf_cell
	icon_state = "Shaft Miner"
	job = /datum/job/clf/standard

/obj/effect/landmark/start/job/clf_cell/medic
	job = /datum/job/clf/medic

/obj/effect/landmark/start/job/clf_cell/tech
	job = /datum/job/clf/tech

/obj/effect/landmark/start/job/clf_cell/leader
	job = /datum/job/clf/leader

/mob/living/carbon/human
	/// The job other people think they have, for anyone whose real one would give them away. Used in the crew records.
	var/cover_title
