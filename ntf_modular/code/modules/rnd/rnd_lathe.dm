/*
 * Lathes: the protolathe, circuit imprinter and exosuit fabricator.
 *
 * A lathe prints the designs its host knows (a console or server it's linked to, within
 * RND_LINK_RANGE tiles and in clear sight), from sheets of material put into it. It stops printing if
 * the link breaks: the host is moved out of sight, destroyed or loses power, or its faction has no
 * running server.
 */

/// Sheet type for each material.
GLOBAL_LIST_INIT(rnd_material_sheets, list(
	RND_MAT_METAL = /obj/item/stack/sheet/metal,
	RND_MAT_GLASS = /obj/item/stack/sheet/glass,
	RND_MAT_PLASTEEL = /obj/item/stack/sheet/plasteel,
	RND_MAT_PLASTIC = /obj/item/stack/sheet/mineral/plastic,
	RND_MAT_PHORON = /obj/item/stack/sheet/mineral/phoron,
	RND_MAT_SILVER = /obj/item/stack/sheet/mineral/silver,
	RND_MAT_GOLD = /obj/item/stack/sheet/mineral/gold,
	RND_MAT_URANIUM = /obj/item/stack/sheet/mineral/uranium,
	RND_MAT_DIAMOND = /obj/item/stack/sheet/mineral/diamond,
))

/// The material a sheet counts as, or null. Reinforced and phoron glass don't count as glass.
/proc/rnd_material_for_sheet(obj/item/stack/sheet/sheet)
	if(istype(sheet, /obj/item/stack/sheet/glass/reinforced) || istype(sheet, /obj/item/stack/sheet/glass/phoronglass) || istype(sheet, /obj/item/stack/sheet/glass/phoronrglass))
		return null
	for(var/material in GLOB.rnd_material_sheets)
		if(istype(sheet, GLOB.rnd_material_sheets[material]))
			return material
	return null

/obj/machinery/rnd/production
	name = "lathe"
	linkable = TRUE
	/// Which designs it can print (RND_BUILD_*).
	var/build_type = RND_BUILD_PROTOLATHE
	/// Material -> units stored.
	var/list/materials = list()
	/// Most material units it holds, all materials together.
	var/max_storage = 100 * RND_SHEET_UNITS
	/// Material cost multiplier (lower with better manipulators).
	var/cost_coeff = 1
	/// Print time multiplier (lower with better micro-lasers).
	var/time_coeff = 1
	/// Design ids waiting to print.
	var/list/queue = list()
	var/max_queue = 10
	var/busy = FALSE
	var/datum/rnd_design/printing
	var/print_timer
	/// Icon state while printing.
	var/busy_icon_state

/obj/machinery/rnd/production/Destroy()
	if(print_timer)
		deltimer(print_timer)
		print_timer = null
	if(!QDELETED(loc))
		for(var/material in materials)
			eject_material(material, INFINITY)
	return ..()

/obj/machinery/rnd/production/RefreshParts()
	. = ..()
	var/bins = 0
	var/bin_rating = 0
	var/manipulators = 0
	var/manipulator_rating = 0
	var/lasers = 0
	var/laser_rating = 0
	for(var/obj/item/stock_parts/part in component_parts)
		if(istype(part, /obj/item/stock_parts/matter_bin))
			bins++
			bin_rating += part.rating
		else if(istype(part, /obj/item/stock_parts/manipulator))
			manipulators++
			manipulator_rating += part.rating
		else if(istype(part, /obj/item/stock_parts/micro_laser))
			lasers++
			laser_rating += part.rating
	if(bins)
		max_storage = bin_rating * 50 * RND_SHEET_UNITS
	if(manipulators)
		cost_coeff = max(0.5, 1.1 - 0.1 * (manipulator_rating / manipulators))
	if(lasers)
		time_coeff = max(0.4, 1.2 - 0.2 * (laser_rating / lasers))

/obj/machinery/rnd/production/update_icon_state()
	. = ..()
	icon_state = (busy && busy_icon_state) ? busy_icon_state : initial(icon_state)

/obj/machinery/rnd/production/status_text()
	if(printing)
		return length(queue) ? "printing, [length(queue)] queued" : "printing"
	if(length(queue))
		return "[length(queue)] queued"
	return ..()

// --- Materials ---

/obj/machinery/rnd/production/proc/total_stored()
	. = 0
	for(var/material in materials)
		. += materials[material]

