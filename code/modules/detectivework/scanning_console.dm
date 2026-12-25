/// Keeps a bigger log than a handheld scanner's, copied from scanners or made by scanning items here.
/obj/machinery/computer/forensic_scanning
	name = "high-res forensic scanning computer"
	desc = "Use an item on it to scan the item for evidence. Use a forensic scanner on it to copy the scanner's log."
	icon_state = "computer"
	screen_overlay = "forensic"
	broken_icon = "computer_red_broken"
	interaction_flags = INTERACT_MACHINE_TGUI
	req_one_access = list(ACCESS_MARINE_BRIG, ACCESS_ICC_SECURITY)
	var/datum/forensic_log/log

/obj/machinery/computer/forensic_scanning/Initialize(mapload)
	. = ..()
	log = new(src)

/obj/machinery/computer/forensic_scanning/Destroy()
	QDEL_NULL(log)
	return ..()

/obj/machinery/computer/forensic_scanning/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(. || (machine_stat & (BROKEN|NOPOWER|DISABLED)))
		return
	if(!allowed(user))
		balloon_alert(user, "access denied")
		return TRUE
	if(istype(I, /obj/item/detective_scanner))
		var/obj/item/detective_scanner/scanner = I
		for(var/i in length(scanner.log.scans) to 1 step -1)
			var/datum/forensic_scan/copy = scanner.log.scans[i]
			if(copy in log.scans)
				continue
			log.scans.Insert(1, copy)
		to_chat(user, span_notice("You copy [scanner]'s log to [src]."))
		SStgui.update_uis(src)
		return TRUE
	log.scan(I, user)
	to_chat(user, span_notice("[src] scans [I]."))
	return TRUE

/obj/machinery/computer/forensic_scanning/ui_state(mob/user)
	return GLOB.access_state

/obj/machinery/computer/forensic_scanning/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForensicScanner", name)
		ui.open()

/obj/machinery/computer/forensic_scanning/ui_data(mob/user)
	return log.get_data()

/obj/machinery/computer/forensic_scanning/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	return log.handle_action(action, params, ui.user)
