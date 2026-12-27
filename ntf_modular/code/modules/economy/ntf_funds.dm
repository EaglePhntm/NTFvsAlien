// Faction department funds and automatic payroll.
// No funds are shared between factions.

/proc/initialize_funds()
	var/list/factions = get_faction_relation_targets(null)
	for(var/faction in factions)
		if(faction in GLOB.noncanon_factions)
			continue

		var/list/datum/money_account/departments = GLOB.department_funds[faction]
		if(!departments)
			departments = list()
			GLOB.department_funds[faction] = departments

		for(var/department in GLOB.department_names)
			var/datum/money_account/fund = departments[department]
			if(!fund)
				var/start = department == COMMAND_DEPARTMENT ? COMMAND_STARTING_FUNDS : DEPARTMENT_STARTING_FUNDS
				fund = create_account("[faction] [department] Fund", start)
				fund.security_level = 1
				departments[department] = fund
			register_faction_account(fund, faction, department)

	initialize_operational_budgets()


/proc/get_department_fund(faction, department)
	if(!department)
		return null
	var/list/datum/money_account/departments = GLOB.department_funds[faction]
	if(!departments)
		return null
	return departments[department]

/proc/get_requisitions_fund(faction)
	return get_department_fund(faction, REQUISITIONS_FUND_KEY)

/// A note typed into a bank window, made safe to show in other people's windows and on paper.
/proc/bank_note(text, fallback)
	return (istext(text) && trim(strip_html(text, 64))) || fallback

/proc/log_transaction(datum/money_account/account, target_name, purpose, amount, source_terminal)
	if(!account)
		return
	var/datum/transaction/T = new()
	T.target_name = target_name
	T.purpose = purpose
	T.amount = amount
	T.date = GLOB.current_date_string
	T.time = worldtime2text()
	T.source_terminal = source_terminal
	account.transaction_log.Add(T)

/proc/transfer_between_accounts(datum/money_account/source, datum/money_account/target, amount, purpose, source_terminal)
	if(!source || !target || source == target || !isnum(amount))
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || source.money < amount || source.suspended || target.suspended)
		return FALSE

	source.money -= amount
	target.money += amount
	log_transaction(source, target.owner_name, purpose, -amount, source_terminal)
	log_transaction(target, source.owner_name, purpose, amount, source_terminal)
	return TRUE

/proc/deposit_to_account(datum/money_account/target, amount, source_name, purpose, source_terminal)
	if(!target || !isnum(amount))
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || target.suspended)
		return FALSE
	target.money += amount
	log_transaction(target, source_name, purpose, amount, source_terminal)
	return TRUE

/proc/withdraw_from_account(datum/money_account/source, amount, target_name, purpose, source_terminal)
	if(!source || !isnum(amount))
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || source.money < amount || source.suspended)
		return FALSE
	source.money -= amount
	log_transaction(source, target_name, purpose, -amount, source_terminal)
	return TRUE

/proc/get_account_balance(datum/money_account/account)
	if(!account)
		return 0
	return round(account.money, 0.01)

/proc/account_key(value)
	if(isnum(value))
		return "[value]"
	var/datum/money_account/account = value
	if(istype(account))
		return "[account.account_number]"
	return "[value]"

/proc/register_faction_account(datum/money_account/account, faction, label)
	if(!account || !faction)
		return FALSE
	var/key = account_key(account)
	GLOB.faction_account_ownership[key] = faction
	GLOB.faction_account_labels[key] = label
	return TRUE

/proc/faction_of_account(value)
	return GLOB.faction_account_ownership[account_key(value)]

/proc/log_account_action(datum/money_account/account, actor, purpose)
	if(!account)
		return FALSE
	log_transaction(account, actor || "Faction Bank", purpose, 0, "BANK CONTROL")
	return TRUE

/proc/rotate_account_pin(datum/money_account/account, actor)
	if(!account)
		return 0
	var/new_pin = rand(1111, 999999)
	if(new_pin == account.remote_access_pin)
		new_pin = rand(1111, 999999)
	account.remote_access_pin = new_pin
	log_account_action(account, actor, "Credentials rotated")
	return new_pin

/proc/set_account_suspended(datum/money_account/account, suspended, actor)
	if(!account || account.suspended == suspended)
		return FALSE
	account.suspended = suspended
	log_account_action(account, actor, suspended ? "Account secured (suspended)" : "Account reactivated")
	return TRUE

/proc/fine_faction_account(datum/money_account/account, amount, reason, actor)
	if(!account || is_operational_budget_account(account))
		return FALSE
	var/faction = faction_of_account(account)
	var/datum/money_account/treasury = get_department_fund(faction, COMMAND_DEPARTMENT)
	if(!treasury || treasury == account)
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || account.money < amount)
		return FALSE
	var/purpose = "Fine - [reason || "Infraction"][actor ? " (ordered by [actor])" : ""]"
	amount = round(amount, 0.01)
	account.money -= amount
	treasury.money += amount
	log_transaction(account, treasury.owner_name, purpose, -amount, "BANK CONTROL")
	log_transaction(treasury, account.owner_name, purpose, amount, "BANK CONTROL")
	return TRUE

