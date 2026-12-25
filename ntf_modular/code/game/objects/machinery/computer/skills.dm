/obj/machinery/computer/skills
	name = "Employment Records"
	desc = "Used to view and edit personnel's employment records"
	icon_state = "computer_small"
	screen_overlay = "medlaptop"
	interaction_flags = INTERACT_MACHINE_TGUI
	req_one_access = list(ACCESS_MARINE_BRIDGE, ACCESS_ICC_SECURITY)
	circuit = /obj/item/circuitboard/computer/skills
	/// The window. Shared with the security records console and the wanted list tablet.
	var/datum/records_browser/browser

/obj/machinery/computer/skills/Initialize(mapload)
	. = ..()
	browser = new(src, RECORDS_EMPLOYMENT)

/obj/machinery/computer/skills/Destroy()
	QDEL_NULL(browser)
	return ..()

/obj/machinery/computer/skills/ui_interact(mob/user, datum/tgui/ui)
	browser.open_window(user, ui)

/obj/machinery/computer/skills/ui_static_data(mob/user)
	return browser.get_static_data(user)

/obj/machinery/computer/skills/ui_data(mob/user)
	return browser.get_data(user)

/obj/machinery/computer/skills/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	return browser.handle_action(action, params, ui.user)

/obj/machinery/computer/skills/emp_act(severity)
	if(!(machine_stat & (BROKEN|NOPOWER)))
		scramble_security_records(severity)
	return ..()
