/*
 * Response teams as something ghosts can play: see ghost_party.dm.
 * A distress call waits until enough ghosts are interested. Whoever sent it can call it off in the meantime, and gets their money back.
 */

/datum/emergency_call
	/// What ghosts see of this team. Null once it has landed.
	var/datum/ghost_party/response_team/party
	/// How many ghosts have to be interested. 0 works it out from the size of the team.
	var/needed_players = 0
	/// The faction whose console sent the call. Only they can call it off.
	var/calling_faction
	/// Whether the shuttle of a team that can't fly has been sent off.
	var/launched = FALSE

/// How long others have to join a team that can't fly its own shuttle, once somebody has.
#define LAUNCH_DELAY (30 SECONDS)

/// A call like this one that isn't in use. The same one can be sent more than once, and an earlier team may still be on its way.
/datum/emergency_call/proc/get_unused()
	if(!party && !shuttle && !leader)
		return src
	var/datum/emergency_call/fresh = new type
	fresh.mob_max = mob_max
	fresh.mob_min = mob_min
	return fresh

/datum/emergency_call/proc/get_needed_players()
	return needed_players || max(mob_min, CEILING(mob_max / 4, 1))

/// What ghosts read when they pick this body.
/proc/get_team_role_name(mob/living/body)
	if(isxeno(body))
		var/mob/living/carbon/xenomorph/xeno = body
		return xeno.xeno_caste.display_name
	return body.job?.title || format_text(body.name)

/// Makes the members, without anybody playing them.
/datum/emergency_call/proc/make_places()
	var/amount = mob_max
	if(!ispath(spawn_type, /mob/living/carbon/human)) // Xenomorphs that nobody plays would be in the way.
		amount = clamp(length(party.interested_ghosts()), mob_min, mob_max)
	max_medics = max(round(amount * 0.25), 1)
	for(var/i in 1 to amount)
		if(!make_place())
			break

/// Makes one member. create_member() picks the role, and expects somebody's mind, so it gets one that belongs to nobody.
/datum/emergency_call/proc/make_place()
	var/turf/spot = get_spawn_point()
	if(!istype(spot))
		return null
	var/mob/living/carbon/human/stand_in = new(spot)
	stand_in.mind_initialize()
	var/datum/mind/nobody = stand_in.mind
	create_member(nobody)
	var/mob/living/body = nobody.current
	if(body == stand_in)
		body = null
	else
		body.mind = null
	qdel(nobody)
	if(!QDELETED(stand_in))
		qdel(stand_in)
	if(!body)
		return null
	apply_purchase_faction(body)
	party.add_body(body, get_team_role_name(body), body == leader ? "Leads the team." : null)
	return body

/// Puts somebody in an open body. That deletes the last body they had.
/datum/emergency_call/proc/enlist(datum/mind/recruit, mob/living/body)
	var/mob/old_body = recruit.current
	recruit.transfer_to(body, TRUE)
	body.fully_replace_character_name(recruit.name, body.real_name)
	if(old_body != body && !QDELETED(old_body))
		qdel(old_body)
	members += recruit
	if(ishuman(body))
		var/mob/living/carbon/human/person = body
		var/obj/item/card/id/card = person.wear_id
		if(istype(card) && recruit.initial_account)
			card.associated_account_number = recruit.initial_account.account_number
	to_chat(body, "<p style='font-size:1.5em'>[span_notice("You are \a [get_team_role_name(body)] in the response team: [name].[body == leader ? " You lead it." : ""]")]</p>")
	print_backstory(body)
	if(was_purchased)
		to_chat(body, span_boldnotice("You have been contracted by [purchasing_faction]. You are affiliated with them and share their IFF."))
		if(dispatch_message)
			to_chat(body, span_notice("Dispatch order: [dispatch_message]"))
	if(auto_shuttle_launch && !launched)
		launched = TRUE
		addtimer(CALLBACK(src, PROC_REF(launch_shuttle)), LAUNCH_DELAY)
		to_chat(body, span_notice("You leave in [DisplayTimeText(LAUNCH_DELAY)]."))

/// Removes the bodies nobody plays. The shuttle calls this when it lands.
/datum/emergency_call/proc/cleanup_unused_bodies()
	party?.close()

/// Sends off the shuttles that nobody aboard can fly.
/datum/emergency_call/proc/launch_shuttle()
	if(!auto_shuttle_launch || QDELETED(shuttle) || shuttle.auto_launch())
		return
	shuttle.intoTheSunset()
	message_admins("Distress beacon: [name] couldn't find a valid target to autolaunch")
	purchase_completed = FALSE
	refund_purchase()

/// Takes back a call that's still waiting for ghosts. Returns FALSE if it isn't.
/datum/emergency_call/proc/call_off()
	if(!party?.waiting)
		return FALSE
	QDEL_NULL(party)
	refund_purchase()
	SSticker.mode.waiting_for_candidates = FALSE
	SSticker.mode.picked_call = null
	cooldown_timer = addtimer(CALLBACK(src, PROC_REF(reset)), COOLDOWN_COMM_REQUEST, TIMER_STOPPABLE)
	message_admins("Distress beacon: [name] has been called off.")
	return TRUE

// ---- What ghosts see of it ----

/datum/ghost_party/response_team
	var/datum/emergency_call/team
	/// Whether everybody hears that they're coming.
	var/announce

/datum/ghost_party/response_team/New(datum/emergency_call/new_team, new_announce)
	team = new_team
	announce = new_announce
	name = team.name
	text = "A response team of up to [team.mob_max][team.was_purchased ? ", hired by [team.purchasing_faction]" : ""]. Joining deletes your last body."
	needed = team.get_needed_players()
	return ..()

/datum/ghost_party/response_team/Destroy()
	if(team?.party == src)
		team.party = null
	team = null
	return ..()

/datum/ghost_party/response_team/get_refusal(mob/dead/observer/ghost)
	. = ..()
	if(.)
		return
	if(!ghost.mind)
		return "You don't have a mind."
	if(isliving(ghost.mind.current) && ghost.mind.current.stat != DEAD)
		return "You can't join a response team while your body is still alive."
	if(isxeno(team.leader) && is_banned_from(ghost.ckey, ROLE_XENOMORPH))
		return "You're banned from playing xenomorphs."

/datum/ghost_party/response_team/make_bodies()
	return team.do_activate(announce)

/datum/ghost_party/response_team/give_body(mob/dead/observer/ghost, mob/living/body)
	if(!ghost.mind)
		return FALSE
	remove_body(body)
	log_game("[key_name(ghost)] joined the response team \"[name]\" as [get_team_role_name(body)].")
	message_admins("[key_name_admin(ghost)] joined the response team \"[name]\" as [get_team_role_name(body)].")
	team.enlist(ghost.mind, body)
	return TRUE

/datum/ghost_party/response_team/after_draw()
	message_admins("Distress beacon: [name] has [length(team.members)] players and [length(bodies)] open place\s.")

#undef LAUNCH_DELAY