/proc/is_bank_command_job(datum/job/J)
	if(!J || !(J.job_flags & JOB_FLAG_ISCOMMAND))
		return FALSE
	// Synthetics inherit command flags on some maps but are not bank command staff.
	if(findtext("[J.type]", "/silicon/"))
		return FALSE
	if(findtext("[J.type]", "/survivor/"))
		return FALSE
	return TRUE

/proc/is_faction_command_user(mob/user)
	var/mob/living/carbon/human/H = user
	return istype(H) && is_bank_command_job(H.job)

/proc/active_gamemode_jobs()
	if(SSjob?.active_occupations?.len)
		return SSjob.active_occupations.Copy()
	if(SSjob?.joinable_occupations?.len)
		return SSjob.joinable_occupations.Copy()
	return SSjob?.occupations?.Copy() || list()

/proc/job_in_active_gamemode(datum/job/J)
	if(!J)
		return FALSE
	for(var/datum/job/active in active_gamemode_jobs())
		if(active.type == J.type)
			return TRUE
	return FALSE

/proc/department_head_department(datum/job/J)
	if(!J)
		return null
	var/static/list/roles
	if(!roles)
		roles = list()
		set_department_head_role(roles, "/datum/job/terragov/medical/professor", "Medical")
		set_department_head_role(roles, "/datum/job/som/medical/professor", "Medical")
		set_department_head_role(roles, "/datum/job/terragov/medical/researcher", "Research")
		set_department_head_role(roles, "/datum/job/terragov/requisitions/officer", "Requisitions")
		set_department_head_role(roles, "/datum/job/som/requisitions/officer", "Requisitions")
		set_department_head_role(roles, "/datum/job/terragov/command/staffofficer", COMMAND_DEPARTMENT)
		set_department_head_role(roles, "/datum/job/som/command/staffofficer", COMMAND_DEPARTMENT)
		set_department_head_role(roles, "/datum/job/icc/department_head", COMMAND_DEPARTMENT)
		set_department_head_role(roles, "/datum/job/icc/security/marshal", "Security")
		set_department_head_role(roles, "/datum/job/cult/messiah", COMMAND_DEPARTMENT)
		set_department_head_role(roles, "/datum/job/cult/mo", "Medical")
		set_department_head_role(roles, "/datum/job/som/command/chiefmp", "Security")
		set_department_head_role(roles, "/datum/job/terragov/engineering/chief", "Requisitions")
		set_department_head_role(roles, "/datum/job/som/engineering/chief", "Requisitions")
	return roles[J.type]

/proc/set_department_head_role(list/roles, path_text, department)
	var/job_type = text2path(path_text)
	if(ispath(job_type, /datum/job))
		roles[job_type] = department

/proc/id_has_department_access(obj/item/card/id/id_card, department)
	if(!istype(id_card))
		return FALSE
	var/list/access_list = GLOB.department_access[department]
	if(!access_list)
		return FALSE
	for(var/access_flag in access_list)
		if(access_flag in id_card.access)
			return TRUE
	return FALSE

/proc/id_has_command_access(obj/item/card/id/id_card)
	if(!istype(id_card))
		return FALSE
	for(var/access_flag in GLOB.command_access)
		if(access_flag in id_card.access)
			return TRUE
	return FALSE

// Roles without the bank-account job flag still need to be paid.
/proc/get_or_create_account(mob/living/carbon/human/H)
	if(H.wear_id && H.wear_id.associated_account_number)
		var/datum/money_account/existing = get_account(H.wear_id.associated_account_number)
		if(existing)
			register_faction_account(existing, human_wage_faction(H), "Personal - [H.real_name]")
			return existing
	if(H.mind?.initial_account)
		register_faction_account(H.mind.initial_account, human_wage_faction(H), "Personal - [H.real_name]")
		return H.mind.initial_account

	var/datum/money_account/created = create_account(H.real_name, 0)
	register_faction_account(created, human_wage_faction(H), "Personal - [H.real_name]")
	if(H.wear_id)
		H.wear_id.associated_account_number = created.account_number
	if(H.mind)
		H.mind.initial_account = created
	return created

/proc/default_wage_for_job(datum/job/J)
	if(!J)
		return DEFAULT_WAGE
	// Explicit per-job wages are assigned in job_wages.dm.
	return DEFAULT_WAGE

/proc/get_job_wage(datum/job/J)
	if(!J)
		return 0
	var/override = GLOB.job_wages[J.type]
	if(!isnull(override))
		return max(0, round(override, 0.01))
	return default_wage_for_job(J)

