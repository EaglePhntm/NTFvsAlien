/*
 * A mech big enough to walk around in, three tiles wide and three deep.
 *
 * Downstairs are the engine and the hatch at the back, and a ladder goes up to the cockpit. That's a room of its own
 * where the head would be, with a door at the back onto the catwalks on its shoulders. Anybody can climb onto those from
 * outside. The rest is the medium mech's sprite at twice its size: the legs go the way it walks, and the torso turns
 * with the gun.
 */
/datum/realspace_vehicle/mech
	name = "Goliath assault mech"
	length = 3
	width = 3
	decks = 3
	mass = 4
	hide_interior = TRUE
	step_delays = list(1 SECONDS, 0.7 SECONDS, 0.5 SECONDS)
	idle_sound_type = /datum/looping_sound/realspace_mech
	drive_sound_type = /datum/looping_sound/realspace_mech
	rev_sound = 'sound/mecha/hydraulic.ogg'

/datum/looping_sound/realspace_mech
	mid_sounds = list('sound/mecha/mechambience.ogg' = 1)
	mid_length = 5 SECONDS
	volume = 15

/datum/realspace_vehicle/mech/build_blueprint()
	for(var/forward in 0 to 2)
		for(var/right in 0 to 2)
			add_slot(/obj/structure/realspace/frame/mech, forward, right)
	for(var/i in 0 to 2)
		add_slot(/obj/structure/realspace/wall/mech, 2, i, deck = 1)
		add_slot(/obj/structure/realspace/wall/mech, i, 0, 90, deck = 1)
		add_slot(/obj/structure/realspace/wall/mech, i, 2, -90, deck = 1)
		add_slot(i == 1 ? /obj/structure/realspace/wall/door/mech : /obj/structure/realspace/wall/mech, 0, i, 180, deck = 1)
	add_slot(/obj/structure/realspace/part/mech_body, 1, 1)
	// One on each side, so that there's always one in view
	add_slot(/obj/structure/realspace/part/roof_ladder, 1, 0, 90)
	add_slot(/obj/structure/realspace/part/roof_ladder, 1, 2, -90)
	add_slot(/obj/structure/realspace/part/wheel/leg, 1, 0)
	add_slot(/obj/structure/realspace/part/wheel/leg, 1, 2)
	add_slot(/obj/structure/realspace/part/deck_ladder, 1, 1)
	add_slot(/obj/structure/realspace/part/headlight/built_in, 2, 0)
	add_slot(/obj/structure/realspace/part/headlight/built_in, 2, 2)
	add_slot(/obj/structure/realspace/part/camera/built_in/mech, 0, 1, 180)
	add_slot(/obj/structure/realspace/part/camera/built_in/night/mech, 2, 0)
	add_slot(/obj/structure/realspace/part/camera/built_in/thermal/mech, 2, 2)
	// Lower deck
	add_slot(/obj/structure/realspace/part/engine, 2, 1, deck = 1)
	add_slot(/obj/structure/realspace/part/gearbox, 1, 0, deck = 1)
	add_slot(/obj/structure/realspace/part/fuel_tank, 2, 0, deck = 1)
	add_slot(/obj/structure/realspace/part/battery, 2, 2, deck = 1)
	add_slot(/obj/structure/realspace/part/alternator, 2, 2, deck = 1)
	add_slot(/obj/structure/realspace/part/stowage, 0, 0, deck = 1)
	add_slot(/obj/structure/realspace/part/welding_rig, 0, 0, deck = 1)
	add_slot(/obj/structure/realspace/part/smoke_launcher, 0, 2, deck = 1)
	add_slot(/obj/structure/realspace/seat/tankette, 1, 2, deck = 1)
	// The cockpit is its head: the pilot in front, and the gunner behind them next to the ladder
	for(var/forward in 1 to 2)
		add_slot(/obj/structure/realspace/part/cockpit_floor, forward, 1, deck = 2)
		add_slot(forward == 2 ? /obj/structure/realspace/wall/mech/cockpit/window : /obj/structure/realspace/wall/mech/cockpit, forward, 1, 90, deck = 2)
		add_slot(forward == 2 ? /obj/structure/realspace/wall/mech/cockpit/window : /obj/structure/realspace/wall/mech/cockpit, forward, 1, -90, deck = 2)
	add_slot(/obj/structure/realspace/wall/mech/cockpit/window, 2, 1, deck = 2)
	add_slot(/obj/structure/realspace/wall/door/mech/cockpit, 1, 1, 180, deck = 2)
	add_slot(/obj/structure/realspace/seat/driver/tankette, 2, 1, deck = 2)
	add_slot(/obj/structure/realspace/part/camera_console, 2, 1, deck = 2)
	add_slot(/obj/structure/realspace/seat/gunner/tankette, 1, 1, deck = 2)
	add_slot(/obj/structure/realspace/part/turret/mech, 1, 1, deck = 2)
	// Catwalks around the rest of it
	for(var/forward in 0 to 2)
		for(var/right in 0 to 2)
			if(!cockpit_tiles["[forward],[right]"])
				add_slot(/obj/structure/realspace/part/roof_catwalk, forward, right, deck = REALSPACE_ROOF_DECK)

