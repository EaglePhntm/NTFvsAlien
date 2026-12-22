SUBSYSTEM_DEF(economy)
	name = "Faction Economy"
	wait = WAGE_PAY_INTERVAL
	init_stage = INITSTAGE_LAST
	runlevels = RUNLEVEL_GAME
	priority = FIRE_PRIORITY_DEFAULT
	var/last_cycle_stamp = 0

/datum/controller/subsystem/economy/Initialize()
	register_default_job_wages()
	initialize_funds()
	return ..()

/datum/controller/subsystem/economy/fire(resumed)
	// A suspended fire resumes from the top; only run the wage cycle once per interval.
	if(world.time - last_cycle_stamp < WAGE_PAY_INTERVAL - 10)
		return
	last_cycle_stamp = world.time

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

	for(var/faction in GLOB.operational_budgets)
		process_operational_budget_cycle(faction)
		if(MC_TICK_CHECK)
			return

	// Settle inter-faction loan principal + interest once per in-game day.
	var/current_day = round(world.time / LOAN_DAY_INTERVAL)
	if(current_day > GLOB.last_loan_day)
		GLOB.last_loan_day = current_day
		process_daily_faction_loans()
