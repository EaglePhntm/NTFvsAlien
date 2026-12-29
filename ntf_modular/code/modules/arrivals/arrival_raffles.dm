// Every role in a group of arrivals has a raffle in the Ghost Roles window (ghost_raffle/ghost_raffle.dm).

/datum/arrival_group
	/// The raffles of its roles, while ghosts can join.
	var/list/datum/ghost_raffle/arrival/raffles = list()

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

/datum/arrival_role/immigrant
	name = "Immigrant"

/datum/arrival_role/gangster
	name = "Gangster"

/datum/ghost_raffle/arrival
	var/datum/arrival_group/group
	var/role_type

/datum/ghost_raffle/arrival/New(datum/arrival_group/new_group, new_role_type)
	group = new_group
	role_type = new_role_type
	var/datum/arrival_role/role = new role_type
	name = role.get_name()
	if(istype(role, /datum/arrival_role/immigrant))
		text = "What you did for a living is random."
	else if(group.roles[1] == role_type)
		text = "Flies the shuttle."
	group_name = group.name
	group_text = group.description
	slots = 0
	for(var/other_type in group.roles)
		if(other_type == role_type)
			slots++
	return ..()

/datum/ghost_raffle/arrival/Destroy()
	group?.raffles -= src
	group = null
	return ..()

/datum/ghost_raffle/arrival/can_enter(mob/dead/observer/ghost)
	if(!..() || !group.can_join(ghost))
		return FALSE
	var/datum/arrival_role/role = role_type
	var/datum/job/their_job = initial(role.job) && SSjob.GetJobType(initial(role.job))
	if(their_job && is_banned_from(ghost.ckey, their_job.title))
		to_chat(ghost, span_warning("You're banned from playing as [their_job.title]."))
		return FALSE
	return TRUE

/// All roles are drawn together, when the group leaves.
/datum/ghost_raffle/arrival/start_countdown()
	group.start_countdown()
	draw_time = group.leaves_at

/datum/arrival_group/proc/open_raffles()
	for(var/role_type in roles)
		var/known = FALSE
		for(var/datum/ghost_raffle/arrival/raffle AS in raffles)
			if(raffle.role_type == role_type)
				known = TRUE
				break
		if(!known)
			raffles += new /datum/ghost_raffle/arrival(src, role_type)

/// Who gets which place: a list as long as the roles are, with a ghost or null for each.
/// The roles that the fewest ghosts want are drawn first. Whoever wins nothing gets a place that nobody wanted.
/datum/arrival_group/proc/assign_places()
	var/list/places = new(length(roles))
	var/list/left = shuffle(joinable_volunteers())
	var/list/by_demand = list()
	for(var/datum/ghost_raffle/arrival/raffle AS in raffles)
		by_demand[raffle] = length(raffle.entrants) / raffle.slots
	sortTim(by_demand, GLOBAL_PROC_REF(cmp_numeric_asc), associative = TRUE)
	for(var/datum/ghost_raffle/arrival/raffle AS in by_demand)
		for(var/i in 1 to length(roles))
			if(roles[i] != raffle.role_type)
				continue
			for(var/mob/dead/observer/ghost AS in left)
				if(!(ghost.ckey in raffle.entrants))
					continue
				places[i] = ghost
				left -= ghost
				break
	for(var/i in 1 to length(roles))
		if(!length(left))
			break
		if(!places[i])
			places[i] = popleft(left)
	return places

/datum/arrival_group/proc/close_raffles()
	QDEL_LIST(raffles)
