/// A camera on the outside of the hull. The driver sees what it covers, and anybody can use the screen.
/obj/structure/realspace/part/camera
	name = "vehicle camera"
	desc = "An armoured camera."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "camera"
	damaged_icon = null
	outside = TRUE
	layer = REALSPACE_WALL_LAYER + 0.02 // over a turret
	max_integrity = 60
	integrity_failure = 20
	rebuild_amount = 2
	/// How far it sees
	var/view_range = 7
	/// How wide it sees, in degrees
	var/field_of_view = 90
	/// What it adds to a plain picture, if anything
	var/vision = ""

/obj/structure/realspace/part/camera/examine(mob/user)
	. = ..()
	switch(vision)
		if(REALSPACE_NIGHT_VISION)
			. += span_notice("It has night vision.")
		if(REALSPACE_THERMAL_VISION)
			. += span_notice("It picks up the heat of living things, even through cover.")

/obj/structure/realspace/part/camera/night
	name = "night vision vehicle camera"
	icon_state = "camera_night"
	vision = REALSPACE_NIGHT_VISION

/obj/structure/realspace/part/camera/thermal
	name = "thermal vehicle camera"
	icon_state = "camera_thermal"
	view_range = 9
	field_of_view = 70
	vision = REALSPACE_THERMAL_VISION

/obj/structure/realspace/part/camera/wide
	name = "wide angle vehicle camera"
	view_range = 5
	field_of_view = 170

/obj/structure/realspace/part/camera/zoom
	name = "long range vehicle camera"
	view_range = 12
	field_of_view = 45

/obj/structure/realspace/part/camera/built_in
	name = "vehicle camera"
	desc = "A camera set into the armour. The wall it's in has to be worked on to get at it."
	built_in = TRUE
	has_interior_look = TRUE
	interior_state = "" // it's on the other side of the wall

/obj/structure/realspace/part/camera/built_in/wide
	view_range = 5
	field_of_view = 170

/obj/structure/realspace/part/camera/built_in/night
	name = "night vision vehicle camera"
	icon_state = "camera_night"
	vision = REALSPACE_NIGHT_VISION

/obj/structure/realspace/part/camera/built_in/thermal
	name = "thermal vehicle camera"
	icon_state = "camera_thermal"
	view_range = 9
	field_of_view = 70
	vision = REALSPACE_THERMAL_VISION

/obj/structure/realspace/part/camera/setDir(newdir)
	. = ..()
	if(vehicle)
		place_on_edge((slot.angle % 180) ? vehicle.camera_offset : vehicle.camera_end_offset)
	else
		place_on_edge(0)

/obj/structure/realspace/part/camera/unmount(turf/destination)
	. = ..()
	setDir(dir)

/obj/structure/realspace/part/camera/update_icon_state()
	. = ..()
	icon_state = broken ? "[initial(icon_state)]_broken" : initial(icon_state)

/// What it adds to a plain picture at the moment. The screen goes by the driver's switches.
/obj/structure/realspace/part/camera/proc/get_vision(datum/realspace_station/station)
	station ||= vehicle?.get_driver_station()
	switch(vision)
		if(REALSPACE_NIGHT_VISION)
			return (!station || station.night_vision_on) ? vision : ""
		if(REALSPACE_THERMAL_VISION)
			return (!station || station.thermals_on) ? vision : ""
	return ""

/// What the camera is called on the screen
/obj/structure/realspace/part/camera/proc/get_label()
	var/side = get_side_name()
	return "[capitalize(side)] [side == "left" || side == "right" ? slot.forward + 1 : slot.right + 1][vision && " ([vision])"]"

/// Everything it can see at the moment
/obj/structure/realspace/part/camera/proc/get_view()
	. = list()
	var/turf/here = get_turf(src)
	for(var/turf/spot in view(view_range, here))
		if(spot == here)
			. += spot
			continue
		var/list/local = vehicle.world_to_local(spot.x - here.x, spot.y - here.y)
		if(realspace_camera_covers(local[1], local[2], SIMPLIFY_DEGREES(slot.angle), view_range, field_of_view))
			. += spot

