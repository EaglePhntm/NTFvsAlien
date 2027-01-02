/*
 * Walk-in version of the MT - Banteng, two tiles wide and four long, like the sprite. The hatch is at the back on the
 * right, next to the engine. The driver sits in front on the left, and the gunner behind on the right, next to the gun.
 *
 * Like the tankette, the outside is the original sprite cut up, and the inside is made of bits of its original interior.
 */
/datum/realspace_vehicle/banteng
	name = "MT - Banteng"
	length = 4
	width = 2
	mass = 4
	camera_offset = 14
	camera_end_offset = 10
	hide_interior = TRUE
	merged_hull = TRUE
	step_delays = list(0.65 SECONDS, 0.5 SECONDS, 0.4 SECONDS)
	rev_sound = 'sound/vehicles/looping/engine_rev_1.ogg'
	idle_sound_type = /datum/looping_sound/tank_idle

/datum/realspace_vehicle/banteng/build_blueprint()
	for(var/forward in 0 to 3)
		for(var/right in 0 to 1)
			add_slot(/obj/structure/realspace/frame/banteng, forward, right)
	for(var/forward in 0 to 3)
		add_slot(/obj/structure/realspace/wall/tankette/banteng, forward, 0, 90)
		add_slot(/obj/structure/realspace/wall/tankette/banteng, forward, 1, -90)
		add_slot(/obj/structure/realspace/part/wheel/track/banteng, forward, 0)
		add_slot(/obj/structure/realspace/part/wheel/track/banteng/right, forward, 1)
	add_slot(/obj/structure/realspace/wall/tankette/banteng/front/driver, 3, 0)
	add_slot(/obj/structure/realspace/wall/tankette/banteng/front, 3, 1)
	add_slot(/obj/structure/realspace/wall/tankette/banteng, 0, 0, 180)
	add_slot(/obj/structure/realspace/wall/door/tankette/banteng, 0, 1, 180)
	add_slot(/obj/structure/realspace/part/engine/banteng, 0, 0)
	add_slot(/obj/structure/realspace/part/gearbox/banteng, 0, 1)
	add_slot(/obj/structure/realspace/part/fuel_tank/banteng, 1, 0)
	add_slot(/obj/structure/realspace/part/stowage, 1, 1)
	add_slot(/obj/structure/realspace/part/welding_rig, 1, 1)
	add_slot(/obj/structure/realspace/part/battery, 0, 0)
	add_slot(/obj/structure/realspace/part/alternator, 0, 0)
	add_slot(/obj/structure/realspace/part/turret/banteng, 2, 0)
	add_slot(/obj/structure/realspace/seat/gunner/tankette, 2, 1)
	add_slot(/obj/structure/realspace/seat/driver/tankette, 3, 0)
	add_slot(/obj/structure/realspace/seat/tankette, 3, 1)
	add_slot(/obj/structure/realspace/part/headlight/built_in, 3, 0)
	add_slot(/obj/structure/realspace/part/camera_console/built_in, 3, 0)
	add_slot(/obj/structure/realspace/part/camera/built_in, 0, 1, 180)
	add_slot(/obj/structure/realspace/part/camera/built_in/thermal, 3, 1)
	add_slot(/obj/structure/realspace/part/camera/built_in/night, 3, 0)
	add_slot(/obj/structure/realspace/part/camera/built_in/wide, 2, 0, 90)
	add_slot(/obj/structure/realspace/part/camera/built_in/wide, 2, 1, -90)
	add_slot(/obj/structure/realspace/part/smoke_launcher, 1, 0)

/datum/realspace_vehicle/banteng/fill_up()
	. = ..()
	for(var/obj/structure/realspace/part/turret/turret AS in get_pieces(/obj/structure/realspace/part/turret))
		turret.set_weapon(new /obj/item/armored_weapon(turret))

/obj/effect/spawner/realspace_vehicle/banteng
	name = "Banteng spawner"
	icon = 'icons/obj/armored/3x3/tank.dmi'
	icon_state = "tank"
	vehicle_type = /datum/realspace_vehicle/banteng

