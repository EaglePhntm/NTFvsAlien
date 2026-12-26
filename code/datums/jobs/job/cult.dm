/datum/job/cult
	access = list(ACCESS_CULT_CARGO, ACCESS_CULT_TADPOLE, ACCESS_CULT_ENGINEERING, ACCESS_CULT_PRISON, ACCESS_CIVILIAN_PUBLIC)
	minimal_access = list(ACCESS_CULT_CARGO, ACCESS_CULT_TADPOLE, ACCESS_CULT_ENGINEERING, ACCESS_CULT_PRISON, ACCESS_CIVILIAN_PUBLIC)
	skills_type = /datum/skills/crafty
	faction = FACTION_CULT
	shadow_languages = list(/datum/language/xenocommon)
	job_category = JOB_CAT_CULT
	selection_color = "#60008a"
	supervisors = "the xenomorphs and Cultist Sect Leaders"
	minimap_icon = "CLF1"
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)


/datum/job/cult/after_spawn(mob/living/carbon/C, mob/M, latejoin = FALSE)
	. = ..()
	ADD_TRAIT(C, TRAIT_CULTIST, "[type]")
	SSminimaps.add_marker(C, MINIMAP_FLAG_MARINE_CULT, image('ntf_modular/icons/UI_icons/map_blips_job.dmi', null, comm_title))
	var/datum/action/minimap/cult/mini = new
	mini.give_action(C)

/datum/job/cult/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"As a Xeno cultist, you are an ex worker of the colonies or a defector from one of the main factions. Whatever your reasons, you are now a servant of Xenomorphs and the cult of evolution, xenomorphs, the overevolved beings that you must serve.
You can understand but not speak xeno language but they can understand your language already, Obey your Xenomorph masters.
Your primary goal is to serve the hive, and ultimate goal is to liberate the colonies from all forces so the Xenos may reclaim the lands and spread their kind across the sector until all are ascended into xenohood."}

//Cultist
/datum/job/cult/standard
	title = "Cultist"
	paygrade = "CLT"
	comm_title = "CLT"
	outfit = /datum/outfit/job/cult/standard/uzi
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	multiple_outfits = TRUE
	outfits = list(
		/datum/outfit/job/cult/standard/uzi,
		/datum/outfit/job/cult/standard/skorpion,
		/datum/outfit/job/cult/standard/mpi_km,
		/datum/outfit/job/cult/standard/shotgun,
		/datum/outfit/job/cult/standard/garand,
		/datum/outfit/job/cult/standard/fanatic,
		/datum/outfit/job/cult/standard/som_smg,
	)

//Cultist Mender
/datum/job/cult/medic
	title = "Cultist Mender"
	paygrade = "CLTM"
	comm_title = "CLTM"
	minimap_icon = "CLTM"
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	skills_type = /datum/skills/combat_medic/crafty
	outfit = /datum/outfit/job/cult/medic/uzi
	multiple_outfits = TRUE
	outfits = list(
		/datum/outfit/job/cult/medic/uzi,
		/datum/outfit/job/cult/medic/skorpion,
		/datum/outfit/job/cult/medic/paladin,
	)
	access = ALL_CULT_ACCESS
	minimal_access = ALL_CULT_ACCESS
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_MEDIUM,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_MEDIUM,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)

//Cultist Champion
/datum/job/cult/specialist
	title = "Cultist Champion"
	paygrade = "CLTC"
	comm_title = "CLTC"
	minimap_icon = "CLTC"
	skills_type = /datum/skills/champion
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	outfit = /datum/outfit/job/cult/specialist
	access = ALL_CULT_ACCESS
	minimal_access = ALL_CULT_ACCESS
	multiple_outfits = TRUE
	outfits = list(
		/datum/outfit/job/cult/specialist/dpm,
		/datum/outfit/job/cult/specialist/clf_heavyrifle,
		/datum/outfit/job/cult/specialist/clf_heavymachinegun,
	)
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)


//Cultist Sect Leader
/datum/job/cult/leader
	title = "Cultist Sect Leader"
	paygrade = "CLTL"
	comm_title = "CLTL"
	minimap_icon = "CLTL"
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	skills_type = /datum/skills/sl/clf // Named before the cult had a faction of its own.
	outfit = /datum/outfit/job/cult/leader/assault_rifle
	multiple_outfits = TRUE
	outfits = list(
		/datum/outfit/job/cult/leader/assault_rifle,
		/datum/outfit/job/cult/leader/mpi_km,
		/datum/outfit/job/cult/leader/som_rifle,
		/datum/outfit/job/cult/leader/upp_rifle,
		/datum/outfit/job/cult/leader/lmg_d,
	)
	supervisors = "the xenomorphs"
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)

/datum/job/cult/silicon
	job_category = JOB_CAT_SILICON
	selection_color = "#aaee55"

//synthetic
/datum/job/cult/silicon/synthetic/cult
	title = "Cult Synthetic"
	req_admin_notify = TRUE
	comm_title = "Syn"
	paygrade = "Mk.I"
	supervisors = "the xenomorphs and Cult"
	total_positions = 1
	skills_type = /datum/skills/synthetic
	access = ALL_CULT_ACCESS
	minimal_access = ALL_CULT_ACCESS
	display_order = JOB_DISPLAY_ORDER_SYNTHETIC
	faction = FACTION_CULT
	outfit = /datum/outfit/job/civilian/synthetic/cult
	exp_requirements = XP_REQ_EXPERIENCED
	exp_type = EXP_TYPE_REGULAR_ALL
	job_flags = JOB_FLAG_SPECIALNAME|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_ISCOMMAND|JOB_FLAG_BOLD_NAME_ON_SELECTION|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_CAN_SEE_ORDERS|JOB_FLAG_ALWAYS_VISIBLE_ON_MINIMAP|JOB_FLAG_ADDTOMANIFEST
	jobworth = list(
		/datum/job/xenomorph = LARVA_POINTS_SHIPSIDE_STRONG,
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)
	html_description = {"
		<b>Difficulty</b>: Soul Crushing<br /><br />
		<b>You answer to the</b> acting Command Staff and the human crew<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Crash, Nuclear War<br /><br /><br />
		<b>Duty</b>: Maintain the ship and support the crew.
	"}
	minimap_icon = "synth"
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)

