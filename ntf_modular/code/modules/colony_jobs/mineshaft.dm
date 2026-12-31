/*
 * The mine: a z level made every round with the same size and coordinates as the ground map.
 * It's solid rock with random tunnels and two old sewer lines, and never lies under space.
 * Dig down to it, or back up, by using a pickaxe in hand. A few old shafts are open from the start.
 */

#define MINE_ROCK 0
#define MINE_TUNNEL 1
#define MINE_SEWER 2
/// One tunnel for this many turfs of map.
#define MINE_TURFS_PER_TUNNEL 1800
#define MINE_WALK_LENGTH 350
#define OLD_SHAFTS 4

/area/ground_mineshaft
	name = "Mineshaft"
	icon_state = "cave"
	requires_power = FALSE
	ceiling = CEILING_DEEP_UNDERGROUND
	outside = FALSE
	minimap_color = MINIMAP_AREA_CAVES
	ambience = list('sound/ambience/ambicave.ogg')

/turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft
	baseturfs = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft

/turf/open/floor/plating/mine_sewer
	name = "sewer floor"
	desc = "Old plating, slick with something you'd rather not look at."
	baseturfs = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft

/turf/closed/mineral/smooth/mineshaft
	name = "rock"
	desc = "Solid rock. A pickaxe would get through it."
	open_turf_type = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft
	baseturfs = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft
	var/ore_type

/turf/closed/mineral/smooth/mineshaft/Initialize(mapload)
	. = ..()
	if(prob(7))
		ore_type = pickweight(GLOB.geo_major_ore_weights)
		var/obj/item/ore/ore = ore_type
		add_overlay(mutable_appearance('icons/obj/mining.dmi', initial(ore.icon_state)))

/// Breaks the rock open and drops what was in it.
/turf/closed/mineral/smooth/mineshaft/proc/mine_out()
	var/dropped_ore = ore_type
	var/turf/opened = ChangeTurf(open_turf_type)
	drop_mined_ore(opened, dropped_ore)

/proc/drop_mined_ore(turf/spot, ore_type)
	if(ore_type)
		for(var/i in 1 to rand(1, 3))
			var/obj/item/ore/ore = new ore_type(spot)
			ore.assay(MINESHAFT_SITE)
	if(prob(0.5))
		new /obj/item/research_product/geo_artifact(spot)

/turf/closed/mineral/smooth/mineshaft/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	if(. || !istype(I, /obj/item/tool/pickaxe) || isplasmacutter(I) || user.do_actions)
		return
	var/obj/item/tool/pickaxe/pickaxe = I
	playsound(src, pickaxe.drill_sound, 25, TRUE)
	if(!do_after(user, pickaxe.digspeed, NONE, src, BUSY_ICON_BUILD) || !istype(src, /turf/closed/mineral/smooth/mineshaft))
		return TRUE
	mine_out()
	return TRUE

/turf/closed/mineral/smooth/mineshaft/plasmacutter_act(mob/user, obj/item/tool)
	var/dropped_ore = ore_type
	var/turf/spot = locate(x, y, z)
	. = ..()
	if(.)
		drop_mined_ore(spot, dropped_ore)

// ---- Generation ----

/datum/controller/subsystem/mapping/loadWorld()
	. = ..()
	generate_mineshaft()

/// Makes the mine while the maps load, so its turfs are set up along with everything else.
/datum/controller/subsystem/mapping/proc/generate_mineshaft()
	var/list/ground_levels = levels_by_trait(ZTRAIT_GROUND)
	if(!length(ground_levels))
		return
	var/ground_z = ground_levels[1]
	var/datum/space_level/level = add_new_zlevel("Mineshaft", list(ZTRAIT_BASETURF = "/turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft"), contain_turfs = FALSE)
	var/mine_z = level.z_value
	// The part of the map that isn't space.
	var/min_x = world.maxx
	var/min_y = world.maxy
	var/max_x = 1
	var/max_y = 1
	var/ground_size = 0
	for(var/turf/ground_turf AS in Z_TURFS(ground_z))
		if(isspaceturf(ground_turf))
			continue
		ground_size++
		min_x = min(min_x, ground_turf.x)
		min_y = min(min_y, ground_turf.y)
		max_x = max(max_x, ground_turf.x)
		max_y = max(max_y, ground_turf.y)
	if(max_x - min_x < 30 || max_y - min_y < 30)
		return
	var/width = max_x - min_x + 1
	var/list/layout = mineshaft_layout(width, max_y - min_y + 1, ground_size)
	var/area/mine_area = new /area/ground_mineshaft(null)
	var/list/mine_turfs = list()
	for(var/y in min_y to max_y)
		for(var/x in min_x to max_x)
			if(isspaceturf(locate(x, y, ground_z)))
				continue
			var/turf/spot = locate(x, y, mine_z)
			var/new_type = /turf/closed/mineral/smooth/mineshaft
			if(x <= min_x + 1 || y <= min_y + 1 || x >= max_x - 1 || y >= max_y - 1 || isspaceturf(locate(x + 1, y, ground_z)) || isspaceturf(locate(x - 1, y, ground_z)) || isspaceturf(locate(x, y + 1, ground_z)) || isspaceturf(locate(x, y - 1, ground_z)))
				new_type = /turf/closed/mineral/smooth/indestructible
			else
				switch(layout[(y - min_y) * width + x - min_x + 1])
					if(MINE_TUNNEL)
						new_type = /turf/open/floor/plating/ground/desertdam/cave/inner_cave_floor/mineshaft
					if(MINE_SEWER)
						new_type = /turf/open/floor/plating/mine_sewer
			mine_turfs += new new_type(spot)
		CHECK_TICK
	mine_area.contents.Add(mine_turfs)
	build_area_turfs(mine_z, FALSE)
	reg_in_areas_in_z(list(mine_area))
	SScolony_jobs.mine_z = mine_z

