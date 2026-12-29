//This file deals with distress beacons. It randomizes between a number of different types when activated.
//There's also an admin commmand which lets you set one to your liking.


/// How often a waiting shuttle checks that there's still someone on board.
#define ERT_TIMEOUT (5 MINUTES)

/// Bodies on response team shuttles that ghosts can claim: body -> its emergency call.
GLOBAL_LIST_EMPTY(open_ert_bodies)

//The distress call parent.
/datum/emergency_call
	var/name = ""
	var/mob_max = 10
	var/mob_min = 1
	var/dispatch_message = "An encrypted signal has been received from a nearby vessel. Stand by." //Message displayed to marines once the signal is finalized.
	var/objectives = "" //Objectives to display to the members.
	var/list/datum/mind/members = list() //Currently-joined members.
	var/list/datum/mind/candidates = list() //Potential candidates for enlisting.
	/// Bodies for the places nobody signed up for. Ghosts can claim one until the shuttle lands.
	var/list/mob/living/carbon/human/spawned_mobs = list()
	var/mob/living/carbon/leader = null
	var/shuttle_id = SHUTTLE_DISTRESS
	var/obj/docking_port/mobile/ert/shuttle
	var/auto_shuttle_launch = FALSE //Useful for xenos that can't interact with the shuttle console.
	var/medics = 0
	var/max_medics = 1
	var/candidate_timer
	var/cooldown_timer
	var/spawn_type = /mob/living/carbon/human
	///The base probability of that ERT spawning, it is changing with monitor state
	var/base_probability = 0
	///If purchased via communications console using faction funds
	var/was_purchased = FALSE
	var/purchasing_faction = null
	var/purchase_cost = 0
	var/purchase_fund_department = "Command"
	var/purchase_refunded = FALSE
	var/purchase_completed = FALSE
	/**
	 * How the current_weight change with the monitor state. A big positive number will make the current weight go down drasticly when marines are winning
	 * A small negative number will make the current weight get smaller when xenos are winning.
	 * All effects are symetric (if it goes down when marine are winning, it will go up when xeno are winning)
	 * if the alignement_factor factor is 0, it will proc a specific case
	 */
	var/alignement_factor = 0

/datum/game_mode/proc/initialize_emergency_calls()
	if(length(all_calls)) //It's already been set up.
		return

	var/list/total_calls = typesof(/datum/emergency_call)
	if(!length(total_calls))
		CRASH("No distress Datums found.")

	for(var/x in total_calls)
		var/datum/emergency_call/D = new x()
		if(!D?.name)
			continue //The default parent, don't add it
		all_calls += D


//Randomizes and chooses a call datum.
/datum/game_mode/proc/get_random_call()
	var/normalised_monitor_state = SSmonitor.current_points / XENOS_LOSING_THRESHOLD
	var/list/calls_weighted = list()
	var/total_weight = 0
	for(var/datum/emergency_call/E in all_calls) //Loop through all potential candidates
		if(E.base_probability <= 0)
			continue
		var/weight = E.get_actualised_weight(normalised_monitor_state)
		calls_weighted[E] = weight
		total_weight += weight
	var/datum/emergency_call/chosen = pickweight(calls_weighted)
	message_admins("[chosen.name] was randomly picked from all emergency calls possible with a probability of [(calls_weighted[chosen] / total_weight) * 100]")
	return chosen

/**
 * Return a new current_weight using the base probability, the Alignement factor of the ERT and the monitor state
 * monitor_state : the normalised state of the monitor. If it's equal to -1, monitor is barely in its MARINE_LOSING state.
 * A +2.5 value mean we are beyond the XENO_DELAYING state, aka marines have crushed the xenos
 */
/datum/emergency_call/proc/get_actualised_weight(monitor_state)
	var/probability_direction = (monitor_state * alignement_factor)
	if(probability_direction >= 0)
		return base_probability * (1+probability_direction)
	return base_probability / (1-probability_direction)


