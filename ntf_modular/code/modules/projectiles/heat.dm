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
	// A weak blast adds 40 to an unarmored hit, for about 70 in total.
	human_damage_limit = 30
	penetration = 300
	damage_falloff = 0
	max_range = 4
	accuracy = 100
	barricade_clear_distance = 0
	bullet_color = LIGHT_COLOR_FIRE

	/// Intact powered plating spreads the jet. Plate damage is independent of the wound.
	// The blast averages about 21 through medium plating and 17 through superheavy.
	var/plated_damage_limit = 69
	var/superheavy_damage_limit = 103
	var/plate_wear = 35
	var/plated_knockdown = 8 SECONDS

/datum/ammo/heat_jet/get_human_damage_limit(mob/living/carbon/human/target, zone)
	var/datum/power_frame/frame = target.get_power_frame()
	if(!frame)
		return human_damage_limit
	var/datum/limb/limb = isorgan(zone) ? zone : target.get_limb(zone)
	var/datum/power_section/section = limb && frame.section_for_limb(limb)
	if(!section?.has_plating() || section.is_broken())
		return human_damage_limit
	var/static/list/superheavy_plates = typecacheof(list(
		/obj/item/armor_module/armor/chest/marine/vsd_hardsuit,
		/obj/item/armor_module/armor/arms/marine/vsd_hardsuit,
		/obj/item/armor_module/armor/legs/marine/vsd_hardsuit,
	))
	return superheavy_plates[section.plate.type] ? superheavy_damage_limit : plated_damage_limit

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

	/// Combined bullet armor of the obstacles already crossed by this jet.
	var/cover_resistance = 0

/atom/movable/projectile/hitscan/heat_jet/pierces_target(atom/target)
	if(ismob(target))
		return ..()
	// A mech already distributes the entire hit between its hull and pilot.
	// PROJECTILE_HIT_CHECK filters immune movables. Ordinary walls inherit PROJECTILE_IMMUNE from /atom.
	if(ismecha(target) || (target.resistance_flags & INDESTRUCTIBLE))
		return FALSE
	cover_resistance += max(0, target.get_hard_armor(BULLET)) + max(0, target.get_soft_armor(BULLET))
	// Only the ability to cross more cover falls off. Preserve the hit's actual AP.
	return cover_resistance < penetration * (proj_max_range - distance_travelled) / proj_max_range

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
