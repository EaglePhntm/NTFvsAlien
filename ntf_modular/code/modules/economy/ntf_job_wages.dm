// Per-job wages (modular). Values are in dollars per in-game day.
// 0 means no automatic wage. Can still be overridden/revoked at runtime via the wage console.

/proc/register_default_job_wages(faction = null, list/jobs = null)
	// Assign a sensible default to every job in scope, then apply explicit role overrides.
	if(!jobs)
		jobs = SSjob?.occupations
	for(var/datum/job/J as anything in jobs)
		if(!J)
			continue
		if(faction && job_faction(J) != faction)
			continue
		if(istype(J, /datum/job/xenomorph))
			GLOB.job_wages[J.type] = 0
			continue

		var/wage = DEFAULT_WAGE
		var/path = "[J.type]"

		// Department tuning
		switch(department_for_job(J))
			if(COMMAND_DEPARTMENT)
				wage = max(wage, 250)
			if("Medical")
				wage = max(wage, DEFAULT_WAGE * 1.25)
			if("Research")
				wage = max(wage, DEFAULT_WAGE * 1.25)
			if("Requisitions")
				wage = max(wage, DEFAULT_WAGE * 1.25)
			if("Security")
				wage = max(wage, DEFAULT_WAGE * 1.25)
			if("Auxiliary")
				wage = max(wage, DEFAULT_WAGE * 1.25)
			if("Service")
				wage = max(wage, DEFAULT_WAGE * 0.5)

		// Baseline by role family
		if(findtext(path, "/captain") || findtext(path, "/commander") || findtext(path, "/admiral") || findtext(path, "/liaison"))
			wage = 200
		else if(findtext(path, "/fieldcommander"))
			wage = 150
		else if(findtext(path, "/staffofficer") || findtext(path, "/chief") || findtext(path, "/professor"))
			wage = 125
		else if(findtext(path, "/pilot") || findtext(path, "/officer") || findtext(path, "/leader"))
			wage = 100
		else if(findtext(path, "/medic") || findtext(path, "/corpsman") || findtext(path, "/engineer") || findtext(path, "/researcher"))
			wage = 75
		else if(findtext(path, "/specialist") || findtext(path, "/veteran") || findtext(path, "/smartgunner"))
			wage = 75
		else if(findtext(path, "/squad/standard") || findtext(path, "/standard") || findtext(path, "/chef"))
			wage = DEFAULT_WAGE
		else if(findtext(path, "/survivor") || findtext(path, "/civilian") || findtext(path, "/colonist") || findtext(path, "/cult"))
			wage = DEFAULT_WAGE * 0.75
		else if(findtext(path, "/silicon/synthetic"))
			wage = 75
		else if(findtext(path, "/silicon/ai") || findtext(path, "/clf") || findtext(path, "/prisoner"))
			wage = 0

		GLOB.job_wages[J.type] = round(wage, 1)

	set_job_wage_if_exists(/datum/job/icc/security/marshal, DEFAULT_WAGE * 1.5, faction, jobs)
	set_job_wage_if_exists(/datum/job/icc/security/investigator, DEFAULT_WAGE * 1.2, faction, jobs)
	set_job_wage_if_exists(/datum/job/icc/security/deputy, DEFAULT_WAGE * 1.1, faction, jobs)
	set_job_wage_if_exists(/datum/job/icc/security/paramedic, DEFAULT_WAGE * 1.2, faction, jobs)
	set_job_wage_if_exists(/datum/job/icc/security/prison_guard, DEFAULT_WAGE * 1.1, faction, jobs)
	set_job_wage_if_exists(/datum/job/icc/security/k99_handler, DEFAULT_WAGE * 1.2, faction, jobs)

/proc/set_job_wage_if_exists(job_type, amount, faction = null, list/jobs = null)
	if(!ispath(job_type, /datum/job))
		return
	if(!jobs)
		jobs = SSjob?.occupations
	for(var/datum/job/J as anything in jobs)
		if(J.type == job_type)
			if(faction && job_faction(J) != faction)
				return
			GLOB.job_wages[job_type] = amount
			return