/proc/job_faction(datum/job/J)
	return J?.faction || FACTION_NEUTRAL

/proc/human_wage_faction(mob/living/carbon/human/H)
	if(!H)
		return null
	return H.get_true_faction() || job_faction(H.job)

/proc/job_display_name(datum/job/J)
	if(!J)
		return "Unknown role"
	var/name = J.title || J.comm_title
	if(!name)
		var/path = "[J.type]"
		var/slash = findlasttext(path, "/")
		name = slash ? copytext(path, slash + 1) : path
	return remap_wage_faction_text(name)

// Display-only text remapping. Never use this for faction filtering or payouts.
/proc/remap_wage_faction_text(value)
	if(!value || !length(GLOB.wage_faction_text_overrides))
		return value
	for(var/text_token in GLOB.wage_faction_text_overrides)
		value = replacetext(value, text_token, GLOB.wage_faction_text_overrides[text_token])
	return value

/proc/wages_enabled_for_faction(faction)
	var/override = GLOB.faction_wages_enabled[faction]
	if(!isnull(override))
		return override
	return GLOB.wages_enabled

/proc/set_wages_enabled_for_faction(faction, enabled)
	if(!faction)
		return FALSE
	GLOB.faction_wages_enabled[faction] = enabled
	return TRUE

/proc/department_for_job(datum/job/J)
	if(!J)
		return "Service"

	var/job_path = "[J.type]"

	// Roles filed under /command/ that work for another department.
	if(findtext(job_path, "/pilot") || findtext(job_path, "/transport") || findtext(job_path, "/mech") || findtext(job_path, "/assault_crew") || findtext(job_path, "/vehicle"))
		return "Auxiliary"
	if(findtext(job_path, "/military_police") || findtext(job_path, "/chiefmp") || findtext(job_path, "/warden") || findtext(job_path, "/mp"))
		return "Security"
	if(findtext(job_path, "/researcher"))
		return "Research"

	// Command leadership and liaisons.
	if(findtext(job_path, "/command/") || findtext(job_path, "/captain") || findtext(job_path, "/commander") || findtext(job_path, "/admiral") || findtext(job_path, "/executive") || findtext(job_path, "/fieldcommander") || findtext(job_path, "/staff_officer") || findtext(job_path, "/staffofficer") || findtext(job_path, "/liaison") || findtext(job_path, "corporate_liaison"))
		return COMMAND_DEPARTMENT

	// Medical
	if(findtext(job_path, "/medical/") || findtext(job_path, "/medic") || findtext(job_path, "/corpsman") || findtext(job_path, "/researcher") || findtext(job_path, "chief_medical"))
		return "Medical"

	// Research (kept separate; medical jobs above already caught medics/corpsmen)
	if(findtext(job_path, "/research") || findtext(job_path, "/scientist"))
		return "Research"

	// Requisitions/logistics buyers
	if(findtext(job_path, "/requisitions") || findtext(job_path, "/cargo") || findtext(job_path, "/req_") || findtext(job_path, "chief_ship_engineer"))
		return "Requisitions"

	// Security / MPs
	if(findtext(job_path, "/military_police") || findtext(job_path, "/security") || findtext(job_path, "/warden") || findtext(job_path, "/mp"))
		return "Security"

	// Auxiliary: pilots, vehicle crew, mechs, transport, misc support combat roles
	if(findtext(job_path, "/pilot") || findtext(job_path, "/transport") || findtext(job_path, "/mech") || findtext(job_path, "/assault_crew") || findtext(job_path, "/vehicle") || findtext(job_path, "/squad/smartgunner") || findtext(job_path, "/squad/specialist"))
		return "Auxiliary"

	// Service / general ship support / civilians / synthetics
	if(findtext(job_path, "/civilian") || findtext(job_path, "/survivor") || findtext(job_path, "/colonist") || findtext(job_path, "/synthetic") || findtext(job_path, "/silicon") || findtext(job_path, "/chaplain"))
		return "Service"

	// Combat engineers and squad line roles fall under auxiliary/line support unless clearly command/service/medical.
	if(findtext(job_path, "/engineer") || findtext(job_path, "/squad/") || findtext(job_path, "/marine") || findtext(job_path, "/som/") || findtext(job_path, "/vsd/") || findtext(job_path, "/cult/") || findtext(job_path, "/pmc/") || findtext(job_path, "/icc/"))
		return "Auxiliary"

	return "Service"

/proc/faction_staffed_wage_cycle_total(faction)
	var/total = 0
	for(var/mob/living/carbon/human/H as anything in GLOB.alive_human_list)
		if(H.stat == DEAD)
			continue
		if(human_wage_faction(H) != faction)
			continue
		if(!job_in_active_gamemode(H.job))
			continue
		total += get_job_wage(H.job)
	return round(total, 0.01)

