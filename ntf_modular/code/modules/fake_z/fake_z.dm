/*
 * Fake z levels.
 *
 * Lets things be higher up than others on the same turf, on maps which have no real z level to put them on. Give
 * something a height with set_fake_z(), and take it back down with set_fake_z(FAKE_Z_GROUND). Everything which cares
 * whether two things are on the same level asks shares_fake_z(). What's in or carried by something is as high as that is.
 *
 * Levels keep apart: reaching, hitting and grabbing, walking and thrown things, fire, smoke, mines and other things on
 * the floor, and the abilities which hit everybody around them. Explosions are one step weaker on levels other than their own.
 *
 * Turfs only have the one level, so nothing here holds anybody up or stops them at the edge. Whatever puts somebody up
 * there has to do that, and can use fake_z_fall() for when they go over it.
 */

/// The level nearly everything is on
#define FAKE_Z_GROUND 0
/// For things which are part of every level, such as a ladder between them
#define FAKE_Z_ANY -1
/// Levels from here on aren't above the ground but next to it, in rooms which take up more space than they should
#define FAKE_Z_BESIDE 100
/// Layer of things which are drawn higher up
#define FAKE_Z_LAYER (ABOVE_ALL_MOB_LAYER + 0.06)
/// How long it's remembered that an explosion was on a level other than the ground
#define FAKE_Z_BLAST_TIME (2 SECONDS)

/// How many things are above the ground. Nothing has to be checked as long as that's none of them.
GLOBAL_VAR_INIT(fake_z_active, 0)
/// Turf = the level of an explosion which is about to reach it, if that isn't the ground
GLOBAL_LIST_EMPTY(fake_z_blasts)
/// Level of whatever is being hit by a projectile right now, for explosions caused by that
GLOBAL_VAR_INIT(fake_z_impact, FAKE_Z_GROUND)
/// Turf = the vehicle on it, for those which have levels next to each other
GLOBAL_LIST_EMPTY_TYPED(fake_z_rooms, /datum/realspace_vehicle/pocket)

/atom/movable
	/// Which level this is on. Only change it with set_fake_z().
	var/fake_z = FAKE_Z_GROUND
	/// How many pixels higher up it's drawn because of that
	var/fake_z_height = 0

/// Puts something on a level, and draws it that many pixels up
/atom/movable/proc/set_fake_z(level, height = 0)
	GLOB.fake_z_active += (level > FAKE_Z_GROUND) - (fake_z > FAKE_Z_GROUND)
	fake_z = level
	if(height == fake_z_height)
		return
	pixel_z += height - fake_z_height
	fake_z_height = height
	layer = height ? FAKE_Z_LAYER : get_fake_z_ground_layer()

/atom/movable/proc/get_fake_z_ground_layer()
	return initial(layer)

/mob/living/get_fake_z_ground_layer()
	return lying_angle ? LYING_MOB_LAYER : ..()

/atom/movable/Destroy()
	if(fake_z != FAKE_Z_GROUND)
		set_fake_z(FAKE_Z_GROUND)
	return ..()

/// Which level something is on, going by whatever it's in
/proc/get_fake_z(atom/thing)
	if(!ismovable(thing))
		return FAKE_Z_ANY
	while(ismovable(thing.loc))
		thing = thing.loc
	var/atom/movable/outermost = thing
	return outermost.fake_z

/// Whether two things are on the same level, and so can get at each other
/proc/shares_fake_z(atom/one, atom/other)
	if(!GLOB.fake_z_active)
		return TRUE
	var/first = get_fake_z(one)
	var/second = get_fake_z(other)
	return first == second || first == FAKE_Z_ANY || second == FAKE_Z_ANY

/**
 * Whether two things can touch. That's the same as being on the same level, unless there are levels next to each other:
 * then those count which are within reach there, however close together the turfs are. The hull of a walk-in vehicle keeps
 * things apart as well.
 */
/proc/can_touch_fake_z(atom/one, atom/other, reach = 1)
	if(is_behind_realspace_armour(one, other) || is_behind_realspace_armour(other, one))
		return FALSE
	if(!length(GLOB.fake_z_rooms))
		return shares_fake_z(one, other)
	var/datum/realspace_vehicle/pocket/room = GLOB.fake_z_rooms[get_turf(one)] || GLOB.fake_z_rooms[get_turf(other)]
	return room ? room.get_gap(one, other) <= reach : shares_fake_z(one, other)

