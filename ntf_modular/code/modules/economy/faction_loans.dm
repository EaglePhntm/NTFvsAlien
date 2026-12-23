// Inter-faction loans negotiated through the communications console.
// Principal and interest are settled from the borrower's Command department fund to the lender's
// Command department fund once per in-game day. Operational budgets are never touched by loan repayments.

#define LOAN_STATUS_PENDING "pending"
#define LOAN_STATUS_ACTIVE "active"
#define LOAN_STATUS_DECLINED "declined"
#define LOAN_STATUS_REPAID "repaid"

/datum/faction_loan
	var/id
	var/borrower
	var/lender
	var/principal = 0
	var/balance = 0
	var/principal_percent = LOAN_PRINCIPAL_PERCENT
	var/interest_percent = LOAN_INTEREST_PERCENT
	var/status = LOAN_STATUS_PENDING
	var/requested_by = "Unknown"
	var/decided_by = ""
	var/day_created = 0
	var/days_elapsed = 0

/datum/faction_loan/New(borrower_faction, lender_faction, amount, requester)
	id = "[GLOB.next_loan_id++]"
	borrower = borrower_faction
	lender = lender_faction
	principal = max(0, round(amount, 0.01))
	balance = principal
	requested_by = requester || "Unknown"
	day_created = length(GLOB.faction_loans) + 1

/// GLOB.faction_loans is keyed by id, so looping over it directly gives ids, not loans.
/proc/all_faction_loans()
	. = list()
	for(var/id in GLOB.faction_loans)
		. += GLOB.faction_loans[id]

/proc/get_faction_loan(id)
	return GLOB.faction_loans["[id]"]

/proc/faction_loan_terms()
	return list(
		"principal_percent" = LOAN_PRINCIPAL_PERCENT * 100,
		"interest_percent" = LOAN_INTEREST_PERCENT * 100,
	)

/proc/is_loan_eligible_faction(faction)
	if(!faction)
		return FALSE
	if(faction in GLOB.noncanon_factions)
		return FALSE
	if(faction == FACTION_NEUTRAL || faction == FACTION_FREELANCERS)
		return FALSE
	if(faction in GLOB.xenomorph_hive_factions)
		return FALSE
	if(findtext(faction, "Hive"))
		return FALSE
	if(!get_department_fund(faction, COMMAND_DEPARTMENT))
		return FALSE
	return TRUE

/proc/loanable_factions(faction)
	var/list/factions = list()
	if(!is_loan_eligible_faction(faction))
		return factions
	for(var/other_faction in get_faction_relation_targets(faction))
		if(!is_loan_eligible_faction(other_faction))
			continue
		factions += other_faction
	return factions

/proc/faction_has_active_loans(faction)
	for(var/datum/faction_loan/loan AS in all_faction_loans())
		if(loan.status == LOAN_STATUS_ACTIVE && (loan.borrower == faction || loan.lender == faction))
			return TRUE
	return FALSE

/proc/request_faction_loan(borrower, lender, amount, requester)
	if(!is_loan_eligible_faction(borrower) || !is_loan_eligible_faction(lender) || borrower == lender)
		return null
	if(!(lender in loanable_factions(borrower)))
		return null
	amount = round(amount, 0.01)
	if(amount < 100 || amount > 100000)
		return null
	if(faction_has_active_loans(borrower) || faction_has_active_loans(lender))
		return null

	initialize_funds()
	// Both sides must have functional Command department funds; borrowers must also have room in their budget.
	var/datum/money_account/borrower_fund = get_department_fund(borrower, COMMAND_DEPARTMENT)
	var/datum/money_account/lender_fund = get_department_fund(lender, COMMAND_DEPARTMENT)
	if(!borrower_fund || !lender_fund || borrower_fund.suspended || lender_fund.suspended)
		return null
	if(lender_fund.money < amount)
		return null

	var/datum/faction_loan/loan = new /datum/faction_loan(borrower, lender, amount, requester)
	GLOB.faction_loans[loan.id] = loan
	// Reserve the lender's funds immediately so multiple pending requests cannot overdraw it.
	lender_fund.money -= amount
	log_transaction(lender_fund, "[borrower] [COMMAND_DEPARTMENT] Fund", "Loan [loan.id] reserved for [borrower]", -amount, "COMMS")
	faction_announce("[borrower] has requested a [amount]c loan from [lender]. Awaiting approval on the communications console.", "Loan Request", "Incoming loan request.", should_play_sound = TRUE, to_faction = lender)
	faction_announce("[borrower] requested a [amount]c loan from [lender].", "Loan Request", "Loan request transmitted.", should_play_sound = TRUE, to_faction = borrower)
	return loan

/proc/accept_faction_loan(datum/faction_loan/loan, faction, actor)
	if(!istype(loan) || loan.status != LOAN_STATUS_PENDING || loan.lender != faction)
		return FALSE
	if(!is_loan_eligible_faction(loan.borrower) || !is_loan_eligible_faction(loan.lender))
		return FALSE
	if(faction_has_active_loans(loan.borrower) || faction_has_active_loans(loan.lender))
		return FALSE

	initialize_funds()
	var/datum/money_account/borrower_fund = get_department_fund(loan.borrower, COMMAND_DEPARTMENT)
	var/datum/money_account/lender_fund = get_department_fund(loan.lender, COMMAND_DEPARTMENT)
	if(!borrower_fund || !lender_fund)
		return FALSE
	// The lender's money was already set aside when the loan was requested.
	if(!deposit_to_account(borrower_fund, loan.principal, lender_fund.owner_name, "Loan #[loan.id] disbursement from [loan.lender]", "COMMS"))
		return FALSE

	loan.status = LOAN_STATUS_ACTIVE
	loan.decided_by = actor || "Command"
	// The lender's funds were held at request time; record the disbursement to the borrower.
	log_transaction(lender_fund, "[loan.borrower] [COMMAND_DEPARTMENT] Fund", "Loan #[loan.id] disbursed to [loan.borrower]", 0, "COMMS")
	announce_loan_status(loan, "[loan.lender] accepted [loan.borrower]'s [loan.principal]c loan (ID #[loan.id]). Daily payment: [round(loan.principal * loan.principal_percent, 0.01)]c principal + interest.")
	return TRUE

