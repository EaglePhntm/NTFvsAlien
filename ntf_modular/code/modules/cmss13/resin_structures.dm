/**
 * Things CM-SS13's xenos secrete that we didn't have: fast resin, spikes, pillars, reflective and shifting walls, acid grenades.
 * Ported from CM-SS13, code/modules/cm_aliens/XenoStructures.dm and code/game/turfs/walls/wall_types.dm (AGPL v3).
 */
/obj/alien/resin/sticky/fast
	name = "fast resin"
	desc = "A layer of disgusting sleek slime."
	icon = 'ntf_modular/icons/cmss13/hive_things.dmi'
	icon_state = "fast"
	max_integrity = 30
	slow_amt = 0
	/// Part of their movement delay that xenos lose on it
	var/delay_reduction = 0.2

/obj/alien/resin/sticky/fast/on_loc_entered(datum/source, atom/movable/crosser)
	if(!isxeno(crosser) || !issamexenohive(crosser))
		return
	var/mob/living/carbon/xenomorph/crossing_xeno = crosser
	crossing_xeno.next_move_slowdown -= max(crossing_xeno.cached_multiplicative_slowdown, 0) * delay_reduction

/obj/alien/resin/spike
	name = "resin spike"
	desc = "A small cluster of bone spikes. Ouch."
	icon = 'ntf_modular/icons/cmss13/pillars.dmi'
	icon_state = "resin_spike"
	density = FALSE
	opacity = FALSE
	max_integrity = 45
	layer = ABOVE_WEEDS_LAYER
	plane = FLOOR_PLANE
	var/damage = 8
	penetration = 50

/obj/alien/resin/spike/Initialize(mapload, _hivenumber)
	. = ..()
	setDir(pick(GLOB.alldirs))
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, connections)

/obj/alien/resin/spike/proc/on_entered(datum/source, atom/movable/crosser)
	SIGNAL_HANDLER
	if(!iscarbon(crosser) || issamexenohive(crosser) || is_carried_by_sister(crosser) || crosser.throwing || (crosser.pass_flags & HOVERING))
		return
	var/mob/living/carbon/victim = crosser
	if(victim.stat == DEAD || victim.buckled)
		return
	INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob/living, apply_damage), damage, BRUTE, pick(BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT), MELEE, FALSE, FALSE, TRUE, penetration)

/// Sprays a line of acid at the closest enemy, and puts out burning sisters
/obj/structure/xeno/acid_pillar
	name = "acid pillar"
	desc = "A resin pillar that is oozing with acid."
	icon = 'ntf_modular/icons/cmss13/pillars.dmi'
	icon_state = "acid_pillar_idle"
	max_integrity = 300
	density = FALSE
	var/range = 5
	var/firing_cooldown = 2 SECONDS
	var/acid_damage = 10
	COOLDOWN_DECLARE(firing)

/obj/structure/xeno/acid_pillar/Initialize(mapload, _hivenumber)
	. = ..()
	START_PROCESSING(SSprocessing, src)

/obj/structure/xeno/acid_pillar/Destroy()
	STOP_PROCESSING(SSprocessing, src)
	return ..()

/obj/structure/xeno/acid_pillar/process()
	if(!COOLDOWN_FINISHED(src, firing))
		return
	var/mob/living/carbon/target
	var/closest = range + 1
	for(var/mob/living/carbon/possible_target in view(range, src))
		var/distance = get_dist(src, possible_target)
		if(distance >= closest || !can_target(possible_target))
			continue
		closest = distance
		target = possible_target
	if(!target)
		return
	COOLDOWN_START(src, firing, firing_cooldown)
	flick("acid_pillar_attack", src)
	playsound(src, 'sound/effects/splat.ogg', 50, TRUE)
	acid_travel(get_turf(target), get_turf(src), 0)

/obj/structure/xeno/acid_pillar/proc/can_target(mob/living/carbon/possible_target)
	if(possible_target.stat == DEAD)
		return FALSE
	if(issamexenohive(possible_target))
		if(!isxeno(possible_target))
			return FALSE
		var/mob/living/carbon/xenomorph/sister = possible_target
		return sister.is_on_fire()
	if(isxeno(possible_target)) // The acid only burns humans.
		return FALSE
	if(possible_target.lying_angle || possible_target.incapacitated() || HAS_TRAIT(possible_target, TRAIT_TURRET_HIDDEN))
		return FALSE
	return !istype(possible_target.buckled, /obj/structure/bed/nest)

