/*
 * Walk between the ground map and the outerlands without a loading spot, over the mountain pass in outerlands_pass.dm.
 *
 * Where two of these places meet, the last rows of each are swapped, at round start, for copies of what's on the other side of the line.
 * Stepping onto a copy moves you to the tile it was copied from, where everything within view looks the same.
 * People and loose items near the line are shown on the other side too. The map files aren't changed.
 */

/// How many rows are copied past the line. Has to cover half the height of the screen.
#define SEAM_DEPTH 8
/// The furthest into the outerlands the line may be put to find a better match.
#define SEAM_MAX_INSET 17
/// With fewer open tiles than this along either edge, the maps keep the rope crossing.
#define SEAM_MIN_OPENINGS 5
/// Every item near the line is checked for a changed look once in this many ticks of the subsystem.
#define SEAM_ITEM_SLICES 10
/// Players this many tiles from the line or closer get the distant look.
#define SEAM_HAZE_RANGE 14
/// Holds the shape of the distant part of the screen. Never drawn itself.
#define SEAM_HAZE_MASK_PLANE -44
#define SEAM_HAZE_MASK_RENDER_TARGET "*SEAM_HAZE_MASK_PLANE"
/// Has to be between LIT_GAME_RENDER_PLATE and RENDER_PLANE_NON_GAME.
#define SEAM_HAZE_PLATE 41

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

/// Marks a copied tile as distant, more so further from the line.
/obj/effect/abstract/seam_haze
	name = ""
	icon = 'icons/effects/alphacolors.dmi'
	icon_state = "" // The solid white tile. Only its alpha counts.
	plane = SEAM_HAZE_MASK_PLANE
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = RESIST_ALL

/atom/movable/screen/plane_master/seam_haze_mask
	name = "Distant terrain mask"
	documentation = "Holds the shape of the terrain across a map crossing. Only used to cut out the distant terrain plate, never drawn."
	plane = SEAM_HAZE_MASK_PLANE
	appearance_flags = PLANE_MASTER|NO_CLIENT_COLOR
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	render_target = SEAM_HAZE_MASK_RENDER_TARGET
	render_relay_planes = list()
	critical = PLANE_CRITICAL_DISPLAY // Dropping it would draw the shape on the screen.

/atom/movable/screen/plane_master/seam_haze_mask/Initialize(mapload, datum/hud/hud_owner, datum/plane_master_group/home, offset)
	. = ..()
	add_filter("soft_steps", 1, gauss_blur_filter(6))

/atom/movable/screen/plane_master/rendering_plate/seam_haze
	name = "Distant terrain plate"
	documentation = "A blurred, paler copy of the lit game, cut to the terrain across a map crossing and drawn over it. Hidden unless the player is near one."
	plane = SEAM_HAZE_PLATE
	render_relay_planes = list(RENDER_PLANE_MASTER)
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	start_hidden = TRUE

/atom/movable/screen/plane_master/rendering_plate/seam_haze/Initialize(mapload, datum/hud/hud_owner, datum/plane_master_group/home, offset)
	. = ..()
	add_filter("distance_blur", 1, gauss_blur_filter(1))
	// Only mixes and scales the colours that are there, so it doesn't glow at night.
	add_filter("distance_colour", 2, color_matrix_filter(list(0.8,0.1,0.13,0, 0.13,0.84,0.15,0, 0.07,0.07,0.84,0, 0,0,0,1, 0,0,0,0)))
	add_filter("distance_shape", 3, alpha_mask_filter(render_source = OFFSET_RENDER_TARGET(SEAM_HAZE_MASK_RENDER_TARGET, offset)))

/// A line where the south of one level meets the north of another. A tile keeps its x across it.
/datum/seam_line
	var/north_z
	/// The last real row of the northern level.
	var/north_row
	var/south_z
	/// The first real row of the southern level.
	var/south_row
	/// By x, TRUE where the line is. Elsewhere both sides are left as they are.
	var/list/columns

/datum/seam_line/New(north_z, north_row, south_z, south_row, list/columns)
	src.north_z = north_z
	src.north_row = north_row
	src.south_z = south_z
	src.south_row = south_row
	src.columns = columns