/// Puts in as many whole sheets as fit. Returns how many went in.
/obj/machinery/rnd/production/proc/insert_sheets(obj/item/stack/sheet/sheet, mob/user)
	var/material = rnd_material_for_sheet(sheet)
	if(!material)
		return 0
	var/sheets = min(sheet.get_amount(), round((max_storage - total_stored()) / RND_SHEET_UNITS))
	if(sheets <= 0)
		if(user)
			balloon_alert(user, "full")
		return 0
	if(!sheet.use(sheets))
		return 0
	materials[material] += sheets * RND_SHEET_UNITS
	if(user)
		balloon_alert(user, "added [sheets] [material]")
	SStgui.update_uis(src)
	return sheets

/// Ejects up to `sheets` whole sheets of a material. Returns how many came out.
/obj/machinery/rnd/production/proc/eject_material(material, sheets)
	material = rnd_param_text(material)
	if(!material)
		return 0
	var/sheet_type = GLOB.rnd_material_sheets[material]
	if(!sheet_type)
		return 0
	var/available = round(materials[material] / RND_SHEET_UNITS)
	var/amount = min(rnd_param_number(sheets, 0, INFINITY, 0), available)
	if(amount <= 0)
		return 0
	materials[material] -= amount * RND_SHEET_UNITS
	if(materials[material] <= 0)
		materials -= material
	var/obj/item/stack/sheet/sheet_path = sheet_type
	var/max_stack = initial(sheet_path.max_amount) || 50
	var/left = amount
	while(left > 0)
		var/chunk = min(left, max_stack)
		new sheet_type(drop_location(), chunk)
		left -= chunk
	SStgui.update_uis(src)
	return amount

/obj/machinery/rnd/production/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet) && user.a_intent != INTENT_HARM)
		if(!rnd_material_for_sheet(I))
			balloon_alert(user, "can't use that")
			return TRUE
		insert_sheets(I, user)
		return TRUE
	return ..()

// --- Printing ---

/// Material -> units this lathe needs for one of a design.
/obj/machinery/rnd/production/proc/design_cost(datum/rnd_design/design)
	. = list()
	for(var/material in design.materials)
		.[material] = round(design.materials[material] * cost_coeff)

/obj/machinery/rnd/production/proc/can_afford(datum/rnd_design/design)
	var/list/cost = design_cost(design)
	for(var/material in cost)
		if(materials[material] < cost[material])
			return FALSE
	return TRUE

/// TRUE if this lathe can print the design for its linked web.
/obj/machinery/rnd/production/proc/can_print(datum/rnd_design/design)
	if(!design || !(design.build_type & build_type))
		return FALSE
	var/datum/rnd_techweb/web = get_linked_techweb()
	if(!web)
		return FALSE
	return !!web.designs[design.id]

/// Queues `count` of a design. Returns text saying why it couldn't, or null.
/obj/machinery/rnd/production/proc/enqueue(design_id, count = 1)
	design_id = rnd_param_text(design_id)
	if(!design_id)
		return "This machine can't print that."
	var/datum/rnd_design/design = get_rnd_registry().designs[design_id]
	var/problem = link_problem()
	if(problem)
		return problem
	if(!can_print(design))
		return "This machine can't print that."
	count = rnd_param_number(count, 1, max_queue, 1)
	if(length(queue) + count > max_queue)
		return "The queue is full."
	for(var/i in 1 to count)
		queue += design_id
	start_next()
	return null

/// Starts the next queued design if idle.
/obj/machinery/rnd/production/proc/start_next()
	if(busy || !length(queue))
		return
	if(!anchored || !is_operational())
		return
	var/problem = link_problem()
	if(problem)
		balloon_alert_to_viewers("stopped: link lost")
		return
	var/datum/rnd_design/design = get_rnd_registry().designs[queue[1]]
	if(!can_print(design))
		queue.Cut(1, 2)
		start_next()
		return
	if(!can_afford(design))
		balloon_alert_to_viewers("not enough materials")
		return
	queue.Cut(1, 2)
	var/list/cost = design_cost(design)
	for(var/material in cost)
		materials[material] -= cost[material]
		if(materials[material] <= 0)
			materials -= material
	busy = TRUE
	printing = design
	use_power = ACTIVE_POWER_USE
	update_appearance()
	print_timer = addtimer(CALLBACK(src, PROC_REF(finish_print)), max(1, design.build_time * time_coeff), TIMER_STOPPABLE)
	SStgui.update_uis(src)

/obj/machinery/rnd/production/proc/finish_print()
	print_timer = null
	if(!printing)
		return
	new printing.build_path(drop_location())
	playsound(src, 'sound/machines/ping.ogg', 20, FALSE)
	printing = null
	busy = FALSE
	use_power = IDLE_POWER_USE
	update_appearance()
	SStgui.update_uis(src)
	start_next()

/obj/machinery/rnd/production/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	if(!linked_host)
		link_nearest()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RndLathe", name)
		ui.open()

