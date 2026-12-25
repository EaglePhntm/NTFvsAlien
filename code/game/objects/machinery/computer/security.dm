/obj/machinery/computer/secure_data
	name = "Security Records"
	desc = "Used to view and edit personnel's security records"
	icon_state = "computer_small"
	screen_overlay = "security"
	broken_icon = "computer_small_red_broken"
	interaction_flags = INTERACT_MACHINE_TGUI
	req_one_access = list(ACCESS_MARINE_BRIG, ACCESS_NT_CORPORATE, ACCESS_MARINE_BRIDGE, ACCESS_MARINE_LOGISTICS, ACCESS_ICC_SECURITY)
	circuit = /obj/item/circuitboard/computer/secure_data
	/// The window. Shared with the employment records console and the wanted list tablet.
	var/datum/records_browser/browser

/obj/machinery/computer/secure_data/Initialize(mapload)
	. = ..()
	browser = new(src, RECORDS_SECURITY)

/obj/machinery/computer/secure_data/Destroy()
	QDEL_NULL(browser)
	return ..()

/obj/machinery/computer/secure_data/ui_interact(mob/user, datum/tgui/ui)
	browser.open_window(user, ui)

/obj/machinery/computer/secure_data/ui_static_data(mob/user)
	return browser.get_static_data(user)

/obj/machinery/computer/secure_data/ui_data(mob/user)
	return browser.get_data(user)

/obj/machinery/computer/secure_data/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	return browser.handle_action(action, params, ui.user)

/obj/machinery/computer/secure_data/emp_act(severity)
	if(!(machine_stat & (BROKEN|NOPOWER)))
		scramble_security_records(severity)
	return ..()

/obj/machinery/computer/secure_data/detective_computer
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "messyfiles"
	screen_overlay = "messyfiles_screen"
