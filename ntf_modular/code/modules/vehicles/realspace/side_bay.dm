/*
 * Bays along the sides of the cabin with the machinery and the gun in them, so that they aren't in the way.
 *
 * They only exist in what riders see. Everything in them is really on the vehicle's own tiles, where it's hit, repaired and
 * replaced as usual, but it's drawn past the edge of them, on top of whatever is out there. Nobody can walk in, so they never
 * have to agree with the map. The wall on that side is drawn on the far side of the bay.
 *
 * A side is 1 for the right and -1 for the left.
 */
/datum/realspace_vehicle
	/// What's in the bay on the right = for each direction, how many pixels to the right and up of its place on the next tile it's drawn, and how far it's turned. Each is drawn over the ones before it.
	var/list/bay_parts
	/// The same for the left
	var/list/left_bay_parts

/datum/realspace_vehicle/proc/get_bay_parts(side)
	return side == 1 ? bay_parts : left_bay_parts

/datum/realspace_vehicle/proc/get_bay_path(obj/structure/realspace/piece, side)
	for(var/path in get_bay_parts(side))
		if(istype(piece, path))
			return path

/// Which of the bays a piece is in, or 0
/datum/realspace_vehicle/proc/get_bay_side(obj/structure/realspace/piece)
	if(!piece.slot || !(bay_parts || left_bay_parts))
		return 0
	if(istype(piece, /obj/structure/realspace/wall))
		var/angle = SIMPLIFY_DEGREES(piece.slot.angle)
		if(bay_parts && angle == 270 && piece.slot.right == width - 1)
			return 1
		return (left_bay_parts && angle == 90 && !piece.slot.right) ? -1 : 0
	if(get_bay_path(piece, 1))
		return 1
	return get_bay_path(piece, -1) ? -1 : 0

/// Which way from the cabin a bay is, in tiles east and north
/datum/realspace_vehicle/proc/get_bay_step(side = 1)
	return realspace_dir_offset(turn(dir, -90 * side))

/// How far it reaches over the next tile, in pixels. Things stand upright in it, so it has to be deeper when it's above or below the cabin.
/datum/realspace_vehicle/proc/get_bay_depth(side = 1)
	if(!get_bay_parts(side))
		return 0
	if(side == -1)
		return ICON_SIZE_ALL
	switch(dir)
		if(EAST)
			return 28
		if(WEST)
			return 30
	return 22

/// Which bay a place next to the cabin, in the vehicle's own coordinates, belongs to
/datum/realspace_vehicle/proc/is_bay_place(forward, right)
	if(forward < 0 || forward >= length)
		return 0
	if(right == width)
		return bay_parts ? 1 : 0
	return (right == -1 && left_bay_parts) ? -1 : 0

/// Which bay reaches over a turf
/datum/realspace_vehicle/proc/is_bay_turf(turf/spot)
	if(!(bay_parts || left_bay_parts) || !length(footprint) || !spot)
		return 0
	var/turf/known = footprint[1]
	var/obj/structure/realspace/frame/anchor = footprint[known]
	if(!anchor?.slot || spot.z != known.z)
		return 0
	var/list/offset = world_to_local(spot.x - known.x, spot.y - known.y)
	return is_bay_place(anchor.slot.forward + offset[1], anchor.slot.right + offset[2])

/// Whether the mouse is on a bay, going by the turf under it and where on the screen it is ("column:pixel,row:pixel")
/datum/realspace_vehicle/proc/is_over_bay(turf/spot, screen_loc)
	var/side = is_bay_turf(spot)
	if(!side)
		return FALSE
	var/list/bay_step = get_bay_step(side)
	var/list/parts = splittext(screen_loc, ",")
	var/list/place = splittext(parts[bay_step[1] ? 1 : 2], ":")
	var/pixel = text2num(place[length(place)])
	if(bay_step[1] + bay_step[2] < 0)
		pixel = ICON_SIZE_ALL + 1 - pixel
	return pixel <= get_bay_depth(side)

