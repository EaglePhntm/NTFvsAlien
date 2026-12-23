// Modular wage controls on a dedicated wage console. The Employment Records computer is untouched.

/proc/cmp_job_title(datum/job/a, datum/job/b)
	return cmp_text_asc(job_display_name(a), job_display_name(b))

/proc/wage_console_faction(mob/user, obj/machinery/owner)
	if(user?.faction)
		return user.faction
	return owner?.faction

/proc/wage_console_jobs(faction)
	var/list/jobs = list()
	for(var/datum/job/J as anything in active_gamemode_jobs())
		if(job_faction(J) == faction)
			jobs += J
	jobs = sortList(jobs, /proc/cmp_job_title)
	return jobs

/proc/announce_wage_change(faction, message)
	if(!faction || !message)
		return
	faction_announce(message, title = "[remap_wage_faction_text(faction)] Payroll Notice", should_play_sound = TRUE, to_faction = faction)

/datum/wage_console_ui
	var/obj/machinery/owner

/datum/wage_console_ui/New(new_owner)
	owner = new_owner

/proc/wage_console_inserted_id(obj/machinery/owner)
	var/obj/machinery/computer/faction_wages/console = owner
	if(!istype(console))
		return null
	return console.inserted_card

/datum/wage_console_ui/proc/render(mob/user)
	var/faction = wage_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with configurable wages."))
		return

	var/label = remap_wage_faction_text(faction)
	var/enabled = wages_enabled_for_faction(faction)

	var/status_class = enabled ? "bank-pill-active" : "bank-pill-locked"
	var/list/jobs = wage_console_jobs(faction)
	var/list/department_totals = faction_staffed_wage_department_totals(faction)
	var/cycle_total = faction_staffed_wage_cycle_total(faction)

	var/dat = bank_ui_style()
	dat += "<div class='bank-header'><h2>Automatic Wage Configuration - [label]</h2>"
	dat += "<div class='bank-sub'>Only your faction's roles in the current gamemode are shown. Faction funds remain separate.</div></div>"

	var/obj/item/card/id/inserted = wage_console_inserted_id(owner)
	dat += "<div class='bank-card'><h3>ID card</h3><div class='bank-row'><span class='bank-label'>Inserted card</span><span>[inserted ? (inserted.registered_name || inserted.name) : "None"]</span>"
	if(inserted)
		dat += "<a class='bank-btn bank-btn-bad' href='byond://?src=[text_ref(owner)];wage_action=eject'>Eject</a>"
	dat += "</div></div>"

	dat += "<div class='bank-card'><h3>Payroll controls</h3>"
	dat += "<div class='bank-row'><span class='bank-label'>Payroll status</span><span class='bank-pill [status_class]'>[enabled ? "ENABLED" : "DISABLED"]</span></div>"
	dat += "<div class='bank-row'><span class='bank-label'>Projected payroll / cycle</span><span class='bank-balance'>$[cycle_total]</span><span class='bank-muted'>(current live staffed roles)</span></div>"
	dat += "<div class='bank-nav'>"
	dat += "<a class='bank-btn [enabled ? "bank-btn-bad" : "bank-btn-good"]' href='byond://?src=[text_ref(owner)];wage_action=toggle'>[enabled ? "Disable" : "Enable"] [label] wages</a>"
	dat += "<a class='bank-btn bank-btn-bad' href='byond://?src=[text_ref(owner)];wage_action=revoke_all'>Revoke all wages</a>"
	dat += "<a class='bank-btn bank-btn-good' href='byond://?src=[text_ref(owner)];wage_action=restore_defaults'>Restore defaults</a>"
	dat += "</div>"
	dat += "<div class='bank-muted'>Set a role's wage to 0 to revoke it entirely. Values are dollars per [WAGE_PAY_INTERVAL / (1 MINUTES)] minutes. Changes are announced to your faction.</div></div>"

	dat += "<div class='bank-card'><h3>Department payroll forecast</h3>"
	dat += "<table class='bank-table'><tr><th>Department</th><th>Staffed wage/cycle</th><th>Fund balance</th><th>Forecast</th></tr>"
	for(var/department in GLOB.department_names)
		var/datum/money_account/fund = get_department_fund(faction, department)
		var/burn = round(department_totals[department] || 0, 0.01)
		var/balance = fund ? round(fund.money, 0.01) : 0
		dat += "<tr><td>[department]</td><td>$[burn]</td><td>$[balance]</td><td>[fund_runway_text(balance, burn)]</td></tr>"
	dat += "</table><div class='bank-muted'>Command jobs are paid from the [COMMAND_DEPARTMENT] department fund; no separate command account exists.</div></div>"

	dat += "<div class='bank-card'><h3>Role wages</h3>"
	dat += "<form name='wages' action='?src=[text_ref(owner)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[owner]'><input type='hidden' name='wage_action' value='save'>"
	dat += "<table class='bank-table'><tr><th>Role</th><th>Faction</th><th>Department Fund</th><th>Wage</th></tr>"

	for(var/datum/job/J in jobs)
		var/wage = get_job_wage(J)
		dat += "<tr>"
		dat += "<td>[job_display_name(J)]</td>"
		dat += "<td>[remap_wage_faction_text(job_faction(J))]</td>"
		dat += "<td>[department_for_job(J)]</td>"
		dat += "<td><input class='bank-input bank-input-sm' type='text' name='wage_[text_ref(J)]' value='[wage]'></td>"
		dat += "</tr>"

	dat += "</table>"
	dat += "<div class='bank-row'><input class='bank-btn bank-btn-good' type='submit' value='Save wages'></div>"
	dat += "</form></div></div>"

	var/datum/browser/popup = new(user, "wages", "<div align='center'>Faction Wage Console</div>", 900, 760)
	popup.set_content(dat)
	popup.open()

