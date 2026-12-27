// Destructive analyzer. Scanning keeps the item, deconstructing destroys it for points and insight. Mobs can only be scanned.
// Still called scanner so existing maps and boards work.

/obj/machinery/rnd/scanner
	name = "destructive analyzer"
	desc = "Scans items for research data, or destroys them to learn more."
	icon_state = "d_analyzer"
	circuit = /obj/item/circuitboard/machine/destructive_analyzer
	linkable = TRUE
	rnd_kind = "analyzer"
	var/busy = FALSE
	var/scan_time = 3 SECONDS
	/// Item inside
	var/obj/item/loaded
	/// Results of the last scan or deconstruction
	var/list/last_results = list()
	var/last_target_name

/obj/machinery/rnd/scanner/packed
	anchored = FALSE

/obj/machinery/rnd/scanner/Destroy()
	if(loaded)
		loaded.forceMove(drop_location())
		loaded = null
	return ..()

/obj/machinery/rnd/scanner/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == loaded)
		loaded = null
		update_appearance()

/obj/machinery/rnd/scanner/status_text()
	if(busy)
		return "working"
	if(loaded)
		return "holding [rnd_plain_text(loaded.name)]"
	return ..()

/obj/machinery/rnd/scanner/RefreshParts()
	. = ..()
	for(var/obj/item/stock_parts/scanning_module/module in component_parts)
		scan_time = max(1 SECONDS, 4 SECONDS - module.rating * 1 SECONDS)

/obj/machinery/rnd/scanner/update_icon_state()
	. = ..()
	if(busy)
		icon_state = "d_analyzer_process"
	else if(loaded)
		icon_state = "d_analyzer_l"
	else
		icon_state = "d_analyzer"

/obj/machinery/rnd/scanner/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/grab))
		var/obj/item/grab/grab = I
		if(grab.grabbed_thing)
			scan_mob(grab.grabbed_thing, user)
		return TRUE
	if(I.item_flags & ITEM_ABSTRACT)
		return ..()
	load_item(I, user)
	return TRUE

/obj/machinery/rnd/scanner/MouseDrop_T(atom/movable/dropping, mob/user, params)
	. = ..()
	if(!istype(dropping) || !isliving(user) || user.incapacitated())
		return
	if(!user.Adjacent(src) || !dropping.Adjacent(src))
		return
	if(isliving(dropping))
		scan_mob(dropping, user)
	else if(isitem(dropping) && !dropping.anchored)
		load_item(dropping, user)

/// Why it can't work right now, null if it can
/obj/machinery/rnd/scanner/proc/work_problem()
	if(!anchored)
		return "Not bolted down."
	if(!is_operational())
		return "No power."
	var/datum/rnd_techweb/web = get_techweb()
	if(!web)
		return "Unclaimed."
	if(!web.is_online())
		return "No R&D server running."
	if(busy)
		return "Busy."
	return null

/obj/machinery/rnd/scanner/proc/load_item(obj/item/item, mob/user)
	claim(user)
	if(loaded)
		balloon_alert(user, "already loaded")
		return FALSE
	if(busy)
		balloon_alert(user, "busy")
		return FALSE
	if(item.loc == user)
		if(!user.transferItemToLoc(item, src))
			return FALSE
	else if(!item.forceMove(src))
		return FALSE
	loaded = item
	update_appearance()
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/rnd/scanner/proc/eject_item(mob/user)
	if(!loaded || busy)
		return
	var/obj/item/item = loaded
	item.forceMove(drop_location())
	if(user && Adjacent(user))
		user.put_in_hands(item)

/// Scans a mob without harming it
/obj/machinery/rnd/scanner/proc/scan_mob(mob/living/target, mob/user)
	claim(user)
	var/problem = work_problem()
	if(problem)
		balloon_alert(user, problem)
		return FALSE
	busy = TRUE
	update_appearance()
	if(!do_after(user, scan_time, NONE, target, BUSY_ICON_GENERIC))
		busy = FALSE
		update_appearance()
		return FALSE
	busy = FALSE
	update_appearance()
	if(QDELETED(target) || QDELETED(src) || !target.Adjacent(src))
		return FALSE
	scan(target, user)
	return TRUE

