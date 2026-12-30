// What ghosts see of a group of arrivals. How they join is in ghost_raffle/ghost_party.dm.

/datum/ghost_party/arrivals
	needs_mind = FALSE
	var/datum/arrival_group/group

/datum/ghost_party/arrivals/New(datum/arrival_group/new_group)
	group = new_group
	name = group.name
	text = "[group.description] You can go back to the body you have now."
	needed = group.min_players
	roles_text = group.describe_roles()
	return ..()

/datum/ghost_party/arrivals/Destroy()
	if(group?.party == src)
		group.party = null
	if(group in SSarrivals.waiting)
		SSarrivals.waiting -= group
	group = null
	return ..()

/datum/arrival_group/proc/describe_roles()
	var/list/amounts = list()
	for(var/role_type in roles)
		var/datum/arrival_role/role = new role_type
		amounts[role.get_name()]++
	var/list/names = list()
	for(var/role_name in amounts)
		names += amounts[role_name] > 1 ? "[amounts[role_name]] x [role_name]" : role_name
	return names.Join(", ")

/datum/ghost_party/arrivals/make_bodies()
	return group.board()

/datum/ghost_party/arrivals/give_body(mob/dead/observer/ghost, mob/living/body)
	remove_body(body)
	group.join(ghost, body)
	return TRUE

/// The name of the role that ghosts see before they pick it.
/datum/arrival_role
	var/name

/datum/arrival_role/proc/get_name()
	if(name)
		return name
	var/datum/job/their_job = job && SSjob.GetJobType(job)
	if(their_job)
		return their_job.title
	var/mob/body = mob_type
	return capitalize(format_text(initial(body.name)))

/// A line about this one, for ghosts who think about playing them.
/datum/arrival_role/proc/get_text(mob/living/body, datum/arrival_group/group)
	return body == group.pilot ? "Flies the shuttle." : null

/datum/arrival_role/immigrant
	name = "Immigrant"

/datum/arrival_role/immigrant/get_text(mob/living/body, datum/arrival_group/group)
	return "Used to work as \a [lowertext(body.job.title)].[body == group.pilot ? " Flies the shuttle." : ""]"

/datum/arrival_role/gangster
	name = "Gangster"