/datum/emergency_call/proc/show_join_message()
	if(!mob_max || !SSticker?.mode) //Not a joinable distress call.
		return

	for(var/i in GLOB.observer_list)
		var/mob/dead/observer/M = i
		to_chat(M, "<br><font size='3'>[span_attack("An emergency beacon has been activated. Use the <B>Ghost > <a href='byond://?src=[REF(M)];join_ert=1'>Join Response Team</a></b> verb to join!")]</font><br>")
		to_chat(M, "[span_attack("You cannot join if you have Ghosted before this message.")]<br>")


/datum/game_mode/proc/activate_distress(datum/emergency_call/chosen_call)
	picked_call = chosen_call || get_random_call()

	if(SSticker?.mode?.waiting_for_candidates) //It's already been activated
		return FALSE

	// Purchased ERTs keep their configured crew sizes instead of being randomized.
	if(!picked_call.was_purchased)
		picked_call.mob_max = rand(5, 15)

	return picked_call.activate()


/mob/dead/observer/verb/JoinResponseTeam()
	set name = "Join Response Team"
	set category = "Ghost"
	set desc = "Join an ongoing distress call response. You must be ghosted to do this."

	var/datum/emergency_call/distress = SSticker?.mode?.picked_call //Just to simplify things a bit

	if(is_banned_from(usr.ckey, ROLE_ERT))
		to_chat(usr, span_danger("You are jobbanned from the emergency reponse team!"))
		return

	if(!istype(distress) || !SSticker.mode.waiting_for_candidates || distress.mob_max < 1)
		to_chat(usr, span_warning("No distress beacons that need candidates are active. You will be notified if that changes."))
		return

	var/deathtime = world.time - GLOB.key_to_time_of_role_death[key]

	if(deathtime < 600 && !check_other_rights(usr.client, R_ADMIN, FALSE)) //They have ghosted after the announcement.
		to_chat(usr, span_warning("You ghosted too recently. Try again later."))
		return

	if(usr.mind in distress.candidates)
		to_chat(usr, span_warning("You are already a candidate for this emergency response team."))
		return

	if(distress.add_candidate(usr))
		to_chat(usr, span_boldnotice("You are now a candidate in the emergency response team! If there are enough candidates, you may be picked to be part of the team."))
	else
		to_chat(usr, span_warning("Something went wrong while adding you into the candidate list!"))

/datum/emergency_call/proc/reset()
	if(was_purchased && !purchase_refunded && !purchase_completed)
		refund_purchase()
	if(candidate_timer)
		deltimer(candidate_timer)
		candidate_timer = null
	if(cooldown_timer)
		deltimer(cooldown_timer)
		cooldown_timer = null
	members.Cut()
	candidates.Cut()
	SSticker.mode.waiting_for_candidates = FALSE
	SSticker.mode.on_distress_cooldown = FALSE
	message_admins("Distress beacon: [name] has been reset.")

/datum/emergency_call/proc/refund_purchase()
	if(was_purchased && !purchase_refunded && !purchase_completed && purchasing_faction)
		var/datum/money_account/fund = get_department_fund(purchasing_faction, purchase_fund_department)
		if(fund)
			deposit_to_account(fund, purchase_cost, "ERT REFUND", "Refund for failed ERT purchase: [name]", "COMMS")
			message_admins("Distress beacon: [name] purchase of [purchase_cost]c refunded to [purchasing_faction] [purchase_fund_department].")
		purchase_refunded = TRUE

