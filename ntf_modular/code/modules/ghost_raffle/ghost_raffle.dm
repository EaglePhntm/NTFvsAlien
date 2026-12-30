/*
 * Ghosts pick the role they want to play, and one of those who did is drawn for it.
 * A raffle waits until somebody enters, then counts down. Ghosts can enter as many as they like, and leave the others when they win one.
 * Every body on offer gets a raffle of its own. Arrivals and response teams wait for interested ghosts before their bodies are made: see ghost_party.dm.
 */

/// How long others have to enter after the first ghost did.
#define RAFFLE_TIME (20 SECONDS)

GLOBAL_DATUM_INIT(ghost_raffles, /datum/ghost_raffle_board, new)

/// Every raffle there is, and the window that shows them.
/datum/ghost_raffle_board
	var/list/datum/ghost_raffle/raffles = list()
	/// Groups that ghosts can play, whether they're here yet or not.
	var/list/datum/ghost_party/parties = list()

/// This player's ghost. Null if they left or aren't one.
/datum/ghost_raffle_board/proc/find_ghost(player)
	var/client/player_client = GLOB.directory[player]
	var/mob/dead/observer/ghost = player_client?.mob
	return isobserver(ghost) ? ghost : null

/datum/ghost_raffle_board/proc/is_waiting()
	for(var/datum/ghost_party/party AS in parties)
		if(party.waiting)
			return TRUE
	return FALSE

/// Bodies are offered and taken back in many places, so this looks at what is on offer right now.
/datum/ghost_raffle_board/proc/update_offers()
	for(var/datum/ghost_raffle/body/raffle in raffles)
		if(!raffle.is_open())
			qdel(raffle)
	for(var/mob/living/body in GLOB.offered_mob_list)
		if(!find_body(body) && !body.client && !QDELETED(body) && !GLOB.party_bodies[body])
			new /datum/ghost_raffle/body(body)

/datum/ghost_raffle_board/proc/find_body(mob/living/body)
	for(var/datum/ghost_raffle/body/raffle in raffles)
		if(raffle.body == body)
			return raffle
	return null

/datum/ghost_raffle_board/proc/open(mob/dead/observer/ghost)
	update_offers()
	if(!length(raffles) && !is_waiting())
		to_chat(ghost, span_warning("There's nobody to play as right now. You'll get a message when there is."))
		return
	ui_interact(ghost)

/datum/ghost_raffle_board/ui_state(mob/user)
	return GLOB.observer_state

/datum/ghost_raffle_board/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "GhostRaffle", "Ghost Roles")
		ui.open()

/datum/ghost_raffle_board/ui_data(mob/user)
	update_offers()
	. = list("raffles" = list(), "waiting" = list())
	for(var/datum/ghost_party/party AS in parties)
		if(!party.waiting)
			continue
		.["waiting"] += list(list(
			"ref" = REF(party),
			"name" = party.name,
			"text" = party.text,
			"roles" = party.roles_text,
			"needed" = party.needed,
			"interested" = length(party.interested_ghosts()),
			"is_interested" = (user.ckey in party.interested),
		))
	for(var/datum/ghost_raffle/raffle AS in raffles)
		.["raffles"] += list(list(
			"ref" = REF(raffle),
			"group" = raffle.group_name,
			"group_text" = raffle.group_text,
			"name" = raffle.name,
			"text" = raffle.get_text(),
			"slots" = raffle.slots,
			"entrants" = length(raffle.entrants),
			"entered" = (user.ckey in raffle.entrants),
			"seconds" = raffle.seconds_left(),
			"can_look" = !!raffle.get_place(),
		))

/datum/ghost_raffle_board/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/dead/observer/ghost = usr
	if(!isobserver(ghost))
		return
	if(action == "interest")
		for(var/datum/ghost_party/party AS in parties)
			if(REF(party) == params["ref"])
				return party.toggle_interest(ghost)
		return
	var/datum/ghost_raffle/raffle
	for(var/datum/ghost_raffle/option AS in raffles)
		if(REF(option) == params["ref"])
			raffle = option
			break
	if(!raffle)
		return
	switch(action)
		if("enter")
			raffle.enter(ghost)
		if("leave")
			raffle.leave(ghost)
		if("look")
			var/turf/place = raffle.get_place()
			if(!place)
				return
			ghost.orbiting?.end_orbit(ghost)
			ghost.abstract_move(place)
		else
			return
	return TRUE

