// Command terminal for faction bank accounts: credentials, locks, reissue, and fines.

/proc/bank_console_faction(mob/user, obj/machinery/owner)
	if(user?.faction)
		return user.faction
	return owner?.faction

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
	var/list/accounts = ntf_collect_faction_accounts(faction)

	var/dat = "<b>Faction Bank Control - [faction]</b><br>"
	dat += "Only [faction] accounts are shown. Suspended accounts cannot be used at ATMs or EFTPOS.<br>"
	dat += "Fines are transferred to the faction [COMMAND_FUND_KEY].<br><hr>"

	for(var/key in accounts)
		var/list/info = accounts[key]
		var/datum/money_account/account = info[1]
		var/label = info[2]
		var/status = account.suspended ? "<span style='color:red'>SECURED</span>" : "<span style='color:green'>ACTIVE</span>"

		dat += "<b>[label]</b><br>"
		dat += "Account #[account.account_number] | Balance $[round(account.money, 0.01)] | PIN [account.remote_access_pin] | Status: [status]<br>"

		dat += "<form name='bank_rotate' action='?src=[text_ref(owner)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[owner]'>"
		dat += "<input type='hidden' name='bank_action' value='rotate'>"
		dat += "<input type='hidden' name='target' value='[key]'>"
		dat += "<input type='submit' value='Rotate PIN'>"
		dat += "</form>"

		dat += "<form name='bank_lock' action='?src=[text_ref(owner)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[owner]'>"
		dat += "<input type='hidden' name='bank_action' value='[account.suspended ? "activate" : "suspend"]'>"
		dat += "<input type='hidden' name='target' value='[key]'>"
		dat += "<input type='submit' value='[account.suspended ? "Reactivate" : "Secure account"]'>"
		dat += "</form>"

		if(label == COMMAND_FUND_KEY || (label in GLOB.department_names))
			dat += "<form name='bank_reissue' action='?src=[text_ref(owner)]' method='get'>"
			dat += "<input type='hidden' name='src' value='\ref[owner]'>"
			dat += "<input type='hidden' name='bank_action' value='reissue'>"
			dat += "<input type='hidden' name='target' value='[key]'>"
			dat += "<input type='submit' value='Rotate PIN and reissue card'>"
			dat += "</form>"

		dat += "<form name='bank_fine' action='?src=[text_ref(owner)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[owner]'>"
		dat += "<input type='hidden' name='bank_action' value='fine'>"
		dat += "<input type='hidden' name='target' value='[key]'>"
		dat += "Fine: $<input type='text' name='amount' value='100' style='width:80px; background-color:white;'>"
		dat += " Reason: <input type='text' name='reason' value='Infraction' style='width:200px; background-color:white;'>"
		dat += "<input type='submit' value='Issue fine'>"
		dat += "</form><hr>"

	var/datum/browser/popup = new(user, "faction_bank", "<div align='center'>Faction Bank Control</div>", 820, 760)
	popup.set_content(dat)
	popup.open()

/datum/faction_bank_ui/proc/handle_topic(mob/user, list/href_list)
	var/action = href_list["bank_action"]
	if(!action)
		return FALSE
	if(!owner.allowed(user) && !ntf_user_is_faction_command(user))
		to_chat(user, span_warning("Access denied."))
		return TRUE

	var/faction = bank_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with managed bank accounts."))
		return TRUE

	var/target_key = ntf_account_key(url_decode(href_list["target"]))
	var/datum/money_account/account = get_account(text2num(target_key))
	if(!account || ntf_account_faction(account) != faction)
		to_chat(user, span_warning("That account is not one of your faction's accounts."))
		return TRUE

	var/label = GLOB.ntf_account_labels[target_key] || "Account"
	var/actor = user ? user.real_name : "NTF Bank Control"

	switch(action)
		if("rotate")
			var/pin = ntf_rotate_account_pin(account, actor)
			to_chat(user, span_info("[label] PIN changed to [pin]. Existing cards show the old recorded PIN."))
		if("suspend")
			if(ntf_set_account_suspended(account, TRUE, actor))
				to_chat(user, span_warning("[label] has been secured and suspended."))
			else
				to_chat(user, span_info("[label] was already suspended."))
		if("activate")
			if(ntf_set_account_suspended(account, FALSE, actor))
				to_chat(user, span_info("[label] has been reactivated."))
			else
				to_chat(user, span_info("[label] was already active."))
		if("reissue")
			var/mob/living/carbon/human/H = user
			if(!istype(H))
				to_chat(user, span_warning("Only a human command member can take a new card."))
			else if(label != COMMAND_FUND_KEY && !(label in GLOB.department_names))
				to_chat(user, span_warning("A new card can only be issued for faction fund accounts."))
			else
				ntf_reissue_fund_card(H, faction, label, account)
		if("fine")
			var/amount = round(text2num(href_list["amount"]), 0.01)
			var/reason = html_encode(url_decode(href_list["reason"] || "Infraction"))
			if(amount <= 0)
				to_chat(user, span_warning("That is not a valid fine amount."))
			else if(account.money < amount)
				to_chat(user, span_warning("That account does not have enough money to pay the fine."))
			else if(ntf_fine_account(account, amount, reason, actor))
				to_chat(user, span_info("A $[amount] fine was transferred from [label] to [COMMAND_FUND_KEY]."))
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

/obj/item/circuitboard/computer/faction_bank
	name = "Circuit board (Faction Bank Terminal)"
	build_path = /obj/machinery/computer/faction_bank

/obj/machinery/computer/faction_bank/Initialize(mapload)
	. = ..()
	bank_ui = new(src)

/obj/machinery/computer/faction_bank/Destroy()
	qdel(bank_ui)
	bank_ui = null
	return ..()

/obj/machinery/computer/faction_bank/interact(mob/user)
	if(machine_stat & (BROKEN|DISABLED|NOPOWER))
		return
	if(!allowed(user) && !ntf_user_is_faction_command(user))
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
	if(bank_ui?.handle_topic(usr, href_list))
		return TRUE
	return ..()
