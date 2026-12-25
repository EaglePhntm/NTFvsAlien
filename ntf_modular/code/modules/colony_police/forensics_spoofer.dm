// Ported from tgstation: looks like a forensic scanner, but copies fingerprints and fibers and plants them on other things.

/obj/item/forensics_spoofer
	name = /obj/item/detective_scanner::name
	desc = /obj/item/detective_scanner::desc
	icon = 'icons/obj/device.dmi'
	icon_state = "forensic1"
	w_class = WEIGHT_CLASS_SMALL
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/equipment/engineering_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/equipment/engineering_right.dmi',
	)
	worn_icon_state = "electronic"
	atom_flags = CONDUCT
	item_flags = NOBLUDGEON
	equip_slot_flags = ITEM_SLOT_BELT
	interaction_flags = INTERACT_MACHINE_TGUI
	/// Copied fibers.
	var/list/fibers = list()
	/// Copied fingerprints => who they belong to.
	var/list/stored_prints = list()
	var/chosen_fiber
	var/chosen_fingerprint
	/// How many fibers and how many fingerprints it can hold.
	var/max_storage = 5
	/// Copies evidence if TRUE, plants it if FALSE.
	var/scan_mode = TRUE
	/// Whether to skip the noise and message a real scanner makes.
	var/silent_mode = FALSE
	COOLDOWN_DECLARE(tamper_cooldown)

/obj/item/forensics_spoofer/examine(mob/user)
	. = ..()
	if(user.is_holding(src)) // Nobody else can tell what it really is.
		. += span_warning("This one is a fake. It copies fingerprints and fibers from whatever it touches, and plants them on something else.")
		. += span_notice("It's set to [scan_mode ? "copy" : "plant"]. Alt-click it to switch.")

/obj/item/forensics_spoofer/AltClick(mob/user)
	if(!user.is_holding(src))
		return ..()
	scan_mode = !scan_mode
	balloon_alert(user, "now [scan_mode ? "copying" : "planting"]")
	SStgui.update_uis(src)

// Stops the click before anything else happens, so it doesn't leave the user's own fingerprints.
/obj/item/forensics_spoofer/preattack(atom/target, mob/user, params)
	if(target.storage_datum || istype(target, /obj/structure/table) && user.a_intent != INTENT_HARM)
		return ..()
	if(!silent_mode)
		playsound(src, 'sound/machines/twobeep.ogg', 25, TRUE)
		user.visible_message(span_notice("[user] scans [target] with [src]."), ignored_mob = user)
	if(scan_mode)
		copy_evidence(target, user)
	else
		plant_evidence(target, user)
	SStgui.update_uis(src)
	return TRUE

/obj/item/forensics_spoofer/proc/copy_evidence(atom/target, mob/user)
	var/copied = 0
	for(var/print in target.forensics?.prints)
		if((print in stored_prints) || length(stored_prints) >= max_storage)
			continue
		stored_prints[print] = find_name_by_evidence("fingerprint", print) || "Unknown"
		copied++
	for(var/fiber in target.forensics?.fibers)
		if((fiber in fibers) || length(fibers) >= max_storage)
			continue
		fibers += fiber
		copied++
	target.balloon_alert(user, copied ? "copied [copied]" : "nothing new")

/obj/item/forensics_spoofer/proc/plant_evidence(atom/target, mob/user)
	if(!chosen_fiber && !chosen_fingerprint)
		balloon_alert(user, "nothing chosen!")
		return
	if(!COOLDOWN_FINISHED(src, tamper_cooldown))
		return
	target.forensics ||= new
	if(chosen_fiber)
		LAZYOR(target.forensics.fibers, chosen_fiber)
	else
		LAZYOR(target.forensics.prints, chosen_fingerprint)
	log_combat(user, target, "planted [chosen_fiber || "the fingerprint [chosen_fingerprint] ([stored_prints[chosen_fingerprint]])"] on", src)
	target.balloon_alert(user, "planted")
	COOLDOWN_START(src, tamper_cooldown, 1 SECONDS)

/obj/item/forensics_spoofer/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/forensics_spoofer/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForensicsSpoofer", name)
		ui.open()

/obj/item/forensics_spoofer/ui_data(mob/user)
	var/list/prints = list()
	for(var/print in stored_prints)
		prints += list(list("id" = print, "name" = html_decode(stored_prints[print])))
	return list(
		"scanmode" = scan_mode,
		"silent" = silent_mode,
		"fibers" = fibers,
		"fingerprints" = prints,
		"chosen" = chosen_fiber || chosen_fingerprint,
		"max_storage" = max_storage,
	)

/obj/item/forensics_spoofer/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/chosen = params["chosen"]
	switch(action)
		if("scanmode")
			scan_mode = !scan_mode
			return TRUE
		if("stealth")
			silent_mode = !silent_mode
			return TRUE
		if("choose")
			if(!istext(chosen))
				return FALSE
			chosen_fiber = (chosen in fibers) ? chosen : null
			chosen_fingerprint = (chosen in stored_prints) ? chosen : null
			return TRUE
		if("delete")
			fibers -= chosen
			stored_prints -= chosen
			if(chosen_fiber == chosen)
				chosen_fiber = null
			if(chosen_fingerprint == chosen)
				chosen_fingerprint = null
			return TRUE

/// Sold under the counter: shows up after pulsing the machine's contraband wire.
/obj/machinery/vending/cigarette
	contraband = list(/obj/item/forensics_spoofer = 1)