/// They went over an edge. They have to be on the ground already, this is what it looks and feels like.
/mob/living/proc/fake_z_fall(height, damage, fell_from)
	pixel_z += height
	animate(src, pixel_z = pixel_z - height, time = 0.4 SECONDS, easing = QUAD_EASING|EASE_IN)
	addtimer(CALLBACK(src, PROC_REF(fake_z_impact), damage, fell_from), 0.4 SECONDS)

/mob/living/proc/fake_z_impact(damage, fell_from)
	visible_message(span_danger("[src] falls off \the [fell_from] and hits the ground!"), span_userdanger("You fall off \the [fell_from] and hit the ground!"))
	playsound(src, 'sound/effects/metalhit.ogg', 40, TRUE)
	apply_damage(damage, BRUTE, pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), MELEE, updating_health = TRUE)
	Knockdown(3 SECONDS)

// ---- Reaching and moving ----

/// Nearly everything done by hand asks this: hitting, grabbing, picking up, reaching with a spear, and what mobs do on their own
/turf/Adjacent(atom/neighbor, atom/target, atom/movable/mover)
	if(GLOB.fake_z_active && mover && !istype(mover, /atom/movable/projectile))
		if(!can_touch_fake_z(neighbor, mover))
			return FALSE
		// What's in between counts for the one reaching for it, if it's on every level itself
		if(get_fake_z(mover) == FAKE_Z_ANY && ismovable(neighbor))
			mover = neighbor
	return ..(neighbor, target, mover)

/// If something can't be reached this goes on to try the turf it's on, which is on every level
/atom/movable/CanReach(atom/ultimate_target, obj/item/tool, view_only = FALSE)
	if(!can_touch_fake_z(src, ultimate_target))
		return FALSE
	return ..()

/// Things in rooms with levels next to each other only get in the way of whoever is going to be on the same one
/atom/movable/CanAllowThrough(atom/movable/mover, turf/target)
	var/datum/realspace_vehicle/pocket/room = length(GLOB.fake_z_rooms) && GLOB.fake_z_rooms[loc]
	if(room && !istype(mover, /atom/movable/projectile))
		if(room.passes_by(src, mover))
			return TRUE
		if(room.is_cramped_by(src, mover))
			return FALSE
	return ..()

/mob/living/CanAllowThrough(atom/movable/mover, turf/target)
	if(GLOB.fake_z_active && !GLOB.fake_z_rooms[loc] && !istype(mover, /atom/movable/projectile) && !shares_fake_z(src, mover))
		return TRUE
	return ..()

// ---- Things on the floor ----

// Whoever comes onto a turf is noticed by everything on it, so all of these have to look whether they're really stepped on

/obj/item/shard/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/item/stack/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/item/toy/snappop/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/item/explosive/mine/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/effect/mine_tripwire/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/structure/razorwire/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/structure/xeno/acidwell/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/structure/xeno/acid_mine/oncrossed(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/item/clothing/mask/facehugger/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/obj/effect/xenomorph/firenado/on_cross(datum/source, atom/movable/stepper, oldloc, oldlocs)
	if(shares_fake_z(src, stepper))
		return ..()

/datum/component/slippery/Slip(datum/source, atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	if(shares_fake_z(parent, arrived))
		return ..()

/// Somebody got onto this from another level of the same turf, which doesn't count as coming onto the turf
/obj/proc/fake_z_stepped_on(atom/movable/stepper)
	var/datum/component/slippery/slippery = GetComponent(/datum/component/slippery)
	slippery?.Slip(loc, stepper, loc)

/obj/item/shard/fake_z_stepped_on(atom/movable/stepper)
	on_cross(loc, stepper, loc)

/obj/item/toy/snappop/fake_z_stepped_on(atom/movable/stepper)
	on_cross(loc, stepper, loc)

/obj/item/explosive/mine/fake_z_stepped_on(atom/movable/stepper)
	on_cross(loc, stepper, loc)

/obj/item/clothing/mask/facehugger/fake_z_stepped_on(atom/movable/stepper)
	on_cross(loc, stepper, loc)

// ---- Explosions ----

/// Explosions only remember which turfs they reach, so this notes down their level for those
/datum/controller/subsystem/explosions/explode(atom/epicenter, devastation_range, heavy_impact_range, light_impact_range, weak_impact_range, flash_range, flame_range = 0, throw_range, adminlog = TRUE, silent = FALSE, smoke = FALSE, color = LIGHT_COLOR_LAVA, tiny = FALSE, protect_epicenter = FALSE, atom/explosion_cause = null, explosion_direction = 0, explosion_arc = 360, mob/blame_mob = null)
	if(GLOB.fake_z_active)
		var/turf/center = get_turf(epicenter)
		var/level = max(GLOB.fake_z_impact, get_fake_z(epicenter), get_fake_z_of_grenade(center))
		var/reach = max(devastation_range, heavy_impact_range, light_impact_range, weak_impact_range)
		if(center && length(GLOB.fake_z_rooms))
			var/list/noted = list()
			for(var/turf/spot AS in GLOB.fake_z_rooms)
				var/datum/realspace_vehicle/pocket/room = GLOB.fake_z_rooms[spot]
				if(noted[room] || spot.z != center.z || get_dist(spot, center) > reach)
					continue
				noted[room] = TRUE
				room.note_blast(center, level)
		if(level >= FAKE_Z_BESIDE)
			level = FAKE_Z_GROUND
		if(center && level > FAKE_Z_GROUND)
			var/list/reached = RANGE_TURFS(reach, center)
			for(var/turf/spot AS in reached)
				GLOB.fake_z_blasts[spot] = level
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(forget_fake_z_blast), reached), FAKE_Z_BLAST_TIME)
	return ..()

