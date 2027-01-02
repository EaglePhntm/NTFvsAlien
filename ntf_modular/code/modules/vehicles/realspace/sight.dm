/*
 * What people inside can see of the outside.
 *
 * Tiles behind closed walls are black, and only dimmed for whoever sits at the wheel or the gun. Which ones only depends on where somebody is in the vehicle and on which
 * walls can be seen through, so the picture is stuck to the floor and moves along by itself. It only has to be looked
 * at again when somebody moves inside or a wall changes, and every combination is worked out once and then kept.
 */
/datum/realspace_vehicle
	/// Rider = the black picture they get
	var/list/sight_images = list()
	/// Driver or gunner = the light and the green tint their night vision cameras give them
	var/list/night_images = list()

/// Finished pictures, by vehicle type, facing, position, and everything that can be seen through
GLOBAL_LIST_EMPTY(realspace_sight_cache)

/datum/realspace_vehicle/proc/refresh_all_sight()
	if(!built)
		return
	for(var/mob/living/rider AS in riders)
		refresh_sight(rider)

/datum/realspace_vehicle/proc/clear_night_vision(mob/living/rider)
	if(!night_images[rider])
		return
	rider.client?.images -= night_images[rider]
	night_images -= rider

/datum/realspace_vehicle/proc/clear_sight(mob/living/rider)
	clear_night_vision(rider)
	if(!sight_images[rider])
		return
	rider.client?.images -= sight_images[rider]
	sight_images -= rider

/datum/realspace_vehicle/proc/refresh_sight(mob/living/rider)
	clear_night_vision(rider)
	var/obj/structure/realspace/frame/floor = footprint[get_turf(rider)]
	if(!built || !rider.client || !(rider in riders) || !floor?.slot)
		clear_sight(rider)
		return
	refresh_night_vision(rider, floor, get_camera_views(rider, TRUE))
	if(has_free_view(rider))
		clear_sight(rider)
		return
	var/list/openings = get_openings(is_driver(rider), get_deck(rider))
	var/list/cameras = get_camera_views(rider)
	var/list/camera_keys = list()
	for(var/list/view AS in cameras)
		camera_keys += view.Join(",")
	var/deck = get_deck(rider)
	var/key = "[type]|[deck]|[dir]|[floor.slot.forward],[floor.slot.right]|[openings.Join(",")]|[camera_keys.Join(";")]"
	var/mutable_appearance/cached = GLOB.realspace_sight_cache[key]
	if(!cached)
		if(length(GLOB.realspace_sight_cache) > 400)
			GLOB.realspace_sight_cache.Cut()
		cached = draw_sight(floor.slot, openings, cameras, deck)
		GLOB.realspace_sight_cache[key] = cached
	show_darkness(rider, get_darkness(floor, cached, !get_station(rider)))

/// Gives somebody their black picture, instead of the one they had
/datum/realspace_vehicle/proc/show_darkness(mob/living/rider, image/picture)
	if(sight_images[rider])
		rider.client.images -= sight_images[rider]
	sight_images[rider] = picture
	rider.client.images += picture

/datum/realspace_vehicle/proc/get_darkness(obj/structure/realspace/frame/floor, mutable_appearance/drawn, solid)
	var/image/picture = image(null, floor)
	picture.overlays = drawn.overlays
	SET_PLANE_EXPLICIT(picture, ABOVE_LIGHTING_PLANE, floor)
	// Together, or tiles next to each other would show a seam
	picture.appearance_flags = KEEP_TOGETHER|RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
	if(solid) // only soft on the outside of its edges, or something would show through there
		picture.filters = filter(type = "drop_shadow", x = 0, y = 0, size = REALSPACE_SIGHT_BLUR, color = "#000000")
	else
		picture.alpha = REALSPACE_SIGHT_DARKNESS
		picture.filters = filter(type = "blur", size = REALSPACE_SIGHT_BLUR)
	picture.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	return picture

/// Lights up what the night vision cameras cover, for whoever has them on
/datum/realspace_vehicle/proc/refresh_night_vision(mob/living/rider, obj/structure/realspace/frame/floor, list/cameras)
	var/list/night_cameras = list()
	var/list/camera_keys = list()
	for(var/list/view AS in cameras)
		if(view[6] == REALSPACE_NIGHT_VISION)
			night_cameras += list(view)
			camera_keys += view.Join(",")
	if(!length(night_cameras))
		return
	var/key = "night|[type]|[dir]|[floor.slot.forward],[floor.slot.right]|[camera_keys.Join(";")]"
	var/mutable_appearance/cached = GLOB.realspace_sight_cache[key]
	if(!cached)
		cached = draw_night_vision(floor.slot, night_cameras)
		GLOB.realspace_sight_cache[key] = cached
	// First it gets brighter, where it isn't already, and then all of it turns green
	var/list/pictures = list()
	for(var/mode in list(BLEND_ADD, BLEND_MULTIPLY))
		var/image/picture = image(null, floor)
		picture.overlays = cached.overlays
		SET_PLANE_EXPLICIT(picture, LIGHTING_PLANE, floor)
		picture.layer = LIGHTING_MASK_LAYER + TOPDOWN_LAYER + length(pictures) * 0.01 // or the darkness of every tile south of us would be drawn over it
		picture.blend_mode = mode
		picture.color = mode == BLEND_ADD ? REALSPACE_NIGHT_VISION_LIGHT : REALSPACE_NIGHT_VISION_TINT
		picture.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
		picture.appearance_flags = KEEP_TOGETHER|RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
		picture.filters = filter(type = "blur", size = REALSPACE_NIGHT_VISION_BLUR)
		pictures += picture
	night_images[rider] = pictures
	rider.client.images += pictures

