/*
 * Walk between the ground map and the outerlands without a loading spot, over the mountain pass in outerlands_pass.dm.
 *
 * - The ground map gets one tunnel, three tiles wide, cut through nothing but rock at a random spot of its southern edge. No spot, no pass: people need a shuttle on that map.
 * - The outerlands keep one fixed way in: the road that runs north into the fog at OUTERLANDS_ROAD_X.
 *
 * Past the last tile of each lie copies of what's on the other side of the line. Stepping onto a copy moves you to the tile it was copied from.
 * Behind the tunnel those reach far enough that both sides look like one place, as nearly every ground map has empty space past its edge.
 * Where there's no room for that, a single row hides in fog instead. Nothing else on either map is changed.
 * People and loose items near a line are shown on the other side too. The map files aren't changed.
 */

/// How many rows are copied past a line without fog. Has to cover half the height of the screen.
#define SEAM_DEPTH 8
/// How far to either side of the tunnel the ground map is copied, for whoever looks out of it from the pass.
#define SEAM_VIEW_WIDTH 12
/// The longest tunnel to cut, and the length from which one looks like a tunnel.
#define TUNNEL_MAX_LENGTH 45
#define TUNNEL_GOOD_LENGTH 4
/// The middle of the road into the fog in outerlands.dmm. It ends at the top of the map.
#define OUTERLANDS_ROAD_X 175
/// Every item near the line is checked for a changed look once in this many ticks of the subsystem.
#define SEAM_ITEM_SLICES 10

/// Copies of the terrain across the line. Nothing stays in here.
/area/outerlands/seam
	name = "Outskirts"
	area_flags = NO_DROPPOD|NO_CONSTRUCTION

/area/outerlands/seam/dark
	outside = FALSE
	ceiling = CEILING_UNDERGROUND

/area/outerlands/seam/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	SSouterlands_seam.cross(arrived)

/// The look of something across the line.
/obj/effect/abstract/seam_copy
	name = ""
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = RESIST_ALL

	/// What this shows. Null for things that never move, seen through open air.
	var/atom/movable/original
	/// The original's appearance when it was last copied.
	var/shown_look

/obj/effect/abstract/seam_copy/Destroy()
	original = null
	shown_look = null
	return ..()

/obj/effect/abstract/seam_copy/proc/look_like(atom/movable/thing)
	shown_look = thing.appearance
	appearance = thing.appearance
	name = ""
	render_target = null
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	setDir(thing.dir)
	SET_PLANE_IMPLICIT(src, PLANE_TO_TRUE(thing.plane))
	if(!isobj(thing))
		return
	density = thing.density
	set_opacity(thing.opacity)
	if(thing.light_range && thing.light_on)
		set_light(thing.light_range, thing.light_power, thing.light_color)
	else if(light_range)
		set_light(0)

/// Pushing the copy of a crate pushes the crate.
/obj/effect/abstract/seam_copy/Bumped(atom/movable/pusher)
	. = ..()
	if(!isliving(pusher) || !isobj(original) || original.anchored)
		return
	if(pusher.move_force < original.get_move_resist() * MOVE_FORCE_PUSH_RATIO)
		return
	step(original, get_dir(pusher, src))

/// Fog over the way on, where the other side can't be shown.
/obj/effect/abstract/seam_fog
	name = "fog"
	icon = 'icons/effects/effects.dmi'
	icon_state = "smoke"
	layer = FLY_LAYER
	anchored = TRUE
	opacity = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = RESIST_ALL

/obj/effect/abstract/seam_fog/Initialize(mapload)
	. = ..()
	setDir(pick(GLOB.cardinals))

/// A line where the south of one level meets the north of another. A tile keeps its x across it.
/datum/seam_line
	var/north_z
	/// The last real row of the northern level.
	var/north_row
	var/south_z
	/// The first real row of the southern level.
	var/south_row
	/// The middle of the way, and how many tiles to either side of it the line reaches.
	var/middle
	var/reach
	/// How many rows are copied on each side. A single one hides in fog.
	var/depth

/datum/seam_line/New(north_z, north_row, south_z, south_row, middle, reach, depth)
	src.north_z = north_z
	src.north_row = north_row
	src.south_z = south_z
	src.south_row = south_row
	src.middle = middle
	src.reach = reach
	src.depth = depth

/// The tile across the line that a tile near it is, or shows. Null if it isn't near the line.
/datum/seam_line/proc/across(turf/spot)
	if(abs(spot.x - middle) > reach)
		return null
	if(spot.z == north_z && spot.y <= north_row + depth - 1 && spot.y >= north_row - depth)
		return locate(spot.x, south_row + spot.y - north_row + 1, south_z)
	if(spot.z == south_z && spot.y >= south_row - depth + 1 && spot.y <= south_row + depth)
		return locate(spot.x, north_row + spot.y - south_row - 1, north_z)
	return null

