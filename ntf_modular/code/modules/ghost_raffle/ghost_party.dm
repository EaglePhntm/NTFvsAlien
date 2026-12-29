/*
 * A group of people that ghosts can play together: arrivals (arrivals/_arrivals.dm) or a response team (response_teams.dm).
 * 1. It waits in the Ghost Roles window, for as long as it takes, until enough ghosts say they're interested.
 * 2. Then its shuttle and everybody aboard are made, without players. Ghosts can go and look at them.
 * 3. Every body has a raffle of its own. The first ones are drawn together, and those who were interested go first.
 *    Whatever is left stays on offer until the shuttle lands.
 */

/// How long ghosts have to pick somebody before the first draw.
#define CHOICE_TIME (45 SECONDS)

/// Bodies of these groups that nobody plays yet: body -> its /datum/ghost_party.
GLOBAL_LIST_EMPTY(party_bodies)

/datum/ghost_party
	var/name
	var/text
	/// Which roles ghosts can expect, a line for the window. Null if that isn't known yet.
	var/roles_text
	/// How many ghosts have to be interested before anybody is made.
	var/needed = 1
	/// The ckeys of everybody who said they're interested.
	var/list/interested = list()
	/// TRUE until the group is made.
	var/waiting = TRUE
	/// TRUE until the first draw. Nobody can take a body before that.
	var/choosing = FALSE
	var/draw_time = 0
	var/choice_timer
	/// Whether ghosts take their mind along. If not, they can go back to it.
	var/needs_mind = TRUE
	/// Body -> its raffle.
	var/list/bodies = list()

/datum/ghost_party/New()
	GLOB.ghost_raffles.parties += src

/datum/ghost_party/Destroy()
	GLOB.ghost_raffles.parties -= src
	deltimer(choice_timer)
	for(var/mob/living/body AS in bodies.Copy())
		remove_body(body)
	return ..()

/// Why this ghost can't join, or null if they can.
/datum/ghost_party/proc/get_refusal(mob/dead/observer/ghost)
	if(isaghost(ghost))
		return "You're an admin ghost, so you'd leave your body without a player. Ghost properly first."
	if(is_banned_from(ghost.ckey, ROLE_ERT))
		return "You're banned from response teams, which includes these groups."
	return null

/// Makes the shuttle and the bodies, and adds those with add_body(). Returns FALSE if that failed.
/datum/ghost_party/proc/make_bodies()
	return FALSE

/// Lets a ghost play one of the bodies.
/datum/ghost_party/proc/give_body(mob/dead/observer/ghost, mob/living/body)
	return FALSE

/// Called after the first draw.
/datum/ghost_party/proc/after_draw()
	return

// ---- Waiting for ghosts ----

/// Tells every ghost about it.
/datum/ghost_party/proc/invite()
	for(var/mob/dead/observer/ghost AS in GLOB.observer_list)
		if(!ghost?.client || get_refusal(ghost))
			continue
		to_chat(ghost, assemble_alert(
			title = name,
			message = "[text]<br><br>They come as soon as [needed] ghost\s [needed == 1 ? "is" : "are"] interested. <a href='byond://?src=[REF(ghost)];ghost_roles=1'>Have a look</a>, or use the Ghost Roles button.",
			color_override = "blue"
		))
		SEND_SOUND(ghost, sound('sound/effects/alert.ogg', volume = 40))
		window_flash(ghost.client)

/datum/ghost_party/proc/toggle_interest(mob/dead/observer/ghost)
	if(!waiting)
		return FALSE
	if(ghost.ckey in interested)
		interested -= ghost.ckey
		return TRUE
	var/refusal = get_refusal(ghost)
	if(refusal)
		to_chat(ghost, span_warning(refusal))
		return FALSE
	interested += ghost.ckey
	to_chat(ghost, span_notice("You're interested in <b>[name]</b>. You'll be told when they're here, and you go first in their raffles."))
	check_interest()
	return TRUE

/// Those who are interested and could join right now: ckey -> ghost.
/datum/ghost_party/proc/interested_ghosts()
	. = list()
	for(var/player in interested)
		var/mob/dead/observer/ghost = GLOB.ghost_raffles.find_ghost(player)
		if(ghost && !get_refusal(ghost))
			.[player] = ghost

/// Starts if there are enough. SSarrivals calls this too, as people die and come back in the meantime.
/datum/ghost_party/proc/check_interest()
	if(!waiting || length(interested_ghosts()) < needed)
		return
	waiting = FALSE
	INVOKE_ASYNC(src, PROC_REF(start))

/datum/ghost_party/proc/start()
	if(!make_bodies())
		for(var/player in interested_ghosts())
			to_chat(GLOB.ghost_raffles.find_ghost(player), span_warning("[name] couldn't come after all."))
		if(!QDELETED(src))
			qdel(src)
		return
	start_choice()

// ---- Picking somebody to play ----

/// Puts a body on offer. Only ghosts who win its raffle can play it.
/datum/ghost_party/proc/add_body(mob/living/body, role, role_text)
	bodies[body] = new /datum/ghost_raffle/body/member(body, src, role, role_text)
	GLOB.party_bodies[body] = src

/// Somebody plays this body now, or it's gone.
/datum/ghost_party/proc/remove_body(mob/living/body)
	var/datum/ghost_raffle/raffle = bodies[body]
	bodies -= body
	GLOB.party_bodies -= body
	if(!QDELETED(raffle))
		qdel(raffle)

