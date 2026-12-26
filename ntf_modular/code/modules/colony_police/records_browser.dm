// The records window: the security and employment consoles and the wanted list tablet all use this.

#define RECORDS_MAX_TEXT 2000
#define RECORDS_MAX_REASON 200
#define RECORDS_MAX_LINE 80
#define RECORDS_MAX_COMMENTS 100
#define MAX_FINE 100
#define FINE_COOLDOWN "police_fine"

/// What each field of a record can be set to: "text", "long", "name", "number", or a list of choices.
GLOBAL_LIST_INIT(general_record_fields, list(
	"name" = "name",
	"id" = "text",
	"sex" = list("Male", "Female", "Other"),
	"age" = "number",
	"species" = "text",
	"fingerprint" = "text",
	"dna" = "text",
	"m_stat" = list("Stable", "*Watch*", "*Unstable*", "*Insane*"),
	"notes" = "long",
))
GLOBAL_LIST_INIT(security_record_fields, list(
	"mi_crim" = "text",
	"mi_crim_d" = "long",
	"ma_crim" = "text",
	"ma_crim_d" = "long",
	"notes" = "long",
))
GLOBAL_LIST_INIT(criminal_statuses, list(CRIMINAL_STATUS_NONE, CRIMINAL_STATUS_WANTED, CRIMINAL_STATUS_JAILED, CRIMINAL_STATUS_RELEASED))

/datum/records_browser
	/// The console or tablet this is on.
	var/obj/holder
	/// RECORDS_SECURITY or RECORDS_EMPLOYMENT.
	var/mode
	/// Tablets open on the wanted list, and can't delete everything.
	var/portable = FALSE
	/// The general record each user has open, by ref of the user.
	var/list/selected = list()
	var/printing = FALSE
	COOLDOWN_DECLARE(new_record_cooldown)

/// Whether the chat filter lets other players read this. Tells the user if it doesn't.
/proc/passes_ic_filter(text, mob/user)
	var/filter_result = is_ic_filtered(text)
	if(!filter_result)
		return TRUE
	to_chat(user, span_warning("That contains a word prohibited in IC chat! Consider reviewing the server rules."))
	SSblackbox.record_feedback(FEEDBACK_TALLY, "ic_blocked_words", 1, lowertext(config.ic_filter_regex.match))
	REPORT_CHAT_FILTER_TO_USER(user, filter_result)
	log_filter("IC", text, filter_result)
	return FALSE

/// Cleans up text a window sent, so it's safe to show to others. Returns null if it can't be used.
/proc/clean_window_text(text, max_length, mob/user)
	if(!istext(text))
		return null
	text = trim(text, max_length + 1)
	return passes_ic_filter(text, user) ? html_encode(text) : null

/// Turns what a window sent into a number, or null. JSON can hold NaN, which isn't equal to itself. It can also hold infinity, so limit the result.
/proc/clean_window_number(value)
	if(istext(value))
		value = text2num(value)
	return isnum(value) && value == value ? value : null

/datum/records_browser/New(obj/holder, mode, portable = FALSE)
	src.holder = holder
	src.mode = mode
	src.portable = portable

/datum/records_browser/Destroy()
	holder = null
	selected = null
	return ..()

/datum/records_browser/proc/open_window(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, holder, ui)
	if(ui)
		return
	ui = new(user, holder, "CrewRecords", holder.name)
	ui.open()

/// The security record of a general record, wherever its name was edited.
/proc/find_security_record(datum/data/record/general_record)
	return find_matching_record(GLOB.datacore.security, general_record)

/// The general record of someone's name, or null.
/proc/find_general_record_by_name(name)
	for(var/datum/data/record/record in GLOB.datacore.general)
		if(record.fields["name"] == name)
			return record

/datum/records_browser/proc/get_selected(mob/user)
	var/datum/data/record/record = selected[REF(user)]
	if(QDELETED(record) || !(record in GLOB.datacore.general))
		selected -= REF(user)
		return null
	return record

/// Records hold text that's already encoded for chat and paper. Windows encode it themselves.
/datum/records_browser/proc/plain(value)
	if(isnum(value))
		return value
	return istext(value) ? html_decode(replacetext(value, "<BR>", "\n")) : null

