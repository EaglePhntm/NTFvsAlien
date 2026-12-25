// Command terminal for faction bank accounts: credentials, locks, reissue, and fines.

/proc/bank_console_faction(mob/user, obj/machinery/owner)
	if(user?.faction)
		return user.faction
	return owner?.faction

/proc/bank_console_inserted_id(obj/machinery/owner)
	var/obj/machinery/computer/faction_bank/console = owner
	if(!istype(console))
		return null
	return console.inserted_card

/datum/faction_bank_ui
	var/obj/machinery/owner

/datum/faction_bank_ui/New(new_owner)
	owner = new_owner

/datum/faction_bank_ui/proc/render(mob/user)
	var/faction = bank_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with managed bank accounts."))
		return

	initialize_funds()
	var/list/accounts = collect_faction_accounts(faction)

	var/dat = bank_ui_style()
	dat += "<div class='bank-header'><h2>Faction Bank Control - [faction]</h2>"
	dat += "<div class='bank-sub'>Only [faction] accounts are shown. Suspended accounts cannot be used at ATMs or EFTPOS. Fines transfer to the faction [COMMAND_DEPARTMENT] department fund.</div></div>"

	var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
	dat += "<div class='bank-card'><h3>Department funding</h3>"
	var/current_tax = faction_sales_tax_rate(faction)
	dat += "<form action='?src=[text_ref(owner)]' method='get'><input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='set_tax'>"
	dat += "<div class='bank-row'><span class='bank-label'>Sales tax on exports (%)</span><input class='bank-input bank-input-sm' type='text' name='amount' value='[round(current_tax * 100)]'> <input class='bank-btn' type='submit' value='Update'></div></form>"
	dat += "<div class='bank-row'><span class='bank-label'>[COMMAND_DEPARTMENT] fund</span><span class='bank-balance'>[get_account_balance(command_fund)]c</span></div>"
	dat += "<table class='bank-table'><tr><th>Department</th><th>Balance</th><th>Send now</th><th>Every cycle</th></tr>"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(!fund || department == COMMAND_DEPARTMENT)
			continue
		dat += "<tr><td>[department]</td><td>[get_account_balance(fund)]c</td>"
		dat += "<td><form action='?src=[text_ref(owner)]' method='get'><input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='allocate'><input type='hidden' name='target' value='[account_key(fund)]'>"
		dat += "<input class='bank-input bank-input-sm' type='text' name='amount' value='1000'>c <input class='bank-btn bank-btn-good' type='submit' value='Send'></form></td>"
		dat += "<td><form action='?src=[text_ref(owner)]' method='get'><input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='auto_transfer'><input type='hidden' name='target' value='[account_key(fund)]'>"
		dat += "<input class='bank-input bank-input-sm' type='text' name='amount' value='[get_department_auto_transfer(faction, department)]'>c <input class='bank-btn' type='submit' value='Set'></form></td></tr>"
	dat += "</table><div class='bank-muted'>Money is sent from the [COMMAND_DEPARTMENT] fund. A negative amount per cycle takes money back from the department instead. [economy_cycle_text()]</div>"
	var/auto_pay = auto_pay_enabled(GLOB.payroll_auto_pay, faction)
	dat += "<div class='bank-row'><span class='bank-label'>Automatic wage funding</span><span class='[auto_pay ? "bank-ok" : "bank-warn"]'>[auto_pay ? "ON" : "OFF"]</span>"
	dat += "<a class='bank-btn' href='byond://?src=[text_ref(owner)];bank_action=toggle_auto_pay'>Turn [auto_pay ? "off" : "on"]</a>"
	dat += "<a class='bank-btn bank-btn-good' href='byond://?src=[text_ref(owner)];bank_action=run_cycle'>Run cycle now</a></div>"
	dat += "<div class='bank-muted'>When it's on, every department is sent exactly what its wages cost each cycle, and the amounts set above come on top as extra money. Running a cycle now sends the transfers and pays wages early.</div></div>"

	for(var/key in accounts)
		var/list/info = accounts[key]
		var/datum/money_account/account = info[1]
		var/label = info[2]
		var/status = account.suspended ? "<span class='bank-pill bank-pill-locked'>SECURED</span>" : "<span class='bank-pill bank-pill-active'>ACTIVE</span>"

		dat += "<div class='bank-card'><h3>[label]</h3>"
		dat += "<div class='bank-row'><span class='bank-label'>Account number</span><span>#[account.account_number]</span>"
		dat += "<span class='bank-label'>PIN</span><span class='bank-accent'>[account.remote_access_pin]</span>"
		dat += "<span class='bank-label'>Status</span>[status]</div>"
		dat += "<div class='bank-row'><span class='bank-label'>Balance</span><span class='bank-balance'>[round(account.money, 0.01)]c</span></div>"

		dat += "<form name='bank_fine' action='?src=[text_ref(owner)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='fine'><input type='hidden' name='target' value='[key]'>"
		dat += "<div class='bank-row'><span class='bank-label'>Issue fine</span><input class='bank-input bank-input-sm' type='text' name='amount' value='100'>c"
		dat += "Reason: <input class='bank-input' type='text' name='reason' value='Infraction'>"
		dat += "<input class='bank-btn bank-btn-bad' type='submit' value='Issue fine'></div></form>"

		dat += "<div class='bank-actions'>"
		dat += "<form name='bank_rotate' action='?src=[text_ref(owner)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='rotate'><input type='hidden' name='target' value='[key]'>"
		dat += "<input class='bank-btn' type='submit' value='Rotate PIN'>"
		dat += "</form>"
		dat += "<form name='bank_lock' action='?src=[text_ref(owner)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='[account.suspended ? "activate" : "suspend"]'><input type='hidden' name='target' value='[key]'>"
		dat += "<input class='bank-btn [account.suspended ? "bank-btn-good" : "bank-btn-bad"]' type='submit' value='[account.suspended ? "Reactivate" : "Secure account"]'>"
		dat += "</form>"
		if(label in GLOB.department_names)
			dat += "<form name='bank_reissue' action='?src=[text_ref(owner)]' method='get'>"
			dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='reissue'><input type='hidden' name='target' value='[key]'>"
			dat += "<input class='bank-btn' type='submit' value='Rotate PIN and reissue card'>"
			dat += "</form>"
		dat += "</div></div>"

	var/obj/item/card/id/inserted = bank_console_inserted_id(owner)
	dat += "<div class='bank-card'><h3>Inserted ID</h3>"
	if(inserted)
		var/datum/money_account/inserted_account = inserted.associated_account_number ? get_account(inserted.associated_account_number) : null
		dat += "<div class='bank-row'><span class='bank-label'>Card</span><span>[inserted.registered_name || inserted.name] (#[inserted.associated_account_number || "none"])</span>"
		dat += "<a class='bank-btn bank-btn-bad' href='byond://?src=[text_ref(owner)];bank_action=eject'>Eject</a></div>"
		if(inserted_account && faction_of_account(inserted_account) == faction)
			dat += "<div class='bank-muted'>This card already has a [faction] bank account (account #[inserted_account.account_number], PIN [inserted_account.remote_access_pin]).</div>"
		else
			dat += "<form name='bank_create' action='?src=[text_ref(owner)]' method='get'>"
			dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='bank_action' value='create'>"
			dat += "<div class='bank-row'><span class='bank-label'>Starting balance</span><input class='bank-input bank-input-sm' type='text' name='starting_amount' value='0'>c"
			dat += "<input class='bank-btn bank-btn-good' type='submit' value='Create and link account'></div></form>"
	else
		dat += "<div class='bank-muted'>Insert an ID card to create and link a new bank account.</div>"
	dat += "</div></div>"

	var/datum/browser/popup = new(user, "faction_bank", "<div align='center'>Faction Bank Control</div>", 920, 820)
	popup.set_content(dat)
	popup.open()

