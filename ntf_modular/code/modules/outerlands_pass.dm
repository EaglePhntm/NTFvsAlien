/*
 * The mountain pass between the ground map and the outerlands. Its own z level, laid out anew every round.
 * Foothills that match the edge they meet, then rock, then a snowy crest. A few trails wind over it, some with ledges to climb.
 * Everyone who walks over shares it, and the trails meet along the foothills and the crest.
 */

/// The world y of the pass's southernmost row, and how many rows it has.
#define PASS_BOTTOM 100
#define PASS_ROWS 44
/// How many rows at each end follow the openings of the map they meet.
#define PASS_FOOTHILLS 4
#define PASS_TRAILS 4
/// How much rock to put around everything open, so nobody sees past it. The rest of the mountain is left empty.
#define PASS_ROCK_DEPTH 2
/// How many rows at each end are always filled, because they're shown across the line.
#define PASS_SHOWN_ROWS 8
/// How far those rows go on past the last openings.
#define PASS_MARGIN 12
/// How far from the middle row the snow and the bare rock reach.
#define PASS_SNOW_REACH 7
#define PASS_ROCK_REACH 15

/area/outerlands/pass
	name = "Mountain Pass"
	minimap_color = MINIMAP_AREA_CAVES

/// Snow on the pass, tiring to walk through until it's cleared.
/turf/open/floor/plating/ground/snow/layer1/pass
	baseturfs = /turf/open/lavaland/basalt

/turf/open/floor/plating/ground/snow/layer1/pass/deep
	icon_state = "snow_2_1"
	slayer = 2

/turf/open/floor/plating/ground/snow/layer1/pass/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(!isliving(arrived) || arrived.throwing || HAS_TRAIT(arrived, TRAIT_NOSUBMERGE))
		return
	var/mob/living/walker = arrived
	walker.next_move_slowdown += slayer * 0.4

/datum/controller/subsystem/mapping
	/// The empty level the mountain pass is laid out on once the round starts.
	var/pass_z

/datum/controller/subsystem/mapping/loadWorld()
	. = ..()
	var/datum/space_level/level = add_new_zlevel("Mountain Pass", list(ZTRAIT_BASETURF = "/turf/open/lavaland/basalt"), contain_turfs = FALSE)
	pass_z = level.z_value

/// Lays out the pass. Both lists say, by x, where the map it meets there can be walked on.
/datum/controller/subsystem/outerlands_seam/proc/build_pass(list/north_open, list/south_open, ground_row, outer_row)
	var/pass_z = SSmapping.pass_z
	var/list/layout = new(PASS_ROWS * world.maxx) // TRUE where it's open, row by row from the south.
	var/list/north_span = carve_foothills(layout, north_open, PASS_ROWS, -1)
	var/list/south_span = carve_foothills(layout, south_open, 1, 1)
	var/list/ledges = list()
	for(var/trail in 1 to PASS_TRAILS)
		carve_trail(layout, north_span, south_span, (trail - 0.5) / PASS_TRAILS, trail % 2 ? null : ledges)
	carve_ridge(layout)

	var/north_floor = commonest_turf(ground_row, ground_z, FALSE) || /turf/open/lavaland/basalt
	var/south_floor = commonest_turf(outer_row, outer_z, FALSE) || /turf/open/lavaland/basalt
	var/north_rock = commonest_turf(ground_row, ground_z, TRUE) || /turf/closed/mineral/smooth/basalt/indestructible
	var/south_rock = commonest_turf(outer_row, outer_z, TRUE) || /turf/closed/mineral/smooth/basalt/indestructible
	var/area/outerlands/pass/pass_area = new(null)
	var/middle = PASS_ROWS / 2
	var/wobble = 0 // Makes the edges of the snow and the rocky ground uneven.
	for(var/x in max(1, min(north_span[1], south_span[1]) - PASS_MARGIN) to min(world.maxx, max(north_span[2], south_span[2]) + PASS_MARGIN))
		if(prob(40))
			wobble = clamp(wobble + pick(-1, 1), -2, 2)
		for(var/row in 1 - PASS_ROCK_DEPTH to PASS_ROWS + PASS_ROCK_DEPTH)
			if(row > PASS_SHOWN_ROWS && row <= PASS_ROWS - PASS_SHOWN_ROWS && !near_open(layout, x, row))
				continue
			var/turf/spot = locate(x, PASS_BOTTOM + row - 1, pass_z)
			var/open = row >= 1 && row <= PASS_ROWS && layout[(row - 1) * world.maxx + x]
			var/from_middle = abs(row - middle) + (open ? wobble : 0)
			var/new_type
			if(from_middle <= PASS_SNOW_REACH)
				new_type = open ? (from_middle <= 3 ? /turf/open/floor/plating/ground/snow/layer1/pass/deep : /turf/open/floor/plating/ground/snow/layer1/pass) : /turf/closed/mineral/smooth/snowrock/indestructible
			else if(from_middle <= PASS_ROCK_REACH)
				new_type = open ? /turf/open/lavaland/basalt : /turf/closed/mineral/smooth/basalt/indestructible
			else if(row > middle)
				new_type = open ? north_floor : north_rock
			else
				new_type = open ? south_floor : south_rock
			spot.change_area(spot.loc, pass_area)
			spot.ChangeTurf(new_type)
			CHECK_TICK
	for(var/list/ledge AS in ledges)
		place_ledge(layout, ledge[1], ledge[2])
	scatter_boulders(layout)

