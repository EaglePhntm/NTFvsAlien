/datum/game_mode/infestation/nuclear_war
	name = "Nuclear War"
	config_tag = "Nuclear War"
	silo_scaling = 2
	round_type_flags = MODE_INFESTATION|MODE_LATE_OPENING_SHUTTER_TIMER|MODE_XENO_RULER|MODE_PSY_POINTS|MODE_PSY_POINTS_ADVANCED|MODE_HIJACK_POSSIBLE|MODE_SILO_RESPAWN|MODE_SILOS_SPAWN_MINIONS|MODE_ALLOW_XENO_QUICKBUILD|MODE_FORCE_CUSTOMSQUAD_UI|MODE_MUTATIONS_OBTAINABLE
	round_type_flags2 = MODE_2_NO_ABDUCT
	xeno_abilities_flags = ABILITY_NUCLEARWAR
	time_between_round = 3 HOURS
	valid_job_types = list(
		/datum/job/terragov/command/captain = 1,
		/datum/job/terragov/command/fieldcommander = 1,
		/datum/job/terragov/command/staffofficer = 4,
		/datum/job/terragov/command/pilot = 1,
		/datum/job/terragov/command/transportofficer = 1,
		/datum/job/terragov/engineering/chief = 1,
		/datum/job/terragov/engineering/tech = 2,
		/datum/job/terragov/requisitions/officer = 1,
		/datum/job/terragov/medical/professor = 1,
		/datum/job/terragov/medical/medicalofficer = 4,
		/datum/job/terragov/medical/researcher = 2,
		/datum/job/terragov/civilian/liaison = 2,
		/datum/job/terragov/silicon/synthetic = 1,
		/datum/job/terragov/command/mech_pilot = 0,
		/datum/job/terragov/command/assault_crewman = 0,
		/datum/job/terragov/command/transport_crewman = 1,
		/datum/job/terragov/silicon/ai = 1,
		/datum/job/terragov/squad/engineer = 1,
		/datum/job/terragov/squad/corpsman = 1,
		/datum/job/terragov/squad/specialist = 1,
		/datum/job/terragov/squad/smartgunner = 1,
		/datum/job/terragov/squad/leader = 1,
		/datum/job/terragov/squad/standard = -1,
		/datum/job/xenomorph = FREE_XENO_AT_START,
		/datum/job/xenomorph/queen = 1
	)
	job_points_needed_by_job_type = list(
		/datum/job/terragov/squad/specialist = 20,
		/datum/job/terragov/squad/smartgunner = 20,
		/datum/job/terragov/squad/corpsman = 5,
		/datum/job/terragov/squad/engineer = 5,
		/datum/job/xenomorph = NUCLEAR_WAR_LARVA_POINTS_NEEDED,
	)

	evo_requirements = list(
		/datum/xeno_caste/queen = 8,
		/datum/xeno_caste/king = 12,
		/datum/xeno_caste/dragon = 18,
	)

	max_larva_preg_at_once = 1

/datum/game_mode
///Timer used to track the countdown to hive collapse due to lack of silos or corrupted generators
	var/siloless_hive_timer

	restricted_castes = list(
		/datum/xeno_caste/runner, /datum/xeno_caste/sentinel, /datum/xeno_caste/defender,
		/datum/xeno_caste/hunter, /datum/xeno_caste/warrior, /datum/xeno_caste/spitter, /datum/xeno_caste/bull, /datum/xeno_caste/puppeteer, /datum/xeno_caste/pyrogen, /datum/xeno_caste/wraith,
		/datum/xeno_caste/gorger, /datum/xeno_caste/widow, /datum/xeno_caste/ravager, /datum/xeno_caste/praetorian, /datum/xeno_caste/boiler, /datum/xeno_caste/defiler, /datum/xeno_caste/crusher, /datum/xeno_caste/shrike, /datum/xeno_caste/behemoth, /datum/xeno_caste/warlock, /datum/xeno_caste/chimera, /datum/xeno_caste/reaper,
		/datum/xeno_caste/king, /datum/xeno_caste/dragon
	)

