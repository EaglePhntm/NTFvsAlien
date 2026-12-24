// The detective's evidence board, ported from tgstation: pin photos and papers to cases, and connect them with string.

#define MAX_BOARD_CASES 8
#define MAX_CASE_EVIDENCE 20
#define MAX_BOARD_ICON_NOTICES 5
#define BOARD_WIDTH 1180
#define BOARD_HEIGHT 3500
#define BOARD_PIN_OFFSET 15

#define EVIDENCE_TYPE_PHOTO "photo"
#define EVIDENCE_TYPE_PAPER "paper"

/// A photo or paper on an evidence board.
/datum/board_evidence
	var/name
	var/description
	var/evidence_type
	var/x = 0
	var/y = 0
	var/list/datum/board_evidence/connections = list()
	var/obj/item/item
	/// What the window shows: the photo as base64, or the paper's words.
	var/preview

/datum/board_evidence/New(name, description, obj/item/item)
	src.name = name
	src.description = description
	src.item = item
	if(istype(item, /obj/item/photo))
		var/obj/item/photo/photo = item
		evidence_type = EVIDENCE_TYPE_PHOTO
		preview = photo.picture?.picture_image ? icon2base64(photo.picture.picture_image) : null
	else
		var/obj/item/paper/paper = item
		var/static/regex/line_ends = regex("<br>|</li>|</h\[1-6\]>|<hr>", "gi")
		evidence_type = EVIDENCE_TYPE_PAPER
		preview = html_decode(copytext_char(GLOB.html_tags.Replace(line_ends.Replace(paper.info, "\n"), ""), 1, 400))

/datum/board_evidence/Destroy()
	for(var/datum/board_evidence/other as anything in connections)
		other.connections -= src
	connections = null
	item = null
	return ..()

/datum/board_case
	var/name
	var/color
	var/list/datum/board_evidence/evidence = list()

/datum/board_case/New(name, color)
	src.name = name
	src.color = color

/datum/board_case/Destroy()
	QDEL_LIST(evidence)
	return ..()

/obj/structure/evidence_board
	name = "evidence board"
	desc = "A board for linking evidence to crimes. Use a photo or paper on it to pin it up. A wrench takes it off the wall."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "nboard00"
	density = FALSE
	anchored = TRUE
	max_integrity = 150
	interaction_flags = INTERACT_OBJ_UI
	var/list/datum/board_case/cases = list()
	/// Index of the case being looked at.
	var/current_case = 1

/obj/structure/evidence_board/Destroy()
	QDEL_LIST(cases)
	for(var/obj/item/pinned in src)
		pinned.forceMove(drop_location())
	return ..()

/obj/structure/evidence_board/proc/get_current_case()
	return (current_case in 1 to length(cases)) ? cases[current_case] : null

/// Checked again after every prompt, since the user may have been away or down for a while.
/obj/structure/evidence_board/proc/can_change(mob/user)
	return !QDELETED(src) && !QDELETED(user) && user.Adjacent(src) && !user.incapacitated()

/obj/structure/evidence_board/update_icon_state()
	. = ..()
	var/datum/board_case/shown = get_current_case()
	icon_state = "nboard0[min(length(shown?.evidence), MAX_BOARD_ICON_NOTICES)]"

/obj/structure/evidence_board/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return
	if(!istype(I, /obj/item/paper) && !istype(I, /obj/item/photo))
		return
	if(!get_current_case())
		balloon_alert(user, "no cases yet")
		return TRUE
	if(length(get_current_case().evidence) >= MAX_CASE_EVIDENCE)
		balloon_alert(user, "no room")
		return TRUE
	var/new_name = tgui_input_text(user, "What is this evidence called?", name, html_decode(I.name), MAX_NAME_LEN)
	if(isnull(new_name))
		return TRUE
	var/new_desc = tgui_input_text(user, "Describe the evidence, or leave this empty.", name, max_length = 200)
	var/datum/board_case/shown = get_current_case()
	if(!can_change(user) || !user.is_holding(I) || !shown || length(shown.evidence) >= MAX_CASE_EVIDENCE)
		return TRUE
	if(!passes_ic_filter(html_decode("[new_name] [new_desc]"), user))
		return TRUE
	if(!user.transferItemToLoc(I, src))
		return TRUE
	var/datum/board_evidence/pinned = new(new_name || I.name, new_desc, I)
	// Next to each other instead of all on one pile.
	pinned.x = 20 + (length(shown.evidence) % 4) * 280
	pinned.y = 20 + round(length(shown.evidence) / 4) * 280
	shown.evidence += pinned
	to_chat(user, span_notice("You pin [I] to [src]."))
	update_appearance(UPDATE_ICON)
	SStgui.update_uis(src)
	return TRUE

