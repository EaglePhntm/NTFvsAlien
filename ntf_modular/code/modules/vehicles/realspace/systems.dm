/*
 * Engine, electricity and lights.
 *
 * The ignition comes first: nothing electric works without it. With the engine off everything runs on the battery,
 * and with it on the alternator powers everything and charges the battery.
 *
 * All of it only takes processing time while the engine runs or something draws power. A parked vehicle costs nothing.
 */
/datum/realspace_vehicle
	/// Nothing electric works and the engine won't start until this is on
	var/ignition_on = FALSE
	var/engine_running = FALSE
	/// Whether this is the kind of vehicle that has a battery. Without one the engine just starts.
	var/needs_battery = FALSE
	/// The headlights are switched on. They only shine if there's power.
	var/headlights_on = FALSE
	/// The lights inside are switched on
	var/cabin_lights_on = TRUE
	/// How long the engine has been left running
	var/idle_ticks = 0
	/// Pictures which light up the cabin, for each frame. Only riders see them, so none of it gets out through the walls.
	var/list/cabin_glow = list()
	/// Pictures which keep the daylight out of it, for each frame
	var/list/cabin_shade = list()
	/// Camera consoles somebody is looking at
	var/list/watched_consoles = list()
	var/idle_sound_type = /datum/looping_sound/bike_idle
	var/drive_sound_type = /datum/looping_sound/tank_drive
	var/datum/looping_sound/idle_sound
	var/datum/looping_sound/drive_sound

/// Something was mounted, taken off, broken or repaired
/datum/realspace_vehicle/proc/systems_changed()
	if(!built || QDELETED(src))
		return
	if(engine_running && !can_run_engine())
		fail_engine()
	power_changed()

/// The power went on or off, or something using it was switched
/datum/realspace_vehicle/proc/power_changed()
	for(var/datum/realspace_station/station AS in get_stations())
		station.check_camera_eye()
	update_headlights()
	update_cabin_glow()
	refresh_all_sight()
	update_controls()
	for(var/obj/structure/realspace/part/camera_console/console AS in watched_consoles)
		console.update_picture()
	if(engine_running || get_drain())
		START_PROCESSING(SSobj, src)
	check_heat()

// ---- Engine ----

/datum/realspace_vehicle/proc/get_working_part(path)
	for(var/obj/structure/realspace/part/part in pieces)
		if(istype(part, path) && !part.broken)
			return part

/datum/realspace_vehicle/proc/can_run_engine()
	if(!get_working_part(/obj/structure/realspace/part/engine))
		return FALSE
	for(var/obj/structure/realspace/part/fuel_tank/tank AS in get_pieces(/obj/structure/realspace/part/fuel_tank))
		if(!tank.broken && tank.reagents.total_volume)
			return TRUE
	return FALSE

/// Makes sure the engine is running, starting it if need be
/datum/realspace_vehicle/proc/start_engine(only_check = FALSE)
	if(engine_running)
		return TRUE
	if(only_check || !ignition_on || !can_run_engine())
		return FALSE
	if(needs_battery && !use_charge(REALSPACE_STARTER_CHARGE))
		return FALSE
	engine_running = TRUE
	idle_ticks = 0
	update_engine_sound()
	power_changed()
	return TRUE

/datum/realspace_vehicle/proc/stop_engine()
	if(!engine_running)
		return
	engine_running = FALSE
	update_engine_sound()
	if(built)
		power_changed()

/// It stopped by itself. Without being told why, it looks like it's whatever else broke just now.
/datum/realspace_vehicle/proc/fail_engine()
	stop_engine()
	var/problem = get_engine_problem()
	for(var/mob/living/rider AS in riders)
		to_chat(rider, span_warning("The engine dies: [problem]"))
	var/mob/living/driver = get_driver()
	driver?.balloon_alert(driver, problem)

/// What keeps the engine from running
/datum/realspace_vehicle/proc/get_engine_problem()
	if(!length(get_pieces(/obj/structure/realspace/part/engine)))
		return "no engine!"
	if(!get_working_part(/obj/structure/realspace/part/engine))
		return "engine's broken!"
	if(!length(get_pieces(/obj/structure/realspace/part/fuel_tank)))
		return "no fuel tank!"
	return get_working_part(/obj/structure/realspace/part/fuel_tank) ? "out of fuel!" : "fuel tank's broken!"

