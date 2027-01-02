/*
 * What the truck from pocket.dm looks like.
 *
 * Its tiles hold several places each, so most of those have to be drawn somewhere else than where they are. How far away
 * that is only comes in nine kinds, and there's a plane for each. From outside all of these are in their usual place, and
 * what's in there is hidden. For somebody inside, the planes are moved apart on their own screen until every place is
 * next to the ones it should be next to.
 *
 * What they see of the world outside is never stretched or slid along the inside: the seats line up with the real tailgate, and
 * the cab with the real windshield, and from there on both are the same size. So walking looks like walking anywhere else, and
 * getting in at the tailgate changes nothing at all. That makes the inside longer than the truck really is, so the cab and the
 * seats don't fit in the same picture. It changes over at the partition, and nobody sees out past that one. The planes only move
 * there; for every other step it's just their eyes that do. Clicks end up on whatever is drawn there.
 *
 * People further away can only see who's inside through a big hole, where a wall is gone or a door is open. Through the small
 * holes in a wreck they just see the flash when somebody shoots out of it. Change visible_through to have it otherwise.
 *
 * Right in front of a hole they see the inside as somebody just behind it would, but only what fits in the outline of the truck
 * around the hole, two tiles deep or one for a small hole. It gets darker further in, and the rest is still the hull.
 */

/datum/realspace_vehicle/pocket
	/// How long the change of view that's being made should take
	var/sliding = 0
	/// Things gliding from one place to the next = list(when they started, how long it takes, how far off they were in pixels)
	var/list/slides = list()
	/// Whoever is just being put in their place, so that it's too early to work out what they see
	var/atom/movable/settling
	/// People outside who look in through a hole = list(the turf behind it, how big it is, row and column they see it from, slot of the wall)
	var/list/peekers = list()
	/// Pieces = what they look like from inside to those people, on top of the hull instead of in place of it
	var/list/peek_images = list()
	var/peek_timer
	/// People = the lights inside, as they see them
	var/list/glow_images = list()
	/// How many rows and columns away from its real place everything is for whoever's view is being worked out
	var/list/sight_shift = list(0, 0)
	/// The row and column of whoever that is, if they're inside
	var/list/sight_place
	/// How far that person's eyes are from the middle of their tile, in pixels
	var/list/sight_offset = list(0, 0)
	/**
	 * The size of the hole it takes for people further away to see who's behind it. The hull looks closed from there whatever
	 * is missing, so with REALSPACE_BIG_HOLE whoever is inside looks like they're sticking out through it.
	 */
	var/visible_through = INFINITY

/atom/movable/screen/plane_master/realspace
	name = "Expanded vehicle, 0 forward"
	documentation = "What's in one part of a vehicle that's bigger on the inside. It's moved to the side for people who can see all of the inside. Hidden as long as there are no such vehicles."
	plane = REALSPACE_PLANE_ROW_0
	render_relay_planes = list(RENDER_PLANE_GAME_WORLD)
	multiz_scaled = FALSE
	/// How far from where it really is something on this has to be drawn
	var/rows = 0
	var/aside = 0

/atom/movable/screen/plane_master/realspace/row_1
	name = "Expanded vehicle, 1 forward"
	plane = REALSPACE_PLANE_ROW_1
	rows = 1
	aside = 0

/atom/movable/screen/plane_master/realspace/row_2
	name = "Expanded vehicle, 2 forward"
	plane = REALSPACE_PLANE_ROW_2
	rows = 2
	aside = 0

/atom/movable/screen/plane_master/realspace/row_3
	name = "Expanded vehicle, 3 forward"
	plane = REALSPACE_PLANE_ROW_3
	rows = 3
	aside = 0

/atom/movable/screen/plane_master/realspace/row_4
	name = "Expanded vehicle, 4 forward"
	plane = REALSPACE_PLANE_ROW_4
	rows = 4
	aside = 0

/atom/movable/screen/plane_master/realspace/aside_0
	name = "Expanded vehicle, 0 forward and 1 right"
	plane = REALSPACE_PLANE_ASIDE_0
	rows = 0
	aside = 1

/atom/movable/screen/plane_master/realspace/aside_1
	name = "Expanded vehicle, 1 forward and 1 right"
	plane = REALSPACE_PLANE_ASIDE_1
	rows = 1
	aside = 1

/atom/movable/screen/plane_master/realspace/aside_2
	name = "Expanded vehicle, 2 forward and 1 right"
	plane = REALSPACE_PLANE_ASIDE_2
	rows = 2
	aside = 1

/atom/movable/screen/plane_master/realspace/aside_4
	name = "Expanded vehicle, 4 forward and 1 right"
	plane = REALSPACE_PLANE_ASIDE_4
	rows = 4
	aside = 1

/atom/movable/screen/plane_master/realspace/Initialize(mapload, datum/hud/hud_owner, datum/plane_master_group/home, offset = 0)
	start_hidden = !length(GLOB.fake_z_rooms)
	return ..()

