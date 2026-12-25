/*

TODO:
give money an actual use (QM stuff, vending machines)
send money to people (might be worth attaching money to custom database thing for this, instead of being in the ID)
log transactions

*/

#define NO_SCREEN 0
#define CHANGE_SECURITY_LEVEL 1
#define TRANSFER_FUNDS 2
#define VIEW_TRANSACTION_LOGS 3

/obj/item/card/id/var/money = 2000

/obj/machinery/atm
	name = "Ninetails Automatic Teller Machine"
	desc = "For all your monetary needs!"
	icon = 'icons/obj/terminals.dmi'
	icon_state = "atm"
	anchored = TRUE
	use_power = IDLE_POWER_USE
	use_static_power = TRUE
	idle_power_usage = 10
	var/datum/money_account/authenticated_account
	var/number_incorrect_tries = 0
	var/previous_account_number = 0
	var/max_pin_attempts = 3
	var/ticks_left_locked_down = 0
	var/ticks_left_timeout = 0
	var/machine_id = ""
	var/obj/item/card/held_card
	var/editing_security_level = 0
	var/view_screen = NO_SCREEN
	var/datum/effect_system/spark_spread/spark_system

/obj/machinery/atm/Initialize(mapload)
	. = ..()
	machine_id = "RT #[GLOB.num_financial_terminals++]"
	spark_system = new /datum/effect_system/spark_spread
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)
	start_processing()

/obj/machinery/atm/process()
	if(machine_stat & NOPOWER)
		return

	if(ticks_left_timeout > 0)
		ticks_left_timeout--
		if(ticks_left_timeout <= 0)
			authenticated_account = null
	if(ticks_left_locked_down > 0)
		ticks_left_locked_down--
		if(ticks_left_locked_down <= 0)
			number_incorrect_tries = 0

	for(var/obj/item/spacecash/S in src)
		S.loc = src.loc
		if(prob(50))
			playsound(loc, 'sound/items/polaroid1.ogg', 15, 1, SHORT_SOUND_RANGE)
		else
			playsound(loc, 'sound/items/polaroid2.ogg', 15, 1, SHORT_SOUND_RANGE)
		break

/obj/machinery/atm/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return

	if(istype(I, /obj/item/card))
		var/obj/item/card/id/idcard = I
		if(held_card)
			return

		user.drop_held_item()
		idcard.forceMove(src)
		held_card = idcard
		if(authenticated_account && held_card.associated_account_number != authenticated_account.account_number)
			authenticated_account = null

	else if(istype(I, /obj/item/spacecash) && authenticated_account)
		var/obj/item/spacecash/S = I
		//consume the money
		authenticated_account.money += S.worth
		if(prob(50))
			playsound(loc, 'sound/items/polaroid1.ogg', 15, 1, SHORT_SOUND_RANGE)
		else
			playsound(loc, 'sound/items/polaroid2.ogg', 15, 1, SHORT_SOUND_RANGE)

		//create a transaction log entry
		var/datum/transaction/T = new()
		T.target_name = authenticated_account.owner_name
		T.purpose = "Credit deposit"
		T.amount = S.worth
		T.source_terminal = machine_id
		T.date = GLOB.current_date_string
		T.time = worldtime2text()
		authenticated_account.transaction_log += T

		to_chat(user, span_info("You insert [I] into [src]."))
		attack_hand(user)
		qdel(I)


