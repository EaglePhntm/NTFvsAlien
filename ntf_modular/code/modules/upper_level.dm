/*
 * Ground maps with a single level get one above it, made while the maps load.
 * Buildings have roofs there, caves have more rock on top of them, and everywhere else is open air you can fall through.
 * Climb up with a ladder against a wall, or dig up through rock or a roof with a pickaxe.
 */

/area/upper_level
	name = "Rooftops"
	icon_state = "blue"
	requires_power = FALSE
	outside = TRUE
	ceiling = CEILING_NONE

/area/upper_level/rock
	name = "Upper Caves"
	icon_state = "cave"
	outside = FALSE
	ceiling = CEILING_UNDERGROUND
	minimap_color = MINIMAP_AREA_CAVES

/turf/open/floor/roof/upper_level
	name = "roof"
	desc = "It should hold your weight."
	baseturfs = /turf/open/openspace

/turf/open/floor/glass/reinforced/upper_level
	name = "glass roof"
	desc = "You can see the room below."
	baseturfs = /turf/open/openspace

/turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/upper_level
	baseturfs = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/upper_level

/turf/closed/mineral/smooth/upper_level
	desc = "Solid rock. A pickaxe would get through it."
	open_turf_type = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/upper_level
	baseturfs = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/upper_level

/turf/closed/mineral/smooth/upper_level/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	if(. || !istype(I, /obj/item/tool/pickaxe) || isplasmacutter(I) || user.do_actions)
		return
	var/obj/item/tool/pickaxe/pickaxe = I
	playsound(src, pickaxe.drill_sound, 25, TRUE)
	if(do_after(user, pickaxe.digspeed, NONE, src, BUSY_ICON_BUILD) && istype(src, /turf/closed/mineral/smooth/upper_level))
		ChangeTurf(open_turf_type)
	return TRUE

/datum/controller/subsystem/mapping
	/// The level made above the ground map, if it only had one.
	var/upper_level_z

// ---- Generation ----

/datum/controller/subsystem/mapping/LoadGroup(list/errorList, name, path, files, list/traits, list/default_traits, silent = FALSE, height_autosetup = TRUE)
	. = ..()
	// It has to be right above the ground, so it's made before anything else loads.
	if(path == configs[GROUND_MAP]?.map_path && name == configs[GROUND_MAP].map_name && !upper_level_z)
		generate_upper_level()

/datum/controller/subsystem/mapping/proc/generate_upper_level()
	var/list/ground_levels = levels_by_trait(ZTRAIT_GROUND)
	if(length(ground_levels) != 1)
		return
	var/ground_z = ground_levels[1]
	var/datum/space_level/ground_level = z_list[ground_z]
	if(ground_z != length(z_list) || ground_level.traits[ZTRAIT_UP])
		return
	var/list/upper_traits = ground_level.traits.Copy()
	upper_traits[ZTRAIT_DOWN] = TRUE
	upper_traits[ZTRAIT_BASETURF] = "/turf/open/openspace"
	ground_level.traits[ZTRAIT_UP] = TRUE
	generate_linkages_for_z_level(ground_z)
	var/datum/space_level/new_z_datum = add_new_zlevel("[ground_level.name] Upper Level", upper_traits, contain_turfs = FALSE)
	upper_level_z = new_z_datum.z_value
	var/area/upper_level/roof_area = new(null)
	var/area/upper_level/rock/rock_area = new(null)
	var/list/roof_turfs = list()
	var/list/rock_turfs = list()
	for(var/turf/ground_turf AS in Z_TURFS(ground_z))
		var/new_type = upper_turf_type(ground_turf)
		if(!new_type)
			continue
		var/turf/upper_turf = new new_type(locate(ground_turf.x, ground_turf.y, upper_level_z))
		if(ispath(new_type, /turf/closed/mineral))
			rock_turfs += upper_turf
		else
			roof_turfs += upper_turf
		CHECK_TICK
	roof_area.contents.Add(roof_turfs)
	rock_area.contents.Add(rock_turfs)
	build_area_turfs(upper_level_z, FALSE)
	reg_in_areas_in_z(list(roof_area, rock_area))