/proc/deny_faction_loan(datum/faction_loan/loan, faction, actor)
	if(!istype(loan) || loan.status != LOAN_STATUS_PENDING || loan.lender != faction)
		return FALSE

	loan.status = LOAN_STATUS_DECLINED
	loan.decided_by = actor || "Command"
	var/datum/money_account/lender_fund = get_department_fund(loan.lender, COMMAND_DEPARTMENT)
	if(lender_fund)
		lender_fund.money += loan.balance
		log_transaction(lender_fund, "[loan.borrower] [COMMAND_DEPARTMENT] Fund", "Loan #[loan.id] declined; reserved funds returned", loan.balance, "COMMS")
	announce_loan_status(loan, "[loan.lender] denied [loan.borrower]'s [loan.principal]c loan (ID #[loan.id]).")
	return TRUE

/// Sends money from one faction's Command fund to another's, with nothing owed back.
/proc/send_faction_funds(sender, receiver, amount, actor)
	if(!isnum(amount) || !is_loan_eligible_faction(sender) || !(receiver in loanable_factions(sender)))
		return FALSE
	amount = round(amount, 0.01)
	if(amount <= 0 || !transfer_between_accounts(get_department_fund(sender, COMMAND_DEPARTMENT), get_department_fund(receiver, COMMAND_DEPARTMENT), amount, "Funds sent from [sender] to [receiver] by [actor || "Command"]", "COMMS"))
		return FALSE
	for(var/faction in list(sender, receiver))
		faction_announce("[sender] sent [amount]c to [receiver].", "Faction Transfer", "Funds transferred.", should_play_sound = TRUE, to_faction = faction)
	log_game("[actor || "Command"] sent [amount]c from [sender] to [receiver].")
	return TRUE

/proc/announce_loan_status(datum/faction_loan/loan, message)
	if(!loan || !message)
		return
	for(var/faction in list(loan.borrower, loan.lender))
		if(faction)
			faction_announce(message, "Faction Loan", "Loan status update.", should_play_sound = TRUE, to_faction = faction)
	log_game("Loan #[loan.id] ([loan.borrower] -> [loan.lender]): [message]")

/proc/process_daily_faction_loans()
	for(var/datum/faction_loan/loan AS in all_faction_loans())
		if(loan.status != LOAN_STATUS_ACTIVE)
			continue
		var/datum/money_account/borrower_fund = get_department_fund(loan.borrower, COMMAND_DEPARTMENT)
		var/datum/money_account/lender_fund = get_department_fund(loan.lender, COMMAND_DEPARTMENT)
		if(!borrower_fund || !lender_fund)
			continue

		var/principal_due = min(loan.balance, max(1, round(loan.principal * loan.principal_percent, 0.01)))
		var/interest_due = round(loan.balance * loan.interest_percent, 0.01)
		var/total_due = principal_due + interest_due
		if(borrower_fund.money < total_due)
			// If funds are short, pay what is available, prioritizing interest then principal.
			interest_due = min(interest_due, borrower_fund.money)
			principal_due = min(principal_due, max(0, borrower_fund.money - interest_due))
			total_due = principal_due + interest_due

		if(total_due <= 0)
			continue
		if(!transfer_between_accounts(borrower_fund, lender_fund, total_due, "Loan #[loan.id] daily payment ([principal_due]c principal, [interest_due]c interest)", "COMMS DAILY LOAN"))
			continue

		loan.balance = max(0, round(loan.balance - principal_due, 0.01))
		loan.days_elapsed++
		if(loan.balance <= 0)
			loan.status = LOAN_STATUS_REPAID
			announce_loan_status(loan, "[loan.borrower] has fully repaid loan #[loan.id] from [loan.lender].")
		else
			announce_loan_status(loan, "[loan.borrower] paid [total_due]c toward loan #[loan.id] ([principal_due] principal, [interest_due] interest); [loan.balance]c remaining.")

/proc/loan_ui_entries(faction)
	var/list/entries = list()
	for(var/datum/faction_loan/loan AS in all_faction_loans())
		if(loan.borrower != faction && loan.lender != faction)
			continue
		var/role = (loan.borrower == faction) ? "Borrower" : "Lender"
		var/other = (loan.borrower == faction) ? loan.lender : loan.borrower
		entries += list(list(
			"id" = loan.id,
			"role" = role,
			"other" = GLOB.faction_to_acronym[other] || other,
			"principal" = loan.principal,
			"balance" = loan.balance,
			"status" = loan.status,
			"requester" = loan.requested_by,
			"decided_by" = loan.decided_by,
			"days_elapsed" = loan.days_elapsed,
			"daily_principal" = round(max(1, loan.principal * loan.principal_percent), 0.01),
			"interest_rate" = round(loan.interest_percent * 100, 0.01),
			"can_accept" = (loan.status == LOAN_STATUS_PENDING && loan.lender == faction),
		))
	return entries

#undef LOAN_STATUS_PENDING
#undef LOAN_STATUS_ACTIVE
#undef LOAN_STATUS_DECLINED
#undef LOAN_STATUS_REPAID
