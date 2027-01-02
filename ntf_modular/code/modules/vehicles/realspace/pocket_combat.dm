/*
 * Fighting around the truck from pocket.dm.
 *
 * Shots keep their real path over the map. Going along the vehicle, they go through one of the columns on each tile, and
 * all of its rows one after the other. From the side it's the other way round. Which one it is depends on where it crosses
 * the tile, or on what it's aimed at. Either way there's always something on every line.
 */

/atom/movable/projectile
	/// Things in a truck like that = whether this hits them, so that everybody who asks gets the same answer
	var/list/settled_hits
	/// Row and column it was fired from, if that was in there
	var/list/fired_from_place
	/// Which part of a tile it goes through when it's exactly in the middle, from 0 to 1
	var/lane_roll

/// Shots between two places on the same tile never leave it, so the tile they start on has to be looked at as well
/atom/movable/projectile/fire_at(atom/target, mob/living/shooter, atom/source, range, speed, angle, recursivity, suppress_light = FALSE, atom/loc_override = source, scan_loc = FALSE)
	if(length(GLOB.fake_z_rooms))
		var/mob/living/gunner = shooter || firer
		var/datum/realspace_vehicle/pocket/room = gunner && GLOB.fake_z_rooms[gunner.loc]
		if(room?.is_aboard(gunner))
			fired_from_place = room.get_place(gunner)
			scan_loc = TRUE
	return ..(target, shooter, source, range, speed, angle, recursivity, suppress_light, loc_override, scan_loc)

/// The column of a tile a shot along the vehicle goes through, or the row if it comes from the side
/datum/realspace_vehicle/pocket/proc/get_shot_lane(atom/movable/projectile/proj, turf/spot, lengthwise)
	var/list/local = get_local(spot)
	var/list/lanes = lengthwise ? get_tile_columns(local[2]) : sortTim(get_tile_rows(local[1]), GLOBAL_PROC_REF(cmp_numeric_asc))
	var/fired_from = proj.fired_from_place?[lengthwise ? 2 : 1]
	if(fired_from in lanes)
		return fired_from
	var/atom/movable/aimed_at = proj.original_target
	if(ismovable(aimed_at) && aimed_at.loc == spot && (is_aboard(aimed_at) || is_piece(aimed_at)) && get_deck(aimed_at))
		return get_place(aimed_at)[lengthwise ? 2 : 1]
	if(length(lanes) == 1)
		return lanes[1]
	// Where its line crosses the middle of the tile, from 0 to 1 starting on the left or at the back
	var/upright = !!(dir & (NORTH|SOUTH)) == !!lengthwise
	var/speed_ahead = upright ? proj.y_offset : proj.x_offset
	var/steps = speed_ahead ? (upright ? ABS_COOR(spot.y) - proj.apy : ABS_COOR(spot.x) - proj.apx) / speed_ahead : 0
	var/across = upright ? proj.apx + steps * proj.x_offset - (spot.x - 1) * ICON_SIZE_X : proj.apy + steps * proj.y_offset - (spot.y - 1) * ICON_SIZE_Y
	across /= ICON_SIZE_X
	if((lengthwise ? get_side_direction(FALSE) : dir) & (SOUTH|WEST))
		across = 1 - across
	if(abs(across - 0.5) < 0.02)
		if(isnull(proj.lane_roll))
			proj.lane_roll = rand()
		across = proj.lane_roll
	var/lane = clamp(1 + round(across * length(lanes)), 1, length(lanes))
	// Somebody on this tile is as easy to hit as on any other, so whoever is nearest to that line gets it
	var/closest = INFINITY
	. = lanes[lane]
	for(var/mob/living/person in spot)
		if(!is_aboard(person))
			continue
		var/theirs = lanes.Find(get_place(person)[lengthwise ? 2 : 1])
		if(theirs && abs(theirs - lane) < closest)
			closest = abs(theirs - lane)
			. = lanes[theirs]

/**
 * How many steps into a tile a shot gets to something, or 0 if it goes past it. A shot from inside starts at whoever
 * fired it, and all others at the edge of the tile.
 */
