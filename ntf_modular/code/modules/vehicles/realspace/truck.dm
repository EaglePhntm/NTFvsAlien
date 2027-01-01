/// Two by two armoured truck: two seats in front, engine and fuel in the back, and a door at the rear right
/datum/realspace_vehicle/truck
	name = "armoured truck"

/datum/realspace_vehicle/truck/build_blueprint()
	for(var/forward in 0 to 1)
		for(var/right in 0 to 1)
			add_slot(/obj/structure/realspace/frame, forward, right)
	add_slot(/obj/structure/realspace/wall/windshield, 1, 0)
	add_slot(/obj/structure/realspace/wall/windshield, 1, 1)
	add_slot(/obj/structure/realspace/wall, 0, 0, 180)
	add_slot(/obj/structure/realspace/wall/door, 0, 1, 180)
	for(var/forward in 0 to 1)
		add_slot(/obj/structure/realspace/wall, forward, 0, 90)
		add_slot(/obj/structure/realspace/wall, forward, 1, -90)
		add_slot(/obj/structure/realspace/part/wheel, forward, 0)
		add_slot(/obj/structure/realspace/part/wheel, forward, 1)
	add_slot(/obj/structure/realspace/seat/driver, 1, 0)
	add_slot(/obj/structure/realspace/seat, 1, 1)
	add_slot(/obj/structure/realspace/part/engine, 0, 0)
	add_slot(/obj/structure/realspace/part/gearbox, 1, 1)
	add_slot(/obj/structure/realspace/part/fuel_tank, 0, 1)
	add_slot(/obj/structure/realspace/part/battery, 0, 1)
	add_slot(/obj/structure/realspace/part/alternator, 0, 0)
	add_slot(/obj/structure/realspace/part/headlight, 1, 0)
	add_slot(/obj/structure/realspace/part/headlight, 1, 1)
	add_slot(/obj/structure/realspace/part/camera, 0, 0, 180)
	add_slot(/obj/structure/realspace/part/camera/night, 1, 0, optional = TRUE)
	add_slot(/obj/structure/realspace/part/camera/thermal, 1, 1, optional = TRUE)
	add_slot(/obj/structure/realspace/part/camera/wide, 1, 0, 90)
	add_slot(/obj/structure/realspace/part/camera/wide, 1, 1, -90)
	add_slot(/obj/structure/realspace/part/camera_console, 1, 0)
	add_slot(/obj/structure/realspace/part/stowage, 1, 1)
	add_slot(/obj/structure/realspace/part/welding_rig, 1, 1, optional = TRUE)
	add_slot(/obj/structure/realspace/part/smoke_launcher, 0, 0, optional = TRUE)

/// Puts a vehicle on the map, facing the way the spawner does. Its south-west corner goes on the spawner's turf.
/obj/effect/spawner/realspace_vehicle
	name = "realspace vehicle spawner"
	icon = 'ntf_modular/icons/obj/vehicles/realspace_parts.dmi'
	icon_state = "driver_car"
	var/vehicle_type

/obj/effect/spawner/realspace_vehicle/Initialize(mapload)
	. = ..()
#ifdef UNIT_TESTS
	if(GLOB.running_create_and_destroy) // It would build over the things next to it
		return INITIALIZE_HINT_QDEL
#endif
	if(vehicle_type)
		new vehicle_type(loc, dir)
	return INITIALIZE_HINT_QDEL

/obj/effect/spawner/realspace_vehicle/truck
	name = "armoured truck spawner"
	vehicle_type = /datum/realspace_vehicle/truck
