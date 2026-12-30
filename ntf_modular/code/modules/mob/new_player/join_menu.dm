// The "join game" window: pick a side, read up on its roles, and join as one of them.

/// What new players should know about a side before they pick it.
GLOBAL_LIST_INIT(join_menu_faction_texts, list(
	FACTION_TERRAGOV = "Actually a collection of several Corporate-Council megacorporations spearheaded by Ninetails, with their own small fleet. The biggest force around, with squads, vehicles and a full crew. Alleged hope for humanity's progression and survival.",
	FACTION_SOM = "The Sons of Mars, the military detachment of the New Mars Union, with weaponised mining weapons and martian old world tech.",
	FACTION_ICC = "The colonists and the militia that holds the local colony, along with its marshals. They keep the peace and defend the people who live there. Always aligned to who the colony population is with.",
	FACTION_CLF = "A scattered cell of armed ter-freedom fighters who want everyone else off this world. Equipped with whatever they can get their hands on, many in numbers. Spreads like cancer.",
	FACTION_CULT = "Humans who believe or are brainwashed to believe the evolutionary superiority of the hive and would do anything to eartn the right to ascend to it.",
	FACTION_VSD = "Kurogane Neuro-Kinetics, a megacorporation within Corporate-Council dabbling in railgun and neuralware technology, here to benefit from the chaos and play to their investors' agenda while maintaining their position.",
	FACTION_NANOTRASEN = "ArcherCorp's asset protection team. Few in number, well paid and well armed with old world knowledge and tech. They are generally isolationist unless their investments are at risk.",
	FACTION_XENO_NORMAL = "The local xenomorph hive. Grow, expand hive, take hosts, and serve your queen and queen mother before all.",
))

/// Role descriptions as plain text, by job type.
GLOBAL_LIST_EMPTY(join_menu_job_texts)

/proc/get_join_menu_text(datum/job/job)
	if(isnull(GLOB.join_menu_job_texts[job.type]))
		var/static/regex/line_breaks = regex(@"<br\s*/?>", "gi")
		var/static/regex/tags = regex(@"<[^>]*>", "g")
		var/static/regex/space = regex(@"[ \t\r]*\n[ \t\r\n]*", "g")
		var/text = line_breaks.Replace(job.html_description || "", "\n")
		text = tags.Replace(text, "")
		GLOB.join_menu_job_texts[job.type] = trim(space.Replace(text, "\n"))
	return GLOB.join_menu_job_texts[job.type]

/// Sides this player may join. Null if it can be any.
/mob/new_player/proc/get_allowed_factions()
	if(!(SSticker.mode.round_type_flags & MODE_TWO_HUMAN_FACTIONS))
		return null
	if(faction in SSticker.mode.get_joinable_factions(FALSE))
		return list(faction)
	return SSticker.mode.get_joinable_factions(TRUE)

/// Why this player can't have the role right now, in a few words. Null if they can.
/mob/new_player/proc/get_job_problem(datum/job/job)
	if(is_banned_from(ckey, job.title))
		return "You're banned from it"
	if(!job.player_old_enough(client))
		return "Your account is too new"
	var/minutes = job.required_playtime_remaining(client)
	if(minutes)
		return "Needs [get_exp_format(minutes)] more playing time"
	if(job.total_positions != -1 && job.current_positions >= job.total_positions)
		return "No open places"
	return null

/mob/new_player/proc/get_offered_jobs()
	. = list()
	var/list/allowed_factions = get_allowed_factions()
	for(var/category in SSjob.active_joinable_occupations_by_category)
		for(var/datum/job/job AS in SSjob.active_joinable_occupations_by_category[category])
			if(allowed_factions && !(job.faction in allowed_factions))
				continue
			if(!job.special_check_latejoin(client))
				continue
			. += job

/mob/new_player/ui_status(mob/user, datum/ui_state/state)
	return user == src ? UI_INTERACTIVE : UI_CLOSE

/mob/new_player/ui_state(mob/user)
	return GLOB.always_state

/mob/new_player/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "JoinGame", "Join Game")
		ui.open()

