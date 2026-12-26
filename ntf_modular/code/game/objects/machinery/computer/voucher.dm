/obj/item/card/voucher
	name = "voucher"
	desc = "A voucher which can be redeemed at a voucher console or ASRS elevator. Cannot be redeemed by the issuing faction."
	faction = FACTION_TERRAGOV
	icon_state = "guest"
	var/supply_reward = 0
	var/dropship_reward = 0

/obj/item/card/voucher/Initialize(mapload, _faction, _supply_reward, _dropship_reward)
	. = ..()
	faction = _faction || faction
	supply_reward = _supply_reward || supply_reward
	dropship_reward = _dropship_reward || dropship_reward

/obj/item/card/voucher/examine(mob/user)
	. = ..()
	. += "It is issued by [faction]."
	. += "It is worth [supply_reward] in requisitions funds[dropship_reward ? " and [dropship_reward] in auxiliary funds" : ""]."

/obj/item/card/voucher/get_export_value()
	. = list(supply_reward, dropship_reward)

/obj/item/card/voucher/supply_export(faction_selling, mob/user)
	if(faction_selling == faction)
		return list(new /datum/export_report(0, "[name] (Own faction!)", faction_selling, 0))
	if(!supply_reward && !dropship_reward)
		return FALSE
	// Paid out at face value: it was already paid for when it was issued.
	if(supply_reward)
		SSpoints.add_supply_points(faction_selling, supply_reward)
	if(dropship_reward)
		deposit_to_account(get_department_fund(faction_selling, "Auxiliary"), dropship_reward, faction, "Voucher redeemed", "VOUCHER")
	return list(new /datum/export_report(supply_reward, name, faction_selling, dropship_reward))

/obj/machinery/computer/voucher
	name = "voucher console"
	desc = "A console used for issuing and redeeming vouchers. Can also be used to redeem classified data disks."
	icon_state = "computer_small"
	screen_overlay = "guest"
	density = FALSE
	interaction_flags = INTERACT_MACHINE_TGUI
	req_access = list(ACCESS_MARINE_CARGO)
	faction = FACTION_TERRAGOV
	var/supply_points = 0
	var/dropship_points = 0

/obj/machinery/computer/voucher/Initialize(mapload, _faction)
	. = ..()
	faction = _faction || faction
	name = "[faction] [name]"

/obj/machinery/computer/voucher/examine(mob/user)
	. = ..()
	. += "It belongs to [faction]."

/obj/machinery/computer/voucher/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return
	var/obj/item/card/voucher/voucher = I
	if(istype(voucher))
		if(voucher.faction == faction)
			to_chat(user, span_warning("[src] says \"Cannot redeem voucher - can only be redeemed by other factions.\""))
			return
		else
			I.supply_export(faction, user)
			qdel(I)
			return TRUE
	if(istype(I, /obj/item/disk/intel_disk))
		I.supply_export(faction, user)
		qdel(I)
		return TRUE

/obj/machinery/computer/voucher/ui_state(mob/user)
	return GLOB.access_state

/obj/machinery/computer/voucher/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)

	if(!ui)
		ui = new(user, src, "VoucherConsole", name)
		ui.open()

/obj/machinery/computer/voucher/ui_data(mob/user)
	. = list()
	.["faction"] = faction
	.["supply_points_available"] = get_supply_budget(faction)
	.["supply_points_to_issue"] = supply_points
	.["supply_points_max"] = HUMAN_FACTION_MAX_POINTS
	.["dropship_points_to_issue"] = dropship_points
	.["dropship_points_available"] = get_account_balance(get_department_fund(faction, "Auxiliary"))
	.["dropship_points_max"] = HUMAN_FACTION_MAX_DROPSHIP_POINTS

/obj/machinery/computer/voucher/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	switch(action)
		if("issue")
			var/datum/money_account/auxiliary = get_department_fund(faction, "Auxiliary")
			if(supply_points > get_supply_budget(faction))
				to_chat(ui.user, span_warning("[src] says \"Not enough requisitions funds to issue voucher!\""))
				return FALSE
			if(dropship_points > get_account_balance(auxiliary))
				to_chat(ui.user, span_warning("[src] says \"Not enough auxiliary funds to issue voucher!\""))
				return FALSE
			if(supply_points && !charge_supply_budget(faction, supply_points, "Voucher issued", name))
				return FALSE
			if(dropship_points && !withdraw_from_account(auxiliary, dropship_points, name, "Voucher issued", name))
				credit_supply_budget(faction, supply_points, "Voucher refund", name)
				return FALSE
			if(!(supply_points || dropship_points))
				to_chat(ui.user, span_warning("[src] says \"Select a nonzero amount of points for the voucher!\""))
				return FALSE
			new /obj/item/card/voucher(loc, faction, supply_points, dropship_points)
			ui.user.log_message("Issued a voucher on behalf of [faction] for [supply_points] supply points and [dropship_points] dropship points.",LOG_GAME)
			supply_points = 0
			dropship_points = 0
			return TRUE
		if("set_supply_points")
			supply_points = clamp(round(text2num(params["new_value"])), 0, HUMAN_FACTION_MAX_POINTS)
		if("set_dropship_points")
			dropship_points = clamp(round(text2num(params["new_value"])), 0, HUMAN_FACTION_MAX_DROPSHIP_POINTS)

/obj/machinery/computer/voucher/som
	faction = FACTION_SOM
	req_access = list(ACCESS_SOM_REQUESITIONS)

/obj/machinery/computer/voucher/icc
	faction = FACTION_ICC
	req_access = list(ACCESS_ICC_CARGO)

/obj/machinery/computer/voucher/cult
	faction = FACTION_CULT
	req_access = list(ACCESS_CULT_CARGO)

/obj/machinery/computer/voucher/vsd
	faction = FACTION_VSD
	req_access = list(ACCESS_VSD_CARGO)

/obj/machinery/computer/voucher/pmc
	faction = FACTION_NANOTRASEN
	req_access = list(ACCESS_NT_PMC_COMMON)

//id make this into voucher console at 1 to 5 ratio but idk how to work that shit -vide
/obj/item/spacecash/ewallet/c100
	name = "100c credstick"
	icon_state = "centcom"
	desc = "A credstick worth 100c."
	worth = 100

/obj/item/spacecash/ewallet/c500
	name = "500c credstick"
	desc = "A credstick worth 500c."
	worth = 500
