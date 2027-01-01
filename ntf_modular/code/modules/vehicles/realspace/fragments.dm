/*
 * High explosive shells fired by walk-in vehicles throw a few fragments on top of their usual blast. These are ammo types of
 * their own, so that the same shells in other vehicles work the way they always have.
 */

/// Ammo which is swapped for a version with fragments when it's fired
GLOBAL_LIST_INIT(realspace_fragment_ammo, list(
	/datum/ammo/rocket/tank_autocannon_he = /datum/ammo/rocket/tank_autocannon_he/fragmenting,
	/datum/ammo/rocket/ltb = /datum/ammo/rocket/ltb/fragmenting,
	/datum/ammo/rocket/ltb/heavy = /datum/ammo/rocket/ltb/heavy/fragmenting,
))

/datum/ammo/bullet/realspace_fragment
	name = "shell fragment"
	icon_state = "shrapnel"
	ammo_behavior_flags = AMMO_BALLISTIC
	accuracy_variation = 5
	damage = 12
	penetration = 5
	sundering = 0.5
	damage_falloff = 1
	max_range = 4
	shell_speed = 3
	shrapnel_chance = 0
	sound_bounce = null // there are too many of them for that

/datum/ammo
	/// How many fragments it throws when a walk-in vehicle fires it
	var/realspace_fragments = 0

/// Throws fragments out to all sides, evenly spread but never the same way twice. They pass over the vehicle that fired the shell and its crew, like the shell itself.
/datum/ammo/proc/throw_realspace_fragments(turf/spot, atom/movable/projectile/proj)
	if(!isturf(spot))
		return
	var/obj/structure/realspace/part/turret/gun = proj.shot_from
	var/list/spared = spot.contents.Copy() // they've been hit by the shell
	if(istype(gun))
		for(var/turf/tile AS in gun.vehicle?.footprint)
			spared += tile.contents
	var/angle = rand(0, 359)
	for(var/i in 1 to realspace_fragments)
		var/atom/movable/projectile/fragment = new(spot)
		fragment.generate_bullet(/datum/ammo/bullet/realspace_fragment)
		fragment.hit_atoms += spared
		fragment.fire_at(null, proj.firer, spot, null, null, (angle + i * 360 / realspace_fragments) % 360, TRUE, scan_loc = TRUE)

/datum/ammo/rocket/tank_autocannon_he/fragmenting
	realspace_fragments = 4

/datum/ammo/rocket/tank_autocannon_he/fragmenting/drop_nade(turf/target_turf, atom/movable/projectile/proj)
	. = ..()
	throw_realspace_fragments(target_turf, proj)

/datum/ammo/rocket/ltb/fragmenting
	realspace_fragments = 8

/datum/ammo/rocket/ltb/fragmenting/drop_nade(turf/target_turf, atom/movable/projectile/proj)
	. = ..()
	throw_realspace_fragments(target_turf, proj)

/datum/ammo/rocket/ltb/heavy/fragmenting
	realspace_fragments = 8

/datum/ammo/rocket/ltb/heavy/fragmenting/drop_nade(turf/target_turf, atom/movable/projectile/proj)
	. = ..()
	throw_realspace_fragments(target_turf, proj)