/// Everybody warm in its sights, whether or not there's something in front of them. Not the crews of closed vehicles.
/obj/structure/realspace/part/camera/proc/get_heat()
	. = list()
	var/turf/here = get_turf(src)
	for(var/mob/living/warm in range(view_range, here))
		if(!isturf(warm.loc) || warm.stat == DEAD || warm.invisibility || (warm.status_flags & INCORPOREAL) || vehicle.footprint[warm.loc])
			continue
		var/list/local = vehicle.world_to_local(warm.x - here.x, warm.y - here.y)
		if(realspace_camera_covers(local[1], local[2], SIMPLIFY_DEGREES(slot.angle), view_range, field_of_view))
			. += warm

/// What somebody looks like to a thermal camera
/proc/get_realspace_heat_appearance(mob/living/warm, atom/viewpoint)
	var/mutable_appearance/hot = new(warm)
	hot.appearance_flags = KEEP_TOGETHER|RESET_COLOR|RESET_ALPHA
	hot.alpha = 255
	hot.color = null
	// A filter, since hair and such ignore the colour of whoever they are on
	hot.filters = filter(type = "color", color = list(0.25,0.25,0.25,0, 0.45,0.45,0.45,0, 0.1,0.1,0.1,0, 0,0,0,1, 0.55,0.25,0.02,0))
	hot.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	SET_PLANE_EXPLICIT(hot, ABOVE_LIGHTING_PLANE, viewpoint)
	return hot

/// Shows the vehicle's cameras to whoever stands or sits at it
/obj/structure/realspace/part/camera_console
	name = "vehicle dashboard"
	desc = "Switches for the ignition, engine and lights, and a small screen for the cameras outside."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "dashboard"
	damaged_icon = null
	layer = ABOVE_OBJ_LAYER
	max_integrity = 100
	integrity_failure = 40
	rebuild_amount = 5
	var/obj/structure/realspace/part/camera/active_camera
	var/atom/movable/screen/map_view/camera/screen
	var/list/viewers = list()

/// The driver's instruments have the screen in them
/obj/structure/realspace/part/camera_console/built_in
	built_in = TRUE

/obj/structure/realspace/part/camera_console/built_in/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)

/obj/structure/realspace/part/camera_console/Initialize(mapload)
	. = ..()
	screen = new
	screen.generate_view("realspace_camera_[REF(src)]_map")

/obj/structure/realspace/part/camera_console/Destroy()
	SStgui.close_uis(src)
	vehicle?.watched_consoles -= src
	active_camera = null
	viewers.Cut()
	QDEL_NULL(screen)
	return ..()

/obj/structure/realspace/part/camera_console/unmount(turf/destination)
	SStgui.close_uis(src)
	return ..()

/obj/structure/realspace/part/camera_console/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!vehicle || broken)
		balloon_alert(user, "it's broken!")
		return TRUE
	vehicle.open_menu(user)
	return TRUE

/obj/structure/realspace/part/camera_console/ui_interact(mob/user, datum/tgui/ui)
	if(!vehicle)
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	if(!active_camera)
		active_camera = locate() in vehicle.pieces
	viewers |= user
	vehicle.watched_consoles |= src
	vehicle.check_heat()
	vehicle.power_changed()
	ui = new(user, src, "CameraConsole", "Vehicle Camera Screen")
	ui.open()
	screen.display_to(user, ui.window)

/obj/structure/realspace/part/camera_console/ui_close(mob/user)
	. = ..()
	screen?.hide_from(user)
	viewers -= user
	if(!length(viewers))
		vehicle?.watched_consoles -= src

/obj/structure/realspace/part/camera_console/ui_status(mob/user, datum/ui_state/state)
	if(!vehicle || broken || !vehicle.footprint[user.loc])
		return UI_CLOSE
	return user.incapacitated() ? UI_DISABLED : UI_INTERACTIVE

/obj/structure/realspace/part/camera_console/proc/can_show()
	return active_camera && !active_camera.broken && active_camera.vehicle == vehicle && !broken && vehicle?.has_power()

/obj/structure/realspace/part/camera_console/ui_data(mob/user)
	. = list()
	update_picture() // things out there move too
	.["activeCamera"] = active_camera?.slot ? list("name" = active_camera.get_label(), "ref" = REF(active_camera), "status" = can_show()) : null

