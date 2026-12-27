/// One antagonist for every this many living players.
#define PLAYERS_PER_ANTAG 6
/// The most the roll makes, however many are playing.
#define MAX_ROLLED_ANTAGS 8
/// Chance for somebody who joins late to be considered when there is room for one more.
#define LATEJOIN_ANTAG_CHANCE 35

GLOBAL_DATUM_INIT(antag_roller, /datum/antag_roller, new)

/// One of each antagonist role that players can opt in to, by name. Nobody owns these; they answer who can be it.
/proc/get_colony_roles()
	var/static/list/roles
	if(!roles)
		roles = list()
		for(var/datum/antagonist/colony/role_type AS in subtypesof(/datum/antagonist/colony))
			if(initial(role_type.description))
				roles[initial(role_type.name)] = new role_type
	return roles

/*
 * Picks the round's antagonists in game modes with MODE_2_ANTAGS.
 * Only players who opted in to a role, aren't banned from it and have a fitting job can be picked.
 */
/datum/antag_roller
	/// Whether this round makes antagonists.
	var/active = FALSE

/// Called once everybody who readied up has spawned.
/datum/antag_roller/proc/start()
	if(active)
		return
	active = TRUE
	RegisterSignal(SSdcs, COMSIG_GLOB_PLAYER_LATE_SPAWNED, PROC_REF(on_late_spawn))
	var/picked = 0
	while(room_left() > 0 && pick_antagonist(GLOB.alive_human_list))
		picked++
	log_game("The antagonist roll picked [picked] of at most [antag_limit()].")
	message_admins("The antagonist roll picked [picked] antagonist\s.")

/datum/antag_roller/proc/stop()
	active = FALSE
	UnregisterSignal(SSdcs, COMSIG_GLOB_PLAYER_LATE_SPAWNED)

/// How many antagonists this many players can handle.
/datum/antag_roller/proc/antag_limit()
	var/players = 0
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		if(person.ckey)
			players++
	return clamp(CEILING(players / PLAYERS_PER_ANTAG, 1), 0, MAX_ROLLED_ANTAGS)

/datum/antag_roller/proc/room_left()
	. = antag_limit()
	for(var/datum/antagonist/colony/antag in GLOB.antagonists)
		if(!antag.takes_antag_slot)
			continue
		var/mob/living/body = antag.owner?.current
		// Somebody who died, went into cryosleep or has been disconnected for a while leaves room for another.
		if(!body || body.stat == DEAD || (!body.client && body.afk_status == MOB_DISCONNECTED))
			continue
		.--

/datum/antag_roller/proc/on_late_spawn(datum/source, mob/living/carbon/human/newcomer)
	SIGNAL_HANDLER
	if(!ishuman(newcomer) || !prob(LATEJOIN_ANTAG_CHANCE))
		return
	// Their mind and clothes are still on the way.
	addtimer(CALLBACK(src, PROC_REF(consider), WEAKREF(newcomer)), 5 SECONDS)

/datum/antag_roller/proc/consider(datum/weakref/newcomer_ref)
	var/mob/living/carbon/human/newcomer = newcomer_ref.resolve()
	if(!newcomer || !active || room_left() <= 0)
		return
	pick_antagonist(list(newcomer))

/// Makes one antagonist out of the candidates. Returns it, or null if nobody fits.
/datum/antag_roller/proc/pick_antagonist(list/candidates)
	var/list/chances = list()
	var/list/fitting = list()
	var/list/roles = get_colony_roles()
	for(var/role_name in roles)
		var/datum/antagonist/colony/role = roles[role_name]
		if(role.weight <= 0 || length(get_antag_minds(role.type, TRUE)) >= role.max_count)
			continue
		var/list/willing = list()
		for(var/mob/living/carbon/human/candidate AS in candidates)
			if(antag_opted_in(candidate.ckey, role_name) && role.can_be_picked(candidate) && !is_banned_from(candidate.ckey, list(ROLE_COLONY_ANTAGONIST, role_name)))
				willing += candidate
		if(length(willing))
			chances[role] = role.weight
			fitting[role] = willing
	if(!length(chances))
		return null
	var/datum/antagonist/colony/chosen_role = pickweight(chances)
	var/mob/living/carbon/human/chosen = pick(fitting[chosen_role])
	. = chosen.mind.add_antag_datum(chosen_role.type)
	if(.)
		message_admins("[ADMIN_TPMONTY(chosen)] was rolled as \a [chosen_role.name].")

ADMIN_VERB(antagonist_roll, R_ADMIN, "Antagonist Roll", "See the round's colony antagonists, roll one more, or stop the roll.", ADMIN_CATEGORY_FUN)
	var/list/lines = list("<b>Colony antagonists</b> (rolling is [GLOB.antag_roller.active ? "on" : "off"], room for [GLOB.antag_roller.room_left()] more)")
	for(var/datum/antagonist/colony/antag in GLOB.antagonists)
		if(antag.owner)
			lines += "[antag.name]: [key_name_admin(antag.owner)]"
	to_chat(user, lines.Join("<br>"), confidential = TRUE)
	var/choice = tgui_alert(user, "What should the antagonist roll do? The list is in your chat. Use Show Objective Panel on a player to give or take one role.", "Antagonist Roll", list("Roll one now", GLOB.antag_roller.active ? "Stop rolling" : "Start rolling", "Nothing"))
	switch(choice)
		if("Roll one now")
			if(!GLOB.antag_roller.pick_antagonist(GLOB.alive_human_list))
				to_chat(user, span_warning("Nobody who opted in fits any role."), confidential = TRUE)
				return
		if("Start rolling")
			GLOB.antag_roller.start()
		if("Stop rolling")
			GLOB.antag_roller.stop()
		else
			return
	message_admins("[key_name_admin(user)] used the antagonist roll: [choice].")
	log_admin("[key_name(user)] used the antagonist roll: [choice].")

#undef PLAYERS_PER_ANTAG
#undef MAX_ROLLED_ANTAGS
#undef LATEJOIN_ANTAG_CHANCE
