// The daily money cycle, run by SSeconomy when SSdaylight says a new day has started. The order matters:
// operational budget -> Command -> departments -> wages, so the money is in place before anyone is paid from it.

GLOBAL_LIST_EMPTY(department_auto_transfers)	// faction -> list(department -> per-cycle amount; negative takes money back to Command)

/// How long one economy cycle (an in-game day) lasts in real time.
/proc/economy_cycle_length()
	return max(1, SSdaylight.daylight_cycle) MINUTES

/// Real minutes until the next cycle, or null while the clock is paused or hasn't started.
/proc/minutes_to_next_economy_cycle()
	if(!SSdaylight.clock_started || SSdaylight.clock_paused)
		return null
	var/datum/daylight_keyframe/morning = SSdaylight.phase_keyframe("Morning")
	if(!morning)
		return null
	var/wait = morning.time - SSdaylight.time_of_day()
	if(wait <= 0)
		wait += 24 HOURS
	return max(1, round(wait / (24 HOURS) * SSdaylight.daylight_cycle, 1))

/proc/economy_cycle_text()
	var/minutes = minutes_to_next_economy_cycle()
	return "One cycle is one in-game day ([SSdaylight.daylight_cycle] minutes). [isnull(minutes) ? "The day clock is stopped." : "The next one is in about [minutes] minute\s."]"

/proc/get_department_auto_transfer(faction, department)
	var/list/transfers = GLOB.department_auto_transfers[faction]
	if(!isnull(transfers?[department]))
		return transfers[department]
	// Departments get their old baseline payout unless command changes it. It's only free money for factions with an operational budget.
	return (faction in GLOB.operational_budgets) ? OPERATIONAL_DEPARTMENT_PAYOUT : 0

/proc/set_department_auto_transfer(faction, department, amount, actor)
	if(department == COMMAND_DEPARTMENT || !isnum(amount) || !get_department_fund(faction, department))
		return FALSE
	amount = clamp(round(amount, 0.01), -OPERATIONAL_BUDGET_CAP, OPERATIONAL_BUDGET_CAP)
	LAZYINITLIST(GLOB.department_auto_transfers[faction])
	GLOB.department_auto_transfers[faction][department] = amount
	log_account_action(get_department_fund(faction, department), actor, "Automatic transfer set to [amount] per cycle")
	return TRUE

/// Moves the scheduled amounts between Command and the departments. Money comes in before it goes out.
/proc/process_department_auto_transfers(faction)
	var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
	if(!command_fund)
		return
	for(var/incoming in list(TRUE, FALSE))
		for(var/department in GLOB.department_names)
			if(department == COMMAND_DEPARTMENT)
				continue
			var/amount = get_department_auto_transfer(faction, department)
			var/datum/money_account/fund = get_department_fund(faction, department)
			if(!fund || !amount || (amount < 0) != incoming)
				continue
			if(incoming)
				if(fund.money >= amount)
					transfer_between_accounts(fund, command_fund, amount, "Scheduled transfer to [COMMAND_DEPARTMENT]", "BANK AUTO")
			else
				if(command_fund.money >= amount)
					transfer_between_accounts(command_fund, fund, amount, "Scheduled transfer from [COMMAND_DEPARTMENT]", "BANK AUTO")

/// Command covers whatever a department is short of for today's wages, as far as it can after paying its own staff.
/proc/top_up_department_payroll(faction)
	var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
	if(!command_fund || !wages_enabled_for_faction(faction))
		return
	var/list/bills = faction_staffed_wage_department_totals(faction)
	for(var/department in bills)
		if(department == COMMAND_DEPARTMENT)
			continue
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(!fund)
			continue
		var/spare = command_fund.money - (bills[COMMAND_DEPARTMENT] || 0)
		var/shortfall = min(bills[department] - fund.money, spare)
		if(shortfall > 0)
			transfer_between_accounts(command_fund, fund, shortfall, "Payroll cover for [department]", "BANK AUTO")

/* Unused
/// What the N-UI stipend used to pay every STIPEND_INTERVAL.
#define STIPEND_AMOUNT 250
#define STIPEND_INTERVAL (20 MINUTES)

/// The N-UI stipend is paid with everything else at the start of the day in this mode, not on its own timer.
/datum/game_mode/infestation/secret_of_life/give_wages()
	return

/// Pays a day's worth of the N-UI stipend, at the same rate as before.
/proc/pay_daily_stipend()
	if(!istype(SSticker.mode, /datum/game_mode/infestation/secret_of_life))
		return
	for(var/faction in SSticker.mode.stat_list)
		var/datum/faction_stats/faction_stats = SSticker.mode.stat_list[faction]
		faction_stats.apply_cash(round(STIPEND_AMOUNT * economy_cycle_length() / STIPEND_INTERVAL))

#undef STIPEND_AMOUNT
#undef STIPEND_INTERVAL
*/

/// What Command is left with each cycle, before wages: its operational transfer, less what it passes on to the departments.
/proc/command_cycle_income(faction)
	if(faction in GLOB.operational_budgets)
		var/datum/money_account/budget = get_operational_budget(faction)
		. = min(operational_cycle_transfer(faction), max(0, budget?.money))
	for(var/department in GLOB.department_names)
		if(department != COMMAND_DEPARTMENT)
			. -= get_department_auto_transfer(faction, department)

/// The wage forecast shared by the wage console and the liaison office terminal.
/proc/payroll_forecast_html(faction)
	var/list/department_totals = faction_staffed_wage_department_totals(faction)
	. = "<table class='bank-table'><tr><th>Department</th><th>Staffed wage/cycle</th><th>Fund balance</th><th>Forecast</th></tr>"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		var/burn = round(department_totals[department] || 0, 0.01)
		var/balance = fund ? round(fund.money, 0.01) : 0
		var/income = department == COMMAND_DEPARTMENT ? command_cycle_income(faction) : get_department_auto_transfer(faction, department)
		. += "<tr><td>[department]</td><td>[burn]c</td><td>[balance]c</td><td>[fund_trend_text(balance, income - burn)]</td></tr>"
	. += "</table><div class='bank-muted'>Each role is paid by its own department. [COMMAND_DEPARTMENT] covers a department that comes up short. [economy_cycle_text()]</div>"