/datum/realspace_vehicle/proc/update_engine_sound()
	var/obj/structure/realspace/part/engine/engine = locate() in pieces
	engine?.update_appearance()
	idle_sound ||= new idle_sound_type
	drive_sound ||= new drive_sound_type
	idle_sound.hull = src
	drive_sound.hull = src
	if(engine && engine_running)
		idle_sound.start(engine)
	else
		idle_sound.stop()
		idle_sound.output_atoms.Cut()
	if(engine && engine_running && speed)
		drive_sound.start(engine)
	else
		drive_sound.stop()
		drive_sound.output_atoms.Cut()

/datum/realspace_vehicle/process(delta_time)
	if(engine_running)
		if(!can_run_engine())
			fail_engine()
		else
			if(!speed)
				use_fuel(0.05)
			if(has_alternator())
				var/obj/item/cell/cell = get_cell()
				cell?.give(min(REALSPACE_ALTERNATOR_CHARGE, cell.maxcharge - cell.charge))
			if(speed || get_driver())
				idle_ticks = 0
			else if(++idle_ticks >= REALSPACE_IDLE_LIMIT)
				stop_engine()
	var/drain = get_drain()
	if(drain && !use_charge(drain))
		var/obj/item/cell/cell = get_cell()
		if(cell)
			cell.charge = 0
		headlights_on = FALSE
		if(!engine_running)
			ignition_on = FALSE
		power_changed()
		drain = 0
	if(!engine_running && !drain)
		return PROCESS_KILL

// ---- Electricity ----

/// The cell of a working battery
/datum/realspace_vehicle/proc/get_cell()
	for(var/obj/structure/realspace/part/battery/battery AS in get_pieces(/obj/structure/realspace/part/battery))
		if(!battery.broken && battery.cell)
			return battery.cell

/// Whether the engine makes all the electricity that's needed
/datum/realspace_vehicle/proc/is_generating()
	return engine_running && has_alternator()

/datum/realspace_vehicle/proc/has_alternator()
	var/obj/structure/realspace/part/engine/engine = get_working_part(/obj/structure/realspace/part/engine)
	return engine?.has_alternator || !!get_working_part(/obj/structure/realspace/part/alternator)

/// Whether anything electric works
/datum/realspace_vehicle/proc/has_power()
	var/obj/item/cell/cell = get_cell()
	return ignition_on && (cell?.charge > 0 || is_generating())

/datum/realspace_vehicle/proc/use_charge(amount)
	var/obj/item/cell/cell = get_cell()
	return cell?.charge >= amount && cell.use(amount)

/// What is being taken from the battery per process. Cameras only count while somebody is watching.
/datum/realspace_vehicle/proc/get_drain()
	. = 0
	if(!has_power() || is_generating())
		return
	if(cabin_lights_on)
		. += REALSPACE_CABIN_LIGHT_DRAIN
	if(headlights_on)
		for(var/obj/structure/realspace/part/headlight/lamp AS in get_pieces(/obj/structure/realspace/part/headlight))
			if(!lamp.broken)
				. += 10
	if(length(watched_consoles))
		. += 5

// ---- Lights ----

/datum/realspace_vehicle/proc/update_headlights()
	var/powered = headlights_on && has_power()
	for(var/obj/structure/realspace/part/headlight/lamp AS in get_pieces(/obj/structure/realspace/part/headlight))
		lamp.set_lit(powered && !lamp.broken)

/// With everything shut no daylight gets in, so there's only the faint light of the instruments. The cabin lights and anything else that shines are added to it.
/datum/realspace_vehicle/proc/update_cabin_shade()
	for(var/obj/structure/realspace/frame/frame AS in cabin_shade.Copy())
		if(pieces[frame] && is_shut_in(frame.loc))
			continue
		for(var/mob/living/rider AS in riders)
			rider.client?.images -= cabin_shade[frame]
		cabin_shade -= frame
	for(var/obj/structure/realspace/frame/frame in pieces)
		if(cabin_shade[frame] || !is_shut_in(frame.loc))
			continue
		var/image/shade = image('icons/effects/alphacolors.dmi', frame, "")
		SET_PLANE_EXPLICIT(shade, LIGHTING_PLANE, frame)
		shade.layer = LIGHTING_MASK_LAYER + TOPDOWN_LAYER // over the light of the tiles further south as well
		shade.color = REALSPACE_CABIN_DARKNESS
		shade.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		shade.appearance_flags = RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
		cabin_shade[frame] = shade
		place_bay_glow(frame)
		for(var/mob/living/rider AS in riders)
			if(!sees_outside(rider))
				rider.client?.images |= shade