/// Somebody looking through a single camera isn't looking out of the vehicle at all
/datum/realspace_vehicle/proc/has_free_view(mob/living/rider)
	var/datum/realspace_station/station = get_station(rider)
	return station?.camera_eye || get_deck(rider) == REALSPACE_ROOF_DECK

/datum/realspace_vehicle/proc/is_driver(mob/living/rider)
	var/obj/structure/realspace/seat/driver/seat = rider.buckled
	return istype(seat) && seat.vehicle == src

/// Sides of the vehicle which can be seen through, as the side and how far along it. For the driver, or anybody else.
/datum/realspace_vehicle/proc/get_openings(driving, deck)
	. = list()
	for(var/datum/realspace_slot/slot AS in slots)
		if(!ispath(slot.path, /obj/structure/realspace/wall))
			continue
		var/obj/structure/realspace/wall/wall = slot.piece
		if(deck && slot.deck && slot.deck != deck)
			continue
		if(wall?.density && !wall.broken && wall.see_through != REALSPACE_WINDOW && !(driving && wall.see_through == REALSPACE_VISION_SLIT))
			continue
		switch(SIMPLIFY_DEGREES(slot.angle))
			if(0)
				. += "front[slot.right]"
			if(90)
				. += "left[slot.forward]"
			if(180)
				. += "back[slot.right]"
			if(270)
				. += "right[slot.forward]"

/// What somebody sees by other means than looking past the walls
/datum/realspace_vehicle/proc/get_camera_views(mob/living/rider, even_if_off = FALSE)
	var/datum/realspace_station/station = get_station(rider)
	if(!station)
		return list()
	return station.get_periscope() + station.get_camera_views(even_if_off)

/// The room somebody on a deck is in: how far it is from the back and the left, and its size
/datum/realspace_vehicle/proc/get_room(deck)
	if(deck != 2 || !length(cockpit_tiles))
		return list(0, 0, length, width)
	var/list/forwards = list()
	var/list/rights = list()
	for(var/datum/realspace_slot/slot AS in slots)
		if(ispath(slot.path, /obj/structure/realspace/part/cockpit_floor))
			forwards |= slot.forward
			rights |= slot.right
	return list(min(forwards), min(rights), length(forwards), length(rights))

/// Whether the hull lets somebody at one place in the vehicle see a tile. All in the vehicle's own coordinates.
/datum/realspace_vehicle/proc/can_see_offset(from_forward, from_right, forward, right, list/openings, list/cameras, list/room = list(0, 0, length, width))
	var/back = room[1]
	var/left = room[2]
	if(forward >= back && forward < back + room[3] && right >= left && right < left + room[4])
		return TRUE
	var/d_forward = forward - from_forward
	var/d_right = right - from_right
	// How far along the line it leaves through the side, and through the front or back
	var/through_side = d_right ? ((d_right > 0 ? left + room[4] - 0.5 : left - 0.5) - from_right) / d_right : INFINITY
	var/through_end = d_forward ? ((d_forward > 0 ? back + room[3] - 0.5 : back - 0.5) - from_forward) / d_forward : INFINITY
	if(through_side <= through_end + 0.001)
		if(opens_at(d_right > 0 ? "right" : "left", from_forward + d_forward * through_side, back, room[3], openings))
			return TRUE
	if(through_end <= through_side + 0.001)
		if(opens_at(d_forward > 0 ? "front" : "back", from_right + d_right * through_end, left, room[4], openings))
			return TRUE
	for(var/list/view AS in cameras)
		if(realspace_camera_covers(forward - view[1], right - view[2], view[3], view[4], view[5]))
			return TRUE
	return FALSE

/// Whether there's an opening at a point along one side. Exactly between two walls either of them will do.
/datum/realspace_vehicle/proc/opens_at(side, where, start, side_length, list/openings)
	var/end = start + side_length - 1
	return ("[side][clamp(round(where - 0.01, 1), start, end)]" in openings) || ("[side][clamp(round(where + 0.01, 1), start, end)]" in openings)

