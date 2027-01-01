/*
 * Maps with several levels only have the roofs that were mapped. This puts one over every building whose area has a ceiling,
 * wherever there's nothing but open air above it. Maps with one level get theirs from upper_level.dm.
 */

/datum/controller/subsystem/modularmapping/load_modular_maps()
	. = ..()
	SSmapping.add_missing_ceilings()

/datum/controller/subsystem/mapping/proc/add_missing_ceilings()
	var/amount = 0
	for(var/z in 1 to length(z_list))
		if(z == upper_level_z || is_centcom_level(z))
			continue
		for(var/turf/open/openspace/hole in Z_TURFS(z))
			var/roof_type = missing_ceiling_type(hole)
			if(!roof_type)
				continue
			hole.ChangeTurf(roof_type)
			amount++
			CHECK_TICK
	if(amount)
		log_world("Put [amount] missing tiles of ceiling over buildings.")

/// The roof that belongs on this hole, or null if it's meant to be open.
/datum/controller/subsystem/mapping/proc/missing_ceiling_type(turf/open/openspace/hole)
	var/area/hole_area = hole.loc
	if(!hole_area.outside) // A balcony, a stairwell or some such inside a building.
		return null
	var/turf/below = GET_TURF_BELOW(hole)
	if(!below || isspaceturf(below) || isopenspaceturf(below))
		return null
	var/area/room = below.loc
	// Caves are left alone, as a hole over those is a way in. Shuttles bring their own roof.
	if(room.ceiling < CEILING_GLASS || room.ceiling >= CEILING_UNDERGROUND || istype(room, /area/shuttle))
		return null
	for(var/turf/beside AS in RANGE_TURFS(1, below))
		if((locate(/obj/structure/stairs) in beside) || (locate(/obj/structure/ladder) in beside))
			return null
	if(room.ceiling == CEILING_GLASS && !isclosedturf(below))
		return /turf/open/floor/glass/reinforced/upper_level
	return /turf/open/floor/roof/upper_level