/// Moves the picture of something into its bay, and draws the floor and the far side under it
/datum/realspace_vehicle/proc/place_in_bay(obj/structure/realspace/piece, image/inside)
	var/side = get_bay_side(piece)
	if(side)
		var/list/bay_step = get_bay_step(side)
		inside.pixel_x = bay_step[1] * ICON_SIZE_X - piece.pixel_x
		inside.pixel_y = bay_step[2] * ICON_SIZE_Y - piece.pixel_y
		inside.dir = SOUTH
		if(istype(piece, /obj/structure/realspace/wall))
			inside.icon_state = "[side == 1 ? "bay" : "left_bay"]_rim_[dir]_[piece.slot.forward]"
			inside.layer = REALSPACE_BAY_LAYER + 0.03
			return
		var/path = get_bay_path(piece, side)
		var/list/parts = get_bay_parts(side)
		var/list/place = parts[path]["[dir]"]
		inside.pixel_x += place[1]
		inside.pixel_y += place[2]
		inside.transform = place[3] ? matrix().Turn(place[3]) : null
		inside.layer = REALSPACE_BAY_LAYER + 0.02 + parts.Find(path) * 0.001
		inside.overlays = piece.overlays
		inside.color = piece.color
		return
	var/obj/structure/realspace/frame/floor = piece
	if(!istype(floor) || !floor.slot)
		return
	var/list/floors = list()
	for(side in list(1, -1))
		if(!is_bay_place(floor.slot.forward, floor.slot.right + side))
			continue
		var/list/bay_step = get_bay_step(side)
		var/mutable_appearance/picture = mutable_appearance(initial(floor.icon), "[side == 1 ? "bay" : "left_bay"]_floor_[dir]_[floor.slot.forward]", REALSPACE_BAY_LAYER)
		picture.pixel_x = bay_step[1] * ICON_SIZE_X
		picture.pixel_y = bay_step[2] * ICON_SIZE_Y
		floors += picture
	if(!length(floors))
		return
	inside.overlays = floors
	place_bay_glow(floor)

/// The cabin lights shine in there as well, and it's as dark without them
/datum/realspace_vehicle/proc/place_bay_glow(obj/structure/realspace/frame/floor)
	if(!floor.slot)
		return
	var/list/wider = list(0, 0)
	var/list/shifted = list(0, 0)
	for(var/side in list(1, -1))
		if(!is_bay_place(floor.slot.forward, floor.slot.right + side))
			continue
		var/list/bay_step = get_bay_step(side)
		for(var/axis in 1 to 2)
			wider[axis] += abs(bay_step[axis]) * get_bay_depth(side)
			shifted[axis] += bay_step[axis] * get_bay_depth(side) / 2
	if(!wider[1] && !wider[2])
		return
	for(var/image/light in list(cabin_glow[floor], cabin_shade[floor]))
		light.transform = matrix(1 + wider[1] / ICON_SIZE_X, 0, shifted[1], 0, 1 + wider[2] / ICON_SIZE_Y, shifted[2])

/// Darkness over what a bay leaves of a tile, counted in tiles from whoever is looking. Null if it covers all of it.
/datum/realspace_vehicle/proc/get_bay_darkness(dx, dy, side)
	var/list/bay_step = get_bay_step(side)
	var/depth = get_bay_depth(side)
	if(depth >= ICON_SIZE_ALL)
		return null
	var/west = (dx - 0.5) * ICON_SIZE_X
	var/south = (dy - 0.5) * ICON_SIZE_Y
	return realspace_sight_box(
		west + (bay_step[1] > 0 ? depth : 0),
		south + (bay_step[2] > 0 ? depth : 0),
		west + ICON_SIZE_X - (bay_step[1] < 0 ? depth : 0),
		south + ICON_SIZE_Y - (bay_step[2] < 0 ? depth : 0),
	)

/// One step in a cardinal direction, as tiles east and north
/proc/realspace_dir_offset(direction)
	return list(!!(direction & EAST) - !!(direction & WEST), !!(direction & NORTH) - !!(direction & SOUTH))

// ---- What's in it ----

/// Its own engine, which has the alternator built in
/obj/structure/realspace/part/engine/tankette
	name = "tankette engine"
	desc = "A compact diesel engine in a bay beside the crew. The alternator which charges the battery is part of it."
	icon_state = "engine_static"
	has_alternator = TRUE

