/*
 * The mountain pass between the ground map and the outerlands. Its own z level, laid out anew every round.
 * From north to south: the end of the tunnel from the ground map, a clearing, trails over a snowy crest, and a clearing where the road to the outerlands starts.
 * Everyone who walks over shares it, and the trails meet at both clearings and along the crest. Some have ledges to climb.
 */

/// The world y of the pass's southernmost row, and how many rows it has.
#define PASS_BOTTOM 100
#define PASS_ROWS 60
/// How many rows the tunnel and the road take up at either end. Has to be more than SEAM_DEPTH, so there's nothing but tunnel to see across the line.
#define PASS_TUNNEL_ROWS 10
/// How far from either end the middle of its clearing is, and how large those are.
#define PASS_CAMP_MIDDLE 13
#define PASS_CAMP_WIDTH 11
#define PASS_CAMP_HEIGHT 5
#define PASS_TRAILS 3
/// How much rock to put around everything open, so nobody sees past it. The rest of the mountain is left empty.
#define PASS_ROCK_DEPTH 2
/// The same for the end of the tunnel, whose sides are shown on the ground map too.
#define PASS_TUNNEL_SIDES 12
/// How far from the middle row the snow and the bare rock reach.
#define PASS_SNOW_REACH 8
#define PASS_ROCK_REACH 15

/area/outerlands/pass
	name = "Mountain Pass"
	minimap_color = MINIMAP_AREA_CAVES

/// The end of a tunnel that starts in the dark.
/area/outerlands/pass/tunnel
	name = "Mountain Pass Tunnel"
	outside = FALSE
	ceiling = CEILING_UNDERGROUND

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

/// Lays out the pass between the tunnel that was settled on and the road.
/datum/controller/subsystem/outerlands_seam/proc/build_pass()
	var/pass_z = SSmapping.pass_z
	var/list/layout = new(PASS_ROWS * world.maxx) // TRUE where it's open, row by row from the south.
	for(var/row in 1 to PASS_CAMP_MIDDLE)
		for(var/offset in -1 to 1)
			layout[(row - 1) * world.maxx + road_x + offset] = TRUE
			layout[(PASS_ROWS - row) * world.maxx + tunnel_x + offset] = TRUE
	carve_camp(layout, road_x, PASS_CAMP_MIDDLE)
	carve_camp(layout, tunnel_x, PASS_ROWS - PASS_CAMP_MIDDLE)
	carve_verge(layout)
	var/list/ledges = list()
	for(var/trail in 1 to PASS_TRAILS)
		carve_trail(layout, tunnel_x, road_x, (trail - (PASS_TRAILS + 1) / 2) * 7, trail % 2 ? null : ledges)
	carve_ridge(layout)

	var/turf/road_end = locate(road_x, outer_row, outer_z)
	var/north_floor = commonest_turf(tunnel_mouth, 6, FALSE) || /turf/open/lavaland/basalt
	var/south_floor = commonest_turf(road_end, 12, FALSE, road_end.type) || /turf/open/lavaland/basalt
	var/north_rock = commonest_turf(tunnel_mouth, 12, TRUE) || /turf/closed/mineral/smooth/basalt/indestructible
	var/south_rock = commonest_turf(road_end, 20, TRUE) || /turf/closed/mineral/smooth/basalt/indestructible
	var/area/outerlands/pass/pass_area = new(null)
	var/area/tunnel_area = pass_area
	var/turf/tunnel_start = locate(tunnel_x, ground_row, ground_z)
	var/area/tunnel_start_area = tunnel_start.loc
	if(!tunnel_start_area.daylight)
		tunnel_area = new /area/outerlands/pass/tunnel(null)
	var/middle = PASS_ROWS / 2
	var/wobble = 0 // Makes the edges of the snow and the rocky ground uneven.
	for(var/x in 1 to world.maxx)
		if(prob(40))
			wobble = clamp(wobble + pick(-1, 1), -2, 2)
		for(var/row in 1 - PASS_ROCK_DEPTH to PASS_ROWS + PASS_ROCK_DEPTH)
			var/in_tunnel = row > PASS_ROWS - PASS_TUNNEL_ROWS && abs(x - tunnel_x) <= PASS_TUNNEL_SIDES
			if(!in_tunnel && !near_open(layout, x, row))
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
				if(open && abs(x - road_x) <= 1 && row <= PASS_CAMP_MIDDLE)
					new_type = road_end.type
			spot.change_area(spot.loc, in_tunnel ? tunnel_area : pass_area)
			spot.ChangeTurf(new_type)
			if(open && row == 1 && abs(x - road_x) > 1) // The same wall of fog as on the other side.
				new /obj/effect/forcefield/fog(spot)
			CHECK_TICK
	for(var/list/ledge AS in ledges)
		place_ledge(layout, ledge[1], ledge[2])
	scatter_boulders(layout)
	var/side = pick(-1, 1)
	for(var/row in 1 to PASS_TUNNEL_ROWS step 4)
		new /obj/structure/flora/drought/shroom/glow/trail(locate(tunnel_x + side, PASS_BOTTOM + PASS_ROWS - row - 1, pass_z))
		side = -side

