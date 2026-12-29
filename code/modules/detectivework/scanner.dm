// The scan log shared by the handheld forensic scanner and the forensic computer.

#define MAX_FORENSIC_SCANS 30
#define FORENSIC_SCAN_RANGE 8

/datum/forensic_scan
	var/id
	var/name
	var/area_name
	var/time
	var/is_person = FALSE
	/// A person's own fingerprint and DNA, as opposed to what was found on them.
	var/own_print
	var/own_dna
	var/list/prints = list()
	var/list/fibers = list()
	/// DNA hash => blood type
	var/list/blood = list()
	/// Reagent name => units
	var/list/reagents = list()
	/// What an ID card opens.
	var/list/access = list()
	/// A gun's serial number, and who it's on file for.
	var/serial
	var/serial_owner

/datum/forensic_log
	/// The scanner or computer this belongs to.
	var/obj/holder
	var/list/datum/forensic_scan/scans = list()
	/// How many reports it has printed.
	var/reports = 0
	COOLDOWN_DECLARE(print_cooldown)

/datum/forensic_log/New(obj/holder)
	src.holder = holder

/datum/forensic_log/Destroy()
	holder = null
	scans = null
	return ..()

/// Reads the evidence on something and adds it to the log.
/datum/forensic_log/proc/scan(atom/target, mob/user)
	var/obj/item/evidencebag/bag = target
	if(istype(bag) && bag.stored_item) // No need to take it out first.
		target = bag.stored_item
	var/datum/forensic_scan/scan = new
	scan.id = REF(scan)
	scan.name = target.name
	scan.area_name = get_area_name(target)
	scan.time = worldtime2text()
	var/list/sources = list(target)
	if(ishuman(target))
		var/mob/living/carbon/human/person = target
		scan.is_person = TRUE
		scan.own_dna = person.get_dna_hash()
		if(!person.hides_fingerprints())
			scan.own_print = person.get_fingerprint()
		sources += list(person.gloves, person.shoes, person.wear_suit, person.w_uniform)
	else if(isturf(target))
		for(var/obj/effect/decal/cleanable/stain in target)
			sources += stain
	for(var/atom/source in sources)
		if(!source.forensics)
			continue
		if(source.forensics.prints)
			scan.prints |= source.forensics.prints
		if(source.forensics.fibers)
			scan.fibers |= source.forensics.fibers
		for(var/dna in source.forensics.blood)
			scan.blood[dna] = source.forensics.blood[dna]
	if(!ismob(target))
		for(var/datum/reagent/contained as anything in target.reagents?.reagent_list)
			scan.reagents[contained.name] += round(contained.volume, 0.1)
			if(istype(contained, /datum/reagent/blood) && contained.data?["blood_DNA"])
				scan.blood[contained.data["blood_DNA"]] = contained.data["blood_type"] || "unknown"
	if(istype(target, /obj/item/card/id))
		var/obj/item/card/id/card = target
		for(var/access in card.access)
			var/description = get_access_desc(access)
			if(description)
				scan.access |= description
	if(isgun(target))
		var/obj/item/weapon/gun/gun = target
		scan.serial = gun.get_serial() || "Filed off"
		scan.serial_owner = gun.get_registered_owner()
	if(scan.is_person) // Their own traces are listed separately. The insides of their gloves can't be seen while they're worn.
		var/mob/living/carbon/human/person = target
		scan.prints -= person.get_fingerprint()
		scan.blood -= scan.own_dna
	scans.Insert(1, scan)
	if(length(scans) > MAX_FORENSIC_SCANS)
		scans.Cut(MAX_FORENSIC_SCANS + 1)
	SStgui.update_uis(holder)
	return scan

/// The name on the record with this fingerprint or DNA, or null.
/proc/find_name_by_evidence(field, hash)
	if(!hash)
		return null
	for(var/datum/data/record/record in GLOB.datacore.general)
		if(record.fields[field] == hash)
			return record.fields["name"]