/// Moves the acid one step closer to its target
/obj/structure/xeno/acid_pillar/proc/acid_travel(turf/target_turf, turf/current_turf, distance_travelled)
	if(distance_travelled >= range || current_turf == target_turf && distance_travelled)
		return
	var/turf/next_turf = get_step_towards(current_turf, target_turf)
	if(!next_turf || next_turf.density)
		return
	for(var/obj/obstacle in next_turf)
		if(obstacle.density && !(obstacle.allow_pass_flags & (PASS_LOW_STRUCTURE|PASS_AIR)) && !(obstacle.atom_flags & ON_BORDER))
			return
	xenomorph_spray(next_turf, 3 SECONDS, acid_damage)
	for(var/mob/living/carbon/xenomorph/sister in next_turf)
		if(issamexenohive(sister))
			sister.extinguish_mob()
	addtimer(CALLBACK(src, PROC_REF(acid_travel), target_turf, next_turf, distance_travelled + 1), 1)

/obj/structure/xeno/acid_pillar/strong
	icon = 'ntf_modular/icons/cmss13/pillars64x64.dmi'
	icon_state = "resin_pillar_strong"
	pixel_x = -16
	pixel_y = -16
	firing_cooldown = 6 SECONDS
	acid_damage = 25

/// Keeps a thin shield on sisters around it
/obj/structure/xeno/shield_pillar
	name = "shield pillar"
	desc = "A resin pillar that seems to harden the carapace of xenomorphs around it."
	icon = 'ntf_modular/icons/cmss13/pillars64x64.dmi'
	icon_state = "pillar_shield"
	pixel_x = -16
	pixel_y = -16
	max_integrity = 300
	density = FALSE
	var/shield_to_give = 50
	var/range = 2

/obj/structure/xeno/shield_pillar/Initialize(mapload, _hivenumber)
	. = ..()
	START_PROCESSING(SSslowprocess, src)

/obj/structure/xeno/shield_pillar/Destroy()
	STOP_PROCESSING(SSslowprocess, src)
	return ..()

/obj/structure/xeno/shield_pillar/process()
	for(var/mob/living/carbon/xenomorph/sister in range(range, src))
		if(sister.stat == DEAD || !issamexenohive(sister) || sister.overheal >= shield_to_give)
			continue
		sister.adjustOverheal(shield_to_give - sister.overheal)

/// A massive pillar that stops everything, then turns brittle and falls apart
/obj/structure/xeno/resin_pillar
	name = "resin pillar"
	desc = "This massive structure arose out of some weeds coating the ground, somehow... It seems to be doing nothing but blocking the way."
	icon = 'ntf_modular/icons/cmss13/joined_thickresin.dmi'
	icon_state = "thickresin-255"
	bound_width = 96
	bound_height = 96
	bound_x = -32
	bound_y = -32
	density = TRUE
	opacity = TRUE
	layer = ABOVE_MOB_LAYER
	max_integrity = 2200
	resistance_flags = UNACIDABLE|INDESTRUCTIBLE
	xeno_structure_flags = IGNORE_WEED_REMOVAL
	var/brittle = FALSE

/obj/structure/xeno/resin_pillar/Initialize(mapload, _hivenumber, time_to_brittle = 45 SECONDS)
	. = ..()
	update_appearance(UPDATE_ICON)
	playsound(src, 'sound/effects/stonedoor_openclose.ogg', 25, FALSE)
	if(mapload)
		name = "calcified resin pillar"
		desc = "This massive structure seems to be inert."
		return
	addtimer(CALLBACK(src, PROC_REF(turn_brittle)), time_to_brittle)

// Drawn as a block of joined walls, like CM does: thick resin, then membrane once it's brittle
/obj/structure/xeno/resin_pillar/update_icon_state()
	. = ..()
	icon = brittle ? 'ntf_modular/icons/cmss13/joined_membrane.dmi' : 'ntf_modular/icons/cmss13/joined_thickresin.dmi'
	icon_state = "[brittle ? "membrane" : "thickresin"]-255"

/obj/structure/xeno/resin_pillar/update_overlays()
	. = ..()
	// x, y and which neighbours each of the outer tiles joins up with
	for(var/list/tile in list(list(-1, 1, 38), list(0, 1, 110), list(1, 1, 74), list(-1, 0, 55), list(1, 0, 203), list(-1, -1, 21), list(0, -1, 157), list(1, -1, 137)))
		var/mutable_appearance/part = mutable_appearance(icon, "[brittle ? "membrane" : "thickresin"]-[tile[3]]")
		part.pixel_w = tile[1] * 32
		part.pixel_z = tile[2] * 32
		. += part