/// Whether no light gets onto a tile from outside
/datum/realspace_vehicle/proc/is_shut_in(turf/spot)
	if(!hide_interior || decks > 1 || !is_sealed(spot))
		return FALSE
	for(var/obj/structure/realspace/wall/wall in spot)
		if(wall.vehicle == src && wall.see_through == REALSPACE_WINDOW)
			return FALSE
	return TRUE

/datum/realspace_vehicle/proc/update_cabin_glow()
	update_cabin_shade()
	var/lit = cabin_lights_on && has_power()
	for(var/obj/structure/realspace/frame/frame AS in cabin_glow.Copy())
		if(lit && pieces[frame])
			continue
		for(var/mob/living/rider AS in riders)
			rider.client?.images -= cabin_glow[frame]
		cabin_glow -= frame
	if(!lit)
		return
	for(var/obj/structure/realspace/frame/frame in pieces)
		if(cabin_glow[frame])
			continue
		var/image/glow = image('icons/effects/alphacolors.dmi', frame, "")
		SET_PLANE_EXPLICIT(glow, O_LIGHTING_VISUAL_PLANE, frame)
		glow.blend_mode = BLEND_ADD
		glow.color = "#8f887c"
		glow.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		glow.appearance_flags = RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
		cabin_glow[frame] = glow
		place_bay_glow(frame)
		for(var/mob/living/rider AS in riders)
			if(!sees_outside(rider))
				rider.client?.images |= glow

// ---- Switches ----

/datum/realspace_vehicle/proc/toggle_ignition(mob/living/user)
	if(ignition_on)
		ignition_on = FALSE
		if(engine_running)
			stop_engine() // that takes care of the lights too
		else
			power_changed()
	else
		var/obj/item/cell/cell = get_cell()
		if(needs_battery && !(cell?.charge > 0))
			user.balloon_alert(user, "battery's dead!")
			return
		ignition_on = TRUE
		power_changed()
	user.balloon_alert(user, "ignition [ignition_on ? "on" : "off"]")
	playsound(user, ignition_on ? 'sound/vehicles/magin.ogg' : 'sound/vehicles/magout.ogg', 30, TRUE)

/datum/realspace_vehicle/proc/toggle_engine(mob/living/user)
	if(engine_running)
		stop_engine() // it rolls on for a while if it was moving
	else if(!start_engine())
		user.balloon_alert(user, get_start_problem())
	else if(throttle && !drive_timer)
		drive_tick()

/// Why the engine won't start
/datum/realspace_vehicle/proc/get_start_problem()
	if(!ignition_on)
		return "ignition's off!"
	return can_run_engine() ? "battery's dead!" : get_engine_problem()

/datum/realspace_vehicle/proc/toggle_cabin_lights(mob/living/user)
	if(!has_power())
		user.balloon_alert(user, ignition_on ? "no power!" : "ignition's off!")
		return
	cabin_lights_on = !cabin_lights_on
	playsound(user, 'sound/machines/click.ogg', 25, TRUE)
	power_changed()

/datum/realspace_vehicle/proc/toggle_headlights(mob/living/user)
	if(!has_power())
		user.balloon_alert(user, ignition_on ? "no power!" : "ignition's off!")
		return
	headlights_on = !headlights_on
	playsound(user, 'sound/machines/click.ogg', 25, TRUE)
	power_changed()

// ---- Dashboard ----

/// Whose sensors somebody switches. Somebody standing at the dashboard has their hands on the driver's.
/datum/realspace_vehicle/proc/get_switched_station(mob/living/user)
	return get_station(user) || get_driver_station()