/obj/structure/realspace/part/camera_console/ui_static_data(mob/user)
	. = list()
	.["mapRef"] = screen.assigned_map
	var/list/cameras = list()
	for(var/obj/structure/realspace/part/camera/camera in vehicle?.pieces)
		cameras += list(list("name" = camera.get_label(), "ref" = REF(camera)))
	.["cameras"] = cameras

/obj/structure/realspace/part/camera_console/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || action != "switch_camera")
		return
	for(var/obj/structure/realspace/part/camera/camera in vehicle?.pieces)
		if(REF(camera) == params["ref"])
			active_camera = camera
			vehicle.check_heat()
			break
	playsound(src, SFX_TERMINAL_TYPE, 25, FALSE)
	update_picture()
	return TRUE

/// Shows what the camera sees now. Called whenever the vehicle moves, but only while somebody is looking.
/obj/structure/realspace/part/camera_console/proc/update_picture()
	if(active_camera && (QDELETED(active_camera) || !active_camera.slot))
		active_camera = null
	screen.cut_overlays()
	screen.color = null
	if(!can_show())
		screen.show_camera_static()
		return
	apply_light_cutoff()
	var/list/seen = active_camera.get_view()
	var/list/bounds = get_bbox_of_atoms(seen)
	screen.show_camera(seen, bounds[3] - bounds[1] + 1, bounds[4] - bounds[2] + 1)
	if(active_camera.get_vision() != REALSPACE_THERMAL_VISION)
		return
	// The surroundings are dull and cold, and the warm are drawn on top of them
	screen.color = list(0.12,0.14,0.2,0, 0.24,0.28,0.4,0, 0.04,0.05,0.07,0, 0,0,0,1, 0,0,0,0)
	for(var/mob/living/warm AS in active_camera.get_heat())
		if(warm.x < bounds[1] || warm.x > bounds[3] || warm.y < bounds[2] || warm.y > bounds[4])
			continue
		var/mutable_appearance/hot = get_realspace_heat_appearance(warm, screen)
		hot.pixel_x += (warm.x - bounds[1]) * 32
		hot.pixel_y += (warm.y - bounds[2]) * 32
		screen.add_overlay(hot)

/// The window has its own lighting for everybody looking at it, so the camera can see better than they can
/obj/structure/realspace/part/camera_console/proc/apply_light_cutoff()
	for(var/mob/viewer AS in viewers)
		var/datum/hud/hud = viewer.hud_used
		var/group = PLANE_GROUP_POPUP_WINDOW(screen)
		if(!hud?.get_plane_group(group))
			continue
		var/cutoff = viewer.lighting_cutoff
		var/list/colours = viewer.lighting_color_cutoffs
		switch(active_camera.get_vision())
			if(REALSPACE_NIGHT_VISION)
				cutoff = 0
				colours = list(15, 50, 18)
			if(REALSPACE_THERMAL_VISION)
				cutoff = 45
				colours = null
		for(var/atom/movable/screen/plane_master/rendering_plate/lighting/light AS in hud.get_true_plane_masters(RENDER_PLANE_LIGHTING, group))
			light.set_light_cutoff(cutoff, colours)

// ---- Heat on the crew's own view ----

/datum/realspace_vehicle
	var/heat_timer

/// Starts or stops keeping track of heat, depending on whether anybody can see it
/datum/realspace_vehicle/proc/check_heat()
	if(!built || heat_timer)
		return
	heat_tick()

/datum/realspace_vehicle/proc/heat_tick()
	heat_timer = null
	var/needed = FALSE
	for(var/obj/structure/realspace/part/camera_console/console AS in watched_consoles)
		if(console.active_camera?.get_vision() == REALSPACE_THERMAL_VISION && console.can_show())
			console.update_picture()
			needed = TRUE
	for(var/datum/realspace_station/station AS in get_stations())
		if(station.update_heat())
			needed = TRUE
	if(needed)
		heat_timer = addtimer(CALLBACK(src, PROC_REF(heat_tick)), REALSPACE_HEAT_INTERVAL, TIMER_STOPPABLE)