/datum/faction_bank_ui/proc/handle_topic(mob/user, list/href_list)
	var/action = href_list["bank_action"]
	if(!action)
		return FALSE

	if(action == "eject")
		var/obj/machinery/computer/faction_bank/console = owner
		if(!isliving(user) || user.incapacitated() || !Adjacent(user))
			to_chat(user, span_warning("You must stand next to the terminal to eject a card."))
			return TRUE
		if(console)
			console.eject_id(user)
		return TRUE

	if(!owner.allowed(user) && !is_faction_command_user(user))
		to_chat(user, span_warning("Access denied."))
		return TRUE

	var/faction = bank_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with managed bank accounts."))
		return TRUE

	if(action == "toggle_auto_pay")
		var/enabled = toggle_auto_pay(GLOB.payroll_auto_pay, faction)
		log_account_action(get_department_fund(faction, COMMAND_DEPARTMENT), user.real_name, "Automatic wage funding turned [enabled ? "on" : "off"]")
		owner.interact(user)
		return TRUE

	if(action == "run_cycle")
		if(run_manual_cycle(faction, user))
			to_chat(user, span_info("Cycle complete. Transfers were sent and wages were paid."))
		owner.interact(user)
		return TRUE

	if(action == "create")
		var/obj/item/card/id/inserted = bank_console_inserted_id(owner)
		if(!inserted)
			to_chat(user, span_warning("Insert an ID card first."))
			owner.interact(user)
			return TRUE
		if(inserted.faction && inserted.faction != faction)
			to_chat(user, span_warning("That ID belongs to another faction."))
			owner.interact(user)
			return TRUE
		var/datum/money_account/existing = inserted.associated_account_number ? get_account(inserted.associated_account_number) : null
		if(existing && faction_of_account(existing) == faction)
			to_chat(user, span_info("That ID is already linked to a [faction] bank account."))
			owner.interact(user)
			return TRUE

		var/start = max(0, round(text2num(href_list["starting_amount"]), 0.01))
		var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
		if(!command_fund || command_fund.money < start)
			to_chat(user, span_warning("Insufficient funds in the [COMMAND_DEPARTMENT] department fund to create this account with a [start]c balance."))
			owner.interact(user)
			return TRUE

		var/owner_name = inserted.registered_name || user?.real_name || "Unknown"
		var/datum/money_account/account = create_account(owner_name, start)
		account.security_level = 1
		command_fund.money -= start
		log_transaction(command_fund, owner_name, "Account creation [account.account_number]", -start, "BANK CONTROL")
		register_faction_account(account, faction, "Personal - [owner_name]")
		inserted.associated_account_number = account.account_number
		to_chat(user, span_info("Created account #[account.account_number] for [owner_name] with [start]c. PIN: [account.remote_access_pin]."))
		log_account_action(account, user?.real_name, "Account created and linked to ID")
		owner.interact(user)
		return TRUE

	if(action == "set_tax")
		var/percent = clean_window_number(href_list["amount"])
		if(isnull(percent))
			to_chat(user, span_warning("Enter a sales tax percentage between 0 and 100."))
			owner.interact(user)
			return TRUE
		var/new_tax = clamp(percent, 0, 100) / 100
		var/old_tax = faction_sales_tax_rate(faction)
		GLOB.faction_sales_tax[faction] = new_tax
		to_chat(user, span_info("Sales tax for [faction] set to [new_tax * 100]% of export income to the [COMMAND_DEPARTMENT] department fund."))
		log_account_action(get_department_fund(faction, COMMAND_DEPARTMENT), user?.real_name, "Export sales tax changed from [old_tax * 100]% to [new_tax * 100]%")
		owner.interact(user)
		return TRUE

	var/target_key = account_key(url_decode(href_list["target"]))
	var/datum/money_account/account = get_account(text2num(target_key))
	if(!account || faction_of_account(account) != faction || is_operational_budget_account(account))
		to_chat(user, span_warning("That account is not one of your faction's accounts."))
		return TRUE

	var/label = GLOB.faction_account_labels[target_key] || "Account"
	var/actor = user ? user.real_name : "Faction Bank"

	switch(action)
		if("rotate")
			var/pin = rotate_account_pin(account, actor)
			to_chat(user, span_info("[label] PIN changed to [pin]. Existing cards still show the old recorded PIN."))
		if("suspend")
			if(set_account_suspended(account, TRUE, actor))
				to_chat(user, span_warning("[label] has been secured and suspended."))
			else
				to_chat(user, span_info("[label] was already suspended."))
		if("activate")
			if(set_account_suspended(account, FALSE, actor))
				to_chat(user, span_info("[label] has been reactivated."))
			else
				to_chat(user, span_info("[label] was already active."))
		if("reissue")
			var/mob/living/carbon/human/H = user
			if(!istype(H))
				to_chat(user, span_warning("Only a human command member can take a new card."))
			else if(!(label in GLOB.department_names))
				to_chat(user, span_warning("A new card can only be issued for faction fund accounts."))
			else
				reissue_fund_card(H, faction, label, account)
		if("allocate")
			var/amount = round(text2num(href_list["amount"]), 0.01)
			if(!(label in GLOB.department_names) || label == COMMAND_DEPARTMENT)
				to_chat(user, span_warning("Money can only be sent to a department fund."))
			else if(transfer_between_accounts(get_department_fund(faction, COMMAND_DEPARTMENT), account, amount, "[COMMAND_DEPARTMENT] allocation to [label] (by [actor])", "BANK CONTROL"))
				to_chat(user, span_info("Sent [amount]c to the [label] fund."))
			else
				to_chat(user, span_warning("Transfer failed. Check the amount and the [COMMAND_DEPARTMENT] fund's balance."))
		if("auto_transfer")
			var/amount = text2num(href_list["amount"])
			if((label in GLOB.department_names) && set_department_auto_transfer(faction, label, amount, actor))
				to_chat(user, span_info("[label] now [amount < 0 ? "returns" : "receives"] [abs(amount)]c every cycle."))
			else
				to_chat(user, span_warning("Enter a valid amount."))
		if("fine")
			var/amount = round(text2num(href_list["amount"]), 0.01)
			var/reason = bank_note(url_decode(href_list["reason"]), "Infraction")
			if(amount <= 0)
				to_chat(user, span_warning("That is not a valid fine amount."))
			else if(account.money < amount)
				to_chat(user, span_warning("That account does not have enough money to pay the fine."))
			else if(fine_faction_account(account, amount, reason, actor))
				to_chat(user, span_info("A [amount]c fine was transferred from [label] to the [COMMAND_DEPARTMENT] department fund."))
			else
				to_chat(user, span_warning("The fine could not be processed."))

	owner.interact(user)
	return TRUE

