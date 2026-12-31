/*
 * People who join a group of arrivals or a response team keep the body they had.
 * An invisible ghost stays with that body in their place, so medical scanners and defibrillators still see that it has an owner.
 * Going back hands the player over to that ghost, which then returns to the body if it's alive.
 */

/// The ghosts that hold someone's place at their first body: ckey -> ghost.
GLOBAL_LIST_EMPTY(ghosts_left_behind)

/mob/dead/observer/left_behind
	/// The player it belongs to. Its own ckey is empty while they're away.
	var/owner_ckey
	/// The body they play as in the meantime.
	var/datum/weakref/new_body
	COOLDOWN_DECLARE(revival_notice)

/// Lets a ghost play this body. If they still have one of their own, they can go back to it later.
/proc/play_another_body(mob/dead/observer/ghost, mob/living/body)
	var/left_a_body = leave_body_behind(ghost, body)
	body.key = ghost.key
	if(!body.mind) // Logging in makes one, but they may have lost their connection just now.
		body.mind_initialize()
	if(left_a_body)
		var/datum/action/return_to_first_body/action = new
		action.give_action(body)

/// Sends somebody who is leaving for good back to their first body. Returns FALSE if they don't have one.
/proc/send_to_first_body(mob/living/person)
	var/mob/dead/observer/left_behind/place = person.ckey && GLOB.ghosts_left_behind[person.ckey]
	return place ? place.go_back(person, offer_body = FALSE) : FALSE

/// Takes a ghost's place at its body. Returns null if it has no body to go back to.
/proc/leave_body_behind(mob/dead/observer/ghost, mob/living/new_body)
	var/mob/dead/observer/left_behind/place = GLOB.ghosts_left_behind[ghost.ckey]
	if(place) // This is their second trip. They still go back to their first body.
		place.new_body = WEAKREF(new_body)
		return place
	var/mob/living/body = ghost.can_reenter_corpse?.resolve()
	if(!isliving(body) || !ghost.mind)
		return null
	place = new
	place.hold_place(ghost, body, new_body)
	return place

/mob/dead/observer/left_behind/proc/hold_place(mob/dead/observer/ghost, mob/living/body, mob/living/arrival)
	owner_ckey = ghost.ckey
	new_body = WEAKREF(arrival)
	can_reenter_corpse = WEAKREF(body)
	real_name = ghost.real_name
	name = ghost.name
	gender = ghost.gender
	mind = ghost.mind
	mind.current = src
	ghost.mind = null
	alpha = 0
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	if(get_turf(body))
		abstract_move(get_turf(body))
	GLOB.ghosts_left_behind[owner_ckey] = src
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_LOGIN, PROC_REF(on_login))
	RegisterSignal(body, COMSIG_QDELETING, PROC_REF(on_body_lost))

/mob/dead/observer/left_behind/Destroy()
	stop_holding()
	return ..()

/mob/dead/observer/left_behind/proc/stop_holding()
	UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_LOGIN)
	var/mob/body = can_reenter_corpse?.resolve()
	if(body)
		UnregisterSignal(body, COMSIG_QDELETING)
	if(GLOB.ghosts_left_behind[owner_ckey] == src)
		GLOB.ghosts_left_behind -= owner_ckey

/// Someone who starts over in the lobby or takes another body has given up this one, like any other ghost.
/mob/dead/observer/left_behind/proc/on_login(datum/source, mob/login)
	SIGNAL_HANDLER
	if(login == src || login.ckey != owner_ckey || isobserver(login) || login == new_body?.resolve())
		return
	qdel(src)

/mob/dead/observer/left_behind/proc/on_body_lost(datum/source)
	SIGNAL_HANDLER
	var/mob/player = find_player()
	if(player)
		to_chat(player, span_warning("Your first body is gone. You can't go back to it anymore."))
	qdel(src)

/// Bodies normally only find ghosts that a player has been in, which these never were.
/mob/living/get_ghost(bypass_client_check = FALSE)
	. = ..()
	if(. || client || !bypass_client_check)
		return
	for(var/player in GLOB.ghosts_left_behind)
		var/mob/dead/observer/left_behind/place = GLOB.ghosts_left_behind[player]
		if(place.can_reenter_corpse?.resolve() == src)
			return place

/mob/dead/observer/left_behind/proc/find_player()
	var/client/player = GLOB.directory[owner_ckey]
	return player?.mob