/// Whether anything within PASS_ROCK_DEPTH of here is open, or this is.
/datum/controller/subsystem/outerlands_seam/proc/near_open(list/layout, x, row)
	for(var/near_row in max(1, row - PASS_ROCK_DEPTH) to min(PASS_ROWS, row + PASS_ROCK_DEPTH))
		for(var/near_x in max(1, x - PASS_ROCK_DEPTH) to min(world.maxx, x + PASS_ROCK_DEPTH))
			if(layout[(near_row - 1) * world.maxx + near_x])
				return TRUE
	return FALSE

/// Opens one end of the pass where the map it meets is open, and joins those openings up behind. Returns the first and last open x.
/datum/controller/subsystem/outerlands_seam/proc/carve_foothills(list/layout, list/open_columns, first_row, step)
	var/first
	var/last
	for(var/x in 1 to world.maxx)
		if(!open_columns[x])
			continue
		first ||= x
		last = x
		for(var/depth in 0 to PASS_FOOTHILLS - 1)
			layout[(first_row + depth * step - 1) * world.maxx + x] = TRUE
	for(var/x in first to last)
		for(var/depth in PASS_FOOTHILLS to PASS_FOOTHILLS + 1)
			layout[(first_row + depth * step - 1) * world.maxx + x] = TRUE
	return list(first, last)

/// Winds a trail from the northern foothills to the southern ones, running along the slope every few rows.
/datum/controller/subsystem/outerlands_seam/proc/carve_trail(list/layout, list/north_span, list/south_span, share, list/ledges)
	var/start = LERP(north_span[1] + 2, north_span[2] - 2, share)
	var/end = LERP(south_span[1] + 2, south_span[2] - 2, share)
	var/top = PASS_ROWS - PASS_FOOTHILLS
	var/x = round(start)
	for(var/row = top, row > PASS_FOOTHILLS, row--)
		if(!(row % 5))
			var/goal = LERP(start, end, (top - row) / (top - PASS_FOOTHILLS)) + (row > 10 ? rand(-12, 12) : 0)
			goal = clamp(round(goal), 4, world.maxx - 3)
			for(var/run in min(x, goal) - 1 to max(x, goal) + 1)
				open_tile(layout, run, row)
				open_tile(layout, run, row - 1)
			x = goal
		for(var/offset in -1 to 1)
			open_tile(layout, x + offset, row)
		if(prob(12)) // A hollow in the rock, to rest or hide in.
			var/side = pick(-3, 3)
			for(var/offset_x in -1 to 1)
				for(var/offset_row in -1 to 1)
					open_tile(layout, x + side + offset_x, row + offset_row)
		if(ledges && (row == 12 || row == 32))
			ledges += list(list(x, row))

