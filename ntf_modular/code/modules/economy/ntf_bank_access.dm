// Faction fund bank cards and account-management helpers.
// The card is an ID subtype so EFTPOS/ATM card readers accept it without core rewrites.

/obj/item/card/id/fund
	name = "faction fund bank card"
	desc = "A bank card linked to a faction fund. Examine it to read the credentials recorded at issue."
	icon_state = "gold"
	worn_icon_state = "gold_id"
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

/obj/item/card/id/fund/read()
	set name = "Read Bank Card"
	set category = "IC.Object"
	set src in usr
	to_chat(usr, "[icon2html(src, usr)] [name]: [bank_label] account #[associated_account_number], recorded PIN [recorded_pin].")

/proc/ntf_account_key(value)
	if(isnum(value))
		return "[value]"
	var/datum/money_account/account = value
	if(istype(account))
		return "[account.account_number]"
	return "[value]"

/proc/ntf_register_account_ownership(datum/money_account/account, faction, label)
	if(!account || !faction)
		return FALSE
	var/key = ntf_account_key(account)
	GLOB.ntf_account_ownership[key] = faction
	GLOB.ntf_account_labels[key] = label
	return TRUE

/proc/ntf_account_faction(value)
	return GLOB.ntf_account_ownership[ntf_account_key(value)]

/proc/ntf_log_account_action(datum/money_account/account, actor, purpose)
	if(!account)
		return FALSE
	log_transaction(account, actor || "NTF Bank Control", purpose, 0, "NTF BANK CONTROL")
	return TRUE

/proc/ntf_rotate_account_pin(datum/money_account/account, actor)
	if(!account)
		return 0
	var/new_pin = rand(1111, 999999)
	if(new_pin == account.remote_access_pin)
		new_pin = rand(1111, 999999)
	account.remote_access_pin = new_pin
	ntf_log_account_action(account, actor, "Credentials rotated")
	return new_pin

/proc/ntf_set_account_suspended(datum/money_account/account, suspended, actor)
	if(!account || account.suspended == suspended)
		return FALSE
	account.suspended = suspended
	ntf_log_account_action(account, actor, suspended ? "Account secured (suspended)" : "Account reactivated")
	return TRUE

/proc/ntf_fine_account(datum/money_account/account, amount, reason, actor)
	if(!account)
		return FALSE
	var/faction = ntf_account_faction(account)
	var/datum/money_account/treasury = get_command_fund(faction)
	if(!treasury || treasury == account)
		return FALSE
	amount = round(text2num(amount), 0.01)
	if(amount <= 0 || account.money < amount)
		return FALSE
	var/purpose = "Fine - [reason || "Infraction"][actor ? " (ordered by [actor])" : ""]"
	return transfer_between_accounts(account, treasury, amount, purpose, "NTF BANK CONTROL")

/proc/ntf_department_head_department(datum/job/J)
	if(!J)
		return null
	return GLOB.ntf_department_head_roles[J.type]

/proc/ntf_is_bank_command_job(datum/job/J)
	if(!J || !(J.job_flags & JOB_FLAG_ISCOMMAND))
		return FALSE
	// Synthetics inherit command flags on some maps but are not bank command staff.
	if(findtext("[J.type]", "/silicon/"))
		return FALSE
	return TRUE

/proc/ntf_user_is_faction_command(mob/user)
	var/mob/living/carbon/human/H = user
	return istype(H) && ntf_is_bank_command_job(H.job)

/proc/ntf_create_fund_card(faction, department, label, datum/money_account/account)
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

/proc/ntf_give_bank_item(mob/living/carbon/human/H, obj/item/item)
	if(!H || !item || QDELETED(item))
		return FALSE
	if(H.equip_to_slot_if_possible(item, SLOT_IN_BACKPACK, TRUE, FALSE, FALSE, FALSE))
		return TRUE
	if(H.put_in_hands(item))
		return TRUE
	item.forceMove(H.drop_location())
	return TRUE

/proc/ntf_faction_fund_credentials_text(faction)
	initialize_funds()
	var/list/lines = list()
	var/datum/money_account/command_fund = get_command_fund(faction)
	if(command_fund)
		lines += "<b>[COMMAND_FUND_KEY]</b>: #[command_fund.account_number] / PIN [command_fund.remote_access_pin]"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			lines += "<b>[department]</b>: #[fund.account_number] / PIN [fund.remote_access_pin]"
	return lines.Join("<br>")

/proc/ntf_collect_faction_accounts(faction)
	var/list/accounts = list()
	var/datum/money_account/command_fund = get_command_fund(faction)
	if(command_fund)
		accounts[ntf_account_key(command_fund)] = list(command_fund, COMMAND_FUND_KEY)

	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			accounts[ntf_account_key(fund)] = list(fund, department)

	for(var/key in GLOB.ntf_account_ownership)
		if(GLOB.ntf_account_ownership[key] != faction || (key in accounts))
			continue
		var/datum/money_account/account = get_account(text2num(key))
		if(account)
			accounts[key] = list(account, GLOB.ntf_account_labels[key] || "Account")

	return accounts

/proc/ntf_reissue_fund_card(mob/living/carbon/human/H, faction, department, datum/money_account/account)
	if(!H || !faction || !account)
		return null
	ntf_rotate_account_pin(account, H)
	var/obj/item/card/id/fund/card = ntf_create_fund_card(faction, department, department, account)
	if(card)
		ntf_give_bank_item(H, card)
		to_chat(H, span_info("A new [department] bank card was issued. Its recorded PIN has been updated."))
	return card

/proc/ntf_grant_faction_bank_access(mob/living/L, mob/M, datum/job/J)
	if(!ishuman(L) || !J)
		return
	var/mob/living/carbon/human/H = L
	initialize_funds()

	var/faction = H.faction || J.faction
	if(!faction || (faction in GLOB.noncanon_factions))
		return

	var/mind = M?.mind || H.mind
	var/datum/money_account/personal = H.mind?.initial_account
	if(!personal && H.wear_id?.associated_account_number)
		personal = get_account(H.wear_id.associated_account_number)
	if(personal)
		ntf_register_account_ownership(personal, faction, "Personal - [H.real_name]")

	var/list/memory = list()
	var/department = ntf_department_head_department(J)
	if(department)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			var/obj/item/card/id/fund/card = ntf_create_fund_card(faction, department, department, fund)
			if(card)
				ntf_give_bank_item(H, card)
			memory += "<b>[department] fund bank card</b>: account #[fund.account_number], PIN [fund.remote_access_pin]"
			memory += "The PIN recorded on the card is the one to use with EFTPOS and ATMs."

	if(ntf_is_bank_command_job(J))
		var/datum/money_account/command_fund = get_command_fund(faction)
		if(command_fund)
			var/obj/item/card/id/fund/card = ntf_create_fund_card(faction, COMMAND_FUND_KEY, COMMAND_FUND_KEY, command_fund)
			if(card)
				ntf_give_bank_item(H, card)

		var/credentials = ntf_faction_fund_credentials_text(faction)
		memory += "<b>[faction] faction fund credentials (in addition to your own card):</b><br>[credentials]"

		var/obj/item/paper/sheet = new()
		sheet.name = "[faction] Bank Credentials"
		sheet.info = "<b>Faction Fund Credentials</b><br>[credentials]<br><br>Command use only. Keep this with your command equipment."
		sheet.update_icon()
		ntf_give_bank_item(H, sheet)

	if(length(memory) && mind)
		mind.store_memory(memory.Join("<br>"))