/atom/movable/screen/plane_master/realspace/show_to(mob/mymob)
	force_hidden = !length(GLOB.fake_z_rooms)
	return ..()

/// These cost everybody a bit for as long as they're there, so they only are when there's something to draw on them
/proc/toggle_realspace_planes()
	var/hidden = !length(GLOB.fake_z_rooms)
	for(var/mob/viewer AS in GLOB.player_list)
		for(var/atom/movable/screen/plane_master/realspace/master AS in get_realspace_planes(viewer))
			if(hidden)
				master.hide_plane(viewer)
			else if(master.force_hidden)
				master.unhide_plane(viewer)

/proc/get_realspace_planes(mob/viewer)
	. = list()
	for(var/plane in GLOB.realspace_planes)
		. += viewer?.hud_used?.get_true_plane_masters(plane)

GLOBAL_LIST_INIT(realspace_planes, list(REALSPACE_PLANE_ROW_0, REALSPACE_PLANE_ROW_1, REALSPACE_PLANE_ROW_2, REALSPACE_PLANE_ROW_3, REALSPACE_PLANE_ROW_4, REALSPACE_PLANE_ASIDE_0, REALSPACE_PLANE_ASIDE_1, REALSPACE_PLANE_ASIDE_2, REALSPACE_PLANE_ASIDE_4))

/proc/realspace_same_matrix(matrix/first, matrix/second)
	return first && second && first.a == second.a && first.b == second.b && first.c == second.c && first.d == second.d && first.e == second.e && first.f == second.f

// ---- Planes ----

/// How many rows and columns from where it really is a place is drawn
/datum/realspace_vehicle/pocket/proc/get_shift(row, column)
	return list(row - get_row_forward(row), column - get_column_right(column))

/datum/realspace_vehicle/pocket/proc/get_place_plane(row, column)
	var/list/shift = get_shift(row, column)
	if(shift[2])
		switch(shift[1])
			if(0)
				return REALSPACE_PLANE_ASIDE_0
			if(1)
				return REALSPACE_PLANE_ASIDE_1
			if(2)
				return REALSPACE_PLANE_ASIDE_2
		return REALSPACE_PLANE_ASIDE_4
	switch(shift[1])
		if(0)
			return REALSPACE_PLANE_ROW_0
		if(1)
			return REALSPACE_PLANE_ROW_1
		if(2)
			return REALSPACE_PLANE_ROW_2
		if(3)
			return REALSPACE_PLANE_ROW_3
	return REALSPACE_PLANE_ROW_4

/datum/realspace_vehicle/pocket/proc/update_plane(atom/movable/thing)
	if(QDELETED(thing) || !footprint[thing.loc])
		return
	if(is_piece(thing))
		var/obj/structure/realspace/piece = thing
		if(piece.outside)
			return
	else if(!is_aboard(thing))
		return
	var/list/place = get_place(thing)
	if(!place)
		return
	var/new_plane = get_place_plane(place[1], place[2])
	if(PLANE_TO_TRUE(thing.plane) != new_plane)
		SET_PLANE_EXPLICIT(thing, new_plane, thing)

/datum/realspace_vehicle/pocket/proc/restore_plane(atom/movable/thing)
	if(PLANE_TO_TRUE(thing.plane) in GLOB.realspace_planes)
		SET_PLANE_EXPLICIT(thing, initial(thing.plane), thing)

/// Fire and smoke are only on the tile once, so they get a picture of themselves in all the other places there
/datum/realspace_vehicle/pocket/proc/show_everywhere(atom/movable/thing)
	if(QDELETED(thing) || !footprint[thing.loc])
		return
	var/list/local = get_local(thing.loc)
	var/list/pictures = list()
	for(var/row in get_tile_rows(local[1]))
		for(var/column in get_tile_columns(local[2]))
			if(get_place_deck(row, column) == 1)
				SET_PLANE_EXPLICIT(thing, get_place_plane(row, column), thing)
				continue
			var/mutable_appearance/copy = mutable_appearance(thing.icon, thing.icon_state, thing.layer)
			copy.color = thing.color
			copy.alpha = thing.alpha
			SET_PLANE_EXPLICIT(copy, get_place_plane(row, column), thing)
			pictures += copy
	thing.add_overlay(pictures)

/// The pictures of the hull from inside go with the first place on the tile, like the floor
/datum/realspace_vehicle/pocket/update_interior_image(obj/structure/realspace/piece)
	. = ..()
	var/image/inside = interior_images[piece]
	if(!inside)
		return
	var/list/place = get_place(piece)
	if(place)
		SET_PLANE_EXPLICIT(inside, get_place_plane(place[1], place[2]), piece)
	var/image/peek = peek_images[piece]
	if(!peek)
		peek = image(null, piece)
		peek_images[piece] = peek
		for(var/mob/living/peeker AS in peekers)
			peeker.client?.images |= peek
	peek.appearance = inside.appearance
	peek.dir = inside.dir // isn't part of the appearance
	peek.override = FALSE