/// Everything somebody, or the driver, can switch, with whether it's on
/datum/realspace_vehicle/proc/get_dashboard(mob/living/user)
	. = list()
	if(!user || can_use_dashboard(user))
		. += list("Ignition" = ignition_on, "Engine" = engine_running, "Always-on brakes" = auto_brake, "Cabin lights" = cabin_lights_on && has_power())
		if(length(get_pieces(/obj/structure/realspace/part/headlight)))
			.["Headlights"] = headlights_on && has_power()
	var/datum/realspace_station/station = get_switched_station(user)
	if(!station || !length(get_pieces(/obj/structure/realspace/part/camera)))
		return
	.["Camera vision"] = station.camera_vision_on
	for(var/obj/structure/realspace/part/camera/camera in pieces)
		if(camera.vision == REALSPACE_NIGHT_VISION)
			.["Night vision"] = station.night_vision_on
		if(camera.vision == REALSPACE_THERMAL_VISION)
			.["Thermals"] = station.thermals_on

/datum/realspace_vehicle/proc/use_dashboard(choice, mob/living/user)
	var/datum/realspace_station/station = get_switched_station(user)
	switch(choice)
		if("Ignition")
			toggle_ignition(user)
		if("Cabin lights")
			toggle_cabin_lights(user)
		if("Engine")
			toggle_engine(user)
		if("Headlights")
			toggle_headlights(user)
		if("Camera vision")
			station?.camera_vision_on = !station.camera_vision_on
			vision_switched()
		if("Night vision")
			station?.night_vision_on = !station.night_vision_on
			vision_switched()
		if("Thermals")
			station?.thermals_on = !station.thermals_on
			vision_switched()
		if("Always-on brakes")
			auto_brake = !auto_brake
			update_controls()
		if("Throttle up")
			set_throttle(throttle + 1, user)
		if("Throttle down")
			set_throttle(throttle - 1, user)
		if("Throttle off")
			set_throttle(0, user)
		if("Horn")
			sound_horn()
		if("Smoke")
			var/obj/structure/realspace/part/smoke_launcher/launcher = get_working_part(/obj/structure/realspace/part/smoke_launcher)
			if(!launcher?.launch())
				user.balloon_alert(user, launcher ? "[launcher.charges ? "not ready" : "empty"]!" : "it's broken!")
			update_controls()
		if("Camera screen")
			var/obj/structure/realspace/part/camera_console/console = get_working_part(/obj/structure/realspace/part/camera_console)
			if(console)
				INVOKE_ASYNC(console, TYPE_PROC_REF(/datum, ui_interact), user)
			else
				user.balloon_alert(user, "it's broken!")

/// Somebody changed what they want to see
/datum/realspace_vehicle/proc/vision_switched()
	refresh_all_sight()
	for(var/obj/structure/realspace/part/camera_console/console AS in watched_consoles)
		console.update_picture()
	check_heat()
	update_controls()

/datum/realspace_vehicle/proc/sound_horn()
	if(!TIMER_COOLDOWN_FINISHED(src, "realspace_horn") || !length(footprint))
		return
	TIMER_COOLDOWN_START(src, "realspace_horn", 2 SECONDS)
	play_hull_noise(footprint[1], 'sound/vehicles/horns/armored_horn.ogg', 60, FALSE)

// ---- The menu ----

/datum/realspace_vehicle
	/// People with the menu open
	var/list/mob/living/menu_users = list()

/datum/realspace_vehicle/proc/can_use_controls(mob/living/user)
	if(!istype(user) || user.incapacitated() || !footprint[user.loc] || !isnull(underneath[user]))
		return FALSE
	return !!get_station(user) || can_use_dashboard(user)

/// Whether somebody can reach what it takes to drive
/datum/realspace_vehicle/proc/can_use_dashboard(mob/living/user)
	if(is_driver(user))
		return TRUE
	for(var/obj/structure/realspace/part/camera_console/console AS in get_pieces(/obj/structure/realspace/part/camera_console))
		if(console.can_use_dashboard(user))
			return TRUE
	return FALSE