/datum/wage_console_ui/proc/handle_topic(mob/user, list/href_list)
	var/action = href_list["wage_action"]
	if(!action)
		return FALSE
	if(action == "eject")
		var/obj/machinery/computer/faction_wages/console = owner
		if(!isliving(user) || user.incapacitated() || !Adjacent(user))
			to_chat(user, span_warning("You must stand next to the terminal to eject a card."))
			return TRUE
		if(console)
			console.eject_id(user)
		return TRUE
	if(!owner.allowed(user))
		to_chat(user, span_warning("Access denied."))
		return TRUE

	var/faction = wage_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with configurable wages."))
		return TRUE

	var/label = remap_wage_faction_text(faction)
	var/actor = user?.real_name || "Command"
	var/list/jobs = wage_console_jobs(faction)

	switch(action)
		if("toggle")
			var/enabled = !wages_enabled_for_faction(faction)
			set_wages_enabled_for_faction(faction, enabled)
			to_chat(user, span_info("[label] automatic wages are now [enabled ? "enabled" : "disabled"]."))
			announce_wage_change(faction, "[label] automatic wages were [enabled ? "enabled" : "disabled"] by [actor].")
		if("revoke_all")
			for(var/datum/job/J in jobs)
				GLOB.job_wages[J.type] = 0
			to_chat(user, span_warning("[label] role wages have been revoked."))
			announce_wage_change(faction, "[label] active role wages were revoked by [actor].")
		if("restore_defaults")
			register_default_job_wages(faction, jobs)
			to_chat(user, span_info("[label] default wages have been restored."))
			announce_wage_change(faction, "[label] default wages for active roles were restored by [actor].")
		if("save")
			for(var/key in href_list)
				if(findtext(key, "wage_") != 1)
					continue
				var/datum/job/J = locate(copytext(key, 6))
				if(!istype(J) || !(J in jobs))
					continue
				GLOB.job_wages[J.type] = max(0, round(text2num(href_list[key]), 0.01))
			to_chat(user, span_info("[label] wage settings saved."))
			announce_wage_change(faction, "[label] wage settings for active roles were updated by [actor].")

	owner.interact(user)
	return TRUE

/obj/machinery/computer/faction_wages
	name = "faction wage console"
	desc = "A command-authorized terminal for configuring automatic wages for your faction."
	icon_state = "computer_small"
	screen_overlay = "medlaptop"
	req_one_access = list(ACCESS_MARINE_BRIDGE, ACCESS_MARINE_CAPTAIN, ACCESS_MARINE_COMMANDER, ACCESS_SOM_COMMAND, ACCESS_SOM_ADMIRAL, ACCESS_NT_CORPORATE)
	circuit = /obj/item/circuitboard/computer/faction_wages
	var/datum/wage_console_ui/wage_ui
	var/obj/item/card/id/inserted_card

/obj/item/circuitboard/computer/faction_wages
	name = "Circuit board (Faction Wage Console)"
	build_path = /obj/machinery/computer/faction_wages

/obj/machinery/computer/faction_wages/Initialize(mapload)
	. = ..()
	wage_ui = new(src)

/obj/machinery/computer/faction_wages/Destroy()
	if(inserted_card)
		inserted_card.forceMove(drop_location())
		inserted_card = null
	qdel(wage_ui)
	wage_ui = null
	return ..()

/obj/machinery/computer/faction_wages/attackby(obj/item/I, mob/user, params)
	if(isidcard(I))
		var/obj/item/card/id/id = I
		if(inserted_card)
			to_chat(user, span_warning("There is already a card in the slot."))
			return
		if(!user.transferItemToLoc(id, src))
			return
		inserted_card = id
		to_chat(user, span_info("You insert [id] into [src]."))
		interact(user)
		return
	return ..()

/obj/machinery/computer/faction_wages/proc/eject_id(mob/user)
	if(!inserted_card)
		return FALSE
	inserted_card.forceMove(drop_location())
	if(user && !issilicon(user) && Adjacent(user))
		user.put_in_hands(inserted_card)
	to_chat(user, span_info("You remove [inserted_card] from [src]."))
	inserted_card = null
	interact(user)
	return TRUE

/obj/machinery/computer/faction_wages/verb/eject_card()
	set category = "IC.Object"
	set name = "Eject ID Card"
	set src in oview(1)

	if(usr.incapacitated() || !isliving(usr))
		return
	eject_id(usr)

/obj/machinery/computer/faction_wages/interact(mob/user)
	if(machine_stat & (BROKEN|DISABLED|NOPOWER))
		return
	if(!allowed(user))
		to_chat(user, span_warning("Access denied."))
		return
	if(!wage_ui)
		wage_ui = new(src)
	wage_ui.render(user)

/obj/machinery/computer/faction_wages/Topic(href, href_list)
	if(wage_ui?.handle_topic(usr, href_list))
		return TRUE
	return ..()