/datum/game_mode/infestation/nuclear_war/post_setup()
	//send survivors
	var/datum/arrival_group/group = SSarrivals.pick_group(length(SSarrivals.waiting_ghosts()), /datum/arrival_group/nuclear_war)
	group?.ask_ghosts()
	// Initialize xeno unlocking
	setup_xeno_unlocks()
	var/client_count = length(GLOB.whitelisted_clients)
	if(client_count >= NUCLEAR_WAR_MECH_MINIMUM_POP_REQUIRED)
		evo_requirements[/datum/xeno_caste/queen] -= 1
	if(client_count >= NUCLEAR_WAR_TANK_MINIMUM_POP_REQUIRED)
		evo_requirements[/datum/xeno_caste/queen] -= 1

	. = ..()

	for(var/hivenumber in GLOB.hive_datums)
		SSpoints.add_strategic_psy_points(hivenumber, 1400)
		SSpoints.add_tactical_psy_points(hivenumber, 300)
		SSpoints.add_biomass_points(hivenumber, 0) // Solely to make sure it isn't null.

	for(var/obj/effect/landmark/corpsespawner/corpse AS in GLOB.corpse_landmarks_list)
		corpse.create_mob()

	for(var/mob/living/carbon/xenomorph/larva/xeno in GLOB.alive_xeno_list)
		xeno.evolution_stored = xeno.xeno_caste.evolution_threshold //Immediate roundstart evo for larva.

	for(var/i in GLOB.nuke_spawn_locs)
		new /obj/machinery/nuclearbomb(i)
	generate_nuke_disk_spawners()

	RegisterSignal(SSdcs, COMSIG_GLOB_NUKE_EXPLODED, PROC_REF(on_nuclear_explosion))
	RegisterSignal(SSdcs, COMSIG_GLOB_NUKE_DEFUSED, PROC_REF(on_nuclear_defuse))
	RegisterSignal(SSdcs, COMSIG_GLOB_NUKE_START, PROC_REF(on_nuke_started))
	for(var/obj/item/teleporter_kit/indestructible/teles in GLOB.indestructible_teleporters)
		teles.set_destructible(TRUE)

/datum/game_mode/infestation/nuclear_war/proc/setup_xeno_unlocks()
	var/drop_time = shutters_drop_time
	// Unlocks: Tier 1 at start, Tier 2 at 1/3, Tier 3 at 2/3, Tier 4 at drop
	addtimer(CALLBACK(src, PROC_REF(unlock_stage), 1), deploy_time_lock * 0.33)
	addtimer(CALLBACK(src, PROC_REF(unlock_stage), 2), deploy_time_lock * 0.66)
	addtimer(CALLBACK(src, PROC_REF(unlock_stage), 3), deploy_time_lock)

/datum/game_mode/infestation/nuclear_war/proc/unlock_stage(stage)
	var/list/unlocks
	switch(stage)
		if(1)
			unlocks = GLOB.xeno_types_tier_one
			for(var/mob/living/carbon/xenos in GLOB.xeno_mob_list)
				xenos.balloon_alert(xenos, "The hive can now support tier 1 castes.")
		if(2)
			unlocks = GLOB.xeno_types_tier_two
			for(var/mob/living/carbon/xenos in GLOB.xeno_mob_list)
				xenos.balloon_alert(xenos, "The hive can now support tier 2 castes.")
		if(3)
			unlocks = GLOB.xeno_types_tier_three + GLOB.xeno_types_tier_four
			for(var/mob/living/carbon/xenos in GLOB.xeno_mob_list)
				xenos.balloon_alert(xenos, "The hive can now support all tiers of castes.")

	for(var/caste_type in unlocks)
		restricted_castes -= caste_type

///Called by [/datum/hive_status/normal/handle_ruler_timer()] after [NUCLEAR_WAR_HIVEMIND_COLLAPSE] elapses to end the round
/datum/game_mode/infestation/nuclear_war/orphan_hivemind_collapse()
	if(round_finished)
		return
	if(round_stage == INFESTATION_MARINE_CRASHING)
		priority_announce("The hive has collapsed due to lack of rulership.", "Orphan hivemind collapse", type = ANNOUNCEMENT_PRIORITY)
		round_finished = MODE_INFESTATION_M_MINOR
		return
	priority_announce("The hive has collapsed due to lack of rulership.  Marines win!", "Orphan hivemind collapse", type = ANNOUNCEMENT_PRIORITY)
	round_finished = MODE_INFESTATION_M_MAJOR

