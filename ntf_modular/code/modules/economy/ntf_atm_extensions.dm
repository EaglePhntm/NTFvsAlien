// Modular ATM extension: transfer to faction funds and withdraw from department funds with ID access.
// Hooked from core ATM.dm through these uniquely named helpers.

/obj/machinery/atm/proc/faction_select_options()
	var/dat = ""
	for(var/faction in GLOB.command_funds)
		dat += "<option value='[faction]'>[faction]</option>"
	return dat

/obj/machinery/atm/proc/fund_select_options(include_command = TRUE)
	var/dat = ""
	if(include_command)
		dat += "<option value='[COMMAND_FUND_KEY]'>[COMMAND_FUND_KEY]</option>"
	for(var/department in GLOB.department_names)
		dat += "<option value='[department]'>[department]</option>"
	return dat

/obj/machinery/atm/proc/get_inserted_id(mob/user)
	if(istype(held_card, /obj/item/card/id))
		return held_card
	var/mob/living/carbon/human/H = user
	if(istype(H) && istype(H.wear_id, /obj/item/card/id))
		return H.wear_id
	return null

/obj/machinery/atm/proc/can_withdraw_fund(obj/item/card/id/id_card, faction, fund_key, mob/user)
	if(!id_card || !faction)
		return FALSE
	// An ID can only touch its own faction's funds.
	if(id_card.faction && id_card.faction != faction)
		return FALSE
	if(istype(user) && user.faction && user.faction != faction)
		return FALSE
	if(fund_key == COMMAND_FUND_KEY)
		return id_has_command_access(id_card)
	return id_has_department_access(id_card, fund_key)

/obj/machinery/atm/proc/extra_links()
	if(view_screen != 0 || ticks_left_locked_down > 0 || !authenticated_account || authenticated_account.suspended)
		return ""
	return "<a class='bank-btn bank-btn-good' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=[FUND_TRANSFER]'>Transfer to faction fund</a> \
<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=[FUND_WITHDRAW]'>Withdraw from department fund</a>"

/obj/machinery/atm/proc/atm_nav()
	return "<div class='bank-nav'>\
<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=0'>Account home</a>\
<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=2'>Transfer</a>\
<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=[FUND_TRANSFER]'>Faction deposit</a>\
<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=[FUND_WITHDRAW]'>Department withdrawal</a>\
<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=3'>Transaction log</a>\
<a class='bank-btn bank-btn-bad' href='byond://?src=[text_ref(src)];choice=logout'>Log out</a>\
</div>"

/obj/machinery/atm/proc/fund_transfer_screen(mob/user)
	var/dat = atm_nav()
	dat += "<div class='bank-card'><h3>Transfer to faction fund</h3>"
	dat += "<div class='bank-row'><span class='bank-label'>Account balance</span><span class='bank-balance'>[round(authenticated_account.money, 0.01)]c</span></div>"
	dat += "<form name='fund_transfer' action='?src=[text_ref(src)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[src]'><input type='hidden' name='choice' value='fund_transfer'>"
	dat += "<div class='bank-row'><span class='bank-label'>Faction</span><select class='bank-select' name='faction'>[faction_select_options()]</select></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Fund</span><select class='bank-select' name='fund'>[fund_select_options(TRUE)]</select></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Amount</span><input class='bank-input' type='text' name='funds_amount' value='' placeholder='0.00'></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Purpose</span><input class='bank-input' type='text' name='purpose' value='Funds transfer'></div>"
	dat += "<div class='bank-row'><span class='bank-label'></span><input class='bank-btn bank-btn-good' type='submit' value='Transfer to fund'></div>"
	dat += "</form></div>"
	return dat

