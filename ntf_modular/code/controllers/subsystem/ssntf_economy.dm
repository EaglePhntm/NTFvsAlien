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
		process_passive_income(faction) // Item 5
		if(faction in GLOB.operational_budgets)
			process_operational_budget_cycle(faction)
		pay_faction(faction)
		CHECK_TICK
	process_daily_faction_loans()
	// pay_daily_stipend()
	cycles_run++
	cycle_running = FALSE
	return TRUE

/// One faction's cycle, run early from its bank console.
/datum/controller/subsystem/economy/proc/run_faction_cycle(faction)
	if(cycle_running)
		return FALSE
	cycle_running = TRUE
	if(faction in GLOB.operational_budgets)
		send_operational_transfer(faction)
	pay_faction(faction)
	cycle_running = FALSE
	return TRUE

/// Funds a faction's departments from Command, then has them pay their staff.
/datum/controller/subsystem/economy/proc/pay_faction(faction)
	send_department_payroll(faction)
	process_department_auto_transfers(faction)
	if(!wages_enabled_for_faction(faction))
		return
	for(var/mob/living/carbon/human/worker AS in GLOB.alive_human_list.Copy())
		if(QDELETED(worker) || worker.stat == DEAD || human_wage_faction(worker) != faction || !job_in_active_gamemode(worker.job))
			continue
		pay_wage(worker)

/datum/controller/subsystem/economy/proc/process_passive_income(faction)
	var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
	if(!command_fund)
		return
	var/list/bills = faction_staffed_wage_department_totals(faction)
	var/total_wages = 0
	for(var/dept in bills)
		total_wages += bills[dept]
	// Item 5: Passive income covers 60% of wages
	var/passive_income = total_wages * 0.6
	deposit_to_account(command_fund, passive_income, "Command Budget", "Passive cycle income", "BANK AUTO")
