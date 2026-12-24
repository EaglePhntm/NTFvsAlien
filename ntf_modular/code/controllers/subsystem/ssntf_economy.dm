SUBSYSTEM_DEF(economy)
	name = "Faction Economy"
	init_stage = INITSTAGE_LAST
	flags = SS_NO_FIRE
	/// TRUE while a cycle is being paid out, so two can't overlap.
	var/cycle_running = FALSE
	/// How many days have been paid out this round.
	var/cycles_run = 0

/datum/controller/subsystem/economy/Initialize()
	register_default_job_wages()
	initialize_funds()
	RegisterSignal(SSdaylight, COMSIG_DAYLIGHT_DAY_START, PROC_REF(on_day_start))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/economy/proc/on_day_start(datum/source)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(run_cycle))

/// A day's money, in order: operational budget, Command, departments, wages, loans.
/datum/controller/subsystem/economy/proc/run_cycle()
	if(cycle_running)
		return FALSE
	cycle_running = TRUE
	for(var/faction in GLOB.department_funds)
		if(faction in GLOB.operational_budgets)
			process_operational_budget_cycle(faction)
		process_department_auto_transfers(faction)
		top_up_department_payroll(faction)
		CHECK_TICK
	for(var/mob/living/carbon/human/worker AS in GLOB.alive_human_list.Copy())
		if(QDELETED(worker) || worker.stat == DEAD || !job_in_active_gamemode(worker.job))
			continue
		if(wages_enabled_for_faction(human_wage_faction(worker)))
			pay_wage(worker)
		CHECK_TICK
	process_daily_faction_loans()
	// pay_daily_stipend()
	cycles_run++
	cycle_running = FALSE
	return TRUE