/proc/faction_staffed_wage_department_totals(faction)
	var/list/totals = list()
	for(var/mob/living/carbon/human/H as anything in GLOB.alive_human_list)
		if(H.stat == DEAD)
			continue
		if(human_wage_faction(H) != faction)
			continue
		if(!job_in_active_gamemode(H.job))
			continue
		var/department = department_for_job(H.job)
		totals[department] = (totals[department] || 0) + get_job_wage(H.job)
	return totals

/proc/fund_runway_text(balance, burn_per_cycle)
	balance = round(balance, 0.01)
	burn_per_cycle = round(burn_per_cycle, 0.01)
	if(burn_per_cycle <= 0)
		return "No drain."
	var/cycles = balance / burn_per_cycle
	var/minutes = cycles * (economy_cycle_length() / (1 MINUTES))
	if(minutes < 60)
		return "At this rate, funds run out in about [round(minutes)] minute\s (~[round(cycles, 0.1)] cycles)."
	var/hours = minutes / 60
	if(hours < 48)
		return "At this rate, funds run out in about [round(hours, 0.1)] hour\s (~[round(cycles, 0.1)] cycles)."
	return "At this rate, funds run out in about [round(hours / 24, 0.1)] day\s (~[round(cycles, 0.1)] cycles)."

/proc/fund_trend_text(balance, net_per_cycle, cap = null)
	net_per_cycle = round(net_per_cycle, 0.01)
	if(net_per_cycle == 0)
		return "Net change is flat at the current rate."
	if(net_per_cycle < 0)
		return fund_runway_text(balance, -net_per_cycle)
	if(!isnull(cap) && balance >= cap)
		return "Already at cap ([round(cap, 0.01)]c)."
	if(!isnull(cap) && cap > balance)
		var/cycles = (cap - balance) / net_per_cycle
		var/hours = cycles * (economy_cycle_length() / (1 HOURS))
		return "At this rate, balance rises by [net_per_cycle]c per cycle and reaches cap in about [round(hours, 0.1)] hour\s."
	return "At this rate, balance rises by [net_per_cycle]c per cycle."

/proc/pay_wage(mob/living/carbon/human/H)
	var/datum/job/J = H.job
	var/wage = get_job_wage(J)
	if(wage <= 0)
		return FALSE

	var/datum/money_account/payee = get_or_create_account(H)
	if(!payee)
		return FALSE

	var/faction = human_wage_faction(H)
	if(!faction || (faction in GLOB.noncanon_factions))
		return FALSE

	var/department = department_for_job(J)
	var/datum/money_account/source = get_department_fund(faction, department)
	if(!source || source.money < wage)
		source = get_department_fund(faction, COMMAND_DEPARTMENT)
	// No cross-faction/shared fallback. If the faction cannot pay, wage is not paid.
	if(!source || source.money < wage)
		return FALSE

	var/purpose = "Automatic wage - [job_display_name(J)]"
	if(!transfer_between_accounts(source, payee, wage, purpose, "NTF PAYROLL"))
		return FALSE
	record_faction_payroll(faction, wage)

	return TRUE

// Requisitions money bridge. ASRS uses this instead of supply points.
/proc/get_requisitions_budget(faction)
	return get_account_balance(get_requisitions_fund(faction))

/proc/add_requisitions_budget(faction, amount, reason = "Requisitions income", source_terminal = "ASRS")
	if(!faction || amount == 0)
		return 0
	var/datum/money_account/account = get_requisitions_fund(faction)
	if(!account)
		return 0
	amount = round(amount, 0.01)
	if(amount > 0)
		if(!deposit_to_account(account, amount, "ASRS", reason, source_terminal))
			return 0
		record_faction_gain(faction, amount, reason)
		supply_points_sync(faction)
		return amount

	// Negative amount means spend (including recloning costs).
	var/spend = abs(amount)
	if(account.money < spend)
		return 0
	if(!withdraw_from_account(account, spend, "ASRS", reason, source_terminal))
		return 0
	record_faction_spend(faction, spend, reason)
	supply_points_sync(faction)
	return -spend

/proc/set_requisitions_budget(faction, amount)
	if(!faction)
		return 0
	initialize_funds()
	var/datum/money_account/account = get_requisitions_fund(faction)
	if(!account)
		return 0
	var/new_amount = max(0, round(amount, 0.01))
	var/change = new_amount - account.money
	account.money = new_amount
	log_transaction(account, "ASRS", "Budget set to [new_amount]c", change, "ASRS")
	supply_points_sync(faction)
	return new_amount

/proc/can_afford_requisitions(faction, amount)
	amount = round(amount, 0.01)
	if(amount <= 0)
		return TRUE
	return get_requisitions_budget(faction) >= amount
