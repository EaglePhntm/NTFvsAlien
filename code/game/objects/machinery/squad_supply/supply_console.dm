#define MAX_SUPPLY_DROPS 4
#define MAX_SUPPLY_DROP_OFFSET 5

/obj/machinery/computer/supplydrop_console
	name = "supply drop console"
	desc = "used by shipside staff to issue supply drops to squad beacons"
	icon_state = "supplydrop"
	screen_overlay = "supplydrop_screen"
	interaction_flags = INTERACT_MACHINE_TGUI
	circuit = /obj/item/circuitboard/computer/supplydrop
	faction = FACTION_TERRAGOV
	///Time between two supply drops
	var/launch_cooldown = 15 SECONDS
	///The beacon we will send the supplies
	var/datum/supply_beacon/supply_beacon = null
	///The linked supply pad of this console
	var/obj/structure/supply_drop/supply_pad
	///The content sent
	var/list/supplies = list()
	///X offset of the drop, relative to the supply beacon loc
	var/x_offset = 0
	///Y offset of the drop, relative to the supply beacon loc
	var/y_offset = 0
	///Manually entered X coordinate for a direct drop
	var/drop_x = 0
	///Manually entered Y coordinate for a direct drop
	var/drop_y = 0
	///Manually entered ground Z level for a direct drop, 0 means the first ground level
	var/drop_z = 0
	COOLDOWN_DECLARE(next_fire)

/obj/machinery/computer/supplydrop_console/som
	faction = FACTION_SOM

/obj/machinery/computer/supplydrop_console/Initialize(mapload)
	. = ..()
	drop_x = round(world.maxx / 2)
	drop_y = round(world.maxy / 2)
	RegisterSignal(SSdcs, COMSIG_GLOB_SUPPLY_BEACON_CREATED, PROC_REF(ping_beacon))
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/supplydrop_console/LateInitialize()
	. = ..()
	for(var/obj/structure/supply_drop/_supply_pad AS in GLOB.supply_pad_list)
		if(_supply_pad.faction == faction)
			supply_pad = _supply_pad
			return

/// Used to notify of a new beacon target
/obj/machinery/computer/supplydrop_console/proc/ping_beacon()
	SIGNAL_HANDLER
	playsound(src,'sound/machines/terminal_prompt_confirm.ogg', 50, TRUE)

/obj/machinery/computer/supplydrop_console/Destroy()
	if(supply_beacon)
		UnregisterSignal(supply_beacon, COMSIG_QDELETING)
	supply_beacon = null
	supply_pad = null
	return ..()

/obj/machinery/computer/supplydrop_console/ui_interact(mob/user, datum/tgui/ui)
	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if (!ui)
		ui = new(user, src, "SupplyDropConsole", name)
		ui.open()


/obj/machinery/computer/supplydrop_console/ui_data(mob/user)
	. = ..()
	.["launch_cooldown"] = launch_cooldown
	.["current_beacon"] = list(
		"name" = supply_beacon?.name,
		"x_coords" = supply_beacon?.drop_location?.x,
		"y_coords" = supply_beacon?.drop_location?.y
	)
	.["drop_x"] = drop_x
	.["drop_y"] = drop_y
	.["drop_z"] = drop_z || get_ground_z()
	.["ground_z_levels"] = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	.["max_x"] = world.maxx
	.["max_y"] = world.maxy
	.["max_offset"] = MAX_SUPPLY_DROP_OFFSET
	.["supplies_count"] = length(supplies)
	.["next_fire"] = COOLDOWN_TIMELEFT(src, next_fire)
	.["x_offset"] = x_offset
	.["y_offset"] = y_offset


