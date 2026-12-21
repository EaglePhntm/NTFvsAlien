// Modular wage controls on a dedicated wage console. The Employment Records computer is untouched.

/proc/cmp_job_title(datum/job/a, datum/job/b)
	return cmp_text_asc(job_display_name(a), job_display_name(b))

/proc/wage_console_faction(mob/user, obj/machinery/owner)
	if(user?.faction)
		return user.faction
	return owner?.faction

/datum/wage_console_ui
	var/obj/machinery/owner

/datum/wage_console_ui/New(new_owner)
	owner = new_owner

/datum/wage_console_ui/proc/render(mob/user)
	var/faction = wage_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with configurable wages."))
		return

	var/label = remap_wage_faction_text(faction)
	var/enabled = wages_enabled_for_faction(faction)

	var/dat = "<b>Automatic Wage Configuration - [label]</b><br>"
	dat += "Payroll status: <b>[enabled ? "ENABLED" : "DISABLED"]</b> "
	dat += "<a href='byond://?src=[text_ref(owner)];wage_action=toggle'>[enabled ? "Disable" : "Enable"] [label] wages</a><br>"
	dat += "<a href='byond://?src=[text_ref(owner)];wage_action=revoke_all'>Revoke [label] wages</a> | "
	dat += "<a href='byond://?src=[text_ref(owner)];wage_action=restore_defaults'>Restore [label] defaults</a><br>"
	dat += "Only your faction's roles are shown. Faction funds remain separate.<br><hr>"

	var/list/jobs = list()
	for(var/datum/job/J in SSjob.occupations)
		if(job_faction(J) != faction)
			continue
		jobs += J
	jobs = sortList(jobs, /proc/cmp_job_title)

	dat += "Set a role's wage to <b>0</b> to revoke it entirely. Values are dollars per [WAGE_PAY_INTERVAL / (1 MINUTES)] minutes.<br>"
	dat += "<form name='wages' action='?src=[text_ref(owner)]' method='get'>"
	dat += "<input type='hidden' name='src' value='\ref[owner]'>"
	dat += "<input type='hidden' name='wage_action' value='save'>"
	dat += "<table border='1' style='width:100%'>"
	dat += "<tr><th>Role</th><th>Faction</th><th>Department Fund</th><th>Wage</th></tr>"

	for(var/datum/job/J in jobs)
		dat += "<tr>"
		dat += "<td>[job_display_name(J)]</td>"
		dat += "<td>[remap_wage_faction_text(job_faction(J))]</td>"
		dat += "<td>[department_for_job(J)]</td>"
		dat += "<td><input type='text' name='wage_[text_ref(J)]' value='[get_job_wage(J)]' style='width:80px; background-color:white;'></td>"
		dat += "</tr>"

	dat += "</table><br>"
	dat += "<input type='submit' value='Save wages'>"
	dat += "</form>"

	var/datum/browser/popup = new(user, "wages", "<div align='center'>Faction Wage Console</div>", 820, 700)
	popup.set_content(dat)
	popup.open()

/datum/wage_console_ui/proc/handle_topic(mob/user, list/href_list)
	var/action = href_list["wage_action"]
	if(!action)
		return FALSE
	if(!owner.allowed(user))
		to_chat(user, span_warning("Access denied."))
		return TRUE

	var/faction = wage_console_faction(user, owner)
	if(!faction)
		to_chat(user, span_warning("You do not belong to a faction with configurable wages."))
		return TRUE

	var/label = remap_wage_faction_text(faction)

	switch(action)
		if("toggle")
			var/enabled = !wages_enabled_for_faction(faction)
			set_wages_enabled_for_faction(faction, enabled)
			to_chat(user, span_info("[label] automatic wages are now [enabled ? "enabled" : "disabled"]."))
		if("revoke_all")
			for(var/datum/job/J in SSjob.occupations)
				if(job_faction(J) != faction)
					continue
				GLOB.job_wages[J.type] = 0
			to_chat(user, span_warning("[label] role wages have been revoked."))
		if("restore_defaults")
			register_default_job_wages(faction)
			to_chat(user, span_info("[label] default wages have been restored."))
		if("save")
			for(var/key in href_list)
				if(findtext(key, "wage_") != 1)
					continue
				var/datum/job/J = locate(copytext(key, 6))
				if(!istype(J) || job_faction(J) != faction)
					continue
				GLOB.job_wages[J.type] = max(0, round(text2num(href_list[key]), 0.01))
			to_chat(user, span_info("[label] wage settings saved."))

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

/obj/item/circuitboard/computer/faction_wages
	name = "Circuit board (Faction Wage Console)"
	build_path = /obj/machinery/computer/faction_wages

/obj/machinery/computer/faction_wages/Initialize(mapload)
	. = ..()
	wage_ui = new(src)

/obj/machinery/computer/faction_wages/Destroy()
	qdel(wage_ui)
	wage_ui = null
	return ..()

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