/obj/structure/realspace/part/engine/tankette/update_icon_state()
	. = ..()
	icon_state = broken ? "engine_broken" : (vehicle?.engine_running ? "engine_on" : "engine_static")

/datum/realspace_vehicle
	/// Shells standing in an open locker = that locker
	var/list/stowed = list()

/**
 * A closet for the gun's shells. It works like any other: a click opens or shuts it, and while it's open the shells stand on
 * the bottom of it, where they are picked up like any other item. What's put down in there is in it once it's shut.
 */
/obj/structure/realspace/part/ammo_locker
	name = "ammo locker"
	desc = "A steel locker for tank ammo, within reach of the gunner."
	icon = 'icons/obj/structures/closet.dmi'
	icon_state = "commander_safe"
	damaged_icon = null
	rebuild_material = /obj/item/stack/sheet/metal
	rebuild_amount = 5
	var/open = FALSE
	/// How many fit in it
	var/capacity = 6
	/// What's standing in it while it's open, from the back to the front
	var/list/obj/item/laid_out = list()

/obj/structure/realspace/part/ammo_locker/Destroy()
	empty_out()
	return ..()

/obj/structure/realspace/part/ammo_locker/examine(mob/user)
	. = ..()
	var/list/shells = get_shells()
	. += span_notice("It's [open ? "open" : "shut"], and holds [length(get_stored())] of [capacity].")
	for(var/path in shells)
		var/obj/item/shell = shells[path][1]
		. += span_notice("[length(shells[path])] x [shell.name]")

/obj/structure/realspace/part/ammo_locker/proc/get_stored()
	return laid_out + contents

/// What's in it, by type
/obj/structure/realspace/part/ammo_locker/proc/get_shells(list/accepted)
	. = list()
	for(var/obj/item/ammo_magazine/tank/shell in get_stored())
		if(!accepted || (shell.type in accepted))
			LAZYADD(.[shell.type], shell)

/obj/structure/realspace/part/ammo_locker/update_icon_state()
	. = ..()
	icon_state = open ? "commander_safe_open" : "commander_safe"
	color = broken ? "#6a5048" : null

/obj/structure/realspace/part/ammo_locker/proc/set_open(new_open)
	if(open == new_open)
		return
	open = new_open
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	update_appearance()
	if(open)
		for(var/obj/item/shell in contents.Copy())
			lay_out(shell)
		return
	for(var/obj/item/shell AS in laid_out.Copy())
		shell.forceMove(src)
	for(var/obj/item/ammo_magazine/tank/shell in loc) // and what somebody put down in front of it
		if(length(contents) >= capacity)
			break
		if(shell.current_rounds <= 0) // nobody needs those in there
			continue
		if(!vehicle || vehicle.is_aboard(shell))
			shell.forceMove(src)

/// Stands something on the bottom of it
/obj/structure/realspace/part/ammo_locker/proc/lay_out(obj/item/shell)
	if(shell in laid_out)
		return
	if(vehicle)
		vehicle.stowed[shell] = src
	shell.forceMove(loc)
	laid_out += shell
	RegisterSignals(shell, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), PROC_REF(on_shell_moved))
	vehicle?.update_concealment(shell, TRUE)
	place_shells()

/// It goes along with the vehicle, and otherwise it has been taken out
/obj/structure/realspace/part/ammo_locker/proc/on_shell_moved(obj/item/source)
	SIGNAL_HANDLER
	if(source.loc == loc && !QDELETED(source))
		return
	let_go(source)
	place_shells()

