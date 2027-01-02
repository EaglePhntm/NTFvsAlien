/*
 * What spreads out from a place instead of flying in a line: explosions, splash damage and the fragments of shells which
 * burst on the hull. They don't know about the walls of a vehicle, so this is what keeps them out of the cabin.
 *
 * Explosions get weaker on their way through a wall: one step for every 20 armour the panel has against them, and at least one.
 * The penetration of a shell which goes off on the hull counts against that. It only takes one open or wrecked panel on a side
 * facing the explosion for all of it to get in, and nothing stops what goes off inside or comes down from above.
 */

/// Every vehicle there is
GLOBAL_LIST_EMPTY(realspace_vehicles)
/// Turf next to the vehicle which a projectile is hitting from right now, for whatever it sets off
GLOBAL_DATUM(realspace_struck_from, /turf)
/// Vehicle whose unbroken hull is being hit by a projectile right now
GLOBAL_DATUM(realspace_struck, /datum/realspace_vehicle)
/// Penetration of that projectile
GLOBAL_VAR_INIT(realspace_struck_penetration, 0)

/datum/realspace_vehicle
	/// Explosions which are about to reach this = when they happened, the ranges of each severity and their penetration. Ones which went off on the hull count as next to it.
	var/list/turf/blasts = list()

/// Keeps track of where a projectile came from while it's hitting part of the hull
/obj/structure/realspace/proc/get_struck_side(atom/movable/projectile/proj)
	if(!outside || !vehicle || !isturf(loc) || vehicle.footprint[proj.starting_turf])
		return null
	var/turf/beside = loc
	while(vehicle.footprint[beside])
		var/turf/next = get_step_towards(beside, proj.starting_turf)
		if(!next || next == beside)
			return null
		beside = next
	return beside

/obj/structure/realspace/wall/get_struck_side(atom/movable/projectile/proj)
	. = ..()
	var/turf/beside = get_step(src, dir)
	if(. && !vehicle.footprint[beside])
		return beside

/// Whether the hull is between something and a turf outside
/datum/realspace_vehicle/proc/is_behind_armour(atom/movable/thing, turf/source)
	return get_armour_between(thing, source, MELEE) > 0

/// The armour of the weakest panel between something and a turf outside, or 0 if there's a way in
/datum/realspace_vehicle/proc/get_armour_between(atom/movable/thing, turf/source, armour_type)
	. = 0
	var/turf/spot = get_turf(thing)
	if(!source || !footprint[spot] || footprint[source] || source.z != spot.z)
		return 0
	if(is_piece(thing))
		var/obj/structure/realspace/piece = thing
		if(piece.outside)
			return 0
	else if(!is_aboard(thing) || get_deck(thing) == REALSPACE_ROOF_DECK)
		return 0
	var/direction = get_dir(spot, source)
	for(var/side in GLOB.cardinals)
		if(!(direction & side))
			continue
		var/turf/edge = spot
		while(footprint[get_step(edge, side)])
			edge = get_step(edge, side)
		var/armour = 0
		for(var/obj/structure/realspace/wall/wall in edge)
			if(wall.vehicle == src && wall.dir == side && wall.density && shares_fake_z(wall, thing))
				armour = max(armour, wall.get_panel_armour(armour_type))
		if(!armour)
			return 0
		. = . ? min(., armour) : armour

/// Whether splash damage around a place is stopped by a vehicle's hull before it gets to something
/proc/is_behind_realspace_armour(atom/thing, atom/source)
	if(!length(GLOB.realspace_vehicles) || !ismovable(thing) || !isturf(thing.loc))
		return FALSE
	var/obj/structure/realspace/frame/floor = locate() in thing.loc
	var/datum/realspace_vehicle/vehicle = floor?.vehicle
	return vehicle?.is_behind_armour(thing, GLOB.realspace_struck_from || get_turf(source))

/// Attacks which hit everything in front of somebody don't look for walls in between
/obj/structure/realspace/part/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if(vehicle?.is_behind_armour(src, get_turf(xeno_attacker)))
		return FALSE
	return ..()

// ---- Explosions ----

/datum/controller/subsystem/explosions/explode(atom/epicenter, devastation_range, heavy_impact_range, light_impact_range, weak_impact_range, flash_range, flame_range = 0, throw_range, adminlog = TRUE, silent = FALSE, smoke = FALSE, color = LIGHT_COLOR_LAVA, tiny = FALSE, protect_epicenter = FALSE, atom/explosion_cause = null, explosion_direction = 0, explosion_arc = 360, mob/blame_mob = null)
	var/turf/center = get_turf(epicenter)
	if(center && length(GLOB.realspace_vehicles))
		var/reach = max(devastation_range, heavy_impact_range, light_impact_range, weak_impact_range)
		for(var/datum/realspace_vehicle/vehicle AS in GLOB.realspace_vehicles)
			vehicle.note_explosion(center, reach, list(devastation_range, heavy_impact_range, light_impact_range, weak_impact_range))
	return ..()

