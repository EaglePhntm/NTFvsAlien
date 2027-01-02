/// A piece of a realspace vehicle. Without a vehicle it's just a heavy object.
/obj/structure/realspace
	name = "vehicle piece"
	desc = "A piece of a vehicle."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_parts.dmi'
	icon_state = "frame_steel"
	density = FALSE
	anchored = TRUE
	allow_pass_flags = NONE
	resistance_flags = XENO_DAMAGEABLE|DROPSHIP_IMMUNE|PORTAL_IMMUNE|BANISH_IMMUNE
	max_integrity = 300
	hit_sound = 'sound/effects/metalhit.ogg'
	destroy_sound = null // see obj_destruction()
	soft_armor = list(MELEE = 20, BULLET = 40, LASER = 40, ENERGY = 40, BOMB = 20, BIO = 100, FIRE = 60, ACID = 30)
	/// Vehicle this is mounted on
	var/datum/realspace_vehicle/vehicle
	/// Where on the vehicle this is mounted
	var/datum/realspace_slot/slot
	/// Icon with a damaged version of the icon state, if there is one
	var/damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_parts_damaged.dmi'
	/// The icon states are parts of a picture of the whole vehicle, one for each slot
	var/sliced = FALSE
	/// Outsiders can see this even when the vehicle hides its interior
	var/outside = TRUE
	/// Whether riders see something else than outsiders do
	var/has_interior_look = FALSE
	/// Icon state riders see, if it isn't the usual one
	var/interior_state
	/// It's up on the upper level, and is drawn there
	var/raised = FALSE
	/// What it takes to rebuild this from nothing
	var/obj/item/stack/sheet/rebuild_material = /obj/item/stack/sheet/metal
	var/rebuild_amount = 5
	var/rebuild_time = 5 SECONDS

/obj/structure/realspace/Destroy()
	vehicle?.detach(src)
	return ..()

// The vehicle turns as a whole, so that slots and pieces keep agreeing with each other
/obj/structure/realspace/afterShuttleMove(turf/oldT, list/movement_force, shuttle_dir, shuttle_preferred_direction, move_dir, rotation)
	if(!vehicle)
		return ..()
	. = ..(oldT, movement_force, shuttle_dir, shuttle_preferred_direction, move_dir, 0)
	vehicle.on_shuttle_moved(rotation)

/// Which part of the picture of the whole vehicle is on this tile
/obj/structure/realspace/proc/get_slice()
	return vehicle?.width > 1 ? "[slot.forward]_[slot.right]" : "[slot.forward]"

/// Which side of its tile this is on, going by its angle on the vehicle
/obj/structure/realspace/proc/get_side_name()
	switch(SIMPLIFY_DEGREES(slot.angle))
		if(90)
			return "left"
		if(180)
			return "back"
		if(270)
			return "right"
	return "front"

/// Makes a picture show what riders see instead of this
/obj/structure/realspace/proc/style_interior_image(image/inside)
	inside.icon = isnull(interior_state) ? icon : initial(icon)
	inside.icon_state = isnull(interior_state) ? icon_state : interior_state
	inside.layer = layer
	inside.dir = dir
	inside.pixel_z = raised ? -pixel_z : 0
	inside.color = (broken && !isnull(interior_state)) ? "#8a8078" : null
	vehicle?.place_in_bay(src, inside)

/obj/structure/realspace/update_icon(updates)
	. = ..()
	vehicle?.update_interior_image(src)

/obj/structure/realspace/setDir(newdir)
	. = ..()
	vehicle?.update_interior_image(src)

/// Puts something small on the edge of its tile, on the side it points to
/obj/structure/realspace/proc/place_on_edge(distance)
	pixel_x = 0
	pixel_y = 0
	if(!vehicle)
		return
	switch(dir)
		if(NORTH)
			pixel_y = distance
		if(SOUTH)
			pixel_y = -distance
		if(EAST)
			pixel_x = distance
		if(WEST)
			pixel_x = -distance