/// Spawned members of a purchased ERT are dressed by their job outfit, then re-affiliated to the buyer.
/datum/emergency_call/proc/apply_purchase_faction(mob/M)
	if(!was_purchased || !purchasing_faction || !isliving(M))
		return
	var/mob/living/carbon/human/H = M
	if(!istype(H))
		if(M.faction != purchasing_faction)
			M.faction = purchasing_faction
		return
	H.drop_disguise()
	var/old_faction = H.faction
	if(old_faction && old_faction != purchasing_faction)
		LAZYREMOVE(GLOB.alive_human_list_faction[old_faction], H)
		var/old_hud_type = GLOB.faction_to_squad_hud[old_faction]
		var/new_hud_type = GLOB.faction_to_squad_hud[purchasing_faction]
		if(old_hud_type && old_hud_type != new_hud_type && H.hud_list[old_hud_type])
			var/image/old_holder = H.hud_list[old_hud_type]
			old_holder.icon_state = ""
			old_holder.overlays.Cut()
	if(H.faction != purchasing_faction)
		H.faction = purchasing_faction
		LAZYADD(GLOB.alive_human_list_faction[purchasing_faction], H)
	var/new_iff = GLOB.faction_to_iff[purchasing_faction] || NONE
	if(H.wear_id)
		H.wear_id.iff_signal = new_iff
	H.hud_set_job(purchasing_faction)
	if(old_faction != purchasing_faction)
		to_chat(H, span_boldnotice("You have been contracted by [purchasing_faction] to respond to their distress call. You are affiliated with them and share their IFF."))

/datum/emergency_call/proc/complete_purchase()
	if(was_purchased && !purchase_refunded)
		purchase_completed = TRUE

/// Gives someone a body in the team, with a role picked by the team's own create_member().
/datum/emergency_call/proc/enlist(datum/mind/recruit)
	members += recruit
	create_member(recruit)
	apply_purchase_faction(recruit.current)
	if(was_purchased && dispatch_message && recruit.current)
		to_chat(recruit.current, span_notice("Dispatch order: [dispatch_message]"))

/// Puts empty bodies on the shuttle for the places that are left, and lets ghosts claim them.
/datum/emergency_call/proc/offer_open_places(amount)
	if(!ispath(spawn_type, /mob/living/carbon/human)) // Xenomorph teams make their own bodies.
		return
	for(var/i in 1 to amount)
		var/turf/spot = get_spawn_point()
		if(!istype(spot))
			break
		var/mob/living/carbon/human/body = new spawn_type(spot)
		body.real_name = "[name] - open place [i]"
		body.name = body.real_name
		apply_purchase_faction(body)
		spawned_mobs += body
		GLOB.open_ert_bodies[body] = src
		GLOB.offered_mob_list += body
		RegisterSignal(body, COMSIG_QDELETING, PROC_REF(body_removed))
	if(length(spawned_mobs))
		notify_ghosts(span_boldnotice("[name] has [length(spawned_mobs)] open place\s! Use the Ghost Roles button to enter the raffle for one before the shuttle lands."), source = spawned_mobs[1], action = NOTIFY_ORBIT, flashwindow = TRUE)

/datum/emergency_call/proc/body_removed(mob/living/body)
	SIGNAL_HANDLER
	spawned_mobs -= body
	GLOB.open_ert_bodies -= body

/// Swaps an empty body for a proper member of the team, played by whoever claimed it.
/datum/emergency_call/proc/claim_ert_mob(mob/claimant, mob/living/carbon/human/target)
	if(!(target in spawned_mobs))
		return FALSE
	if(is_banned_from(claimant.ckey, ROLE_ERT))
		to_chat(claimant, span_danger("You are jobbanned from the emergency reponse team!"))
		return FALSE
	if(isliving(claimant.mind.current) && claimant.mind.current.stat != DEAD) // Joining a team deletes your last body.
		to_chat(claimant, span_warning("You can't join a response team while your body is still alive."))
		return FALSE
	var/turf/spot = get_turf(target)
	var/datum/mind/recruit = claimant.mind
	log_game("[key_name(claimant)] has claimed an open place in [name].")
	message_admins("[key_name_admin(claimant)] has claimed an open place in [name].")
	qdel(target)
	enlist(recruit)
	recruit.current.forceMove(spot)
	return TRUE

/// Removes the bodies nobody claimed.
/datum/emergency_call/proc/cleanup_unused_bodies()
	for(var/mob/living/body AS in spawned_mobs.Copy())
		qdel(body)

