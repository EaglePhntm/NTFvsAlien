/// An objective of a colony antagonist. Most count something up to [target_amount].
/datum/objective/colony
	name = "colony antagonist"
	target_amount = 1
	var/progress = 0
	/// The body of the target.
	var/mob/living/carbon/human/watched

/// Picks a target or an amount once the owner is known.
/datum/objective/colony/proc/prepare()
	return

/datum/objective/colony/Destroy(force, ...)
	watch(null)
	return ..()

/// Makes somebody the target, and keeps an eye on them in case they leave.
/datum/objective/colony/proc/watch(mob/living/carbon/human/person)
	if(watched)
		UnregisterSignal(watched, COMSIG_QDELETING)
	watched = person
	target = person?.mind
	if(watched)
		RegisterSignal(watched, COMSIG_QDELETING, PROC_REF(on_target_gone))

/// The target's body is gone, for example into cryosleep. Picks somebody else unless the objective is done.
/datum/objective/colony/proc/on_target_gone(mob/living/source)
	SIGNAL_HANDLER
	var/done = check_completion() // Before letting go: it may want to know whether they are dead.
	watch(null)
	if(done)
		completed = TRUE
	else
		addtimer(CALLBACK(src, PROC_REF(retarget), source.real_name), 1 SECONDS)

/datum/objective/colony/proc/retarget(gone_name)
	if(target || !owner?.current)
		return
	explanation_text = initial(explanation_text)
	progress = 0
	prepare()
	to_chat(owner.current, span_danger("[gone_name] is out of reach. New objective: [explanation_text]"))

/// Whether this person works for whoever runs things here, and so is worth going after.
/proc/is_colony_authority(mob/living/carbon/human/person)
	if(!ishuman(person) || !(person.job?.faction in list(FACTION_TERRAGOV, FACTION_ICC)))
		return FALSE
	return (person.job.job_flags & JOB_FLAG_ISCOMMAND) || istype(person.job, /datum/job/survivor/marshal) || istype(person.job, /datum/job/icc/security/marshal)

/datum/objective/colony/check_completion()
	return completed || progress >= target_amount

/datum/objective/colony/proc/add_progress(amount = 1)
	if(progress >= target_amount)
		return
	progress = min(progress + amount, target_amount)
	if(!owner?.current)
		return
	if(progress >= target_amount)
		to_chat(owner.current, span_greentext("Objective done: [explanation_text]"))
		return
	to_chat(owner.current, span_notice("[progress] of [target_amount]: [explanation_text]"))

/datum/objective/colony/survive
	name = "survive"
	explanation_text = "Be alive, out of prison and out of cuffs when the round ends."

/datum/objective/colony/survive/check_completion()
	var/datum/antagonist/colony/antag = owner.has_antag_datum(/datum/antagonist/colony)
	var/mob/living/carbon/human/survivor = owner.current
	return completed || (considered_alive(owner) && !antag?.is_arrested() && !(istype(survivor) && survivor.handcuffed))

/// Kill one particular person.
/datum/objective/colony/kill_target
	name = "kill somebody"
	explanation_text = "Kill anybody who works for the colony or the NTC."
	/// Only go for people in charge, if there are any.
	var/authority_only = FALSE

/datum/objective/colony/kill_target/New(text)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_death))

/// Without a target, any suitable kill counts.
/datum/objective/colony/kill_target/proc/on_death(datum/source, mob/living/carbon/human/dead)
	SIGNAL_HANDLER
	if(completed || !ishuman(dead) || !owner?.current || dead == owner.current)
		return
	if(target ? dead != watched : (!(dead.job?.faction in list(FACTION_TERRAGOV, FACTION_ICC)) || dead.get_killer() != owner.current))
		return
	to_chat(owner.current, target ? span_notice("[dead.real_name] is dead.") : span_greentext("Objective done: [explanation_text]"))
	completed = !target

/datum/objective/colony/kill_target/prepare()
	var/list/possible = list()
	var/list/in_charge = list()
	for(var/mob/living/carbon/human/person AS in GLOB.alive_human_list)
		if(person == owner.current || !person.mind || !person.ckey || !person.job || HAS_TRAIT(person, TRAIT_CLF))
			continue
		if(!(person.job.faction in list(FACTION_TERRAGOV, FACTION_ICC)))
			continue
		possible += person
		if(is_colony_authority(person))
			in_charge += person
	if(length(in_charge) && (authority_only || prob(50)))
		possible = in_charge
	if(!length(possible))
		return
	var/mob/living/carbon/human/chosen = pick(possible)
	watch(chosen)
	explanation_text = "Kill [chosen.real_name], the [chosen.job.title]."

/// Goes by the body, since the player may have left it for another by now.
/datum/objective/colony/kill_target/check_completion()
	return completed || watched?.stat == DEAD

/datum/objective/colony/kill_target/authority
	authority_only = TRUE

// ---- Who killed them ----

/mob/living/carbon/human
	/// The last person who attacked them, as a weakref, and when.
	var/datum/weakref/last_attacker_ref
	var/last_attacked_at = 0

/// Called for every logged attack on a person.
/mob/living/carbon/human/proc/remember_attacker(mob/attacker)
	last_attacker_ref = WEAKREF(attacker)
	last_attacked_at = world.time

/// Whoever attacked them in the last few minutes, and so is to blame if they die now.
/mob/living/carbon/human/proc/get_killer()
	if(world.time > last_attacked_at + 5 MINUTES)
		return null
	return last_attacker_ref?.resolve()
