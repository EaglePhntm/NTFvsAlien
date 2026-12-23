/datum/game_mode/infestation/crash/zombie
	name = "Zombie Crash"
	config_tag = "Zombie Crash"
	round_type_flags = MODE_ALLOW_MARINE_QUICKBUILD|MODE_APC_ALL_ACCESS|MODE_XENO_GRAB_DEAD_ALLOWED|MODE_INFESTATION|MODE_PSY_POINTS|MODE_SILO_RESPAWN|MODE_MUTATIONS_OBTAINABLE|MODE_BUFFED_XENO_ABILITIES
	xeno_abilities_flags = ABILITY_ALL_GAMEMODE //Non pvp
	round_type_flags2 = MODE_2_CAMPAIGN_LITE_SUPPORT|MODE_2_SINGLE_USE_NUKE_DISK_GENERATOR|MODE_2_CHILL_RULES|MODE_2_ALLOW_LOADOUTS
	required_players = 1
	valid_job_types = list(
		/datum/job/terragov/squad/standard = -1,
		/datum/job/terragov/squad/engineer = 3,
		/datum/job/terragov/squad/corpsman = 1,
		/datum/job/terragov/squad/smartgunner = 1,
		/datum/job/terragov/squad/specialist = 1,
		/datum/job/terragov/squad/leader = 1,
		/datum/job/terragov/medical/professor = 1,
		/datum/job/terragov/silicon/synthetic = 1,
		/datum/job/terragov/command/fieldcommander = 1,
		/datum/job/xenomorph = 3,
	)
	job_points_needed_by_job_type = list(
		/datum/job/terragov/squad/smartgunner = 20,
		/datum/job/terragov/squad/specialist = 20,
		/datum/job/terragov/squad/corpsman = 5,
		/datum/job/terragov/squad/engineer = 5,
		/datum/job/xenomorph = CRASH_LARVA_POINTS_NEEDED,
	)
	whitelist_ship_maps = null
	blacklist_ground_maps = list(MAP_COLONY1, MAP_BIG_RED, MAP_DELTA_STATION, MAP_LV_624, MAP_LV_624BASES, MAP_WHISKEY_OUTPOST, MAP_OSCAR_OUTPOST, MAP_FORT_PHOBOS, MAP_CHIGUSA, MAP_LAVA_OUTPOST, MAP_CORSAT, MAP_KUTJEVO_REFINERY, MAP_BLUESUMMERS, MAP_SECTOR_ALPHA)
	time_between_round = 1 HOURS
	xenorespawn_time = 3 MINUTES
	max_larva_preg_at_once = 3

/datum/game_mode/infestation/crash/zombie/can_start(bypass_checks = FALSE)
	if(!(config_tag in SSmapping.configs[GROUND_MAP].gamemodes) && !bypass_checks)
		log_world("attempted to start [name] on "+SSmapping.configs[GROUND_MAP].map_name+" which doesn't support it.")
		// start a gamemode vote, in theory this should never happen.
		addtimer(CALLBACK(SSvote, TYPE_PROC_REF(/datum/controller/subsystem/vote, initiate_vote), "gamemode", "SERVER"), 10 SECONDS)
		return FALSE
	if(length(GLOB.ready_players) < required_players && !bypass_checks)
		to_chat(world, "<b>Unable to start [name].</b> Not enough players, [required_players] players needed.")
		return FALSE
	if(!set_valid_job_types() && !bypass_checks)
		return FALSE
	if(!set_valid_squads() && !bypass_checks)
		return FALSE
	return TRUE