/datum/realspace_vehicle/pocket/remove_interior_image(obj/structure/realspace/piece)
	for(var/mob/living/peeker AS in peekers)
		peeker.client?.images -= peek_images[piece]
	peek_images -= piece
	return ..()

// ---- Who sees what ----

/// How far everything is from its real place for somebody, or null if they don't see the inside
/datum/realspace_vehicle/pocket/proc/get_view_shift(mob/living/viewer)
	var/list/hole = peekers[viewer]
	var/list/place
	if(hole)
		place = hole[3]
	else if((viewer in riders) && !sees_outside(viewer))
		place = get_place(get_outermost(viewer))
	return place && get_shift(place[1], place[2])

/// Somebody themselves, or the mech they're in
/datum/realspace_vehicle/pocket/proc/get_outermost(atom/movable/thing)
	while(ismovable(thing.loc))
		thing = thing.loc
	return thing

/// Whether a row is part of the cab. The doorway in the partition still belongs to the seats.
/datum/realspace_vehicle/pocket/proc/is_cab(row)
	return row > REALSPACE_PARTITION_ROW

/// How many rows and columns a place is drawn from where it really is, for somebody in the same part of the truck
/datum/realspace_vehicle/pocket/proc/get_drawn_shift(row, column)
	. = get_shift(row, column)
	if(is_cab(row))
		.[1] -= REALSPACE_POCKET_ROWS - length

/// Their eyes are where they're drawn, instead of on the tile they're really on
/datum/realspace_vehicle/pocket/get_view_offset(mob/living/viewer)
	if(!built || !(viewer in riders) || peekers[viewer] || sees_outside(viewer))
		return list(0, 0)
	var/list/place = get_place(get_outermost(viewer))
	if(!place)
		return list(0, 0)
	var/list/shift = get_drawn_shift(place[1], place[2])
	var/list/offset = local_to_world(shift[1], shift[2])
	return list(offset[1] * ICON_SIZE_X, offset[2] * ICON_SIZE_Y)

/client
	/// Which part of a vehicle that's bigger on the inside they're in = list(the vehicle, whether it's the cab), or null
	var/list/realspace_part
	/// How their eyes last moved in there = list(when, how long it takes, pixels to the right they started from, pixels up), or null
	var/list/realspace_eyes

/// Puts a plane or picture in its place
/proc/realspace_put(thing, matrix/place)
	var/atom/target = thing // or an image, for which it's the same
	if(realspace_same_matrix(target.transform, place)) // it may still be turning along with the vehicle
		return
	target.transform = place
	animate(target, transform = place, time = 0, flags = ANIMATION_END_NOW)

/**
 * Moves somebody's eyes along with them. It starts from the same place and takes the same time as slide() does for their
 * body, so that one always stays in the middle of the screen. Going through the partition, they first go to where the
 * doorway is in the other part.
 */
/datum/realspace_vehicle/pocket/proc/move_eyes(mob/living/viewer, list/offset)
	var/client/watcher = viewer.client
	var/list/place = built && (viewer in riders) && !peekers[viewer] && !sees_outside(viewer) && get_place(get_outermost(viewer))
	var/list/part = place ? list(REF(src), is_cab(place[1])) : null
	var/list/old_part = watcher.realspace_part
	watcher.realspace_part = part
	var/list/jump
	if(part && old_part?[1] == part[1] && old_part[2] != part[2])
		var/rows = REALSPACE_POCKET_ROWS - length
		jump = local_to_world(part[2] ? -rows : rows, 0)
	else if(watcher.pixel_w == offset[1] && watcher.pixel_z == offset[2])
		return
	var/list/last = watcher.realspace_eyes
	var/start_w = watcher.pixel_w
	var/start_z = watcher.pixel_z
	if(last)
		var/remaining = last[2] ? clamp(1 - (world.time - last[1]) / last[2], 0, 1) : 0
		start_w += (last[3] - start_w) * remaining
		start_z += (last[4] - start_z) * remaining
	if(jump)
		start_w += jump[1] * ICON_SIZE_X
		start_z += jump[2] * ICON_SIZE_Y
	watcher.realspace_eyes = list(world.time, sliding, start_w, start_z)
	watcher.pixel_w = start_w
	watcher.pixel_z = start_z
	animate(watcher, pixel_w = offset[1], pixel_z = offset[2], time = sliding, flags = ANIMATION_END_NOW)

/// Whoever they play next may be somewhere else
/mob/Login()
	. = ..()
	if(client)
		client.realspace_part = null
		client.realspace_eyes = null
		if(client.pixel_w || client.pixel_z)
			animate(client, pixel_w = 0, pixel_z = 0, time = 0)