/datum/realspace_vehicle/mech/fill_up()
	. = ..()
	for(var/obj/structure/realspace/part/turret/turret AS in get_pieces(/obj/structure/realspace/part/turret))
		turret.set_weapon(new /obj/item/armored_weapon/tank_autocannon(turret))

/// It puts its foot down in half the time, and stands on it for the other half
/datum/realspace_vehicle/mech/get_glide_size()
	return min(..() * 2, MAX_GLIDE_SIZE)

/datum/realspace_vehicle/mech/try_step(direction, impact = 1)
	. = ..()
	if(!. || QDELETED(src) || !length(footprint))
		return
	var/obj/structure/realspace/part/mech_body/body = locate() in pieces
	if(!body)
		return
	var/half = get_first_half() * world.tick_lag
	animate(body, pixel_z = 6, time = half * 0.5)
	animate(pixel_z = 0, time = half * 0.5)
	addtimer(CALLBACK(src, PROC_REF(stomp)), half)

/datum/realspace_vehicle/mech/proc/stomp()
	if(!length(footprint))
		return
	playsound(footprint[1], 'sound/mecha/mechstep.ogg', 60, TRUE)
	for(var/mob/living/shaken in range(4, footprint[1]))
		if(!(shaken in riders))
			shake_camera(shaken, 1, 1)

/obj/effect/spawner/realspace_vehicle/mech
	name = "walk-in mech spawner"
	icon = 'icons/mecha/mecha.dmi'
	icon_state = "marauder"
	vehicle_type = /datum/realspace_vehicle/mech

// ---- Outside ----

/// The whole mech as seen from outside. It's only a picture: clicks on it go to the armour or the leg behind it.
/obj/structure/realspace/part/mech_body
	name = "assault mech"
	desc = "It has a hatch between its legs at the back, just big enough to climb in."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_mech.dmi'
	icon_state = ""
	damaged_icon = null
	outside = TRUE
	has_interior_look = TRUE
	interior_state = ""
	layer = REALSPACE_WALL_LAYER + 0.01
	resistance_flags = INDESTRUCTIBLE|XENO_DAMAGEABLE|DROPSHIP_IMMUNE|PORTAL_IMMUNE|BANISH_IMMUNE
	/// Where the picture goes for each facing, as x and y in pixels
	var/list/picture_offsets = list("1" = list(-112, -32), "2" = list(-112, -32), "4" = list(-112, -32), "8" = list(-112, -32))

/obj/structure/realspace/part/mech_body/wrench_act(mob/living/user, obj/item/I)
	return FALSE

/obj/structure/realspace/part/mech_body/setDir(newdir)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/structure/realspace/part/mech_body/update_overlays()
	. = ..()
	if(!vehicle)
		return
	var/obj/structure/realspace/part/turret/turret = locate() in vehicle.pieces
	var/list/offsets = picture_offsets["[dir]"]
	var/mutable_appearance/legs = mutable_appearance(icon, "legs_[dir]", layer)
	var/working = 0 // legs
	for(var/obj/structure/realspace/part/wheel/leg/leg in vehicle.pieces)
		working += !leg.broken
	if(working < 2)
		legs.color = working ? "#a09890" : "#706860"
	var/mutable_appearance/torso = mutable_appearance(icon, "[turret?.weapon ? "torso" : "torso_unarmed"]_[turret ? turret.facing : dir]", layer + 0.001)
	for(var/mutable_appearance/picture AS in list(legs, torso))
		picture.pixel_x = offsets[1]
		picture.pixel_y = offsets[2]
		. += picture

/obj/structure/realspace/part/mech_body/Click(location, control, params)
	if(!vehicle || !usr || vehicle.footprint[get_turf(usr)])
		return ..()
	var/list/modifiers = params2list(params)
	var/list/offsets = picture_offsets["[dir]"]
	var/obj/structure/realspace/target = pick_target(usr, text2num(modifiers["icon-y"]) - offsets[2])
	return target ? target.Click(location, control, params) : ..()