/datum/game_mode/infestation/crash/zombie/post_setup()
	. = ..()
	balance_scales()
	var/list/z_levels = SSmapping.levels_by_any_trait(list(ZTRAIT_GROUND))
	for(var/obj/effect/landmark/corpsespawner/corpse AS in GLOB.corpse_landmarks_list)
		if(!(corpse.z in z_levels))
			continue
		corpse.create_zombie()

	GLOB.xeno_stat_multiplicator_buff = ZOMBIE_CRASH_XENO_STAT_MULTIPLIER

	for(var/i in (GLOB.zombie_spawner_turfs + GLOB.xeno_resin_silo_turfs))
		new /obj/effect/ai_node/spawner/zombie(i)
		for(var/obj/structure/xeno/xeno_struct in i)
			qdel(xeno_struct)
	for(var/i in GLOB.zombie_crash_vendor_landmarks)
		new /obj/machinery/marine_selector/zombie_crash(get_turf(i))
	for(var/i in GLOB.sentry_crate_spawns)
		new /obj/item/storage/box/crate/sentry/incendiary(get_turf(i))
	for(var/i in GLOB.corrupted_larva_spawns)
		new /mob/living/carbon/xenomorph/larva/Corrupted/iff(get_turf(i))

	new /obj/structure/xeno/silo(get_turf(shuttle))

	for(var/i in GLOB.alive_xeno_list_hive[XENO_HIVE_NORMAL])
		if(isxenolarva(i)) // Larva
			var/mob/living/carbon/xenomorph/larva/X = i
			X.evolution_stored = X.xeno_caste.evolution_threshold //Immediate roundstart evo for larva.
		else // Handles Shrike etc
			var/mob/living/carbon/xenomorph/X = i
			X.upgrade_stored = X.xeno_caste.upgrade_threshold

	addtimer(CALLBACK(src, PROC_REF(balance_scales)), 1 SECONDS)
	RegisterSignal(SSdcs, COMSIG_GLOB_ZOMBIE_TUNNEL_DESTROYED, PROC_REF(on_tunnel_destroyed))
	RegisterSignal(SSdcs, COMSIG_GLOB_DISK_GENERATED, PROC_REF(disk_printed))


/datum/game_mode/infestation/crash/zombie/on_nuke_started(datum/source, obj/machinery/nuclearbomb/nuke)
	var/datum/hive_status/normal/HS = GLOB.hive_datums[XENO_HIVE_NORMAL]
	var/area_name = get_area_name(nuke)
	HS.xeno_message("An overwhelming wave of acknowledgement ripples throughout the hive... A antimatter bomb been activated[area_name ? " in [area_name]":""]!")
	HS.set_all_xeno_trackers(nuke)

/// When any zombie tunnel is destroyed, check if the round should end & grant vendor points.
/datum/game_mode/infestation/crash/zombie/proc/on_tunnel_destroyed(datum/source)
	SIGNAL_HANDLER
	check_finished()
	give_all_humans_points(ZOMBIE_CRASH_POINTS_PER_TUNNEL_MIN, ZOMBIE_CRASH_POINTS_PER_TUNNEL_MIN, ZOMBIE_CRASH_POINTS_PER_TUNNEL_MAX)
	SSpoints.add_tactical_psy_points(XENO_HIVE_CORRUPTED, ZOMBIE_CRASH_TACTICAL_PSY_POINTS_PER_TUNNEL)
	SSpoints.add_strategic_psy_points(XENO_HIVE_CORRUPTED, ZOMBIE_CRASH_STRATEGIC_PSY_POINTS_PER_TUNNEL)

/datum/game_mode/infestation/crash/zombie/on_disk_segment_completed(datum/source, obj/machinery/computer/code_generator/nuke/generating_computer)
	. = ..()
	global_rally_zombies(generating_computer, TRUE)
	give_all_humans_points(ZOMBIE_CRASH_POINTS_PER_CYCLE_MIN, ZOMBIE_CRASH_POINTS_PER_CYCLE_MIN, ZOMBIE_CRASH_POINTS_PER_CYCLE_MAX)
	SSpoints.add_tactical_psy_points(XENO_HIVE_CORRUPTED, ZOMBIE_CRASH_TACTICAL_PSY_POINTS_PER_CYCLE)
	SSpoints.add_strategic_psy_points(XENO_HIVE_CORRUPTED, ZOMBIE_CRASH_STRATEGIC_PSY_POINTS_PER_CYCLE)