/// Starts scanning or deconstructing the loaded item
/obj/machinery/rnd/scanner/proc/start_work(destroy, mob/user)
	var/problem = work_problem()
	if(problem || !loaded)
		if(user)
			balloon_alert(user, problem || "nothing loaded")
		return FALSE
	// Clients can still send this with the button disabled
	if(destroy && !rnd_item_value(loaded))
		if(user)
			balloon_alert(user, "no research value")
		return FALSE
	busy = TRUE
	update_appearance()
	addtimer(CALLBACK(src, PROC_REF(finish_work), loaded, destroy, user), scan_time)
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/rnd/scanner/proc/finish_work(obj/item/item, destroy, mob/user)
	busy = FALSE
	update_appearance()
	if(QDELETED(item) || item != loaded || work_problem())
		SStgui.update_uis(src)
		return
	if(destroy)
		deconstruct_loaded(user)
	else
		scan(item, user)

/// Last results, encoded for chat
/obj/machinery/rnd/scanner/proc/results_for_chat()
	var/list/lines = list()
	for(var/line in last_results)
		lines += html_encode(line)
	return jointext(lines, "<br>")

/// Scans something instantly
/obj/machinery/rnd/scanner/proc/scan(atom/target, mob/user)
	var/datum/rnd_techweb/web = get_techweb()
	if(!web)
		return list()
	last_results = web.scan_target(target)
	last_target_name = rnd_plain_text(target.name)
	playsound(src, 'sound/machines/ping.ogg', 25, FALSE)
	if(user)
		to_chat(user, span_notice("<b>[src]: [html_encode(last_target_name)]</b><br>[results_for_chat()]"))
	SStgui.update_uis(src)
	return last_results

/// Deconstructs the loaded item instantly
/obj/machinery/rnd/scanner/proc/deconstruct_loaded(mob/user)
	var/datum/rnd_techweb/web = get_techweb()
	if(!web || !loaded)
		return list()
	var/obj/item/item = loaded
	last_results = web.scan_target(item) + web.deconstruct_item(item)
	last_target_name = rnd_plain_text(item.name)
	if(user)
		log_game("[key_name(user)] deconstructed [item] ([item.type]) for [faction] research at [AREACOORD(src)].")
	loaded = null
	qdel(item)
	flick("d_analyzer_la", src)
	playsound(src, 'sound/machines/ping.ogg', 25, FALSE)
	if(user)
		to_chat(user, span_notice("<b>[src] took apart [html_encode(last_target_name)]:</b><br>[results_for_chat()]"))
	update_appearance()
	SStgui.update_uis(src)
	return last_results

/obj/machinery/rnd/scanner/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RndAnalyzer", name)
		ui.open()

/obj/machinery/rnd/scanner/ui_static_data(mob/user)
	var/list/static_data = get_rnd_registry().ui_static()
	return list("experiments" = static_data["experiments"])

/obj/machinery/rnd/scanner/ui_data(mob/user)
	var/datum/rnd_techweb/web = get_techweb()
	var/list/needed = list()
	var/list/progress = list()
	var/list/completed = list()
	if(web)
		var/datum/rnd_registry/registry = get_rnd_registry()
		for(var/id in registry.nodes)
			var/datum/rnd_node/node = registry.nodes[id]
			if(web.researched[id] || (node.hidden && !web.revealed[id]))
				continue
			for(var/experiment_id in node.experiment_ids)
				needed[experiment_id] = TRUE
		for(var/id in web.experiment_progress)
			progress[id] = length(web.experiment_progress[id])
		for(var/id in web.completed_experiments)
			completed += id
	var/list/item_data
	if(loaded)
		var/list/value = rnd_item_value(loaded)
		item_data = list(
			"name" = rnd_plain_text(loaded.name),
			"points" = value ? value[1] : 0,
			"new" = web ? !web.deconstructed_types["[loaded.type]"] : FALSE,
			"artifact" = (value && value[2]) ? GLOB.rnd_artifact_kinds[value[2]] : null,
		)
	return list(
		"problem" = busy ? null : work_problem(),
		"busy" = busy,
		"item" = item_data,
		"last_target" = last_target_name,
		"last_results" = last_results,
		"needed" = needed,
		"progress" = progress,
		"completed" = completed,
	)

/obj/machinery/rnd/scanner/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	return handle_action(action, params, usr)

/// Handles UI actions, split from ui_act for testing
/obj/machinery/rnd/scanner/handle_action(action, list/params, mob/user)
	switch(action)
		if("scan")
			start_work(FALSE, user)
			return TRUE
		if("deconstruct")
			if(rnd_is_rival(user, faction))
				balloon_alert(user, "wrong faction")
				return TRUE
			start_work(TRUE, user)
			return TRUE
		if("eject")
			eject_item(user)
			return TRUE