/datum/ghost_raffle
	var/name
	/// A line about the role.
	var/text
	/// Raffles with the same group are shown together.
	var/group_name = "Bodies on offer"
	var/group_text
	/// How many of those who enter get it.
	var/slots = 1
	/// The ckeys of everybody who entered.
	var/list/entrants = list()
	var/draw_time = 0
	var/draw_timer

/datum/ghost_raffle/New()
	GLOB.ghost_raffles.raffles += src

/datum/ghost_raffle/Destroy()
	GLOB.ghost_raffles.raffles -= src
	if(draw_timer)
		deltimer(draw_timer)
	return ..()

/datum/ghost_raffle/proc/get_text()
	return text

/datum/ghost_raffle/proc/is_open()
	return !QDELETED(src)

/datum/ghost_raffle/proc/seconds_left()
	return draw_time ? max(0, round((draw_time - world.time) / (1 SECONDS), 1)) : null

/// Where a ghost can go to have a look. Null if there's nothing to see yet.
/datum/ghost_raffle/proc/get_place()
	return null

/// Whether they may play this. Tells them if not.
/datum/ghost_raffle/proc/can_enter(mob/dead/observer/ghost)
	return isobserver(ghost) && ghost.client

/datum/ghost_raffle/proc/enter(mob/dead/observer/ghost)
	if(!is_open())
		to_chat(ghost, span_warning("You're too late."))
		return FALSE
	if((ghost.ckey in entrants) || !can_enter(ghost))
		return FALSE
	entrants += ghost.ckey
	start_countdown()
	to_chat(ghost, span_notice("You've entered the raffle for <b>[name]</b>. It's drawn in [seconds_left()] seconds."))
	return TRUE

/datum/ghost_raffle/proc/leave(mob/dead/observer/ghost)
	entrants -= ghost.ckey

/datum/ghost_raffle/proc/start_countdown()
	if(draw_time)
		return
	draw_time = world.time + RAFFLE_TIME
	draw_timer = addtimer(CALLBACK(src, PROC_REF(draw)), RAFFLE_TIME, TIMER_STOPPABLE)

/// The ghosts who entered and can still play it, in random order.
/datum/ghost_raffle/proc/get_candidates()
	. = list()
	for(var/player in shuffle(entrants))
		var/mob/dead/observer/ghost = GLOB.ghost_raffles.find_ghost(player)
		if(ghost && can_enter(ghost)) // Whoever won something else isn't a ghost anymore.
			. += ghost

/datum/ghost_raffle/proc/draw()
	draw_timer = null
	draw_time = 0
	var/list/candidates = get_candidates()
	entrants.Cut()
	if(!is_open())
		tell_losers(candidates)
		qdel(src)
		return
	var/places = slots
	for(var/mob/dead/observer/ghost AS in candidates)
		if(!places)
			break
		if(!award(ghost))
			continue
		candidates -= ghost
		places--
	tell_losers(candidates)
	after_draw(places < slots)

/// It's over if somebody won. Otherwise it waits for somebody else to enter.
/datum/ghost_raffle/proc/after_draw(won)
	if(won || !is_open())
		qdel(src)

/datum/ghost_raffle/proc/tell_losers(list/losers)
	for(var/mob/dead/observer/ghost AS in losers)
		if(!QDELETED(ghost))
			to_chat(ghost, span_warning("You didn't win the raffle for <b>[name]</b>."))

