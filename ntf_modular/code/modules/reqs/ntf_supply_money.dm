// Money-based requisitions helpers (modular). Core supply code calls these.
// All requisition costs pass through supply_pack_cost() so the inflation multiplier applies everywhere.

GLOBAL_LIST_EMPTY(personal_supply_purchases)	// ckey -> personal-purchase toggle

/proc/requisition_cost_multiplier()
	return REQUISITION_COST_MULTIPLIER

/proc/supply_pack_cost(datum/supply_packs/SP)
	if(!SP)
		return 0
	return max(0, round(SP.cost * REQUISITION_COST_MULTIPLIER, 0.01))

/proc/supply_order_cost(datum/supply_order/O)
	if(!O)
		return 0
	var/cost = 0
	for(var/i in O.pack)
		var/datum/supply_packs/SP = i
		cost += supply_pack_cost(SP)
	return round(cost, 0.01)

/proc/supply_cart_cost(list/cart, datum/controller/subsystem/points/SS = SSpoints)
	if(!cart || !SS)
		return 0
	var/cost = 0
	for(var/i in cart)
		var/datum/supply_packs/SP = SS.supply_packs[i]
		if(!SP)
			continue
		cost += supply_pack_cost(SP) * cart[i]
	return round(cost, 0.01)

/// The faction's tax on personal purchases, from 0 to 1.
/proc/faction_sales_tax_rate(faction)
	return isnull(GLOB.faction_sales_tax[faction]) ? 0.20 : GLOB.faction_sales_tax[faction]

/proc/supply_personal_purchase_tax(base_cost, faction)
	return max(0, round(base_cost * faction_sales_tax_rate(faction), 0.01))

/proc/supply_personal_purchase_mode(mob/living/user)
	if(!user?.ckey)
		return FALSE
	return !!GLOB.personal_supply_purchases[user.ckey]

/proc/set_supply_personal_purchase_mode(mob/living/user, enabled)
	if(!user?.ckey)
		return FALSE
	if(enabled)
		GLOB.personal_supply_purchases[user.ckey] = TRUE
	else
		GLOB.personal_supply_purchases -= user.ckey
	return !!enabled

/// Only personnel with requisitions or command access may spend the faction requisitions budget.
/proc/can_use_requisitions_budget(mob/living/user)
	if(!ishuman(user))
		return FALSE
	var/mob/living/carbon/human/H = user
	var/obj/item/card/id/id_card = H.get_idcard()
	if(!id_card)
		return FALSE
	return id_has_department_access(id_card, REQUISITIONS_FUND_KEY) || id_has_command_access(id_card)

/proc/supply_personal_account(mob/living/user)
	if(!ishuman(user))
		return null
	var/mob/living/carbon/human/H = user
	var/obj/item/card/id/id_card = H.get_idcard()
	if(id_card && id_card.associated_account_number)
		var/datum/money_account/account = get_account(id_card.associated_account_number)
		if(account)
			return account
	return H.mind?.initial_account

/// Returns TRUE when the purchase was (or would be) charged to the personal account with tax.
/proc/charge_supply_purchase(mob/living/user, faction, amount, reason, source_terminal = "ASRS")
	amount = round(amount, 0.01)
	if(amount <= 0)
		return FALSE
	if(!supply_personal_purchase_mode(user))
		return FALSE
	if(!faction || !ishuman(user))
		to_chat(user, span_warning("You need a personal account for personal purchases."))
		return FALSE

	var/mob/living/carbon/human/H = user
	var/datum/money_account/personal = get_or_create_account(H)
	var/datum/money_account/command_fund = get_department_fund(faction, COMMAND_DEPARTMENT)
	var/tax = supply_personal_purchase_tax(amount, faction)
	var/total = round(amount + tax, 0.01)
	if(!personal || personal.suspended || !command_fund || command_fund.suspended)
		to_chat(user, span_warning("Personal purchasing is unavailable right now."))
		return FALSE
	if(personal.money < total)
		to_chat(user, span_warning("Insufficient personal funds: [total]c required (including [tax]c tax)."))
		return FALSE

	// Personal purchases never touch the requisitions fund or the operational budget ledger.
	if(!withdraw_from_account(personal, amount, "ASRS", "[reason] (personal purchase by [H.real_name])", source_terminal))
		return FALSE
	if(tax > 0 && !transfer_between_accounts(personal, command_fund, tax, "Personal purchase tax - [reason]", "ASRS TAX"))
		// Tax transfer should not fail after validation; refund the purchase if it somehow does.
		deposit_to_account(personal, amount, "ASRS", "Refund - [reason]", source_terminal)
		return FALSE
	return TRUE

/proc/get_supply_budget(faction)
	return get_requisitions_budget(faction)

/proc/charge_supply_budget(faction, amount, reason = "ASRS purchase", source_terminal = "ASRS")
	return add_requisitions_budget(faction, -abs(amount), reason, source_terminal)

/proc/credit_supply_budget(faction, amount, reason = "ASRS income", source_terminal = "ASRS")
	return add_requisitions_budget(faction, abs(amount), reason, source_terminal)

/proc/supply_points_sync(faction)
	if(!faction)
		return
	SSpoints.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)
