// Faction operational budgets, controlled by liaisons and never by command.
// Budgets react to each wage cycle's gains vs spending and fund a baseline department payout.

/proc/is_liaison_job(datum/job/J)
	if(!istype(J))
		return FALSE
	if(findtext("[J.type]", "liaison") || findtext("[J.type]", "corporateliaison"))
		return TRUE
	var/title = lowertext("[J.title]")
	return findtext(title, "liaison") || findtext(title, "operations officer")

/proc/is_liaison_user(mob/user)
	var/mob/living/carbon/human/H = user
	return istype(H) && is_liaison_job(H.job)

/proc/liaison_factions()
	var/list/factions = list()
	for(var/path_text in GLOB.operational_liaison_roles)
		var/job_type = text2path(path_text)
		if(!ispath(job_type, /datum/job))
			continue
		var/datum/job/J = new job_type()
		var/faction = job_faction(J)
		qdel(J)
		if(faction && faction != FACTION_NEUTRAL && !(faction in GLOB.noncanon_factions))
			factions[faction] = TRUE

	for(var/datum/job/J as anything in SSjob?.occupations)
		if(!is_liaison_job(J))
			continue
		var/faction = job_faction(J)
		if(faction && faction != FACTION_NEUTRAL && !(faction in GLOB.noncanon_factions))
			factions[faction] = TRUE

	return factions

/proc/initialize_operational_budgets()
	for(var/faction in liaison_factions())
		var/datum/money_account/budget = GLOB.operational_budgets[faction]
		if(!budget)
			budget = create_account("[faction] [OPERATIONAL_BUDGET_KEY]", OPERATIONAL_BUDGET_START)
			budget.security_level = 1
			GLOB.operational_budgets[faction] = budget
		if(isnull(GLOB.operational_command_transfers[faction]))
			GLOB.operational_command_transfers[faction] = OPERATIONAL_COMMAND_TRANSFER_DEFAULT
		get_operational_ledger(faction)

/proc/get_operational_budget(faction)
	return GLOB.operational_budgets[faction]

/proc/is_operational_budget_account(datum/money_account/account)
	if(!account)
		return FALSE
	for(var/faction in GLOB.operational_budgets)
		if(GLOB.operational_budgets[faction] == account)
			return TRUE
	return FALSE

/proc/get_operational_ledger(faction)
	var/list/ledger = GLOB.operational_cycle_ledgers[faction]
	if(!ledger)
		ledger = list("gains" = 0, "spends" = 0, "payroll" = 0, "reclones" = 0, "last_delta" = 0, "notes" = list())
		GLOB.operational_cycle_ledgers[faction] = ledger
	return ledger

/proc/record_faction_gain(faction, amount, reason = "")
	if(!faction || !isnum(amount) || amount <= 0 || !(faction in GLOB.operational_budgets))
		return
	var/list/ledger = get_operational_ledger(faction)
	ledger["gains"] += amount
	if(reason)
		LAZYADD(ledger["notes"], "+[round(amount, 0.01)] [reason]")

/proc/record_faction_spend(faction, amount, reason = "")
	if(!faction || !isnum(amount) || amount <= 0 || !(faction in GLOB.operational_budgets))
		return
	var/list/ledger = get_operational_ledger(faction)
	ledger["spends"] += amount
	if(findtext(reason, "Reclone"))
		ledger["reclones"] += amount
	if(reason)
		LAZYADD(ledger["notes"], "-[round(amount, 0.01)] [reason]")

/proc/record_faction_payroll(faction, amount)
	if(!faction || !isnum(amount) || amount <= 0 || !(faction in GLOB.operational_budgets))
		return
	var/list/ledger = get_operational_ledger(faction)
	ledger["payroll"] += amount

/proc/announce_operational_budget_change(faction, message)
	if(!faction || !message)
		return
	faction_announce(message, title = "[faction] Operational Budget", should_play_sound = FALSE, to_faction = faction)