/datum/job/cult/silicon/synthetic/cult/get_special_name(client/preference_source)
	return preference_source.prefs.synthetic_name

/datum/job/cult/silicon/synthetic/cult/return_spawn_type(datum/preferences/prefs)
	if(prefs?.synthetic_type == "Early Synthetic")
		return /mob/living/carbon/human/species/early_synthetic
	if(prefs?.synthetic_type == "Robot")
		return /mob/living/carbon/human/species/robot
	return /mob/living/carbon/human/species/synthetic

/datum/job/cult/silicon/synthetic/cult/return_skills_type(datum/preferences/prefs)
	if(prefs?.synthetic_type == "Early Synthetic")
		return /datum/skills/early_synthetic
	return ..()

/datum/job/cult/silicon/synthetic/cult/after_spawn(mob/living/carbon/new_mob, mob/user, latejoin = FALSE)
	. = ..()
	ADD_TRAIT(new_mob, TRAIT_RESEARCHER, "[type]")
	if(!ishuman(new_mob))
		return
	var/mob/living/carbon/human/new_human = new_mob
	var/playtime_mins = user?.client?.get_exp(title)
	if(!playtime_mins || playtime_mins < 1 )
		return
	switch(playtime_mins)
		if(0 to 600) // starting
			new_human.wear_id.paygrade = "Mk.I"
		if(601 to 1500) // 10hrs
			new_human.wear_id.paygrade = "Mk.II"
		if(1501 to 6000) // 25 hrs
			new_human.wear_id.paygrade = "Mk.III"
		if(6001 to 18000) // 100 hrs
			new_human.wear_id.paygrade = "Mk.IV"
		if(18001 to INFINITY) // 300 hrs
			new_human.wear_id.paygrade = "Mk.V"

/datum/job/cult/silicon/synthetic/cult/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"Your primary job is to support and assist all cult departments and personnel on-board.
In addition, being a Synthetic gives you knowledge in every field and specialization possible on-board the ship."}

/datum/job/cult/tech
	title = "Cultist Technomancer"
	paygrade = "CLTW"
	comm_title = "CLTW"
	minimap_icon = "CLT4"
	skills_type = /datum/skills/combat_engineer
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	outfit = /datum/outfit/job/cult/tech
	multiple_outfits = FALSE
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_MEDIUM,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_MEDIUM,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)

/datum/job/cult/mo
	title = "Cultist Archmender"
	paygrade = "MO"
	comm_title = "CLTAM"
	minimap_icon = "CLT2"
	supervisors = "The Hive."
	total_positions = 1
	skills_type = /datum/skills/cmo
	outfit = /datum/outfit/job/cult/mo
	exp_requirements = XP_REQ_EXPERT
	exp_type = EXP_TYPE_REGULAR_ALL
	job_flags = JOB_FLAG_LATEJOINABLE|JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ISCOMMAND|JOB_FLAG_BOLD_NAME_ON_SELECTION|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_ADDTOMANIFEST
	access = ALL_CULT_ACCESS
	minimal_access = ALL_CULT_ACCESS
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_MEDIUM,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_MEDIUM,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)

/datum/job/cult/mo/after_spawn(mob/living/carbon/C, mob/M, latejoin = FALSE)
	. = ..()
	ADD_TRAIT(C, TRAIT_RESEARCHER, "[type]")

//the bigus dickus leader of the cult
/datum/job/cult/messiah
	title = "Cult Messiah"
	paygrade = "CLTMS"
	comm_title = "CLTMS"
	minimap_icon = "CLTMS"
	supervisors = "The Hive."
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ISCOMMAND|JOB_FLAG_BOLD_NAME_ON_SELECTION|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	access = ALL_CULT_ACCESS
	minimal_access = ALL_CULT_ACCESS
	skills_type = /datum/skills/captain
	outfit = /datum/outfit/job/cult/messiah
	multiple_outfits = TRUE
	supervisors = "the xenomorphs"
	jobworth = list(
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_HIGH,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)

/datum/job/cult/messiah/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"You are the current great leader of the cult of evolution, lead your cult from safety and comfort, get them to capture people for the hive and probably sacrifice after,
	or at the same time, whatever you want, you can do it. Well you are still below the queen and the queen mother of the hive."}

//used for modes like colony fall
/datum/job/cult/traitor
	title = "Cultist Agent"
	paygrade = "CLNST"
	faction = FACTION_ICC //disguise ig
	job_category = JOB_CAT_CULT
	outfit = /datum/outfit/job/survivor/assistant/cultagent
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD
	access = list(ALL_CULT_ACCESS, ACCESS_CIVILIAN_MEDICAL, ACCESS_CIVILIAN_ENGINEERING, ACCESS_CIVILIAN_LOGISTICS, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_RESEARCH)
	minimal_access = list(ALL_CULT_ACCESS, ACCESS_CIVILIAN_MEDICAL, ACCESS_CIVILIAN_ENGINEERING, ACCESS_CIVILIAN_LOGISTICS, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_RESEARCH)
	skills_type = /datum/skills/crafty

/datum/outfit/job/survivor/assistant/cultagent
	id = /obj/item/card/id/disguisable/cult