/// The tile across the line that a tile near it is, or shows. Null if it isn't near the line.
/datum/seam_line/proc/across(turf/spot)
	if(!columns[spot.x])
		return null
	if(spot.z == north_z && spot.y <= north_row + SEAM_DEPTH - 1 && spot.y >= north_row - SEAM_DEPTH)
		return locate(spot.x, south_row + spot.y - north_row + 1, south_z)
	if(spot.z == south_z && spot.y >= south_row - SEAM_DEPTH + 1 && spot.y <= south_row + SEAM_DEPTH)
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
	/// The last real row of the ground map, and the first of the outerlands.
	var/ground_row
	var/outer_row
	/// By x, TRUE where a base stands in the way. Those columns are left alone.
	var/list/base_columns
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
	/// Players near the line: mob -> the plate that gives them the distant look.
	var/list/haze_plates = list()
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
		update_haze()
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

/// Whether this tile is on a strip that the copies cover, or will once the round has started. Whatever is put there is lost.
/datum/controller/subsystem/outerlands_seam/proc/is_covered(turf/spot)
	if(!laid_out && !building)
		return FALSE
	if(ground_row && spot.z == ground_z)
		return spot.y < ground_row
	return outer_row && spot.z == outer_z && spot.y > outer_row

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
			person.forceMove(pass_landing(spot.z == ground_z || (spot.z == SSmapping.pass_z && target?.z == ground_z), spot.x) || target)
			continue
		cross(person)

/datum/controller/subsystem/outerlands_seam/proc/lay_out()
	laid_out = FALSE
	find_edges_and_fill()
	building = FALSE

/// Finds the edges to join and fills in the pass between them.
/datum/controller/subsystem/outerlands_seam/proc/find_edges_and_fill()
	var/started = REALTIMEOFDAY
	ground_z = SSmapping.levels_by_trait(ZTRAIT_GROUND)[1]
	outer_z = world.maxz
	for(var/obj/structure/outerlands_exit/way AS in GLOB.outerlands_exits) // Some are on the open level above the ground.
		outer_z = min(outer_z, way.z)
	var/bottom = world.maxy
	for(var/turf/spot AS in Z_TURFS(ground_z)) // Maps smaller than the world are placed in the middle of it.
		if(walkable(spot))
			bottom = min(bottom, spot.y)
	ground_row = bottom + SEAM_DEPTH
	if(ground_row + SEAM_DEPTH > world.maxy)
		log_world("Outerlands seam: the ground map is too small.")
		return
	var/list/ground_open = list()
	var/ground_openings = open_columns(ground_row, ground_z, ground_open)
	var/list/outer_open
	var/outer_openings = 0
	for(var/inset in SEAM_DEPTH to SEAM_MAX_INSET)
		var/list/row_open = list()
		var/openings = open_columns(world.maxy - inset, outer_z, row_open, find_bases(world.maxy - inset))
		if(openings > outer_openings)
			outer_openings = openings
			outer_row = world.maxy - inset
			outer_open = row_open
		CHECK_TICK
	if(min(ground_openings, outer_openings) < SEAM_MIN_OPENINGS)
		log_world("Outerlands seam: only [ground_openings] and [outer_openings] open tiles along the edges, so this map keeps the ropes.")
		return
	base_columns = find_bases(outer_row)
	build_pass(ground_open, outer_open, ground_row, outer_row)
	laid_out = TRUE
	log_world("Outerlands seam: pass filled in after [(REALTIMEOFDAY - started) / 10]s, [ground_openings] tiles open on the ground's row [ground_row] and [outer_openings] on the outerlands' row [outer_row].")

