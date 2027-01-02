/*
 * What whoever sits at the wheel or the gun gets to see, on top of what's visible through the walls.
 *
 * Each of those seats has its own switches: the driver looking through the thermals doesn't bother the gunner.
 */
/datum/realspace_station
	var/obj/structure/realspace/seat/seat
	/// What the cameras cover is added to their own view
	var/camera_vision_on = TRUE
	var/night_vision_on = TRUE
	var/thermals_on = TRUE
	/// They see the outside of the vehicle instead of the cabin
	var/outside_view = TRUE
	/// They see further than usual
	var/zoomed_out = FALSE
	/// Camera they are looking through
	var/obj/structure/realspace/part/camera/camera_eye
	/// Pieces of the hull = the light on them for somebody who is looking at it, so that it shows in the dark
	var/list/hull_glow = list()
	/// Who sees that light
	var/mob/living/hull_viewer
	/// Mob = the picture of its heat
	var/list/heat_images = list()
	/// Who sees that heat
	var/mob/living/heat_viewer

/datum/realspace_station/New(obj/structure/realspace/seat/new_seat)
	seat = new_seat
	return ..()

/datum/realspace_station/Destroy()
	clear_heat_images()
	clear_hull_glow()
	camera_eye = null
	seat = null
	return ..()

/datum/realspace_station/proc/get_user()
	return LAZYACCESS(seat?.buckled_mobs, 1)

/// Whether anything the cameras see can be shown here
/datum/realspace_station/proc/has_screen()
	var/datum/realspace_vehicle/vehicle = seat?.vehicle
	return vehicle?.has_power() && vehicle.get_working_part(/obj/structure/realspace/part/camera_console)

/// Views which don't need the cameras. The gunner has a periscope, which points where the gun does.
/datum/realspace_station/proc/get_periscope()
	. = list()
	var/obj/structure/realspace/seat/gunner/gun_seat = seat
	if(!istype(gun_seat))
		return
	var/obj/structure/realspace/part/turret/turret = gun_seat.get_turret()
	if(turret && !turret.broken)
		. += list(list(turret.slot.forward, turret.slot.right, SIMPLIFY_DEGREES(dir2angle(seat.vehicle.dir) - dir2angle(turret.facing)), REALSPACE_SIGHT_RANGE + 4, 92, ""))

/// What they have on the screen in front of them. Each is where it is, where it points, how far and how wide.
/datum/realspace_station/proc/get_camera_views(even_if_off = FALSE)
	. = list()
	if((!camera_vision_on && !even_if_off) || !has_screen())
		return
	for(var/obj/structure/realspace/part/camera/camera in seat.vehicle.pieces)
		if(!camera.broken)
			. += list(list(camera.slot.forward, camera.slot.right, SIMPLIFY_DEGREES(camera.slot.angle), camera.view_range, camera.field_of_view, camera.get_vision(src)))

/datum/realspace_station/proc/sees_outside()
	return outside_view || camera_eye

// ---- The hull ----

/datum/realspace_station/proc/clear_hull_glow()
	for(var/piece in hull_glow)
		hull_viewer?.client?.images -= hull_glow[piece]
	hull_glow.Cut()
	hull_viewer = null

/// Lights up the hull for them alone, or stops doing so
/datum/realspace_station/proc/refresh_hull_glow()
	clear_hull_glow()
	var/mob/living/user = get_user()
	if(!user || !outside_view || camera_eye || !seat.vehicle)
		return
	hull_viewer = user
	for(var/obj/structure/realspace/piece AS in seat.vehicle.pieces)
		update_hull_glow(piece)

/datum/realspace_station/proc/update_hull_glow(obj/structure/realspace/piece)
	if(!piece.outside || !seat.vehicle.is_piece(piece))
		return
	var/image/glow = hull_glow[piece]
	if(!glow)
		glow = image(null, piece)
		hull_glow[piece] = glow
	else
		hull_viewer?.client?.images -= glow
	// The shape of the piece in one plain colour
	var/mutable_appearance/shape = new(piece)
	shape.appearance_flags = KEEP_TOGETHER|RESET_COLOR|RESET_ALPHA
	shape.color = list(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,1, 0.75,0.74,0.7,0)
	shape.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	shape.pixel_x = 0 // it's stuck to the piece already
	shape.pixel_y = 0
	shape.pixel_z = 0
	SET_PLANE_EXPLICIT(shape, O_LIGHTING_VISUAL_PLANE, piece)
	glow.appearance = shape
	glow.dir = piece.dir
	hull_viewer?.client?.images += glow

/datum/realspace_station/proc/remove_hull_glow(obj/structure/realspace/piece)
	if(!hull_glow[piece])
		return
	hull_viewer?.client?.images -= hull_glow[piece]
	hull_glow -= piece

