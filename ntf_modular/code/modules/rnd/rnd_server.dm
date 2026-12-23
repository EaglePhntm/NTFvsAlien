/*
 * R&D server: makes research points and keeps its faction's techweb online.
 *
 * - It has a backup battery. If its area loses power it keeps running on the battery for about five
 *   minutes, then shuts down. It recharges when main power is back.
 * - An EMP knocks it offline for a while.
 * - Nothing is lost when it shuts down or is destroyed: research is kept by the faction (see
 *   /datum/rnd_techweb). Copy it to a data disk to carry it elsewhere.
 * - It has a disk slot: copy everything known onto a disk, or load a disk's research into the web.
 * - Lathes in sight can be linked to it, like a console.
 */
/obj/machinery/rnd/server
	name = "R&D server"
	desc = "Holds and crunches the faction's research data. It has a backup battery for power cuts."
	icon_state = "server"
	idle_power_usage = 400
	machine_max_charge = 120000
	machine_current_charge = 120000
	circuit = /obj/item/circuitboard/machine/rdserver
	/// Whether it's set to make points.
	var/research_enabled = TRUE
	/// Point multiplier from its scanning module.
	var/points_multiplier = 1
	/// Offline until this time after an EMP.
	var/emp_offline_until = 0
	var/obj/item/disk/rnd_data/disk
	var/list/obj/machinery/rnd/linked_machines = list()

/obj/machinery/rnd/server/packed
	anchored = FALSE

/obj/machinery/rnd/server/Initialize(mapload)
	. = ..()
	if(faction)
		join_web()
	START_PROCESSING(SSmachines, src)
	update_appearance()

/obj/machinery/rnd/server/Destroy()
	STOP_PROCESSING(SSmachines, src)
	leave_web()
	for(var/obj/machinery/rnd/machine AS in linked_machines.Copy())
		machine.unlink()
	if(disk)
		disk.forceMove(drop_location())
		disk = null
	return ..()

/obj/machinery/rnd/server/set_faction(new_faction)
	leave_web()
	. = ..()
	join_web()

/obj/machinery/rnd/server/proc/join_web()
	var/datum/rnd_techweb/web = get_techweb()
	if(web)
		web.servers |= src

/obj/machinery/rnd/server/proc/leave_web()
	var/datum/rnd_techweb/web = get_techweb()
	if(web)
		web.servers -= src

/obj/machinery/rnd/server/RefreshParts()
	. = ..()
	var/best = 1
	for(var/obj/item/stock_parts/scanning_module/module in component_parts)
		best = max(best, module.rating)
	points_multiplier = best

/// Mains power, apart from the battery.
/obj/machinery/rnd/server/proc/has_mains_power()
	return powered(power_channel)

/obj/machinery/rnd/server/proc/on_battery()
	return !has_mains_power() && machine_current_charge > 0

/// TRUE if it's making points and keeping the web online.
/obj/machinery/rnd/server/proc/is_generating()
	if(!faction || !anchored || !research_enabled)
		return FALSE
	if(world.time < emp_offline_until)
		return FALSE
	return is_operational()

/// The base machine code only notices a lost area, not a flat battery. Shut down when both are gone.
/obj/machinery/rnd/server/proc/check_power_state()
	var/was_off = machine_stat & NOPOWER
	if(!has_mains_power() && machine_current_charge <= 0)
		machine_stat |= NOPOWER
	else
		machine_stat &= ~NOPOWER
	if(was_off != (machine_stat & NOPOWER))
		var/datum/rnd_techweb/web = get_techweb()
		web?.log_event(was_off ? "[name] is back online." : "[name] lost power and shut down.")
		update_appearance()

/obj/machinery/rnd/server/process(seconds_per_tick)
	check_power_state()
	if(!is_generating())
		return
	var/datum/rnd_techweb/web = get_techweb()
	var/generating = 0
	for(var/obj/machinery/rnd/server/server AS in web.servers)
		if(server.is_generating())
			generating++
	// Each running server adds its share of the web's total rate.
	web.add_points(web.point_rate() / max(generating, 1) * seconds_per_tick)

/obj/machinery/rnd/server/power_change()
	. = ..()
	check_power_state()