/datum/game_mode/infestation/nuclear_war/update_silo_death_timer(datum/hive_status/silo_owner)
	if(!(silo_owner.hive_flags & HIVE_CAN_COLLAPSE_FROM_SILO))
		return

	//handle potential stopping
	if(round_stage != INFESTATION_MARINE_DEPLOYMENT)
		if(siloless_hive_timer)
			deltimer(siloless_hive_timer)
			siloless_hive_timer = null
		return
	if(length(GLOB.xeno_resin_silos_by_hive[XENO_HIVE_NORMAL]))
		if(siloless_hive_timer)
			deltimer(siloless_hive_timer)
			siloless_hive_timer = null
			silo_owner.xeno_message("A new silo has been laid! Hive collapse has been averted. Defend it and recorrupt generators to prevent future collapse.", "xenoannounce", 6, TRUE)
			priority_announce("A new silo has been laid! Destroy the new silo before generators are recorrupted to resume hive collapse.", "Hive Collapse Averted", type = ANNOUNCEMENT_PRIORITY)
		return
	if(GLOB.corrupted_generators > 0)
		if(siloless_hive_timer)
			deltimer(siloless_hive_timer)
			siloless_hive_timer = null
			silo_owner.xeno_message("A generator has been corrupted! Hive collapse has been averted. Defend it and lay a new silo to prevent future collapse.", "xenoannounce", 6, TRUE)
			priority_announce("A generator has been corrupted! Decorrupt the generators before a new silo is laid to resume hive collapse.", "Hive Collapse Averted", type = ANNOUNCEMENT_PRIORITY)
		return
	//handle starting
	if(siloless_hive_timer)
		return

	silo_owner.xeno_message("We don't have any silos or corrupted generators! The hive will collapse if nothing is done.", "xenoannounce", 6, TRUE)
	priority_announce("Psychic distress waves detected from the xenomorph hive, imminent hive collapse in [NUCLEAR_WAR_SILO_COLLAPSE/10] seconds. Prevent xenomorphs from laying a new silo or recorrupting generators.", "Imminent Hive Collapse Detected", type = ANNOUNCEMENT_PRIORITY)
	siloless_hive_timer = addtimer(CALLBACK(src, PROC_REF(siloless_hive_collapse)), NUCLEAR_WAR_SILO_COLLAPSE, TIMER_STOPPABLE)
	signal_siloless_collapse()

/datum/game_mode/infestation/nuclear_war/check_finished()
	if(round_finished)
		return TRUE

	if(world.time < (SSticker.round_start_time + 2 MINUTES))
		return FALSE

	var/list/living_player_list = count_humans_and_xenos(count_flags = COUNT_IGNORE_ALIVE_SSD|COUNT_IGNORE_XENO_SPECIAL_AREA| COUNT_CULT_TOWARDS_XENOS | COUNT_GREENOS_TOWARDS_MARINES )
	var/num_humans = living_player_list[1]
	var/num_xenos = living_player_list[2]
	var/num_humans_ship = living_player_list[3]

	if(SSevacuation.dest_status == NUKE_EXPLOSION_FINISHED)
		message_admins("Round finished: [MODE_GENERIC_DRAW_NUKE]") //ship blows, no one wins
		round_finished = MODE_GENERIC_DRAW_NUKE
		return TRUE

	if(round_stage == INFESTATION_DROPSHIP_CAPTURED_XENOS)
		message_admins("Round finished: [MODE_INFESTATION_X_MINOR]")
		round_finished = MODE_INFESTATION_X_MINOR
		return TRUE

	switch(planet_nuked)
		if(INFESTATION_NUKE_COMPLETED)
			message_admins("Round finished: [MODE_INFESTATION_M_MINOR]") //marines managed to nuke the colony
			round_finished = MODE_INFESTATION_M_MINOR
			return TRUE
		if(INFESTATION_NUKE_COMPLETED_SHIPSIDE)
			message_admins("Round finished: [MODE_INFESTATION_X_MAJOR]") //marines managed to nuke their own ship
			round_finished = MODE_INFESTATION_X_MAJOR
			return TRUE
		if(INFESTATION_NUKE_COMPLETED_OTHER)
			message_admins("Round finished: [MODE_INFESTATION_X_MINOR]") //marines managed to nuke transit or something
			round_finished = MODE_INFESTATION_X_MINOR
			return TRUE

	if(!num_humans)
		if(!num_xenos)
			message_admins("Round finished: [MODE_INFESTATION_DRAW_DEATH]") //everyone died at the same time, no one wins
			round_finished = MODE_INFESTATION_DRAW_DEATH
			return TRUE
		message_admins("Round finished: [MODE_INFESTATION_X_MAJOR]") //xenos wiped out ALL the marines without hijacking, xeno major victory
		round_finished = MODE_INFESTATION_X_MAJOR
		return TRUE
	if(!num_xenos)
		if(round_stage == INFESTATION_MARINE_CRASHING)
			message_admins("Round finished: [MODE_INFESTATION_M_MINOR]") //marines lost the ground operation but managed to wipe out Xenos on the ship at a greater cost, minor victory
			round_finished = MODE_INFESTATION_M_MINOR
			return TRUE
		message_admins("Round finished: [MODE_INFESTATION_M_MAJOR]") //marines win big
		round_finished = MODE_INFESTATION_M_MAJOR
		return TRUE
	if(round_stage == INFESTATION_MARINE_CRASHING && !num_humans_ship)
		if(SSevacuation.human_escaped > SSevacuation.initial_human_on_ship * 0.5)
			message_admins("Round finished: [MODE_INFESTATION_X_MINOR]") //xenos have control of the ship, but most marines managed to flee
			round_finished = MODE_INFESTATION_X_MINOR
			return
		message_admins("Round finished: [MODE_INFESTATION_X_MAJOR]") //xenos wiped our marines, xeno major victory
		round_finished = MODE_INFESTATION_X_MAJOR
		return TRUE
	return FALSE