/// Shots only hit what's on the level they fly at
/obj/structure/realspace/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(slot?.deck && vehicle?.is_shot_upstairs(proj) != vehicle?.is_upstairs(src))
		return FALSE
	return ..()

/// Called after this has been put in its slot
/obj/structure/realspace/proc/on_mounted()
	return

/// Called when the frame this stands on is gone
/obj/structure/realspace/proc/lose_support()
	qdel(src)

/obj/structure/realspace/examine(mob/user)
	. = ..()
	if(broken)
		. += span_warning("It's broken, and needs to be repaired with a welder.")
	else if(obj_integrity < max_integrity)
		. += span_notice("It's at [round(obj_integrity / max_integrity * 100)]% integrity. A welder would fix that.")
	if(!vehicle)
		return
	var/list/missing = list()
	for(var/datum/realspace_slot/empty AS in vehicle.get_empty_slots(get_turf(user)))
		if(empty.optional)
			continue
		var/obj/item/stack/sheet/material = initial(empty.path.rebuild_material)
		missing += "[initial(empty.path.name)] ([initial(empty.path.rebuild_amount)] [initial(material.name)])"
	if(length(missing))
		. += span_notice("Missing here, and can be rebuilt with sheets: [english_list(missing)].")

/obj/structure/realspace/update_icon_state()
	. = ..()
	icon = (damaged_icon && (broken || obj_integrity < max_integrity * 0.5)) ? damaged_icon : initial(icon)

/obj/structure/realspace/obj_break(damage_flag)
	if(broken)
		return
	broken = TRUE
	visible_message(span_danger("[src] breaks!"))
	play_impact('sound/effects/metal_crash.ogg', 18)
	update_appearance()
	vehicle?.systems_changed()

/obj/structure/realspace/repair_damage(repair_amount, mob/user)
	. = ..()
	if(broken && obj_integrity > integrity_failure)
		broken = FALSE
		on_fixed()
		vehicle?.systems_changed()
	update_appearance()

/// Called when repairs have undone obj_break()
/obj/structure/realspace/proc/on_fixed()
	return

// The parent deletes structures outright at random, vehicle pieces have enough integrity for it to matter
/obj/structure/realspace/ex_act(severity)
	if(QDELETED(src))
		return
	switch(severity)
		if(EXPLODE_DEVASTATE)
			take_damage(600, BRUTE, BOMB)
		if(EXPLODE_HEAVY)
			take_damage(250, BRUTE, BOMB)
		if(EXPLODE_LIGHT)
			take_damage(100, BRUTE, BOMB)
		if(EXPLODE_WEAK)
			take_damage(40, BRUTE, BOMB)

/obj/structure/realspace/welder_act(mob/living/user, obj/item/I)
	if(vehicle?.speed)
		balloon_alert(user, "it's moving!")
		return TRUE
	return welder_repair_act(user, I, 100, 3 SECONDS, 0, SKILL_ENGINEER_METAL, 1)

/obj/structure/realspace/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return
	if(vehicle && user.a_intent != INTENT_HARM && istype(I, /obj/item/stack/sheet))
		vehicle.try_rebuild(I, user)
		return TRUE

/obj/structure/realspace/attack_hand_alternate(mob/living/user)
	. = ..()
	if(.)
		return
	vehicle?.pull_out(user)

// ---- Frame ----

/// The floor of one tile of a vehicle, and the roof over it. Everything else on the tile is held up by it.
/obj/structure/realspace/frame
	name = "vehicle frame"
	desc = "The chassis and floor of a vehicle. If this goes, so does everything standing on it."
	icon_state = "frame_steel"
	layer = REALSPACE_FLOOR_LAYER
	max_integrity = 600
	rebuild_material = /obj/item/stack/sheet/plasteel
	rebuild_amount = 10
	rebuild_time = 10 SECONDS
	has_interior_look = TRUE
	/// Icon state of the roof, null for none
	var/roof_state = "roof_steel"

