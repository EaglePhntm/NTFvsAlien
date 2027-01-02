/*
 * Turning puts everything in a completely different place at once, which can't be glided. Instead all of it is drawn where
 * it was before, and swings around the middle of the vehicle from there. That's only for show: to the rest of the game
 * the vehicle has turned already.
 */
/datum/realspace_vehicle
	/// Whether it swings around when it turns
	var/swings = TRUE

/datum/realspace_vehicle/mech
	swings = FALSE // that's what it has legs for

/// How much of the turn is left after each part of it, all of which take the same time. Slow at both ends.
GLOBAL_LIST_INIT(realspace_swing_parts, list(1, 0.84, 0.5, 0.16, 0))

/// The middle of the vehicle on the map, in pixels
/datum/realspace_vehicle/proc/get_middle()
	var/west = INFINITY
	var/south = INFINITY
	var/east = 0
	var/north = 0
	for(var/turf/spot AS in footprint)
		west = min(west, spot.x)
		south = min(south, spot.y)
		east = max(east, spot.x)
		north = max(north, spot.y)
	return list((west + east) * ICON_SIZE_X / 2, (south + north) * ICON_SIZE_Y / 2)

/// How far something is from where it belongs with some of the turn left, if it belongs this far from the middle
/proc/realspace_swing_offset(from_x, from_y, angle, list/moved, left)
	var/turned = -angle * left
	return list(from_x * cos(turned) + from_y * sin(turned) - from_x + moved[1] * left, from_y * cos(turned) - from_x * sin(turned) - from_y + moved[2] * left)

/// Goes through a list of transforms, one for each part of the turn
/proc/realspace_play_swing(thing, list/steps)
	var/atom/target = thing // or an image, for which it's the same
	target.transform = steps[1]
	var/time = REALSPACE_SWING_TIME / (length(steps) - 1)
	animate(target, transform = steps[2], time = time, flags = ANIMATION_END_NOW)
	for(var/i in 3 to length(steps))
		animate(transform = steps[i], time = time)

/// The transforms for something that belongs this far from the middle. Things keep upright unless they turn along.
/proc/realspace_swing_steps(matrix/normal, from_x, from_y, angle, list/moved, turns_along)
	. = list()
	for(var/left in GLOB.realspace_swing_parts)
		var/matrix/step = matrix(normal)
		if(turns_along)
			step.Turn(-angle * left)
		var/list/offset = realspace_swing_offset(from_x, from_y, angle, moved, left)
		step.Translate(offset[1], offset[2])
		. += step

/// Shows everybody how it turned to where it is now
/datum/realspace_vehicle/proc/swing(old_dir, list/old_middle)
	if(!swings)
		return
	var/angle = SIMPLIFY_DEGREES(dir2angle(dir) - dir2angle(old_dir))
	if(angle > 180)
		angle -= 360
	var/list/middle = get_middle()
	var/list/moved = list(old_middle[1] - middle[1], old_middle[2] - middle[2])
	for(var/obj/structure/realspace/piece AS in pieces)
		if(!swings_along(piece))
			continue
		var/list/size = get_icon_dimensions(piece.icon)
		var/from_x = piece.x * ICON_SIZE_X - middle[1] + piece.pixel_x + piece.pixel_w + (size["width"] - ICON_SIZE_X) / 2
		var/from_y = piece.y * ICON_SIZE_Y - middle[2] + piece.pixel_y + piece.pixel_z + (size["height"] - ICON_SIZE_Y) / 2
		realspace_play_swing(piece, realspace_swing_steps(piece.transform, from_x, from_y, angle, moved, TRUE))
	swing_cargo(angle, middle, moved)
	for(var/mob/living/rider AS in riders)
		var/datum/realspace_station/station = get_station(rider)
		if(rider.client && !station?.camera_eye)
			swing_view(rider, angle, middle, moved)

/datum/realspace_vehicle/proc/swings_along(obj/structure/realspace/piece)
	return TRUE

/datum/realspace_vehicle/proc/swing_cargo(angle, list/middle, list/moved)
	for(var/turf/spot AS in footprint)
		for(var/atom/movable/thing AS in spot)
			if(!is_piece(thing) && is_aboard(thing))
				realspace_play_swing(thing, realspace_swing_steps(thing.transform, spot.x * ICON_SIZE_X - middle[1], spot.y * ICON_SIZE_Y - middle[2], angle, moved, FALSE))