/// Lays the copies along both lines.
/datum/controller/subsystem/outerlands_seam/proc/build()
	var/started = REALTIMEOFDAY
	keep_ways_clear()
	light_area = new(null)
	dark_area = new(null)
	var/list/ground_columns = new(world.maxx)
	var/list/outer_columns = new(world.maxx)
	for(var/x in 1 to world.maxx)
		ground_columns[x] = !isspaceturf(locate(x, ground_row, ground_z)) && !isspaceturf(locate(x, pass_north_row(), SSmapping.pass_z))
		outer_columns[x] = !base_columns[x] && !isspaceturf(locate(x, pass_south_row(), SSmapping.pass_z))
	lines += new /datum/seam_line(ground_z, ground_row, SSmapping.pass_z, pass_north_row(), ground_columns)
	lines += new /datum/seam_line(SSmapping.pass_z, pass_south_row(), outer_z, outer_row, outer_columns)
	for(var/datum/seam_line/line AS in lines)
		for(var/x in 1 to world.maxx)
			if(!line.columns[x])
				continue
			for(var/depth in 1 to SEAM_DEPTH)
				copy_tile(locate(x, line.south_row - depth + 1, line.south_z), locate(x, line.north_row - depth, line.north_z), depth)
				copy_tile(locate(x, line.north_row + depth - 1, line.north_z), locate(x, line.south_row + depth, line.south_z), depth)
				CHECK_TICK
	ready = TRUE
	sound_levels = list(ground_z, SSmapping.pass_z, outer_z)
	log_world("Outerlands seam: ready in [(REALTIMEOFDAY - started) / 10]s, levels [ground_z], [SSmapping.pass_z] and [outer_z].")

/// Fills a list with which columns of a row can be walked on, by x, and returns how many.
/datum/controller/subsystem/outerlands_seam/proc/open_columns(row, z, list/open, list/taken)
	. = 0
	open.len = world.maxx
	for(var/x in 1 to world.maxx)
		if(taken?[x] || !walkable(locate(x, row, z)))
			continue
		open[x] = TRUE
		.++

/// Which columns have part of a base where the copies would go, if the line was at this row.
/datum/controller/subsystem/outerlands_seam/proc/find_bases(row)
	var/list/taken = new(world.maxx)
	for(var/turf/spot AS in block(locate(1, row, outer_z), locate(world.maxx, row + SEAM_DEPTH, outer_z)))
		if(!istype(spot.loc, /area/outerlands))
			taken[spot.x] = TRUE
	return taken

/// Moves the exits and arrival points that are where the copies go to the nearest clear tile south of the line.
/datum/controller/subsystem/outerlands_seam/proc/keep_ways_clear()
	for(var/atom/movable/way AS in GLOB.outerlands_exits + GLOB.outerlands_arrivals)
		if(way.z != outer_z || way.y <= outer_row || base_columns[way.x])
			continue
		var/turf/nearest
		for(var/turf/spot AS in block(locate(1, outer_row - SEAM_DEPTH, outer_z), locate(world.maxx, outer_row - 1, outer_z)))
			if(istype(spot.loc, /area/outerlands) && walkable(spot) && !is_blocked_turf(spot) && (!nearest || get_dist(spot, way) < get_dist(nearest, way)))
				nearest = spot
		if(nearest)
			way.forceMove(nearest)

/// Makes a tile look like, and block like, the one it leads to.
/datum/controller/subsystem/outerlands_seam/proc/copy_tile(turf/original, turf/spot, depth)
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
	var/obj/effect/abstract/seam_haze/haze = new(spot)
	haze.alpha = min(100 + depth * 40, 255)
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
	for(var/mob/viewer AS in haze_plates)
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

/// Gives everyone near the line the distant look. It clears as they walk up to it, so nothing changes at the step across.
/datum/controller/subsystem/outerlands_seam/proc/update_haze()
	var/list/still_near = list()
	for(var/mob/viewer AS in GLOB.player_list)
		var/turf/spot = get_turf(viewer.client?.eye)
		if(!spot || !viewer.hud_used)
			continue
		var/distance
		for(var/datum/seam_line/line AS in lines)
			var/from_line
			if(spot.z == line.north_z)
				from_line = spot.y - line.north_row
			else if(spot.z == line.south_z)
				from_line = line.south_row - spot.y
			else
				continue
			distance = isnull(distance) ? from_line : min(distance, from_line)
		if(isnull(distance) || distance > SEAM_HAZE_RANGE)
			continue
		var/atom/movable/screen/plane_master/plate = viewer.hud_used.get_plane_master(GET_NEW_PLANE(SEAM_HAZE_PLATE, GET_TURF_PLANE_OFFSET(spot)))
		if(!plate)
			continue
		still_near[viewer] = plate
		if(haze_plates[viewer] != plate)
			clear_haze(viewer)
			haze_plates[viewer] = plate
			plate.alpha = 0
			plate.true_alpha = 0
			plate.unhide_plane(viewer)
			var/atom/movable/screen/plane_master/lit_game = viewer.hud_used.get_plane_master(GET_NEW_PLANE(LIT_GAME_RENDER_PLATE, plate.offset))
			lit_game?.add_relay_to(plate.plane)
		var/strength = clamp(distance * 100, 0, 255)
		if(plate.true_alpha == strength)
			continue
		plate.true_alpha = strength
		animate(plate, alpha = strength, time = 0.4 SECONDS)
	for(var/mob/viewer AS in haze_plates - still_near)
		clear_haze(viewer)