/obj/machinery/computer/faction_bank
	name = "faction bank terminal"
	desc = "A command terminal for managing faction bank accounts and fund cards."
	icon_state = "computer_small"
	screen_overlay = "terminal_misc"
	req_one_access = list(ACCESS_MARINE_BRIDGE, ACCESS_MARINE_CAPTAIN, ACCESS_MARINE_COMMANDER, ACCESS_SOM_COMMAND, ACCESS_SOM_ADMIRAL, ACCESS_NT_CORPORATE, ACCESS_ICC_LEADPREP, ACCESS_VSD_LEADPREP)
	circuit = /obj/item/circuitboard/computer/faction_bank
	var/datum/faction_bank_ui/bank_ui
	var/obj/item/card/id/inserted_card

/obj/item/circuitboard/computer/faction_bank
	name = "Circuit board (Faction Bank Terminal)"
	build_path = /obj/machinery/computer/faction_bank

/obj/machinery/computer/faction_bank/Initialize(mapload)
	. = ..()
	bank_ui = new(src)

/obj/machinery/computer/faction_bank/Destroy()
	qdel(bank_ui)
	bank_ui = null
	if(inserted_card)
		inserted_card.forceMove(drop_location())
		inserted_card = null
	return ..()

/obj/machinery/computer/faction_bank/attackby(obj/item/I, mob/user, params)
	if(isidcard(I))
		var/obj/item/card/id/id = I
		if(inserted_card)
			to_chat(user, span_warning("There is already a card in the slot."))
			return
		if(!user.transferItemToLoc(id, src))
			return
		inserted_card = id
		to_chat(user, span_info("You insert [id] into [src]."))
		interact(user)
		return
	return ..()

/obj/machinery/computer/faction_bank/proc/eject_id(mob/user)
	if(!inserted_card)
		return FALSE
	inserted_card.forceMove(drop_location())
	if(user && !issilicon(user) && Adjacent(user))
		user.put_in_hands(inserted_card)
	to_chat(user, span_info("You remove [inserted_card] from [src]."))
	inserted_card = null
	interact(user)
	return TRUE

/obj/machinery/computer/faction_bank/verb/eject_card()
	set category = "IC.Object"
	set name = "Eject ID Card"
	set src in oview(1)

	if(usr.incapacitated() || !isliving(usr))
		return
	eject_id(usr)

/obj/machinery/computer/faction_bank/interact(mob/user)
	if(machine_stat & (BROKEN|DISABLED|NOPOWER))
		return
	if(!allowed(user) && !is_faction_command_user(user))
		to_chat(user, span_warning("Access denied."))
		return
	var/faction = bank_console_faction(user, src)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with managed bank accounts."))
		return
	if(!bank_ui)
		bank_ui = new(src)
	bank_ui.render(user)

/obj/machinery/computer/faction_bank/Topic(href, href_list)
	. = ..()
	if(.)
		return
	return bank_ui?.handle_topic(usr, href_list)