/// Moves the planes to where somebody should see them
/datum/realspace_vehicle/pocket/proc/refresh_view(mob/living/viewer)
	if(settling && get_outermost(viewer) == settling)
		return
	var/list/old_lights = glow_images[viewer]
	if(!viewer.client)
		glow_images -= viewer
		return
	var/list/shift = built && get_view_shift(viewer)
	var/list/eyes = get_view_offset(viewer)
	move_eyes(viewer, eyes)
	if(!shift)
		clear_glow(viewer)
		realspace_move_planes(viewer, null, dir, eyes)
		return
	var/list/hole = peekers[viewer]
	realspace_move_planes(viewer, shift, dir, eyes, hole)
	if(!cabin_lights_on || !has_power())
		clear_glow(viewer)
		return
	var/list/lights = list()
	if(hole)
		var/list/offset = get_peek_offset(hole)
		var/image/spill = image('ntf_modular/icons/effects/realspace_peek.dmi', hole[1], get_peek_state(hole), dir = dir)
		spill.pixel_x = offset[1] - ICON_SIZE_X // it's three tiles wide and high
		spill.pixel_y = offset[2] - ICON_SIZE_Y
		lights += spill
	else // red lamps in the back and a white one in the cab
		lights += get_light_image(shift, eyes, -0.6, REALSPACE_PARTITION_ROW - 0.5, "#7a3a30")
		lights += get_light_image(shift, eyes, REALSPACE_PARTITION_ROW - 0.5, REALSPACE_POCKET_ROWS - 0.1, "#8a887c")
	for(var/image/light AS in lights)
		SET_PLANE_EXPLICIT(light, O_LIGHTING_VISUAL_PLANE, light.loc)
		light.blend_mode = BLEND_ADD
		light.color ||= "#8f887c"
		light.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/image/old_light = length(old_lights) == length(lights) ? old_lights[1] : null
	var/image/new_light = lights[1]
	if(!hole && old_light?.loc == new_light.loc)
		for(var/i in 1 to length(lights))
			new_light = lights[i]
			old_light = old_lights[i]
			realspace_put(old_light, new_light.transform)
		viewer.client.images |= old_lights // they may have a new client
		return
	clear_glow(viewer)
	glow_images[viewer] = lights
	viewer.client.images += lights

/datum/realspace_vehicle/pocket/proc/clear_glow(mob/living/viewer)
	viewer.client?.images -= glow_images[viewer]
	glow_images -= viewer

/**
 * The dark is stuck to the inside instead of to whoever is looking, so that it stays put while they walk. What's
 * drawn is counted from their place, so it's put there first, and all of it is then moved like the rest of the inside.
 */
/datum/realspace_vehicle/pocket/get_darkness(obj/structure/realspace/frame/floor, mutable_appearance/drawn, solid)
	var/obj/structure/realspace/frame/anchor = footprint[get_known_turf()]
	. = ..(anchor, drawn, solid)
	var/image/picture = .
	var/list/place = sight_place || list(floor.slot.forward, floor.slot.right)
	var/list/inside = local_to_world(place[1], place[2])
	var/mutable_appearance/holder = new
	holder.overlays = drawn.overlays
	holder.transform = matrix(1, 0, inside[1] * ICON_SIZE_X, 0, 1, inside[2] * ICON_SIZE_Y)
	picture.overlays = list(holder)
	var/list/offset = local_to_world(-sight_shift[1] - anchor.slot.forward, -sight_shift[2] - anchor.slot.right)
	picture.transform = matrix(1, 0, offset[1] * ICON_SIZE_X + sight_offset[1], 0, 1, offset[2] * ICON_SIZE_Y + sight_offset[2])

/datum/realspace_vehicle/pocket/show_darkness(mob/living/rider, image/picture)
	var/image/old_picture = sight_images[rider]
	if(old_picture?.loc != picture.loc)
		return ..()
	old_picture.overlays = picture.overlays
	if(old_picture.alpha != picture.alpha)
		old_picture.alpha = picture.alpha
		old_picture.filters = picture.filters
	realspace_put(old_picture, picture.transform)
	rider.client.images |= old_picture // they may have a new client

/// Light over the rows between two places, and the walls next to them
/datum/realspace_vehicle/pocket/proc/get_light_image(list/shift, list/eyes, from_row, to_row, light_color)
	var/turf/known = footprint[1]
	var/obj/structure/realspace/frame/anchor = footprint[known]
	var/ahead = (from_row + to_row) / 2 - shift[1] - anchor.slot.forward
	var/aside = 1 - shift[2] - anchor.slot.right
	var/list/offset = local_to_world(ahead, aside)
	var/upright = dir & (NORTH|SOUTH)
	var/long = to_row - from_row
	var/wide = REALSPACE_POCKET_COLUMNS + (upright ? 0.25 : 1.35)
	var/image/light = image('icons/effects/alphacolors.dmi', anchor, "")
	light.color = light_color
	light.appearance_flags = RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
	light.transform = matrix(upright ? wide : long, 0, offset[1] * ICON_SIZE_X + eyes[1], 0, upright ? long : wide, offset[2] * ICON_SIZE_Y + eyes[2])
	return light

