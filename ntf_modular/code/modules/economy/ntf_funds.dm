// Faction command funds, department funds, and automatic payroll.
// No funds are shared between factions.

/proc/initialize_funds()
	var/list/factions = get_faction_relation_targets(null)
	for(var/faction in factions)
		if(faction in GLOB.noncanon_factions)
			continue

		var/datum/money_account/command_fund = GLOB.command_funds[faction]
		if(!command_fund)
			command_fund = create_account("[faction] [COMMAND_FUND_KEY]", COMMAND_STARTING_FUNDS)
			command_fund.security_level = 1
			GLOB.command_funds[faction] = command_fund
		ntf_register_account_ownership(command_fund, faction, COMMAND_FUND_KEY)

		var/list/departments = GLOB.department_funds[faction]
		if(!departments)
			departments = list()
			GLOB.department_funds[faction] = departments

		for(var/department in GLOB.department_names)
			if(!departments[department])
				departments[department] = create_account("[faction] [department] Fund", DEPARTMENT_STARTING_FUNDS)
				departments[department].security_level = 1
			ntf_register_account_ownership(departments[department], faction, department)


/proc/get_command_fund(faction)
	return GLOB.command_funds[faction]

/proc/get_department_fund(faction, department)
	var/list/departments = GLOB.department_funds[faction]
	if(!departments)
		return null
	return departments[department]

/proc/get_requisitions_fund(faction)
	return get_department_fund(faction, REQUISITIONS_FUND_KEY)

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
	if(amount <= 0 || source.money < amount)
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
	if(amount <= 0)
		return FALSE
	target.money += amount
	log_transaction(target, source_name, purpose, amount, source_terminal)
	return TRUE

/proc/withdraw_from_account(datum/money_account/source, amount, target_name, purpose, source_terminal)
	if(!source || !isnum(amount))
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || source.money < amount)
		return FALSE
	source.money -= amount
	log_transaction(source, target_name, purpose, -amount, source_terminal)
	return TRUE

/proc/get_account_balance(datum/money_account/account)
	if(!account)
		return 0
	return round(account.money, 0.01)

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
			ntf_register_account_ownership(existing, human_wage_faction(H), "Personal - [H.real_name]")
			return existing
	if(H.mind?.initial_account)
		ntf_register_account_ownership(H.mind.initial_account, human_wage_faction(H), "Personal - [H.real_name]")
		return H.mind.initial_account

	var/datum/money_account/created = create_account(H.real_name, 0)
	ntf_register_account_ownership(created, human_wage_faction(H), "Personal - [H.real_name]")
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
	return H.faction || job_faction(H.job)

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

	// Medical
	if(findtext(job_path, "/medical/") || findtext(job_path, "/medic") || findtext(job_path, "/corpsman") || findtext(job_path, "/researcher"))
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

	// Service / command / general ship support / civilians
	if(findtext(job_path, "/civilian") || findtext(job_path, "/survivor") || findtext(job_path, "/colonist") || findtext(job_path, "/staff_officer") || findtext(job_path, "/captain") || findtext(job_path, "/executive") || findtext(job_path, "/fieldcommander") || findtext(job_path, "/synthetic") || findtext(job_path, "/silicon") || findtext(job_path, "/liaison") || findtext(job_path, "/chaplain") || findtext(job_path, "chief_medical") || findtext(job_path, "corporate_liaison"))
		return "Service"

	// Combat engineers and squad line roles fall under service/ops support unless clearly auxiliary.
	if(findtext(job_path, "/engineer") || findtext(job_path, "/squad/") || findtext(job_path, "/marine") || findtext(job_path, "/som/") || findtext(job_path, "/vsd/") || findtext(job_path, "/clf/") || findtext(job_path, "/pmc/") || findtext(job_path, "/icc/"))
		return "Auxiliary"

	return "Service"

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
		source = get_command_fund(faction)
	// No cross-faction/shared fallback. If the faction cannot pay, wage is not paid.
	if(!source || source.money < wage)
		return FALSE

	var/purpose = "Automatic wage - [job_display_name(J)]"
	return transfer_between_accounts(source, payee, wage, purpose, "NTF PAYROLL")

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
		deposit_to_account(account, amount, "ASRS", reason, source_terminal)
		supply_points_sync(faction)
		return amount

	// Negative amount means spend.
	var/spend = abs(amount)
	if(account.money < spend)
		return 0
	withdraw_from_account(account, spend, "ASRS", reason, source_terminal)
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
	log_transaction(account, "ASRS", "Budget set to $[new_amount]", change, "ASRS")
	supply_points_sync(faction)
	return new_amount

/proc/can_afford_requisitions(faction, amount)
	amount = round(amount, 0.01)
	if(amount <= 0)
		return TRUE
	return get_requisitions_budget(faction) >= amount