/datum/records_browser/proc/can_change_rank(mob/user)
	return issilicon(user) || is_faction_command_user(user)

/datum/records_browser/proc/get_static_data(mob/user)
	. = list()
	.["mode"] = mode
	.["portable"] = portable
	.["statuses"] = GLOB.criminal_statuses
	.["wanted_status"] = CRIMINAL_STATUS_WANTED
	.["max_fine"] = MAX_FINE
	.["choices"] = list("sex" = GLOB.general_record_fields["sex"], "m_stat" = GLOB.general_record_fields["m_stat"])
	var/list/ranks = list()
	if(can_change_rank(user))
		for(var/rank in SSjob.name_occupations)
			ranks += rank
	.["ranks"] = ranks

/datum/records_browser/proc/get_data(mob/user)
	. = list("authorized" = holder.allowed(user), "printing" = printing)
	if(!.["authorized"])
		return
	// Looked up once for the whole list, instead of searching for each person.
	var/list/security_records = list()
	for(var/datum/data/record/security_record in GLOB.datacore.security)
		security_records["[security_record.fields["id"]]|[security_record.fields["name"]]"] = security_record
	var/list/rows = list()
	for(var/datum/data/record/record in GLOB.datacore.general)
		var/datum/data/record/security_record = security_records["[record.fields["id"]]|[record.fields["name"]]"]
		var/status = mode == RECORDS_SECURITY ? security_record?.fields["criminal"] : null
		var/list/row = list(
			"ref" = REF(record),
			"name" = plain(record.fields["name"]),
			"id" = plain(record.fields["id"]),
			"rank" = plain(record.fields["rank"]),
			"fingerprint" = plain(record.fields["fingerprint"]),
			"dna" = plain(record.fields["dna"]),
			"status" = status,
			"on_file" = mode != RECORDS_SECURITY || !!security_record,
		)
		if(status == CRIMINAL_STATUS_WANTED)
			row["photo"] = get_record_photo_base64(record, "photo_front")
			row["reason"] = plain(security_record.fields["wanted_reason"])
			row["crimes"] = plain(security_record.fields["ma_crim"])
			row["minor_crimes"] = plain(security_record.fields["mi_crim"])
		rows += list(row)
	.["records"] = rows
	.["selected"] = get_selected_data(user)

/datum/records_browser/proc/get_selected_data(mob/user)
	var/datum/data/record/record = get_selected(user)
	if(!record)
		return null
	. = list("ref" = REF(record))
	for(var/field in list("name", "id", "sex", "age", "species", "rank", "squad", "fingerprint", "dna", "p_stat", "m_stat", "citizenship", "religion", "notes"))
		.[field] = plain(record.fields[field])
	.["photo_front"] = get_record_photo_base64(record, "photo_front")
	.["photo_side"] = get_record_photo_base64(record, "photo_side")
	if(mode == RECORDS_EMPLOYMENT)
		var/datum/data/record/medical = find_matching_record(GLOB.datacore.medical, record)
		if(medical)
			var/list/medical_data = list()
			for(var/field in list("b_type", "mi_dis", "mi_dis_d", "ma_dis", "ma_dis_d", "alg", "alg_d", "cdi", "cdi_d", "notes"))
				medical_data[field] = plain(medical.fields[field])
			.["medical"] = medical_data
		return
	var/datum/data/record/security_record = find_security_record(record)
	if(!security_record)
		return
	var/list/security_data = list("criminal" = security_record.fields["criminal"], "wanted_reason" = plain(security_record.fields["wanted_reason"]))
	for(var/field in GLOB.security_record_fields)
		security_data[field] = plain(security_record.fields[field])
	var/list/comments = list()
	var/counter = 1
	while(security_record.fields["com_[counter]"])
		var/comment = security_record.fields["com_[counter]"]
		if(comment != "<B>Deleted</B>")
			var/split = findtext(comment, "<BR>")
			comments += list(list(
				"index" = counter,
				"author" = plain(split ? copytext(comment, 1, split) : ""),
				"text" = plain(split ? copytext(comment, split + length("<BR>")) : comment),
			))
		counter++
	security_data["comments"] = comments
	.["security"] = security_data