/datum/forensic_log/proc/get_data()
	. = list("scans" = list(), "reports" = reports)
	for(var/datum/forensic_scan/scan in scans)
		var/list/prints = list()
		for(var/print in scan.prints)
			prints += list(list("hash" = print, "match" = find_name_by_evidence("fingerprint", print)))
		var/list/fibers = list()
		for(var/fiber in scan.fibers)
			fibers += html_decode(fiber)
		var/list/blood = list()
		for(var/dna in scan.blood)
			blood += list(list("hash" = dna, "type" = scan.blood[dna], "match" = find_name_by_evidence("dna", dna)))
		.["scans"] += list(list(
			"id" = scan.id,
			"name" = html_decode(format_text(scan.name)),
			"area" = scan.area_name,
			"time" = scan.time,
			"is_person" = scan.is_person,
			"own_print" = scan.own_print,
			"own_print_match" = find_name_by_evidence("fingerprint", scan.own_print),
			"own_dna" = scan.own_dna,
			"own_dna_match" = find_name_by_evidence("dna", scan.own_dna),
			"prints" = prints,
			"fibers" = fibers,
			"blood" = blood,
			"reagents" = scan.reagents,
			"access" = scan.access,
			"serial" = scan.serial,
			"serial_owner" = scan.serial_owner,
		))

/datum/forensic_log/proc/handle_action(action, list/params, mob/user)
	var/datum/forensic_scan/scan
	for(var/datum/forensic_scan/candidate in scans)
		if(candidate.id == params["id"])
			scan = candidate
	switch(action)
		if("print")
			if(!scan || !COOLDOWN_FINISHED(src, print_cooldown))
				return FALSE
			COOLDOWN_START(src, print_cooldown, 3 SECONDS)
			print_report(list(scan), user)
			return TRUE
		if("print_all")
			if(!length(scans) || !COOLDOWN_FINISHED(src, print_cooldown))
				return FALSE
			COOLDOWN_START(src, print_cooldown, 3 SECONDS)
			print_report(scans, user)
			return TRUE
		if("delete")
			scans -= scan
			return TRUE
		if("clear")
			scans.Cut()
			return TRUE

/datum/forensic_log/proc/evidence_line(field, hash, extra)
	var/match = find_name_by_evidence(field, hash)
	return "<li>[hash][extra]<br><i>[match ? "Matches the records of [match]." : "No match in the records."]</i></li>"

/datum/forensic_log/proc/print_report(list/datum/forensic_scan/included, mob/user)
	reports++
	var/list/text = list("<center><b>Forensic Report FR-[reports]</b></center>")
	for(var/datum/forensic_scan/scan as anything in included)
		text += "<hr>[describe_scan(scan)]"
	text += "<hr><h3>Notes</h3><span class=\"paper_field\"></span><br>"
	var/obj/item/paper/report = new(get_turf(holder))
	report.name = "forensic report FR-[reports][length(included) == 1 ? " - [included[1].name]" : ""]"
	report.info = text.Join()
	report.fields = 1
	report.updateinfolinks()
	report.update_icon()
	playsound(holder, 'sound/machines/twobeep.ogg', 25, TRUE)
	if(holder.loc == user)
		user.put_in_hands(report)

/datum/forensic_log/proc/describe_scan(datum/forensic_scan/scan)
	var/list/text = list("<b>Subject:</b> [scan.name]<br><b>Location:</b> [scan.area_name]<br><b>Time:</b> [scan.time]<br>")
	if(scan.is_person)
		text += "<h3>The subject's own</h3><ul>"
		text += scan.own_print ? evidence_line("fingerprint", scan.own_print, " (fingerprint)") : "<li>Fingerprint could not be read.</li>"
		text += scan.own_dna ? evidence_line("dna", scan.own_dna, " (DNA)") : "<li>No DNA.</li>"
		text += "</ul>"
	text += "<h3>Fingerprints found</h3>"
	if(length(scan.prints))
		text += "<ul>"
		for(var/print in scan.prints)
			text += evidence_line("fingerprint", print)
		text += "</ul>"
	else
		text += "None.<br>"
	text += "<h3>Blood found</h3>"
	if(length(scan.blood))
		text += "<ul>"
		for(var/dna in scan.blood)
			text += evidence_line("dna", dna, " (type [scan.blood[dna]])")
		text += "</ul>"
	else
		text += "None.<br>"
	text += "<h3>Fibers found</h3>"
	text += length(scan.fibers) ? "<ul><li>[scan.fibers.Join("</li><li>")]</li></ul>" : "None.<br>"
	if(length(scan.reagents))
		text += "<h3>Contents</h3><ul>"
		for(var/reagent in scan.reagents)
			text += "<li>[reagent]: [scan.reagents[reagent]] units</li>"
		text += "</ul>"
	if(scan.serial)
		text += "<h3>Serial number</h3>[scan.serial]<br><i>[scan.serial_owner ? "Bought by [scan.serial_owner]." : "Not on file."]</i><br>"
	if(length(scan.access))
		text += "<h3>ID access</h3>[english_list(scan.access)]<br>"
	return text.Join()