/// Turns a distance forward and to the right into one east and north
/datum/realspace_vehicle/pocket/proc/local_to_world(ahead, aside, facing = dir)
	switch(facing)
		if(NORTH)
			return list(aside, ahead)
		if(SOUTH)
			return list(-aside, -ahead)
		if(EAST)
			return list(ahead, -aside)
	return list(-ahead, aside)

/// The name of the picture for what can be seen through a hole. With _shade behind it, it's how dark that gets further in.
/datum/realspace_vehicle/pocket/proc/get_peek_state(list/hole)
	var/datum/realspace_slot/slot = hole[4]
	. = hole[2] == "small" ? "small_" : ""
	switch(SIMPLIFY_DEGREES(slot.angle))
		if(0)
			return "[.]front_[slot.right]"
		if(90)
			return "[.]left_[slot.forward]"
		if(180)
			return "[.]back_[slot.right]"
	return "[.]right_[slot.forward]"

/// How far the middle of that picture is from the tile behind the hole, in pixels. It's drawn on the whole truck, like the hull is.
/datum/realspace_vehicle/pocket/proc/get_peek_offset(list/hole)
	var/datum/realspace_slot/slot = hole[4]
	var/list/back_left = local_to_world(-slot.forward, -slot.right)
	var/list/front_right = local_to_world(length - 1 - slot.forward, width - 1 - slot.right)
	var/lengthwise = dir & (EAST|WEST) // the original isn't in the middle of its tiles
	return list((back_left[1] + front_right[1]) * ICON_SIZE_X / 2 + (lengthwise ? -8 : 24), (back_left[2] + front_right[2]) * ICON_SIZE_Y / 2 + (lengthwise ? 16 : 0))

/**
 * Puts the planes next to each other on somebody's screen, for a place that's drawn this many rows and columns from where
 * it is. Without that they're all in their real places. With a hole, only what can be seen through it is shown.
 */
/datum/realspace_vehicle/pocket/proc/realspace_move_planes(mob/viewer, list/shift, facing, list/eyes, list/hole)
	var/turf/center = get_turf(viewer)
	var/turf/behind = hole?[1]
	var/list/window = hole && center && get_peek_offset(hole)
	var/icon/shape = window && icon('ntf_modular/icons/effects/realspace_peek.dmi', get_peek_state(hole), facing)
	var/icon/shade = window && icon('ntf_modular/icons/effects/realspace_peek.dmi', "[get_peek_state(hole)]_shade", facing)
	for(var/atom/movable/screen/plane_master/realspace/master AS in get_realspace_planes(viewer))
		var/matrix/place = matrix()
		if(shift)
			var/list/offset = local_to_world(master.rows - shift[1], master.aside - shift[2], facing)
			place.Translate(offset[1] * ICON_SIZE_X + eyes[1], offset[2] * ICON_SIZE_Y + eyes[2])
		realspace_put(master, place)
		master.remove_filter(list("realspace_peek", "realspace_shade"))
		if(!window)
			continue
		var/x = (behind.x - center.x) * ICON_SIZE_X + window[1] - place.c
		var/y = (behind.y - center.y) * ICON_SIZE_Y + window[2] - place.f
		master.add_filter("realspace_peek", 1, alpha_mask_filter(x, y, shape))
		// An image would do as well, but those catch clicks for whatever they're attached to
		master.add_filter("realspace_shade", 2, layering_filter(shade, x = x, y = y, blend_mode = BLEND_INSET_OVERLAY))

/datum/realspace_vehicle/pocket/get_icon_offset(atom/movable/thing)
	var/list/place = get_place(thing)
	if(!place)
		return ..()
	var/list/shift = get_shift(place[1], place[2])
	var/list/offset = local_to_world(shift[1], shift[2])
	return list(offset[1] * ICON_SIZE_X, offset[2] * ICON_SIZE_Y)

/// These are drawn where they belong inside already, so all that's left is to put whoever is looking in their real place
/datum/realspace_vehicle/pocket/update_icon_view(mob/living/viewer)
	if(!viewer.client || (settling && get_outermost(viewer) == settling))
		return
	. = ..()
	var/list/shift = built && get_view_shift(viewer)
	var/list/offset = shift ? local_to_world(-shift[1], -shift[2]) : list(0, 0)
	var/list/eyes = get_view_offset(viewer)
	for(var/atom/movable/screen/plane_master/master AS in viewer.hud_used?.get_true_plane_masters(REALSPACE_ICON_PLANE))
		realspace_put(master, matrix(1, 0, offset[1] * ICON_SIZE_X + eyes[1], 0, 1, offset[2] * ICON_SIZE_Y + eyes[2]))

/**
 * Makes something glide over from the place it was in. Whoever's view moves along at the same time sees themselves stay put.
 * This can't be ANIMATION_PARALLEL: clients keep drawing something on the plane it had before the first of those for as
 * long as any of them are running, so whoever keeps walking would jump around by whole tiles.
 */