/obj/machinery/atm/proc/fund_withdraw_screen(mob/user)
	var/obj/item/card/id/id_card = get_inserted_id(user)
	var/dat = atm_nav()
	dat += "<div class='bank-card'><h3>Withdraw from department fund</h3>"
	dat += "<div class='bank-row'><span class='bank-label'>ID card</span><span class='bank-accent'>[id_card ? id_card.name : "None"]</span></div>"
	dat += "<div class='bank-muted'>Requires an inserted or worn ID with matching department access. Funds move to your logged-in personal account.</div>"
	dat += "<form name='fund_withdraw' action='?src=[text_ref(src)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[src]'><input type='hidden' name='choice' value='fund_withdraw'>"
	dat += "<div class='bank-row'><span class='bank-label'>Faction</span><select class='bank-select' name='faction'>[faction_select_options()]</select></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Fund</span><select class='bank-select' name='fund'>[fund_select_options(TRUE)]</select></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Amount</span><input class='bank-input' type='text' name='funds_amount' value='' placeholder='0.00'></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Purpose</span><input class='bank-input' type='text' name='purpose' value='Department withdrawal'></div>"
	dat += "<div class='bank-row'><span class='bank-label'></span><input class='bank-btn bank-btn-good' type='submit' value='Withdraw'></div>"
	dat += "</form></div>"
	return dat

/proc/atm_extra_links(obj/machinery/atm/atm)
	if(!istype(atm))
		return ""
	return atm.extra_links()

/proc/atm_fund_transfer_screen(obj/machinery/atm/atm, mob/user)
	if(!istype(atm))
		return ""
	return atm.fund_transfer_screen(user)

/proc/atm_fund_withdraw_screen(obj/machinery/atm/atm, mob/user)
	if(!istype(atm))
		return ""
	return atm.fund_withdraw_screen(user)

/proc/atm_handle_topic(obj/machinery/atm/atm, mob/user, href_list)
	if(!istype(atm))
		return FALSE
	var/choice = href_list["choice"]
	if(choice != "fund_transfer" && choice != "fund_withdraw")
		return FALSE

	if(!atm.authenticated_account)
		to_chat(user, "[icon2html(atm, user)][span_warning("Log in before using faction funds.")]")
		atm.attack_hand(user)
		return TRUE

	var/faction = url_decode(href_list["faction"])
	var/fund_key = url_decode(href_list["fund"])
	var/amount = round(text2num(href_list["funds_amount"]), 0.01)
	var/purpose = href_list["purpose"] || (choice == "fund_transfer" ? "Funds transfer" : "Department withdrawal")
	var/obj/item/card/id/id_card = atm.get_inserted_id(user)
	var/user_faction = user?.faction || (id_card?.faction)

	if(!faction || !fund_key)
		to_chat(user, "[icon2html(atm, user)][span_warning("Select a faction and fund.")]")
	else if(amount <= 0)
		to_chat(user, "[icon2html(atm, user)][span_warning("That is not a valid amount.")]")
	else if(!user_faction || user_faction != faction)
		to_chat(user, "[icon2html(atm, user)][span_warning("You can only move your own faction's funds.")]")
	else
		var/datum/money_account/account
		if(fund_key == COMMAND_FUND_KEY)
			account = GLOB.command_funds[faction]
		else
			account = get_department_fund(faction, fund_key)

		if(choice == "fund_transfer")
			if(transfer_between_accounts(atm.authenticated_account, account, amount, purpose, atm.machine_id))
				to_chat(user, "[icon2html(atm, user)][span_info("Funds transfer successful.")]")
			else
				to_chat(user, "[icon2html(atm, user)][span_warning("Funds transfer failed. Check the amount and fund balance.")]")
		else
			if(!id_card)
				to_chat(user, "[icon2html(atm, user)][span_warning("No ID card available for access verification.")]")
			else if(!atm.can_withdraw_fund(id_card, faction, fund_key, user))
				to_chat(user, "[icon2html(atm, user)][span_warning("This ID does not have access to that department fund.")]")
			else if(transfer_between_accounts(account, atm.authenticated_account, amount, "[purpose] ([id_card.registered_name || "Unknown ID"])", atm.machine_id))
				to_chat(user, "[icon2html(atm, user)][span_info("Withdrawal successful. Funds moved to your personal account.")]")
			else
				to_chat(user, "[icon2html(atm, user)][span_warning("Withdrawal failed. Check the fund balance and amount.")]")

	atm.attack_hand(user)
	return TRUE