/// Makes it look like it usually does
/obj/structure/realspace/part/ammo_locker/proc/let_go(obj/item/shell)
	laid_out -= shell
	UnregisterSignal(shell, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	if(vehicle)
		vehicle.stowed -= shell
	shell.icon = initial(shell.icon)
	shell.icon_state = initial(shell.icon_state)
	shell.pixel_x = initial(shell.pixel_x)
	shell.pixel_y = initial(shell.pixel_y)
	shell.layer = initial(shell.layer)
	shell.update_appearance()

/// Three to a row, the second row behind the first
/obj/structure/realspace/part/ammo_locker/proc/place_shells()
	var/image/inside = vehicle?.interior_images[src]
	var/static/list/places = list(list(12, 8), list(16, 8), list(19, 8), list(12, 4), list(16, 4), list(19, 4))
	// The ones in front come last, and are there first
	var/first = max(length(places) - length(laid_out), 0)
	if(length(laid_out) <= 3)
		first = 3
	for(var/i in 1 to length(laid_out))
		var/obj/item/shell = laid_out[i]
		var/list/place = places[min(first + i, length(places))]
		var/mutable_appearance/picture = realspace_shell_picture(shell, place[1], place[2])
		shell.icon = picture.icon
		shell.icon_state = picture.icon_state
		shell.pixel_x = picture.pixel_x + pixel_x + inside?.pixel_x
		shell.pixel_y = picture.pixel_y + pixel_y + inside?.pixel_y
		shell.layer = (inside ? inside.layer : layer) + 0.0005 * i

/obj/structure/realspace/part/ammo_locker/setDir(newdir)
	. = ..()
	place_shells()

/obj/structure/realspace/part/ammo_locker/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(broken)
		balloon_alert(user, "it's jammed!")
		return TRUE
	set_open(!open)
	return TRUE

/obj/structure/realspace/part/ammo_locker/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/ammo_magazine/tank) || user.a_intent == INTENT_HARM)
		return ..()
	if(!open)
		attack_hand(user)
		return TRUE
	if(length(laid_out) >= capacity)
		balloon_alert(user, "it's full!")
		return TRUE
	if(user.transferItemToLoc(I, loc))
		lay_out(I)
	return TRUE

/obj/structure/realspace/part/ammo_locker/proc/empty_out()
	for(var/obj/item/shell AS in laid_out.Copy())
		let_go(shell)
		vehicle?.refresh_concealment(shell.loc)
	for(var/obj/item/thing in contents)
		thing.forceMove(get_turf(src))

/obj/structure/realspace/part/ammo_locker/unmount(turf/destination)
	empty_out()
	return ..()

/obj/structure/realspace/part/ammo_locker/lose_support()
	empty_out()
	return ..()

/obj/structure/realspace/part/ammo_locker/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	empty_out()
	return ..()

/// Where the pictures of shells in the tanks' ammo racks are in their icon: left, up from the bottom, and how wide they are
GLOBAL_LIST_INIT(realspace_shell_pictures, list("ltb" = list(9, 14, 14), "ltaap" = list(20, 6, 7), "tank_autocannon" = list(7, 10, 11)))

/// A single shell or box of them the way it looks in an ammo rack, put down around the middle and with its bottom at the given height
/proc/realspace_shell_picture(obj/item/shell, middle, bottom)
	var/state = initial(shell.icon_state)
	if(state == "ltaap_hv") // the racks have no picture of its own for this one
		state = "ltaap"
	var/mutable_appearance/picture = mutable_appearance('icons/obj/armored/3x3/tank_interior.dmi', "[state]_1")
	for(var/prefix in GLOB.realspace_shell_pictures)
		if(!findtext(state, prefix, 1, length(prefix) + 1))
			continue
		var/list/place = GLOB.realspace_shell_pictures[prefix]
		picture.pixel_x = middle - round(place[3] / 2) - place[1]
		picture.pixel_y = bottom - place[2]
	return picture

// ---- The gun in there ----

/// The gun's breech is mounted on the front wall of the left bay and opens towards the locker, like in the big tank. What's loaded lies in its tray.
/obj/structure/realspace/part/turret/tankette
	name = "tankette gun turret"
	desc = "An armoured turret. The breech of its gun is inside, next to the gunner."

/obj/structure/realspace/part/turret/tankette/examine(mob/user)
	. = ..()
	if(weapon && vehicle && is_inside(user))
		. += span_notice("The gun points [dir2text(facing)]. Put a shell in with your hand, or take out what's in it with an empty one.")

