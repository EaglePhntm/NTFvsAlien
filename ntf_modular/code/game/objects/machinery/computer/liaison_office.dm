// Liaison office terminal: operational budget, wage-cycle transfers, allocations, and bonuses.
// Command bank terminals cannot see, fine, or withdraw from the operational budget.

/proc/liaison_office_faction(mob/user, obj/machinery/owner)
	if(user?.faction)
		return user.faction
	return owner?.faction

/proc/liaison_office_has_access(mob/user, obj/machinery/owner)
	if(!is_liaison_user(user))
		return FALSE
	var/faction = liaison_office_faction(user, owner)
	return faction && (faction in GLOB.operational_budgets)

/datum/liaison_office_ui
	var/obj/machinery/owner

/datum/liaison_office_ui/New(new_owner)
	owner = new_owner

/datum/liaison_office_ui/proc/render(mob/living/carbon/human/user)
	var/faction = liaison_office_faction(user, owner)
	if(!faction || !(faction in GLOB.operational_budgets))
		to_chat(user, span_warning("Your faction has no operational budget."))
		return

	initialize_funds()
	var/datum/money_account/budget = get_operational_budget(faction)
	var/list/ledger = get_operational_ledger(faction)

	var/dat = bank_ui_style()
	dat += "<div class='bank-header'><h2>Liaison Office - [faction]</h2>"
	dat += "<div class='bank-sub'>Operational budget control.</div></div>"

	dat += "<div class='bank-card'><h3>Operational budget</h3>"
	dat += "<div class='bank-row'><span class='bank-label'>Balance</span><span class='bank-balance'>[round(budget.money, 0.01)]c</span>"
	dat += "<span class='bank-label'>Account</span><span>#[budget.account_number]</span><span class='bank-label'>PIN</span><span class='bank-accent'>[budget.remote_access_pin]</span></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Last cycle change</span><span class='[ledger["last_delta"] >= 0 ? "bank-ok" : "bank-warn"]'>[ledger["last_delta"] >= 0 ? "+" : ""][round(ledger["last_delta"], 0.01)]c</span>"
	dat += "<span class='bank-label'>Cycle transfer to [COMMAND_DEPARTMENT] Fund</span><span>[round(GLOB.operational_command_transfers[faction], 0.01)]c</span></div>"
	dat += "<div class='bank-muted'>This cycle so far: gains [round(ledger["gains"], 0.01)]c, spending [round(ledger["spends"], 0.01)]c, payroll [round(ledger["payroll"], 0.01)]c, recloning [round(ledger["reclones"], 0.01)]c. Baseline department payout: [OPERATIONAL_DEPARTMENT_PAYOUT]c per department/cycle.</div>"
	dat += operational_budget_prediction(faction)
	dat += "</div>"

	dat += "<div class='bank-card'><h3>Expected wages</h3>"
	dat += "<div class='bank-row'><span class='bank-label'>Projected payroll / cycle</span><span class='bank-balance'>[faction_staffed_wage_cycle_total(faction)]c</span></div>"
	dat += payroll_forecast_html(faction)
	dat += "</div>"

	dat += "<div class='bank-card'><h3>Cycle transfer</h3>"
	dat += "<form name='liaison_transfer' action='?src=[text_ref(owner)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='liaison_action' value='set_transfer'>"
	dat += "<div class='bank-row'><span class='bank-label'>Amount per cycle</span>$<input class='bank-input bank-input-sm' type='text' name='amount' value='[round(GLOB.operational_command_transfers[faction], 0.01)]'>"
	dat += "<input class='bank-btn bank-btn-good' type='submit' value='Set transfer'></div>"
	dat += "<div class='bank-muted'>This amount is moved from the operational budget to [COMMAND_DEPARTMENT] Fund at the start of each day, on top of the departments' baseline funding, if funds are available.</div>"
	dat += "</form>"
	var/auto_pay = auto_pay_enabled(GLOB.budget_auto_pay, faction)
	dat += "<div class='bank-row'><span class='bank-label'>Automatic wage funding</span><span class='[auto_pay ? "bank-ok" : "bank-warn"]'>[auto_pay ? "ON" : "OFF"]</span>"
	dat += "<a class='bank-btn' href='byond://?src=[text_ref(owner)];liaison_action=toggle_auto_pay'>Turn [auto_pay ? "off" : "on"]</a></div>"
	dat += "<div class='bank-muted'>When it's on, the whole faction's wages are sent to [COMMAND_DEPARTMENT] each cycle, and the amount above comes on top as extra money.</div></div>"

	dat += "<div class='bank-card'><h3>Allocate / deposit / bonus</h3>"
	dat += "<form name='liaison_allocate' action='?src=[text_ref(owner)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='liaison_action' value='allocate'>"
	dat += "<div class='bank-row'><span class='bank-label'>Allocate to</span><select class='bank-select' name='target'>"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			dat += "<option value='[account_key(fund)]'>[department] Fund</option>"
	dat += "</select>"
	dat += "$<input class='bank-input bank-input-sm' type='text' name='amount' value='1000'>"
	dat += "<input class='bank-input' type='text' name='reason' value='Operational allocation'>"
	dat += "<input class='bank-btn' type='submit' value='Transfer out'></div></form>"

	dat += "<form name='liaison_deposit' action='?src=[text_ref(owner)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='liaison_action' value='deposit'>"
	dat += "<div class='bank-row'><span class='bank-label'>Deposit from</span><select class='bank-select' name='source'>"
	var/datum/money_account/personal = user?.wear_id ? get_account(user.wear_id.associated_account_number) : null
	if(istype(personal) && !is_operational_budget_account(personal))
		dat += "<option value='[account_key(personal)]'>Personal account (#[personal.account_number])</option>"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		if(fund)
			dat += "<option value='[account_key(fund)]'>[department] Fund</option>"
	dat += "</select>"
	dat += "$<input class='bank-input bank-input-sm' type='text' name='amount' value='1000'>"
	dat += "<input class='bank-input' type='text' name='reason' value='Operational budget deposit'>"
	dat += "<input class='bank-btn bank-btn-good' type='submit' value='Deposit in'></div></form>"

	dat += "<form name='liaison_bonus' action='?src=[text_ref(owner)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='liaison_action' value='bonus'>"
	dat += "<div class='bank-row'><span class='bank-label'>Bonus recipient</span><select class='bank-select' name='recipient'>"
	for(var/mob/living/carbon/human/H as anything in GLOB.alive_human_list)
		if(human_wage_faction(H) != faction || !H.real_name)
			continue
		dat += "<option value='[text_ref(H)]'>[html_encode(H.real_name)] ([job_display_name(H.job)])</option>"
	dat += "</select>"
	dat += "$<input class='bank-input bank-input-sm' type='text' name='amount' value='500'>"
	dat += "<input class='bank-input' type='text' name='reason' value='Merit bonus'>"
	dat += "<input class='bank-btn bank-btn-good' type='submit' value='Pay bonus'></div></form></div>"

	dat += "<div class='bank-card'><h3>Budget credentials</h3><div class='bank-actions'>"
	dat += "<a class='bank-btn' href='byond://?src=[text_ref(owner)];liaison_action=rotate_pin'>Rotate PIN and issue new card</a>"
	dat += "<a class='bank-btn' href='byond://?src=[text_ref(owner)];liaison_action=issue_card'>Issue card with current PIN</a>"
	dat += "<a class='bank-btn' href='byond://?src=[text_ref(owner)];liaison_action=print_report'>Print ledger report</a>"
	dat += "</div></div>"

	dat += "<div class='bank-card'><h3>Recent budget transactions</h3><table class='bank-table'><tr><th>Date</th><th>Time</th><th>Purpose</th><th>Amount</th></tr>"
	var/total = length(budget.transaction_log)
	var/start = max(1, total - 9)
	for(var/i = start to total)
		var/datum/transaction/T = budget.transaction_log[i]
		dat += "<tr><td>[T.date]</td><td>[T.time]</td><td>[T.purpose]</td><td>[T.amount]c</td></tr>"
	dat += "</table></div></div>"

	var/datum/browser/popup = new(user, "liaison_office", "<div align='center'>[faction] Liaison Office</div>", 980, 860)
	popup.set_content(dat)
	popup.open()

