// Groups of arrivals that need the police and antagonist roles.

/datum/arrival_group/gang
	name = "Mob Members"
	description = "A few gangsters come to rob the colony, and to get rid of the other gang."
	briefing = list("The boss heard there's money in this colony. Rob its people, and don't let the other gang get there first.")
	weight = 8
	min_players = 2
	roles = list(
		/datum/arrival_role/gangster,
		/datum/arrival_role/gangster,
		/datum/arrival_role/gangster,
		/datum/arrival_role/gangster,
	)
	/// They all join the gang that has the fewest members now.
	var/datum/gang/gang

/// Gangsters are in no hurry to say what they do for a living.
/datum/job/survivor/gangster
	title = "Businessperson"
	outfit = null // Their gang dresses them.

/datum/arrival_role/gangster
	job = /datum/job/survivor/gangster
	in_records = FALSE

/datum/arrival_role/gangster/set_up(mob/living/carbon/human/member, datum/arrival_group/gang/group)
	if(!group.gang)
		group.gang = get_smallest_gang()
	make_gang_member(member, group.gang, dressed = TRUE)
	return ..()

/// The handler's dog comes along even if nobody plays it. Ghosts can enter a raffle for it then.
/datum/arrival_group/investigation/board()
	. = ..()
	if(!.)
		return
	var/mob/living/handler
	for(var/mob/living/member AS in members)
		if(istype(member, /mob/living/simple_animal/k99))
			return
		if(istype(member.job, /datum/job/icc/security/k99_handler))
			handler = member
	if(handler)
		var/mob/living/simple_animal/k99/dog = new(get_turf(handler))
		dog.offer_mob()

/datum/arrival_role/ufc_observer
	job = /datum/job/ufc_observer
	uses_job_spawn = TRUE
	briefing = list("See to it that the marshals follow the law, and treat anyone who's hurt.")

/datum/arrival_role/k99_handler
	job = /datum/job/icc/security/k99_handler
	uses_job_spawn = TRUE
	briefing = list("You're the only one who understands the K-99. Have it sniff people for drugs, and pass on what it finds.")

/datum/arrival_role/k99
	mob_type = /mob/living/simple_animal/k99
	briefing = list("You're the <b>K-99</b>. Stay with your handler, who is the only one who understands you.")

/// While the colony is closed the autopilot waits, because a shuttle that isn't let in can't dock.
/datum/arrival_group/find_landing_site()
	for(var/mob/living/member AS in members)
		if(!QDELETED(member) && is_refused_entry(member, member))
			return null
	return ..()

/// What a drug dealer cooks and sells is what the K-99 is trained to find.
/datum/reagent/street/product
	narcotic = TRUE

/// The CLF and the cult aren't let into a closed colony, so they don't set out before it opens.
/datum/arrival_group/can_arrive(ghost_count)
	return ..() && (!needed_faction || is_faction_cleared(needed_faction))
