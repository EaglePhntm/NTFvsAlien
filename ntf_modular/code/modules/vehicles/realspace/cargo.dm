/*
 * What requisitions can order. Only the tankette and its spare parts are sold for now, the other vehicles have to be spawned
 * by an admin.
 */
/datum/supply_packs/vehicles/realspace_tankette
	name = "MT - Shortstreet MK4 Crate (walk-in)"
	notes = "Comes fuelled, with a loaded Bushwhacker autocannon. Needs two clear tiles in a row to unpack."
	contains = list(/obj/structure/largecrate/supply/vehicle/realspace_tankette)
	cost = 1000
	containertype = null

/obj/structure/largecrate/supply/vehicle/realspace_tankette
	name = "walk-in tankette crate (x1)"
	desc = "A crate containing a fuelled and armed MT - Shortstreet MK4, for a driver and a gunner. It's two tiles long, and its hatch will face whoever opens the crate."
	/// Way the front of the vehicle will point
	var/facing = NORTH

/obj/structure/largecrate/supply/vehicle/realspace_tankette/crowbar_act(mob/user, obj/item/tool)
	facing = get_cardinal_dir(user, src)
	if(!has_room(facing))
		balloon_alert(user, "no room behind it!")
		return TRUE
	return ..()

/// Whether the front half would fit on the tile next to the crate
/obj/structure/largecrate/supply/vehicle/realspace_tankette/proc/has_room(direction)
	var/turf/front = get_step(src, direction)
	return isopenturf(front) && !isspaceturf(front) && !isopenspaceturf(front) && !is_blocked_turf(front)

/obj/structure/largecrate/supply/vehicle/realspace_tankette/spawn_stuff()
	// It may have been smashed open, with nobody to choose a side
	if(!has_room(facing))
		for(var/direction in GLOB.cardinals)
			if(has_room(direction))
				facing = direction
				break
	// The hatch is on the crate's own tile. Vehicles are placed by their south-west corner.
	var/turf/corner = (facing & (SOUTH|WEST)) ? get_step(src, facing) : get_turf(src)
	new /datum/realspace_vehicle/tankette(corner, facing)
	return ..()

// ---- Spare parts ----

/// These have a tab of their own, under the one for vehicles. Everything is fitted with a wrench, from next to the empty place for it.
/datum/supply_packs/tankette_parts
	group = "Tankette Parts"
	containertype = /obj/structure/closet/crate

/datum/supply_packs/tankette_parts/track
	name = "Left track section"
	notes = "Half of the left track. There are two on each side."
	contains = list(/obj/structure/realspace/part/wheel/track)
	cost = 40

/datum/supply_packs/tankette_parts/track_right
	name = "Right track section"
	notes = "Half of the right track. There are two on each side."
	contains = list(/obj/structure/realspace/part/wheel/track/right)
	cost = 40

/datum/supply_packs/tankette_parts/engine
	name = "Engine"
	notes = "The alternator is part of it."
	contains = list(/obj/structure/realspace/part/engine/tankette)
	cost = 100

/datum/supply_packs/tankette_parts/gearbox
	name = "Gearbox"
	contains = list(/obj/structure/realspace/part/gearbox/tankette)
	cost = 60

/datum/supply_packs/tankette_parts/fuel_tank
	name = "Fuel tank"
	notes = "Comes with a jerrycan to fill it."
	contains = list(/obj/structure/realspace/part/fuel_tank/tankette, /obj/item/reagent_containers/jerrycan)
	cost = 50

/datum/supply_packs/tankette_parts/battery
	name = "Battery"
	notes = "Comes with a power cell."
	contains = list(/obj/structure/realspace/part/battery, /obj/item/cell/high)
	cost = 30

/datum/supply_packs/tankette_parts/turret
	name = "Turret"
	notes = "Without a gun."
	contains = list(/obj/structure/realspace/part/turret/tankette)
	cost = 120

/datum/supply_packs/tankette_parts/autocannon
	name = "Autocannon"
	notes = "The gun for the turret. Comes without ammo."
	contains = list(/obj/item/armored_weapon/tank_autocannon)
	cost = 120

/datum/supply_packs/tankette_parts/ammo_locker
	name = "Ammo locker"
	contains = list(/obj/structure/realspace/part/ammo_locker)
	cost = 20

/datum/supply_packs/tankette_parts/dashboard
	name = "Dashboard"
	contains = list(/obj/structure/realspace/part/camera_console/built_in)
	cost = 40

/datum/supply_packs/tankette_parts/camera
	name = "Camera"
	notes = "The one that looks out at the back."
	contains = list(/obj/structure/realspace/part/camera/built_in)
	cost = 20

/datum/supply_packs/tankette_parts/camera_night
	name = "Night vision camera"
	notes = "The one that looks out at the front."
	contains = list(/obj/structure/realspace/part/camera/built_in/night)
	cost = 40

/datum/supply_packs/tankette_parts/headlight
	name = "Headlight"
	contains = list(/obj/structure/realspace/part/headlight/built_in)
	cost = 20

/datum/supply_packs/tankette_parts/smoke_launcher
	name = "Smoke launcher"
	contains = list(/obj/structure/realspace/part/smoke_launcher)
	cost = 40

/datum/supply_packs/tankette_parts/plates
	name = "Armour plates (x4)"
	notes = "Bolted onto the walls for extra protection."
	contains = list(/obj/item/realspace_plate, /obj/item/realspace_plate, /obj/item/realspace_plate, /obj/item/realspace_plate)
	cost = 80

/datum/supply_packs/tankette_parts/hull
	name = "Hull repair materials"
	notes = "Metal and plasteel to rebuild missing walls, seats and floor with."
	contains = list(/obj/item/stack/sheet/metal/large_stack, /obj/item/stack/sheet/plasteel/medium_stack)
	cost = 80