/// Sends the shuttle away and refunds the team if there's nobody on board to fly it.
/datum/emergency_call/proc/check_ert_timeout(obj/docking_port/mobile/ert/waiting_shuttle)
	if(QDELETED(waiting_shuttle) || !is_reserved_level(waiting_shuttle.z))
		return
	for(var/turf/spot AS in waiting_shuttle.return_turfs())
		for(var/mob/living/passenger in spot.GetAllContents())
			if(passenger.client)
				addtimer(CALLBACK(src, PROC_REF(check_ert_timeout), waiting_shuttle), ERT_TIMEOUT)
				return
	message_admins("Distress beacon: [name] has nobody on board, so its shuttle is leaving.")
	cleanup_unused_bodies()
	waiting_shuttle.intoTheSunset()
	purchase_completed = FALSE
	refund_purchase()

/datum/emergency_call/proc/activate(announce = TRUE)
	if(!SSticker?.mode) //Something horribly wrong with the gamemode SSticker
		message_admins("Distress beacon: [name] attempted to activate but no gamemode exists")
		refund_purchase()
		return FALSE

	if(SSticker.mode.on_distress_cooldown) //It's already been called.
		message_admins("Distress beacon: [name] attempted to activate but distress is on cooldown")
		refund_purchase()
		return FALSE

	if(mob_max > 0)
		SSticker.mode.waiting_for_candidates = TRUE

	show_join_message() //Show our potential candidates the message to let them join.
	message_admins("Distress beacon: '[name]' activated. Looking for candidates.")

	if(announce)
		priority_announce("A distress beacon has been launched from the [SSmapping.configs[SHIP_MAP].map_name].", title = "Distress Beacon", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/AI/distressbeacon.ogg', color_override = "orange")

	SSticker.mode.on_distress_cooldown = TRUE

	candidate_timer = addtimer(CALLBACK(src, PROC_REF(do_activate), announce), 1 MINUTES, TIMER_STOPPABLE)
	return TRUE

/datum/emergency_call/proc/do_activate(announce = TRUE)
	candidate_timer = null
	SSticker.mode.waiting_for_candidates = FALSE

	var/list/valid_candidates = list()

	for(var/i in candidates)
		var/datum/mind/M = i
		if(!istype(M)) // invalid
			continue
		if(M.current) //If they still have a body
			if(!isaghost(M.current) && M.current.stat != DEAD) // and not dead or admin ghosting,
				to_chat(M.current, span_warning("You didn't get selected to join the distress team because you aren't dead."))
				continue
		if(name == "Xenomorphs" && is_banned_from(ckey(M.key), ROLE_XENOMORPH))
			if(M.current)
				to_chat(M, span_warning("You didn't get selected to join the distress team because you are jobbanned from Xenomorph."))
			continue
		valid_candidates += M

	message_admins("Distress beacon: [name] got [length(candidates)] candidates, [length(valid_candidates)] of them were valid.")

	if(mob_min && length(valid_candidates) < mob_min)
		message_admins("Aborting distress beacon [name], not enough candidates. Found: [length(valid_candidates)]. Minimum required: [mob_min].")
		SSticker.mode.waiting_for_candidates = FALSE
		members.Cut() //Empty the members list.
		candidates.Cut()

		if(announce)
			priority_announce("The distress signal has not received a response, the launch tubes are now recalibrating.", "Distress Beacon")

		if(was_purchased)
			refund_purchase()

		SSticker.mode.picked_call = null
		SSticker.mode.on_distress_cooldown = TRUE

		cooldown_timer = addtimer(CALLBACK(src, PROC_REF(reset)), COOLDOWN_COMM_REQUEST, TIMER_STOPPABLE)
		return

	var/list/datum/mind/picked_candidates = list()
	if(length(valid_candidates) > mob_max)
		for(var/i in 1 to mob_max)
			if(!length(valid_candidates)) //We ran out of candidates.
				break
			picked_candidates += pick_n_take(valid_candidates) //Get a random candidate, then remove it from the candidates list.

		for(var/datum/mind/M in valid_candidates)
			if(M.current)
				to_chat(M.current, span_warning("You didn't get selected to join the distress team. Better luck next time!"))
		message_admins("Distress beacon: [length(valid_candidates)] valid candidates were not selected.")
	else
		picked_candidates = valid_candidates // save some time
		message_admins("Distress beacon: All valid candidates were selected.")

	if(announce)
		priority_announce(dispatch_message, "Distress Beacon", sound = 'sound/AI/distressreceived.ogg')

	message_admins("Distress beacon: [name] finalized, starting spawns.")

	// begin loading the shuttle
	if(!SSmapping.shuttle_templates[shuttle_id])
		message_admins("Distress beacon: [name] couldn't find a valid shuttle template")
		if(was_purchased)
			refund_purchase()
		CRASH("ert called with invalid shuttle_id")
	var/datum/map_template/shuttle/S = SSmapping.shuttle_templates[shuttle_id]

	shuttle = SSshuttle.load_template_to_transit(S)
	if(!shuttle)
		message_admins("Distress beacon: shuttle loading failed")
		if(was_purchased)
			refund_purchase()
		reset()
		return
	shuttle.team = src

	spawn_items()

	if(mob_min > 0)
		if(length(picked_candidates))
			max_medics = max(round(length(picked_candidates) * 0.25), 1)
			for(var/datum/mind/recruit AS in picked_candidates)
				enlist(recruit)
			offer_open_places(mob_max - length(picked_candidates))
			addtimer(CALLBACK(src, PROC_REF(check_ert_timeout), shuttle), ERT_TIMEOUT)
		else
			message_admins("ERROR: No picked candidates, aborting.")
			if(was_purchased)
				refund_purchase()
			shuttle.intoTheSunset() // delete
			return

	if(auto_shuttle_launch)
		if(!shuttle.auto_launch())
			shuttle.intoTheSunset()
			message_admins("Distress beacon: [name] couldn't find a valid target to autolaunch")
			if(was_purchased)
				refund_purchase()
			CRASH("can't find a valid place to autolaunch ert shuttle towards")

	message_admins("Distress beacon: [name] finished spawning.")

	complete_purchase()
	candidates.Cut() //Blank out the candidates list for next time.

	cooldown_timer = addtimer(CALLBACK(src, PROC_REF(reset)), COOLDOWN_COMM_REQUEST, TIMER_STOPPABLE)

/datum/emergency_call/proc/add_candidate(mob/M)
	if(!M.client)
		return FALSE  //Not connected

	if(M.mind && (M.mind in candidates))
		return FALSE  //Already there.

	if(M.stat != DEAD)
		return FALSE  //Alive, could have been drafted into xenos or something else.

	if(!M.mind) //They don't have a mind
		return FALSE

	candidates += M.mind
	return TRUE


/datum/emergency_call/proc/get_spawn_point(is_for_items)
	var/obj/effect/landmark/L
	if(is_for_items)
		L = pick(shuttle?.item_spawns)
	else
		L = pick(shuttle?.mob_spawns)
	if(L)
		return get_turf(L)

/datum/emergency_call/proc/create_member(datum/mind/mind_to_assign) //Overriden in each distress call file.
	SHOULD_CALL_PARENT(TRUE)
	var/turf/spawn_loc = get_spawn_point()

	if(!istype(spawn_loc))
		CRASH("[type] failed to find a proper spawn_loc")

	if(!spawn_type)
		return spawn_loc
	var/mob/new_member = new spawn_type(spawn_loc)
	if(new_member.type == /mob/living/carbon/human) // Not a team of one certain species.
		var/mob/living/carbon/human/person = new_member
		person.randomize_species_and_appearance()
	return new_member


/datum/emergency_call/proc/spawn_items() //Allows us to spawn various things around the shuttle.
	return


/datum/emergency_call/proc/print_backstory(mob/living/carbon/human/M)
	return

#undef ERT_TIMEOUT
