/*
 * R&D console: the hub of a research network.
 *
 * Its screen has a dashboard and pages for the tech tree, known designs, the servers, settings, and
 * every machine linked to it (protolathe, circuit imprinter, exosuit fabricator, destructive
 * analyzer). Those machine pages run the machine from the console, the same as standing at it.
 * Each viewer gets live data only for the machine page they have open.
 */
/obj/machinery/computer/rnd_console
	name = "R&D console"
	desc = "The hub of a research network: research, and control of the machines linked to it."
	screen_overlay = "rdcomp"
	circuit = /obj/item/circuitboard/computer/rnd_console
	interaction_flags = INTERACT_MACHINE_TGUI
	/// Faction whose techweb this uses. Null until someone uses it.
	faction = null
	var/list/obj/machinery/rnd/linked_machines = list()
	/// Viewer's REF -> REF of the linked machine whose page they have open.
	var/list/viewing = list()

/obj/machinery/computer/rnd_console/packed
	anchored = FALSE

/obj/machinery/computer/rnd_console/Destroy()
	for(var/obj/machinery/rnd/machine AS in linked_machines.Copy())
		machine.unlink()
	viewing = null
	return ..()

/obj/machinery/computer/rnd_console/examine(mob/user)
	. = ..()
	. += span_notice(faction ? "It belongs to [faction]." : "It doesn't belong to anyone yet. Use it to claim it for your side.")

/obj/machinery/computer/rnd_console/wrench_act(mob/living/user, obj/item/I)
	playsound(loc, 'sound/items/ratchet.ogg', 25, TRUE)
	setAnchored(!anchored)
	balloon_alert(user, anchored ? "bolted down" : "unbolted")
	return TRUE

/obj/machinery/computer/rnd_console/proc/get_techweb()
	RETURN_TYPE(/datum/rnd_techweb)
	return get_rnd_techweb(faction)

/obj/machinery/computer/rnd_console/is_rnd_host()
	return TRUE

/obj/machinery/computer/rnd_console/rnd_host_techweb()
	return get_techweb()

/obj/machinery/computer/rnd_console/rnd_host_machines()
	return linked_machines

/// A linked machine by its REF, or null. Only linked machines can be found.
/obj/machinery/computer/rnd_console/proc/linked_machine(ref)
	ref = rnd_param_text(ref)
	if(!ref)
		return null
	return locate(ref) in linked_machines

/obj/machinery/computer/rnd_console/ui_interact(mob/user, datum/tgui/ui)
	if(!faction && user.faction && !isobserver(user))
		faction = user.faction
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RndConsole", name)
		ui.open()

/obj/machinery/computer/rnd_console/ui_close(mob/user)
	. = ..()
	viewing -= REF(user)

/obj/machinery/computer/rnd_console/ui_static_data(mob/user)
	return get_rnd_registry().ui_static()

/obj/machinery/computer/rnd_console/ui_data(mob/user)
	var/datum/rnd_techweb/web = get_techweb()
	. = web ? web.get_ui_data() : list("faction" = null, "online" = FALSE, "points" = 0, "rate" = 0)
	.["is_rival"] = rnd_is_rival(user, faction)
	.["machines"] = rnd_machine_ui_list(src)
	var/list/servers = list()
	if(web)
		for(var/obj/machinery/rnd/server/server AS in web.servers)
			servers += list(list(
				"name" = rnd_plain_text(server.name),
				"area" = rnd_plain_text(get_area_name(server, TRUE)),
				"generating" = server.is_generating(),
				"mains" = server.has_mains_power(),
				"battery" = server.machine_max_charge ? round(100 * server.machine_current_charge / server.machine_max_charge) : 0,
			))
	.["servers"] = servers
	var/obj/machinery/rnd/machine = linked_machine(viewing[REF(user)])
	if(machine)
		var/list/page = machine.ui_data(user)
		page["ref"] = REF(machine)
		page["kind"] = machine.rnd_kind
		.["page_machine"] = page

/obj/machinery/computer/rnd_console/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	return handle_action(action, params, usr)

/// The console's UI actions, apart from the tgui checks (so tests can send them hostile input).
/obj/machinery/computer/rnd_console/proc/handle_action(action, list/params, mob/user)
	if(!islist(params))
		params = list()
	var/datum/rnd_techweb/web = get_techweb()
	switch(action)
		if("research")
			if(!web)
				return TRUE
			if(rnd_is_rival(user, faction))
				to_chat(user, span_warning("[src] doesn't take orders from [user.faction]."))
				return TRUE
			// Screens use public ids; hidden techs are only known as "unknown_N".
			var/id = get_rnd_registry().real_id(rnd_param_text(params["id"]))
			if(!id)
				return TRUE
			var/list/blockers = web.research_blockers(id)
			if(length(blockers))
				to_chat(user, span_warning(jointext(blockers, " ")))
				return TRUE
			if(web.research_node(id, user))
				var/datum/rnd_node/node = get_rnd_registry().nodes[id]
				playsound(src, 'sound/machines/ping.ogg', 30, FALSE)
				balloon_alert_to_viewers("researched [node.name]")
			return TRUE
		if("link_nearby")
			var/linked = rnd_link_nearby(src)
			balloon_alert(user, "linked [linked] machine\s")
			return TRUE
		if("unlink")
			return rnd_unlink_by_ref(src, params["ref"])
		if("view_machine")
			// Which machine page this viewer has open; null to close it.
			var/obj/machinery/rnd/machine = linked_machine(params["ref"])
			if(machine)
				viewing[REF(user)] = REF(machine)
			else
				viewing -= REF(user)
			return TRUE
		if("machine_act")
			// Runs an action on a linked machine, as if at the machine.
			var/obj/machinery/rnd/machine = linked_machine(params["ref"])
			var/machine_action = rnd_param_text(params["op"])
			if(!machine || !machine_action)
				return TRUE
			var/problem = machine.link_problem()
			if(problem)
				to_chat(user, span_warning("[machine]: [problem]"))
				return TRUE
			machine.handle_action(machine_action, params, user)
			return TRUE