/// Modular pieces of the ground map load after the mine is made, so the parts under them were left out as space.
/datum/controller/subsystem/mapping/proc/refresh_mineshaft()
	var/mine_z = SScolony_jobs.mine_z
	if(!mine_z)
		return
	var/ground_z = levels_by_trait(ZTRAIT_GROUND)[1]
	var/area/mine_area = GLOB.areas_by_type[/area/ground_mineshaft]
	for(var/turf/mine_turf AS in Z_TURFS(mine_z))
		CHECK_TICK
		var/turf/closed/mineral/smooth/indestructible/old_edge = mine_turf
		if(!isspaceturf(mine_turf) && !istype(old_edge))
			continue
		if(isspaceturf(locate(mine_turf.x, mine_turf.y, ground_z)))
			continue
		var/at_edge = FALSE
		for(var/direction in GLOB.cardinals)
			var/turf/beside = get_step(locate(mine_turf.x, mine_turf.y, ground_z), direction)
			if(!beside || isspaceturf(beside))
				at_edge = TRUE
				break
		if(at_edge && !isspaceturf(mine_turf))
			continue
		if(mine_turf.loc != mine_area)
			mine_turf.change_area(mine_turf.loc, mine_area)
		mine_turf.ChangeTurf(at_edge ? /turf/closed/mineral/smooth/indestructible : /turf/closed/mineral/smooth/mineshaft)

/// A flat list of MINE_* values, row by row: two sewer lines, with tunnels wandering off from them and each other.
/proc/mineshaft_layout(width, height, ground_size)
	var/list/layout = new(width * height)
	for(var/i in 1 to length(layout))
		layout[i] = MINE_ROCK
	var/list/open_spots = list()
	var/line = rand(round(height * 0.3), round(height * 0.7))
	for(var/x in 5 to width - 4)
		if(prob(4))
			line = clamp(line + pick(-1, 1), 6, height - 6)
		for(var/offset in -1 to 1)
			layout[(line + offset - 1) * width + x] = MINE_SEWER
		if(!(x % 8))
			open_spots += list(list(x, line))
	line = rand(round(width * 0.3), round(width * 0.7))
	for(var/y in 5 to height - 4)
		if(prob(4))
			line = clamp(line + pick(-1, 1), 6, width - 6)
		for(var/offset in -1 to 1)
			layout[(y - 1) * width + line + offset] = MINE_SEWER
		if(!(y % 8))
			open_spots += list(list(line, y))
	for(var/walker in 1 to round(ground_size / MINE_TURFS_PER_TUNNEL))
		var/list/start = pick(open_spots)
		var/x = start[1]
		var/y = start[2]
		var/direction = pick(GLOB.cardinals)
		for(var/step in 1 to MINE_WALK_LENGTH)
			if(prob(15))
				direction = pick(GLOB.cardinals)
			x = clamp(x + (direction == EAST) - (direction == WEST), 5, width - 5)
			y = clamp(y + (direction == NORTH) - (direction == SOUTH), 5, height - 5)
			for(var/index in list((y - 1) * width + x, (y - 1) * width + x + 1, y * width + x))
				if(layout[index] == MINE_ROCK)
					layout[index] = MINE_TUNNEL
		open_spots += list(list(x, y))
	return layout

// ---- Getting in and out ----

/// The mine turf under a ground turf, or null.
/proc/get_mine_turf(turf/ground_turf)
	if(!ground_turf || !SScolony_jobs.mine_z || ground_turf.z != SScolony_jobs.ground_z)
		return null
	return locate(ground_turf.x, ground_turf.y, SScolony_jobs.mine_z)

/// TRUE if this spot in the mine is open, or can be broken open.
/proc/can_open_mine(turf/mine_turf)
	return mine_turf && !isspaceturf(mine_turf) && (!mine_turf.density || istype(mine_turf, /turf/closed/mineral/smooth/mineshaft)) && !(locate(/obj/structure/ladder) in mine_turf)