/// What goes above a ground turf. Null above space.
/datum/controller/subsystem/mapping/proc/upper_turf_type(turf/ground_turf)
	if(isspaceturf(ground_turf))
		return null
	var/area/ground_area = ground_turf.loc
	if(istype(ground_turf, /turf/closed/mineral) || ground_area.ceiling >= CEILING_UNDERGROUND)
		if(ground_turf.resistance_flags & INDESTRUCTIBLE)
			return /turf/closed/mineral/smooth/indestructible
		for(var/direction in GLOB.cardinals) // The edge of the map can't be dug through.
			var/turf/beside = get_step(ground_turf, direction)
			if(!beside || isspaceturf(beside))
				return /turf/closed/mineral/smooth/indestructible
		return /turf/closed/mineral/smooth/upper_level
	// Jungle and ice walls are as tall as the sky.
	if(istype(ground_turf, /turf/closed/gm) || istype(ground_turf, /turf/closed/ice) || istype(ground_turf, /turf/closed/ice_rock) || istype(ground_turf, /turf/closed/perimeter))
		return ground_turf.type
	if(ground_area.ceiling == CEILING_GLASS && !isclosedturf(ground_turf))
		return /turf/open/floor/glass/reinforced/upper_level
	if(isclosedturf(ground_turf) && ground_area.ceiling < CEILING_GLASS) // A wall in the open.
		return ground_turf.wall_top_type() || /turf/open/floor/roof/upper_level
	if(isclosedturf(ground_turf) || ground_area.ceiling >= CEILING_GLASS)
		return /turf/open/floor/roof/upper_level
	return /turf/open/openspace

/// Modular pieces of the map load later, so whatever is above them has to be brought up to date.
/datum/controller/subsystem/modularmapping/load_modular_maps()
	. = ..()
	SSmapping.refresh_mineshaft()
	SSmapping.refresh_upper_level()

/datum/controller/subsystem/mapping/proc/refresh_upper_level()
	if(!upper_level_z)
		return
	var/area/roof_area = GLOB.areas_by_type[/area/upper_level]
	var/area/rock_area = GLOB.areas_by_type[/area/upper_level/rock]
	for(var/turf/upper_turf AS in Z_TURFS(upper_level_z))
		var/new_type = upper_turf_type(locate(upper_turf.x, upper_turf.y, upper_level_z - 1))
		if(!new_type || upper_turf.type == new_type)
			continue
		var/area/new_area = ispath(new_type, /turf/closed/mineral) ? rock_area : roof_area
		if(upper_turf.loc != new_area)
			upper_turf.change_area(upper_turf.loc, new_area)
		upper_turf.ChangeTurf(new_type)
		CHECK_TICK

// ---- Digging up ----

/// TRUE if there's rock or a roof straight above that can be dug through.
/proc/can_dig_up(turf/start)
	var/turf/above = GET_TURF_ABOVE(start)
	if(!above || !isopenturf(start) || isopenspaceturf(above) || isspaceturf(above) || istype(above, /turf/closed/mineral/smooth/indestructible))
		return FALSE
	var/area/above_area = above.loc
	if(above_area.area_flags & NO_CONSTRUCTION)
		return FALSE
	return (istype(above, /turf/closed/mineral) || isopenturf(above)) && !(locate(/obj/structure/ladder) in start) && !(locate(/obj/structure/ladder) in above)

/obj/item/tool/pickaxe/proc/dig_up(mob/living/user, turf/start)
	user.visible_message(span_notice("[user] starts digging up."), span_notice("You start digging up."))
	playsound(start, drill_sound, 25, TRUE)
	if(!do_after(user, digspeed * 5, NONE, start, BUSY_ICON_BUILD) || !can_dig_up(start))
		return
	var/turf/above = GET_TURF_ABOVE(start)
	var/turf/closed/rock = above
	if(istype(rock))
		above = rock.ChangeTurf(rock.open_turf_type)
	var/obj/structure/ladder/dug_shaft/bottom = new(start)
	new /obj/structure/ladder/dug_shaft(above, null, bottom)
	user.visible_message(span_notice("[user] breaks through."), span_notice("You break through and fix a ladder in the shaft."))

/obj/structure/ladder/dug_shaft
	name = "shaft ladder"
	desc = "A ladder in a rough shaft. A wrench would take it down."
	crafted = TRUE