/obj/structure/xeno/resin_pillar/proc/turn_brittle(time_to_collapse = 45 SECONDS)
	brittle = TRUE
	update_appearance(UPDATE_ICON)
	resistance_flags = UNACIDABLE|XENO_DAMAGEABLE
	visible_message(span_danger("You hear cracking sounds from [src] as splinters start falling off from the structure! It seems brittle now."))
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25, TRUE)
	addtimer(CALLBACK(src, PROC_REF(collapse)), time_to_collapse)

/obj/structure/xeno/resin_pillar/proc/collapse()
	visible_message(span_danger("[src]'s failing structure suddenly collapses!"))
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25, TRUE)
	qdel(src)

/// Throws most shots back at whoever fired them
/turf/closed/wall/resin/reflective
	name = "resin reflective wall"
	desc = "Weird hardened slime solidified into a fine, smooth wall."
	icon = 'ntf_modular/icons/cmss13/joined_bone_resin.dmi'
	icon_state = "bone_resin-0"
	base_icon_state = "bone_resin"
	walltype = "bone_resin"
	max_integrity = 100
	/// Chance of sending a shot back
	var/chance_to_reflect = 75

/turf/closed/wall/resin/reflective/thicken()
	return FALSE

/turf/closed/wall/resin/reflective/bullet_act(atom/movable/projectile/proj)
	// Someone hanging on the wall takes the shot instead, and a shot only bounces once.
	if((locate(/mob/living/carbon) in src) || proj.reflected_by_resin || !prob(chance_to_reflect) || !(proj.ammo.ammo_behavior_flags & (AMMO_BALLISTIC|AMMO_ENERGY)) || !proj.firer)
		return ..()
	var/atom/movable/projectile/bounced = new /atom/movable/projectile(get_step_towards(src, proj.firer))
	bounced.generate_bullet(proj.ammo)
	bounced.damage = proj.damage * 0.5
	bounced.reflected_by_resin = TRUE
	bounced.fire_at(proj.firer, null, src, max(proj.proj_max_range - proj.distance_travelled, 5), proj.projectile_speed)
	visible_message(span_warning("[proj] ricochets off [src]!"))
	return TRUE

/turf/closed/wall/resin/reflective/ex_act(severity)
	switch(severity) // It shrugs off most of a blast.
		if(EXPLODE_DEVASTATE)
			take_damage(180, BRUTE, BOMB)
		if(EXPLODE_HEAVY)
			take_damage(75, BRUTE, BOMB)
		if(EXPLODE_LIGHT)
			take_damage(25, BRUTE, BOMB)

/turf/closed/wall/resin/reflective/weak
	name = "weak resin reflective wall"
	max_integrity = 80

/atom/movable/projectile
	/// Whether a reflective resin wall already sent this back
	var/reflected_by_resin = FALSE

/obj/item/explosive/grenade/sticky/xeno/acid/alien
	name = "acid grenade"
	desc = "Sprays acid outwards when detonated."
	icon = 'ntf_modular/icons/cmss13/grenade.dmi'
	icon_state = "neuro_nade_greyscale"
	greyscale_config = null
	greyscale_colors = null
	color = "#00ff00"
	self_sticky = FALSE
	throw_range = 4
	/// How far the acid reaches
	var/range = 3

/obj/item/explosive/grenade/sticky/xeno/acid/alien/update_overlays()
	..() // The usual overlays are drawn for the other sprite.
	. = list()
	if(active)
		var/mutable_appearance/glow = mutable_appearance(icon, "+neuro_nade_active")
		glow.appearance_flags |= RESET_COLOR|KEEP_APART
		. += glow

/obj/item/explosive/grenade/sticky/xeno/acid/alien/prime()
	for(var/turf/acid_tile AS in filled_turfs(get_turf(src), range, "circle", TRUE))
		xenomorph_spray(acid_tile, acid_duration, acid_damage * (1 - 0.2 * get_dist(src, acid_tile)), null, TRUE)
	playsound(loc, SFX_ACID_BOUNCE, 35)
	qdel(src)

/obj/item/explosive/grenade/sticky/xeno/acid/alien/attack_self(mob/user)
	if(!isxeno(user))
		to_chat(user, span_warning("You don't know how to activate this!"))
		return
	return ..()
