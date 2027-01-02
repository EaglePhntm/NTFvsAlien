/*
 * Outerlands: a map outside the ground map, for modes with MODE_2_OUTERLANDS_TRAVEL.
 * There's a way over land if the ground map got a tunnel to the mountain pass (outerlands_seam.dm).
 * Without one, like on a station, people need a shuttle. Every base has one (shuttle/base_shuttles.dm).
 *
 * For mappers:
 * - The road at the northern edge of outerlands.dmm is the way out. People walk from it into the mountain pass.
 * - /obj/effect/spawner/modularmap/outerlands/... places one of the bases, with its bottom left corner on the marker.
 *   The bases are in _maps/modularmaps/outerlands. Those with more than one level use the marker's level for the lowest, and the ones above.
 */

/area/outerlands
	name = "Outerlands"
	icon_state = "green"
	always_unpowered = TRUE
	power_light = FALSE
	power_equip = FALSE
	power_environ = FALSE
	outside = TRUE
	ceiling = CEILING_NONE
	area_flags = NO_DROPPOD
	ambience = list('sound/ambience/ambimine.ogg')

/area/outerlands/underground
	name = "Outerlands Underground"
	icon_state = "cave"
	outside = FALSE
	ceiling = CEILING_DEEP_UNDERGROUND
	minimap_color = MINIMAP_AREA_CAVES

// Rooms of the CLF base.
/area/antag_ship/clf_base/armory
	name = "CLF Base Armory"
	minimap_color = MINIMAP_AREA_SEC_CAVE

/area/antag_ship/clf_base/bathroom
	name = "CLF Base Bathrooms"

/area/antag_ship/clf_base/hallways/inside
	name = "CLF Base Hallways"

/area/antag_ship/clf_base/hallways/outside
	name = "CLF Base Yard"

/area/antag_ship/clf_base/kitchen
	name = "CLF Base Kitchen"

/area/antag_ship/clf_base/lounge
	name = "CLF Base Lounge"

/area/antag_ship/clf_base/medbay
	name = "CLF Base Clinic"
	minimap_color = MINIMAP_AREA_MEDBAY_CAVE

/area/antag_ship/clf_base/prison
	name = "CLF Base Lock-up"
	minimap_color = MINIMAP_AREA_SEC_CAVE

/area/antag_ship/clf_base/reedroom
	name = "CLF Base Underground"

/area/antag_ship/clf_base/requisition
	name = "CLF Base Requisitions"
	minimap_color = MINIMAP_AREA_REQ_CAVE

/area/antag_ship/clf_base/sleeproom
	name = "CLF Base Dormitories"

/area/antag_ship/clf_base/techroom
	name = "CLF Base Engineering"
	minimap_color = MINIMAP_AREA_ENGI_CAVE

/// Knows where the outerlands end, and whether people can walk there.
SUBSYSTEM_DEF(outerlands)
	name = "Outerlands"
	flags = SS_NO_INIT|SS_NO_FIRE
	/// The end of the outerlands' road, where people walk into the pass.
	var/turf/road_end

/// Null without an outerlands map.
/datum/controller/subsystem/outerlands/proc/get_road_end()
	var/area/outerlands/land = GLOB.areas_by_type[/area/outerlands]
	if(!road_end && land)
		for(var/z in SSmapping.levels_by_trait(ZTRAIT_ANTAG_MAIN_SHIP)) // The lowest one is the ground. The caves below it are an area of their own.
			if(length(land.get_turfs_by_zlevel(z)))
				road_end = locate(SSouterlands_seam.road_x, world.maxy - 1, z)
				break
	return road_end

/// Whether people can get to this map and back without a shuttle.
/datum/controller/subsystem/outerlands/proc/has_way_over_land()
	if(isnull(SSouterlands_seam.ready)) // Not built yet.
		return SSouterlands_seam.building || SSouterlands_seam.laid_out
	return SSouterlands_seam.ready || SSouterlands_seam.building

/// The trail markers and their ropes are gone. The map still has some, and it can lose them whenever it's next edited.
/obj/structure/outerlands_exit
	name = "old trail marker"
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "trail_marker"

/obj/structure/outerlands_exit/Initialize(mapload)
	. = ..()
	return INITIALIZE_HINT_QDEL

// ---- Bases to place ----

/datum/map_template/modular/outerlands
	mappath = "_maps/modularmaps/outerlands"
	keepcentered = FALSE

/obj/effect/spawner/modularmap/outerlands
	name = "outerlands base"

#define OUTERLANDS_BASE(base, w, h) \
/datum/map_template/modular/outerlands/##base { \
	name = #base; \
	mappath = "_maps/modularmaps/outerlands/" + #base + ".dmm"; \
	modular_id = "outerlands_" + #base; \
	template_width = w; \
	template_height = h; \
} \
/obj/effect/spawner/modularmap/outerlands/##base { \
	name = #base; \
	mapid = "outerlands_" + #base; \
	spawner_width = w; \
	spawner_height = h; \
}

OUTERLANDS_BASE(som_ship, 75, 36)
OUTERLANDS_BASE(vsd_ship, 26, 43)
// OUTERLANDS_BASE(icc_base, 57, 51)
OUTERLANDS_BASE(cm_base_new, 170, 44)
OUTERLANDS_BASE(coe_base, 48, 59)
OUTERLANDS_BASE(clf_cell, 40, 35)
OUTERLANDS_BASE(ntf_lz, 59, 48)
OUTERLANDS_BASE(som_lz, 41, 54)

#undef OUTERLANDS_BASE

/// Both the outerlands and the base on top of it can bring a ladder for the same tile, and only one of them would lead anywhere.
/obj/structure/ladder/LateInitialize()
	for(var/obj/structure/ladder/other in loc)
		if(other != src && other.type == type && type == /obj/structure/ladder)
			qdel(other)
	return ..()
