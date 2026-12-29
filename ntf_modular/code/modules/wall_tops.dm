/*
 * Walls are as tall as a level, so where one stands under the open air of the level above, there's something to walk on up there.
 * It appears and goes along with the wall.
 */

/turf/open/floor/plating/ground/dirt_alt/random/wall_top
	desc = "The top of a cliff. It should hold your weight."
	baseturfs = /turf/open/openspace

/turf/open/floor/mainship/mono/wall_top
	name = "wall top"
	desc = "The top of a wall. It should hold your weight."
	baseturfs = /turf/open/openspace

/// What there is to walk on above this turf. Null if it isn't a wall. Shuttles come and go, so they don't count.
/turf/proc/wall_top_type()
	return null

/turf/closed/wall_top_type()
	return /turf/open/floor/mainship/mono/wall_top

/turf/closed/mineral/wall_top_type()
	return /turf/open/floor/plating/ground/dirt_alt/random/wall_top

/turf/closed/gm/wall_top_type()
	return /turf/open/floor/plating/ground/dirt_alt/random/wall_top

/turf/closed/ice_rock/wall_top_type()
	return /turf/open/floor/plating/ground/dirt_alt/random/wall_top

/turf/closed/brock/wall_top_type()
	return /turf/open/floor/plating/ground/dirt_alt/random/wall_top

/turf/closed/shuttle/wall_top_type()
	return null

/turf/proc/is_wall_top()
	return istype(src, /turf/open/floor/mainship/mono/wall_top) || istype(src, /turf/open/floor/plating/ground/dirt_alt/random/wall_top)

/// Makes the level above fit what's here now.
/turf/proc/update_wall_top()
	var/turf/above = GET_TURF_ABOVE(src)
	if(!above)
		return
	var/top_type = wall_top_type()
	if(isopenspaceturf(above))
		if(top_type)
			above.ChangeTurf(top_type, /turf/open/openspace)
	else if(above.is_wall_top() && above.type != top_type)
		above.ChangeTurf(top_type || /turf/open/openspace, top_type ? /turf/open/openspace : null)

/turf/AfterChange(flags)
	. = ..()
	if(SSmapping.initialized && SSmapping.level_trait(z, ZTRAIT_UP))
		update_wall_top()

/// The walls that the maps came with. Runs once every piece of them is in place.
/datum/controller/subsystem/mapping/proc/make_wall_tops()
	for(var/z in 1 to world.maxz)
		if(!level_trait(z, ZTRAIT_UP))
			continue
		for(var/turf/closed/wall in Z_TURFS(z))
			wall.update_wall_top()
			CHECK_TICK

/datum/controller/subsystem/modularmapping/load_modular_maps()
	. = ..()
	SSmapping.make_wall_tops()