/proc/forget_fake_z_blast(list/reached)
	GLOB.fake_z_blasts -= reached

/// Grenades only say which turf they went off on
/proc/get_fake_z_of_grenade(turf/spot)
	. = FAKE_Z_GROUND
	for(var/obj/item/explosive/grenade/grenade in spot)
		if(grenade.active)
			. = max(., grenade.fake_z)

/turf/contents_explosion(severity)
	. = ..()
	if(!GLOB.fake_z_active)
		return
	var/datum/realspace_vehicle/pocket/room = GLOB.fake_z_rooms[src]
	if(room)
		room.weaken_blast(src, severity)
		return
	var/level = GLOB.fake_z_blasts[src] || FAKE_Z_GROUND
	for(var/atom/movable/thing AS in contents)
		if(thing.fake_z == level || thing.fake_z == FAKE_Z_ANY)
			continue
		SSexplosions.weaken_queued(thing, severity, src)
		for(var/atom/movable/inside AS in thing.contents)
			SSexplosions.weaken_queued(inside, severity, src)

/// Makes an explosion which is about to hit something one step weaker, or takes it away if it's the weakest already
/datum/controller/subsystem/explosions/proc/weaken_queued(atom/movable/thing, severity, turf/source)
	var/list/queues = list(highMovAtom, medMovAtom, lowMovAtom, weakMovAtom) // in the order of the severities
	if(severity < EXPLODE_DEVASTATE || severity > EXPLODE_WEAK)
		return
	var/list/queue = queues[severity]
	var/list/sources = queue[thing]
	if(!(source in sources))
		return
	sources -= source
	if(!length(sources))
		queue -= thing
	if(severity != EXPLODE_WEAK)
		var/list/weaker = queues[severity + 1]
		weaker[thing] += list(source)

// ---- Smoke ----

/// Smoke comes out as high up as whatever makes it
/obj/effect/particle_effect/smoke/proc/inherit_fake_z(atom/movable/holder)
	if(!GLOB.fake_z_active || GLOB.fake_z_rooms[loc])
		return
	var/atom/movable/maker = QDELETED(holder) ? null : holder
	while(ismovable(maker?.loc))
		maker = maker.loc
	if(!maker)
		for(var/obj/item/explosive/grenade/grenade in loc)
			if(grenade.active && grenade.fake_z > FAKE_Z_GROUND)
				maker = grenade
	if(maker?.fake_z > FAKE_Z_GROUND && maker.fake_z < FAKE_Z_BESIDE)
		set_fake_z(maker.fake_z, maker.fake_z_height)

/// It stays on its level as it spreads, except that it fills all of a room
/obj/effect/particle_effect/smoke/proc/spread_fake_z(obj/effect/particle_effect/smoke/parent)
	if(GLOB.fake_z_rooms[loc])
		set_fake_z(FAKE_Z_ANY)
	else
		set_fake_z(max(parent.fake_z, FAKE_Z_GROUND), parent.fake_z_height)
