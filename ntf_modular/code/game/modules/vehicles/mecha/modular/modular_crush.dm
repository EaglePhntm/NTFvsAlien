/*
 * Heavy things hitting an exosuit, and exosuits falling onto things.
 *
 * What bowls an exosuit over is how heavy the thing hitting it is, not how much damage it does: a thrown
 * spear hurts but won't rock it, a falling crate might. When a walking exosuit trips it can go down
 * forwards, onto the tile ahead and whatever's there.
 */

/// How heavy this is, in move_resist units. A person is about 1000.
/atom/movable/proc/get_physical_weight()
	return PHYSICAL_WEIGHT_MIN

/obj/get_physical_weight()
	return clamp(max_integrity * PHYSICAL_WEIGHT_PER_INTEGRITY, PHYSICAL_WEIGHT_MIN, PHYSICAL_WEIGHT_MAX)

// Items go by size: their integrity says how hard they are to break, not how big they are.
/obj/item/get_physical_weight()
	switch(w_class)
		if(WEIGHT_CLASS_TINY)
			return 5
		if(WEIGHT_CLASS_SMALL)
			return 20
		if(WEIGHT_CLASS_NORMAL)
			return 50
		if(WEIGHT_CLASS_BULKY)
			return 150
		if(WEIGHT_CLASS_HUGE)
			return 300
	return 800

/obj/item/mech_part/get_physical_weight()
	return max_damage * MECH_TOW_MASS_PER_HEALTH

/obj/vehicle/get_physical_weight()
	return get_tow_mass()

/obj/structure/mecha_wreckage/get_physical_weight()
	var/load = get_tow_load(src)
	return load == INFINITY ? MECH_TOW_WRECK_LOAD : load

/mob/living/get_physical_weight()
	switch(mob_size)
		if(MOB_SIZE_SMALL)
			return 200
		if(MOB_SIZE_HUMAN)
			return 1000
		if(MOB_SIZE_XENO)
			return 2000
	return 4000

// What's inside counts, up to as much again as the crate.
/obj/structure/closet/get_physical_weight()
	. = ..()
	if(opened)
		return
	var/inside = 0
	for(var/atom/movable/thing as anything in contents)
		inside += thing.get_physical_weight()
	return . + min(inside, .)

/// Percent chance, before stability, that `weight` hitting at `speed` topples the exosuit.
/obj/vehicle/sealed/mecha/modular/proc/get_impact_topple_chance(weight, speed = 5)
	var/ratio = weight * clamp(speed / 5, 0.5, 2) / max(get_tow_mass(), 1)
	return clamp((ratio - MECH_IMPACT_MIN_RATIO) * MECH_IMPACT_TOPPLE_CHANCE, 0, MECH_IMPACT_TOPPLE_MAX)

/// Something heavy hits the exosuit from `from_dir`. Returns TRUE if it fell.
/obj/vehicle/sealed/mecha/modular/proc/take_impact(atom/movable/hitter, speed = 5, from_dir)
	return try_topple(get_impact_topple_chance(hitter.get_physical_weight(), speed), "is bowled over by [hitter]", get_side_facing(REVERSE_DIR(from_dir || dir)))

/// Damage from the weight of `thrown` hitting at `speed`, before armour.
/obj/vehicle/sealed/mecha/modular/proc/get_impact_damage(obj/thrown, speed = 5)
	return min(thrown.get_physical_weight() * clamp(speed / 5, 0.5, 2) / MECH_IMPACT_WEIGHT_PER_DAMAGE, MECH_IMPACT_DAMAGE_MAX)

/obj/vehicle/sealed/mecha/modular/hitby(atom/movable/AM, speed = 5)
	var/from_dir = get_dir(src, AM.throw_source || AM)
	var/obj/thrown = AM
	var/blow = 0
	var/old_throwforce
	if(istype(thrown))
		blow = get_impact_damage(thrown, speed)
		if(blow > thrown.throwforce || HAS_TRAIT(thrown, TRAIT_HURLED))
			blow = max(blow, thrown.throwforce)
			// Done below instead, so it isn't hit twice.
			old_throwforce = thrown.throwforce
			thrown.throwforce = 0
	. = ..()
	if(!isnull(old_throwforce))
		thrown.throwforce = old_throwforce
		if(. && !QDELETED(src))
			take_damage(blow, BRUTE, MELEE, TRUE, from_dir, MECH_IMPACT_PENETRATION)
	if(QDELETED(src) || QDELETED(AM))
		return
	take_impact(AM, speed, from_dir)

/// TRUE if the exosuit is in the middle of walking.
/obj/vehicle/sealed/mecha/modular/proc/is_in_stride()
	return momentum > 0 && world.time - last_step_time <= move_delay * 2 + 2