/datum/ghost_party/proc/start_choice()
	number_roles()
	choosing = TRUE
	draw_time = world.time + CHOICE_TIME
	for(var/mob/living/body AS in bodies)
		var/datum/ghost_raffle/raffle = bodies[body]
		raffle.draw_time = draw_time
	choice_timer = addtimer(CALLBACK(src, PROC_REF(draw)), CHOICE_TIME, TIMER_STOPPABLE)
	var/list/ghosts = interested_ghosts()
	for(var/player in ghosts)
		var/mob/dead/observer/ghost = ghosts[player]
		to_chat(ghost, span_boldnotice("[name]: they're here! Enter the raffle of everybody you'd like to play. It's drawn in [DisplayTimeText(CHOICE_TIME)], and you go first."))
		if(ghost.client)
			window_flash(ghost.client)
			GLOB.ghost_raffles.open(ghost)

/// People with the same role get a number, so ghosts can tell them apart.
/datum/ghost_party/proc/number_roles()
	var/list/amounts = list()
	for(var/mob/living/body AS in bodies)
		var/datum/ghost_raffle/raffle = bodies[body]
		amounts[raffle.name]++
	var/list/numbers = list()
	for(var/mob/living/body AS in bodies)
		var/datum/ghost_raffle/raffle = bodies[body]
		if(amounts[raffle.name] > 1)
			numbers[raffle.name]++
			raffle.name = "[raffle.name] [numbers[raffle.name]]"

/// Draws all bodies together, so nobody wins two.
/datum/ghost_party/proc/draw()
	deltimer(choice_timer)
	choice_timer = null
	choosing = FALSE
	var/list/raffles = list()
	var/list/players = list() // ckey -> ghost
	for(var/mob/living/body AS in bodies)
		var/datum/ghost_raffle/body/member/raffle = bodies[body]
		raffles += raffle
		for(var/mob/dead/observer/ghost AS in raffle.get_candidates())
			players[ghost.ckey] = ghost
	var/list/winners = draw_raffles_together(raffles, players, interested)
	for(var/datum/ghost_raffle/raffle AS in raffles)
		raffle.draw_time = 0
		raffle.entrants.Cut()
	for(var/player in winners)
		var/datum/ghost_raffle/body/member/raffle = winners[player]
		if(!QDELETED(players[player]) && raffle.is_open()) // Somebody may have left while the others were joining.
			give_body(players[player], raffle.body)
	for(var/player in players - winners)
		to_chat(players[player], span_warning("You didn't win any raffle of [name].[length(bodies) ? " Some places are still open." : ""]"))
	after_draw()
	if(length(bodies))
		notify_ghosts(span_boldnotice("[name]: [length(bodies)] open place\s! Use the Ghost Roles button to pick one before they land."), source = bodies[1], action = NOTIFY_ORBIT)

/// Gives a body to a ghost who didn't come by a raffle. They can't take one while others are still choosing.
/datum/ghost_party/proc/claim(mob/dead/observer/ghost, mob/living/body)
	if(choosing || !(body in bodies))
		return FALSE
	var/refusal = get_refusal(ghost)
	if(refusal)
		to_chat(ghost, span_warning(refusal))
		return FALSE
	return give_body(ghost, body)

/// They've landed: whoever nobody plays is gone.
/datum/ghost_party/proc/close()
	for(var/mob/living/body AS in bodies.Copy())
		remove_body(body)
		qdel(body)
	qdel(src)

// ---- The raffle of one of them ----

/datum/ghost_raffle/body/member
	var/datum/ghost_party/party

/datum/ghost_raffle/body/member/New(mob/living/new_body, datum/ghost_party/new_party, role, role_text)
	. = ..()
	party = new_party
	name = role
	text = role_text
	group_name = party.name
	group_text = party.text
	needs_mind = party.needs_mind

/datum/ghost_raffle/body/member/Destroy()
	party = null
	return ..()

/datum/ghost_raffle/body/member/body_gone()
	party.remove_body(body)

/datum/ghost_raffle/body/member/is_open()
	return !QDELETED(src) && !QDELETED(body) && (body in party.bodies)

/datum/ghost_raffle/body/member/can_enter(mob/dead/observer/ghost)
	. = ..()
	if(!.)
		return
	var/refusal = party.get_refusal(ghost)
	if(refusal)
		to_chat(ghost, span_warning(refusal))
		return FALSE

/// The first draw is for everybody at once.
/datum/ghost_raffle/body/member/start_countdown()
	if(!party.choosing)
		return ..()

/// Those who were interested go first here too.
/datum/ghost_raffle/body/member/get_candidates()
	var/list/others = list()
	. = list()
	for(var/mob/dead/observer/ghost AS in ..())
		if(ghost.ckey in party.interested)
			. += ghost
		else
			others += ghost
	. += others

/datum/ghost_raffle/body/member/award(mob/dead/observer/ghost)
	return party.claim(ghost, body)

/// Whoever wins the body closes its raffle.
/datum/ghost_raffle/body/member/after_draw(won)
	if(!QDELETED(src) && !is_open())
		qdel(src)

// ---- Hearing about it later ----

/// People who die while a group is waiting didn't get its message.
/mob/dead/observer/Login()
	. = ..()
	if(!client || istype(src, /mob/dead/observer/left_behind))
		return
	var/list/names = list()
	for(var/datum/ghost_party/party AS in GLOB.ghost_raffles.parties)
		if(party.waiting)
			names += "<b>[party.name]</b>"
	if(length(names))
		to_chat(src, span_notice("Waiting for interested ghosts: [english_list(names)]. <a href='byond://?src=[REF(src)];ghost_roles=1'>Have a look</a>, or use the Ghost Roles button."))

#undef CHOICE_TIME