SUBSYSTEM_DEF(outerlands_seam)
	name = "Outerlands Seam"
	wait = 0.1 SECONDS
	flags = SS_NO_INIT|SS_BACKGROUND
	runlevels = RUNLEVEL_LOBBY|RUNLEVEL_SETUP|RUNLEVEL_GAME
	/// TRUE once the line is in place, FALSE if these maps can't have one, null before that's known.
	var/ready
	/// TRUE once the pass is filled in, FALSE if these maps can't have one. Done in the lobby, since it's the slow part.
	var/laid_out
	/// TRUE while someone or something is being moved across.
	var/crossing = FALSE
	/// The middle of the tunnel on the ground map, its last real row, and where it comes out on open ground.
	var/tunnel_x
	var/ground_row
	var/turf/tunnel_mouth
	/// How many rows are copied past the tunnel.
	var/tunnel_depth
	/// The rock to cut for it, once the round starts in a mode that needs the way.
	var/list/turf/tunnel_rock
	/// The middle of the outerlands' road, and its last real row.
	var/road_x = OUTERLANDS_ROAD_X
	var/outer_row
	/// TRUE while the pass or the copies are being laid. Nobody can travel until it's done.
	var/building = FALSE
	var/ground_z
	var/outer_z
	/// Every line, from north to south.
	var/list/datum/seam_line/lines = list()
	/// People and items near the line: thing -> its copy across it.
	var/list/copies = list()
	/// Which slice of the items is checked next.
	var/item_slice = 0
	/// The levels that have a line on them, once those are in place. playsound() checks this for every sound.
	var/list/sound_levels
	var/area/outerlands/seam/light_area
	var/area/outerlands/seam/dark/dark_area

/datum/controller/subsystem/outerlands_seam/stat_entry(msg)
	msg = "Ready:[ready] Copies:[length(copies)]"
	return ..()

/datum/controller/subsystem/outerlands_seam/fire(resumed)
	if(ready)
		update_copies()
		return
	if(building || ready == FALSE || !length(GLOB.outerlands_exits))
		return
	if(isnull(laid_out))
		building = TRUE
		INVOKE_ASYNC(src, PROC_REF(lay_out))
		return
	if(!SSticker.HasRoundStarted())
		return
	ready = FALSE
	if(laid_out && (SSticker.mode.round_type_flags2 & MODE_2_OUTERLANDS_TRAVEL))
		building = TRUE
		INVOKE_ASYNC(src, PROC_REF(try_build))

/// Whether people can walk on this tile.
/datum/controller/subsystem/outerlands_seam/proc/walkable(turf/spot)
	return isopenturf(spot) && !isspaceturf(spot) && !isopenspaceturf(spot) && !istype(spot, /turf/open/liquid)

/// Whether this tile is part of one of the ways, or will be once the round has started. Whatever is put there is lost, or blocks it.
/datum/controller/subsystem/outerlands_seam/proc/is_covered(turf/spot)
	if(!laid_out && !building)
		return FALSE
	if(tunnel_mouth && spot.z == ground_z)
		return abs(spot.x - tunnel_x) <= 2 && spot.y <= tunnel_mouth.y + 2
	return outer_row && spot.z == outer_z && abs(spot.x - road_x) <= 1 && spot.y > outer_row - 3

/datum/controller/subsystem/outerlands_seam/proc/try_build()
	build()
	building = FALSE
	if(!ready)
		return
	for(var/mob/living/person AS in GLOB.mob_living_list) // They were standing where the copies went.
		var/turf/spot = person.loc
		if(!isturf(spot) || !istype(spot.loc, /area/outerlands/seam))
			continue
		var/turf/target = across(spot)
		if(!target || is_blocked_turf(target))
			person.forceMove(pass_landing(spot.z == ground_z || (spot.z == SSmapping.pass_z && target?.z == ground_z)) || target)
			continue
		cross(person)

/datum/controller/subsystem/outerlands_seam/proc/lay_out()
	laid_out = FALSE
	find_edges_and_fill()
	building = FALSE

/// Finds where the ways start and fills in the pass between them.
/datum/controller/subsystem/outerlands_seam/proc/find_edges_and_fill()
	var/started = REALTIMEOFDAY
	ground_z = SSmapping.levels_by_trait(ZTRAIT_GROUND)[1]
	outer_z = world.maxz
	for(var/obj/structure/outerlands_exit/way AS in GLOB.outerlands_exits) // Some are on the open level above the ground.
		outer_z = min(outer_z, way.z)
	for(var/x in road_x - 1 to road_x + 1)
		if(!walkable(locate(x, world.maxy - 1, outer_z)))
			log_world("Outerlands seam: the road at [road_x], [world.maxy] is blocked, so there's no way over land to any map.")
			return
	SSouterlands.find_edges() // Before the tunnel moves them.
	if(!find_tunnel())
		log_world("Outerlands seam: no rock to cut a tunnel through, so this map can only be reached by shuttle.")
		return
	outer_row = world.maxy - 1
	build_pass()
	laid_out = TRUE
	log_world("Outerlands seam: pass filled in after [(REALTIMEOFDAY - started) / 10]s. The tunnel is at [tunnel_x], [ground_row] and comes out at [tunnel_mouth.y] in [tunnel_mouth.loc], through [length(tunnel_rock)] tiles of rock[tunnel_depth == 1 ? ", with fog" : ""].")

