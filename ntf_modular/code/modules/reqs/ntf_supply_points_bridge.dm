// Modular bridge: requisition "points" become faction requisitions-fund money.
// Hooked from core points subsystem with uniquely named helpers.

/proc/points_add_supply_points(datum/controller/subsystem/points/SS, faction, amount, new_faction = FALSE)
	if(!SS || !faction || !amount)
		return FALSE
	if(faction in GLOB.noncanon_factions)
		return FALSE

	initialize_funds()
	add_requisitions_budget(faction, amount, "Requisitions income", "ASRS")
	SS.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)
	return TRUE

/proc/points_approve_request(datum/controller/subsystem/points/SS, datum/supply_order/O, mob/living/user)
	if(!SS || !O || !user)
		return FALSE
	var/faction = user.faction
	if(!faction || (faction in GLOB.noncanon_factions))
		return FALSE

	var/cost = 0
	for(var/i in O.pack)
		var/datum/supply_packs/SP = i
		cost += SP.cost

	if(!can_afford_requisitions(faction, cost))
		to_chat(user, span_warning("Insufficient requisitions funds."))
		return TRUE

	var/obj/docking_port/mobile/supply_shuttle = SSshuttle.getShuttle(SHUTTLE_SUPPLY)
	if(O.faction == FACTION_SOM)
		supply_shuttle = SSshuttle.getShuttle(SHUTTLE_SOM_SUPPLY)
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

	SS.requestlist -= "[O.id]"
	SS.deniedrequests -= "[O.id]"
	SS.approvedrequests["[O.id]"] = O
	O.authorised_by = user.real_name
	charge_supply_budget(faction, cost, "Approved requisition order #[O.id]", "ASRS")
	SS.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)
	LAZYADDASSOCSIMPLE(SS.shoppinglist[O.faction], "[O.id]", O)

	if(GLOB.directory[O.orderer])
		to_chat(GLOB.directory[O.orderer], span_notice("Your request [O.id] has been approved!"))
	if(GLOB.personal_statistics_list[O.orderer_ckey])
		var/datum/personal_statistics/personal_statistics = GLOB.personal_statistics_list[O.orderer_ckey]
		personal_statistics.req_points_used += cost
	return TRUE

/proc/points_buy_cart(datum/controller/subsystem/points/SS, mob/living/user)
	if(!SS || !user)
		return FALSE
	var/faction = user.faction
	if(!faction || (faction in GLOB.noncanon_factions))
		return FALSE

	var/list/shopping_cart = SS.shopping_cart
	if(!length(shopping_cart))
		return TRUE

	var/cost = 0
	for(var/i in shopping_cart)
		var/datum/supply_packs/SP = SS.supply_packs[i]
		if(!SP)
			continue
		cost += SP.cost * shopping_cart[i]

	if(!can_afford_requisitions(faction, cost))
		to_chat(user, span_warning("Insufficient requisitions funds."))
		return TRUE

	var/list/datum/supply_order/orders = SS.process_cart(user, shopping_cart)
	for(var/i in 1 to length(orders))
		orders[i].authorised_by = user.real_name
		LAZYADDASSOCSIMPLE(SS.shoppinglist[user.faction], "[orders[i].id]", orders[i])

	charge_supply_budget(faction, cost, "ASRS purchase by [user.real_name]", "ASRS")
	SS.supply_points[faction] = round(get_requisitions_budget(faction), 0.01)
	shopping_cart.Cut()
	return TRUE
