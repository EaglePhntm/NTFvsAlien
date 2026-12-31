/*
 * Response teams can bring their shuttle down on any open ground, like a Tadpole, or use one of the landing sites on the ships and bases.
 * They land once. When they leave again, everybody aboard who still has a body of their own goes back to it.
 */

/obj/docking_port/mobile/ert
	/// TRUE once somebody has told it to leave for good.
	var/leaving = FALSE

/// Sends the shuttle to some open ground. Returns FALSE if there's no room anywhere.
/obj/docking_port/mobile/ert/proc/land_in_the_open()
	var/turf/site = find_open_landing_site(src)
	if(!site || QDELETED(src))
		return FALSE
	var/obj/docking_port/stationary/dock = new(site)
	dock.name = "[name] landing site"
	dock.setDir(dir)
	dock.width = width
	dock.height = height
	dock.dwidth = dwidth
	dock.dheight = dheight
	if(SSshuttle.moveShuttleToDock(id, dock, TRUE) || destination != dock) // It doesn't say so if the shuttle can't go there.
		qdel(dock, TRUE)
		return FALSE
	return TRUE

/obj/docking_port/mobile/ert/proc/leave_for_good(mob/user)
	if(leaving)
		return
	leaving = TRUE
	log_game("[key_name(user)] has departed an ERT shuttle")
	on_ignition()
	addtimer(VARSET_CALLBACK(src, departing, TRUE), ignitionTime)

/// Shows no marks of any faction. The team could be anybody's enemy.
/datum/action/minimap/response_team_landing
	minimap_flags = NONE
	marker_flags = NONE

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team
	name = "response shuttle navigation computer"
	desc = "Shows the ground below, and lands the shuttle where you tell it to."
	shuttleId = ""
	origin_port_id = null
	req_access = null
	networks = null
	faction = null
	interaction_flags = INTERACT_MACHINE_TGUI|INTERACT_MACHINE_NOSILICON
	nvg_vision_mode = TRUE
	fly_state = SHUTTLE_IN_ATMOSPHERE
	next_fly_state = SHUTTLE_IN_ATMOSPHERE
	destination_fly_state = SHUTTLE_IN_ATMOSPHERE
	to_transit = FALSE

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/Initialize(mapload)
	. = ..()
	QDEL_NULL(tadmap)
	tadmap = new /datum/action/minimap/response_team_landing

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/LateInitialize()
	return // connect_to_shuttle() finds the shuttle.

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/connect_to_shuttle(obj/docking_port/mobile/port, obj/docking_port/stationary/dock, idnum, override)
	. = ..()
	if(port)
		port.shuttle_computer = src

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/shuttle_arrived()
	fly_state = is_reserved_level(shuttle_port.z) ? SHUTTLE_IN_ATMOSPHERE : SHUTTLE_ON_GROUND
	next_fly_state = fly_state

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/ui_interact(mob/user, datum/tgui/ui)
	var/obj/docking_port/mobile/ert/shuttle = shuttle_port
	if(!istype(shuttle))
		return
	var/in_the_air = is_reserved_level(shuttle.z)
	var/ready = shuttle.mode == SHUTTLE_IDLE && !shuttle.leaving
	var/list/lines = list("Status: [shuttle.leaving ? "leaving" : ready ? (in_the_air ? "waiting above the colony" : "landed") : shuttle.getStatusText()]<br>")
	if(ready)
		if(in_the_air)
			lines += "<a href='byond://?src=[REF(src)];pick=1'>Choose where to land</a><br>"
			for(var/obj/docking_port/stationary/dock AS in shuttle.get_destinations())
				lines += "<a href='byond://?src=[REF(src)];move=[dock.id]'>Send to [dock.name]</a>"
		else
			lines += "<a href='byond://?src=[REF(src)];depart=1'>Leave for good</a><br>"
			lines += "It takes everybody aboard. Those who still have a body of their own go back to it."
	var/datum/browser/popup = new(user, "computer", "Response shuttle", 320, 340)
	popup.set_content("<center>[lines.Join("<br>")]</center>")
	popup.open()

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/Topic(href, href_list)
	. = ..()
	if(.)
		return
	var/obj/docking_port/mobile/ert/shuttle = shuttle_port
	if(!isliving(usr) || isxeno(usr) || !istype(shuttle))
		return TRUE
	if(shuttle.mode != SHUTTLE_IDLE || shuttle.leaving)
		to_chat(usr, span_warning("The shuttle isn't ready."))
		return TRUE
	var/in_the_air = is_reserved_level(shuttle.z)
	if(href_list["pick"] && in_the_air)
		usr << browse(null, "window=computer")
		usr.set_interaction(src)
		open_prompt(usr)
		return TRUE
	if(href_list["move"] && in_the_air)
		for(var/obj/docking_port/stationary/dock AS in shuttle.get_destinations())
			if(dock.id == href_list["move"])
				send_to(dock, usr)
				break
	else if(href_list["depart"] && !in_the_air)
		shuttle.leave_for_good(usr)
	ui_interact(usr)
	return TRUE

/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/proc/send_to(obj/docking_port/stationary/dock, mob/user)
	if(SSshuttle.moveShuttleToDock(shuttleId, dock, TRUE))
		return
	log_game("[key_name(user)] has sent [shuttle_port] to [dock.id]")
	visible_message(span_notice("Shuttle departing. Please stand away from the doors."))
	release_pilot()

/// Whoever is looking at the ground sees the shuttle again.
/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/proc/release_pilot()
	if(!current_user)
		return
	current_user.unset_interaction()
	remove_eye_control(current_user) // Does nothing if that already did it.

/// The Tadpole does this when its window closes.
/datum/action/innate/shuttledocker_land/Activate()
	var/mob/living/pilot = target
	var/mob/camera/aiEye/remote/eye = isliving(pilot) ? pilot.remote_control : null
	. = ..()
	var/obj/machinery/computer/camera_advanced/shuttle_docker/minidropship/response_team/console = istype(eye) ? eye.origin : null
	if(istype(console) && console.shuttle_port.mode == SHUTTLE_CALL)
		console.release_pilot()

// ---- For every shuttle that can pick where it lands ----

/// The tiles that show where the shuttle fits were made on the level it flies on. Below another level they'd be a colourless shadow, unless
/// they're drawn for the level that's being looked at. Their green is also very dark.
/obj/machinery/computer/camera_advanced/shuttle_docker/checkLandingSpot()
	. = ..()
	var/static/list/bright_green = list(1,0,0, 0,3.5,0, 0,0,1)
	var/mob/camera/aiEye/remote/shuttle_docker/the_eye = eyeobj
	var/turf/below_eye = get_turf(the_eye)
	if(!below_eye)
		return
	for(var/image/tile AS in the_eye.placement_images)
		SET_PLANE(tile, ABOVE_GAME_PLANE, below_eye)
		tile.color = tile.icon_state == "green" ? bright_green : null