/// Joins the trails along the crest, so everyone who crosses can run into each other there.
/datum/controller/subsystem/outerlands_seam/proc/carve_ridge(list/layout)
	var/middle = PASS_ROWS / 2
	var/first
	var/last
	for(var/x in 1 to world.maxx)
		if(layout[(middle - 1) * world.maxx + x])
			first ||= x
			last = x
	for(var/x in first to last)
		for(var/row in middle - 1 to middle + 1)
			open_tile(layout, x, row)

/datum/controller/subsystem/outerlands_seam/proc/open_tile(list/layout, x, row)
	if(x > 1 && x < world.maxx && row > PASS_FOOTHILLS && row <= PASS_ROWS - PASS_FOOTHILLS)
		layout[(row - 1) * world.maxx + x] = TRUE

/// A cliff edge right across a trail. Every other trail has none, for anyone dragging something.
/datum/controller/subsystem/outerlands_seam/proc/place_ledge(list/layout, x, row)
	var/index = (row - 1) * world.maxx
	while(x > 2 && layout[index + x - 1])
		x--
	while(x < world.maxx && layout[index + x])
		var/obj/structure/platform/rockcliff/ledge = new(locate(x, PASS_BOTTOM + row - 1, SSmapping.pass_z))
		ledge.setDir(SOUTH)
		x++

/// Boulders for cover, only where there's room to walk around them.
/datum/controller/subsystem/outerlands_seam/proc/scatter_boulders(list/layout)
	for(var/row in PASS_FOOTHILLS + 3 to PASS_ROWS - PASS_FOOTHILLS - 2)
		for(var/x in 2 to world.maxx - 1)
			if(!layout[(row - 1) * world.maxx + x] || !prob(10))
				continue
			var/turf/spot = locate(x, PASS_BOTTOM + row - 1, SSmapping.pass_z)
			if(prob(40))
				var/pile = pick(/obj/structure/rock/basalt/pile, /obj/structure/rock/basalt/pile/alt, /obj/structure/rock/basalt/pile/alt2)
				new pile(spot)
				continue
			var/roomy = TRUE
			for(var/turf/beside AS in RANGE_TURFS(1, spot))
				if(beside.density || (locate(/obj/structure) in beside))
					roomy = FALSE
					break
			if(roomy)
				var/boulder = pick(/obj/structure/rock/basalt, /obj/structure/rock/basalt/alt, /obj/structure/rock/basalt/alt2, /obj/structure/rock/basalt/alt3)
				new boulder(spot)
		CHECK_TICK

/// The type most of a row is made of: its ground, or its rock. Null if it has none that can be used elsewhere.
/datum/controller/subsystem/outerlands_seam/proc/commonest_turf(row, z, rock)
	var/list/counts = list()
	for(var/x in 1 to world.maxx)
		var/turf/spot = locate(x, row, z)
		if(rock ? istype(spot, /turf/closed/mineral/smooth) : (walkable(spot) && istype(spot.loc, /area/outerlands) == (z == outer_z)))
			counts[spot.type]++
	if(!length(counts))
		return null
	sortTim(counts, GLOBAL_PROC_REF(cmp_numeric_dsc), TRUE)
	var/commonest = counts[1]
	return rock ? (text2path("[commonest]/indestructible") || commonest) : commonest

/datum/controller/subsystem/outerlands_seam/proc/pass_north_row()
	return PASS_BOTTOM + PASS_ROWS - 1

/datum/controller/subsystem/outerlands_seam/proc/pass_south_row()
	return PASS_BOTTOM

#undef PASS_BOTTOM
#undef PASS_ROWS
#undef PASS_FOOTHILLS
#undef PASS_TRAILS
#undef PASS_ROCK_DEPTH
#undef PASS_SHOWN_ROWS
#undef PASS_MARGIN
#undef PASS_SNOW_REACH
#undef PASS_ROCK_REACH