/datum/realspace_vehicle/pocket/proc/slide(atom/movable/thing, rows, columns, time)
	var/list/offset = local_to_world(rows, columns)
	var/end_w = thing.pixel_w
	var/end_z = thing.pixel_z
	var/start_w = -offset[1] * ICON_SIZE_X
	var/start_z = -offset[2] * ICON_SIZE_Y
	// Steps don't take a whole number of ticks, so it's often not quite there yet from the last one
	var/list/last = slides[thing]
	if(last)
		var/remaining = clamp(1 - (world.time - last[1]) / last[2], 0, 1)
		start_w += last[3] * remaining
		start_z += last[4] * remaining
	slides[thing] = list(world.time, time, start_w, start_z)
	thing.pixel_w = end_w + start_w
	thing.pixel_z = end_z + start_z
	// Without ending the last one it's still drawn on the plane that one started on
	animate(thing, pixel_w = end_w, pixel_z = end_z, time = time, flags = ANIMATION_END_NOW)

/datum/realspace_vehicle/pocket/proc/note_sight(mob/living/rider)
	var/list/place = get_place(get_outermost(rider))
	sight_shift = place ? get_shift(place[1], place[2]) : list(0, 0)
	sight_place = place
	sight_offset = get_view_offset(rider)

/datum/realspace_vehicle/pocket/refresh_sight(mob/living/rider)
	if(settling && get_outermost(rider) == settling)
		return
	note_sight(rider)
	. = ..()
	refresh_view(rider)

/// Counted from where they're drawn, because that's what the outside is lined up with
/datum/realspace_vehicle/pocket/can_rider_see(mob/living/rider, turf/spot)
	note_sight(rider)
	var/obj/structure/realspace/frame/floor = footprint[get_turf(rider)]
	if(!floor || has_free_view(rider))
		return TRUE
	var/list/local = world_to_local(spot.x - floor.x - sight_offset[1] / ICON_SIZE_X, spot.y - floor.y - sight_offset[2] / ICON_SIZE_Y)
	return can_see_offset(floor.slot.forward, floor.slot.right, floor.slot.forward + local[1], floor.slot.right + local[2], get_openings(is_driver(rider), get_deck(rider)), get_camera_views(rider), get_room(get_deck(rider)))

/datum/realspace_vehicle/pocket/refresh_all_sight()
	for(var/atom/movable/thing AS in concealed)
		if(ismob(thing)) // which way they are from there has changed if it turned
			hide_status_icons(thing)
	. = ..()
	for(var/mob/living/peeker AS in peekers)
		refresh_view(peeker)

/datum/realspace_vehicle/pocket/refresh_interior(mob/living/rider)
	. = ..()
	refresh_view(rider)

/// The lights inside are part of everybody's view here
/// Its rooms have their own light
/datum/realspace_vehicle/pocket/is_shut_in(turf/spot)
	return FALSE

/datum/realspace_vehicle/pocket/update_cabin_glow()
	return

/datum/realspace_vehicle/pocket/add_rider(mob/living/rider)
	if(peekers[rider])
		remove_peeker(rider)
	return ..()

/// It's all one room, and has to be counted from where it's drawn
/datum/realspace_vehicle/pocket/get_room(deck)
	return list(-sight_shift[1], -sight_shift[2], REALSPACE_POCKET_ROWS, REALSPACE_POCKET_COLUMNS)

/// The walls are drawn around that, partly over the tiles next to it, so the dark has to stop where they do
/datum/realspace_vehicle/pocket/get_dark_strips(datum/realspace_slot/from, list/room, start, run, dy)
	var/list/corner = local_to_world(room[1] - from.forward, room[2] - from.right)
	var/list/opposite = local_to_world(room[1] + room[3] - 1 - from.forward, room[2] + room[4] - 1 - from.right)
	var/half = ICON_SIZE_ALL / 2
	var/hull_west = min(corner[1], opposite[1]) * ICON_SIZE_X - half - (dir == WEST ? REALSPACE_HULL_FRONT : REALSPACE_HULL_SIDE)
	var/hull_east = max(corner[1], opposite[1]) * ICON_SIZE_X + half + (dir == EAST ? REALSPACE_HULL_FRONT : REALSPACE_HULL_SIDE)
	var/hull_south = min(corner[2], opposite[2]) * ICON_SIZE_Y - half - REALSPACE_HULL_UPRIGHT
	var/hull_north = max(corner[2], opposite[2]) * ICON_SIZE_Y + half + REALSPACE_HULL_UPRIGHT
	var/west = start * ICON_SIZE_X - half
	var/east = (start + run) * ICON_SIZE_X - half
	var/south = dy * ICON_SIZE_Y - half
	var/north = south + ICON_SIZE_Y
	if(east <= hull_west || west >= hull_east || north <= hull_south || south >= hull_north)
		return ..()
	. = list()
	if(west < hull_west)
		. += realspace_sight_box(west, south, hull_west, north)
	if(east > hull_east)
		. += realspace_sight_box(hull_east, south, east, north)
	west = max(west, hull_west)
	east = min(east, hull_east)
	if(south < hull_south)
		. += realspace_sight_box(west, south, east, hull_south)
	if(north > hull_north)
		. += realspace_sight_box(west, hull_north, east, north)