/mob/new_player/ui_static_data(mob/user)
	var/list/roles = list()
	for(var/datum/job/job AS in get_offered_jobs())
		roles += list(list(
			"id" = "[job.type]",
			"title" = job.title,
			"department" = job.job_category,
			"faction" = "[job.faction]",
			"supervisors" = job.supervisors,
			"text" = get_join_menu_text(job),
			"leader" = !!(job.job_flags & JOB_FLAG_BOLD_NAME_ON_SELECTION),
			"wanted" = client.prefs.job_preferences[job.title] || JOBS_PRIORITY_NEVER,
			"wage" = job.job_flags & JOB_FLAG_PROVIDES_BANK_ACCOUNT ? get_job_wage(job) : 0,
		))
	return list(
		"roles" = roles,
		"faction_texts" = GLOB.join_menu_faction_texts,
		"map" = SSmapping.configs[GROUND_MAP]?.map_name,
	)

/mob/new_player/ui_data(mob/user)
	var/list/places = list()
	for(var/datum/job/job AS in get_offered_jobs())
		places["[job.type]"] = list(
			"problem" = get_job_problem(job),
			"taken" = job.job_flags & JOB_FLAG_HIDE_CURRENT_POSITIONS ? null : job.current_positions,
			"open" = job.total_positions == -1 ? null : max(0, job.total_positions - job.current_positions),
		)
	return list(
		"places" = places,
		"time" = DisplayTimeText(world.time - SSticker.round_start_time, 60),
		"closed" = !GLOB.enter_allowed,
		"character" = client.prefs.random_name ? "a random name" : client.prefs.real_name,
		"species" = client.prefs.species,
	)

/mob/new_player/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("character")
			client.prefs.ShowChoices(src)
			return TRUE
		if("join")
			for(var/datum/job/job AS in get_offered_jobs())
				if("[job.type]" == params["role"])
					INVOKE_ASYNC(src, PROC_REF(try_late_join), job)
					return TRUE

/// Joins the round as this job, after asking what has to be asked.
/mob/new_player/proc/try_late_join(datum/job/job_datum)
	if(!client || spawning || !istype(job_datum) || SSticker?.current_state != GAME_STATE_PLAYING)
		return
	if(CONFIG_GET(flag/usewhitelist) && !check_whitelist(client))
		WHITELIST_MESSAGE(client)
		return
	if(!GLOB.enter_allowed)
		to_chat(src, span_warning("Spawning currently disabled."))
		return
	if(!(job_datum in get_offered_jobs()))
		return
	if(!isxenosjob(job_datum))
		var/flavorlength = length(client.prefs.flavor_text)
		if((flavorlength < 100) && (client.prefs.profile_pic == ""))
			to_chat(src, span_warning("Your flavor text is too short ([flavorlength]/100 characters) AND you don't have an image reference! You need one or the other at the very least."))
			return
		if((SSmonitor.gamestate == SHUTTERS_CLOSED || (SSmonitor.gamestate == GROUNDSIDE && SSmonitor.current_state <= XENOS_LOSING)))
			var/datum/job/xeno_job = SSjob.GetJobType(/datum/job/xenomorph)
			if((xeno_job.total_positions-xeno_job.current_positions) > length(GLOB.alive_xeno_list_hive[XENO_HIVE_NORMAL]) * TOO_MUCH_BURROWED_PROPORTION)
				if(tgui_alert(src, "There is a lack of xeno players on this round, unbalanced rounds are unfun for everyone. Are you sure you want to play as a marine? ", "Warning : the game is unbalanced", list("Yes", "No")) != "Yes")
					return
	if(isxenosjob(job_datum))
		if(XENODEATHTIME_CHECK(src))
			if(check_other_rights(client, R_ADMIN, FALSE))
				if(tgui_alert(src, "Your xeno respawn timer is not finished, though as an admin you can bypass it. Do you want to continue?", "Join Game", list("Yes", "No")) != "Yes")
					XENODEATHTIME_MESSAGE(src)
					return
	else
		if(DEATHTIME_CHECK(src))
			if(check_other_rights(client, R_ADMIN, FALSE))
				if(tgui_alert(src, "Your respawn timer is not finished, though as an admin you can bypass it. Do you want to continue?", "Join Game", list("Yes", "No")) != "Yes")
					DEATHTIME_MESSAGE(src)
					return
	if(QDELETED(src) || !client || spawning) // They may have joined while the question was open.
		return
	if(!SSticker.mode.CanLateSpawn(src, job_datum)) // Try to assigns job to new player
		return
	SSticker.mode.LateSpawn(src)