/obj/structure/realspace/frame/Initialize(mapload)
	. = ..()
	update_appearance()

/obj/structure/realspace/frame/update_icon_state()
	. = ..()
	if(sliced && slot)
		icon_state = "frame_[get_slice()]"
		roof_state = "roof_[get_slice()]"

/obj/structure/realspace/frame/update_overlays()
	. = ..()
	if(vehicle && roof_state)
		var/mutable_appearance/roof = mutable_appearance(icon, roof_state, REALSPACE_ROOF_LAYER)
		for(var/obj/structure/realspace/wall/wall in loc)
			if(wall.vehicle == vehicle && wall.broken)
				roof.alpha = 120
		. += roof
	if(vehicle?.merged_hull)
		// Too faint to see, but it catches clicks on the whole tile. mouse_opacity can't do it: that goes for the darkness stuck to us as well.
		. += mutable_appearance('icons/effects/alphacolors.dmi', "", REALSPACE_WALL_LAYER + 0.03, alpha = 1)

/// The hull covers the whole tile, so to outsiders clicking on the roof means whichever wall is on their side of it
/obj/structure/realspace/frame/Click(location, control, params)
	if(vehicle?.merged_hull && usr)
		var/obj/structure/realspace/piece = get_piece_at(usr, params)
		return piece == src ? ..() : piece.Click(location, control, params)
	if(!vehicle?.hide_interior || !usr || vehicle.footprint[get_turf(usr)])
		return ..()
	var/towards = get_dir(src, usr)
	for(var/obj/structure/realspace/wall/wall in loc)
		if(wall.vehicle == vehicle && (wall.dir & towards))
			return wall.Click(location, control, params)
	return ..()

/obj/structure/realspace/proc/update_clickable()
	mouse_opacity = (vehicle?.merged_hull && outside) ? MOUSE_OPACITY_TRANSPARENT : initial(mouse_opacity)

/obj/structure/realspace/frame/update_clickable()
	return

/// Its breech is in the cabin, where it has to be found like anything else
/obj/structure/realspace/part/turret/update_clickable()
	return

/// Pictures looked up by has_pixel()
GLOBAL_LIST_EMPTY(realspace_click_shapes)

/proc/realspace_has_pixel(file, state, dir, x, y)
	if(!file)
		return FALSE
	var/key = "[file]|[state]|[dir]"
	var/icon/shape = GLOB.realspace_click_shapes[key]
	if(!shape)
		shape = icon(file, state, dir, 1, FALSE)
		GLOB.realspace_click_shapes[key] = shape
	return x >= 1 && y >= 1 && x <= shape.Width() && y <= shape.Height() && shape.GetPixel(x, y)

/// Whether this is drawn at a place on the picture of the tile it's on
/obj/structure/realspace/proc/has_pixel(x, y)
	return realspace_has_pixel(icon, icon_state, dir, x - pixel_x, y - pixel_y)

/// Cameras look the same whichever way they point
/obj/structure/realspace/part/camera/has_pixel(x, y)
	return realspace_has_pixel(icon, icon_state, SOUTH, x - pixel_x, y - pixel_y)

/obj/structure/realspace/part/turret/has_pixel(x, y)
	var/list/offsets = picture_offsets["[dir]"]
	return realspace_has_pixel(turret_icon, get_picture_state(), SOUTH, x - offsets[1], y - offsets[2])

/// The wall riders see at a place on the picture of a tile. With in_front only those which are drawn over what's on the tile.
/datum/realspace_vehicle/proc/get_inside_piece_at(turf/spot, x, y, in_front = FALSE)
	for(var/obj/structure/realspace/wall/wall in spot)
		var/image/inside = interior_images[wall]
		if(!inside || wall.vehicle != src || (in_front && wall.dir == NORTH))
			continue
		if(realspace_has_pixel(inside.icon, inside.icon_state, inside.dir, x - wall.pixel_x - inside.pixel_x, y - wall.pixel_y - inside.pixel_y))
			return wall