/datum/realspace_station/proc/set_outside_view(new_view)
	if(outside_view == new_view)
		return
	outside_view = new_view
	var/mob/living/user = get_user()
	if(user)
		seat.vehicle?.refresh_interior(user)
	seat.vehicle?.update_controls()

/datum/realspace_station/proc/set_zoomed_out(new_zoom)
	if(zoomed_out == new_zoom)
		return
	zoomed_out = new_zoom
	refresh_zoom()
	seat.vehicle?.update_controls()

/datum/realspace_station/proc/refresh_zoom()
	var/mob/living/user = get_user()
	user?.client?.view_size.reset_to_default()
	if(zoomed_out)
		user?.client?.view_size.add(REALSPACE_GUNNER_ZOOM)

// ---- Looking through one camera ----

/// Puts their eye on one of the cameras, or back in their head
/datum/realspace_station/proc/set_camera_eye(obj/structure/realspace/part/camera/camera)
	if(camera && (camera.vehicle != seat.vehicle || camera.broken || !has_screen()))
		return FALSE
	if(camera_eye == camera)
		return TRUE
	camera_eye = camera
	var/mob/living/user = get_user()
	if(user)
		update_camera_eye(TRUE)
		seat.vehicle?.refresh_interior(user)
		seat.vehicle?.refresh_sight(user)
	seat.vehicle?.update_controls()
	return TRUE

/// Keeps the view a few tiles ahead of the camera, whichever way it points now
/datum/realspace_station/proc/update_camera_eye(changed = FALSE)
	var/mob/living/user = get_user()
	if(!user?.client || (!camera_eye && !changed))
		return
	user.reset_perspective(camera_eye)
	user.client.pixel_x = camera_eye ? 96 * (!!(camera_eye.dir & EAST) - !!(camera_eye.dir & WEST)) : 0
	user.client.pixel_y = camera_eye ? 96 * (!!(camera_eye.dir & NORTH) - !!(camera_eye.dir & SOUTH)) : 0

/// Goes back to normal if the camera or the power is gone
/datum/realspace_station/proc/check_camera_eye()
	if(camera_eye && (camera_eye.broken || camera_eye.vehicle != seat.vehicle || !has_screen()))
		set_camera_eye(null)

/// They got up, so everything goes back to normal for them
/datum/realspace_station/proc/user_left(mob/living/user)
	clear_heat_images()
	if(zoomed_out)
		zoomed_out = FALSE
		user.client?.view_size.reset_to_default()
	var/saw_outside = sees_outside()
	outside_view = initial(outside_view) // for whoever sits down next
	if(!saw_outside)
		return
	if(camera_eye)
		user.reset_perspective()
		if(user.client)
			user.client.pixel_x = 0
			user.client.pixel_y = 0
	camera_eye = null
	clear_hull_glow()
	if(user in seat.vehicle?.riders)
		seat.vehicle.refresh_interior(user)

// ---- Heat ----

/datum/realspace_station/proc/clear_heat_images()
	for(var/mob/living/warm AS in heat_images)
		heat_viewer?.client?.images -= heat_images[warm]
	heat_images.Cut()
	heat_viewer = null

/// The working thermal cameras
/datum/realspace_station/proc/get_thermal_cameras()
	. = list()
	if(!thermals_on || !has_screen())
		return
	for(var/obj/structure/realspace/part/camera/camera in seat.vehicle.pieces)
		if(!camera.broken && camera.vision == REALSPACE_THERMAL_VISION)
			. += camera

/// Brings the pictures of everybody warm up to date. Returns whether anybody is looking at them.
/datum/realspace_station/proc/update_heat()
	var/mob/living/user = get_user()
	var/list/cameras = user?.client ? get_thermal_cameras() : null
	if(!length(cameras) || heat_viewer != user)
		clear_heat_images()
	if(!length(cameras))
		return FALSE
	heat_viewer = user
	var/list/warm_ones = list()
	for(var/obj/structure/realspace/part/camera/camera AS in cameras)
		warm_ones |= camera.get_heat()
	for(var/mob/living/warm AS in heat_images - warm_ones)
		user.client.images -= heat_images[warm]
		heat_images -= warm
	for(var/mob/living/warm AS in warm_ones)
		user.client.images -= heat_images[warm]
		var/image/hot = image(null, warm)
		hot.appearance = get_realspace_heat_appearance(warm, warm)
		hot.pixel_x = 0 // it's stuck to them already
		hot.pixel_y = 0
		hot.dir = warm.dir
		heat_images[warm] = hot
		user.client.images += hot
	return TRUE

// ---- Finding them ----

/// The station somebody is sitting at
/datum/realspace_vehicle/proc/get_station(mob/living/rider)
	var/obj/structure/realspace/seat/seat = rider?.buckled
	return istype(seat) && seat.vehicle == src ? seat.station : null