/obj/structure/evidence_board/wrench_act(mob/user, obj/item/tool)
	balloon_alert(user, "taking it down...")
	if(!tool.use_tool(src, user, 4 SECONDS, volume = 50) || QDELETED(src))
		return TRUE
	new /obj/item/evidence_board(drop_location())
	qdel(src)
	return TRUE

/obj/structure/evidence_board/ui_state(mob/user)
	return GLOB.physical_state

/obj/structure/evidence_board/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "DetectiveBoard", name)
		ui.open()

/obj/structure/evidence_board/proc/get_pin_position(datum/board_evidence/pinned)
	return list("x" = pinned.x + BOARD_PIN_OFFSET, "y" = pinned.y + BOARD_PIN_OFFSET)

/obj/structure/evidence_board/ui_data(mob/user)
	var/list/all_cases = list()
	for(var/datum/board_case/case as anything in cases)
		var/list/all_evidence = list()
		var/list/strings = list()
		var/list/done = list()
		for(var/datum/board_evidence/pinned as anything in case.evidence)
			var/list/connected = list()
			for(var/datum/board_evidence/other as anything in pinned.connections)
				connected += REF(other)
				if(!(other in done))
					strings += list(list("color" = "red", "from" = get_pin_position(pinned), "to" = get_pin_position(other)))
			done += pinned
			all_evidence += list(list(
				"ref" = REF(pinned),
				"name" = html_decode(pinned.name),
				"description" = html_decode(pinned.description),
				"type" = pinned.evidence_type,
				"preview" = pinned.preview,
				"x" = pinned.x,
				"y" = pinned.y,
				"connections" = connected,
			))
		all_cases += list(list(
			"ref" = REF(case),
			"name" = html_decode(case.name),
			"color" = case.color,
			"evidences" = all_evidence,
			"connections" = strings,
		))
	return list("cases" = all_cases, "current_case" = current_case)

/obj/structure/evidence_board/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	if(action == "add_case")
		INVOKE_ASYNC(src, PROC_REF(add_case), user)
		return TRUE
	if(action == "set_case")
		current_case = round(clamp(clean_window_number(params["case"]) || 1, 1, max(length(cases), 1)))
		update_appearance(UPDATE_ICON)
		return TRUE

	var/datum/board_case/case = params["case_ref"] ? locate(params["case_ref"]) in cases : get_current_case()
	if(!case)
		return FALSE
	switch(action)
		if("remove_case")
			for(var/datum/board_evidence/pinned as anything in case.evidence.Copy())
				unpin(case, pinned)
			cases -= case
			qdel(case)
			current_case = clamp(length(cases), 1, MAX_BOARD_CASES)
			update_appearance(UPDATE_ICON)
			return TRUE
		if("rename_case")
			INVOKE_ASYNC(src, PROC_REF(rename_case), case, user)
			return TRUE
		if("add_connection")
			var/datum/board_evidence/from_evidence = locate(params["from_ref"]) in case.evidence
			var/datum/board_evidence/to_evidence = locate(params["to_ref"]) in case.evidence
			if(!from_evidence || !to_evidence || from_evidence == to_evidence)
				return FALSE
			from_evidence.connections |= to_evidence
			to_evidence.connections |= from_evidence
			return TRUE

	var/datum/board_evidence/pinned = locate(params["evidence_ref"]) in case.evidence
	if(!pinned)
		return FALSE
	switch(action)
		if("look_evidence")
			if(pinned.evidence_type == EVIDENCE_TYPE_PHOTO)
				var/obj/item/photo/photo = pinned.item
				photo.show(user)
			else
				pinned.item.examine(user)
			return TRUE
		if("remove_evidence")
			unpin(case, pinned, user)
			update_appearance(UPDATE_ICON)
			return TRUE
		if("set_evidence_cords")
			var/new_x = clean_window_number(params["rel_x"])
			var/new_y = clean_window_number(params["rel_y"])
			if(isnull(new_x) || isnull(new_y))
				return FALSE
			pinned.x = clamp(new_x, 0, BOARD_WIDTH)
			pinned.y = clamp(new_y, 0, BOARD_HEIGHT)
			return TRUE