/// TRUE for rock, ice and thicket that a tunnel may be cut through. Never for anything built.
/datum/controller/subsystem/outerlands_seam/proc/is_rock(turf/spot)
	return istype(spot, /turf/closed/mineral) || istype(spot, /turf/closed/gm) || istype(spot, /turf/closed/ice) || istype(spot, /turf/closed/ice_rock) || istype(spot, /turf/closed/perimeter)

/// Settles on a random spot along the southern edge where rock is all that lies between the edge and the open ground of the map.
/datum/controller/subsystem/outerlands_seam/proc/find_tunnel()
	var/list/main_ground = find_main_ground()
	var/list/bottoms = new(world.maxx)
	for(var/x in 1 to world.maxx) // Maps smaller than the world are placed in the middle of it.
		for(var/y in 1 to world.maxy)
			if(!isspaceturf(locate(x, y, ground_z)))
				bottoms[x] = y
				break
	var/list/good = list()
	var/list/usable = list()
	for(var/x in 4 to world.maxx - 3)
		var/bottom = bottoms[x]
		if(!bottom || bottoms[x - 2] != bottom || bottoms[x - 1] != bottom || bottoms[x + 1] != bottom || bottoms[x + 2] != bottom)
			continue
		var/list/plan = plan_tunnel(x, bottom, main_ground)
		if(!plan)
			continue
		var/turf/mouth = plan["mouth"]
		var/area/mouth_area = mouth.loc
		usable += list(plan)
		if(plan["depth"] > 1 && mouth_area.outside && mouth.y - plan["row"] >= TUNNEL_GOOD_LENGTH && mouth.y - plan["row"] <= TUNNEL_MAX_LENGTH / 2)
			good += list(plan)
		CHECK_TICK
	if(!length(usable))
		return FALSE
	if(!length(good)) // Then one of the shortest, and rather without fog.
		var/shortest = INFINITY
		for(var/list/plan AS in usable)
			var/turf/mouth = plan["mouth"]
			plan["length"] = mouth.y - plan["row"] + (plan["depth"] > 1 ? 0 : TUNNEL_MAX_LENGTH)
			shortest = min(shortest, plan["length"])
		for(var/list/plan AS in usable)
			if(plan["length"] <= shortest + 5)
				good += list(plan)
	var/list/roomy = list() // Not so close to the side of the map that people see past it.
	for(var/list/plan AS in good)
		var/turf/mouth = plan["mouth"]
		if(mouth.x > SEAM_VIEW_WIDTH && mouth.x <= world.maxx - SEAM_VIEW_WIDTH && bottoms[mouth.x - SEAM_VIEW_WIDTH] && bottoms[mouth.x + SEAM_VIEW_WIDTH])
			roomy += list(plan)
	var/list/chosen = pick(length(roomy) ? roomy : good)
	tunnel_mouth = chosen["mouth"]
	tunnel_x = tunnel_mouth.x
	ground_row = chosen["row"]
	tunnel_depth = chosen["depth"]
	tunnel_rock = chosen["rock"]
	return TRUE

/// What a tunnel here would take: its last real row, how many rows of copies fit behind it, the rock in the way and where it comes out. Null if it can't be dug.
/datum/controller/subsystem/outerlands_seam/proc/plan_tunnel(x, bottom, list/main_ground)
	// The copies go in the empty space past the edge, or in rock that's thick enough. Failing that there's one row of them, in fog.
	var/row = max(bottom, SEAM_DEPTH + 1)
	var/depth = SEAM_DEPTH
	for(var/turf/spot AS in block(locate(x - 2, bottom, ground_z), locate(x + 2, row, ground_z)))
		if(row != bottom && !is_bare_rock(spot))
			row = max(bottom, 2)
			depth = 1
			break
	var/list/rock = list()
	for(var/y in row to min(row + TUNNEL_MAX_LENGTH, world.maxy))
		var/open = 0
		for(var/turf/spot AS in block(locate(x - 1, y, ground_z), locate(x + 1, y, ground_z)))
			if(is_bare_rock(spot))
				rock += spot
				continue
			if(!walkable(spot) || is_blocked_turf(spot) || istype(spot.loc, /area/shuttle))
				return null
			if(main_ground[(spot.y - 1) * world.maxx + spot.x])
				open++
		if(open < 3)
			continue
		if(!length(rock) || !istype(get_turf(locate(x, y, ground_z)), /turf/open/floor/plating/ground) && !istype(locate(x, y, ground_z), /turf/open/ground))
			return null // Straight off the edge, or into a building.
		return list("mouth" = locate(x, y, ground_z), "row" = row, "depth" = depth, "rock" = rock)
	return null

/// Rock with nothing standing in it.
/datum/controller/subsystem/outerlands_seam/proc/is_bare_rock(turf/spot)
	if(!is_rock(spot))
		return FALSE
	for(var/obj/thing in spot)
		if(!istype(thing, /obj/effect))
			return FALSE
	return TRUE