/obj/structure/realspace/part/turret/tankette/style_interior_image(image/inside)
	. = ..()
	if(!vehicle)
		return
	var/list/ahead = realspace_dir_offset(vehicle.dir)
	var/list/aside = vehicle.get_bay_step(-1)
	// The original points east
	var/static/list/places = list("1" = list(2, 1), "2" = list(-2, 4), "4" = list(1, -2), "8" = list(1, 2))
	var/list/place = places["[vehicle.dir]"]
	inside.icon = 'icons/obj/armored/3x3/tank_interior.dmi'
	inside.icon_state = "breech"
	inside.dir = SOUTH
	inside.pixel_x = (ahead[1] + aside[1]) * ICON_SIZE_X + place[1]
	inside.pixel_y = (ahead[2] + aside[2]) * ICON_SIZE_Y + place[2]
	inside.layer = REALSPACE_BAY_LAYER + 0.02
	switch(vehicle.dir)
		if(NORTH)
			inside.transform = matrix().Turn(-90)
		if(SOUTH)
			inside.transform = matrix().Turn(90)
		if(WEST)
			inside.transform = matrix(-1, 0, 0, 0, 1, 0)
		else
			inside.transform = null
	inside.color = broken ? "#8a8078" : (weapon ? null : "#6a6a6a")
	if(!weapon?.ammo)
		inside.overlays = null
		return
	// Upright in the tray, whichever way the breech is turned
	var/static/list/trays = list("1" = list(11, 6), "2" = list(22, 17), "4" = list(10, 17), "8" = list(23, 17))
	var/list/tray = trays["[vehicle.dir]"]
	var/mutable_appearance/loaded = realspace_shell_picture(weapon.ammo, tray[1], tray[2])
	loaded.appearance_flags |= RESET_TRANSFORM
	loaded.layer = inside.layer + 0.001
	if(weapon.ammo.current_rounds <= 0)
		loaded.color = "#a0a0a0"
	inside.overlays = list(loaded)

// ---- Loading ----

/obj/structure/realspace/part/turret
	/// Somebody is putting a shell in, or taking it out
	var/loading = FALSE

/// Whether somebody can work on the breech now. Tells them why not.
/obj/structure/realspace/part/turret/proc/can_work_breech(mob/living/user)
	var/problem
	if(!weapon)
		problem = "no gun!"
	else if(broken)
		problem = "it's broken!"
	else if(loading || user.do_actions)
		problem = "busy!"
	if(problem)
		balloon_alert(user, problem)
	return !problem

/// For as long as they work on it. They can do that while the vehicle moves.
/obj/structure/realspace/part/turret/proc/is_at_breech(mob/living/user)
	return !QDELETED(src) && weapon && !broken && !QDELETED(user) && !user.incapacitated() && is_inside(user)

/// Puts the shell in somebody's hand in the breech
/obj/structure/realspace/part/turret/proc/load_by_hand(obj/item/ammo_magazine/tank/shell, mob/living/user)
	if(!can_work_breech(user))
		return FALSE
	if(weapon.ammo?.current_rounds > 0)
		balloon_alert(user, "already loaded!")
		return FALSE
	loading = TRUE
	stop_fire()
	balloon_alert(user, "loading...")
	if(shell.loading_sound)
		playsound(src, islist(shell.loading_sound) ? pick(shell.loading_sound) : shell.loading_sound, 40)
	var/done = do_after(user, weapon.rearm_time, TRUE, weapon, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(is_at_breech), user), ignore_turf_checks = TRUE)
	loading = FALSE
	if(!done || !load(shell, user))
		return FALSE
	balloon_alert(user, "loaded")
	return TRUE

/// Takes out what's loaded and gives it to them
/obj/structure/realspace/part/turret/proc/unload_by_hand(mob/living/user)
	if(!can_work_breech(user))
		return null
	if(!weapon.ammo)
		balloon_alert(user, "nothing in it!")
		return null
	loading = TRUE
	stop_fire()
	balloon_alert(user, "unloading...")
	var/done = do_after(user, 1 SECONDS, TRUE, weapon, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(is_at_breech), user), ignore_turf_checks = TRUE)
	loading = FALSE
	var/obj/item/ammo_magazine/tank/shell = weapon?.ammo
	if(!done || !shell)
		return null
	weapon.ammo = null
	shell.update_appearance()
	user.put_in_hands(shell)
	update_ammo_hud()
	update_appearance()
	return shell

/obj/structure/realspace/part/turret/attack_hand(mob/living/user)
	. = ..()
	if(. || !vehicle || !is_inside(user))
		return
	INVOKE_ASYNC(src, PROC_REF(unload_by_hand), user)
	return TRUE
