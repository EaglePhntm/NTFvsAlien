/*
 * What requisitions can order. Only the tankette is sold for now, the other vehicles have to be spawned by an admin.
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