/// Which tiles belong to the largest stretch of ground that hangs together, by (y - 1) * maxx + x. A tunnel into a sealed cave would lead nowhere.
/datum/controller/subsystem/outerlands_seam/proc/find_main_ground()
	var/list/patch_of = new(world.maxx * world.maxy)
	var/list/sizes = list()
	for(var/turf/start AS in Z_TURFS(ground_z))
		if(patch_of[(start.y - 1) * world.maxx + start.x] || !can_pass_over(start))
			continue
		var/patch = length(sizes) + 1
		var/list/queue = list(start)
		patch_of[(start.y - 1) * world.maxx + start.x] = patch
		for(var/index = 1, index <= length(queue), index++)
			for(var/direction in GLOB.cardinals)
				var/turf/beside = get_step(queue[index], direction)
				if(!beside || patch_of[(beside.y - 1) * world.maxx + beside.x] || !can_pass_over(beside))
					continue
				patch_of[(beside.y - 1) * world.maxx + beside.x] = patch
				queue += beside
			CHECK_TICK
		sizes += length(queue)
	var/largest = 1
	for(var/patch in 1 to length(sizes))
		if(sizes[patch] > sizes[largest])
			largest = patch
	for(var/index in 1 to length(patch_of))
		patch_of[index] = patch_of[index] == largest
		CHECK_TICK
	return patch_of

/// Like walkable(), but rivers count.
/datum/controller/subsystem/outerlands_seam/proc/can_pass_over(turf/spot)
	return walkable(spot) || istype(spot, /turf/open/liquid/water)

/// Cuts the tunnel and lays the copies behind it and past the road.
/datum/controller/subsystem/outerlands_seam/proc/build()
	var/started = REALTIMEOFDAY
	light_area = new(null)
	dark_area = new(null)
	var/tunnel_floor = commonest_turf(tunnel_mouth, 6, FALSE) || /turf/open/floor/plating/ground/dirt
	for(var/turf/spot AS in tunnel_rock)
		if(is_rock(spot)) // Somebody may have dug here already.
			spot.ChangeTurf(tunnel_floor)
	grow_fungus()
	place_signs()
	var/datum/seam_line/tunnel_line = new(ground_z, ground_row, SSmapping.pass_z, pass_north_row(), tunnel_x, SEAM_VIEW_WIDTH, tunnel_depth)
	var/datum/seam_line/road_line = new(SSmapping.pass_z, pass_south_row(), outer_z, outer_row, road_x, 1, 1)
	lines += tunnel_line
	lines += road_line
	for(var/datum/seam_line/line AS in lines)
		for(var/x in max(1, line.middle - line.reach) to min(world.maxx, line.middle + line.reach))
			for(var/depth in 1 to line.depth)
				var/turf/beyond = locate(x, line.north_row - depth, line.north_z)
				if(abs(x - line.middle) <= 2 || isspaceturf(beyond)) // Only the way itself may replace what a map has there.
					copy_tile(locate(x, line.south_row - depth + 1, line.south_z), beyond, line)
				var/turf/seen = locate(x, line.north_row + depth - 1, line.north_z)
				if(!isspaceturf(seen))
					copy_tile(seen, locate(x, line.south_row + depth, line.south_z), line)
				CHECK_TICK
	ready = TRUE
	sound_levels = list(ground_z, SSmapping.pass_z, outer_z)
	log_world("Outerlands seam: ready in [(REALTIMEOFDAY - started) / 10]s, levels [ground_z], [SSmapping.pass_z] and [outer_z].")

/// Glowing patches along the walls of the tunnel, so people see where it goes.
/datum/controller/subsystem/outerlands_seam/proc/grow_fungus()
	var/side = pick(-1, 1)
	for(var/y in ground_row + 1 to tunnel_mouth.y - 1 step 4)
		new /obj/structure/flora/drought/shroom/glow/trail(locate(tunnel_x + side, y, ground_z))
		side = -side

/// A sign by each way, which also marks it on the map.
/datum/controller/subsystem/outerlands_seam/proc/place_signs()
	place_sign(tunnel_mouth, NORTH, "a tunnel south to the mountain pass")
	place_sign(locate(road_x, outer_row - 3, outer_z), SOUTH, "the road north to the mountain pass, and to the colony behind it")

/datum/controller/subsystem/outerlands_seam/proc/place_sign(turf/beside, away, leads_to)
	for(var/distance in 0 to 3)
		for(var/side in list(-2, 2, -3, 3))
			var/turf/spot = locate(beside.x + side, beside.y + (away == NORTH ? distance : -distance), beside.z)
			if(!walkable(spot) || is_blocked_turf(spot))
				continue
			var/obj/structure/pass_sign/sign = new(spot)
			sign.desc = "It points to [leads_to]."
			return

/obj/structure/pass_sign
	name = "trail sign"
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "trail_marker"
	anchored = TRUE
	density = FALSE
	resistance_flags = RESIST_ALL

/obj/structure/pass_sign/Initialize(mapload)
	. = ..()
	SSminimaps.add_marker(src, MINIMAP_FLAG_ALL, image('icons/UI_icons/map_blips.dmi', null, "rappel", MINIMAP_BLIPS_LAYER))

/obj/structure/flora/drought/shroom/glow/trail
	light_range = 2.5
	light_power = 0.6
	light_color = "#7be8c8"
	light_on = TRUE