/obj/structure/realspace/frame/banteng
	name = "tank hull"
	desc = "The floor and roof of a tank. If this goes, so does everything standing on it."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_damaged.dmi'
	icon_state = "frame_0_0"
	sliced = TRUE
	interior_state = "in_floor"
	max_integrity = 1000

/obj/structure/realspace/wall/tankette/banteng
	name = "tank armour"
	desc = "The thick side of a battle tank."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_hull_damaged.dmi'
	icon_state = "hull_left_0_0"
	max_integrity = 800
	soft_armor = list(MELEE = 50, BULLET = 75, LASER = 75, ENERGY = 75, BOMB = 50, BIO = 100, FIRE = 80, ACID = 50)
	pixel_x = -16 // the pictures are twice the size of a tile, so that they can stick out
	pixel_y = -16

/obj/structure/realspace/wall/tankette/banteng/front
	name = "tank front armour"
	desc = "The thickest part of a battle tank."
	icon_state = "hull_front_3_0"
	max_integrity = 1100
	soft_armor = list(MELEE = 60, BULLET = 90, LASER = 90, ENERGY = 90, BOMB = 60, BIO = 100, FIRE = 80, ACID = 50)

/obj/structure/realspace/wall/tankette/banteng/front/driver
	desc = "The thickest part of a battle tank, with the driver's instruments on the inside."
	interior_state = "in_front"
	see_through = REALSPACE_VISION_SLIT

/obj/structure/realspace/wall/door/tankette/banteng
	name = "tank hatch"
	desc = "The hatch at the back of a battle tank. It locks from the inside."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_hull_damaged.dmi'
	icon_state = "hull_back_0_1"
	max_integrity = 600
	soft_armor = list(MELEE = 40, BULLET = 60, LASER = 60, ENERGY = 60, BOMB = 40, BIO = 100, FIRE = 60, ACID = 40)
	pixel_x = -16 // the pictures are twice the size of a tile, so that they can stick out
	pixel_y = -16

/obj/structure/realspace/part/wheel/track/banteng
	name = "left track section"
	desc = "A section of one of the tracks of a battle tank."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_hull.dmi'
	damaged_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_hull_damaged.dmi'
	max_integrity = 400
	integrity_failure = 120
	pixel_x = -16 // the pictures are twice the size of a tile, so that they can stick out
	pixel_y = -16

/obj/structure/realspace/part/wheel/track/banteng/setDir(newdir)
	. = ..()
	pixel_x = initial(pixel_x)
	pixel_y = initial(pixel_y)

/obj/structure/realspace/part/wheel/track/banteng/right
	name = "right track section"
	side = "right"

/obj/structure/realspace/part/engine/banteng
	name = "tank engine"
	desc = "A large diesel engine behind a grate."
	cabin_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng.dmi'
	cabin_state = "b_engine"
	max_integrity = 500
	integrity_failure = 160

/obj/structure/realspace/part/gearbox/banteng
	name = "tank gearbox"
	cabin_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng.dmi'
	cabin_state = "b_gearbox"

/obj/structure/realspace/part/fuel_tank/banteng
	name = "tank fuel tanks"
	cabin_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng.dmi'
	cabin_state = "b_fuel"
	capacity = 500

/obj/structure/realspace/seat/tankette
	icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	icon_state = "chair"
	damaged_icon = null
	occupied_state = "chair_occupied"

/obj/structure/realspace/part/turret/banteng
	name = "tank turret"
	icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng.dmi'
	interior_state = "b_breech"
	max_integrity = 600
	integrity_failure = 200
	turret_icon = 'ntf_modular/icons/obj/vehicles/realspace_banteng_turret.dmi'
	picture_offsets = list("1" = list(-79, -110), "2" = list(-111, -81), "4" = list(-113, -102), "8" = list(-79, -70))
	loose_offset = -96

/obj/structure/realspace/part/turret/banteng/get_picture_state()
	var/gun = weapon?.icon_state
	return "turret_[gun && icon_exists(turret_icon, "turret_[gun]_1") ? "[gun]_" : ""][facing]"