/datum/realspace_vehicle/pocket/proc/get_shot_depth(atom/movable/thing, atom/movable/projectile/proj, cardinal_move)
	var/turf/spot = thing.loc
	var/list/place = get_place(thing)
	if(!place)
		return 0
	var/list/start = proj.fired_from_place
	if(start && place[2] != 1 && place[2] == start[2] && (place[1] - REALSPACE_PARTITION_ROW) * (start[1] - REALSPACE_PARTITION_ROW) < 0)
		return 0 // on the other side of the partition
	if(start && spot == proj.starting_turf)
		var/list/path = world_to_local(proj.x_offset, proj.y_offset)
		var/atom/movable/aimed_at = proj.original_target
		if(ismovable(aimed_at) && aimed_at.loc == spot && get_deck(aimed_at))
			var/list/goal = get_place(aimed_at)
			path = list(goal[1] - start[1], goal[2] - start[2])
		var/longest = max(abs(path[1]), abs(path[2]))
		if(!longest)
			return 0
		var/ahead = place[1] - start[1]
		var/aside = place[2] - start[2]
		var/depth = max(abs(ahead), abs(aside))
		if(!depth || abs(ahead - path[1] / longest * depth) > 0.5 || abs(aside - path[2] / longest * depth) > 0.5)
			return 0
		return depth
	if(!cardinal_move) // fired from right next to it
		cardinal_move = get_dir(proj.starting_turf || proj, spot)
		cardinal_move = (cardinal_move & ~(dir|REVERSE_DIR(dir))) || cardinal_move
		if(!cardinal_move)
			return 1
	var/lengthwise = !!(cardinal_move & (dir|REVERSE_DIR(dir)))
	if(place[lengthwise ? 2 : 1] != get_shot_lane(proj, spot, lengthwise))
		return 0
	if(lengthwise && is_solid(REALSPACE_PARTITION_ROW, place[2]) && place[1] == ((cardinal_move & dir) ? REALSPACE_PARTITION_ROW + 1 : REALSPACE_PARTITION_ROW - 1))
		return 0
	if(lengthwise)
		return 1 + ((cardinal_move & dir) ? place[1] % REALSPACE_TILE_ROWS : (REALSPACE_TILE_ROWS - 1 - place[1] % REALSPACE_TILE_ROWS))
	return 1 + ((cardinal_move & get_side_direction(FALSE)) ? place[2] : 2 - place[2])