/// Evenly distributes an amount of points to all alive humans who are actively playing. Minimum/maximum points scales on population.
/datum/game_mode/infestation/crash/zombie/proc/give_all_humans_points(flat, minimum, maximum)
	if(!length(GLOB.zombie_crash_vendors))
		return
	var/list/mob/living/carbon/human/human_list = list()
	for(var/mob/living/carbon/human/possible_active_human in GLOB.alive_human_list_faction[FACTION_TERRAGOV])
		if(!possible_active_human.client && possible_active_human.afk_status == MOB_DISCONNECTED)
			continue
		human_list += possible_active_human
	var/num_humans = length(human_list)
	if(!num_humans)
		return
	var/vendor_points_to_reward = flat + ((maximum - minimum) * (num_humans / HIGH_MARINE_POP_ZOMBIE_CRASH))
	var/vendor_points_per_alive_marine = ROUND_UP(vendor_points_to_reward / num_humans)
	var/obj/machinery/marine_selector/zombie_crash/zcrash_vendor = GLOB.zombie_crash_vendors[1]
	for(var/mob/living/carbon/human/human AS in human_list)
		if(!human.job)
			continue
		zcrash_vendor.add_personal_points(human, vendor_points_per_alive_marine)

///Counts humans, corrupted xenos and zombies not in valhalla
/datum/game_mode/infestation/crash/zombie/proc/count_humans_xenos_and_zombies(list/z_levels = SSmapping.levels_by_any_trait(list(ZTRAIT_MARINE_MAIN_SHIP, ZTRAIT_GROUND, ZTRAIT_RESERVED)), count_flags)
	var/num_humans = 0
	var/num_zombies = 0
	var/num_xenos = 0

	for(var/z in z_levels)
		for(var/mob/living/carbon/human/H  in GLOB.humans_by_zlevel["[z]"])
			if(!istype(H)) // Small fix?
				continue
			if(H.faction == FACTION_ZOMBIE)
				num_zombies++
				continue
			if(count_flags & COUNT_IGNORE_HUMAN_SSD && !H.client && H.afk_status == MOB_DISCONNECTED)
				continue
			if(isspaceturf(H.loc))
				continue
			num_humans++

		for(var/mob/living/carbon/xenomorph/xeno in GLOB.hive_datums[XENO_HIVE_CORRUPTED].xenos_by_zlevel["[z]"])
			if(!istype(xeno)) // Small fix?
				continue
			if(!xeno.client && xeno.afk_status == MOB_DISCONNECTED)
				continue
			if(is_xeno_in_forbidden_zone(xeno))
				continue
			if(isspaceturf(xeno.loc))
				continue
			if(xeno.xeno_caste.upgrade == XENO_UPGRADE_BASETYPE) //Ais don't count
				continue
			// Never count hivemind
			if(isxenohivemind(xeno))
				continue

			num_xenos++
	return list(num_humans, num_zombies, num_xenos)

/datum/game_mode/infestation/crash/zombie/can_ghosts_join_as_zombies()
	var/list/living_player_list = count_humans_xenos_and_zombies(count_flags = COUNT_IGNORE_HUMAN_SSD)
	return living_player_list[1] >= ZOMBIE_CRASH_MINIMUM_MARINES_FOR_SENTIENT_ZOMBIE

