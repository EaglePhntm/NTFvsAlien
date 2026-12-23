// Per-job wages (modular). Values are in dollars per WAGE_PAY_INTERVAL (30 minutes).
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

		// Baseline by role family
		if(findtext(path, "/captain") || findtext(path, "/commander") || findtext(path, "/admiral"))
			wage = 1800
		else if(findtext(path, "/fieldcommander"))
			wage = 1500
		else if(findtext(path, "/staffofficer") || findtext(path, "/chief") || findtext(path, "/professor"))
			wage = 1200
		else if(findtext(path, "/pilot") || findtext(path, "/officer") || findtext(path, "/leader"))
			wage = 960
		else if(findtext(path, "/medic") || findtext(path, "/corpsman") || findtext(path, "/engineer") || findtext(path, "/researcher"))
			wage = 720
		else if(findtext(path, "/specialist") || findtext(path, "/veteran") || findtext(path, "/smartgunner"))
			wage = 840
		else if(findtext(path, "/squad/standard") || findtext(path, "/standard"))
			wage = 540
		else if(findtext(path, "/survivor") || findtext(path, "/civilian") || findtext(path, "/colonist"))
			wage = 240
		else if(findtext(path, "/silicon/synthetic"))
			wage = 1050
		else if(findtext(path, "/silicon/ai"))
			wage = 0

		// Department tuning
		switch(department_for_job(J))
			if(COMMAND_DEPARTMENT)
				wage = max(wage, 900)
			if("Medical")
				wage = max(wage, 660)
			if("Research")
				wage = max(wage, 720)
			if("Requisitions")
				wage = max(wage, 780)
			if("Security")
				wage = max(wage, 720)
			if("Auxiliary")
				wage = max(wage, 600)
			if("Service")
				wage = max(wage, 360)

		GLOB.job_wages[J.type] = round(wage, 1)

	// Explicit named overrides. text2path() keeps this file safe when a job is not compiled in.
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/captain"), 1800, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/fieldcommander"), 1500, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/staffofficer"), 1050, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/pilot"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/transportofficer"), 900, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/mech_pilot"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/command/corporateliaison"), 1350, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/engineering/chief"), 1260, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/engineering/tech"), 780, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/requisitions/officer"), 1020, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/medical/professor"), 1260, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/medical/medicalofficer"), 840, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/medical/researcher"), 900, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/security/security_officer"), 780, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/leader"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/specialist"), 900, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/smartgunner"), 840, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/engineer"), 720, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/corpsman"), 720, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/standard"), 540, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/robot"), 240, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/squad/vatgrown"), 300, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/silicon/synthetic"), 1050, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/terragov/silicon/ai"), 0, faction, jobs)

	set_job_wage_if_exists(text2path("/datum/job/som/command/commander"), 1650, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/command/fieldcommander"), 1440, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/command/staffofficer"), 1020, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/command/pilot"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/command/mech_pilot"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/requisitions/officer"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/engineering/chief"), 1200, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/engineering/tech"), 750, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/medical/professor"), 1200, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/medical/medicalofficer"), 810, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/squad/leader"), 960, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/squad/veteran"), 900, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/squad/engineer"), 720, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/squad/medic"), 720, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/som/squad/standard"), 540, faction, jobs)

	set_job_wage_if_exists(text2path("/datum/job/clf/leader"), 900, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/clf/specialist"), 780, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/clf/medic"), 660, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/clf/standard"), 480, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/clf/breeder"), 360, faction, jobs)

	set_job_wage_if_exists(text2path("/datum/job/vsd_squad/leader"), 1260, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/vsd_squad/spec"), 1020, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/vsd_squad/medic"), 780, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/vsd_squad/engineer"), 780, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/vsd_squad/standard"), 600, faction, jobs)

	set_job_wage_if_exists(text2path("/datum/job/icc/leader"), 1020, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/icc/guard"), 780, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/icc/medic"), 720, faction, jobs)
	set_job_wage_if_exists(text2path("/datum/job/icc/standard"), 540, faction, jobs)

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
