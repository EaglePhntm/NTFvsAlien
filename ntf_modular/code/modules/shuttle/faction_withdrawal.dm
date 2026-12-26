/*
 * Faction withdrawal, started from a communications console.
 *
 * It takes WITHDRAWAL_TIME and can be cancelled until it finishes. After that the faction has no open job slots
 * and can't launch dropships from a ship level, only from the ground.
 * Once any faction has withdrawn, the round ends when only one of NTC, SOM and the normal hive is still standing.
 */

#define WITHDRAWAL_TIME (15 MINUTES)
/// The last faction has to be the only one standing for this long, so a respawn or a rescue still counts.
#define LAST_FACTION_GRACE (2 MINUTES)

/// How long after calling one off a faction can start another, as everybody hears about it.
#define WITHDRAWAL_COOLDOWN (5 MINUTES)

GLOBAL_LIST_EMPTY(faction_withdrawals)	// faction -> /datum/faction_withdrawal
GLOBAL_LIST_EMPTY(next_withdrawal)	// faction -> world.time when it can start another

/datum/faction_withdrawal
	var/faction
	var/finished = FALSE
	var/timer_id

/datum/faction_withdrawal/New(new_faction, actor)
	faction = new_faction
	timer_id = addtimer(CALLBACK(src, PROC_REF(finish)), WITHDRAWAL_TIME, TIMER_STOPPABLE)
	GLOB.faction_withdrawals[faction] = src
	priority_announce("[faction] has begun withdrawing from the area. The withdrawal will be complete in [WITHDRAWAL_TIME / (1 MINUTES)] minutes.", "Faction Withdrawal", "Ordered by [actor].")
	log_game("[actor] started the withdrawal of [faction].")

/datum/faction_withdrawal/Destroy()
	deltimer(timer_id)
	if(GLOB.faction_withdrawals[faction] == src)
		GLOB.faction_withdrawals -= faction
	return ..()

/datum/faction_withdrawal/proc/cancel(actor)
	if(finished)
		return FALSE
	priority_announce("[faction] has called off its withdrawal.", "Faction Withdrawal", "Ordered by [actor].")
	log_game("[actor] cancelled the withdrawal of [faction].")
	GLOB.next_withdrawal[faction] = world.time + WITHDRAWAL_COOLDOWN
	qdel(src)
	return TRUE

/datum/faction_withdrawal/proc/finish()
	if(finished)
		return
	finished = TRUE
	for(var/datum/job/job AS in SSjob.occupations)
		if(job.faction != faction || !(job.job_flags & (JOB_FLAG_LATEJOINABLE|JOB_FLAG_ROUNDSTARTJOINABLE)))
			continue
		job.max_positions = 0 // Stops job points from opening new slots later.
		if(job.total_positions)
			job.set_job_positions(0)
	priority_announce("[faction] has withdrawn. No reinforcements will arrive, and its dropships can only be flown from the ground.", "Faction Withdrawal", "Withdrawal complete.")
	log_game("[faction] has withdrawn.")

/proc/faction_has_withdrawn(faction)
	var/datum/faction_withdrawal/withdrawal = GLOB.faction_withdrawals[faction]
	return !!withdrawal?.finished

/// Starts or cancels a withdrawal. Returns TRUE if anything changed.
/proc/toggle_faction_withdrawal(faction, actor)
	var/datum/faction_withdrawal/withdrawal = GLOB.faction_withdrawals[faction]
	if(withdrawal)
		return withdrawal.cancel(actor)
	if(world.time < GLOB.next_withdrawal[faction])
		return FALSE
	if(!SSticker.HasRoundStarted() || !istype(SSticker.mode, /datum/game_mode/infestation/secret_of_life))
		return FALSE
	new /datum/faction_withdrawal(faction, actor)
	return TRUE

/proc/withdrawal_ui_data(faction)
	var/datum/faction_withdrawal/withdrawal = GLOB.faction_withdrawals[faction]
	return list(
		"allowed" = istype(SSticker.mode, /datum/game_mode/infestation/secret_of_life),
		"active" = !!withdrawal,
		"finished" = !!withdrawal?.finished,
		"minutes_left" = withdrawal && !withdrawal.finished ? CEILING(timeleft(withdrawal.timer_id) / (1 MINUTES), 1) : 0,
	)

// ---- Flight ----