/// Who to sign changes as.
/datum/records_browser/proc/signature(mob/user)
	var/obj/item/card/id/id = user.get_idcard()
	if(istype(id))
		return "[id.registered_name] ([id.assignment])"
	return user.name

/// Adds a note to the end of a security record's log. The oldest one goes if the log is full.
/proc/add_record_comment(datum/data/record/security_record, author, text)
	var/counter = 1
	while(security_record.fields["com_[counter]"])
		counter++
	if(counter > RECORDS_MAX_COMMENTS)
		for(var/i in 2 to RECORDS_MAX_COMMENTS)
			security_record.fields["com_[i - 1]"] = security_record.fields["com_[i]"]
		counter = RECORDS_MAX_COMMENTS
	security_record.fields["com_[counter]"] = "Made by [author] on [time2text(world.realtime, "DDD MMM DD hh:mm:ss")], [GAME_YEAR]<BR>[text]"

/proc/update_wanted_huds()
	for(var/mob/living/carbon/human/person in GLOB.human_mob_list)
		person.sec_hud_set_security_status()

/// Cleans up text typed into the window. Returns null if it isn't acceptable for this field.
/datum/records_browser/proc/clean_value(kind, value, mob/user)
	if(islist(kind))
		return (value in kind) ? value : null
	switch(kind)
		if("number")
			value = clean_window_number(value)
			return isnull(value) ? null : round(clamp(value, 0, 999))
		if("name") // reject_bad_name() would also take a list, and not clean what's in it.
			return istext(value) && passes_ic_filter(value, user) ? reject_bad_name(value, TRUE) : null
	value = clean_window_text(value, kind == "long" ? RECORDS_MAX_TEXT : RECORDS_MAX_LINE, user)
	return value == "" ? "None" : value

/datum/records_browser/proc/edit_field(datum/data/record/record, section, field, value, mob/user)
	var/datum/data/record/target = section == "security" ? find_security_record(record) : record
	if(!target || section == "security" && mode != RECORDS_SECURITY)
		return FALSE
	if(!istext(field)) // A number would pick a field by its place in the list.
		return FALSE
	if(section != "security" && field == "rank")
		if(!can_change_rank(user) || !(value in SSjob.name_occupations))
			return FALSE
	else
		var/kind = (section == "security" ? GLOB.security_record_fields : GLOB.general_record_fields)[field]
		if(!kind)
			return FALSE
		value = clean_value(kind, value, user)
		if(isnull(value))
			to_chat(user, span_warning("[holder] doesn't accept that."))
			return TRUE
	// Records are matched up by name and ID, so those have to change on all of them together.
	if(target == record && (field == "name" || field == "id"))
		var/list/linked = list(find_security_record(record), find_matching_record(GLOB.datacore.medical, record))
		for(var/datum/data/record/other in linked)
			other.fields[field] = value
	log_game("[key_name(user)] changed [field] on [record.fields["name"]]'s records from \"[target.fields[field]]\" to \"[value]\".")
	target.fields[field] = value
	if(field == "name" || field == "id")
		update_wanted_huds()
	return TRUE

/datum/records_browser/proc/set_status(datum/data/record/record, status, reason, mob/user)
	var/datum/data/record/security_record = find_security_record(record)
	if(!security_record || !(status in GLOB.criminal_statuses))
		return FALSE
	reason = clean_window_text(reason || "", RECORDS_MAX_REASON, user)
	if(isnull(reason))
		return FALSE
	security_record.fields["criminal"] = status
	security_record.fields["wanted_reason"] = status == CRIMINAL_STATUS_WANTED ? reason : null
	add_record_comment(security_record, signature(user), "Status set to [status == CRIMINAL_STATUS_WANTED ? "Wanted" : status].[reason ? " Reason: [reason]" : ""]")
	log_game("[key_name(user)] set [record.fields["name"]]'s criminal status to [status].")
	update_wanted_huds()
	return TRUE