/obj/structure/ladder/dug_shaft/wrench_act(mob/living/user, obj/item/tool)
	if(user.do_actions)
		return TRUE
	tool.play_tool_sound(src)
	if(!do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return TRUE
	take_down(user)
	return TRUE

/obj/structure/ladder/dug_shaft/proc/take_down(mob/user)
	var/obj/structure/ladder/other_end = up || down
	if(other_end)
		qdel(other_end)
	qdel(src)

// ---- Leaning ladders ----

/obj/item/leaning_ladder
	name = "folding ladder"
	desc = "Lean it against a wall to climb onto the roof."
	icon = 'icons/obj/structures/structures.dmi'
	icon_state = "ladder10"
	w_class = WEIGHT_CLASS_BULKY
	force = 10
	attack_verb = list("hits", "whacks")

/obj/item/leaning_ladder/examine(mob/user)
	. = ..()
	. += span_notice("Use it on a wall next to you.")

/obj/item/leaning_ladder/afterattack(atom/target, mob/living/user, proximity)
	. = ..()
	if(proximity)
		lean_against(get_turf(target), user)

/obj/item/leaning_ladder/proc/lean_against(turf/wall, mob/living/user)
	var/turf/start = get_turf(user)
	if(user.do_actions || !isclosedturf(wall) || !(get_dir(start, wall) in GLOB.cardinals))
		return FALSE
	var/turf/top = GET_TURF_ABOVE(wall)
	var/turf/above = GET_TURF_ABOVE(start)
	if(!isopenspaceturf(above))
		balloon_alert(user, "something's in the way above")
		return FALSE
	if(!top || isclosedturf(top) || isspaceturf(top) || isopenspaceturf(top))
		balloon_alert(user, "nothing to climb onto")
		return FALSE
	if((locate(/obj/structure/ladder) in start) || (locate(/obj/structure/ladder) in top))
		balloon_alert(user, "there's a ladder already")
		return FALSE
	if(!do_after(user, 3 SECONDS, NONE, wall, BUSY_ICON_BUILD))
		return FALSE
	var/obj/structure/ladder/dug_shaft/leaning/bottom = new(start)
	bottom.lean_towards(get_dir(start, wall))
	new /obj/structure/ladder/dug_shaft/leaning(top, null, bottom)
	user.visible_message(span_notice("[user] leans a ladder against [wall]."))
	playsound(start, 'sound/weapons/genhit.ogg', 25, TRUE)
	qdel(src)
	return TRUE

/obj/structure/ladder/dug_shaft/leaning
	name = "leaning ladder"
	desc = "A folding ladder leaning against a wall. Drag it onto yourself to look up or down, or Alt-click it to pick it up."

/// Moves the picture up against the wall.
/obj/structure/ladder/dug_shaft/leaning/proc/lean_towards(direction)
	switch(direction)
		if(NORTH)
			pixel_y = 14
		if(SOUTH)
			pixel_y = -14
		if(EAST)
			pixel_x = 14
		if(WEST)
			pixel_x = -14

// The top end sits on a roof, so there's no hole to see through.
/obj/structure/ladder/dug_shaft/leaning/make_base_transparent()
	return

/obj/structure/ladder/dug_shaft/leaning/AltClick(mob/living/user)
	if(!isliving(user) || user.incapacitated() || !Adjacent(user) || user.do_actions)
		return ..()
	if(do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		take_down(user)

/obj/structure/ladder/dug_shaft/leaning/take_down(mob/user)
	var/obj/item/leaning_ladder/folded = new(drop_location())
	user?.put_in_hands(folded)
	return ..()

/datum/crafting_recipe/leaning_ladder
	name = "Folding Ladder"
	result = /obj/item/leaning_ladder
	time = 6 SECONDS
	reqs = list(/obj/item/stack/sheet/wood = 8)
	category = CAT_STRUCTURE

/datum/crafting_recipe/leaning_ladder/metal
	name = "Folding Ladder (Metal)"
	reqs = list(/obj/item/stack/sheet/metal = 5, /obj/item/stack/rods = 4)

/datum/supply_packs/engineering/leaning_ladder
	name = "Folding ladders"
	contains = list(/obj/item/leaning_ladder, /obj/item/leaning_ladder)
	cost = 20