/// Whether somebody sees out through a wall in this row. Never past the partition, because the outside isn't lined up with the other side.
/datum/realspace_vehicle/pocket/proc/can_see_out_at(row)
	return !sight_place || is_cab(row) == is_cab(sight_place[1])

/datum/realspace_vehicle/pocket/get_openings(driving, deck)
	. = list()
	for(var/datum/realspace_slot/slot AS in slots)
		if(!ispath(slot.path, /obj/structure/realspace/wall))
			continue
		var/obj/structure/realspace/wall/wall = slot.piece
		if(wall?.density && !wall.broken && wall.see_through != REALSPACE_WINDOW && !(driving && wall.see_through == REALSPACE_VISION_SLIT))
			continue
		var/side
		switch(SIMPLIFY_DEGREES(slot.angle))
			if(0)
				side = "front"
			if(90)
				side = "left"
			if(180)
				side = "back"
			if(270)
				side = "right"
		if(side == "left" || side == "right")
			for(var/row in get_tile_rows(slot.forward))
				if(can_see_out_at(row))
					. += "[side][row - sight_shift[1]]"
			continue
		if(!can_see_out_at(side == "front" ? REALSPACE_POCKET_ROWS - 1 : 0))
			continue
		for(var/column in (istype(wall, /obj/structure/realspace/wall/door) ? list(1) : get_tile_columns(slot.right)))
			. += "[side][column - sight_shift[2]]"

// ---- From outside ----

/datum/realspace_vehicle/pocket/proc/get_side_wall(turf/spot)
	var/side = get_side_direction(!get_local(spot)[2])
	for(var/obj/structure/realspace/wall/wall in spot)
		if(wall.vehicle == src && wall.dir == side)
			return wall

/// How well something can be seen through a place where a wall goes: a wreck only has small holes in it
/datum/realspace_vehicle/pocket/proc/get_hole(obj/structure/realspace/wall/wall)
	if(!wall?.density)
		return REALSPACE_BIG_HOLE
	return wall.broken ? REALSPACE_SMALL_HOLE : REALSPACE_NO_HOLE

/// The place right behind a wall in the middle of its tile, as a row and column
/datum/realspace_vehicle/pocket/proc/get_place_behind(datum/realspace_slot/slot)
	switch(SIMPLIFY_DEGREES(slot.angle))
		if(0)
			return list(REALSPACE_POCKET_ROWS - 1, slot.right)
		if(180)
			return list(0, slot.right)
	return list(get_tile_rows(slot.forward)[1], slot.right ? 2 : 0)

/**
 * The decks on a tile which people further away can see. They're all drawn in the same spot from there, so it's only one for
 * each hole: that of whoever is closest to it.
 */
/datum/realspace_vehicle/pocket/proc/get_shown_decks(turf/spot)
	. = list()
	var/datum/realspace_slot/frame_slot = astype(footprint[spot], /obj/structure/realspace/frame)?.slot
	if(!frame_slot || !built)
		return
	for(var/datum/realspace_slot/slot AS in slots)
		if(slot.forward != frame_slot.forward || slot.right != frame_slot.right || !ispath(slot.path, /obj/structure/realspace/wall) || get_hole(slot.piece) < visible_through)
			continue
		var/list/behind = get_place_behind(slot)
		var/closest = INFINITY
		var/deck = get_place_deck(behind[1], behind[2])
		var/list/people = list()
		for(var/mob/living/person in spot)
			if(is_aboard(person))
				people += person
		for(var/mob/living/person AS in people)
			var/list/place = get_place(person)
			var/distance = abs(place[1] - behind[1]) + abs(place[2] - behind[2]) * REALSPACE_POCKET_ROWS
			if(slot.angle == 180 && place[2] != 1 && slot.right) // the tailgate only shows the aisle
				continue
			if(distance < closest)
				closest = distance
				deck = get_deck(person)
		. |= deck
	// The aisle is on the tiles on the right, but it can be seen past the seats on the left as well
	var/turf/left = frame_slot.right && get_step(spot, get_side_direction(TRUE))
	if(!left || !footprint[left] || get_hole(get_side_wall(left)) < visible_through)
		return
	for(var/mob/living/person in left)
		if(is_aboard(person))
			return
	var/closest = INFINITY
	var/seen
	for(var/mob/living/person in spot)
		var/list/place = is_aboard(person) && get_place(person)
		if(!place)
			continue
		var/distance = abs(place[1] - get_tile_rows(frame_slot.forward)[1]) + place[2] * REALSPACE_POCKET_ROWS
		if(distance < closest)
			closest = distance
			seen = get_deck(person)
	if(seen)
		. |= seen

/datum/realspace_vehicle/pocket/is_holed(turf/spot)
	return !is_sealed(spot)