/// Whether a shot doesn't get to something on its tile, because it goes past or somebody else is in front of it
/datum/realspace_vehicle/pocket/skips_shot(atom/movable/thing, atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(uncrossing || !get_deck(thing))
		return FALSE
	var/depth = get_shot_depth(thing, proj, cardinal_move)
	if(!depth)
		return TRUE
	for(var/atom/movable/other AS in thing.loc)
		if(other == thing || is_piece(other) || !is_aboard(other))
			continue
		var/other_depth = get_shot_depth(other, proj, cardinal_move)
		if(!other_depth || other_depth >= depth)
			continue
		if(!(other.resistance_flags & PROJECTILE_IMMUNE) && !(other in proj.hit_atoms) && other.projectile_hit(proj, cardinal_move, uncrossing))
			return TRUE
	return FALSE

/// Loose things aboard are behind the walls as well
/obj/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	var/datum/realspace_vehicle/pocket/room = length(GLOB.fake_z_rooms) && GLOB.fake_z_rooms[loc]
	if(!room || uncrossing || !room.is_aboard(src))
		return ..()
	var/settled = proj.settled_hits?[src]
	if(!isnull(settled))
		return settled
	if(shielded_by_realspace_wall(src, proj, cardinal_move, uncrossing))
		return FALSE
	. = ..()
	LAZYSET(proj.settled_hits, src, !!.)

/// Shots through the cargo can set it off
/atom/movable/projectile/scan_a_turf(turf/turf_to_scan, cardinal_move)
	var/datum/realspace_vehicle/pocket/room = length(GLOB.fake_z_rooms) && GLOB.fake_z_rooms[turf_to_scan]
	var/old_damage = damage
	. = ..()
	if(room && old_damage && !QDELETED(room))
		room.shoot_cargo(turf_to_scan, src, old_damage, cardinal_move, .)

/datum/realspace_vehicle/pocket/proc/shoot_cargo(turf/spot, atom/movable/projectile/proj, damage, cardinal_move, stopped)
	if(!footprint[spot] || !cardinal_move)
		return
	var/list/volatile = get_volatile_cargo(spot)
	if(!length(volatile))
		return
	var/lengthwise = !!(cardinal_move & (dir|REVERSE_DIR(dir)))
	var/lane = get_shot_lane(proj, spot, lengthwise)
	for(var/atom/movable/thing AS in volatile)
		var/list/extent = get_extent(thing)
		if(extent[lengthwise ? 3 : 1] != lane)
			volatile -= thing
	if(!length(volatile))
		return
	if(!lengthwise && cardinal_move == get_side_direction(!!get_local(spot)[2])) // coming in through the wall
		var/obj/structure/realspace/wall/wall = get_side_wall(spot)
		if(stopped && wall?.density && !(wall in proj.hit_atoms))
			return
	else if(stopped)
		return
	if(prob(clamp(damage * 0.5, 5, 60)))
		INVOKE_ASYNC(src, PROC_REF(set_off_cargo), spot)

/// Things next to the walls which burn or go off
/datum/realspace_vehicle/pocket/proc/get_volatile_cargo(turf/spot)
	. = list()
	for(var/obj/thing AS in get_cargo(spot))
		if(isgun(thing)) // what's loaded in it is safe enough
			continue
		for(var/obj/inside AS in list(thing) + thing.contents)
			if(istype(inside, /obj/structure/reagent_dispensers/fueltank) || istype(inside, /obj/item/explosive))
				. += inside
			else if(istype(inside, /obj/item/ammo_magazine))
				var/obj/item/ammo_magazine/magazine = inside
				if(magazine.current_rounds > 0)
					. += magazine

/datum/realspace_vehicle/pocket/proc/set_off_cargo(turf/spot)
	var/list/volatile = get_volatile_cargo(spot)
	if(!length(volatile) || QDELETED(src))
		return
	var/obj/lit = pick(volatile)
	var/explosive = !istype(lit, /obj/item/ammo_magazine)
	spot.visible_message(span_danger("\The [lit] [explosive ? "blows up" : "cooks off"]!"))
	last_blast = list(get_extent(lit), world.time)
	qdel(lit)
	new /obj/fire/flamer(spot, 15, 15)
	explosion(spot, light_impact_range = explosive ? 1 : 0, weak_impact_range = explosive ? 2 : 1, explosion_cause = spot)

// ---- Explosions ----

/datum/realspace_vehicle/pocket
	/// The rows and columns which get all of the last explosion here, or null if that's everything, and when it was
	var/list/last_blast

/datum/realspace_vehicle/pocket/proc/note_blast(turf/center, level)
	if(last_blast && last_blast[2] == world.time && footprint[center])
		return // it's our own cargo, which knows better where it was
	var/list/extent = null
	if(footprint[center])
		var/list/place = get_deck_place(center, level > FAKE_Z_BESIDE ? level - FAKE_Z_BESIDE + REALSPACE_FIRST_PLACE : 1)
		extent = list(place[1] - 1, place[1] + 1, place[2], place[2])
	else
		var/right = get_local(center)[2]
		if(right < 0 || right > 1)
			extent = list(0, REALSPACE_POCKET_ROWS - 1, right < 0 ? 0 : 2, right < 0 ? 0 : 2)
	last_blast = list(extent, world.time)

/// Whatever is behind the column which an explosion gets to first is one step better off
/datum/realspace_vehicle/pocket/proc/weaken_blast(turf/spot, severity)
	var/list/reached = null
	if(last_blast && world.time - last_blast[2] <= FAKE_Z_BLAST_TIME)
		reached = last_blast[1]
	if(severity <= EXPLODE_LIGHT && prob(60))
		for(var/atom/movable/cargo AS in get_volatile_cargo(spot))
			if(reached && !is_reached(cargo, reached))
				continue
			addtimer(CALLBACK(src, PROC_REF(set_off_cargo), spot), 0.3 SECONDS)
			break
	if(!reached)
		return
	for(var/atom/movable/thing AS in spot)
		if((!is_piece(thing) && !is_aboard(thing)) || !get_deck(thing) || is_reached(thing, reached))
			continue
		SSexplosions.weaken_queued(thing, severity, spot)
		for(var/atom/movable/inside AS in thing.contents)
			SSexplosions.weaken_queued(inside, severity, spot)

/datum/realspace_vehicle/pocket/proc/is_reached(atom/movable/thing, list/reached)
	var/list/extent = get_extent(thing)
	return extent[1] <= reached[2] && extent[2] >= reached[1] && extent[3] <= reached[4] && extent[4] >= reached[3]