/// Defibrillators call this. The player is elsewhere, so ask them instead of pulling them out.
/mob/dead/observer/left_behind/reenter_corpse()
	if(client)
		return ..()
	if(COOLDOWN_FINISHED(src, revival_notice))
		COOLDOWN_START(src, revival_notice, 10 SECONDS)
		INVOKE_ASYNC(src, PROC_REF(offer_to_return))
	return FALSE

/mob/dead/observer/left_behind/proc/offer_to_return()
	var/mob/player = find_player()
	if(!player)
		return
	SEND_SOUND(player, sound('sound/effects/gladosmarinerevive.ogg'))
	window_flash(player.client)
	if(tgui_alert(player, "Someone is reviving your first body. Go back to it?", "Revival", list("Go back", "Stay here"), 30 SECONDS) == "Go back")
		go_back(player)

/// Puts the player back at their first body: inside it if it's alive, as its ghost if not. With offer_body, others can carry on as the one they leave.
/mob/dead/observer/left_behind/proc/go_back(mob/player, offer_body = TRUE)
	if(QDELETED(src) || QDELETED(player) || player.ckey != owner_ckey)
		return FALSE
	var/mob/living/body = can_reenter_corpse?.resolve()
	if(QDELETED(body))
		to_chat(player, span_warning("Your first body is gone."))
		return FALSE
	if(body.key)
		to_chat(player, span_warning("Someone else is in your first body."))
		return FALSE
	var/mob/living/arrival = isliving(player) ? player : null
	var/mob/dead/observer/ghost = arrival ? arrival.ghostize(TRUE) : player
	if(!istype(ghost))
		return FALSE
	log_game("[key_name(ghost)] went back from [arrival || "being a ghost"] to their first body, [body].")
	stop_holding()
	UnregisterSignal(src, COMSIG_MOB_LOGIN) // A defibrillator says "you were revived while disconnected" at the next login.
	alpha = 127
	mouse_opacity = initial(mouse_opacity)
	if(get_turf(body))
		abstract_move(get_turf(body))
	key = ghost.key
	if(body.stat != DEAD)
		reenter_corpse()
	else
		to_chat(src, span_notice("Your body is dead, but it can still be revived. Until then you're its ghost."))
	if(!arrival)
		return TRUE
	for(var/datum/action/return_to_first_body/action in arrival.actions)
		action.remove_action(arrival)
	if(offer_body && arrival.stat != DEAD)
		arrival.offer_mob()
	return TRUE

/// Whoever dies as somebody else hears that they can still go back.
/mob/dead/observer/Login()
	. = ..()
	var/mob/dead/observer/left_behind/place = GLOB.ghosts_left_behind[ckey]
	if(!client || !place || place == src)
		return
	var/mob/living/body = place.can_reenter_corpse?.resolve()
	if(body)
		to_chat(src, span_boldnotice("You can still <a href='byond://?src=[REF(src)];first_body=1'>go back to your first body</a>, [body.real_name]. They're [body.stat == DEAD ? "dead, but can be revived" : "alive"]."))

/mob/dead/observer/Topic(href, list/href_list)
	if(!href_list["first_body"])
		return ..()
	if(usr == src)
		return_to_first_body()

/mob/dead/observer/verb/return_to_first_body()
	set category = "Ghost"
	set name = "Return To First Body"
	set desc = "Go back to the body you had before you joined a group of arrivals or a response team."

	var/mob/dead/observer/left_behind/place = GLOB.ghosts_left_behind[ckey]
	if(!place)
		to_chat(src, span_warning("You haven't left another body behind."))
		return
	place.go_back(src)

/// Given to people who left a body behind.
/datum/action/return_to_first_body
	name = "Return To Your First Body"
	desc = "Leave this body, and go back to the one you had before."
	action_icon = 'icons/mob/actions.dmi'
	action_icon_state = "respawn"

/datum/action/return_to_first_body/action_activate()
	. = ..()
	INVOKE_ASYNC(src, PROC_REF(ask))

/datum/action/return_to_first_body/proc/ask()
	var/mob/living/user = owner
	var/mob/dead/observer/left_behind/place = GLOB.ghosts_left_behind[user.ckey]
	if(!place)
		to_chat(user, span_warning("Your first body is gone."))
		remove_action(user)
		return
	var/mob/living/body = place.can_reenter_corpse?.resolve()
	if(tgui_alert(user, "Go back to [body?.real_name]? They're [body?.stat == DEAD ? "dead, so you'd be a ghost until someone revives them" : "alive"]. You can't return to [user.real_name] afterwards.", "Return To Your First Body", list("Go back", "Stay here")) != "Go back")
		return
	if(!QDELETED(place) && owner == user)
		place.go_back(user)