/datum/realspace_vehicle/pocket/is_sealed(turf/spot)
	return !length(get_shown_decks(spot))

/datum/realspace_vehicle/pocket/update_concealment(atom/movable/thing, sealed)
	if(is_piece(thing))
		sealed = TRUE // seats without a floor under them look odd from outside
	else if(!sealed)
		sealed = !(get_deck(thing) in get_shown_decks(thing.loc))
	if(sealed)
		return ..(thing, TRUE)
	reveal(thing)

/datum/realspace_vehicle/pocket/refresh_concealment(turf/spot, with_right = TRUE)
	. = ..()
	var/list/local = with_right && footprint[spot] && get_local(spot)
	if(local && !local[2])
		refresh_concealment(get_step(spot, get_side_direction(FALSE)), FALSE)
	if(built && !peek_timer)
		check_peekers()

/// Lets people right in front of a hole of any size look in. Keeps looking for as long as there are any holes.
/datum/realspace_vehicle/pocket/proc/check_peekers()
	deltimer(peek_timer)
	peek_timer = null
	var/list/looking = list()
	var/any_open = FALSE
	if(built && !QDELETED(src))
		for(var/datum/realspace_slot/slot AS in slots)
			if(!ispath(slot.path, /obj/structure/realspace/wall) || get_hole(slot.piece) == REALSPACE_NO_HOLE)
				continue
			var/turf/spot = slot_turf(slot)
			if(!footprint[spot])
				continue
			any_open = TRUE
			for(var/mob/living/person in get_step(spot, turn(dir, slot.angle)))
				if(person.client && !(person in riders) && !person.stat && isnull(underneath[person]))
					looking[person] = list(spot, get_hole(slot.piece) == REALSPACE_BIG_HOLE ? "big" : "small", get_place_behind(slot), slot)
	for(var/mob/living/peeker AS in peekers.Copy())
		var/list/hole = looking[peeker]
		var/list/old_hole = peekers[peeker]
		if(!hole || hole[1] != old_hole[1] || hole[2] != old_hole[2] || hole[3][1] != old_hole[3][1] || hole[3][2] != old_hole[3][2] || hole[4] != old_hole[4])
			remove_peeker(peeker)
	for(var/mob/living/person AS in looking)
		if(!peekers[person])
			add_peeker(person, looking[person])
	if(any_open)
		peek_timer = addtimer(CALLBACK(src, PROC_REF(check_peekers)), 0.3 SECONDS, TIMER_STOPPABLE)

/// What they see stays where it is on their screen, so it has to follow the hole as soon as they take a step
/datum/realspace_vehicle/pocket/proc/on_peeker_moved(mob/living/person)
	SIGNAL_HANDLER
	check_peekers()
	if(peekers[person])
		refresh_view(person)

/datum/realspace_vehicle/pocket/proc/add_peeker(mob/living/person, list/hole)
	peekers[person] = hole
	RegisterSignal(person, COMSIG_MOVABLE_MOVED, PROC_REF(on_peeker_moved))
	RegisterSignal(person, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(on_rider_sight))
	RegisterSignal(person, COMSIG_QDELETING, PROC_REF(remove_peeker))
	on_rider_sight(person)
	for(var/piece in peek_images)
		person.client?.images |= peek_images[piece]
	refresh_view(person)

/datum/realspace_vehicle/pocket/proc/remove_peeker(mob/living/person)
	SIGNAL_HANDLER
	if(!peekers[person])
		return
	peekers -= person
	UnregisterSignal(person, list(COMSIG_MOB_UPDATE_SIGHT, COMSIG_QDELETING, COMSIG_MOVABLE_MOVED))
	if(person.see_invisible == INVISIBILITY_REALSPACE_INTERIOR)
		person.set_invis_see(initial(person.see_invisible))
		if(!QDELETED(person))
			person.update_sight()
	for(var/piece in peek_images)
		person.client?.images -= peek_images[piece]
	refresh_view(person)

/// Somebody shot out through this. That's all there is to see of them from further away, so it has to be clear where it came from.
/obj/structure/realspace/wall/proc/show_shot()
	if(isturf(loc))
		new /obj/effect/temp_visual/realspace_shot(loc, dir)

/obj/effect/temp_visual/realspace_shot
	icon = 'icons/obj/items/projectiles.dmi'
	icon_state = "muzzle_flash"
	layer = REALSPACE_WALL_LAYER + 0.02
	randomdir = FALSE
	duration = 0.3 SECONDS
	light_system = MOVABLE_LIGHT
	light_range = 3
	light_power = 1
	light_color = COLOR_VERY_SOFT_YELLOW

/obj/effect/temp_visual/realspace_shot/Initialize(mapload, towards)
	. = ..()
	setDir(towards)
	pixel_x = 20 * (!!(towards & EAST) - !!(towards & WEST))
	pixel_y = 20 * (!!(towards & NORTH) - !!(towards & SOUTH))
	transform = matrix().Turn(dir2angle(towards))
	set_light_on(TRUE)
