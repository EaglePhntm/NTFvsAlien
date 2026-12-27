// Modular bridge: requisition "points" become faction requisitions-fund money.
// Hooked from core points subsystem with uniquely named helpers.

/// Credits requisitions income. Export sales pay faction_sales_tax_rate(faction) to Command.
/// Returns the amount actually credited to the faction's requisitions fund, or null if this faction doesn't use one.
/proc/points_add_supply_points(datum/controller/subsystem/points/SS, faction, amount, new_faction = FALSE, is_export = FALSE)
	if(!SS || !faction || !amount)
		return null
	if(faction in GLOB.noncanon_factions)
		return null

	initialize_funds()
	var/tax = 0
	var/tax_rate = 0
	if(is_export)
		tax_rate = faction_sales_tax_rate(faction)
		tax = max(0, round(amount * tax_rate, 0.01))
		var/datum/money_account/command_fund = tax > 0 ? get_department_fund(faction, COMMAND_DEPARTMENT) : null
		if(tax > 0 && (!command_fund || !deposit_to_account(command_fund, tax, "Export Sales Tax", "Sales tax on [round(amount, 0.01)]c of exports", "ASRS TAX")))
			tax = 0
	var/net_amount = round(amount - tax, 0.01)
	add_requisitions_budget(faction, net_amount, is_export ? "Export income (after [tax_rate * 100]% sales tax)" : "Requisitions income", "ASRS")
	SS.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)
	return net_amount

/proc/points_approve_request(datum/controller/subsystem/points/SS, datum/supply_order/O, mob/living/user)
	if(!SS || !O || !user)
		return FALSE
	var/faction = user.get_buying_faction()
	if(!faction || (faction in GLOB.noncanon_factions))
		return FALSE

	var/cost = supply_order_cost(O)
	var/personal_mode = supply_personal_purchase_mode(user)
	if(!personal_mode && !can_use_requisitions_budget(user))
		to_chat(user, span_warning("Your ID lacks requisitions/command access to spend the requisitions budget."))
		return TRUE

	var/obj/docking_port/mobile/supply_shuttle = SSshuttle.getShuttle(SHUTTLE_SUPPLY)
	if(O.faction == FACTION_SOM)
		supply_shuttle = SSshuttle.getShuttle(SHUTTLE_SOM_SUPPLY)
	if(O.faction == FACTION_CULT)
		supply_shuttle = SSshuttle.getShuttle("supplycult")
	if(O.faction == FACTION_CLF)
		supply_shuttle = SSshuttle.getShuttle("supplyclf")
	if(O.faction == FACTION_VSD)
		supply_shuttle = SSshuttle.getShuttle("supplykz")
	if(O.faction == FACTION_ICC)
		supply_shuttle = SSshuttle.getShuttle("supplyicc")
	if(O.faction == FACTION_NEUTRAL)
		supply_shuttle = SSshuttle.getShuttle("supplycolony")
	if(!supply_shuttle)
		return TRUE
	if(length(SS.shoppinglist[O.faction]) >= supply_shuttle.return_number_of_turfs())
		return TRUE

	if(personal_mode)
		if(!charge_supply_purchase(user, faction, cost, "Approved requisition order #[O.id]", "ASRS PERSONAL"))
			return TRUE
	else if(!can_afford_requisitions(faction, cost))
		to_chat(user, span_warning("Insufficient requisitions funds."))
		return TRUE

	SS.requestlist -= "[O.id]"
	SS.deniedrequests -= "[O.id]"
	SS.approvedrequests["[O.id]"] = O
	O.authorised_by = user.real_name
	if(!personal_mode)
		charge_supply_budget(faction, cost, "Approved requisition order #[O.id]", "ASRS")
		SS.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)

	if(GLOB.directory[O.orderer])
		to_chat(GLOB.directory[O.orderer], span_notice("Your request [O.id] has been approved!"))
	if(GLOB.personal_statistics_list[O.orderer_ckey])
		var/datum/personal_statistics/personal_statistics = GLOB.personal_statistics_list[O.orderer_ckey]
		personal_statistics.req_points_used += cost
	return TRUE

/proc/points_buy_cart(datum/controller/subsystem/points/SS, mob/living/user)
	if(!SS || !user)
		return FALSE
	var/faction = user.get_buying_faction()
	if(!faction || (faction in GLOB.noncanon_factions))
		return FALSE

	var/list/shopping_cart = SS.shopping_cart
	if(!length(shopping_cart))
		return TRUE

	var/cost = supply_cart_cost(shopping_cart, SS)
	var/personal_mode = supply_personal_purchase_mode(user)
	if(!personal_mode && !can_use_requisitions_budget(user))
		to_chat(user, span_warning("Your ID lacks requisitions/command access to spend the requisitions budget. Enable personal purchase to buy with your own account."))
		return TRUE
	if(personal_mode)
		if(!charge_supply_purchase(user, faction, cost, "ASRS purchase by [user.real_name]", "ASRS PERSONAL"))
			return TRUE
	else if(!can_afford_requisitions(faction, cost))
		to_chat(user, span_warning("Insufficient requisitions funds."))
		return TRUE

	var/list/datum/supply_order/orders = SS.process_cart(user, shopping_cart)
	for(var/i in 1 to length(orders))
		orders[i].authorised_by = user.real_name
		LAZYADDASSOCSIMPLE(SS.shoppinglist[faction], "[orders[i].id]", orders[i])

	if(!personal_mode)
		charge_supply_budget(faction, cost, "ASRS purchase by [user.real_name]", "ASRS")
		SS.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)
	shopping_cart.Cut()
	return TRUE