/// How far somebody's eyes are from the middle of their tile when they're not moving, in pixels
/datum/realspace_vehicle/proc/get_view_offset(mob/living/viewer)
	var/list/perch = perched[viewer]
	return perch ? list(perch[2], perch[3]) : list(0, 0)

/// Takes somebody's view along to their new place, and turns what's only drawn for them
/datum/realspace_vehicle/proc/swing_view(mob/living/rider, angle, list/middle, list/moved)
	var/turf/place = get_turf(rider)
	var/list/eyes = get_view_offset(rider)
	rider.client.realspace_eyes = null
	var/from_x = place.x * ICON_SIZE_X - middle[1] + eyes[1]
	var/from_y = place.y * ICON_SIZE_Y - middle[2] + eyes[2]
	var/time = REALSPACE_SWING_TIME / (length(GLOB.realspace_swing_parts) - 1)
	for(var/i in 1 to length(GLOB.realspace_swing_parts))
		var/list/offset = realspace_swing_offset(from_x, from_y, angle, moved, GLOB.realspace_swing_parts[i])
		switch(i)
			if(1)
				rider.client.pixel_w = eyes[1] + offset[1]
				rider.client.pixel_z = eyes[2] + offset[2]
			if(2)
				animate(rider.client, pixel_w = eyes[1] + offset[1], pixel_z = eyes[2] + offset[2], time = time, flags = ANIMATION_END_NOW)
			else
				animate(pixel_w = eyes[1] + offset[1], pixel_z = eyes[2] + offset[2], time = time)
	for(var/image/picture in get_swinging_images(rider))
		realspace_play_swing(picture, realspace_swing_steps(picture.transform, from_x, from_y, angle, moved, TRUE))

/datum/realspace_vehicle/proc/get_swinging_images(mob/living/rider)
	return list(sight_images[rider], night_images[rider])

// ---- Bigger on the inside ----

/// Only what's outside. For those inside it all turns around them instead.
/datum/realspace_vehicle/pocket/swings_along(obj/structure/realspace/piece)
	return piece.outside

/// The planes they're on are turned as a whole, so they have to be turned back to stay upright
/datum/realspace_vehicle/pocket/swing_cargo(angle, list/middle, list/moved)
	slides.Cut()
	for(var/turf/spot AS in footprint)
		for(var/atom/movable/thing AS in spot)
			if(is_piece(thing) || !is_aboard(thing))
				continue
			var/list/steps = list()
			for(var/left in GLOB.realspace_swing_parts)
				var/matrix/step = matrix(thing.transform)
				step.Turn(angle * left)
				steps += step
			realspace_play_swing(thing, steps)

/datum/realspace_vehicle/pocket/get_swinging_images(mob/living/rider)
	return list(night_images[rider])

/datum/realspace_vehicle/pocket/swing_view(mob/living/rider, angle, list/middle, list/moved)
	. = ..()
	if(sees_outside(rider))
		return
	var/turf/place = get_turf(rider)
	var/list/eyes = get_view_offset(rider)
	var/list/views = list() // how far their view is from where it belongs
	for(var/left in GLOB.realspace_swing_parts)
		views += list(realspace_swing_offset(place.x * ICON_SIZE_X - middle[1] + eyes[1], place.y * ICON_SIZE_Y - middle[2] + eyes[2], angle, moved, left))
	for(var/atom/movable/screen/plane_master/master AS in get_realspace_planes(rider) + rider.hud_used?.get_true_plane_masters(REALSPACE_ICON_PLANE))
		var/list/steps = list()
		for(var/i in 1 to length(views))
			var/matrix/step = matrix(master.transform)
			step.Translate(views[i][1], views[i][2]) // what's on it has moved by this much the other way
			step.Turn(-angle * GLOB.realspace_swing_parts[i])
			steps += step
		realspace_play_swing(master, steps)
	var/list/pictures = list(sight_images[rider])
	if(glow_images[rider])
		pictures += glow_images[rider]
	for(var/image/picture in pictures)
		var/turf/anchor = get_turf(picture.loc)
		var/from_x = (anchor.x - place.x) * ICON_SIZE_X - eyes[1]
		var/from_y = (anchor.y - place.y) * ICON_SIZE_Y - eyes[2]
		var/list/steps = list()
		for(var/i in 1 to length(views))
			var/matrix/step = matrix(picture.transform)
			step.Translate(from_x, from_y)
			step.Turn(-angle * GLOB.realspace_swing_parts[i])
			step.Translate(views[i][1] - from_x, views[i][2] - from_y)
			steps += step
		realspace_play_swing(picture, steps)