/obj/machinery/atm/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return

	var/dat = bank_ui_style()
	dat += "<div class='bank-header'><h2>Ninetails Automatic Teller Machine</h2>"
	dat += "<div class='bank-sub'>Terminal [machine_id] &middot; Report this code when contacting Phabank IT Support</div></div>"
	dat += "<div class='bank-card'><div class='bank-row'><span class='bank-label'>Card</span>"
	dat += "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=insert_card'>[held_card ? held_card.name : "No card inserted"]</a></div></div>"

	if(ticks_left_locked_down > 0)
		dat += "<div class='bank-card'><span class='bank-warn'>Maximum number of PIN attempts exceeded! Access to this ATM has been temporarily disabled.</span></div>"

	else if(authenticated_account)
		if(authenticated_account.suspended)
			dat += "<div class='bank-card'><span class='bank-warn'><b>Access to this account has been suspended, and the funds within frozen.</b></span></div>"
		else
			dat += "<div class='bank-nav'>"
			dat += "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=0'>Account home</a>"
			dat += "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=1'>Security level</a>"
			dat += "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=2'>Transfer</a>"
			dat += atm_extra_links(src)
			dat += "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=view_screen;view_screen=3'>Transaction log</a>"
			dat += "<a class='bank-btn bank-btn-bad' href='byond://?src=[text_ref(src)];choice=logout'>Log out</a>"
			dat += "</div>"

			switch(view_screen)
				if(CHANGE_SECURITY_LEVEL)
					dat += "<div class='bank-card'><h3>Account security level</h3>"
					var/text = "Zero - Either the account number or card is required to access this account. EFTPOS transactions will require a card and ask for a pin, but not verify the pin is correct."
					if(authenticated_account.security_level != 0)
						text = "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=change_security_level;new_security_level=0'>[text]</a>"
					dat += "<div class='bank-row'>[text]</div>"
					text = "One - An account number and pin must be manually entered to access this account and process transactions."
					if(authenticated_account.security_level != 1)
						text = "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=change_security_level;new_security_level=1'>[text]</a>"
					dat += "<div class='bank-row'>[text]</div>"
					text = "Two - In addition to account number and pin, a card is required to access this account and process transactions."
					if(authenticated_account.security_level != 2)
						text = "<a class='bank-btn' href='byond://?src=[text_ref(src)];choice=change_security_level;new_security_level=2'>[text]</a>"
					dat += "<div class='bank-row'>[text]</div></div>"
				if(VIEW_TRANSACTION_LOGS)
					dat += "<div class='bank-card'><h3>Transaction logs</h3>"
					dat += "<table class='bank-table'><tr><th>Date</th><th>Time</th><th>Target</th><th>Purpose</th><th>Value</th><th>Terminal</th></tr>"
					for(var/datum/transaction/T in authenticated_account.transaction_log)
						dat += "<tr><td>[T.date]</td><td>[T.time]</td><td>[T.target_name]</td><td>[T.purpose]</td><td>[T.amount]c</td><td>[T.source_terminal]</td></tr>"
					dat += "</table>"
					dat += "<div class='bank-row'><a class='bank-btn' href='byond://?src=[text_ref(src)];choice=print_transaction'>Print logs</a></div></div>"
				if(TRANSFER_FUNDS)
					dat += "<div class='bank-card'><h3>Transfer funds</h3>"
					dat += "<div class='bank-row'><span class='bank-label'>Account balance</span><span class='bank-balance'>[round(authenticated_account.money, 0.01)]c</span></div>"
					dat += "<form name='transfer' action='?src=[text_ref(src)]' method='get'>"
					dat += "<input type='hidden' name='src' value='\ref[src]'><input type='hidden' name='choice' value='transfer'>"
					dat += "<div class='bank-row'><span class='bank-label'>Target account</span><input class='bank-input' type='text' name='target_acc_number' value='' placeholder='Account number'></div>"
					dat += "<div class='bank-row'><span class='bank-label'>Amount</span><input class='bank-input' type='text' name='funds_amount' value='' placeholder='0.00'></div>"
					dat += "<div class='bank-row'><span class='bank-label'>Purpose</span><input class='bank-input' type='text' name='purpose' value='Funds transfer'></div>"
					dat += "<div class='bank-row'><span class='bank-label'></span><input class='bank-btn bank-btn-good' type='submit' value='Transfer funds'></div>"
					dat += "</form></div>"
				if(4) // FUND_TRANSFER, defined in modular economy defines
					dat += atm_fund_transfer_screen(src, user)
				if(5) // FUND_WITHDRAW, defined in modular economy defines
					dat += atm_fund_withdraw_screen(src, user)
				else
					dat += "<div class='bank-card'><h3>Account overview</h3>"
					dat += "<div class='bank-row'><span class='bank-label'>Account holder</span><span class='bank-accent'>[authenticated_account.owner_name]</span></div>"
					dat += "<div class='bank-row'><span class='bank-label'>Balance</span><span class='bank-balance'>[round(authenticated_account.money, 0.01)]c</span></div></div>"
					dat += "<div class='bank-card'><h3>Withdraw funds</h3>"
					dat += "<form name='withdrawal' action='?src=[text_ref(src)]' method='get'>"
					dat += "<input type='hidden' name='src' value='\ref[src]'>"
					dat += "<div class='bank-row'><label><input type='radio' name='choice' value='withdrawal' checked> Cash</label><label><input type='radio' name='choice' value='e_withdrawal'> Chargecard</label></div>"
					dat += "<div class='bank-row'><span class='bank-label'>Amount</span><input class='bank-input' type='text' name='funds_amount' value='' placeholder='0.00'><input class='bank-btn bank-btn-good' type='submit' value='Withdraw'></div>"
					dat += "</form>"
					dat += "<div class='bank-row'><a class='bank-btn' href='byond://?src=[text_ref(src)];choice=balance_statement'>Print balance statement</a></div></div>"
	else
		dat += "<div class='bank-card'><h3>Account login</h3>"
		dat += "<div class='bank-muted'>Insert a card or enter your account number and PIN.</div>"
		dat += "<form name='atm_auth' action='?src=[text_ref(src)]' method='get'>"
		dat += "<input type='hidden' name='src' value='\ref[src]'><input type='hidden' name='choice' value='attempt_auth'>"
		dat += "<div class='bank-row'><span class='bank-label'>Account number</span><input class='bank-input' type='text' id='account_num' name='account_num'></div>"
		dat += "<div class='bank-row'><span class='bank-label'>PIN</span><input class='bank-input' type='text' id='account_pin' name='account_pin'></div>"
		dat += "<div class='bank-row'><span class='bank-label'></span><input class='bank-btn bank-btn-good' type='submit' value='Log in'></div>"
		dat += "</form></div>"

	dat += "</div>"
	var/datum/browser/popup = new(user, "atm", "<div align='center'>Ninetails Automatic Teller Machine</div>", 760, 720)
	popup.set_content(dat)
	popup.open()