/obj/item/detective_scanner
	name = "forensic scanner"
	desc = "Finds fingerprints, fibers and blood on things and people, and compares them to the records. Click something up to 8 tiles away to scan it, or use it in hand to see the results."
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
	var/datum/forensic_log/log

/obj/item/detective_scanner/Initialize(mapload)
	. = ..()
	log = new(src)

/obj/item/detective_scanner/Destroy()
	QDEL_NULL(log)
	return ..()

/obj/item/detective_scanner/preattack(atom/target, mob/user, params)
	// Can still be put away, or loaded into the forensic computer.
	if(target.storage_datum || istype(target, /obj/machinery/computer/forensic_scanning) || istype(target, /obj/structure/table))
		return ..()
	INVOKE_ASYNC(src, PROC_REF(scan), target, user)
	return TRUE

/// Also works from a distance, so nobody has to walk through a crime scene.
/obj/item/detective_scanner/afterattack(atom/target, mob/user, has_proximity, click_parameters)
	. = ..()
	if(has_proximity || !can_scan(target, user))
		return
	INVOKE_ASYNC(src, PROC_REF(scan), target, user)

/obj/item/detective_scanner/proc/can_scan(atom/target, mob/user)
	return get_dist(user, target) <= FORENSIC_SCAN_RANGE && ((target in view(FORENSIC_SCAN_RANGE, user)) || (target in user.GetAllContents()))

/obj/item/detective_scanner/examine(mob/user)
	. = ..()
	if(length(log.scans))
		. += span_notice("Alt-click it to clear its [length(log.scans)] scan\s.")

/obj/item/detective_scanner/AltClick(mob/user)
	if(!user.is_holding(src))
		return ..()
	if(!length(log.scans))
		balloon_alert(user, "no scans")
		return
	log.scans.Cut()
	SStgui.update_uis(src)
	balloon_alert(user, "scans cleared")

/obj/item/detective_scanner/proc/scan(atom/target, mob/user)
	if(LAZYACCESS(user.do_actions, target))
		return
	user.visible_message(span_notice("[user] scans [target] with [src]."), span_notice("You start scanning [target]..."))
	if(!do_after(user, 2 SECONDS, TRUE, target, BUSY_ICON_GENERIC) || !can_scan(target, user))
		return
	var/datum/forensic_scan/result = log.scan(target, user)
	flick("forensic2", src)
	playsound(src, 'sound/machines/twobeep.ogg', 25, TRUE)
	to_chat(user, span_notice("Found [length(result.prints)] fingerprint\s, [length(result.fibers)] fiber\s and blood from [length(result.blood)] source\s on [target]."))
	if(result.is_person && !result.own_print)
		to_chat(user, span_warning("[target]'s own fingerprints can't be read. They may be wearing gloves."))
	ui_interact(user)

/obj/item/detective_scanner/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/detective_scanner/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForensicScanner", name)
		ui.open()

/obj/item/detective_scanner/ui_data(mob/user)
	return log.get_data()

/obj/item/detective_scanner/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	return log.handle_action(action, params, ui.user)

/// Fingerprint gear for a crime scene, in one box.
/obj/item/storage/box/forensics
	name = "crime scene kit"
	desc = "Evidence bags, police tape, clean gloves and a forensic scanner."
	icon = 'ntf_modular/icons/colony_police.dmi'
	icon_state = "forensics_kit"
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/box/forensics

/// Fits in a backpack, unlike most boxes, so it only takes detective work gear.
/datum/storage/box/forensics
	storage_slots = 7
	max_w_class = WEIGHT_CLASS_NORMAL

/datum/storage/box/forensics/New(atom/parent)
	. = ..()
	set_holdable(list(
		/obj/item/detective_scanner,
		/obj/item/evidencebag,
		/obj/item/clothing/gloves/latex,
		/obj/item/tool/taperoll,
		/obj/item/f_card,
		/obj/item/taperecorder,
		/obj/item/camera,
		/obj/item/photo,
		/obj/item/paper,
	))

/obj/item/storage/box/forensics/PopulateContents()
	new /obj/item/detective_scanner(src)
	new /obj/item/clothing/gloves/latex(src)
	new /obj/item/tool/taperoll/police(src)
	for(var/i in 1 to 4)
		new /obj/item/evidencebag(src)

#undef MAX_FORENSIC_SCANS
#undef FORENSIC_SCAN_RANGE
