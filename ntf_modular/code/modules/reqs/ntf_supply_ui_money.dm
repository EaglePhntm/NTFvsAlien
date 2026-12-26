// Modular ASRS UI hooks: show requisitions money, personal purchase toggle, and handle deposit/withdraw.
// Hooked from core supply.dm through these uniquely named helpers.

/proc/supply_ui_augment_data(datum/supply_ui/source, mob/living/user, list/data)
	if(!source)
		return
	data["currentpoints"] = round(get_requisitions_budget(source.faction), 0.01)
	data["personal_purchase"] = supply_personal_purchase_mode(user)
	data["personal_purchase_tax"] = round(PERSONAL_PURCHASE_TAX * 100, 0.01)
	data["cost_multiplier"] = REQUISITION_COST_MULTIPLIER
	data["can_use_requisitions_budget"] = can_use_requisitions_budget(user)
	var/datum/money_account/personal = supply_personal_account(user)
	data["personal_balance"] = personal ? round(personal.money, 0.01) : 0

/proc/supply_ui_handle_act(datum/supply_ui/source, action, list/params, datum/tgui/tgui_ui, datum/ui_state/state)
	if(!source || !tgui_ui)
		return FALSE

	var/mob/living/carbon/human/H = tgui_ui.user
	var/faction = source.faction
	if(!H || H.get_buying_faction() != faction)
		to_chat(tgui_ui.user, span_warning("You cannot access another faction's requisitions funds."))
		return TRUE

	var/obj/item/card/id/id_card = H.get_idcard()
	var/datum/money_account/personal = id_card ? get_account(id_card.associated_account_number) : null

	if(action == "toggle_personal_purchase")
		var/enabled = !supply_personal_purchase_mode(H)
		set_supply_personal_purchase_mode(H, enabled)
		to_chat(H, span_info(enabled ? "Personal purchase mode enabled: items are bought from your personal account with a [round(PERSONAL_PURCHASE_TAX * 100)]% tax to the [COMMAND_DEPARTMENT] department fund." : "Personal purchase mode disabled: purchases use the faction requisitions budget."))
		return TRUE

	if(action == "deposit_funds")
		if(!personal)
			to_chat(tgui_ui.user, span_warning("No personal account found on your ID."))
			return TRUE
		var/amount = tgui_input_number(H, "How much should be moved from your account to the requisitions fund? You have [get_account_balance(personal)]c.", "Requisitions Deposit", 0, max(0, floor(personal.money)), 0)
		if(!amount || !source.can_interact(H))
			return TRUE
		if(amount <= 0 || personal.money < amount)
			to_chat(tgui_ui.user, span_warning("Invalid amount or insufficient personal funds."))
			return TRUE
		var/datum/money_account/req_fund = get_requisitions_fund(faction)
		if(!req_fund || !transfer_between_accounts(personal, req_fund, amount, "ASRS deposit by [H.real_name]", "ASRS"))
			to_chat(tgui_ui.user, span_warning("Deposit failed."))
			return TRUE
		to_chat(tgui_ui.user, span_info("Deposited [amount]c into [faction] requisitions funds."))
		return TRUE

	if(action == "withdraw_funds")
		if(!personal)
			to_chat(tgui_ui.user, span_warning("No personal account found on your ID."))
			return TRUE
		if(!can_use_requisitions_budget(H))
			to_chat(tgui_ui.user, span_warning("Your ID lacks requisitions/command access for withdrawals."))
			return TRUE
		var/amount = tgui_input_number(H, "How much should be moved from the requisitions fund to your account? It holds [get_requisitions_budget(faction)]c.", "Requisitions Withdrawal", 0, max(0, floor(get_requisitions_budget(faction))), 0)
		if(!amount || !source.can_interact(H))
			return TRUE
		if(amount <= 0)
			to_chat(tgui_ui.user, span_warning("Invalid amount."))
			return TRUE
		var/datum/money_account/req_fund = get_requisitions_fund(faction)
		if(!req_fund || !transfer_between_accounts(req_fund, personal, amount, "ASRS withdrawal by [H.real_name]", "ASRS"))
			to_chat(tgui_ui.user, span_warning("Withdrawal failed. Check requisitions balance."))
			return TRUE
		to_chat(tgui_ui.user, span_info("Withdrew [amount]c from [faction] requisitions funds."))
		return TRUE

	if(action == "cart" && params["mode"] == "addall")
		var/datum/supply_packs/P = SSpoints.supply_packs[text2path(params["id"])]
		if(!P)
			return FALSE
		var/pack_cost = supply_pack_cost(P)
		if(pack_cost <= 0)
			return FALSE
		if(P.faction_lock && !(faction in P.faction_lock))
			to_chat(tgui_ui.user, span_warning("You cannot order this supply pack due to faction restrictions."))
			return TRUE

		var/personal_mode = supply_personal_purchase_mode(H)
		var/available_funds = 0
		if(personal_mode)
			var/datum/money_account/account = supply_personal_account(H)
			available_funds = account ? (account.money / (1 + PERSONAL_PURCHASE_TAX)) : 0
		else if(can_use_requisitions_budget(H))
			available_funds = get_requisitions_budget(faction)
		else
			to_chat(tgui_ui.user, span_warning("Enable personal purchase mode to buy items with your own account."))
			return TRUE

		var/list/shopping_cart = SSpoints.shopping_cart
		var/cart_cost = 0
		for(var/i in shopping_cart)
			var/datum/supply_packs/SP = SSpoints.supply_packs[i]
			if(!SP)
				continue
			cart_cost += supply_pack_cost(SP) * shopping_cart[i]

		var/excess_funds = available_funds - cart_cost
		var/number_to_buy = min(round(excess_funds / pack_cost), 20)
		if(number_to_buy <= 0)
			return TRUE
		if(shopping_cart[P.type])
			shopping_cart[P.type] += number_to_buy
		else
			shopping_cart[P.type] = number_to_buy
		return TRUE

	return FALSE