/datum/realspace_vehicle/proc/get_menu(mob/living/user)
	. = list()
	var/driving = can_use_dashboard(user)
	var/datum/realspace_station/station = get_station(user)
	var/obj/item/cell/cell = get_cell()
	. += "Battery: [cell ? "[round(cell.percent())]%" : "none"]<br><br>"
	var/obj/structure/realspace/seat/gunner/gun_seat = station?.seat
	if(istype(gun_seat))
		var/obj/structure/realspace/part/turret/turret = gun_seat.get_turret()
		. += "Turret: [turret ? (turret.broken ? "broken" : "points [dir2text(turret.facing)]") : "none"]<br>"
		. += "Gun: [turret?.weapon ? "[turret.weapon.name], [turret.weapon.ammo ? turret.weapon.ammo.current_rounds : 0] rounds" : "none"]<br><br>"
	if(driving)
		. += "Throttle: <b>[get_throttle_text()]</b><br>"
		. += "<a href='byond://?src=[REF(src)];switch=Throttle up'>Up</a> <a href='byond://?src=[REF(src)];switch=Throttle down'>Down</a> <a href='byond://?src=[REF(src)];switch=Throttle off'>Off</a><br><br>"
	var/list/switches = get_dashboard(user)
	for(var/name in switches)
		. += "[name]: <a href='byond://?src=[REF(src)];switch=[name]'>[switches[name] ? "<b>ON</b>" : "off"]</a><br>"
	. += "<br>"
	if(driving)
		. += "<a href='byond://?src=[REF(src)];switch=Horn'>Sound horn</a><br>"
	for(var/obj/structure/realspace/part/smoke_launcher/launcher AS in get_pieces(/obj/structure/realspace/part/smoke_launcher))
		. += "<a href='byond://?src=[REF(src)];switch=Smoke'>Launch smoke</a> ([launcher.charges] left)<br>"
		break
	if(!length(get_pieces(/obj/structure/realspace/part/camera)))
		return
	. += "<a href='byond://?src=[REF(src)];switch=Camera screen'>Camera screen</a><br>"
	if(!station)
		return
	. += "<br><b>Look through:</b><br>"
	. += station.camera_eye ? "<a href='byond://?src=[REF(src)];eye=cabin'>own eyes</a><br>" : "<b>&gt; own eyes</b><br>"
	for(var/obj/structure/realspace/part/camera/camera in pieces)
		if(camera == station.camera_eye)
			. += "<b>&gt; [camera.get_label()]</b><br>"
		else
			. += "<a href='byond://?src=[REF(src)];eye=[REF(camera)]'>[camera.get_label()]</a>[camera.broken ? " (broken)" : ""]<br>"

/// Opens the menu, or brings one that's open up to date
/datum/realspace_vehicle/proc/open_menu(mob/living/user)
	if(!can_use_controls(user))
		close_menu(user)
		return
	var/new_window = !(user in menu_users)
	menu_users |= user
	if(!user.client)
		return
	var/list/content = get_menu(user)
	var/datum/browser/popup = new(user, "realspace_controls", name, 300, 700, src)
	if(!new_window) // leave it where it is, and the size it is
		popup.width = 0
	popup.set_content(content.Join())
	popup.open(new_window)

/datum/realspace_vehicle/proc/close_menu(mob/living/user)
	if(!(user in menu_users))
		return
	menu_users -= user
	user << browse(null, "window=realspace_controls")

// The usual check asks whether somebody is next to us, which a whole vehicle can't answer
/datum/realspace_vehicle/can_interact(mob/user)
	return can_use_controls(user)

/datum/realspace_vehicle/Topic(href, list/href_list)
	if(href_list["close"])
		menu_users -= usr
		return
	. = ..()
	if(.)
		if(isliving(usr))
			close_menu(usr)
		return
	var/mob/living/user = usr
	if(href_list["switch"])
		if(!(href_list["switch"] in list("Camera vision", "Night vision", "Thermals", "Camera screen", "Smoke")) && !can_use_dashboard(user))
			return
		use_dashboard(href_list["switch"], user)
	else if(href_list["eye"] && get_station(user))
		var/found
		for(var/obj/structure/realspace/part/camera/camera in pieces)
			if(REF(camera) == href_list["eye"])
				found = camera
		var/datum/realspace_station/station = get_station(user)
		if(!station?.set_camera_eye(found))
			user.balloon_alert(user, has_power() ? "it's broken!" : "no power!")
	else
		return
	if(!QDELETED(src))
		open_menu(user)
	return TRUE

/obj/structure/realspace/part/camera_console/proc/can_use_dashboard(mob/living/user)
	return vehicle && !broken && !user.incapacitated() && vehicle.footprint[user.loc] && vehicle.same_deck(user, src) && user.Adjacent(src)

// ---- Buttons ----