/// The tile the exosuit lands on if it goes down forwards, or null if there's no room.
/obj/vehicle/sealed/mecha/modular/proc/get_forward_fall_turf(fall_dir = dir)
	if(!isturf(loc) || anchored)
		return null
	var/turf/ahead = get_step(src, fall_dir)
	if(!ahead || ahead.density || is_fall_blocked(loc, fall_dir))
		return null
	for(var/atom/movable/thing as anything in ahead)
		// Lands against anything as big as itself, or that can't be broken.
		if(thing.density && (isvehicle(thing) || istype(thing, /obj/hitbox) || (thing.resistance_flags & INDESTRUCTIBLE)))
			return null
	return ahead

/// TRUE if something solid on `where` stops the exosuit falling through it `fall_dir`. Things on the edge of
/// the tile count only if that edge is in the way, and low cover (tables, barricades) is just fallen over.
/obj/vehicle/sealed/mecha/modular/proc/is_fall_blocked(turf/where, fall_dir)
	var/edge = where == loc ? fall_dir : REVERSE_DIR(fall_dir)
	for(var/obj/thing in where)
		if(thing == src || !thing.density || is_low_cover(thing))
			continue
		if((thing.atom_flags & ON_BORDER) ? (thing.dir & edge) : where != loc)
			return TRUE
	return FALSE

/// Comes down on `target`, flattening what's there, and ends up on that tile. Water, mines and anything
/// else there go off as if it had walked in. Stays where it is if something solid there stands up to it.
/obj/vehicle/sealed/mecha/modular/proc/crash_onto(turf/target)
	crush_turf(target)
	if(QDELETED(src) || target.density || is_fall_blocked(target, get_dir(src, target)))
		return FALSE
	forceMove(target)
	return TRUE

/// Crushes everyone and everything on `target` under the exosuit's weight.
/obj/vehicle/sealed/mecha/modular/proc/crush_turf(turf/target, damage_multiplier = 1)
	var/force = clamp(get_tow_mass() / MECH_FALL_CRUSH_MASS, 0.5, 1.75) * damage_multiplier
	for(var/atom/movable/thing as anything in target.contents.Copy())
		if(thing == src || QDELETED(thing))
			continue
		if(isliving(thing))
			crush_mob(thing, MECH_FALL_CRUSH_DAMAGE * force)
			continue
		// Loose items are left alone: only what's standing there is in the way.
		if(!isobj(thing) || !thing.density)
			continue
		var/obj/struck = thing
		if(istype(struck, /obj/hitbox) || (struck.resistance_flags & INDESTRUCTIBLE))
			continue
		struck.take_damage(MECH_FALL_CRUSH_OBJECT_DAMAGE * force, BRUTE, MELEE)

/// The exosuit lands on `victim`.
/obj/vehicle/sealed/mecha/modular/proc/crush_mob(mob/living/victim, damage)
	if((victim.status_flags & (INCORPOREAL|GODMODE)) || (victim in occupants))
		return
	victim.visible_message(span_danger("[src] comes down on top of [victim]!"), span_userdanger("[src] comes down on top of you!"))
	playsound(victim, 'sound/effects/bone_break1.ogg', 60, TRUE)
	var/list/drivers = return_drivers()
	log_combat(length(drivers) ? drivers[1] : src, victim, "fell onto", src)
	victim.take_overall_damage(damage, BRUTE, MELEE, FALSE, FALSE, TRUE, 0, 3)
	if(QDELETED(victim) || victim.stat == DEAD)
		return
	victim.emote("scream")
	if(victim.mob_size < MOB_SIZE_BIG)
		victim.Paralyze(2 SECONDS)
		victim.Knockdown(4 SECONDS)

/// Throws `thing` at `target`, doing at least `min_damage` to whoever it hits.
/proc/hurl(atom/movable/thing, atom/target, range, speed = 5, min_damage = 0)
	if(!thing || !isturf(thing.loc) || !target)
		return FALSE
	var/obj/thrown = thing
	if(istype(thrown) && thrown.throwforce < min_damage && !HAS_TRAIT(thrown, TRAIT_HURLED))
		ADD_TRAIT(thrown, TRAIT_HURLED, HURL_TRAIT)
		addtimer(CALLBACK(thrown, TYPE_PROC_REF(/obj, stop_hurling), thrown.throwforce), 3 SECONDS)
		thrown.throwforce = min_damage
	thing.throw_at(target, range, speed, null, TRUE)
	return TRUE

/// Puts back the throwing damage from before hurl().
/obj/proc/stop_hurling(old_throwforce)
	REMOVE_TRAIT(src, TRAIT_HURLED, HURL_TRAIT)
	throwforce = old_throwforce
