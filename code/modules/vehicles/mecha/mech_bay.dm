/obj/machinery/mech_bay_recharge_port
	name = "mech bay power port"
	desc = "This port recharges a mech's internal power cell."
	density = TRUE
	dir = EAST
	icon = 'icons/mecha/mech_bay.dmi'
	icon_state = "recharge_port"
	/// Optional status console. The port can charge without one.
	var/obj/machinery/computer/mech_bay_power_console/recharge_console
	/// Power units supplied per second.
	var/recharge_power = 100

/obj/machinery/mech_bay_recharge_port/Initialize(mapload)
	. = ..()
	start_processing()

/obj/machinery/mech_bay_recharge_port/Destroy()
	if(recharge_console?.recharge_port == src)
		recharge_console.recharge_port = null
		recharge_console.update_appearance(UPDATE_OVERLAYS)
	recharge_console = null
	return ..()

/// Resolve the tile at the time of use. The mech, port or floor may have moved or changed.
/obj/machinery/mech_bay_recharge_port/proc/docked_mech()
	var/turf/pad = get_step(src, dir)
	if(!pad)
		return
	var/obj/vehicle/sealed/mecha/mech = locate() in pad
	if(!QDELETED(mech))
		return mech

/obj/machinery/mech_bay_recharge_port/RefreshParts()
	. = ..()
	var/total_rating = 0
	for(var/obj/item/stock_parts/capacitor/cap in component_parts)
		total_rating += cap.rating
	recharge_power = total_rating * 12.5

/obj/machinery/mech_bay_recharge_port/examine(mob/user)
	. = ..()
	if(in_range(user, src) || isobserver(user))
		. += span_notice("The status display reads: Recharge power <b>[siunit(recharge_power, "W", 1)]</b>.")

/obj/machinery/mech_bay_recharge_port/process(delta_time)
	var/obj/vehicle/sealed/mecha/mech = docked_mech()
	var/obj/item/cell/cell = mech?.cell
	if(is_operational() && !QDELETED(cell) && cell.charge < cell.maxcharge)
		var/delta = min(recharge_power * delta_time, cell.maxcharge - cell.charge)
		if(delta > 0 && mech.give_power(delta))
			use_power(delta + active_power_usage)
	if(recharge_console && (recharge_console.screen_overlay == "recharge_comp_on") != (!QDELETED(cell) && cell.is_fully_charged()))
		recharge_console.update_appearance(UPDATE_OVERLAYS)

/obj/machinery/mech_bay_recharge_port/attackby(obj/item/I, mob/user, params)
	if(default_change_direction_wrench(user, I))
		return

	if(default_deconstruction_crowbar(I))
		return
	return ..()

/obj/machinery/computer/mech_bay_power_console
	name = "mech bay power control console"
	desc = "Displays the status of mechs connected to the recharge station."
	icon = 'icons/obj/machines/computer.dmi'
	icon_state = "computer"
	screen_overlay = "recharge_comp"
	broken_icon = "computer_yellow_broken"
	light_color = LIGHT_COLOR_PINK
	/// The port monitored by this console.
	var/obj/machinery/mech_bay_recharge_port/recharge_port

/obj/machinery/computer/mech_bay_power_console/Initialize(mapload)
	. = ..()
	reconnect()

/obj/machinery/computer/mech_bay_power_console/Destroy()
	if (recharge_port?.recharge_console == src)
		recharge_port.recharge_console = null
	return ..()

/// A single readout works for both an adjacent technician and a pilot reaching out.
/obj/machinery/computer/mech_bay_power_console/interact(mob/user)
	if(!recharge_port)
		reconnect()
	if(!recharge_port)
		to_chat(user, span_warning("No power port linked. A recharge floor alone cannot charge a mech."))
		return TRUE
	if(!recharge_port.is_operational())
		to_chat(user, span_warning("The linked power port is offline."))
		return TRUE
	var/obj/vehicle/sealed/mecha/mech = recharge_port.docked_mech()
	if(!mech)
		to_chat(user, span_notice("No mech in front of the linked power port."))
		return TRUE
	var/obj/item/cell/cell = mech.cell
	var/charge = QDELETED(cell) ? "no cell" : "[cell.charge] / [cell.maxcharge]"
	to_chat(user, span_notice("[mech], integrity [mech.obj_integrity] / [mech.max_integrity], power [charge]."))
	return TRUE

///Checks for nearby recharge ports to link to
/obj/machinery/computer/mech_bay_power_console/proc/reconnect()
	if(recharge_port)
		return
	recharge_port = locate(/obj/machinery/mech_bay_recharge_port) in range(1, src)
	if(!recharge_port)
		for(var/direction in GLOB.cardinals)
			var/turf/target = get_step(src, direction)
			target = get_step(target, direction)
			recharge_port = locate(/obj/machinery/mech_bay_recharge_port) in target
			if(recharge_port)
				break
	if(!recharge_port)
		return
	if(!recharge_port.recharge_console)
		recharge_port.recharge_console = src
	else
		recharge_port = null

/obj/machinery/computer/mech_bay_power_console/update_overlays()
	screen_overlay = initial(screen_overlay)

	var/obj/vehicle/sealed/mecha/recharging_mech = recharge_port?.docked_mech()
	if(recharging_mech?.cell?.is_fully_charged())
		screen_overlay = "[screen_overlay]_on"

	return ..()
