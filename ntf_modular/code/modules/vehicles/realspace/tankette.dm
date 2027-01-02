/*
 * Walk-in version of the MT - Shortstreet MK4, one tile wide and two long: the driver in front, the gunner under the
 * turret, and a hatch at the back.
 *
 * Outside it's the original sprite, cut up so that every wall and track draws its own part of it. Together they are
 * exactly the original, and one that's destroyed leaves a hole. Inside it's made of bits of the big tank's interior.
 */
/datum/realspace_vehicle/tankette
	name = "MT - Shortstreet MK4"
	length = 2
	width = 1
	hide_interior = TRUE
	merged_hull = TRUE
	bay_parts = list(
		/obj/structure/realspace/part/engine = list("1" = list(-9, -1, -90), "2" = list(8, 4, 90), "4" = list(-2, 6, 0), "8" = list(1, -5, 0)),
		/obj/structure/realspace/part/fuel_tank = list("1" = list(-10, 5, -90), "2" = list(11, 0, 90), "4" = list(3, 8, 0), "8" = list(-4, -1, 0)),
		/obj/structure/realspace/part/battery = list("1" = list(-7, -14, 0), "2" = list(7, 17, 0), "4" = list(-21, 3, 0), "8" = list(24, -8, 0)),
	)
	left_bay_parts = list(
		/obj/structure/realspace/part/ammo_locker = list("1" = list(3, 5, 0), "2" = list(0, 0, 0), "4" = list(3, -1, 0), "8" = list(0, 3, 0)),
	)
	camera_offset = 10
	camera_end_offset = 5
	step_delays = list(0.6 SECONDS, 0.45 SECONDS, 0.35 SECONDS)
	rev_sound = 'sound/vehicles/looping/engine_rev_1.ogg'

/datum/realspace_vehicle/tankette/build_blueprint()
	for(var/forward in 0 to 1)
		add_slot(/obj/structure/realspace/frame/tankette, forward, 0)
		add_slot(/obj/structure/realspace/wall/tankette, forward, 0, 90)
		add_slot(/obj/structure/realspace/wall/tankette, forward, 0, -90)
		add_slot(/obj/structure/realspace/part/wheel/track, forward, 0)
		add_slot(/obj/structure/realspace/part/wheel/track/right, forward, 0)
	add_slot(/obj/structure/realspace/wall/tankette/front, 1, 0)
	add_slot(/obj/structure/realspace/wall/door/tankette, 0, 0, 180)
	add_slot(/obj/structure/realspace/part/engine/tankette, 1, 0)
	add_slot(/obj/structure/realspace/part/gearbox/tankette, 0, 0)
	add_slot(/obj/structure/realspace/part/fuel_tank/tankette, 0, 0)
	add_slot(/obj/structure/realspace/part/turret/tankette, 0, 0)
	add_slot(/obj/structure/realspace/seat/driver/tankette, 1, 0)
	add_slot(/obj/structure/realspace/seat/gunner/tankette/night_vision, 0, 0)
	add_slot(/obj/structure/realspace/part/battery, 1, 0)
	add_slot(/obj/structure/realspace/part/headlight/built_in, 1, 0)
	add_slot(/obj/structure/realspace/part/camera/built_in, 0, 0, 180)
	add_slot(/obj/structure/realspace/part/camera/built_in/night, 1, 0)
	add_slot(/obj/structure/realspace/part/camera_console/built_in, 1, 0)
	add_slot(/obj/structure/realspace/part/smoke_launcher, 1, 0)
	add_slot(/obj/structure/realspace/part/ammo_locker, 0, 0)

/datum/realspace_vehicle/tankette/fill_up()
	. = ..()
	for(var/obj/structure/realspace/part/turret/turret AS in get_pieces(/obj/structure/realspace/part/turret))
		turret.set_weapon(new /obj/item/armored_weapon/tank_autocannon(turret))
	for(var/obj/structure/realspace/part/ammo_locker/locker AS in get_pieces(/obj/structure/realspace/part/ammo_locker))
		for(var/i in 1 to 2)
			new /obj/item/ammo_magazine/tank/autocannon(locker)
			new /obj/item/ammo_magazine/tank/autocannon/high_explosive(locker)
		locker.update_appearance()