/datum/liaison_office_ui/proc/handle_topic(mob/living/carbon/human/user, list/href_list)
	var/action = href_list["liaison_action"]
	if(!action)
		return FALSE
	if(!liaison_office_has_access(user, owner))
		to_chat(user, span_warning("Access denied. Only your faction's liaison may use this terminal."))
		return TRUE

	var/faction = liaison_office_faction(user, owner)
	var/actor = user?.real_name || "Liaison"
	var/amount = round(text2num(href_list["amount"]), 0.01)

	switch(action)
		if("toggle_auto_pay")
			var/enabled = toggle_auto_pay(GLOB.budget_auto_pay, faction)
			log_account_action(get_operational_budget(faction), actor, "Automatic wage funding turned [enabled ? "on" : "off"]")
		if("set_transfer")
			if(!isnull(text2num(href_list["amount"])))
				set_operational_command_transfer(faction, amount, actor)
				to_chat(user, span_info("Wage-cycle [COMMAND_DEPARTMENT] Fund transfer set to [max(0, amount)]c."))
			else
				to_chat(user, span_warning("Enter a valid transfer amount."))
		if("allocate")
			var/datum/money_account/target = get_account(text2num(url_decode(href_list["target"])))
			var/reason = html_encode(trim(url_decode(href_list["reason"] || "Operational allocation")))
			if(!target || faction_of_account(target) != faction || is_operational_budget_account(target))
				to_chat(user, span_warning("Select one of your faction's department funds."))
			else if(amount <= 0)
				to_chat(user, span_warning("Enter a valid allocation amount."))
			else if(transfer_operational_budget(faction, target, amount, reason || "Operational allocation", actor))
				to_chat(user, span_info("Transferred [amount]c from the operational budget."))
			else
				to_chat(user, span_warning("Transfer failed. Check the operational budget balance."))
		if("deposit")
			var/datum/money_account/source = get_account(text2num(url_decode(href_list["source"])))
			var/reason = html_encode(trim(url_decode(href_list["reason"] || "Operational budget deposit")))
			var/datum/money_account/budget = get_operational_budget(faction)
			if(!budget || !source || source == budget || is_operational_budget_account(source))
				to_chat(user, span_warning("Select a valid source account."))
			else if(faction_of_account(source) != faction && source != (user?.wear_id ? get_account(user.wear_id.associated_account_number) : null))
				to_chat(user, span_warning("You can only deposit from your personal account or your faction's funds."))
			else if(amount <= 0)
				to_chat(user, span_warning("Enter a valid deposit amount."))
			else if(transfer_between_accounts(source, budget, amount, "[reason] (by [actor])", "LIAISON"))
				to_chat(user, span_info("Deposited [amount]c into the operational budget."))
			else
				to_chat(user, span_warning("Deposit failed. Check the source account balance."))
		if("bonus")
			var/mob/living/carbon/human/recipient = locate(href_list["recipient"])
			var/reason = html_encode(trim(url_decode(href_list["reason"] || "Merit bonus")))
			if(!istype(recipient) || human_wage_faction(recipient) != faction)
				to_chat(user, span_warning("Select a member of your faction."))
			else if(amount <= 0)
				to_chat(user, span_warning("Enter a valid bonus amount."))
			else if(pay_operational_bonus(faction, recipient, amount, reason || "Merit bonus", actor))
				to_chat(user, span_info("Paid [amount]c bonus to [recipient.real_name]."))
			else
				to_chat(user, span_warning("Bonus failed. Check the operational budget balance."))
		if("rotate_pin")
			var/datum/money_account/budget = get_operational_budget(faction)
			if(!budget)
				return TRUE
			var/pin = rotate_account_pin(budget, actor)
			var/mob/living/carbon/human/H = user
			if(istype(H))
				var/obj/item/card/id/fund/card = create_operational_budget_card(H, faction)
				if(card)
					give_bank_item(H, card)
			to_chat(user, span_info("PIN rotated to [pin]; a new budget card was issued."))
		if("issue_card")
			var/mob/living/carbon/human/H = user
			if(!istype(H))
				to_chat(user, span_warning("Only a human liaison can hold a budget card."))
			else
				var/obj/item/card/id/fund/card = create_operational_budget_card(H, faction)
				if(card && give_bank_item(H, card))
					to_chat(user, span_info("Operational budget card issued (account #[card.associated_account_number], PIN [card.recorded_pin])."))
		if("print_report")
			var/mob/living/carbon/human/H = user
			var/obj/item/paper/sheet = new()
			sheet.name = "[faction] Operational Budget Report"
			sheet.info = operational_ledger_text(faction)
			sheet.update_icon()
			if(!istype(H) || !give_bank_item(H, sheet))
				qdel(sheet)
			else
				to_chat(user, span_info("Printed the operational budget report."))

	owner.interact(user)
	return TRUE

