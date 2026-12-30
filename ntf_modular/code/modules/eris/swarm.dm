/**
 * The mind a roach swarm shares, from CEV-Eris.
 * Original: code/modules/mob/living/carbon/superior_animal/roach/roachmind.dm and roach.dm (AGPL v3).
 * A Fuhrer or Kaiser leads every roach near it. They go for whoever the leader goes for, wake up together,
 * and send their Seuches to whichever of them got hurt. A Fuhrer's swarm answers to a Kaiser's.
 */
#define ROACHMIND_CAP 33
/// Slightly more than vision distance
#define ROACHMIND_RANGE 10

/datum/overmind
	var/list/mob/living/simple_animal/hostile/eris/members = list()

/// Has every idle member attack someone
/datum/overmind/proc/target_enemy(atom/enemy)
	for(var/mob/living/simple_animal/hostile/eris/member AS in members)
		member.receive_target(enemy)

/// All sleepers, awaken
/datum/overmind/proc/awaken()
	for(var/mob/living/simple_animal/hostile/eris/member AS in members)
		if(member.stat != DEAD && member.AIStatus == AI_IDLE)
			member.toggle_ai(AI_ON)

/datum/overmind/roachmind
	var/mob/living/simple_animal/hostile/eris/roach/leader
	var/list/healers = list()
	var/list/casualties = list()
	var/datum/overmind/roachmind/superior
	var/list/datum/overmind/roachmind/subordinates = list()

/datum/overmind/roachmind/New(mob/living/simple_animal/hostile/eris/roach/new_leader)
	. = ..()
	leader = new_leader
	add_member(new_leader)

/datum/overmind/roachmind/Destroy()
	leader = null
	for(var/mob/living/simple_animal/hostile/eris/roach/orphan AS in members)
		orphan.overseer = null
	members.Cut()
	healers.Cut()
	casualties.Cut()
	superior?.subordinates -= src
	superior = null
	for(var/datum/overmind/roachmind/subordinate AS in subordinates)
		subordinate.superior = null
	subordinates.Cut()
	return ..()

/datum/overmind/roachmind/proc/add_member(mob/living/simple_animal/hostile/eris/roach/newcomer)
	members |= newcomer
	newcomer.overseer = src
	if(newcomer.gas_gain && newcomer != leader)
		healers |= newcomer

/datum/overmind/roachmind/proc/remove_member(mob/living/simple_animal/hostile/eris/roach/leaver)
	members -= leaver
	healers -= leaver
	casualties -= leaver
	leaver.overseer = null
	if(leaver != leader || QDELETED(src))
		return
	// Another Kaiser takes over, or the highest ranking Fuhrer left. Without either the swarm falls apart.
	var/mob/living/simple_animal/hostile/eris/roach/successor
	for(var/mob/living/simple_animal/hostile/eris/roach/candidate AS in members)
		if(candidate.stat != DEAD && candidate.swarm_rank > successor?.swarm_rank)
			successor = candidate
	if(!successor)
		qdel(src)
		return
	leader = successor

/// Healers are not attackers, they get left behind
/datum/overmind/roachmind/target_enemy(atom/enemy)
	for(var/mob/living/simple_animal/hostile/eris/roach/attacker AS in members - healers)
		attacker.receive_target(enemy)

/// A swarm ruled by a Fuhrer is subordinate to one ruled by a Kaiser, and lends it whoever fits
/datum/overmind/roachmind/proc/submit_to(datum/overmind/roachmind/higher)
	if(superior == higher || higher.leader.swarm_rank <= leader.swarm_rank)
		return
	superior?.subordinates -= src
	superior = higher
	higher.subordinates |= src
	if(get_dist(leader, higher.leader) > ROACHMIND_RANGE)
		return
	for(var/mob/living/simple_animal/hostile/eris/roach/soldier AS in members - leader)
		if(length(higher.members) >= ROACHMIND_CAP)
			return
		remove_member(soldier)
		higher.add_member(soldier)

/// Sends a Seuche with a full gas sac to everyone who's badly hurt
/datum/overmind/roachmind/proc/update_healing()
	var/list/readied = list()
	for(var/mob/living/simple_animal/hostile/eris/roach/healer AS in healers)
		if(healer.stat != DEAD && healer.gas_sac >= 20)
			readied += healer
	for(var/mob/living/simple_animal/hostile/eris/roach/casualty AS in casualties)
		if(!length(readied))
			return
		var/mob/living/simple_animal/hostile/eris/roach/closest
		for(var/mob/living/simple_animal/hostile/eris/roach/healer AS in readied)
			if(healer.z == casualty.z && get_dist(healer, casualty) <= ROACHMIND_RANGE && (!closest || get_dist(healer, casualty) < get_dist(closest, casualty)))
				closest = healer
		if(!closest)
			continue
		readied -= closest
		if(get_dist(closest, casualty) <= closest.gas_range + 1)
			closest.gas_attack()
			casualties -= casualty
		else if(!closest.target)
			closest.stop_automated_movement = TRUE
			closest.Goto(casualty, closest.move_to_delay, 1)

/mob/living/simple_animal/hostile/eris/roach
	/// The mind of the swarm it's in, if any
	var/datum/overmind/roachmind/overseer
	/// Who leads when they meet. 0 can't lead.
	var/swarm_rank = 0

/mob/living/simple_animal/hostile/eris/roach/fuhrer
	swarm_rank = 1

/mob/living/simple_animal/hostile/eris/roach/kaiser
	swarm_rank = 2

/// Joins the swarm of a leader in sight. Leaders start their own, and Fuhrers put theirs under a Kaiser's.
/mob/living/simple_animal/hostile/eris/roach/proc/find_overseer()
	if(stat == DEAD || client || !isturf(loc))
		return FALSE
	if(overseer && overseer.leader != src)
		if(overseer.leader.z == z && get_dist(src, overseer.leader) <= ROACHMIND_RANGE)
			return TRUE // Still in the swarm
		overseer.remove_member(src)
	for(var/mob/living/simple_animal/hostile/eris/roach/superior in view(8, src))
		if(superior.swarm_rank <= swarm_rank || superior.stat == DEAD || superior.client)
			continue
		if(!superior.overseer)
			new /datum/overmind/roachmind(superior)
		if(overseer)
			overseer.submit_to(superior.overseer)
			return TRUE
		if(length(superior.overseer.members) < ROACHMIND_CAP)
			superior.overseer.add_member(src)
			return TRUE
	if(!overseer && swarm_rank)
		new /datum/overmind/roachmind(src)
	return !!overseer

/mob/living/simple_animal/hostile/eris/roach/fuhrer/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(target && target != had_target)
		overseer?.target_enemy(target)

/mob/living/simple_animal/hostile/eris/roach/kaiser/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(target && target != had_target)
		overseer?.target_enemy(target)

// Only leaders and Panzers are worth a healer's trip
/mob/living/simple_animal/hostile/eris/roach/proc/check_casualty()
	if(!overseer)
		return
	if(health < maxHealth * 0.5)
		overseer.casualties |= src
		overseer.update_healing()
	else if(health >= maxHealth * 0.75)
		overseer.casualties -= src

/mob/living/simple_animal/hostile/eris/roach/tank/on_hurt(amount)
	. = ..()
	check_casualty()

#undef ROACHMIND_CAP
#undef ROACHMIND_RANGE