/// Makes a tile look like, and block like, the one it leads to.
/datum/controller/subsystem/outerlands_seam/proc/copy_tile(turf/original, turf/spot, datum/seam_line/line)
	for(var/obj/thing in spot)
		if(!istype(thing, /obj/effect/landmark) && !istype(thing, /obj/docking_port) && !istype(thing, /obj/effect/abstract))
			qdel(thing)
	var/area/original_area = original.loc
	spot.change_area(spot.loc, original_area.daylight ? light_area : dark_area)
	var/turf/look = copy_turf(original, spot)
	// Rock and rooms by the open get their light from daylight that spills in, which is only worked out when the round starts.
	for(var/area/lit_area AS in SSdaylight.daylight_areas)
		var/mutable_appearance/spill = lit_area.daylight_leaked?[look]
		if(spill)
			spot.add_overlay(get_daylight_overlay_appearance(spill.alpha, GET_TURF_PLANE_OFFSET(spot)))
	for(var/obj/thing in look)
		if(!can_show(thing))
			continue
		if(look == original)
			add_copy(thing, spot)
			continue
		var/obj/effect/abstract/seam_copy/prop = new(spot)
		prop.look_like(thing)
	if(line.depth == 1)
		new /obj/effect/abstract/seam_fog(spot)
	RegisterSignals(original, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_INITIALIZED_ON), PROC_REF(on_arrival))
	RegisterSignal(original, COMSIG_TURF_CHANGE, PROC_REF(on_turf_change))

/// Copies only the ground or wall. Returns the turf it was copied from, which is further down if the original is open air.
/datum/controller/subsystem/outerlands_seam/proc/copy_turf(turf/original, turf/spot)
	var/turf/look = original
	while(isopenspaceturf(look) && GET_TURF_BELOW(look))
		look = GET_TURF_BELOW(look)
	spot.ChangeTurf(look.type)
	spot.icon = look.icon
	spot.icon_state = look.icon_state
	spot.setDir(look.dir)
	spot.color = look.color
	return look

/// Something was built, dug or broken near the line.
/datum/controller/subsystem/outerlands_seam/proc/on_turf_change(turf/source, path, list/new_baseturfs, flags, list/post_change_callbacks)
	SIGNAL_HANDLER
	post_change_callbacks += CALLBACK(src, PROC_REF(recopy_turf))

/datum/controller/subsystem/outerlands_seam/proc/recopy_turf(turf/changed)
	var/turf/spot = across(changed)
	if(istype(spot?.loc, /area/outerlands/seam))
		copy_turf(changed, spot)

/// The tile across a line that a tile near one is, or shows. Null if it isn't near any.
/datum/controller/subsystem/outerlands_seam/proc/across(turf/spot)
	for(var/datum/seam_line/line AS in lines)
		. = spot && line.across(spot)
		if(.)
			return

/// Moves something that stepped on a copy to the real tile, with whatever it pulls or carries.
/datum/controller/subsystem/outerlands_seam/proc/cross(atom/movable/arrived)
	if(!ready || !isturf(arrived.loc) || istype(arrived, /obj/effect) || istype(arrived, /obj/hitbox) || istype(arrived, /obj/docking_port) || istype(arrived, /atom/movable/lighting_mask) || isdead(arrived))
		return
	if(HAS_TRAIT(arrived, TRAIT_TANK_DESANT)) // Goes along with the hull they stand on.
		return
	if(arrived.pulledby && arrived.pulledby.z != arrived.z) // Whoever pulls it is taking it along.
		return
	var/turf/target = across(arrived.loc)
	if(!target || istype(target.loc, /area/outerlands/seam))
		return
	if(istype(arrived, /atom/movable/projectile))
		carry_projectile(arrived, target)
		return
	var/list/group = crossing_group(arrived)
	if(!may_all_cross(group, target) || !hull_fits(arrived, target))
		tell_stopped(arrived)
		turn_back(arrived)
		return
	var/slide = 32 // Going south.
	for(var/datum/seam_line/line AS in lines)
		if(arrived.z == line.south_z && target.z == line.north_z)
			slide = -32
	var/slide_time = max(world.icon_size / max(arrived.glide_size, 1) * world.tick_lag, world.tick_lag)
	var/turf/left = arrived.loc
	var/list/pulls = list()
	for(var/mob/living/puller in group)
		if(puller.pulling)
			pulls[puller.pulling] = puller
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_towing_winch(arrived)
	var/atom/movable/towed = winch?.hooked
	if(towed)
		winch.release(silent = TRUE)
		pulls[towed] = null
	var/list/aboard = clear_hull_way(arrived, target, slide > 0 ? SOUTH : NORTH)
	for(var/atom/movable/member AS in group)
		var/from_x = 0
		var/from_y = slide
		var/time = slide_time
		if(member in pulls) // Still a step behind. It ends up on the same tile, so it gets the next step's time to close up too.
			from_x = (member.x - left.x) * world.icon_size
			from_y = (member.y - left.y) * world.icon_size
			time *= 2
		stop_copy(member)
		crossing = TRUE
		var/was_z_moving = member.currently_z_moving
		member.currently_z_moving = CURRENTLY_Z_MOVING_GENERIC // Or riders would fall off and grips break.
		member.forceMove(target)
		member.currently_z_moving = was_z_moving
		crossing = FALSE
		slide_in(member, from_x, from_y, time)
		if(!member.invisibility) // Whoever watches from the side they left sees them walk on.
			add_copy(member, left)
			if(copies[member])
				slide_in(copies[member], from_x, from_y, time)
		var/list/riders = list(member)
		if(isvehicle(member))
			var/obj/vehicle/vehicle = member
			if(vehicle.occupants)
				riders += vehicle.occupants
		for(var/mob/rider in riders)
			if(!rider.client || get_turf(rider.client.eye) != target) // Passengers looking at the inside of a tank see nothing move.
				continue
			var/view_y = rider.client.pixel_y
			rider.client.pixel_y = view_y + slide
			animate(rider.client, pixel_y = view_y, time = slide_time)
	keep_aboard(arrived, aboard)
	for(var/atom/movable/member AS in group)
		if(QDELETED(member))
			continue
		if(member.pulledby && member.pulledby.z != member.z) // Somebody who isn't coming along.
			member.pulledby.stop_pulling()
		if(member.pulling && member.pulling.z != member.z)
			member.stop_pulling()
	for(var/atom/movable/pulled AS in pulls)
		var/mob/living/puller = pulls[pulled]
		if(!puller || QDELETED(pulled) || QDELETED(puller) || puller.pulling == pulled || pulled.loc != puller.loc)
			continue
		usr = puller // Nothing can be pulled without one.
		puller.start_pulling(pulled)
	if(towed && !QDELETED(towed) && towed.z == arrived.z)
		winch.hook(towed)
	for(var/mob/viewer AS in GLOB.player_list)
		if(!(viewer.z in sound_levels))
			continue
		for(var/speaker in viewer.client?.seen_messages)
			for(var/datum/chatmessage/chat AS in viewer.client.seen_messages[speaker])
				place_message(chat)

