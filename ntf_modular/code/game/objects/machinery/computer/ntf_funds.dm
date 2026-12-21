// Command-authorized terminal for viewing and allocating faction department funds.

/obj/machinery/computer/funds
	name = "faction funds terminal"
	desc = "A command-authorized terminal for viewing faction accounts and allocating command funds to departments."
	icon_state = "computer"
	screen_overlay = "terminal_misc"
	req_one_access = list(ACCESS_MARINE_BRIDGE, ACCESS_MARINE_CAPTAIN, ACCESS_MARINE_COMMANDER, ACCESS_SOM_COMMAND, ACCESS_SOM_ADMIRAL, ACCESS_NT_CORPORATE)
	circuit = /obj/item/circuitboard/computer/funds

/obj/item/circuitboard/computer/funds
	name = "Circuit board (Faction Funds Terminal)"
	build_path = /obj/machinery/computer/funds

/obj/machinery/computer/funds/interact(mob/user)
	if(machine_stat & (BROKEN|DISABLED|NOPOWER))
		return
	if(!allowed(user))
		to_chat(user, span_warning("Access denied."))
		return

	var/faction = user.faction
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with funds."))
		return

	var/dat = "<b>Faction Fund Overview - [faction]</b><br>"

	for(var/fund_faction in GLOB.command_funds)
		if(fund_faction != faction)
			continue
		var/datum/money_account/command_fund = GLOB.command_funds[fund_faction]
		dat += "<h3>[fund_faction]</h3>"
		dat += "Command funds: <b>$[command_fund.money]</b> (account #[command_fund.account_number])<br>"
		dat += "<table border='1' style='width:100%'>"
		dat += "<tr><th>Department</th><th>Balance</th><th>Account</th><th>Allocate from command funds</th></tr>"

		var/list/departments = GLOB.department_funds[fund_faction]
		for(var/department in departments)
			var/datum/money_account/department_fund = departments[department]
			dat += "<tr>"
			dat += "<td>[department]</td>"
			dat += "<td>$[department_fund.money]</td>"
			dat += "<td>#[department_fund.account_number]</td>"
			dat += "<td>"
			dat += "<form name='allocate' action='?src=[text_ref(src)]' method='get'>"
			dat += "<input type='hidden' name='src' value='\ref[src]'>"
			dat += "<input type='hidden' name='choice' value='funds_allocate'>"
			dat += "<input type='hidden' name='faction' value='[fund_faction]'>"
			dat += "<input type='hidden' name='department' value='[department]'>"
			dat += "<input type='text' name='amount' value='1000' style='width:80px; background-color:white;'>"
			dat += "<input type='submit' value='Allocate'>"
			dat += "</form>"
			dat += "</td>"
			dat += "</tr>"
		dat += "</table><hr>"

	var/datum/browser/popup = new(user, "funds", "<div align='center'>Faction Funds Terminal</div>", 700, 600)
	popup.set_content(dat)
	popup.open()

/obj/machinery/computer/funds/Topic(href, href_list)
	if(href_list["choice"] == "funds_allocate")
		if(!allowed(usr))
			return TRUE

		var/faction = url_decode(href_list["faction"])
		if(!usr?.faction || usr.faction != faction)
			to_chat(usr, span_warning("You can only allocate your own faction's funds."))
			attack_hand(usr)
			return TRUE
		var/department = url_decode(href_list["department"])
		var/amount = text2num(href_list["amount"])
		var/datum/money_account/command_fund = GLOB.command_funds[faction]
		var/datum/money_account/department_fund = get_department_fund(faction, department)

		if(transfer_between_accounts(command_fund, department_fund, amount, "Command allocation to [department]", name))
			to_chat(usr, span_info("Allocated $[amount] to [faction] [department]."))
		else
			to_chat(usr, span_warning("Allocation failed. Check the amount and available command funds."))

		attack_hand(usr)
		return TRUE

	return ..()