/datum/realspace_vehicle/proc/get_stations()
	. = list()
	for(var/obj/structure/realspace/seat/seat in pieces)
		if(seat.station)
			. += seat.station

/// The driver's, whose switches count for the camera screen as well
/datum/realspace_vehicle/proc/get_driver_station()
	var/obj/structure/realspace/seat/driver/seat = locate() in pieces
	return seat?.station

/// Whether somebody aboard is shown the hull instead of what's in it
/datum/realspace_vehicle/proc/sees_outside(mob/living/rider)
	var/datum/realspace_station/station = get_station(rider)
	return get_deck(rider) == REALSPACE_ROOF_DECK || !!station?.sees_outside()

/// Shows somebody the cabin or the hull, depending on how they're looking
/datum/realspace_vehicle/proc/refresh_interior(mob/living/rider)
	if(hide_interior)
		if(sees_outside(rider))
			if(rider.see_invisible == INVISIBILITY_REALSPACE_INTERIOR)
				rider.set_invis_see(initial(rider.see_invisible))
		rider.update_sight()
		on_rider_sight(rider)
	if(rider.client)
		var/list/pictures = list()
		for(var/piece in interior_images)
			pictures += interior_images[piece]
		for(var/frame in cabin_glow)
			pictures += cabin_glow[frame]
		for(var/frame in cabin_shade)
			pictures += cabin_shade[frame]
		rider.client.images -= pictures
		if(!sees_outside(rider))
			rider.client.images += pictures
	var/datum/realspace_station/station = get_station(rider)
	station?.refresh_hull_glow()
	refresh_decks()

// ---- Seats ----

/obj/structure/realspace/seat
	/// What whoever sits here can see and switch, if there's anything
	var/datum/realspace_station/station
	/// Buttons they get
	var/list/control_types
	var/list/datum/action/realspace/controls = list()

/obj/structure/realspace/seat/Initialize(mapload)
	. = ..()
	if(length(control_types))
		station = new(src)

/obj/structure/realspace/seat/Destroy()
	unbuckle_all_mobs(TRUE) // while there's still something to hand back
	QDEL_LIST(controls)
	. = ..()
	QDEL_NULL(station)

/obj/structure/realspace/seat/driver
	control_types = list(/datum/action/realspace/menu, /datum/action/realspace/outside_view, /datum/action/realspace/throttle_up, /datum/action/realspace/throttle_down)

/obj/structure/realspace/seat/gunner
	control_types = list(/datum/action/realspace/menu, /datum/action/realspace/outside_view, /datum/action/realspace/zoom)

/obj/structure/realspace/seat/proc/give_controls(mob/living/user)
	QDEL_LIST(controls)
	for(var/path in control_types)
		var/datum/action/realspace/control = new path(src)
		control.give_action(user)
		controls += control
	vehicle.update_controls()

/// Turns the turret without firing
/obj/structure/realspace/seat/gunner/relaymove(mob/user, direction)
	var/obj/structure/realspace/part/turret/turret = get_turret()
	if(!turret || turret.broken || user.incapacitated() || !(user in buckled_mobs))
		return FALSE
	if(direction in GLOB.cardinals)
		turret.swivel(direction)
	return TRUE

// ---- Sitting down ----

/datum/realspace_vehicle
	/// Whether people get a button to sit down with when they're next to a seat with controls
	var/has_seat_buttons = TRUE
	/// Person = their button
	var/list/seat_buttons = list()

/// Gives somebody a button for the free seat on their tile, or takes it away again
/datum/realspace_vehicle/proc/update_seat_button(mob/living/rider)
	var/obj/structure/realspace/seat/found
	if(has_seat_buttons && (rider in riders) && !rider.buckled && !QDELETED(rider))
		for(var/obj/structure/realspace/seat/seat in rider.loc)
			if(seat.station && seat.vehicle == src && !LAZYLEN(seat.buckled_mobs) && same_deck(rider, seat))
				found = seat
	var/datum/action/realspace_sit/button = seat_buttons[rider]
	if(button?.target == found)
		return
	if(button)
		seat_buttons -= rider
		qdel(button)
	if(!found)
		return
	button = new(found)
	button.give_action(rider)
	seat_buttons[rider] = button

/datum/action/realspace_sit
	name = "Sit Down"
	desc = "Take this seat and its controls."
	action_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	action_icon_state = "chair"

/datum/action/realspace_sit/New(Target)
	. = ..()
	var/obj/structure/realspace/seat/seat = target
	name = "Take the [seat.name]"

/datum/action/realspace_sit/action_activate()
	var/obj/structure/realspace/seat/seat = target
	var/mob/living/user = owner
	if(QDELETED(seat) || !user || user.incapacitated() || user.loc != seat.loc || LAZYLEN(seat.buckled_mobs))
		return FALSE
	return seat.take_seat(user)