/// What somebody is pointing at when they have the mouse on this. Walls go by which side of it they are on.
/obj/structure/realspace/frame/proc/get_piece_at(mob/user, params)
	if(!vehicle?.merged_hull || !user)
		return src
	var/list/modifiers = params2list(params)
	var/at_x = text2num(modifiers["icon-x"])
	var/at_y = text2num(modifiers["icon-y"])
	if(vehicle.footprint[get_turf(user)])
		var/obj/structure/realspace/shown = vehicle.get_inside_piece_at(loc, at_x, at_y)
		if(shown)
			return shown
		var/list/past = list((at_x > ICON_SIZE_X) - (at_x < 1), (at_y > ICON_SIZE_Y) - (at_y < 1))
		if(past[1] || past[2]) // the far side of a bay
			for(var/obj/structure/realspace/wall/wall in loc)
				var/side = wall.vehicle == vehicle ? vehicle.get_bay_side(wall) : 0
				var/list/bay_step = side ? vehicle.get_bay_step(side) : null
				if(bay_step && past[1] == bay_step[1] && past[2] == bay_step[2])
					return wall
		return src
	for(var/obj/structure/realspace/part/turret/turret in vehicle.pieces)
		if(turret.has_pixel(at_x + (x - turret.x) * 32, at_y + (y - turret.y) * 32))
			return turret
	for(var/obj/structure/realspace/part/part in loc)
		if(part.vehicle == vehicle && part.outside && part.has_pixel(at_x, at_y))
			return part
	var/towards = get_dir(src, user)
	for(var/obj/structure/realspace/wall/wall in loc)
		if(wall.vehicle == vehicle && (wall.dir & towards))
			return wall
	return src

// ---- Walls ----

/**
 * A wall along one edge of a frame. Once it's shot up enough it's a wreck: it can be seen through and hardly stops a shot
 * anymore, but there's so little left to hit that only something overwhelming or explosive finishes it off quickly.
 */
/obj/structure/realspace/wall
	name = "vehicle wall"
	desc = "An armoured wall panel."
	icon_state = "c_armoredwall"
	density = TRUE
	atom_flags = ON_BORDER
	layer = REALSPACE_WALL_LAYER
	max_integrity = 400
	integrity_failure = 120
	/// Chance for a hole not to be where a shot hits
	coverage = 60
	explosion_block = EXPLOSION_BLOCK_PROC
	/// Who can see out through this
	var/see_through = REALSPACE_OPAQUE
	/// Extra armour bolted onto this
	var/obj/item/realspace_plate/plate

/obj/structure/realspace/wall/Destroy()
	QDEL_NULL(plate)
	return ..()

/obj/structure/realspace/wall/update_icon_state()
	. = ..()
	if(sliced && slot)
		icon_state = "hull_[get_side_name()]_[get_slice()]"
	alpha = broken ? 120 : 255

/obj/structure/realspace/wall/style_interior_image(image/inside)
	. = ..()
	inside.alpha = alpha
	// People stand in front of the far wall and behind the near one
	if(dir == NORTH)
		inside.layer = REALSPACE_FLOOR_LAYER + 0.01

/// Only those on the same level can walk into it, or have it between them and what they reach for
/obj/structure/realspace/wall/CanAllowThrough(atom/movable/mover, turf/target)
	if(!istype(mover, /atom/movable/projectile) && !shares_fake_z(src, mover))
		return TRUE
	return ..()

/obj/structure/realspace/wall/GetExplosionBlock(explosion_dir)
	if(!density || broken)
		return 0
	return (!explosion_dir || (dir & explosion_dir) || (REVERSE_DIR(dir) & explosion_dir)) ? 1 : 0

/obj/structure/realspace/wall/obj_break(damage_flag)
	. = ..()
	wreck_changed()