/proc/adjust_operational_budget(faction, amount, reason, actor = null, announce = TRUE)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!budget || !isnum(amount) || amount == 0)
		return 0
	amount = round(amount, 0.01)
	var/old_balance = budget.money
	budget.money = clamp(budget.money + amount, 0, OPERATIONAL_BUDGET_CAP)
	var/delta = round(budget.money - old_balance, 0.01)
	if(delta == 0)
		return 0
	log_transaction(budget, actor || "Liaison Office", "[reason] (change [delta > 0 ? "+" : ""][delta])", delta, "LIAISON")
	if(announce)
		announce_operational_budget_change(faction, "[faction] operational budget [delta > 0 ? "increased" : "decreased"] by [abs(delta)]c to [round(budget.money, 0.01)]c ([reason]).")
	return delta

/proc/process_operational_budget_cycle(faction)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!budget)
		return FALSE
	var/list/ledger = get_operational_ledger(faction)

	var/gains = round(ledger["gains"], 0.01)
	var/spends = round(ledger["spends"] + ledger["payroll"], 0.01)
	var/reclones = round(ledger["reclones"], 0.01)
	var/delta = round((gains - spends) * OPERATIONAL_PROFIT_SHARE - reclones * OPERATIONAL_RECLONE_WEIGHT, 0.01)
	var/applied = adjust_operational_budget(faction, delta, "Wage-cycle profit/loss review", "Liaison Office", announce = FALSE)

	ledger["gains"] = 0
	ledger["spends"] = 0
	ledger["payroll"] = 0
	ledger["reclones"] = 0
	ledger["last_delta"] = applied
	ledger["notes"] = list()

	var/paid_command = send_operational_transfer(faction)
	announce_operational_budget_change(faction, "Operational budget review: gains [gains]c, spending [spends]c (recloning [reclones]c); budget [applied >= 0 ? "+" : ""][applied] to [round(budget.money, 0.01)]c. Sent [paid_command]c to [COMMAND_DEPARTMENT] for itself and the departments.")
	return TRUE

/// Sends Command its transfer for the cycle and returns the amount. Command passes the departments' part on.
/proc/send_operational_transfer(faction)
	var/datum/money_account/budget = get_operational_budget(faction)
	var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
	var/amount = min(operational_cycle_transfer(faction), budget?.money)
	if(!command_fund || amount <= 0)
		return 0
	return transfer_between_accounts(budget, command_fund, amount, "Scheduled operational transfer to [COMMAND_DEPARTMENT] department fund", "LIAISON") ? amount : 0

/// The wage bill the budget covers each cycle, or 0 if the liaison has switched that off.
/proc/budget_payroll_cover(faction)
	if(!auto_pay_enabled(GLOB.budget_auto_pay, faction) || !wages_enabled_for_faction(faction))
		return 0
	return faction_staffed_wage_cycle_total(faction)

/// What the budget sends Command each cycle: the wage bill, the liaison's transfer and the departments' baseline funding.
/proc/operational_cycle_transfer(faction)
	return max(0, round(budget_payroll_cover(faction) + (GLOB.operational_command_transfers[faction] || 0) + OPERATIONAL_DEPARTMENT_PAYOUT * (length(GLOB.department_names) - 1), 0.01))

/proc/set_operational_command_transfer(faction, amount, actor)
	if(!(faction in GLOB.operational_budgets))
		return FALSE
	amount = max(0, min(round(amount, 0.01), OPERATIONAL_BUDGET_CAP))
	GLOB.operational_command_transfers[faction] = amount
	announce_operational_budget_change(faction, "[faction] per-cycle transfer to [COMMAND_DEPARTMENT] set to [amount]c by [actor || "Liaison"].")
	return TRUE

/proc/transfer_operational_budget(faction, datum/money_account/target, amount, reason, actor)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!budget || !istype(target) || faction_of_account(target) != faction || is_operational_budget_account(target))
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || budget.money < amount)
		return FALSE
	if(!transfer_between_accounts(budget, target, amount, "[reason] (ordered by [actor || "Liaison"])", "LIAISON"))
		return FALSE
	announce_operational_budget_change(faction, "[faction] operational budget transferred [amount]c to [GLOB.faction_account_labels[account_key(target)] || target.owner_name] ([reason]).")
	return TRUE