/// Draws several raffles at once, so nobody wins two. Returns who won what: ckey -> raffle.
/// The ones that the fewest players want are drawn first. Players on the list "first" win over everybody else who entered.
/proc/draw_raffles_together(list/raffles, list/players, list/first = list())
	. = list()
	var/list/left = list()
	var/list/others = list()
	for(var/player in players)
		if(player in first)
			left += player
		else
			others += player
	left = shuffle(left) + shuffle(others)
	var/list/by_demand = list()
	for(var/datum/ghost_raffle/raffle AS in shuffle(raffles))
		by_demand[raffle] = length(raffle.entrants) / max(raffle.slots, 1)
	sortTim(by_demand, GLOBAL_PROC_REF(cmp_numeric_asc), associative = TRUE)
	for(var/datum/ghost_raffle/raffle AS in by_demand)
		var/places = raffle.slots
		for(var/player in left.Copy())
			if(!places)
				break
			if(!(player in raffle.entrants))
				continue
			.[player] = raffle
			left -= player
			places--

/// Lets them play it. Returns TRUE if that worked.
/datum/ghost_raffle/proc/award(mob/dead/observer/ghost)
	return FALSE

// ---- A body that's on offer ----

/datum/ghost_raffle/body
	var/mob/living/body
	/// Whether the ghost's mind goes along to the body, so they have to have one.
	var/needs_mind = TRUE

/datum/ghost_raffle/body/New(mob/living/new_body)
	body = new_body
	name = format_text(body.real_name || body.name)
	if(body.job)
		text = "[body.job.title][body.faction ? ", [body.faction]" : ""]"
	else
		text = body.desc
	RegisterSignal(body, COMSIG_QDELETING, PROC_REF(body_gone))
	return ..()

/datum/ghost_raffle/body/Destroy()
	body = null
	return ..()

/datum/ghost_raffle/body/proc/body_gone()
	SIGNAL_HANDLER
	qdel(src)

/datum/ghost_raffle/body/is_open()
	return ..() && !QDELETED(body) && !body.client && (body in GLOB.offered_mob_list)

/datum/ghost_raffle/body/get_place()
	return get_turf(body)

/datum/ghost_raffle/body/can_enter(mob/dead/observer/ghost)
	. = ..()
	if(!.)
		return
	if(needs_mind && !ghost.mind)
		to_chat(ghost, span_warning("You don't have a mind."))
		return FALSE
	var/role = body.job?.title || body.get_ban_role()
	if(role && is_banned_from(ghost.ckey, role))
		to_chat(ghost, span_warning("You're banned from playing as [role]."))
		return FALSE
	if(isxeno(body))
		var/mob/living/carbon/xenomorph/xeno = body
		if(xeno.tier != XENO_TIER_MINION && XENODEATHTIME_CHECK(ghost))
			XENODEATHTIME_MESSAGE(ghost)
			return FALSE

/datum/ghost_raffle/body/award(mob/dead/observer/ghost)
	return body.take_over(ghost)

/// The role to be banned from to not be allowed to play this, if it has no job.
/mob/living/proc/get_ban_role()
	return null

// ---- Ways to get there ----

/datum/action/observer_action/ghost_roles
	name = "Ghost Roles"
	action_icon_state = "joinmob"

/datum/action/observer_action/ghost_roles/action_activate()
	if(!can_use_action())
		return FALSE
	GLOB.ghost_raffles.open(owner)

/// This used to give the body to whoever clicked first.
/mob/dead/observer/offered_mobs()
	set name = "Take Offered Mob"
	set category = "Ghost"

	GLOB.ghost_raffles.open(src)

/// Links in chat to a body on offer.
/mob/dead/observer/Topic(href, list/href_list)
	if(!href_list["claim"] && !href_list["ghost_roles"])
		return ..()
	if(usr != src)
		return
	if(href_list["ghost_roles"])
		GLOB.ghost_raffles.open(src)
		return
	GLOB.ghost_raffles.update_offers()
	var/datum/ghost_raffle/raffle
	for(var/datum/ghost_raffle/body/option in GLOB.ghost_raffles.raffles)
		if(REF(option.body) == href_list["claim"])
			raffle = option
	if(!raffle)
		to_chat(src, span_warning("Nobody is on offer there anymore."))
		return
	raffle.enter(src)
	GLOB.ghost_raffles.open(src)

#undef RAFFLE_TIME
