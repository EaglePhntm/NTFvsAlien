//This file deals with distress beacons. It randomizes between a number of different types when activated.
//There's also an admin commmand which lets you set one to your liking.


//The distress call parent.
/datum/emergency_call
	var/name = ""
	var/mob_max = 10
	var/mob_min = 1
	var/dispatch_message = "An encrypted signal has been received from a nearby vessel. Stand by." //Message displayed to marines once the signal is finalized.
	var/objectives = "" //Objectives to display to the members.
	var/list/datum/mind/members = list() //Currently-joined members.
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


/datum/game_mode/proc/activate_distress(datum/emergency_call/chosen_call)
	if(SSticker?.mode?.waiting_for_candidates) //It's already been activated
		return FALSE

	picked_call = chosen_call || get_random_call()
	picked_call = picked_call.get_unused()

	// Purchased ERTs keep their configured crew sizes instead of being randomized.
	if(!picked_call.was_purchased)
		picked_call.mob_max = rand(5, 15)

	return picked_call.activate()


/mob/dead/observer/verb/JoinResponseTeam()
	set name = "Join Response Team"
	set category = "Ghost"
	set desc = "Show your interest in a response team, or pick somebody in one that's on its way."

	GLOB.ghost_raffles.open(src)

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
	if(party?.waiting)
		QDEL_NULL(party)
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

// How ghosts join is in ntf_modular/code/modules/ghost_raffle/response_teams.dm.

/datum/emergency_call/proc/activate(announce = TRUE)
	if(!SSticker?.mode) //Something horribly wrong with the gamemode SSticker
		message_admins("Distress beacon: [name] attempted to activate but no gamemode exists")
		refund_purchase()
		return FALSE

	if(SSticker.mode.on_distress_cooldown) //It's already been called.
		message_admins("Distress beacon: [name] attempted to activate but distress is on cooldown")
		refund_purchase()
		return FALSE

	message_admins("Distress beacon: '[name]' activated.[mob_max > 0 ? " It waits until [get_needed_players()] ghosts are interested." : ""]")

	if(announce)
		priority_announce("A distress beacon has been launched from the [SSmapping.configs[SHIP_MAP].map_name].", title = "Distress Beacon", type = ANNOUNCEMENT_PRIORITY, sound = 'sound/AI/distressbeacon.ogg', color_override = "orange")

	SSticker.mode.on_distress_cooldown = TRUE

	if(mob_max > 0)
		SSticker.mode.waiting_for_candidates = TRUE
		party = new(src, announce)
		party.invite()
	else // Only sends supplies.
		candidate_timer = addtimer(CALLBACK(src, PROC_REF(do_activate), announce), 1 MINUTES, TIMER_STOPPABLE)
	return TRUE

/// Sends the shuttle, with the team on it. Returns FALSE if that failed.
/datum/emergency_call/proc/do_activate(announce = TRUE)
	candidate_timer = null
	SSticker.mode.waiting_for_candidates = FALSE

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
		return FALSE
	shuttle.team = src

	spawn_items()

	if(party)
		make_places()
	else
		launch_shuttle()

	message_admins("Distress beacon: [name] finished spawning.")

	complete_purchase()

	cooldown_timer = addtimer(CALLBACK(src, PROC_REF(reset)), COOLDOWN_COMM_REQUEST, TIMER_STOPPABLE)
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
