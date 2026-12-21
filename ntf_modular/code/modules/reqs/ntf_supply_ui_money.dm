// Modular ASRS UI hooks: show requisitions money and handle deposit/withdraw.
// Hooked from core supply.dm through these uniquely named helpers.

/proc/supply_ui_augment_data(datum/supply_ui/source, mob/living/user, list/data)
	if(!source)
		return
	data["currentpoints"] = round(get_requisitions_budget(source.faction), 0.01)

/proc/supply_ui_handle_act(datum/supply_ui/source, action, list/params, datum/tgui/tgui_ui, datum/ui_state/state)
	if(!source || !tgui_ui)
		return FALSE

	var/mob/living/carbon/human/H = tgui_ui.user
	var/faction = source.faction
	if(!H || H.faction != faction)
		to_chat(tgui_ui.user, span_warning("You cannot access another faction's requisitions funds."))
		return TRUE

	var/obj/item/card/id/id_card = H.get_idcard()
	var/datum/money_account/personal = id_card ? get_account(id_card.associated_account_number) : null

	if(action == "deposit_funds")
		if(!personal)
			to_chat(tgui_ui.user, span_warning("No personal account found on your ID."))
			return TRUE
		var/amount = round(text2num(params["amount"]), 0.01)
		if(amount <= 0 || personal.money < amount)
			to_chat(tgui_ui.user, span_warning("Invalid amount or insufficient personal funds."))
			return TRUE
		var/datum/money_account/req_fund = get_requisitions_fund(faction)
		if(!req_fund || !transfer_between_accounts(personal, req_fund, amount, "ASRS deposit by [H.real_name]", "ASRS"))
			to_chat(tgui_ui.user, span_warning("Deposit failed."))
			return TRUE
		to_chat(tgui_ui.user, span_info("Deposited $[amount] into [faction] requisitions funds."))
		return TRUE

	if(action == "withdraw_funds")
		if(!personal)
			to_chat(tgui_ui.user, span_warning("No personal account found on your ID."))
			return TRUE
		if(!id_card || !(id_has_department_access(id_card, REQUISITIONS_FUND_KEY) || id_has_command_access(id_card)))
			to_chat(tgui_ui.user, span_warning("Your ID lacks requisitions/command access for withdrawals."))
			return TRUE
		var/amount = round(text2num(params["amount"]), 0.01)
		if(amount <= 0)
			to_chat(tgui_ui.user, span_warning("Invalid amount."))
			return TRUE
		var/datum/money_account/req_fund = get_requisitions_fund(faction)
		if(!req_fund || !transfer_between_accounts(req_fund, personal, amount, "ASRS withdrawal by [H.real_name]", "ASRS"))
			to_chat(tgui_ui.user, span_warning("Withdrawal failed. Check requisitions balance."))
			return TRUE
		to_chat(tgui_ui.user, span_info("Withdrew $[amount] from [faction] requisitions funds."))
		return TRUE

	if(action == "cart" && params["mode"] == "addall")
		var/datum/supply_packs/P = SSpoints.supply_packs[text2path(params["id"])]
		if(!P || P.cost <= 0)
			return FALSE
		if(P.faction_lock && !(faction in P.faction_lock))
			to_chat(tgui_ui.user, span_warning("You cannot order this supply pack due to faction restrictions."))
			return TRUE

		var/list/shopping_cart = SSpoints.shopping_cart
		var/cart_cost = 0
		for(var/i in shopping_cart)
			var/datum/supply_packs/SP = SSpoints.supply_packs[i]
			if(!SP)
				continue
			cart_cost += SP.cost * shopping_cart[i]

		var/excess_funds = get_requisitions_budget(faction) - cart_cost
		var/number_to_buy = min(round(excess_funds / P.cost), 20)
		if(number_to_buy <= 0)
			return TRUE
		if(shopping_cart[P.type])
			shopping_cart[P.type] += number_to_buy
		else
			shopping_cart[P.type] = number_to_buy
		return TRUE

	return FALSE