/// Whether a camera covers something this far forward and right of it
/proc/realspace_camera_covers(forward, right, angle, view_range, field_of_view)
	if(max(abs(forward), abs(right)) > view_range)
		return FALSE
	var/ahead = forward * cos(angle) - right * sin(angle)
	var/aside = right * cos(angle) + forward * sin(angle)
	if(ahead <= 0)
		return FALSE
	return arctan(ahead, abs(aside)) <= field_of_view * 0.5

/// Whether somebody inside can see a turf past the walls
/datum/realspace_vehicle/proc/can_rider_see(mob/living/rider, turf/spot)
	var/obj/structure/realspace/frame/floor = footprint[get_turf(rider)]
	if(!floor || has_free_view(rider))
		return TRUE
	var/list/local = world_to_local(spot.x - floor.x, spot.y - floor.y)
	return can_see_offset(floor.slot.forward, floor.slot.right, floor.slot.forward + local[1], floor.slot.right + local[2], get_openings(is_driver(rider), get_deck(rider)), get_camera_views(rider), get_room(get_deck(rider)))

/// Turns a distance on the map into one forward and to the right
/datum/realspace_vehicle/proc/world_to_local(dx, dy)
	switch(dir)
		if(NORTH)
			return list(dy, dx)
		if(SOUTH)
			return list(-dy, -dx)
		if(EAST)
			return list(dx, -dy)
	return list(-dx, dy)

/// Draws a wide tile in a row of the picture
/proc/realspace_sight_strip(start, run, dy, strip_color)
	var/mutable_appearance/strip = mutable_appearance('icons/effects/alphacolors.dmi', "")
	strip.color = strip_color
	strip.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	strip.transform = matrix(run, 0, (start + (run - 1) / 2) * 32, 0, 1, dy * 32)
	return strip

/// Draws a black box, with its sides in pixels from the middle of the tile somebody is on
/proc/realspace_sight_box(west, south, east, north)
	var/mutable_appearance/box = mutable_appearance('icons/effects/alphacolors.dmi', "")
	box.color = "#000000"
	box.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	box.transform = matrix((east - west) / 32, 0, (west + east) / 2, 0, (north - south) / 32, (south + north) / 2)
	return box

/// What to draw for some dark tiles next to each other
/datum/realspace_vehicle/proc/get_dark_strips(datum/realspace_slot/from, list/room, start, run, dy)
	return list(realspace_sight_strip(start, run, dy, "#000000"))

/// Draws light on everything outside which the given cameras cover
/datum/realspace_vehicle/proc/draw_night_vision(datum/realspace_slot/from, list/cameras)
	var/mutable_appearance/result = new
	var/list/strips = list()
	for(var/dy in -REALSPACE_SIGHT_RANGE to REALSPACE_SIGHT_RANGE)
		var/run_start = null
		for(var/dx in -REALSPACE_SIGHT_RANGE to REALSPACE_SIGHT_RANGE + 1)
			var/lit = FALSE
			if(dx <= REALSPACE_SIGHT_RANGE)
				var/list/local = world_to_local(dx, dy)
				for(var/list/view AS in cameras)
					if(realspace_camera_covers(from.forward + local[1] - view[1], from.right + local[2] - view[2], view[3], view[4], view[5]))
						lit = !is_bay_place(from.forward + local[1], from.right + local[2])
						break
			if(lit)
				if(isnull(run_start))
					run_start = dx
			else if(!isnull(run_start))
				var/mutable_appearance/strip = realspace_sight_strip(run_start, dx - run_start, dy, "#ffffff")
				strips += strip
				run_start = null
	result.overlays = strips
	return result

/// Draws the black picture. Tiles next to each other in a row become one wide one.
/datum/realspace_vehicle/proc/draw_sight(datum/realspace_slot/from, list/openings, list/cameras, deck)
	var/list/room = get_room(deck)
	var/mutable_appearance/result = new
	var/list/strips = list()
	for(var/dy in -REALSPACE_SIGHT_RANGE to REALSPACE_SIGHT_RANGE)
		var/run_start = null
		for(var/dx in -REALSPACE_SIGHT_RANGE to REALSPACE_SIGHT_RANGE + 1)
			var/dark = FALSE
			if(dx <= REALSPACE_SIGHT_RANGE)
				var/list/local = world_to_local(dx, dy)
				dark = !can_see_offset(from.forward, from.right, from.forward + local[1], from.right + local[2], openings, cameras, room)
				var/bay = is_bay_place(from.forward + local[1], from.right + local[2])
				if(bay)
					var/mutable_appearance/rest = dark ? get_bay_darkness(dx, dy, bay) : null
					if(rest)
						strips += rest
					dark = FALSE
			if(dark)
				if(isnull(run_start))
					run_start = dx
				continue
			if(isnull(run_start))
				continue
			strips += get_dark_strips(from, room, run_start, dx - run_start, dy)
			run_start = null
	result.overlays = strips
	return result
