// The carrier handles flight and accuracy. Only the jet gets a ballistic hit.
/datum/ammo/rocket/proc/detonate_heat(atom/contact, atom/movable/projectile/rocket)
	var/turf/impact = get_turf(contact)
	if(!impact || QDELETED(rocket))
		return AMMO_HIT_HANDLED

	explosion(impact, weak_impact_range = 3, flash_range = 2, throw_range = 0, explosion_cause = rocket, blame_mob = rocket.firer)

	var/atom/movable/projectile/hitscan/heat_jet/jet = new(impact)
	jet.generate_bullet(heat_jet_type)
	jet.def_zone = rocket.def_zone
	jet.carrier = rocket
	jet.contact = contact
	var/angle = isnum(rocket.dir_angle) ? rocket.dir_angle : dir2angle(rocket.dir)
	jet.fire_at(null, rocket.firer, rocket.shot_from || rocket, angle = angle, recursivity = TRUE, loc_override = impact, scan_loc = TRUE)
	// At the point of detonation the casing still strikes the frame hard.
	// The queued weak blast adds the remaining 10 wear to each fitted plate.
	for(var/mob/living/carbon/human/wearer in impact)
		if(!(wearer.status_flags & GODMODE))
			var/datum/power_frame/frame = wearer.get_power_frame()
			frame?.apply_blast_wear(50)
	return AMMO_HIT_HANDLED

/datum/ammo/rocket/recoilless/heat/exosuit
	name = "40mm HEAT grenade"
	icon_state = "grenade_projectile"
	ammo_behavior_flags = AMMO_TARGET_TURF|AMMO_BETTER_COVER_RNG
	heat_jet_type = /datum/ammo/heat_jet/grenade

/datum/ammo/heat_jet
	name = "metal jet"
	icon = 'ntf_modular/icons/obj/items/mojave_laser/projectiles_tracer.dmi'
	icon_state = "laser"
	ammo_behavior_flags = AMMO_BALLISTIC|AMMO_HITSCAN|AMMO_PASS_THROUGH_MOB
	armor_type = BULLET
	damage = 200
	penetration = 300
	damage_falloff = 0
	max_range = 4
	accuracy = 100
	barricade_clear_distance = 0
	bullet_color = LIGHT_COLOR_FIRE

	/// Fraction deposited along a narrow wound track in unarmored tissue.
	var/tissue_transfer = 0.15
	var/plate_wear = 35
	var/plated_knockdown = 8 SECONDS

/// A perforated plate spreads the jet. Use the struck section's current protection
/// as a proxy for spread, with the affected area scaling with its square.
/datum/ammo/heat_jet/proc/transferred_damage(mob/living/victim, zone, incoming, cockpit_rating = 0)
	if(!ishuman(victim))
		return incoming
	var/mob/living/carbon/human/human = victim
	var/datum/power_frame/frame = human.get_power_frame()
	var/spread = 0
	if(frame)
		var/datum/limb/limb = isorgan(zone) ? zone : human.get_limb(zone)
		var/datum/power_section/section = limb && frame.section_for_limb(limb)
		if(section?.has_plating() && !section.is_broken())
			spread = section.plate.pa_armor().getRating(BULLET) * section.integrity_fraction() / 100
	var/transfer = min(1, tissue_transfer + spread * spread)
	// Fragments from a pierced cockpit carry a fraction of what would otherwise
	// pass through. A shot through an opening has no plate to throw fragments.
	transfer += (1 - transfer) * clamp(cockpit_rating / 100, 0, 1)
	return round(incoming * transfer, DAMAGE_PRECISION)

/// Use the same AP loss as cover, gated by the mech's cockpit penetration check.
/// Only the intercepted fraction damages the frame, even if the jet misses the crew.
/datum/ammo/heat_jet/proc/cockpit_share(penetration, rating, pen_quality)
	if(penetration <= 0)
		return 0
	return pen_quality * clamp(1 - rating / penetration, 0, 1)

/datum/ammo/heat_jet/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(ishuman(target_mob))
		proj.damage = transferred_damage(target_mob, proj.def_zone, proj.damage)

/datum/ammo/heat_jet/low_velocity
	damage = 180
	max_range = 3

/datum/ammo/heat_jet/grenade
	damage = 120
	max_range = 3

/atom/movable/projectile/hitscan/heat_jet
	effect_type = /atom/movable/hitscan_projectile_effect/heat_jet
	effect_icon = "laser"
	effect_duration = 9
	/// Only used during the initial contact, before tracing any further tiles.
	var/atom/movable/projectile/carrier
	var/atom/contact

/atom/movable/projectile/hitscan/heat_jet/pierces_target(atom/target)
	// Armored vehicles resolve the hit internally. Their collision box is part of the same hull.
	return !ismecha(target) && !istype(target, /obj/vehicle/sealed/armored) && !(target.resistance_flags & INDESTRUCTIBLE)

/atom/movable/projectile/hitscan/heat_jet/impact_stops_projectile(atom/target)
	if(istype(target, /obj/hitbox))
		var/obj/hitbox/box = target
		target = box.root
	if(!target || damage < 1 || penetration <= 0)
		return TRUE
	var/incoming = damage
	var/resistance = 0
	if(!ismob(target))
		resistance = max(0, target.get_hard_armor(BULLET)) + max(0, target.get_soft_armor(BULLET))
	if(..(target))
		return TRUE

	// on_hit_mob left the amount deposited in this body on the projectile.
	// Solid cover instead costs a share of the remaining jet based on its bullet armor.
	if(ismob(target))
		damage = max(0, incoming - damage)
		penetration *= damage / incoming
	else
		damage *= max(0, 1 - resistance / penetration)
		penetration = max(0, penetration - resistance)
	return damage < 1 || penetration <= ammo.penetration * distance_travelled / proj_max_range

/atom/movable/projectile/hitscan/heat_jet/scan_a_turf(turf/turf_to_scan, cardinal_move)
	if(!carrier)
		return ..()

	// The rocket already resolved accuracy and cover. Hit that exact atom once,
	// even on a tile shared with other targets. An airburst starts in open space.
	var/stopped = (!isturf(contact) || contact.density) && impact_stops_projectile(contact)
	var/atom/movable/hitscan_projectile_effect/flash = new effect_type(turf_to_scan, dir_angle, 0, 0, 1, stopped ? "impact_laser" : "muzzle_laser", ammo.bullet_color)
	QDEL_IN(flash, effect_duration)
	contact = null
	carrier = null
	return stopped

/atom/movable/hitscan_projectile_effect/heat_jet
	name = "metal jet"
	icon = 'ntf_modular/icons/obj/items/mojave_laser/projectiles_tracer.dmi'

/atom/movable/hitscan_projectile_effect/heat_jet/Initialize(mapload, angle_override, p_x, p_y, scaling, effect_icon, laser_color)
	switch(effect_icon)
		if("muzzle_laser")
			icon = 'ntf_modular/icons/obj/items/mojave_laser/projectiles_muzzle.dmi'
			effect_icon = "laser_muzzle"
		if("impact_laser")
			icon = 'ntf_modular/icons/obj/items/mojave_laser/projectiles_impact.dmi'
			effect_icon = "laser_impact"
	return ..(mapload, angle_override, p_x, p_y, scaling, effect_icon, laser_color)
