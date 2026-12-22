// Faction fund bank cards and account-management helpers.
// The card is an ID subtype so EFTPOS/ATM card readers accept it without core rewrites.

/obj/item/card/id/fund
	name = "faction fund bank card"
	desc = "A bank card linked to a faction fund. Examine it to read the recorded credentials for EFTPOS or ATM use."
	icon_state = "centcom"
	worn_icon_state = "card_id"
	id_flags = NONE
	var/bank_faction = null
	var/bank_label = "Fund"
	var/recorded_pin = 0

/obj/item/card/id/fund/examine(mob/user)
	. = ..()
	. += span_info("Linked account: #[associated_account_number] ([bank_label]).")
	. += span_info("Recorded PIN: [recorded_pin].")

/obj/item/card/id/fund/attack_self(mob/user)
	to_chat(user, "[icon2html(src, user)] [name]: account #[associated_account_number], recorded PIN [recorded_pin].")

/proc/create_fund_card(faction, department, label, datum/money_account/account)
	if(!faction || !account || !department)
		return null
	var/obj/item/card/id/fund/card = new()
	card.bank_faction = faction
	card.faction = faction
	card.bank_label = label
	card.recorded_pin = account.remote_access_pin
	card.associated_account_number = account.account_number
	if(department == COMMAND_FUND_KEY)
		card.access = GLOB.command_access.Copy()
	else
		var/list/access_list = GLOB.department_access[department]
		card.access = access_list ? access_list.Copy() : list()
	card.registered_name = "[faction] Treasury"
	card.assignment = "[label] Fund"
	card.rank = card.assignment
	card.update_label()
	card.name = "[faction] [label] Bank Card"
	return card

/proc/give_bank_item(mob/living/carbon/human/H, obj/item/item)
	if(!H || !item || QDELETED(item))
		return FALSE
	if(H.equip_to_slot_if_possible(item, SLOT_IN_BACKPACK, TRUE, FALSE, FALSE, FALSE))
		return TRUE
	if(H.put_in_hands(item))
		return TRUE
	item.forceMove(H.drop_location())
	return TRUE

/proc/faction_fund_credentials_text(faction)
	initialize_funds()
	var/list/lines = list()
	var/datum/money_account/command_fund = get_command_fund(faction)
	if(command_fund)
		lines += "<b>[COMMAND_FUND_KEY]</b>: account #[command_fund.account_number], PIN [command_fund.remote_access_pin]"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			lines += "<b>[department]</b>: account #[fund.account_number], PIN [fund.remote_access_pin]"
	return lines.Join("<br>")

/proc/collect_faction_accounts(faction)
	var/list/accounts = list()
	var/datum/money_account/command_fund = get_command_fund(faction)
	if(command_fund)
		accounts[account_key(command_fund)] = list(command_fund, COMMAND_FUND_KEY)

	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			accounts[account_key(fund)] = list(fund, department)

	for(var/key in GLOB.faction_account_ownership)
		if(GLOB.faction_account_ownership[key] != faction || (key in accounts))
			continue
		var/datum/money_account/account = get_account(text2num(key))
		if(account && !is_operational_budget_account(account))
			accounts[key] = list(account, GLOB.faction_account_labels[key] || "Account")

	return accounts

/proc/reissue_fund_card(mob/living/carbon/human/H, faction, department, datum/money_account/account)
	if(!H || !faction || !account)
		return null
	rotate_account_pin(account, H)
	var/obj/item/card/id/fund/card = create_fund_card(faction, department, department, account)
	if(card)
		give_bank_item(H, card)
		to_chat(H, span_info("A new [department] bank card was issued. Its recorded PIN has been updated."))
	return card

/proc/grant_faction_bank_access(mob/living/L, mob/M, datum/job/J)
	if(!ishuman(L) || !J)
		return
	var/mob/living/carbon/human/H = L
	initialize_funds()

	var/faction = H.faction || J.faction
	if(!faction || (faction in GLOB.noncanon_factions))
		return

	var/datum/mind/mind = M?.mind || H.mind
	var/datum/money_account/personal = mind?.initial_account
	if(!personal && H.wear_id?.associated_account_number)
		personal = get_account(H.wear_id.associated_account_number)
	if(personal)
		register_faction_account(personal, faction, "Personal - [H.real_name]")

	var/list/memory = list()
	var/department = department_head_department(J)
	if(department)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			var/obj/item/card/id/fund/card = create_fund_card(faction, department, department, fund)
			if(card)
				give_bank_item(H, card)
			memory += "<b>[department] fund bank card</b>: account #[fund.account_number], PIN [fund.remote_access_pin]"
			memory += "The PIN recorded on the card is the one to use with EFTPOS and ATMs."

	if(is_bank_command_job(J))
		var/datum/money_account/command_fund = get_command_fund(faction)
		if(command_fund)
			var/obj/item/card/id/fund/card = create_fund_card(faction, COMMAND_FUND_KEY, COMMAND_FUND_KEY, command_fund)
			if(card)
				give_bank_item(H, card)

		var/credentials = faction_fund_credentials_text(faction)
		memory += "<b>[faction] faction fund credentials (in addition to your own card):</b><br>[credentials]"

		var/obj/item/paper/sheet = new()
		sheet.name = "[faction] Bank Credentials"
		sheet.info = "<b>Faction Fund Credentials</b><br>[credentials]<br><br>Command use only. Keep this with your command equipment."
		sheet.update_icon()
		give_bank_item(H, sheet)

	if(is_liaison_job(J))
		var/datum/money_account/budget = get_operational_budget(faction)
		if(budget)
			var/obj/item/card/id/fund/budget_card = create_operational_budget_card(H, faction)
			if(budget_card)
				give_bank_item(H, budget_card)
			memory += "<b>[faction] [OPERATIONAL_BUDGET_KEY]</b>: account #[budget.account_number], PIN [budget.remote_access_pin]"
			memory += "Use the liaison office terminal to manage the operational budget, wage-cycle transfers, and bonuses."

	if(length(memory) && mind)
		mind.store_memory(memory.Join("<br>"))