/obj/machinery/computer/supplydrop_console/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/new_x
	var/new_y
	var/new_z
	var/turf/land_turf

	switch(action)
		if("select_beacon")
			var/list/beacon_list = GLOB.supply_beacon.Copy()
			for(var/beacon_name in beacon_list)
				var/datum/supply_beacon/beacon = beacon_list[beacon_name]
				if(!is_ground_level(beacon.drop_location?.z))
					beacon_list -= beacon_name
					continue
				if(beacon.faction != faction)
					beacon_list -= beacon_name
					continue
			var/datum/supply_beacon/supply_beacon_choice = beacon_list[tgui_input_list(ui.user, "Select the beacon to send supplies", "Beacon choice", beacon_list)]
			if(!istype(supply_beacon_choice))
				return
			if(supply_beacon)
				UnregisterSignal(supply_beacon, COMSIG_QDELETING)
			supply_beacon = supply_beacon_choice
			RegisterSignal(supply_beacon, COMSIG_QDELETING, PROC_REF(clean_supply_beacon))
			refresh_pad()
		if("set_x")
			new_x = text2num(params["set_x"])
			if(!isnum(new_x))
				return
			x_offset = clamp(round(new_x), -MAX_SUPPLY_DROP_OFFSET, MAX_SUPPLY_DROP_OFFSET)

		if("set_y")
			new_y = text2num(params["set_y"])
			if(!isnum(new_y))
				return
			y_offset = clamp(round(new_y), -MAX_SUPPLY_DROP_OFFSET, MAX_SUPPLY_DROP_OFFSET)

		if("set_drop_x")
			new_x = text2num(params["set_drop_x"])
			if(!isnum(new_x))
				return
			drop_x = clamp(round(new_x), 1, world.maxx)

		if("set_drop_y")
			new_y = text2num(params["set_drop_y"])
			if(!isnum(new_y))
				return
			drop_y = clamp(round(new_y), 1, world.maxy)

		if("set_drop_z")
			new_z = text2num(params["set_drop_z"])
			if(!isnum(new_z) || !(round(new_z) in SSmapping.levels_by_trait(ZTRAIT_GROUND)))
				return
			drop_z = round(new_z)

		if("refresh_pad")
			refresh_pad()

		if("send_beacon")
			if(!can_fire_supplydrop(usr))
				return

			if(!supply_beacon || QDELETED(supply_beacon))
				to_chat(usr, "[icon2html(src, usr)] [span_warning("There was an issue with that beacon. Check it's still active.")]")
				return

			land_turf = get_beacon_drop_turf()
			if(!is_valid_drop_turf(land_turf))
				to_chat(usr, "[icon2html(src, usr)] [span_warning("The [supply_beacon.name]'s landing zone appears to be obstructed or out of bounds.")]")
				return

			send_supplydrop(land_turf)

		if("send_coords")
			if(!can_fire_supplydrop(usr))
				return

			land_turf = get_coordinate_drop_turf()
			if(!is_valid_drop_turf(land_turf))
				to_chat(usr, "[icon2html(src, usr)] [span_warning("The entered landing zone appears to be obstructed or out of bounds.")]")
				return

			send_supplydrop(land_turf)

///Shared checks before launching a supply drop
/obj/machinery/computer/supplydrop_console/proc/can_fire_supplydrop(mob/user)
	if(!COOLDOWN_FINISHED(src, next_fire))
		return FALSE
	refresh_pad()
	if(!length(supplies))
		to_chat(user, "[icon2html(src, user)] [span_warning("There wasn't any supplies found on the squads supply pad. Double check the pad.")]")
		return FALSE
	return TRUE

///The first ground z-level of the current map
/obj/machinery/computer/supplydrop_console/proc/get_ground_z()
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	return length(ground_levels) ? ground_levels[1] : 0

///Landing turf for a beacon drop, including the entered X/Y offsets
/obj/machinery/computer/supplydrop_console/proc/get_beacon_drop_turf()
	if(!supply_beacon || QDELETED(supply_beacon))
		return null
	var/turf/beacon_turf = get_turf(supply_beacon.drop_location)
	if(!beacon_turf)
		return null
	return locate(
		beacon_turf.x + clamp(round(x_offset), -MAX_SUPPLY_DROP_OFFSET, MAX_SUPPLY_DROP_OFFSET),
		beacon_turf.y + clamp(round(y_offset), -MAX_SUPPLY_DROP_OFFSET, MAX_SUPPLY_DROP_OFFSET),
		beacon_turf.z
	)

///Landing turf for a direct coordinate drop
/obj/machinery/computer/supplydrop_console/proc/get_coordinate_drop_turf()
	var/target_z = drop_z || get_ground_z()
	if(!is_ground_level(target_z))
		return null
	return locate(round(drop_x), round(drop_y), target_z)

///Supplies can only land on clear ground turfs
/obj/machinery/computer/supplydrop_console/proc/is_valid_drop_turf(turf/land_turf)
	return istype(land_turf) && is_ground_level(land_turf.z) && !isspaceturf(land_turf) && !land_turf.density

///Clean up the supply beacon var
/obj/machinery/computer/supplydrop_console/proc/clean_supply_beacon()
	SIGNAL_HANDLER
	supply_beacon = null
	refresh_pad()

///Look for the content on the supply pad
/obj/machinery/computer/supplydrop_console/proc/refresh_pad()
	supplies = list()
	if(!supply_pad)
		return
	for(var/obj/C in supply_pad.loc)
		if(is_type_in_typecache(C, GLOB.supply_drops) && !C.anchored) //Can only send vendors, crates, unmanned vehicles and large crates
			supplies.Add(C)
		if(length(supplies) >= MAX_SUPPLY_DROPS)
			break

///Start the supply drop process
/obj/machinery/computer/supplydrop_console/proc/send_supplydrop(turf/land_turf)
	if(!is_valid_drop_turf(land_turf))
		stack_trace("Trying to send a supply drop to an invalid turf")
		return

	if(!length(supplies) || length(supplies) > MAX_SUPPLY_DROPS)
		stack_trace("Trying to send a supply drop with an invalid amount of items [length(supplies)]")
		return

	if(!supply_pad)
		stack_trace("Trying to send a supply drop without a supply pad")
		return

	COOLDOWN_START(src, next_fire, launch_cooldown)
	supply_pad.visible_message(span_boldnotice("The supply drop is now loading into the launch tube! Stand by!"))
	supply_pad.visible_message(span_warning("\The [supply_pad] whirrs as it beings to load the supply drop into a bluespace launch tube. Stand clear!"))
	for(var/obj/C in supplies)
		C.anchored = TRUE //to avoid accidental pushes
	playsound(supply_pad.loc, 'sound/effects/bamf.ogg', 50, TRUE)
	visible_message("[icon2html(supply_pad, viewers(supply_pad))] [span_boldnotice("The [supply_pad.name] begins to beep!")]")
	addtimer(CALLBACK(src, PROC_REF(fire_supplydrop), supplies, land_turf), 10 SECONDS)

///Make the supplies teleport
/obj/machinery/computer/supplydrop_console/proc/fire_supplydrop(list/supplies, turf/land_turf)
	for(var/obj/C in supplies)
		if(QDELETED(C))
			supplies.Remove(C)
			continue
		C.anchored = FALSE //We need to un-anchor the crate after we're finished, even if it fails to send
		if(C.loc != supply_pad.loc) //Crate no longer on pad somehow, abort.
			supplies.Remove(C)

	if(!is_valid_drop_turf(land_turf))
		visible_message("[icon2html(supply_pad, viewers(supply_pad))] [span_warning("Launch aborted! Landing zone is obstructed or out of bounds.")]")
		return

	if(!length(supplies))
		visible_message("[icon2html(supply_pad, viewers(supply_pad))] [span_warning("Launch aborted! No deployable object detected on the drop pad.")]")
		return

	playsound(supply_pad.loc,'sound/effects/bamf.ogg', 50, TRUE)
	playsound(land_turf, 'sound/items/fultext_deploy.ogg', 30, TRUE)
	var/image/chute_cables = image('icons/effects/32x64.dmi', src, "chute_cables_static")
	chute_cables.pixel_y -= 12
	var/image/chute_canvas = image('icons/effects/64x64.dmi', src, "chute_animated")
	chute_canvas.pixel_x -= 16
	chute_canvas.pixel_y += 16
	var/list/anim_overlays = list(chute_cables, chute_canvas)
	for(var/obj/supply in supplies)
		supply.forceMove(land_turf)
		supply.pixel_z = 400
		supply.add_overlay(anim_overlays)
		animate(supply, time = 3 SECONDS, pixel_z = 0, easing=SINE_EASING|EASE_OUT, flags = ANIMATION_PARALLEL)
	supply_pad.visible_message("[icon2html(supply_pad, viewers(src))] [span_boldnotice("Supply drop launched! Another launch will be available in [launch_cooldown/10] seconds.")]")
	addtimer(CALLBACK(land_turf, TYPE_PROC_REF(/turf, ceiling_debris)), 2.5 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(clean_supplydrop), supplies, anim_overlays), 3 SECONDS)

/// handles cleanup of post-animation stuff (ie just after it lands)
/obj/machinery/computer/supplydrop_console/proc/clean_supplydrop(list/supplies, anim_overlays)
	for(var/obj/supply in supplies)
		supply.cut_overlay(anim_overlays)