/datum/game_mode/infestation/crash/zombie/balance_scales()
	if(GLOB.zombie_spawners == 0)
		return

	var/list/living_player_list = count_humans_xenos_and_zombies(count_flags = COUNT_IGNORE_HUMAN_SSD)
	var/num_humans = living_player_list[1] + living_player_list[3]
	var/num_zombies = living_player_list[2]

	GLOB.maximum_allowed_possessed_zombies = floor(num_humans / ZOMBIE_SENTIENT_TO_HUMAN_RATIO)

	if(num_zombies * 0.125 >= num_humans) // if there's too much zombies, don't spawn even more
		for(var/obj/effect/ai_node/spawner/zombie/spawner AS in GLOB.zombie_spawners)
			if(!spawner.threat_warning)
				SSspawning.spawnerdata[spawner].max_allowed_mobs = 0
				spawner.maxamount = 0
		return
	for(var/obj/effect/ai_node/spawner/zombie/spawner AS in GLOB.zombie_spawners)
		if(!spawner.threat_warning)
			var/new_spawn_cap = round(num_humans * 8 / length(GLOB.zombie_spawners))
			SSspawning.spawnerdata[spawner].max_allowed_mobs = new_spawn_cap
			spawner.maxamount = new_spawn_cap

/datum/game_mode/infestation/crash/zombie/get_adjusted_jobworth_list(list/jobworth_list)
	return jobworth_list

/datum/game_mode/infestation/crash/zombie/check_finished(force_end)
	if(round_finished)
		return TRUE

	if(!shuttle_landed && !force_end)
		return FALSE

	if(!length(GLOB.zombie_spawners))
		message_admins("Round finished: [MODE_INFESTATION_M_MAJOR]") //marines destroyed all zombie spawners
		round_finished = MODE_INFESTATION_M_MAJOR
		return TRUE

	var/list/living_player_list = count_humans_and_xenos(count_flags = COUNT_IGNORE_ALIVE_SSD | COUNT_GREENOS_TOWARDS_MARINES)
	var/num_humans = living_player_list[1]
	if(num_humans && planet_nuked == INFESTATION_NUKE_NONE && marines_evac == CRASH_EVAC_NONE && !force_end)
		return FALSE

	switch(planet_nuked)
		if(INFESTATION_NUKE_NONE)
			if(!num_humans)
				message_admins("Round finished: [MODE_ZOMBIE_Z_MAJOR]") //zombies wiped out ALL the marines
				round_finished = MODE_ZOMBIE_Z_MAJOR
				return TRUE
			if(marines_evac != CRASH_EVAC_NONE && !length(GLOB.active_nuke_list)) //if a nuke is ticking, wait for it to explode or be defused
				message_admins("Round finished: [MODE_ZOMBIE_Z_MINOR]") //marines evaced without a nuke
				round_finished = MODE_ZOMBIE_Z_MINOR
				return TRUE

		if(INFESTATION_NUKE_COMPLETED)
			if(marines_evac == CRASH_EVAC_NONE)
				message_admins("Round finished: [MODE_INFESTATION_M_MINOR]") //marines nuked the planet but didn't evac
				round_finished = MODE_INFESTATION_M_MINOR
				return TRUE
			message_admins("Round finished: [MODE_INFESTATION_M_MAJOR]") //marines nuked the planet and managed to evac
			round_finished = MODE_INFESTATION_M_MAJOR
			return TRUE

		if(INFESTATION_NUKE_COMPLETED_SHIPSIDE, INFESTATION_NUKE_COMPLETED_OTHER)
			message_admins("Round finished: [MODE_GENERIC_DRAW_NUKE]") //marines nuked themselves somehow
			round_finished = MODE_GENERIC_DRAW_NUKE
			return TRUE
	return FALSE