/// Whether something may go over a line to this tile. Checked for whoever or whatever steps over, and all it pulls, tows, rides or carries as a vehicle.
/// One of them being refused stops them all. For rules of a mode to build on.
/datum/controller/subsystem/outerlands_seam/proc/may_cross(atom/movable/who, turf/target)
	return TRUE

/// Puts something that stepped on a copy back on the last real tile of its own level.
/datum/controller/subsystem/outerlands_seam/proc/turn_back(atom/movable/arrived)
	for(var/datum/seam_line/line AS in lines)
		if(!line.across(arrived.loc))
			continue
		var/mob/living/walker = isliving(arrived) ? arrived : null
		var/atom/movable/pulled = walker?.pulling
		arrived.forceMove(locate(arrived.x, arrived.z == line.north_z ? line.north_row : line.south_row, arrived.z))
		if(pulled && !QDELETED(pulled) && walker.pulling != pulled)
			usr = walker
			walker.start_pulling(pulled)
		return

/// Finishes the step something was taking when it was moved across, so it glides instead of jumping.
/datum/controller/subsystem/outerlands_seam/proc/slide_in(atom/movable/thing, from_x, from_y, time)
	var/end_x = thing.pixel_x
	var/end_y = thing.pixel_y
	thing.pixel_x = end_x + from_x
	thing.pixel_y = end_y + from_y
	animate(thing, pixel_x = end_x, pixel_y = end_y, time = time)

/// Whether something near the line should be shown across it.
/datum/controller/subsystem/outerlands_seam/proc/can_show(atom/movable/thing)
	if(thing.invisibility || !thing.icon)
		return FALSE
	return !istype(thing, /obj/effect/abstract) && !istype(thing, /obj/effect/landmark) && !istype(thing, /obj/effect/lighting_mask_holder) && !istype(thing, /obj/docking_port) && !istype(thing, /atom/movable/projectile)

/datum/controller/subsystem/outerlands_seam/proc/on_arrival(turf/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(ready && isobj(arrived) && !copies[arrived] && can_show(arrived))
		add_copy(arrived, across(source))

/datum/controller/subsystem/outerlands_seam/proc/add_copy(atom/movable/thing, turf/target)
	if(!target || copies[thing] || QDELETED(thing))
		return
	var/obj/effect/abstract/seam_copy/copy = new(target)
	copy.original = thing
	copy.look_like(thing)
	copies[thing] = copy
	RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(stop_copy), override = TRUE)
	RegisterSignal(thing, COMSIG_MOVABLE_MOVED, PROC_REF(update_copy), override = TRUE) // Right away, so both glide together.

/// Moves a copy to where its original is now, and updates its look.
/datum/controller/subsystem/outerlands_seam/proc/update_copy(atom/movable/thing)
	SIGNAL_HANDLER
	var/obj/effect/abstract/seam_copy/copy = copies[thing]
	if(!copy)
		return
	var/turf/target = isturf(thing.loc) && !thing.invisibility ? across(thing.loc) : null
	if(!target)
		stop_copy(thing)
		return
	if(copy.shown_look != thing.appearance || copy.dir != thing.dir || (isobj(thing) && copy.density != thing.density))
		copy.look_like(thing)
	if(copy.loc != target)
		copy.glide_size = thing.glide_size
		copy.loc = target