/// Breaks open the rock around a spot in the mine.
/proc/open_mine_around(turf/mine_turf)
	for(var/turf/closed/mineral/smooth/mineshaft/rock in RANGE_TURFS(1, mine_turf))
		rock.ChangeTurf(rock.open_turf_type)

/// TRUE if a shaft can come up here: bare ground or road, not a building's floor.
/proc/can_dig_shaft(turf/candidate)
	if(!istype(candidate, /turf/open/ground) && !istype(candidate, /turf/open/floor/plating/ground) && !istype(candidate, /turf/open/urban/street))
		return FALSE
	return is_free_job_turf(candidate) && can_open_mine(get_mine_turf(candidate))

/obj/structure/ladder/mineshaft
	name = "mineshaft"
	desc = "A ladder in a rough shaft between the surface and the mine. A shovel can fill it in."
	crafted = TRUE
	/// Old shafts can't be filled in, so there is always a way out.
	var/permanent = FALSE

/obj/structure/ladder/mineshaft/attackby(obj/item/item, mob/user, params)
	if(!istype(item, /obj/item/tool/shovel))
		return ..()
	if(permanent)
		balloon_alert(user, "too deep to fill")
		return TRUE
	if(user.do_actions || !do_after(user, 10 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return TRUE
	user.visible_message(span_notice("[user] fills in [src]."))
	var/obj/structure/ladder/other_end = up || down
	if(other_end)
		qdel(other_end)
	qdel(src)
	return TRUE

/// Makes a shaft from a ground turf to the mine below.
/proc/make_mineshaft(turf/ground_turf, permanent = FALSE)
	var/turf/below = get_mine_turf(ground_turf)
	open_mine_around(below)
	var/obj/structure/ladder/mineshaft/bottom = new(below)
	var/obj/structure/ladder/mineshaft/top = new(ground_turf, null, bottom)
	bottom.permanent = permanent
	top.permanent = permanent
	mark_colony_job(top, "ladder", 'icons/UI_icons/map_blips.dmi')
	return top

/obj/item/tool/pickaxe/examine(mob/user)
	. = ..()
	if(!isplasmacutter(src))
		. += span_notice("Use it in hand to dig a shaft down to the mine, or up through the rock or roof above you.")

/obj/item/tool/pickaxe/attack_self(mob/user)
	. = ..()
	if(!isplasmacutter(src))
		dig_shaft(user)

/obj/item/tool/pickaxe/proc/dig_shaft(mob/living/user)
	var/turf/start = get_turf(user)
	if(user.do_actions)
		return
	if(can_dig_up(start))
		var/can_go_down = SScolony_jobs.running && can_dig_shaft(start)
		var/choice = can_go_down ? tgui_alert(user, "Which way do you want to dig?", "Dig a shaft", list("Up", "Down")) : "Up"
		if(!choice || user.incapacitated() || get_turf(user) != start || user.get_active_held_item() != src)
			return
		if(choice == "Up")
			dig_up(user, start)
			return
	if(!SScolony_jobs.running || !SScolony_jobs.mine_z)
		return
	var/turf/ground_turf = start.z == SScolony_jobs.mine_z ? locate(start.x, start.y, SScolony_jobs.ground_z) : start
	if(!can_dig_shaft(ground_turf))
		balloon_alert(user, "can't dig here")
		return
	user.visible_message(span_notice("[user] starts digging a shaft."), span_notice("You start digging a shaft."))
	playsound(start, drill_sound, 25, TRUE)
	if(!do_after(user, digspeed * 5, NONE, start, BUSY_ICON_BUILD) || !can_dig_shaft(ground_turf))
		return
	make_mineshaft(ground_turf)
	user.visible_message(span_notice("[user] breaks through."), span_notice("You break through and fix a ladder in the shaft."))

/// Opens the old shafts, sets out the first work, and rarely puts some xenomorphs in the tunnels.
/datum/controller/subsystem/colony_jobs/proc/open_mine()
	for(var/turf/open/spot in Z_TURFS(mine_z))
		if(istype(spot, /turf/open/floor/plating/mine_sewer))
			sewer_turfs += spot
		else if(!isspaceturf(spot))
			tunnel_turfs += spot
		CHECK_TICK
	for(var/i in 1 to MAX_MINE_FAULTS)
		make_mine_work(TRUE)
	for(var/i in 1 to OLD_SHAFTS)
		var/turf/spot = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_dig_shaft)))
		if(spot)
			make_mineshaft(spot, TRUE)
	if(!prob(35))
		return
	for(var/i in 1 to rand(2, 4))
		var/xeno_type = pick(/mob/living/carbon/xenomorph/beetle/ai, /mob/living/carbon/xenomorph/mantis/ai, /mob/living/carbon/xenomorph/scorpion/ai)
		new xeno_type(pick(tunnel_turfs + sewer_turfs), TRUE, XENO_HIVE_FORSAKEN)

#undef MINE_ROCK
#undef MINE_TUNNEL
#undef MINE_SEWER
#undef MINE_TURFS_PER_TUNNEL
#undef MINE_WALK_LENGTH
#undef OLD_SHAFTS