/// TRUE, with a message, if the user's faction has withdrawn and they're trying to fly from a ship.
/proc/withdrawal_grounds_pilot(mob/user)
	var/turf/user_turf = get_turf(user)
	if(!user_turf || !faction_has_withdrawn(user.get_true_faction()))
		return FALSE
	if(!is_mainship_level(user_turf.z) && !is_antagmainship_level(user_turf.z))
		return FALSE
	to_chat(user, span_warning("[user.get_true_faction()] has withdrawn. Its dropships can only be flown from the ground."))
	return TRUE

/obj/docking_port/mobile/marine_dropship
	/// The faction that last flew it or switched its autopilot on.
	var/pilot_faction

/obj/docking_port/mobile/marine_dropship/can_move_topic(mob/user)
	if(withdrawal_grounds_pilot(user))
		return FALSE
	. = ..()
	if(.)
		pilot_faction = user.get_true_faction()

/obj/machinery/computer/shuttle/marine_dropship/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action == "automation_on" && params["automation_on"])
		if(withdrawal_grounds_pilot(ui.user))
			return TRUE
		var/obj/docking_port/mobile/marine_dropship/shuttle = SSshuttle.getShuttle(shuttleId)
		if(shuttle)
			shuttle.pilot_faction = ui.user.get_true_faction()
	return ..()

/// The autopilot can't take off from a ship for a withdrawn faction either.
/obj/docking_port/mobile/marine_dropship/proc/autopilot_grounded()
	if(!faction_has_withdrawn(pilot_faction) || (!is_mainship_level(z) && !is_antagmainship_level(z)))
		return FALSE
	automatic_cycle_on = FALSE
	deltimer(cycle_timer)
	return TRUE

/obj/docking_port/mobile/marine_dropship/prepare_going_to_previous_destination()
	if(!autopilot_grounded())
		return ..()

/obj/docking_port/mobile/marine_dropship/go_to_previous_destination()
	if(!autopilot_grounded())
		return ..()

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/take_off()
	if(ui_user && withdrawal_grounds_pilot(ui_user))
		return
	return ..()

/obj/structure/caspart/caschair/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action == "launch" && withdrawal_grounds_pilot(ui.user))
		return TRUE
	return ..()

// ---- Round end ----

/// TRUE if the faction still has a player who is alive and free. Cuffed and nested people don't count.
/proc/faction_is_standing(faction)
	if(faction_has_withdrawn(faction))
		return FALSE
	for(var/mob/living/carbon/member AS in GLOB.alive_human_list + GLOB.alive_xeno_list)
		if(!member.ckey || member.stat == DEAD || member.get_true_faction() != faction)
			continue
		if(member.handcuffed || istype(member.buckled, /obj/structure/bed/nest))
			continue
		return TRUE
	return FALSE

/datum/game_mode/infestation/secret_of_life
	/// The only faction still standing, and since when.
	var/last_faction
	var/last_faction_since = 0

/datum/game_mode/infestation/secret_of_life/check_finished()
	. = ..()
	if(. || round_finished)
		return
	return check_last_faction_standing()

/// Ends the round if a faction has withdrawn and at most one of the main three is left.
/datum/game_mode/infestation/secret_of_life/proc/check_last_faction_standing()
	var/any_withdrawn = FALSE
	for(var/faction in GLOB.faction_withdrawals)
		if(faction_has_withdrawn(faction))
			any_withdrawn = TRUE
			break
	if(!any_withdrawn)
		return FALSE
	var/list/standing = list()
	for(var/faction in list(FACTION_TERRAGOV, FACTION_SOM, FACTION_XENO_NORMAL))
		if(faction_is_standing(faction))
			standing += faction
	if(length(standing) > 1)
		last_faction_since = 0
		return FALSE
	var/survivor = length(standing) ? standing[1] : "Nobody"
	if(!last_faction_since || last_faction != survivor)
		last_faction = survivor
		last_faction_since = world.time
		return FALSE
	if(world.time < last_faction_since + LAST_FACTION_GRACE)
		return FALSE
	round_finished = length(standing) ? "[survivor] Major Victory" : "DRAW: No Faction Left Standing"
	message_admins("Round finished: [round_finished]")
	return TRUE

#undef WITHDRAWAL_TIME
#undef WITHDRAWAL_COOLDOWN
#undef LAST_FACTION_GRACE