/datum/records_browser/proc/handle_action(action, list/params, mob/user)
	if(!holder.allowed(user))
		return FALSE
	switch(action)
		if("select")
			var/datum/data/record/record = locate(params["ref"]) in GLOB.datacore.general
			if(!record)
				return FALSE
			selected[REF(user)] = record
			return TRUE
		if("deselect")
			selected -= REF(user)
			return TRUE
		if("new_record")
			if(!COOLDOWN_FINISHED(src, new_record_cooldown))
				return FALSE
			COOLDOWN_START(src, new_record_cooldown, 5 SECONDS)
			var/datum/data/record/created = CreateGeneralRecord()
			CreateSecurityRecord(created.fields["name"], created.fields["id"])
			log_game("[key_name(user)] made a new record.")
			selected[REF(user)] = created
			return TRUE
		if("purge_security")
			if(portable || mode != RECORDS_SECURITY)
				return FALSE
			log_game("[key_name(user)] deleted every security record.")
			for(var/datum/data/record/record in GLOB.datacore.security.Copy())
				GLOB.datacore.security -= record
				qdel(record)
			update_wanted_huds()
			return TRUE

	var/datum/data/record/record = get_selected(user)
	// Buttons say which record they're for, in case the window hadn't caught up yet.
	if(!record || params["ref"] != REF(record))
		return FALSE
	switch(action)
		if("edit")
			return edit_field(record, params["section"], params["field"], params["value"], user)
		if("photo")
			return update_photo(record, params["side"] == "side" ? "photo_side" : "photo_front", user)
		if("print")
			INVOKE_ASYNC(src, PROC_REF(print_record), record)
			return TRUE
		if("delete_all")
			if(portable)
				return FALSE
			log_game("[key_name(user)] deleted all of [record.fields["name"]]'s records.")
			var/datum/data/record/medical = find_matching_record(GLOB.datacore.medical, record)
			var/datum/data/record/security = find_security_record(record)
			GLOB.datacore.medical -= medical
			GLOB.datacore.security -= security
			GLOB.datacore.general -= record
			selected -= REF(user)
			qdel(medical)
			qdel(security)
			qdel(record)
			update_wanted_huds()
			return TRUE

	if(mode != RECORDS_SECURITY)
		return FALSE
	var/datum/data/record/security_record = find_security_record(record)
	switch(action)
		if("print_poster")
			if(security_record?.fields["criminal"] != CRIMINAL_STATUS_WANTED)
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(print_poster), record)
			return TRUE
		if("status")
			return set_status(record, params["status"], params["reason"], user)
		if("fine")
			return fine_person(record, clean_window_number(params["amount"]), params["reason"], user)
		if("add_comment")
			var/text = clean_window_text(params["text"], RECORDS_MAX_TEXT, user)
			if(!security_record || !text)
				return FALSE
			add_record_comment(security_record, signature(user), text)
			log_game("[key_name(user)] noted on [record.fields["name"]]'s security record: [text]")
			return TRUE
		if("delete_comment")
			var/key = "com_[text2num("[params["index"]]")]"
			if(!security_record?.fields[key])
				return FALSE
			log_game("[key_name(user)] deleted a note from [record.fields["name"]]'s security record: [security_record.fields[key]]")
			security_record.fields[key] = "<B>Deleted</B>"
			return TRUE
		if("new_security")
			if(security_record)
				return FALSE
			CreateSecurityRecord(record.fields["name"], record.fields["id"])
			return TRUE
		if("delete_security")
			if(!security_record)
				return FALSE
			log_game("[key_name(user)] deleted [record.fields["name"]]'s security record.")
			GLOB.datacore.security -= security_record
			qdel(security_record)
			selected -= REF(user)
			update_wanted_huds()
			return TRUE