/datum/game_mode/infestation/crash/zombie/announce()
	priority_announce(
		title = "Mission classification: Biohazard Containment",
		message = "Scheduled for landing in T-[CRASH_DELAY_TIME / 600] Minutes. \
		Prepare for landing. Phrenetic reports about an unidentified disease rapidly spreading throughout the site were received before it went silent. \
		Your mission is to contain and destroy the source of the contagion by any means necessary, including use of the on-site nuclear device. \
		Try to cooperate with the Xenomorph hive and eliminate the threat.\
		Bio-warfare protocols active. Detonation Protocol Active, site disposable. Mercenaries disposable.",
		type = ANNOUNCEMENT_PRIORITY,
		color_override = "red"
	)
	var/sound/sound = sound(get_sfx(SFX_QUEEN), channel = CHANNEL_ANNOUNCEMENTS, volume = 50)
	for(var/mob/hearer in GLOB.alive_xeno_list_hive[XENO_HIVE_NORMAL])
		SEND_SOUND(hearer, sound)
		to_chat(hearer, assemble_alert(
			title = "Queen Mother Report",
			subtitle = "The Queen Mother reaches into your mind...",

			message = "To my children and their Queen,<br> The situation regarding this location has became dire and your hive can not contain the undying talls anymore. \
			You have departed with the talls from your remote hive not long ago, in agreement to cleanse this disease from our planet in temporary truce... In approximately [CRASH_DELAY_TIME / 600] minutes. the metal bird will land. try to cooperate with the metal hive and eliminate the common enemy...",

			color_override = "purple"
		))
	playsound(shuttle, 'sound/machines/warning-buzzer.ogg', 75, 0, 30)
	for(var/mob/living/person in GLOB.alive_living_list)
		if(!person.client)
			continue
		SEND_SOUND(person, pick('ntf_modular/sound/music/war_mode/adminmusic/zombies/Damned.ogg', 'ntf_modular/sound/music/war_mode/adminmusic/zombies/Lovesong_for_a_Deadman.ogg'))
	balance_scales()

/datum/game_mode/infestation/crash/zombie/crash_shuttle(obj/docking_port/stationary/target)
	. = ..()
	for(var/mob/living/person in GLOB.alive_living_list)
		if(!person.client)
			continue
		SEND_SOUND(person, 'ntf_modular/sound/music/war_mode/adminmusic/zombies/cod_zombies_round.ogg')

/datum/game_mode/infestation/crash/zombie/end_round_fluff()
	. = ..()
	var/sound/endround_music
	switch(round_finished)
		if(MODE_ZOMBIE_Z_MAJOR)
			endround_music = sound('ntf_modular/sound/music/war_mode/adminmusic/zombies/nacht.ogg')
		if(MODE_ZOMBIE_Z_MINOR)
			endround_music = sound('ntf_modular/sound/music/war_mode/adminmusic/zombies/tranzit.ogg')
		if(MODE_INFESTATION_M_MAJOR)
			endround_music = sound('ntf_modular/sound/music/war_mode/adminmusic/zombies/buried.ogg')
		if(MODE_INFESTATION_M_MINOR)
			endround_music = sound('ntf_modular/sound/music/war_mode/adminmusic/zombies/der_riese.ogg')
		if(MODE_GENERIC_DRAW_NUKE)
			endround_music = sound('ntf_modular/sound/music/war_mode/adminmusic/zombies/nacht.ogg')

	if(!endround_music) //admin, vote and other results have no zombie music
		return

	endround_music.channel = CHANNEL_CINEMATIC

	for(var/mob/hearer AS in GLOB.player_list)
		if(hearer.client?.prefs?.toggles_sound & SOUND_NOENDOFROUND)
			continue
		SEND_SOUND(hearer, endround_music)

/datum/game_mode/infestation/crash/zombie/proc/disk_printed()
	SIGNAL_HANDLER
	for(var/mob/hearer AS in GLOB.player_list)
		if(hearer.client?.prefs?.toggles_sound & SOUND_NOENDOFROUND)
			continue
		SEND_SOUND(hearer, 'ntf_modular/sound/music/war_mode/adminmusic/zombies/round_switch.ogg')

/mob/living/carbon/xenomorph/New()
	. = ..()
	if(iszombiecrashgamemode(SSticker.mode))
		AddComponent(/datum/component/xeno_iff, FACTION_TERRAGOV)