/obj/machinery/rnd/server/emp_act(severity)
	. = ..()
	emp_offline_until = max(emp_offline_until, world.time + (60 SECONDS / max(severity, 1)))
	machine_current_charge = max(0, machine_current_charge - machine_max_charge / (2 * max(severity, 1)))
	get_techweb()?.log_event("[name] was hit by an electromagnetic pulse.")
	update_appearance()

/obj/machinery/rnd/server/update_icon_state()
	. = ..()
	if(machine_stat & (NOPOWER|BROKEN))
		icon_state = "server-nopower"
	else if(is_generating())
		icon_state = "server-on"
	else
		icon_state = "server-off"

/obj/machinery/rnd/server/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/disk/rnd_data))
		if(disk)
			balloon_alert(user, "already has a disk")
			return TRUE
		if(!user.transferItemToLoc(I, src))
			return TRUE
		disk = I
		balloon_alert(user, "disk inserted")
		SStgui.update_uis(src)
		return TRUE
	return ..()

/obj/machinery/rnd/server/is_rnd_host()
	return TRUE

/obj/machinery/rnd/server/rnd_host_techweb()
	return get_techweb()

/obj/machinery/rnd/server/rnd_host_machines()
	return linked_machines

/obj/machinery/rnd/server/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "RndServer", name)
		ui.open()

/obj/machinery/rnd/server/ui_data(mob/user)
	var/datum/rnd_techweb/web = get_techweb()
	return list(
		"name" = rnd_plain_text(name),
		"faction" = faction,
		"anchored" = anchored,
		"research_enabled" = research_enabled,
		"generating" = is_generating(),
		"mains_power" = has_mains_power(),
		"battery" = machine_max_charge ? round(100 * machine_current_charge / machine_max_charge) : 0,
		"emp_seconds" = max(0, round((emp_offline_until - world.time) / 10)),
		"multiplier" = points_multiplier,
		"web" = web ? list(
			"points" = round(web.points),
			"rate" = web.point_rate() * 60,
			"online" = web.is_online(),
			"servers" = length(web.servers),
			"researched" = length(web.researched),
			"designs" = length(web.designs),
			"log" = web.research_log,
		) : null,
		"disk" = disk ? list(
			"name" = rnd_plain_text(disk.name),
			"nodes" = length(disk.stored_nodes),
			"designs" = length(disk.stored_designs),
			"source" = disk.source_faction,
		) : null,
		"machines" = rnd_machine_ui_list(src),
	)

/obj/machinery/rnd/server/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	return handle_action(action, params, usr)

/// The server's UI actions, apart from the tgui checks (so tests can send them hostile input).
/obj/machinery/rnd/server/handle_action(action, list/params, mob/user)
	if(!islist(params))
		params = list()
	var/datum/rnd_techweb/web = get_techweb()
	switch(action)
		if("toggle_research")
			if(rnd_is_rival(user, faction))
				to_chat(user, span_warning("[src] doesn't take orders from [user.faction]."))
				return TRUE
			research_enabled = !research_enabled
			web?.log_event("[name] [research_enabled ? "started" : "stopped"] research ([user.real_name]).")
			update_appearance()
			return TRUE
		if("eject_disk")
			if(!disk)
				return TRUE
			disk.forceMove(drop_location())
			if(Adjacent(user))
				user.put_in_hands(disk)
			disk = null
			return TRUE
		if("copy_to_disk")
			if(!disk || !web)
				return TRUE
			if(!is_generating())
				to_chat(user, span_warning("[src] has to be running to copy its data."))
				return TRUE
			web.copy_to_disk(disk)
			balloon_alert_to_viewers("data copied")
			return TRUE
		if("load_from_disk")
			if(!disk || !web)
				return TRUE
			if(!is_generating())
				to_chat(user, span_warning("[src] has to be running to load data."))
				return TRUE
			var/list/loaded = web.load_from_disk(disk)
			balloon_alert_to_viewers("loaded [loaded[1]] research, [loaded[2]] designs")
			return TRUE
		if("link_nearby")
			var/linked = rnd_link_nearby(src)
			balloon_alert(user, "linked [linked] machine\s")
			return TRUE
		if("unlink")
			return rnd_unlink_by_ref(src, params["ref"])