/// Takes a fine out of the bank account of someone nearby, and pays it into the security fund of the user's faction.
/datum/records_browser/proc/fine_person(datum/data/record/record, amount, reason, mob/living/user)
	var/datum/data/record/security_record = find_security_record(record)
	if(!security_record || !isliving(user) || isnull(amount) || amount < 1)
		return FALSE
	amount = round(min(amount, MAX_FINE))
	reason = clean_window_text(reason || "", RECORDS_MAX_REASON, user)
	if(isnull(reason))
		return FALSE
	var/mob/living/carbon/human/offender
	for(var/mob/living/carbon/human/person in cheap_get_humans_near(holder, 7))
		if(person != user && person.stat != DEAD && person.real_name == record.fields["name"] && line_of_sight(user, person))
			offender = person
			break
	if(!offender)
		to_chat(user, span_warning("They have to be here for you to fine them."))
		return FALSE
	if(TIMER_COOLDOWN_RUNNING(offender, FINE_COOLDOWN))
		to_chat(user, span_warning("[offender] was fined less than a minute ago."))
		return FALSE
	if(!transfer_between_accounts(get_or_create_account(offender), get_department_fund(user.faction, "Security"), amount, "Fine[reason ? ": [reason]" : ""]", holder.name))
		to_chat(user, span_warning("The payment didn't go through. [offender] may not have [amount]c."))
		return FALSE
	TIMER_COOLDOWN_START(offender, FINE_COOLDOWN, 1 MINUTES)
	playsound(holder, 'sound/machines/twobeep.ogg', 25, TRUE)
	to_chat(offender, span_warning("[user] fined you [amount]c.[reason ? " Reason: [reason]" : ""]"))
	to_chat(user, span_notice("You fined [offender] [amount]c. It goes into the security fund."))
	add_record_comment(security_record, signature(user), "Fined [amount]c.[reason ? " Reason: [reason]" : ""]")
	log_game("[key_name(user)] fined [key_name(offender)] [amount]c.")
	return TRUE

/// Uses a photo the user is holding.
/datum/records_browser/proc/update_photo(datum/data/record/record, field, mob/user)
	var/obj/item/photo/photo = user.get_active_held_item()
	if(!istype(photo))
		photo = user.get_inactive_held_item()
	if(!istype(photo) || !photo.picture?.picture_image)
		to_chat(user, span_warning("Hold the new photo in your hand first."))
		return FALSE
	record.fields[field] = new /obj/item/photo(null, photo.picture)
	return TRUE

/// Makes printing noises for a bit. Returns TRUE if there's still something to print afterwards.
/datum/records_browser/proc/wait_for_printer(datum/data/record/record)
	if(printing)
		return FALSE
	printing = TRUE
	playsound(holder, 'sound/machines/twobeep.ogg', 25, TRUE)
	sleep(3 SECONDS)
	if(QDELETED(src))
		return FALSE
	printing = FALSE
	return !QDELETED(record)

/datum/records_browser/proc/print_poster(datum/data/record/record)
	if(!wait_for_printer(record))
		return
	var/datum/data/record/security_record = find_security_record(record)
	if(security_record?.fields["criminal"] != CRIMINAL_STATUS_WANTED) // Changed while it was printing.
		SStgui.update_uis(holder)
		return
	var/obj/item/photo/photo = get_record_photo(record, "photo_front")
	new /obj/item/contraband/poster/wanted(get_turf(holder), 1, record.fields["name"], security_record.fields["wanted_reason"], photo?.picture?.picture_image)

/datum/records_browser/proc/print_record(datum/data/record/record)
	if(!wait_for_printer(record))
		return
	var/obj/item/paper/paper = new(get_turf(holder))
	paper.name = "[mode == RECORDS_SECURITY ? "Security" : "Employment"] Record ([record.fields["name"]])"
	paper.info = "<center><b>[mode == RECORDS_SECURITY ? "Security" : "Employment"] Record</b></center><br>\
		Name: [record.fields["name"]]<br>ID: [record.fields["id"]]<br>Rank: [record.fields["rank"]]<br>Sex: [record.fields["sex"]]<br>Age: [record.fields["age"]]<br>\
		Fingerprint: [record.fields["fingerprint"]]<br>DNA: [record.fields["dna"]]<br>Physical Status: [record.fields["p_stat"]]<br>Mental Status: [record.fields["m_stat"]]<br>"
	if(mode == RECORDS_EMPLOYMENT)
		paper.info += "Employment/Skills Summary:<br>[replacetext(record.fields["notes"], "\n", "<br>")]<br>"
	else
		var/datum/data/record/security_record = find_security_record(record)
		if(security_record)
			paper.info += "<br><center><b>Security Data</b></center><br>Criminal Status: [security_record.fields["criminal"]]<br>\
				Minor Crimes: [security_record.fields["mi_crim"]]<br>Details: [security_record.fields["mi_crim_d"]]<br>\
				Major Crimes: [security_record.fields["ma_crim"]]<br>Details: [security_record.fields["ma_crim_d"]]<br>\
				Important Notes: [replacetext(security_record.fields["notes"], "\n", "<br>")]<br><br><center><b>Comments/Log</b></center><br>"
			var/counter = 1
			while(security_record.fields["com_[counter]"])
				paper.info += "[security_record.fields["com_[counter]"]]<br>"
				counter++
	paper.update_icon()
	SStgui.update_uis(holder)