/// Brings the menus and buttons up to date
/datum/realspace_vehicle/proc/update_controls()
	for(var/mob/living/user AS in menu_users)
		open_menu(user)
	for(var/datum/realspace_station/station AS in get_stations())
		for(var/datum/action/realspace/control AS in station.seat.controls)
			control.set_toggle(control.is_on(station))

/datum/action/realspace
	action_type = ACTION_TOGGLE

/datum/action/realspace/action_activate()
	var/obj/structure/realspace/seat/seat = target
	if(!seat?.vehicle || !owner || owner.incapacitated() || !(owner in seat.buckled_mobs))
		return FALSE
	use(seat.vehicle, owner)
	seat.vehicle?.update_controls()
	return TRUE

/datum/action/realspace/proc/use(datum/realspace_vehicle/vehicle, mob/living/user)
	return

/datum/action/realspace/proc/is_on(datum/realspace_station/station)
	return FALSE

/datum/action/realspace/menu
	name = "Vehicle Controls"
	desc = "Ignition, engine, lights, cameras and everything else."
	action_icon = 'icons/mob/actions/actions_mecha.dmi'
	action_icon_state = "mech_view_stats"

/datum/action/realspace/menu/use(datum/realspace_vehicle/vehicle, mob/living/user)
	vehicle.open_menu(user)

/datum/action/realspace/outside_view
	name = "Show Outside"
	desc = "Switch between seeing the inside of the vehicle and seeing its hull."
	action_icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	action_icon_state = "hull_button"

/datum/action/realspace/outside_view/use(datum/realspace_vehicle/vehicle, mob/living/user)
	var/datum/realspace_station/station = vehicle.get_station(user)
	station?.set_outside_view(!station.outside_view)

/datum/action/realspace/outside_view/is_on(datum/realspace_station/station)
	return station.outside_view

/// Lit up while it's on, because it makes no difference to what's bright already
/datum/action/realspace/night_vision
	name = "Night Vision"
	desc = "Turn your night vision on or off. It lights up dark ground in front of the night vision camera."
	action_icon = 'ntf_modular/icons/mob/actions/actions_mecha.dmi'
	action_icon_state = "mech_nightvision_off"

/datum/action/realspace/night_vision/use(datum/realspace_vehicle/vehicle, mob/living/user)
	var/datum/realspace_station/station = vehicle.get_station(user)
	if(!station?.has_screen())
		user.balloon_alert(user, vehicle.has_power() ? "no screen!" : "no power!")
		return
	vehicle.use_dashboard("Night vision", user)
	user.balloon_alert(user, "night vision [station.night_vision_on ? "on" : "off"]")

/datum/action/realspace/night_vision/set_toggle(value)
	action_icon_state = "mech_nightvision_[value ? "on" : "off"]"
	return ..()

/datum/action/realspace/night_vision/is_on(datum/realspace_station/station)
	return station.night_vision_on && station.has_screen()

/datum/action/realspace/zoom
	name = "Zoom Out"
	desc = "Switch between the usual view and seeing further around the vehicle."
	action_icon = 'icons/mob/actions/actions_mecha.dmi'
	action_icon_state = "mech_zoom_off"

/datum/action/realspace/zoom/use(datum/realspace_vehicle/vehicle, mob/living/user)
	var/datum/realspace_station/station = vehicle.get_station(user)
	station?.set_zoomed_out(!station.zoomed_out)

/datum/action/realspace/zoom/is_on(datum/realspace_station/station)
	return station.zoomed_out

/datum/action/realspace/throttle_up
	name = "Throttle Up"
	desc = "Move the throttle lever up. The vehicle keeps going by itself until it's moved back or you brake."
	action_icon = 'icons/mob/actions/actions_mecha.dmi'
	action_icon_state = "take_off"

/datum/action/realspace/throttle_up/use(datum/realspace_vehicle/vehicle, mob/living/user)
	vehicle.set_throttle(vehicle.throttle + 1, user)

/datum/action/realspace/throttle_down
	name = "Throttle Down"
	desc = "Move the throttle lever down. Below zero is reverse."
	action_icon = 'icons/mob/actions/actions_mecha.dmi'
	action_icon_state = "land"

/datum/action/realspace/throttle_down/use(datum/realspace_vehicle/vehicle, mob/living/user)
	vehicle.set_throttle(vehicle.throttle - 1, user)