/// What somebody outside is pointing at, given how far up the picture that is
/obj/structure/realspace/part/mech_body/proc/pick_target(mob/user, height)
	var/closest = INFINITY
	for(var/obj/structure/realspace/piece AS in vehicle.pieces)
		if(height < 86 && height > 0 ? !istype(piece, /obj/structure/realspace/part/wheel) && !istype(piece, /obj/structure/realspace/wall/door) : !istype(piece, /obj/structure/realspace/wall))
			continue
		if(piece.raised)
			continue
		if(istype(piece, /obj/structure/realspace/wall) && !(piece.dir & get_dir(piece, user)))
			continue
		var/distance = (piece.x - user.x) ** 2 + (piece.y - user.y) ** 2
		if(distance < closest)
			closest = distance
			. = piece

/obj/structure/realspace/frame/mech
	name = "mech chassis"
	desc = "The skeleton of a mech. If this goes, so does everything standing on it."
	icon_state = "none"
	damaged_icon = null
	interior_state = "frame_steel"
	roof_state = null
	max_integrity = 700

/obj/structure/realspace/wall/mech
	name = "mech armour"
	desc = "The armoured shell of a mech."
	icon_state = "none"
	damaged_icon = null
	has_interior_look = TRUE
	interior_state = "c_armoredwall"
	max_integrity = 500
	stopping_power = 60
	soft_armor = list(MELEE = 40, BULLET = 60, LASER = 60, ENERGY = 60, BOMB = 40, BIO = 100, FIRE = 60, ACID = 40)

/obj/structure/realspace/wall/mech/cockpit
	name = "mech cockpit armour"
	desc = "The wall of the cockpit, up on the mech's shoulders."
	icon_state = "c_armoredwall"
	color = REALSPACE_COCKPIT_COLOR
	raised = TRUE
	pixel_z = REALSPACE_ROOF_HEIGHT
	layer = REALSPACE_WALL_LAYER + 0.07

/obj/structure/realspace/wall/mech/cockpit/window
	name = "mech cockpit window"
	desc = "Thick armoured glass."
	icon_state = "c_windshield"
	interior_state = "c_windshield"
	see_through = REALSPACE_WINDOW
	max_integrity = 350
	stopping_power = 40

/obj/structure/realspace/wall/door/mech
	name = "mech hatch"
	desc = "The way into the mech. It locks from the inside."
	has_interior_look = TRUE
	interior_state = "c_door"
	max_integrity = 450
	stopping_power = 55
	soft_armor = list(MELEE = 40, BULLET = 60, LASER = 60, ENERGY = 60, BOMB = 40, BIO = 100, FIRE = 60, ACID = 40)

/obj/structure/realspace/wall/door/mech/cockpit
	name = "mech cockpit door"
	desc = "The door between the cockpit and the catwalks. It locks from the inside."
	icon_state = "c_door"
	color = REALSPACE_COCKPIT_COLOR
	raised = TRUE
	pixel_z = REALSPACE_ROOF_HEIGHT
	layer = REALSPACE_WALL_LAYER + 0.07

/// People on the catwalks are on the vehicle as well, but not in here
/obj/structure/realspace/wall/door/mech/cockpit/attack_hand_alternate(mob/living/user)
	if(vehicle?.get_deck(user) == REALSPACE_ROOF_DECK)
		balloon_alert(user, "the lock is inside")
		return TRUE
	return ..()

// Drawn under the legs
/obj/structure/realspace/wall/door/mech/style_interior_image(image/inside)
	. = ..()
	inside.alpha = alpha

/obj/structure/realspace/part/wheel/leg
	name = "mech leg"
	desc = "A leg as thick as a tree. Without it, the mech isn't going far."
	max_integrity = 500
	integrity_failure = 150
	rebuild_amount = 15
	built_in = TRUE

/obj/structure/realspace/part/wheel/leg/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)
	for(var/obj/structure/realspace/part/mech_body/body in vehicle?.pieces)
		body.update_appearance(UPDATE_OVERLAYS)

/obj/structure/realspace/part/wheel/leg/setDir(newdir)
	. = ..()
	pixel_x = 0
	pixel_y = 0

// The cameras are in its head, not on the box around the cabin
/obj/structure/realspace/part/camera/built_in/mech/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)

/obj/structure/realspace/part/camera/built_in/night/mech/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)

/obj/structure/realspace/part/camera/built_in/thermal/mech/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)

// ---- The arm ----

/// The gun is part of the picture of the torso, this is the loading end of it in the cockpit
/obj/structure/realspace/part/turret/mech
	name = "mech arm cannon"
	desc = "The breech of the gun in the mech's arm. The gunner's seat aims it, and it's loaded from here."
	icon_state = "breech"
	outside = FALSE
	has_interior_look = FALSE
	pixel_x = -9

/obj/structure/realspace/part/turret/mech/update_overlays()
	. = ..()
	. = list() // no turret on the roof
	for(var/obj/structure/realspace/part/mech_body/body in vehicle?.pieces)
		body.update_appearance(UPDATE_OVERLAYS)