/obj/machinery/atm/Topic(href, href_list)
	. = ..()
	if(.)
		return
	if(atm_handle_topic(src, usr, href_list))
		return TRUE
	if(href_list["choice"])
		switch(href_list["choice"])
			if("transfer")
				if(authenticated_account)
					var/transfer_amount = text2num(href_list["funds_amount"])
					transfer_amount = round(transfer_amount, 0.01)
					if(transfer_amount <= 0)
						alert("That is not a valid amount.")
					else if(transfer_amount <= authenticated_account.money)
						var/target_account_number = text2num(href_list["target_acc_number"])
						var/transfer_purpose = bank_note(href_list["purpose"], "Funds transfer")
						if(charge_to_account(target_account_number, authenticated_account.owner_name, transfer_purpose, machine_id, transfer_amount))
							to_chat(usr, "[icon2html(src, usr)][span_info("Funds transfer successful.")]")
							authenticated_account.money -= transfer_amount

							//create an entry in the account transaction log
							var/datum/transaction/T = new()
							T.target_name = "Account #[target_account_number]"
							T.purpose = transfer_purpose
							T.source_terminal = machine_id
							T.date = GLOB.current_date_string
							T.time = worldtime2text()
							T.amount = "([transfer_amount])"
							authenticated_account.transaction_log.Add(T)
						else
							to_chat(usr, "[icon2html(src, usr)][span_warning("Funds transfer failed.")]")

					else
						to_chat(usr, "[icon2html(src, usr)][span_warning("You don't have enough funds to do that!")]")
			if("view_screen")
				view_screen = text2num(href_list["view_screen"])
			if("change_security_level")
				if(authenticated_account)
					var/new_sec_level = max( min(text2num(href_list["new_security_level"]), 2), 0)
					authenticated_account.security_level = new_sec_level
			if("attempt_auth")

				// check if they have low security enabled
				scan_user(usr)

				if(!ticks_left_locked_down && held_card)
					var/tried_account_num = text2num(href_list["account_num"])
					if(!tried_account_num)
						tried_account_num = held_card.associated_account_number
					var/tried_pin = text2num(href_list["account_pin"])

					authenticated_account = attempt_account_access(tried_account_num, tried_pin, held_card && held_card.associated_account_number == tried_account_num ? 2 : 1)
					if(!authenticated_account)
						number_incorrect_tries++
						if(previous_account_number == tried_account_num)
							if(number_incorrect_tries > max_pin_attempts)
								//lock down the atm
								ticks_left_locked_down = 30
								playsound(src, 'sound/machines/buzz-two.ogg', 25, 1, MEDIUM_SOUND_RANGE)

								//create an entry in the account transaction log
								var/datum/money_account/failed_account = get_account(tried_account_num)
								if(failed_account)
									var/datum/transaction/T = new()
									T.target_name = failed_account.owner_name
									T.purpose = "Unauthorised login attempt"
									T.source_terminal = machine_id
									T.date = GLOB.current_date_string
									T.time = worldtime2text()
									failed_account.transaction_log.Add(T)
							else
								to_chat(usr, span_warning("[icon2html(src, usr)] Incorrect pin/account combination entered, [max_pin_attempts - number_incorrect_tries] attempts remaining."))
								previous_account_number = tried_account_num
								playsound(src, 'sound/machines/buzz-sigh.ogg', 25, 1, MEDIUM_SOUND_RANGE)
						else
							to_chat(usr, span_warning("[icon2html(src, usr)] incorrect pin/account combination entered."))
							number_incorrect_tries = 0
					else
						playsound(src, 'sound/machines/twobeep.ogg', 25, 1, MEDIUM_SOUND_RANGE)
						ticks_left_timeout = 120
						view_screen = NO_SCREEN

						//create a transaction log entry
						var/datum/transaction/T = new()
						T.target_name = authenticated_account.owner_name
						T.purpose = "Remote terminal access"
						T.source_terminal = machine_id
						T.date = GLOB.current_date_string
						T.time = worldtime2text()
						authenticated_account.transaction_log.Add(T)

						to_chat(usr, span_notice("[icon2html(src, usr)] Access granted. Welcome user '[authenticated_account.owner_name].'"))

					previous_account_number = tried_account_num
			if("e_withdrawal")
				var/amount = max(text2num(href_list["funds_amount"]),0)
				amount = round(amount, 0.01)
				if(amount <= 0)
					alert("That is not a valid amount.")
				else if(authenticated_account && amount > 0)
					if(amount <= authenticated_account.money)
						playsound(src, 'sound/machines/chime.ogg', 25, 1, MEDIUM_SOUND_RANGE)

						//remove the money
						authenticated_account.money -= amount

						//	spawn_money(amount,src.loc)
						spawn_ewallet(amount,src.loc,usr)

						//create an entry in the account transaction log
						var/datum/transaction/T = new()
						T.target_name = authenticated_account.owner_name
						T.purpose = "Credit withdrawal"
						T.amount = "([amount])"
						T.source_terminal = machine_id
						T.date = GLOB.current_date_string
						T.time = worldtime2text()
						authenticated_account.transaction_log.Add(T)
					else
						to_chat(usr, "[icon2html(src, usr)][span_warning("You don't have enough funds to do that!")]")
			if("withdrawal")
				var/amount = max(text2num(href_list["funds_amount"]),0)
				amount = round(amount, 0.01)
				if(amount <= 0)
					alert("That is not a valid amount.")
				else if(authenticated_account && amount > 0)
					if(amount <= authenticated_account.money)
						playsound(src, 'sound/machines/chime.ogg', 25, 1, MEDIUM_SOUND_RANGE)

						//remove the money
						authenticated_account.money -= amount

						spawn_money(amount,src.loc,usr)

						//create an entry in the account transaction log
						var/datum/transaction/T = new()
						T.target_name = authenticated_account.owner_name
						T.purpose = "Credit withdrawal"
						T.amount = "([amount])"
						T.source_terminal = machine_id
						T.date = GLOB.current_date_string
						T.time = worldtime2text()
						authenticated_account.transaction_log.Add(T)
					else
						to_chat(usr, "[icon2html(src, usr)][span_warning("You don't have enough funds to do that!")]")
			if("balance_statement")
				if(authenticated_account)
					var/obj/item/paper/R = new(src.loc)
					R.name = "Account balance: [authenticated_account.owner_name]"
					R.info = "<b>NT Automated Teller Account Statement</b><br><br>"
					R.info += "<i>Account holder:</i> [authenticated_account.owner_name]<br>"
					R.info += "<i>Account number:</i> [authenticated_account.account_number]<br>"
					R.info += "<i>Balance:</i> [authenticated_account.money]c<br>"
					R.info += "<i>Date and time:</i> [worldtime2text()], [GLOB.current_date_string]<br><br>"
					R.info += "<i>Service terminal ID:</i> [machine_id]<br>"

					//stamp the paper
					var/image/stampoverlay = image('icons/obj/items/paper.dmi')
					stampoverlay.icon_state = "paper_stamp-cent"
					if(!R.stamped)
						R.stamped = new
					R.stamped += /obj/item/tool/stamp
					R.overlays += stampoverlay
					R.stamps += "<HR><i>This paper has been stamped by the NT Automatic Teller Machine.</i>"

				if(prob(50))
					playsound(loc, 'sound/items/polaroid1.ogg', 15, 1, SHORT_SOUND_RANGE)
				else
					playsound(loc, 'sound/items/polaroid2.ogg', 15, 1, SHORT_SOUND_RANGE)
			if ("print_transaction")
				if(authenticated_account)
					var/obj/item/paper/R = new(src.loc)
					R.name = "Transaction logs: [authenticated_account.owner_name]"
					R.info = "<b>Transaction logs</b><br>"
					R.info += "<i>Account holder:</i> [authenticated_account.owner_name]<br>"
					R.info += "<i>Account number:</i> [authenticated_account.account_number]<br>"
					R.info += "<i>Date and time:</i> [worldtime2text()], [GLOB.current_date_string]<br><br>"
					R.info += "<i>Service terminal ID:</i> [machine_id]<br>"
					R.info += "<table border=1 style='width:100%'>"
					R.info += "<tr>"
					R.info += "<td><b>Date</b></td>"
					R.info += "<td><b>Time</b></td>"
					R.info += "<td><b>Target</b></td>"
					R.info += "<td><b>Purpose</b></td>"
					R.info += "<td><b>Value</b></td>"
					R.info += "<td><b>Source terminal ID</b></td>"
					R.info += "</tr>"
					for(var/datum/transaction/T in authenticated_account.transaction_log)
						R.info += "<tr>"
						R.info += "<td>[T.date]</td>"
						R.info += "<td>[T.time]</td>"
						R.info += "<td>[T.target_name]</td>"
						R.info += "<td>[T.purpose]</td>"
						R.info += "<td>[T.amount]c</td>"
						R.info += "<td>[T.source_terminal]</td>"
						R.info += "</tr>"
					R.info += "</table>"

					//stamp the paper
					var/image/stampoverlay = image('icons/obj/items/paper.dmi')
					stampoverlay.icon_state = "paper_stamp-cent"
					if(!R.stamped)
						R.stamped = new
					R.stamped += /obj/item/tool/stamp
					R.overlays += stampoverlay
					R.stamps += "<HR><i>This paper has been stamped by the NT Automatic Teller Machine.</i>"

				if(prob(50))
					playsound(loc, 'sound/items/polaroid1.ogg', 15, 1, SHORT_SOUND_RANGE)
				else
					playsound(loc, 'sound/items/polaroid2.ogg', 15, 1, SHORT_SOUND_RANGE)

			if("insert_card")
				if(!held_card)
					var/obj/item/I = usr.get_active_held_item()
					if(istype(I, /obj/item/card/id))
						usr.drop_held_item()
						I.forceMove(src)
						held_card = I
				else
					release_held_id(usr)
			if("logout")
				authenticated_account = null
				//usr << browse(null,"window=atm")

	src.attack_hand(usr)

//stolen wholesale and then edited a bit from newscasters, which are awesome and by Agouri
/obj/machinery/atm/proc/scan_user(mob/living/carbon/human/human_user as mob)
	if(!authenticated_account)
		if(human_user.wear_id)
			var/obj/item/card/id/I
			if(istype(human_user.wear_id, /obj/item/card/id) )
				I = human_user.wear_id
			if(I)
				authenticated_account = attempt_account_access(I.associated_account_number)
				if(authenticated_account)
					to_chat(human_user, span_notice("[icon2html(src, human_user)] Access granted. Welcome user '[authenticated_account.owner_name].'"))

					//create a transaction log entry
					var/datum/transaction/T = new()
					T.target_name = authenticated_account.owner_name
					T.purpose = "Remote terminal access"
					T.source_terminal = machine_id
					T.date = GLOB.current_date_string
					T.time = worldtime2text()
					authenticated_account.transaction_log.Add(T)

					view_screen = NO_SCREEN

// put the currently held id on the ground or in the hand of the user
/obj/machinery/atm/proc/release_held_id(mob/living/carbon/human/human_user as mob)
	if(!held_card)
		return

	held_card.loc = src.loc
	authenticated_account = null

	if(ishuman(human_user) && !human_user.get_active_held_item())
		human_user.put_in_hands(held_card)
	held_card = null


/obj/machinery/atm/proc/spawn_ewallet(sum, loc, mob/living/carbon/human/human_user as mob)
	var/obj/item/spacecash/ewallet/E = new /obj/item/spacecash/ewallet(loc)
	if(ishuman(human_user) && !human_user.get_active_held_item())
		human_user.put_in_hands(E)
	E.worth = sum
	E.owner_name = authenticated_account.owner_name