/obj/machinery/rnd/production/ui_data(mob/user)
	var/list/available = list()
	var/datum/rnd_techweb/web = get_linked_techweb()
	if(web)
		var/datum/rnd_registry/design_registry = get_rnd_registry()
		for(var/id in web.designs)
			var/datum/rnd_design/design = design_registry.designs[id]
			if(!design || !(design.build_type & build_type))
				continue
			available += list(list(
				"id" = id,
				"name" = capitalize(design.name),
				"desc" = design.desc,
				"icon" = design.icon_key,
				"category" = design.category,
				"time" = round(design.build_time * time_coeff / 10, 0.1),
				"cost" = design_cost(design),
				"affordable" = can_afford(design),
			))
	var/list/stored = list()
	for(var/material in GLOB.rnd_material_sheets)
		stored += list(list(
			"id" = material,
			"amount" = materials[material] || 0,
			"sheets" = round((materials[material] || 0) / RND_SHEET_UNITS),
		))
	var/datum/rnd_registry/registry = get_rnd_registry()
	var/list/queued = list()
	for(var/id in queue)
		var/datum/rnd_design/queued_design = registry.designs[id]
		queued += queued_design ? capitalize(queued_design.name) : id
	return list(
		"name" = rnd_plain_text(name),
		"kind" = rnd_kind,
		"anchored" = anchored,
		"link_problem" = rnd_plain_text(link_problem()),
		"host" = rnd_plain_text(linked_host?.name),
		"available" = available,
		"materials" = stored,
		"stored" = total_stored(),
		"max_storage" = max_storage,
		"sheet_units" = RND_SHEET_UNITS,
		"queue" = queued,
		"max_queue" = max_queue,
		"printing" = printing ? capitalize(printing.name) : null,
		"cost_coeff" = cost_coeff,
	)

/obj/machinery/rnd/production/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	return handle_action(action, params, usr)

/// The lathe's UI actions, apart from the tgui checks (so tests can send them hostile input).
/obj/machinery/rnd/production/handle_action(action, list/params, mob/user)
	if(!islist(params))
		params = list()
	switch(action)
		if("print")
			var/problem = enqueue(params["id"], params["count"])
			if(problem)
				to_chat(user, span_warning(problem))
			return TRUE
		if("eject")
			var/sheets = params["sheets"] == "all" ? INFINITY : rnd_param_number(params["sheets"], 1, INFINITY, 1)
			eject_material(params["material"], sheets)
			return TRUE
		if("remove_queued")
			var/index = rnd_param_number(params["index"], 0, INFINITY, 0)
			if(index >= 1 && index <= length(queue))
				queue.Cut(index, index + 1)
			return TRUE
		if("clear_queue")
			queue.Cut()
			return TRUE
		if("link_nearest")
			if(!link_nearest())
				to_chat(user, span_warning("There's no R&D console or server within [RND_LINK_RANGE] tiles in sight."))
			return TRUE
		if("unlink")
			unlink()
			return TRUE

/obj/machinery/rnd/production/protolathe
	name = "protolathe"
	desc = "Prints prototype equipment from researched designs."
	icon_state = "protolathe"
	busy_icon_state = "protolathe_n"
	build_type = RND_BUILD_PROTOLATHE
	circuit = /obj/item/circuitboard/machine/protolathe
	rnd_kind = "protolathe"

/obj/machinery/rnd/production/protolathe/packed
	anchored = FALSE

/obj/machinery/rnd/production/circuit_imprinter
	name = "circuit imprinter"
	desc = "Prints circuit boards from researched designs."
	icon_state = "circuit_imprinter"
	busy_icon_state = "circuit_imprinter_ani"
	build_type = RND_BUILD_IMPRINTER
	circuit = /obj/item/circuitboard/machine/circuit_imprinter
	rnd_kind = "circuit_imprinter"

/obj/machinery/rnd/production/circuit_imprinter/packed
	anchored = FALSE

/obj/machinery/rnd/production/exofab
	name = "exosuit fabricator"
	desc = "Prints exosuit parts from researched designs."
	icon = 'icons/obj/robotics.dmi'
	icon_state = "fab-idle"
	// "fab-active" is only the moving top of the machine, so it goes on as an overlay.
	busy_icon_state = null
	build_type = RND_BUILD_MECHFAB
	max_storage = 200 * RND_SHEET_UNITS
	circuit = /obj/item/circuitboard/machine/mechfab
	rnd_kind = "exofab"

/obj/machinery/rnd/production/exofab/update_overlays()
	. = ..()
	if(busy)
		. += "fab-active"

/obj/machinery/rnd/production/exofab/packed
	anchored = FALSE
