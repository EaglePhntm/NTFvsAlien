// Money-based requisitions helpers (modular). Core supply code calls these.

/proc/supply_pack_cost(datum/supply_packs/SP)
	if(!SP)
		return 0
	return round(SP.cost, 0.01)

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
