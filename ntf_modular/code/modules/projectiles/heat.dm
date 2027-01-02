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
	// The hitscan range is the absolute limit, even in vacuum.
	max_range = 6
	accuracy = 100
	barricade_clear_distance = 0
	bullet_color = LIGHT_COLOR_FIRE

	var/air_loss = 60
	var/tissue_transfer = 0.175
	var/organ_share = 0.65
	var/plate_wear = 35
	var/plated_knockdown = 8 SECONDS

/datum/ammo/heat_jet/antitank
	penetration = 360
	max_range = 7

/datum/ammo/heat_jet/low_velocity
	damage = 180
	penetration = 260
	max_range = 5
	air_loss = 65
	tissue_transfer = 0.2

/datum/ammo/heat_jet/grenade
	damage = 120
	penetration = 240
	max_range = 4
	tissue_transfer = 0.275

/// The wider the jet has become, the more material it displaces on its next hit.
/datum/ammo/heat_jet/proc/penetration_cost(rating, remaining_ap)
	return max(0, rating) * (1 + 0.5 * (1 - clamp(remaining_ap / penetration, 0, 1)))

/datum/ammo/heat_jet/proc/cockpit_share(remaining_ap, rating, pen_quality)
	if(remaining_ap <= 0)
		return 0
	return pen_quality * max(0, 1 - penetration_cost(rating, remaining_ap) / remaining_ap)

/// Resolve one body or one crew member's share. Armor is sampled once, before
/// the hit wears the plate. Only energy left after armor and tissue can exit.
/datum/ammo/heat_jet/proc/strike_living(atom/movable/projectile/hitscan/heat_jet/jet, mob/living/victim, zone, incoming, remaining_ap, cockpit_rating = 0)
	if(remaining_ap <= 0)
		return 0
	var/datum/limb/limb
	if(ishuman(victim))
		limb = isorgan(zone) ? zone : victim.get_limb(zone)
		if(!limb || (limb.limb_status & LIMB_DESTROYED))
			if(istype(jet))
				jet.exit_damage += incoming
			return 0
	var/rating = max(0, victim.get_hard_armor(BULLET, limb)) + max(0, victim.get_soft_armor(BULLET, limb))
	var/cost = penetration_cost(rating, remaining_ap)
	if(cost >= remaining_ap)
		return 0
	incoming *= 1 - cost / remaining_ap
	var/transfer = 0.3
	if(limb)
		var/mob/living/carbon/human/human = victim
		var/datum/power_frame/frame = human.get_power_frame()
		var/datum/power_section/section = frame?.section_for_limb(limb)
		var/spread = 1 - clamp((remaining_ap - cost) / penetration, 0, 1)
		if(section?.has_plating() && !section.is_broken())
			spread += section.plate.pa_armor().getRating(BULLET) * section.integrity_fraction() / 100
		transfer = tissue_transfer * (1 + spread)
		// Only a perforated cockpit contributes fragments. An opening has no plate.
		transfer += (1 - transfer) * clamp(cockpit_rating / 100, 0, 1)
	var/wound = min(incoming, round(incoming * transfer, DAMAGE_PRECISION))
	if(istype(jet))
		jet.exit_damage += incoming - wound
	return wound

/datum/ammo/heat_jet/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(isliving(target_mob))
		proj.damage = strike_living(proj, target_mob, proj.def_zone, proj.damage, proj.penetration)

/datum/ammo/heat_jet/on_shield_block(mob/target_mob, atom/movable/projectile/proj)
	var/atom/movable/projectile/hitscan/heat_jet/jet = proj
	if(istype(jet))
		jet.exit_damage = 0

/atom/movable/projectile/hitscan/heat_jet
	effect_type = /atom/movable/hitscan_projectile_effect/heat_jet
	effect_icon = "laser"
	effect_duration = 9
	/// Only used during the initial contact, before tracing any further tiles.
	var/atom/movable/projectile/carrier
	var/atom/contact

	/// Damage remaining after a body or cockpit, reset on each impact.
	var/exit_damage = 0
	/// Diagonal movement can scan two turfs during a single step.
	var/last_step = 0

/atom/movable/projectile/hitscan/heat_jet/pierces_target(atom/target)
	return !istype(target, /obj/vehicle/sealed/armored) && !(target.resistance_flags & INDESTRUCTIBLE)

/atom/movable/projectile/hitscan/heat_jet/impact_stops_projectile(atom/target)
	if(istype(target, /obj/hitbox))
		var/obj/hitbox/box = target
		target = box.root
	if(!target || damage < 1 || penetration <= 0)
		return TRUE
	if(target in hit_atoms)
		return FALSE
	if(!pierces_target(target))
		return ..(target)

	var/datum/ammo/heat_jet/jet = ammo
	var/incoming = damage
	var/initial_ap = penetration
	if(ismecha(target) || isliving(target))
		// The target resolves its layers and reports the unused damage.
		exit_damage = 0
		..(target)
		damage = exit_damage
		penetration = initial_ap * damage / incoming
	else
		// Even unrated glass costs a little. Only send the amount spent here
		// to bullet_act, with the AP the jet had when it entered the material.
		var/rating = max(0, target.get_hard_armor(BULLET)) + max(0, target.get_soft_armor(BULLET))
		var/cost = min(initial_ap, jet.penetration_cost(max(8, rating), initial_ap))
		var/deposit = incoming * cost / initial_ap
		damage = deposit
		..(target)
		penetration = initial_ap - cost
		damage = incoming - deposit
	return damage < 1 || penetration <= 0

/atom/movable/projectile/hitscan/heat_jet/scan_a_turf(turf/turf_to_scan, cardinal_move)
	if(!carrier)
		if(distance_travelled > last_step)
			var/datum/ammo/heat_jet/jet = ammo
			if(!isspaceturf(turf_to_scan) && !turf_to_scan.density)
				penetration -= jet.air_loss * (distance_travelled - last_step)
			last_step = distance_travelled
			if(penetration <= 0 || distance_travelled > proj_max_range)
				return TRUE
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