/// Shows everyone near the line on its other side, and keeps a share of the items up to date.
/datum/controller/subsystem/outerlands_seam/proc/update_copies()
	for(var/mob/living/person AS in GLOB.mob_living_list)
		if(copies[person])
			update_copy(person)
			continue
		var/turf/spot = person.loc
		if(isturf(spot) && (spot.z == ground_z || spot.z == outer_z || spot.z == SSmapping.pass_z) && !person.invisibility)
			add_copy(person, across(spot))
	item_slice = (item_slice + 1) % SEAM_ITEM_SLICES
	for(var/index = length(copies) - item_slice, index >= 1, index -= SEAM_ITEM_SLICES)
		if(index <= length(copies))
			update_copy(copies[index])

/datum/controller/subsystem/outerlands_seam/proc/stop_copy(atom/movable/thing)
	SIGNAL_HANDLER
	var/obj/effect/abstract/seam_copy/copy = copies[thing]
	if(!copy)
		return
	copies -= thing
	UnregisterSignal(thing, list(COMSIG_QDELETING, COMSIG_MOVABLE_MOVED))
	qdel(copy)

/// Copies are as bright as what they show.
/datum/controller/subsystem/daylight/get_daylight_on(turf/spot)
	if(istype(spot.loc, /area/outerlands/seam))
		spot = SSouterlands_seam.across(spot) || spot
	return ..(spot)

/// The view normally zooms a little between levels at different heights. Not here, they're meant to look like one place.
/datum/plane_master_group/main/build_planes_offset(datum/hud/source, new_offset, use_scale = TRUE)
	. = ..()
	if(!SSouterlands_seam.crossing)
		return
	for(var/key, plane_master in plane_masters)
		var/atom/movable/screen/plane_master/plate = plane_master
		animate(plate, transform = plate.transform, time = 0)

/// Rock that's only shown here can't be dug, or it would open onto rock that's still solid.
/turf/closed/mineral/attackby(obj/item/I, mob/living/user, params)
	if(!istype(loc, /area/outerlands/seam) || !istype(I, /obj/item/tool/pickaxe))
		return ..()
	balloon_alert(user, "too hard")
	return TRUE

/turf/closed/plasmacutter_act(mob/user, obj/item/tool)
	if(!istype(loc, /area/outerlands/seam) || !isplasmacutter(tool))
		return ..()
	balloon_alert(user, "too hard")
	return FALSE

// ---- Speech and emotes carry over the line ----

/// Everyone who can hear something, on both sides of a line if it's near one.
/proc/get_hearers_over_seam(view_radius, atom/source)
	. = get_hearers_in_view(view_radius, source)
	var/turf/shown = SSouterlands_seam.ready && SSouterlands_seam.across(get_turf(source))
	if(shown)
		. = (. || list()) | get_hearers_in_view(view_radius, shown)

/// How far apart two things are, counting through a line if they're on either side of one.
/proc/get_dist_over_seam(atom/first, atom/second)
	var/turf/first_turf = get_turf(first)
	var/turf/second_turf = get_turf(second)
	if(SSouterlands_seam.ready && first_turf && second_turf && first_turf.z != second_turf.z)
		first_turf = SSouterlands_seam.across(first_turf) || first_turf
	return get_dist(first_turf, second_turf)

/// Players on the other side of a line, as if the two levels were one piece of ground: each with how far east and north of them the source is.
/datum/controller/subsystem/outerlands_seam/proc/listeners_across(turf/source, range)
	if(!(source.z in sound_levels))
		return
	for(var/datum/seam_line/line AS in lines)
		if(abs(source.x - line.middle) > range) // There's a mountain in between.
			continue
		var/other_z
		var/shown_y // Can be past the edge of the map, so this isn't a turf.
		if(source.z == line.north_z && source.y - line.north_row < range)
			other_z = line.south_z
			shown_y = line.south_row + source.y - line.north_row + 1
		else if(source.z == line.south_z && line.south_row - source.y < range)
			other_z = line.north_z
			shown_y = line.north_row + source.y - line.south_row - 1
		else
			continue
		for(var/mob/listener AS in SSmobs.clients_by_zlevel[other_z] | SSmobs.dead_players_by_zlevel[other_z])
			var/turf/listener_turf = get_turf(listener)
			if(!listener_turf || listener_turf.z != other_z || abs(listener_turf.x - line.middle) > range)
				continue
			var/east = source.x - listener_turf.x
			var/north = shown_y - listener_turf.y
			if(east * east + north * north <= range * range)
				LAZYSET(., listener, list(east, north))

/// Points a sound at its source for a listener across a line. It's then played without a turf.
/proc/aim_sound(sound/heard, list/offset, falloff)
	heard.x = offset[1]
	heard.y = 1
	heard.z = offset[2]
	heard.falloff = falloff