/obj/machinery/computer/liaison_office
	name = "liaison office terminal"
	desc = "A corporate liaison terminal for managing the faction operational budget, allocations, and personnel bonuses."
	icon_state = "computer_small"
	screen_overlay = "terminal_misc"
	circuit = /obj/item/circuitboard/computer/liaison_office
	var/datum/liaison_office_ui/liaison_ui

/obj/item/circuitboard/computer/liaison_office
	name = "Circuit board (Liaison Office Terminal)"
	build_path = /obj/machinery/computer/liaison_office

/obj/machinery/computer/liaison_office/Initialize(mapload)
	. = ..()
	liaison_ui = new(src)

/obj/machinery/computer/liaison_office/Destroy()
	qdel(liaison_ui)
	liaison_ui = null
	return ..()

/obj/machinery/computer/liaison_office/interact(mob/user)
	if(machine_stat & (BROKEN|DISABLED|NOPOWER))
		return
	if(!liaison_office_has_access(user, src))
		to_chat(user, span_warning("Access denied. Only your faction's liaison may use this terminal."))
		return
	if(!liaison_ui)
		liaison_ui = new(src)
	liaison_ui.render(user)

/obj/machinery/computer/liaison_office/Topic(href, href_list)
	if(liaison_ui?.handle_topic(usr, href_list))
		return TRUE
	return ..()