/// What an EMP near a records console does to the security records.
/proc/scramble_security_records(severity)
	for(var/datum/data/record/record in GLOB.datacore.security.Copy())
		if(prob(10 / severity))
			switch(rand(1, 6))
				if(1)
					record.fields["name"] = GLOB.namepool[/datum/namepool].get_random_name(pick(MALE, FEMALE))
				if(2)
					record.fields["sex"] = pick("Male", "Female")
				if(3)
					record.fields["age"] = rand(5, 85)
				if(4)
					record.fields["criminal"] = pick(GLOB.criminal_statuses)
				if(5)
					record.fields["p_stat"] = pick("*Unconcious*", "Active", "Physically Unfit")
				if(6)
					record.fields["m_stat"] = pick("*Insane*", "*Unstable*", "*Watch*", "Stable")
		else if(prob(1))
			GLOB.datacore.security -= record
			qdel(record)
	update_wanted_huds()

/// The wanted list, in a pocket. Reads and edits the same records as the security console.
/obj/item/wanted_tablet
	name = "wanted list tablet"
	desc = "Shows who is wanted, and edits security records. Use it on someone to open their record."
	icon = 'ntf_modular/icons/colony_police.dmi'
	icon_state = "tablet_off"
	equip_slot_flags = ITEM_SLOT_POCKET
	w_class = WEIGHT_CLASS_SMALL
	item_flags = NOBLUDGEON
	interaction_flags = INTERACT_MACHINE_TGUI
	req_one_access = list(ACCESS_MARINE_BRIG, ACCESS_ICC_SECURITY)
	var/datum/records_browser/browser

/obj/item/wanted_tablet/Initialize(mapload)
	. = ..()
	browser = new(src, RECORDS_SECURITY, TRUE)

/obj/item/wanted_tablet/Destroy()
	QDEL_NULL(browser)
	return ..()

/obj/item/wanted_tablet/preattack(atom/target, mob/user, params)
	if(!ishuman(target) || target == user)
		return ..()
	if(!allowed(user))
		balloon_alert(user, "access denied")
		return TRUE
	var/mob/living/carbon/human/person = target
	// Goes by what they look like and what their ID says, the same as the security HUD.
	var/obj/item/card/id/id = person.get_idcard()
	var/datum/data/record/record = find_general_record_by_name(id?.registered_name || person.name)
	if(!record)
		balloon_alert(user, "no record found")
		return TRUE
	browser.selected[REF(user)] = record
	ui_interact(user)
	return TRUE

/obj/item/wanted_tablet/ui_state(mob/user)
	return GLOB.inventory_state

/obj/item/wanted_tablet/ui_interact(mob/user, datum/tgui/ui)
	browser.open_window(user, ui)
	update_appearance(UPDATE_ICON_STATE)

// Called just before the window is taken off the list of open ones.
/obj/item/wanted_tablet/ui_close(mob/user)
	. = ..()
	for(var/datum/tgui/ui as anything in open_uis)
		if(!ui.closing)
			return
	icon_state = "tablet_off"

/// Flipped open while someone has its window up.
/obj/item/wanted_tablet/update_icon_state()
	. = ..()
	icon_state = length(open_uis) ? "tablet" : "tablet_off"

/obj/item/wanted_tablet/ui_static_data(mob/user)
	return browser.get_static_data(user)

/obj/item/wanted_tablet/ui_data(mob/user)
	return browser.get_data(user)

/obj/item/wanted_tablet/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	return browser.handle_action(action, params, ui.user)

#undef RECORDS_MAX_TEXT
#undef RECORDS_MAX_REASON
#undef RECORDS_MAX_LINE
#undef RECORDS_MAX_COMMENTS
#undef MAX_FINE
#undef FINE_COOLDOWN