/datum/realspace_vehicle/proc/note_explosion(turf/center, reach, list/ranges)
	if(!length(footprint))
		return
	var/turf/known = footprint[1]
	if(known.z != center.z || get_dist(known, center) > reach + length + width)
		return
	var/turf/source = (footprint[center] && GLOB.realspace_struck_from) || center
	var/penetration = GLOB.realspace_struck_from ? GLOB.realspace_struck_penetration : 0
	var/list/earlier = blasts[source]
	if(earlier && world.time - earlier[1] <= FAKE_Z_BLAST_TIME) // several in the same place count as the strongest of them
		for(var/i in 1 to length(ranges))
			ranges[i] = max(ranges[i], earlier[2][i])
		penetration = max(penetration, earlier[3])
	blasts[source] = list(world.time, ranges, penetration)

/turf/contents_explosion(severity)
	. = ..()
	if(!length(GLOB.realspace_vehicles))
		return
	var/obj/structure/realspace/frame/floor = locate() in src
	floor?.vehicle?.soften_explosion(src, severity)

/// Takes the edge off an explosion for everything on a tile which is behind the armour
/datum/realspace_vehicle/proc/soften_explosion(turf/spot, severity)
	for(var/turf/source AS in blasts.Copy())
		if(world.time - blasts[source][1] > FAKE_Z_BLAST_TIME)
			blasts -= source
	// It can't be told which one this is, so the one that gets through best of all that are this strong here counts
	var/list/turf/sources = list()
	for(var/turf/source AS in blasts)
		var/reach = blasts[source][2][severity]
		if(reach && reach >= get_dist(source, spot))
			sources += source
	if(!length(sources))
		return
	for(var/atom/movable/thing AS in spot)
		var/steps = REALSPACE_MAX_BLAST_STEPS
		for(var/turf/source AS in sources)
			var/armour = get_armour_between(thing, source, BOMB)
			steps = min(steps, armour ? max(round((armour - blasts[source][3]) / REALSPACE_ARMOUR_PER_BLAST_STEP, 1), 1) : 0)
		for(var/i in 0 to steps - 1)
			SSexplosions.weaken_queued(thing, severity + i, spot)
			for(var/atom/movable/inside AS in thing.contents)
				SSexplosions.weaken_queued(inside, severity + i, spot)

/// This one works out what's shielded by what else is in the cargo hold
/datum/realspace_vehicle/pocket/soften_explosion(turf/spot, severity)
	return

// ---- Fragments ----

/// The fragments of a shell which bursts on the hull start on the vehicle's own tile, which is behind the armour. They fly off over it instead.
/atom/movable/projectile/proc/pass_over_struck_vehicle()
	for(var/turf/spot AS in GLOB.realspace_struck?.footprint)
		hit_atoms |= spot.contents

/atom/movable/projectile/fire_at(atom/target, mob/living/shooter, atom/source, range, speed, angle, recursivity, suppress_light = FALSE, atom/loc_override = source, scan_loc = FALSE)
	if(GLOB.realspace_struck)
		pass_over_struck_vehicle()
	return ..(target, shooter, source, range, speed, angle, recursivity, suppress_light, loc_override, scan_loc)

/atom/movable/projectile/hitscan/fire_at(atom/target, mob/living/shooter, atom/source, range, speed, angle, recursivity, suppress_light, atom/loc_override = source, scan_loc = FALSE)
	if(GLOB.realspace_struck)
		pass_over_struck_vehicle()
	return ..(target, shooter, source, range, speed, angle, recursivity, suppress_light, loc_override, scan_loc)

// ---- Who gets hit ----

/atom/movable/projectile
	/// Tiles of walk-in vehicles this went through = whether it goes for the crew there, or for the machinery
	var/list/goes_for_crew

/**
 * There's a lot of machinery on every tile and it's all checked before the crew, so a shot that got in would nearly always end
 * in that. Half of them go past it if there's somebody to hit.
 */
/obj/structure/realspace/part/proc/is_missed_for_crew(atom/movable/projectile/proj)
	if(!vehicle || proj.original_target == src)
		return FALSE
	var/goes_past = proj.goes_for_crew?[loc]
	if(isnull(goes_past))
		goes_past = prob(REALSPACE_CREW_HIT_CHANCE)
		LAZYSET(proj.goes_for_crew, loc, goes_past)
	if(!goes_past)
		return FALSE
	for(var/mob/living/person in loc)
		if(person.stat != DEAD && HAS_TRAIT(person, TRAIT_REALSPACE_RIDER) && vehicle.same_deck(person, src) && !(person in proj.hit_atoms))
			return TRUE
	return FALSE