/obj/structure/realspace/wall/on_fixed()
	wreck_changed()

/// It can be seen through now, or it can't anymore
/obj/structure/realspace/wall/proc/wreck_changed()
	update_appearance()
	if(!vehicle)
		return
	vehicle.refresh_concealment(loc)
	var/obj/structure/realspace/frame/frame = vehicle.footprint[loc]
	frame?.update_appearance()

/obj/structure/realspace/wall/examine(mob/user)
	. = ..()
	if(vehicle?.get_bay_side(src) && vehicle.footprint[user.loc])
		. += span_notice("Keep walking against this side to climb onto what's in front of it.")
	if(broken)
		. += span_warning("It's barely holding together. You can see right through it, and it won't stop much, but only something overwhelming or explosive will bring it down quickly.")

/// Somebody aiming at a wheel or a turret hits that, not the wall it's mounted on
/obj/structure/realspace/wall/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	var/obj/structure/realspace/part/aimed_at = proj.original_target
	if(istype(aimed_at) && aimed_at.outside && aimed_at.vehicle && aimed_at.vehicle == vehicle)
		return FALSE
	if(src in proj.hit_atoms)
		return FALSE
	return ..() && !try_pierce(proj)

/// Whether a shot misses something in the cabin for any other reason than the walls
/datum/realspace_vehicle/proc/skips_shot(atom/movable/thing, atom/movable/projectile/proj, cardinal_move, uncrossing)
	return FALSE

/**
 * Whether the hull stops a shot before it gets to something in the cabin.
 * Projectiles hit things in the order they happen to be on the turf, so without this the wall may be checked last.
 */
/proc/shielded_by_realspace_wall(atom/movable/thing, atom/movable/projectile/proj, cardinal_move, uncrossing)
	var/obj/structure/realspace/frame/floor = locate() in thing.loc
	var/datum/realspace_vehicle/vehicle = floor?.vehicle
	if(vehicle?.get_deck(thing) && vehicle.is_shot_upstairs(proj) != vehicle.is_upstairs(thing))
		return TRUE // over their heads, or under their feet
	if(vehicle?.skips_shot(thing, proj, cardinal_move, uncrossing))
		return TRUE
	if(!cardinal_move || uncrossing)
		return FALSE
	for(var/obj/structure/realspace/wall/wall in thing.loc)
		if(!shares_fake_z(wall, thing))
			continue
		if(!wall.density || !(wall.dir & REVERSE_DIR(cardinal_move)) || (wall in proj.hit_atoms))
			continue
		var/obj/structure/realspace/part/aimed_at = proj.original_target
		if(istype(aimed_at) && aimed_at.outside && aimed_at.vehicle == wall.vehicle)
			return TRUE
		if(!wall.try_pierce(proj))
			return TRUE
	return FALSE

/mob/living/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(!HAS_TRAIT(src, TRAIT_REALSPACE_RIDER))
		return ..()
	var/settled = proj.settled_hits?[src]
	if(!isnull(settled))
		return settled
	if(shielded_by_realspace_wall(src, proj, cardinal_move, uncrossing))
		return FALSE
	. = ..()
	if(GLOB.fake_z_rooms[loc])
		LAZYSET(proj.settled_hits, src, !!.)

// Carbons answer for precisely aimed shots without asking the parent
/mob/living/carbon/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(!HAS_TRAIT(src, TRAIT_REALSPACE_RIDER))
		return ..()
	var/settled = proj.settled_hits?[src]
	if(!isnull(settled))
		return settled
	if(shielded_by_realspace_wall(src, proj, cardinal_move, uncrossing))
		return FALSE
	. = ..()
	if(GLOB.fake_z_rooms[loc])
		LAZYSET(proj.settled_hits, src, !!.)