/// Whether anything within PASS_ROCK_DEPTH of here is open, or this is.
/datum/controller/subsystem/outerlands_seam/proc/near_open(list/layout, x, row)
	for(var/near_row in max(1, row - PASS_ROCK_DEPTH) to min(PASS_ROWS, row + PASS_ROCK_DEPTH))
		for(var/near_x in max(1, x - PASS_ROCK_DEPTH) to min(world.maxx, x + PASS_ROCK_DEPTH))
			if(layout[(near_row - 1) * world.maxx + near_x])
				return TRUE
	return FALSE

/// An uneven, roughly round clearing.
/datum/controller/subsystem/outerlands_seam/proc/carve_camp(list/layout, x, row)
	for(var/offset_row in -PASS_CAMP_HEIGHT to PASS_CAMP_HEIGHT)
		var/width = round(PASS_CAMP_WIDTH * sqrt(1 - (offset_row / (PASS_CAMP_HEIGHT + 1)) ** 2))
		for(var/open_x in x - width + rand(0, 1) to x + width - rand(0, 1))
			if(abs(open_x - x) <= 1 || (row + offset_row > PASS_TUNNEL_ROWS && row + offset_row <= PASS_ROWS - PASS_TUNNEL_ROWS))
				open_tile(layout, open_x, row + offset_row)

/// Open ground to both sides of the road, all the way to the fog. It narrows towards it.
/datum/controller/subsystem/outerlands_seam/proc/carve_verge(list/layout)
	var/left = 6
	var/right = 6
	for(var/row in 1 to PASS_TUNNEL_ROWS)
		left = clamp(left + rand(0, 1), 6, PASS_CAMP_WIDTH - 1)
		right = clamp(right + rand(0, 1), 6, PASS_CAMP_WIDTH - 1)
		for(var/x in max(2, road_x - left) to min(world.maxx - 1, road_x + right))
			layout[(row - 1) * world.maxx + x] = TRUE

/// Winds a trail from the northern clearing to the southern one, running along the slope every few rows.
/datum/controller/subsystem/outerlands_seam/proc/carve_trail(list/layout, start, end, spread, list/ledges)
	var/top = PASS_ROWS - PASS_CAMP_MIDDLE
	var/x = round(start + spread)
	for(var/row = top, row >= PASS_CAMP_MIDDLE, row--)
		if(!(row % 5) && row < top - 3)
			var/goal = row <= PASS_CAMP_MIDDLE + 4 ? end + spread : LERP(start, end, (top - row) / (top - PASS_CAMP_MIDDLE)) + spread * 2 + rand(-8, 8)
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
		if(ledges && (row == 22 || row == 42))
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
	if(x > 1 && x < world.maxx && row > PASS_TUNNEL_ROWS - 2 && row <= PASS_ROWS - PASS_TUNNEL_ROWS)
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
	for(var/row in PASS_CAMP_MIDDLE to PASS_ROWS - PASS_CAMP_MIDDLE)
		for(var/x in 2 to world.maxx - 1)
			if(!layout[(row - 1) * world.maxx + x] || !prob(10) || (row <= PASS_TUNNEL_ROWS + 2 && abs(x - road_x) <= 1))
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

/// The type most of the ground near a tile is made of, or its rock. Null if there's none that can be used elsewhere.
/datum/controller/subsystem/outerlands_seam/proc/commonest_turf(turf/middle, range, rock, except)
	var/list/counts = list()
	for(var/turf/spot AS in RANGE_TURFS(range, middle))
		if(rock ? istype(spot, /turf/closed/mineral/smooth) : ((istype(spot, /turf/open/floor/plating/ground) || istype(spot, /turf/open/ground)) && spot.type != except))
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

/// The middles of the two clearings.
/datum/controller/subsystem/outerlands_seam/proc/pass_north_camp()
	return locate(tunnel_x, PASS_BOTTOM + PASS_ROWS - PASS_CAMP_MIDDLE - 1, SSmapping.pass_z)

/datum/controller/subsystem/outerlands_seam/proc/pass_south_camp()
	return locate(road_x, PASS_BOTTOM + PASS_CAMP_MIDDLE - 1, SSmapping.pass_z)

#undef PASS_BOTTOM
#undef PASS_ROWS
#undef PASS_TUNNEL_ROWS
#undef PASS_CAMP_MIDDLE
#undef PASS_CAMP_WIDTH
#undef PASS_CAMP_HEIGHT
#undef PASS_TRAILS
#undef PASS_ROCK_DEPTH
#undef PASS_TUNNEL_SIDES
#undef PASS_SNOW_REACH
#undef PASS_ROCK_REACH