/proc/pay_operational_bonus(faction, mob/living/carbon/human/recipient, amount, reason, actor)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!budget || !istype(recipient) || human_wage_faction(recipient) != faction)
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || budget.money < amount)
		return FALSE
	var/datum/money_account/personal = get_or_create_account(recipient)
	if(!personal || personal == budget)
		return FALSE
	if(!transfer_between_accounts(budget, personal, amount, "Bonus - [reason || "Merit"] for [recipient.real_name] (ordered by [actor || "Liaison"])", "LIAISON"))
		return FALSE
	to_chat(recipient, span_green("You received a [amount]c operational bonus: [reason || "Merit"]."))
	announce_operational_budget_change(faction, "[faction] paid a [amount]c bonus to [recipient.real_name] ([reason || "Merit"]). Operational budget: [round(budget.money, 0.01)]c.")
	return TRUE

/proc/operational_budget_prediction(faction)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!budget)
		return "No operational budget."
	var/list/ledger = get_operational_ledger(faction)
	var/gains = round(ledger["gains"], 0.01)
	var/spends = round(ledger["spends"] + ledger["payroll"], 0.01)
	var/reclones = round(ledger["reclones"], 0.01)
	var/review_delta = round((gains - spends) * OPERATIONAL_PROFIT_SHARE - reclones * OPERATIONAL_RECLONE_WEIGHT, 0.01)
	var/baseline_out = round(OPERATIONAL_DEPARTMENT_PAYOUT * (length(GLOB.department_names) - 1), 0.01)
	var/command_transfer = round(GLOB.operational_command_transfers[faction] || 0, 0.01)
	var/payroll_cover = budget_payroll_cover(faction)
	var/net = round(review_delta - baseline_out - command_transfer - payroll_cover, 0.01)

	var/text = "<div class='bank-muted'>Cycle projection (estimate): gains [gains]c, spending [spends]c, recloning [reclones]c, review adjustment [review_delta >= 0 ? "+" : ""][review_delta]c.</div>"
	text += "<div class='bank-muted'>Automatic outflow per cycle: baseline [baseline_out]c + [COMMAND_DEPARTMENT] transfer [command_transfer]c + wages [payroll_cover]c = [round(baseline_out + command_transfer + payroll_cover, 0.01)]c. Net projected change: <span class='[net >= 0 ? "bank-ok" : "bank-warn"]'>[net >= 0 ? "+" : ""][net]c</span> per cycle.</div>"
	text += "<div class='[net < 0 ? "bank-warn" : "bank-ok"]'>[fund_trend_text(budget.money, net, OPERATIONAL_BUDGET_CAP)]</div>"
	return text

/proc/operational_ledger_text(faction)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!budget)
		return "No operational budget."
	var/list/ledger = get_operational_ledger(faction)
	var/text = "<b>[faction] Operational Budget</b><br><br>"
	text += "Balance: [round(budget.money, 0.01)]c | Account #[budget.account_number], PIN [budget.remote_access_pin]<br>"
	text += "Last cycle change: [ledger["last_delta"]]c<br>"
	text += "This cycle: gains [round(ledger["gains"], 0.01)]c, requisitions/other spend [round(ledger["spends"], 0.01)]c, payroll [round(ledger["payroll"], 0.01)]c, recloning [round(ledger["reclones"], 0.01)]c<br>"
	text += "Scheduled [COMMAND_DEPARTMENT] transfer per cycle: [round(GLOB.operational_command_transfers[faction], 0.01)]c<br>"
	text += "Baseline department payout per cycle: [OPERATIONAL_DEPARTMENT_PAYOUT]c per department<br>"
	return text

/proc/create_operational_budget_card(mob/living/carbon/human/H, faction)
	var/datum/money_account/budget = get_operational_budget(faction)
	if(!H || !budget)
		return null
	var/obj/item/card/id/fund/card = new()
	card.bank_faction = faction
	card.faction = faction
	card.bank_label = OPERATIONAL_BUDGET_KEY
	card.recorded_pin = budget.remote_access_pin
	card.associated_account_number = budget.account_number
	var/obj/item/card/id/source_id = H.wear_id
	var/list/id_access = istype(source_id) ? source_id.access : null
	card.access = id_access ? id_access.Copy() : list()
	card.registered_name = "[faction] Treasury"
	card.assignment = "[faction] Liaison Budget"
	card.rank = card.assignment
	card.update_label()
	card.name = "[faction] Operational Budget Card"
	return card