/// Plays a sound to those who'd hear it across a line. Follows the rules of playsound().
/datum/controller/subsystem/outerlands_seam/proc/carry_sound(turf/source, soundin, vol, vary, range, falloff, is_global, frequency, channel, ambient_sound, ignore_walls, sound/heard)
	var/list/listeners = listeners_across(source, range)
	if(!length(listeners))
		return
	if(!ignore_walls)
		var/turf/shown = across(source)
		listeners &= shown ? get_hearers_in_view(range, shown, RECURSIVE_CONTENTS_CLIENT_MOBS) : list()
	for(var/mob/listener AS in listeners)
		if(ambient_sound && !(listener.client?.prefs?.toggles_sound & SOUND_AMBIENCE))
			continue
		if(listener.stat == DEAD && (!SSticker.mode || (SSticker.mode.round_type_flags2 & MODE_2_NO_GHOSTS_STRICT)) && !check_rights_for(listener.client, R_ADMIN))
			continue
		aim_sound(heard, listeners[listener], falloff || FALLOFF_SOUNDS * max(round(vol * 0.05), 1))
		listener.playsound_local(null, soundin, vol, vary, frequency, falloff, is_global, channel, heard)

/// Everyone who can see something from across the line.
/proc/viewers_across_seam(atom/source)
	var/turf/shown = SSouterlands_seam.ready && SSouterlands_seam.across(get_turf(source))
	return shown ? viewers(shown) : list()

/datum/chatmessage/finish_image_generation(mheight, atom/target, mob/owner, complete_text, lifespan)
	. = ..()
	SSouterlands_seam.place_message(src)

/// Hangs a speech bubble on the speaker, or on their copy if they're across the line from whoever reads it.
/datum/controller/subsystem/outerlands_seam/proc/place_message(datum/chatmessage/chat)
	if(!ready || !chat.message || !chat.message_loc)
		return
	var/turf/reader = get_turf(chat.owned_by?.eye)
	var/turf/speaker = get_turf(chat.message_loc)
	if(!reader || !speaker)
		return
	var/atom/anchor = chat.message_loc
	if(reader.z != speaker.z)
		anchor = copies[anchor] || anchor
	if(chat.message.loc == anchor)
		return
	chat.message.loc = anchor
	SET_PLANE_EXPLICIT(chat.message, RUNECHAT_PLANE, anchor)

// ---- Ropes from the other edges and the trail markers lead to the pass, so everyone crosses the mountain ----

/// A clear spot by the end of the pass nearest to the ground map, or to the outerlands.
/datum/controller/subsystem/outerlands_seam/proc/pass_landing(ground_side)
	var/list/spots = list()
	var/turf/camp = ground_side ? pass_north_camp() : pass_south_camp()
	for(var/turf/spot AS in RANGE_TURFS(4, camp))
		if(walkable(spot) && !is_blocked_turf(spot))
			spots += spot
	return length(spots) ? pick(spots) : camp

/datum/controller/subsystem/outerlands/leave_ground(mob/living/traveller, edge)
	if(!SSouterlands_seam.building)
		return ..()
	to_chat(traveller, span_warning("The way over the mountain is still closed. It should open within a minute."))
	travellers[traveller] = null // They're asked again if they stay.
	return FALSE

/datum/controller/subsystem/outerlands/find_arrival(edge, near_x)
	if(!SSouterlands_seam.ready || length(GLOB.outerlands_arrivals))
		return ..()
	return SSouterlands_seam.pass_landing(TRUE) || ..()

/obj/structure/outerlands_exit/leave(mob/living/user)
	if(SSouterlands_seam.building)
		to_chat(user, span_warning("The way over the mountain is still closed. It should open within a minute."))
		return
	if(!SSouterlands_seam.ready || length(GLOB.ground_arrivals))
		return ..()
	if(user.do_actions || !do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return
	var/turf/landing = SSouterlands_seam.pass_landing(FALSE)
	if(!landing)
		return
	log_game("[key_name(user)] left the outerlands for the mountain pass from [AREACOORD(user)].")
	rappel_travel(user, landing)

/obj/structure/outerlands_exit/examine(mob/user)
	. = ..()
	if(!SSouterlands.has_way_over_land())
		. += span_notice("The trail ends here. The colony can only be reached by shuttle.")
	else if(SSouterlands_seam.ready && !length(GLOB.ground_arrivals))
		. += span_notice("The ropes lead to the foot of the mountain pass. The colony is on its other side.")
	else
		. += span_notice("You can head back towards the colony from here.")


/// Nobody by the tunnel is asked about ropes, they're about to walk.
/datum/controller/subsystem/outerlands/edge_near(turf/spot)
	. = ..()
	if(. && SSouterlands_seam.ready && abs(spot.x - SSouterlands_seam.tunnel_x) <= 4 && spot.y <= SSouterlands_seam.tunnel_mouth.y + 3)
		return 0

/datum/controller/subsystem/outerlands/can_land_on(turf/open/spot)
	return istype(spot.loc, /area/outerlands/seam) ? FALSE : ..()

#undef SEAM_DEPTH
#undef SEAM_VIEW_WIDTH
#undef TUNNEL_MAX_LENGTH
#undef TUNNEL_GOOD_LENGTH
#undef OUTERLANDS_ROAD_X
#undef SEAM_ITEM_SLICES