/obj/structure/evidence_board/proc/unpin(datum/board_case/case, datum/board_evidence/pinned, mob/user)
	var/obj/item/item = pinned.item
	case.evidence -= pinned
	qdel(pinned)
	if(QDELETED(item) || item.loc != src)
		return
	item.forceMove(drop_location())
	user?.put_in_hands(item)

/obj/structure/evidence_board/proc/add_case(mob/user)
	if(length(cases) >= MAX_BOARD_CASES)
		balloon_alert(user, "no room")
		return
	var/new_name = tgui_input_text(user, "What is the case called?", name, max_length = MAX_NAME_LEN)
	if(!new_name || !passes_ic_filter(html_decode(new_name), user))
		return
	var/color = tgui_input_list(user, "What color is its tab?", name, list("red", "orange", "yellow", "green", "blue", "violet"))
	if(!color || !can_change(user) || length(cases) >= MAX_BOARD_CASES)
		return
	cases += new /datum/board_case(new_name, color)
	current_case = length(cases)
	update_appearance(UPDATE_ICON)
	SStgui.update_uis(src)

/obj/structure/evidence_board/proc/rename_case(datum/board_case/case, mob/user)
	var/new_name = tgui_input_text(user, "What is the case called?", name, html_decode(case.name), MAX_NAME_LEN)
	if(!new_name || QDELETED(case) || !can_change(user) || !passes_ic_filter(html_decode(new_name), user))
		return
	case.name = new_name
	SStgui.update_uis(src)

/// Goes on a wall.
/obj/item/evidence_board
	name = "folded evidence board"
	desc = "A board for linking evidence to crimes. Use it on a wall to hang it up."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "nboard00"
	w_class = WEIGHT_CLASS_NORMAL
	item_flags = NOBLUDGEON

/obj/item/evidence_board/preattack(atom/target, mob/user, params)
	if(!iswallturf(target))
		return ..()
	var/turf/spot = get_turf(user)
	var/direction = get_dir(spot, target)
	if(!(direction in GLOB.cardinals))
		balloon_alert(user, "stand in front of the wall")
		return TRUE
	if(locate(/obj/structure/evidence_board) in spot)
		balloon_alert(user, "one is already here")
		return TRUE
	INVOKE_ASYNC(src, PROC_REF(hang_up), spot, direction, target, user)
	return TRUE

/obj/item/evidence_board/proc/hang_up(turf/spot, direction, turf/wall, mob/user)
	if(!do_after(user, 3 SECONDS, NONE, wall, BUSY_ICON_BUILD) || (locate(/obj/structure/evidence_board) in spot))
		return
	if(QDELETED(src) || !user.is_holding(src) || !iswallturf(wall)) // Could have been hung up somewhere else by now.
		return
	var/obj/structure/evidence_board/board = new(spot)
	board.pixel_x = (direction & EAST) ? 28 : (direction & WEST) ? -28 : 0
	board.pixel_y = (direction & NORTH) ? 28 : (direction & SOUTH) ? -28 : 0
	board.add_fingerprint(user, "hung up")
	user.visible_message(span_notice("[user] hangs up [board]."), span_notice("You hang up [board]."))
	qdel(src)

#undef MAX_BOARD_CASES
#undef MAX_CASE_EVIDENCE
#undef MAX_BOARD_ICON_NOTICES
#undef BOARD_WIDTH
#undef BOARD_HEIGHT
#undef BOARD_PIN_OFFSET
#undef EVIDENCE_TYPE_PHOTO
#undef EVIDENCE_TYPE_PAPER