/obj/structure/realspace/wall/windshield
	name = "armoured windshield"
	desc = "Thick glass in a steel surround."
	icon_state = "c_windshield"
	see_through = REALSPACE_WINDOW
	soft_armor = list(MELEE = 20, BULLET = 20, LASER = 20, ENERGY = 20, BOMB = 20, BIO = 100, FIRE = 60, ACID = 30)
	/// Whether the steel shutter is down
	var/shuttered = FALSE
	max_integrity = 250
	integrity_failure = 80
	coverage = 30

/obj/structure/realspace/wall/windshield/examine(mob/user)
	. = ..()
	. += span_notice("Its shutter is [shuttered ? "down" : "up"].[vehicle?.footprint[user.loc] ? " Right click to move it." : ""]")

/obj/structure/realspace/wall/windshield/attack_hand_alternate(mob/living/user)
	if(!vehicle || !vehicle.footprint[user.loc] || !isnull(vehicle.underneath[user]))
		return ..()
	set_shuttered(!shuttered)
	balloon_alert(user, shuttered ? "shutter down" : "shutter up")
	return TRUE

/// Trades the view for protection
/obj/structure/realspace/wall/windshield/proc/set_shuttered(new_shuttered)
	shuttered = new_shuttered
	see_through = shuttered ? REALSPACE_VISION_SLIT : REALSPACE_WINDOW
	color = shuttered ? "#707070" : null
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	vehicle?.refresh_all_sight()
	vehicle?.update_cabin_glow()

/obj/structure/realspace/wall/door
	name = "vehicle door"
	desc = "A door in the side of a vehicle. It locks from the inside."
	icon_state = "c_door"
	max_integrity = 350
	integrity_failure = 100
	var/open = FALSE
	var/locked = FALSE

/obj/structure/realspace/wall/door/examine(mob/user)
	. = ..()
	. += span_notice("It's [open ? "open" : "closed"][vehicle?.footprint[user.loc] ? " and [locked ? "locked" : "unlocked"]. Right click to change the lock" : ""].")

/obj/structure/realspace/wall/door/update_icon_state()
	. = ..()
	if(!sliced || !slot)
		icon_state = initial(icon_state)
	if(open)
		icon_state += "_open"

/obj/structure/realspace/wall/door/style_interior_image(image/inside)
	. = ..()
	if(open && !isnull(interior_state))
		inside.icon_state += "_open"

/obj/structure/realspace/wall/door/proc/set_open(new_open)
	if(open == new_open)
		return
	open = new_open
	density = !open
	vehicle?.refresh_concealment(loc)
	vehicle?.refresh_all_sight()
	playsound(src, 'sound/machines/door_open.ogg', 25, TRUE)
	update_appearance()

/// Somebody tries the handle
/obj/structure/realspace/wall/door/proc/try_toggle(mob/living/user)
	if(!isnull(vehicle?.underneath[user]))
		return
	if(!open && locked)
		balloon_alert(user, "locked!")
		return
	set_open(!open)

/obj/structure/realspace/wall/door/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	try_toggle(user)
	return TRUE

/obj/structure/realspace/wall/door/attack_hand_alternate(mob/living/user)
	if(!vehicle || !vehicle.footprint[user.loc] || !isnull(vehicle.underneath[user]))
		return ..()
	locked = !locked
	balloon_alert(user, locked ? "locked" : "unlocked")
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	return TRUE

/obj/structure/realspace/wall/door/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if(xeno_attacker.a_intent == INTENT_HELP && !(xeno_attacker.status_flags & INCORPOREAL))
		try_toggle(xeno_attacker)
		return TRUE
	return ..()

/obj/structure/realspace/wall/door/crowbar_act(mob/living/user, obj/item/I)
	if(open)
		return FALSE
	if(vehicle?.speed)
		balloon_alert(user, "it's moving!")
		return TRUE
	balloon_alert_to_viewers("prying...")
	if(!I.use_tool(src, user, 8 SECONDS, 0, 25, null, BUSY_ICON_HOSTILE))
		return TRUE
	locked = FALSE
	set_open(TRUE)
	return TRUE
