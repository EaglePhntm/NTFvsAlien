SUBSYSTEM_DEF(economy)
	name = "Faction Economy"
	wait = WAGE_PAY_INTERVAL
	init_stage = INITSTAGE_LAST
	runlevels = RUNLEVEL_GAME
	priority = FIRE_PRIORITY_DEFAULT

/datum/controller/subsystem/economy/Initialize()
	register_default_job_wages()
	initialize_funds()
	return ..()

/datum/controller/subsystem/economy/fire(resumed)
	for(var/mob/living/carbon/human/H AS in GLOB.alive_human_list)
		if(H.stat == DEAD)
			continue
		if(!job_in_active_gamemode(H.job))
			continue
		if(!wages_enabled_for_faction(human_wage_faction(H)))
			continue
		pay_wage(H)
		if(MC_TICK_CHECK)
			return