/obj/effect/spawner/realspace_vehicle/tankette
	name = "tankette spawner"
	icon = 'icons/obj/armored/1x1/tinytank.dmi'
	icon_state = "tank"
	vehicle_type = /datum/realspace_vehicle/tankette

// ---- Hull ----

/obj/structure/realspace/frame/tankette
	name = "tankette hull"
	desc = "The floor and roof of a tankette. If this goes, so does everything standing on it."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette_damaged.dmi'
	icon_state = "frame_0"
	sliced = TRUE
	interior_state = "in_floor"
	max_integrity = 700

/obj/structure/realspace/wall/tankette
	name = "tankette armour"
	desc = "The armoured side of a tankette."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette_damaged.dmi'
	icon_state = "hull_left_0"
	sliced = TRUE
	has_interior_look = TRUE
	interior_state = "in_wall"
	max_integrity = 450
	soft_armor = list(MELEE = 40, BULLET = 60, LASER = 60, ENERGY = 60, BOMB = 40, BIO = 100, FIRE = 60, ACID = 40)

/obj/structure/realspace/wall/tankette/front
	name = "tankette front armour"
	desc = "The front of a tankette, with the driver's instruments on the inside."
	icon_state = "hull_front_1"
	interior_state = "in_front"
	max_integrity = 600
	see_through = REALSPACE_VISION_SLIT
	soft_armor = list(MELEE = 50, BULLET = 75, LASER = 75, ENERGY = 75, BOMB = 60, BIO = 100, FIRE = 60, ACID = 40)

/obj/structure/realspace/wall/door/tankette
	name = "tankette hatch"
	desc = "The hatch at the back of a tankette. It locks from the inside."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette_damaged.dmi'
	icon_state = "hull_back_0"
	sliced = TRUE
	has_interior_look = TRUE
	interior_state = "in_hatch"

// ---- Parts ----

/obj/structure/realspace/part/wheel/track
	name = "left track section"
	desc = "Half of one of the tracks of a tankette."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette_damaged.dmi'
	icon_state = "track_loose"
	layer = REALSPACE_WALL_LAYER
	has_interior_look = TRUE
	interior_state = "" // hidden behind the side armour
	max_integrity = 250
	built_in = TRUE
	/// Side of the vehicle this goes on
	var/side = "left"

/obj/structure/realspace/part/wheel/track/right
	name = "right track section"
	side = "right"

/obj/structure/realspace/part/wheel/track/update_icon_state()
	. = ..()
	icon_state = slot ? "track_[side]_[get_slice()]" : "track_loose"

/obj/structure/realspace/part/wheel/track/get_side_name()
	return side

/obj/structure/realspace/part/wheel/track/setDir(newdir)
	. = ..()
	pixel_x = 0
	pixel_y = 0

/obj/structure/realspace/part/gearbox/tankette
	name = "tankette gearbox"
	cabin_state = "gearbox"

/obj/structure/realspace/part/fuel_tank/tankette
	name = "tankette fuel tank"
	icon_state = "fueltank_small"

/obj/structure/realspace/seat/driver/tankette
	control_types = list(/datum/action/realspace/menu, /datum/action/realspace/outside_view, /datum/action/realspace/night_vision, /datum/action/realspace/throttle_up, /datum/action/realspace/throttle_down)
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	icon_state = "chair"
	damaged_icon = null
	occupied_state = "chair_occupied"

/obj/structure/realspace/seat/gunner/tankette
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	icon_state = "chair"
	damaged_icon = null
	occupied_state = "chair_occupied"

/obj/structure/realspace/seat/gunner/tankette/night_vision
	control_types = list(/datum/action/realspace/menu, /datum/action/realspace/outside_view, /datum/action/realspace/night_vision, /datum/action/realspace/zoom)