/datum/controller/subsystem/outerlands_seam/proc/clear_haze(mob/viewer)
	var/atom/movable/screen/plane_master/plate = haze_plates[viewer]
	haze_plates -= viewer
	if(QDELETED(plate))
		return
	// Anything still sent to a hidden plate would be drawn over the screen, so that stops first.
	var/atom/movable/screen/plane_master/lit_game = plate.home?.plane_masters[GET_NEW_PLANE(LIT_GAME_RENDER_PLATE, plate.offset)]
	lit_game?.remove_relay_from(plate.plane)
	plate.hide_plane(plate.home?.our_hud?.mymob)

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
			if(!listener_turf || listener_turf.z != other_z)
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

/// The clear spot nearest to this x in the foothills of the pass, on the ground map's side or the outerlands' side.
/datum/controller/subsystem/outerlands_seam/proc/pass_landing(ground_side, near_x = world.maxx / 2)
	var/datum/seam_line/line = ground_side ? lines[1] : lines[length(lines)]
	var/row = ground_side ? line.south_row - 5 : line.north_row + 4 // The two rows that join the openings up.
	var/turf/nearest
	for(var/turf/spot AS in block(locate(1, row, SSmapping.pass_z), locate(world.maxx, row + 1, SSmapping.pass_z)))
		if((!nearest || abs(spot.x - near_x) < abs(nearest.x - near_x)) && walkable(spot) && !is_blocked_turf(spot))
			nearest = spot
	return nearest

/datum/controller/subsystem/outerlands/leave_ground(mob/living/traveller, edge)
	if(!SSouterlands_seam.building)
		return ..()
	to_chat(traveller, span_warning("The way over the mountain is still closed. It should open within a minute."))
	travellers[traveller] = null // They're asked again if they stay.
	return FALSE

/datum/controller/subsystem/outerlands/find_arrival(edge, near_x)
	if(!SSouterlands_seam.ready || length(GLOB.outerlands_arrivals))
		return ..()
	return SSouterlands_seam.pass_landing(TRUE, near_x) || ..()

/obj/structure/outerlands_exit/leave(mob/living/user)
	if(SSouterlands_seam.building)
		to_chat(user, span_warning("The way over the mountain is still closed. It should open within a minute."))
		return
	if(!SSouterlands_seam.ready || length(GLOB.ground_arrivals))
		return ..()
	if(user.do_actions || !do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return
	var/turf/landing = SSouterlands_seam.pass_landing(FALSE, user.x)
	if(!landing)
		return
	log_game("[key_name(user)] left the outerlands for the mountain pass from [AREACOORD(user)].")
	rappel_travel(user, landing)

/obj/structure/outerlands_exit/examine(mob/user)
	. = ..()
	if(SSouterlands_seam.ready && !length(GLOB.ground_arrivals))
		. += span_notice("The ropes lead to the foot of the mountain pass. The colony is on its other side.")


/datum/controller/subsystem/outerlands/edge_near(turf/spot)
	. = ..()
	if(. && SSouterlands_seam.ready && SSouterlands_seam.across(spot))
		return 0

/datum/controller/subsystem/outerlands/can_land_on(turf/open/spot)
	return istype(spot.loc, /area/outerlands/seam) ? FALSE : ..()

#undef SEAM_DEPTH
#undef SEAM_MAX_INSET
#undef SEAM_MIN_OPENINGS
#undef SEAM_ITEM_SLICES
#undef SEAM_HAZE_RANGE
#undef SEAM_HAZE_MASK_PLANE
#undef SEAM_HAZE_MASK_RENDER_TARGET
#undef SEAM_HAZE_PLATE
