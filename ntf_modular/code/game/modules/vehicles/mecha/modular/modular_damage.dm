/*
 * Modular exosuit damage.
 *
 * There's no armour or health on the exosuit as a whole: every hit goes through the armour of the
 * part it lands on, and only that part is hurt. Hits on the chassis (the chest) also wear down its
 * frame (mech_health; the exosuit's obj_integrity mirrors it). A wrecked arm, leg or sensor pod
 * drops its equipment and stops working; keep hitting it and it's blown off entirely. A wrecked
 * chassis just stops working (no software, cockpit open to fire); only a broken frame destroys the
 * exosuit, leaving a wreck with all of its parts in it.
 */

/// The arm, leg or sensors a hit on `zone` lands on, or null if it hits the chassis.
/obj/vehicle/sealed/mecha/modular/proc/zone_to_limb(zone)
	switch(zone)
		if(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH)
			return head
		if(BODY_ZONE_L_ARM, BODY_ZONE_PRECISE_L_HAND)
			return left_arm
		if(BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_R_HAND)
			return right_arm
		if(BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT)
			return left_leg
		if(BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT)
			return right_leg
	return null

/// Returns the part that a hit on `zone` lands on.
/obj/vehicle/sealed/mecha/modular/proc/zone_to_part(zone)
	return zone_to_limb(zone) || body

/**
 * A hit on an arm, leg or the sensors. Damages that part only. Once it's wrecked, further hits
 * add up until it's blown off.
 */
/obj/vehicle/sealed/mecha/modular/proc/hit_limb(obj/item/mech_part/part, amount, damage_type)
	if(!part.is_wrecked())
		amount = part.take_part_damage(amount)
	if(amount <= 0 || QDELETED(part) || part.owner != src || part.integrated)
		return
	part.sever_damage += amount
	if(part.sever_damage >= part.max_damage * MECH_LIMB_SEVER_FRACTION)
		blow_off_part(part)

/// A wrecked arm, leg or sensor pod is shot clean off and drops to the ground under the exosuit.
/obj/vehicle/sealed/mecha/modular/proc/blow_off_part(obj/item/mech_part/part)
	var/turf/here = drop_location()
	var/was_leg = istype(part, /obj/item/mech_part/legs)
	var/part_name = "[part.side ? "[part.side] " : ""][part.name]"
	playsound(src, 'sound/mecha/critdestr.ogg', 60, TRUE)
	if(LAZYLEN(occupants))
		to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("[capitalize(part_name)] lost!")]")
	log_message("Lost its [part_name].", LOG_MECHA)
	part.sever_damage = 0
	remove_part(part, here)
	playsound(here, 'sound/effects/bang.ogg', 50, TRUE)
	// Losing a leg out from under it.
	if(was_leg && length(get_leg_parts()))
		try_topple(60, "lurches as its leg is torn away", pick(MECH_FLIP_LEFT, MECH_FLIP_RIGHT))

/// Applies `amount` of part damage, routed by zone. With no zone, picks a part weighted by size.
/obj/vehicle/sealed/mecha/modular/proc/damage_parts(amount, damage_type = BRUTE, zone, spread = FALSE)
	var/list/parts = get_parts()
	if(!length(parts) || amount <= 0)
		return
	if(spread)
		var/total_weight = 0
		for(var/obj/item/mech_part/part as anything in parts)
			total_weight += part.w_class
		for(var/obj/item/mech_part/part as anything in parts)
			apply_part_damage(part, amount * part.w_class / total_weight)
		return
	var/obj/item/mech_part/target
	if(zone)
		target = zone_to_part(zone)
	else
		var/list/weights = list()
		for(var/obj/item/mech_part/part as anything in parts)
			weights[part] = part == body ? 4 : 1
		target = pick_weight(weights)
	apply_part_damage(target, amount)

/// Damages one part. Damage past what the part can take is lost: it never spills onto another part.
/obj/vehicle/sealed/mecha/modular/proc/apply_part_damage(obj/item/mech_part/part, amount)
	if(!part)
		return
	part.take_part_damage(amount)

/obj/vehicle/sealed/mecha/modular
	/// Damage type (BRUTE, BURN...) while damage is really being taken, so shields only apply to that. Null otherwise.
	var/taking_damage
	/// The projectile whose hit zone was last rolled (see projectile_hit()), and that zone.
	var/atom/movable/projectile/rolled_projectile
	var/rolled_zone
	/// TRUE while a projectile's hit is being applied.
	var/handling_projectile = FALSE
	/// While a projectile that punched through the ballistic shield is applied: its penetration left.
	var/plate_penetration_left

/obj/vehicle/sealed/mecha/modular/modify_by_armor(damage_amount, armor_type, penetration, def_zone, attack_dir)
	. = ..()
	// Only for damage actually being taken. Bullets also run armour once more just to roll for
	// equipment damage, which mustn't hit the shields a second time.
	if(. && taking_damage)
		. = apply_shields(., taking_damage, attack_dir)

/**
 * The exosuit has no armour of its own: every hit goes through the armour of the part it lands on.
 * Aimed hits land on the part aimed at (the chest is the chassis); unaimed ones on a random part,
 * the chassis most often. Only hits on the chassis wear down its frame (the exosuit's integrity);
 * hits on an arm, leg or the sensors only hurt that part. Explosions hit every part, each through
 * its own armour, and only the chassis's share reaches the frame.
 */
/obj/vehicle/sealed/mecha/modular/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	var/zone = pending_hit_zone
	pending_hit_zone = null
	if((damage_type != BRUTE && damage_type != BURN) || !body)
		return ..()
	if(armor_type == BOMB)
		var/blast = take_spread_damage(damage_amount, damage_type, effects, attack_dir, armour_penetration)
		if(!blast)
			return 0
		// The chassis's share comes off its frame; it's been through the armour already.
		return ..(blast, damage_type, null, FALSE, attack_dir, 0, blame_mob)
	var/obj/item/mech_part/part = zone ? zone_to_part(zone) : pick_random_part()
	if(handling_projectile)
		// Already past the ballistic shield (see bullet_act()), with what penetration it had left.
		if(!isnull(plate_penetration_left))
			armour_penetration = plate_penetration_left
	else if(armor_type)
		// A raised ballistic shield in the way stops the hit or slows it. A blow's sheer force
		// counts towards punching through, as it does against the cockpit.
		var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/plate = get_covering_plate(part, attack_dir)
		if(plate)
			var/force = armor_type == MELEE ? damage_amount * MECH_CRUSH_FORCE_PENETRATION : 0
			var/list/past = plate.plate_hit(damage_amount, armor_type, armour_penetration + force)
			damage_amount = past[1]
			armour_penetration = max(armour_penetration - past[2], 0)
			if(damage_amount < DAMAGE_PRECISION)
				return 0
	if(part != body)
		return take_limb_damage(part, damage_amount, damage_type, armor_type, effects, attack_dir, armour_penetration)
	// An overwhelming blow to the chest bends the cockpit in on the pilot. What reaches them
	// doesn't hit the exosuit.
	// (Projectiles have had their say already, in bullet_act().)
	if(armor_type == MELEE && !handling_projectile)
		damage_amount -= crush_pilots(damage_amount, damage_type, MELEE, armour_penetration, attack_dir)
	// The chassis, through its own armour. Thinner from behind.
	var/datum/armor/fallback_armor = soft_armor
	soft_armor = get_hit_armor(body)
	if(body.get_hit_side(attack_dir, dir) == MECH_HIT_REAR)
		soft_armor = soft_armor.scaleAllRatings(body.rear_armor_multiplier, 1)
	taking_damage = damage_type
	. = ..(damage_amount, damage_type, armor_type, effects, attack_dir, armour_penetration, blame_mob)
	taking_damage = null
	soft_armor = fallback_armor
	if(!. || QDELETED(src))
		return
	apply_part_damage(body, .)
	if(prob(30))
		playsound(src, body.damage_sound, 40, TRUE)

/// A part for an unaimed hit: the chassis most often, otherwise any fitted part.
/obj/vehicle/sealed/mecha/modular/proc/pick_random_part()
	var/list/weights = list()
	for(var/obj/item/mech_part/part as anything in get_parts())
		weights[part] = part == body ? 4 : 1
	return pick_weight(weights) || body

/// The armour a hit on `part` goes through: the part's own, nothing else.
/obj/vehicle/sealed/mecha/modular/proc/get_hit_armor(obj/item/mech_part/part)
	return part.get_part_armor()

/// Runs `amount` through `part`'s own armour. Returns what gets through.
/obj/vehicle/sealed/mecha/modular/proc/armor_for_part(obj/item/mech_part/part, amount, armor_type, armour_penetration, attack_dir)
	if(!armor_type)
		return amount
	var/datum/armor/fallback_armor = soft_armor
	soft_armor = get_hit_armor(part)
	. = round(modify_by_armor(amount, armor_type, armour_penetration, null, attack_dir), DAMAGE_PRECISION)
	soft_armor = fallback_armor

/**
 * An explosion: shared out over every part by size, each share through that part's own armour,
 * then the shields. Damages the parts and returns the chassis's share, for its frame.
 */
/obj/vehicle/sealed/mecha/modular/proc/take_spread_damage(amount, damage_type, effects, attack_dir, armour_penetration)
	if(!amount || (resistance_flags & INDESTRUCTIBLE) || obj_integrity <= 0)
		return 0
	if(effects)
		play_attack_sound(amount, damage_type, BOMB)
	var/list/parts = get_parts()
	var/total_weight = 0
	for(var/obj/item/mech_part/part as anything in parts)
		total_weight += part.w_class
	var/list/raw_shares = list()
	for(var/obj/item/mech_part/part as anything in parts)
		raw_shares[part] = amount * part.w_class / total_weight
		// A raised ballistic shield takes the blast for what's behind it, unless it's big enough to
		// punch through.
		var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/plate = get_covering_plate(part, attack_dir)
		if(plate)
			raw_shares[part] = plate.plate_hit(raw_shares[part], BOMB, armour_penetration + raw_shares[part] * MECH_CRUSH_FORCE_PENETRATION)[1]
	// A big enough blast throws the cockpit about, pilot and all. What reaches them comes off the
	// chassis's share.
	raw_shares[body] -= crush_pilots(raw_shares[body], damage_type, BOMB, armour_penetration, attack_dir)
	var/list/shares = list()
	var/total = 0
	for(var/obj/item/mech_part/part as anything in parts)
		var/share = armor_for_part(part, raw_shares[part], BOMB, armour_penetration, attack_dir)
		shares[part] = share
		total += share
	if(total < DAMAGE_PRECISION)
		return 0
	var/shielded = apply_shields(total, damage_type, attack_dir)
	var/through = shielded / total
	for(var/obj/item/mech_part/part as anything in shares)
		apply_part_damage(part, shares[part] * through)
	if(prob(30))
		playsound(src, body.damage_sound, 40, TRUE)
	return shares[body] * through

/// A hit on an arm, leg or the sensors: through that part's own armour and the shields. Only that
/// part takes the damage; the chassis and its frame are untouched. Returns the damage taken.
/obj/vehicle/sealed/mecha/modular/proc/take_limb_damage(obj/item/mech_part/limb, damage_amount, damage_type, armor_type, effects, attack_dir, armour_penetration)
	if(!damage_amount || (resistance_flags & INDESTRUCTIBLE) || obj_integrity <= 0)
		return 0
	if(effects)
		play_attack_sound(damage_amount, damage_type, armor_type)
	if(armor_type)
		taking_damage = damage_type
		damage_amount = armor_for_part(limb, damage_amount, armor_type, armour_penetration, attack_dir)
		taking_damage = null
	if(damage_amount < DAMAGE_PRECISION)
		return 0
	log_message("Took [damage_amount] points of damage to its [limb.side ? "[limb.side] " : ""][limb.name]. Damage type: [damage_type]", LOG_MECHA)
	hit_limb(limb, damage_amount, damage_type)
	if(damage_amount >= 5)
		spark_system?.start()
		to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("Taking damage!")]")
	hud_set_mecha_health()
	return damage_amount

/// Rolls where a projectile lands. A shot through the space where a limb is missing carries on.
/obj/vehicle/sealed/mecha/modular/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	. = ..()
	if(!.)
		return
	var/zone = roll_hit_zone(proj)
	if(!zone)
		return FALSE
	rolled_projectile = proj
	rolled_zone = zone

/obj/vehicle/sealed/mecha/modular/bullet_act(atom/movable/projectile/proj)
	// A contact jet hits the same part that set off the warhead.
	var/atom/movable/projectile/hitscan/heat_jet/jet = proj
	var/already_rolled = proj == rolled_projectile || (istype(jet) && jet.carrier && jet.carrier == rolled_projectile)
	var/zone = already_rolled ? rolled_zone : roll_hit_zone(proj)
	rolled_projectile = null
	rolled_zone = null
	if(!zone)
		zone = BODY_ZONE_CHEST
	proj.def_zone = zone
	var/full_damage = proj.damage
	var/full_penetration = proj.penetration
	// A raised ballistic shield in front of the part: the shot stops there, or punches through slowed
	// and blunted, before it reaches the armour, the cockpit or anyone in it.
	var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/plate = get_covering_plate(zone_to_part(zone), REVERSE_DIR(proj.dir))
	if(plate)
		var/list/past = plate.plate_hit(proj.damage, proj.ammo.armor_type, proj.penetration)
		if(past[1] < DAMAGE_PRECISION)
			return TRUE
		proj.damage = past[1]
		proj.penetration = max(proj.penetration - past[2], 0)
		plate_penetration_left = max(proj.ammo.penetration - past[2], 0)
	var/mob/living/pilot
	var/attack_dir = REVERSE_DIR(proj.dir)
	var/hull_damage = proj.damage
	var/pilot_damage = 0
	var/datum/ammo/heat_jet/jet_ammo = proj.ammo
	if(istype(jet_ammo) && zone == BODY_ZONE_CHEST && body && !(mecha_flags & (SILICON_PILOT|CANNOT_OVERPENETRATE)))
		// Roll coverage once. Exposure only determines whether the jet finds a pilot.
		var/rating = 0
		var/through = 1
		if(!body.is_wrecked() && prob(body.get_pilot_coverage(attack_dir, dir)))
			rating = get_cockpit_rating(BULLET, attack_dir)
			through = jet_ammo.cockpit_share(proj.penetration, rating, get_cockpit_penetration(BULLET, proj.penetration, attack_dir))
		else if(body.get_hit_side(attack_dir, dir) == MECH_HIT_REAR)
			through -= body.rear_frame_share
		var/inside = proj.damage * through
		hull_damage -= inside
		if(inside > 0)
			if(prob(body.pilot_exposure))
				pilot = pick_pilot()
			var/remaining = inside
			if(pilot)
				pilot_damage = jet_ammo.strike_living(jet, pilot, zone, inside, proj.penetration * through, rating)
				remaining = istype(jet) ? jet.exit_damage : inside - pilot_damage
			var/leftover = hit_component(remaining, attack_dir, TRUE)
			if(istype(jet))
				jet.exit_damage = leftover
	else if(!istype(jet_ammo))
		var/pilot_share = get_pilot_share(proj)
		if(pilot_share > 0)
			pilot = pick_pilot()
		if(pilot)
			pilot_damage = proj.damage * pilot_share
			hull_damage -= pilot_damage
		else
			var/component_share = get_component_share(proj, attack_dir)
			if(component_share > 0)
				hit_component(proj.damage * component_share, attack_dir)
	if(hull_damage > 0)
		proj.damage = hull_damage
		pending_hit_zone = zone
		handling_projectile = TRUE
		. = ..()
		handling_projectile = FALSE
		pending_hit_zone = null
	if(pilot)
		// The energy shield takes its cut of the pilot's share too.
		if(!QDELETED(src))
			pilot_damage = apply_shields(pilot_damage, proj.ammo.damage_type, REVERSE_DIR(proj.dir))
		proj.damage = pilot_damage
		if(!QDELETED(pilot) && (pilot in occupants) && proj.damage >= 1)
			pilot.bullet_act(proj)
	proj.damage = full_damage
	proj.penetration = full_penetration
	plate_penetration_left = null

// NTF's mechs wear down the weapon in an arm that's hit, and blast every piece of mounted equipment.
// On modular exosuits the parts take that damage: equipment is lost with the part it's on, and only
// what's on the back can be hit by itself (see modular_components.dm).
/obj/vehicle/sealed/mecha/modular/try_damage_component(damage, def_zone)
	return

/obj/vehicle/sealed/mecha/modular/contents_explosion(severity)
	SHOULD_CALL_PARENT(FALSE) //i fucking guess?
	return

/**
 * Where a projectile lands on the exosuit. Shots aimed at a part land on it, though the further
 * they've flown, the likelier they stray onto another part. A shot that lands where an arm, leg or
 * the sensors are missing hits nothing and carries on: returns null.
 */
/obj/vehicle/sealed/mecha/modular/proc/roll_hit_zone(atom/movable/projectile/shot)
	var/zone = shot.def_zone || BODY_ZONE_CHEST
	switch(zone)
		if(BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH)
			zone = BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_GROIN)
			zone = BODY_ZONE_CHEST
		if(BODY_ZONE_PRECISE_L_HAND)
			zone = BODY_ZONE_L_ARM
		if(BODY_ZONE_PRECISE_R_HAND)
			zone = BODY_ZONE_R_ARM
		if(BODY_ZONE_PRECISE_L_FOOT)
			zone = BODY_ZONE_L_LEG
		if(BODY_ZONE_PRECISE_R_FOOT)
			zone = BODY_ZONE_R_LEG
	var/miss_chance = (zone == BODY_ZONE_CHEST ? 0 : 20) + clamp(shot.distance_travelled * 3, 0, 60)
	if(prob(miss_chance))
		return pick_weight(get_hittable_zones())
	return is_missing_limb_zone(zone) ? null : zone

/// TRUE if `zone` is an arm, leg or head zone whose part isn't fitted.
/obj/vehicle/sealed/mecha/modular/proc/is_missing_limb_zone(zone)
	if(zone == BODY_ZONE_CHEST || zone == BODY_ZONE_PRECISE_GROIN)
		return FALSE
	return !zone_to_limb(zone)

/// Zones a stray shot can land on: the chassis, and whichever limbs are fitted. Zone -> weight.
/obj/vehicle/sealed/mecha/modular/proc/get_hittable_zones()
	. = list(BODY_ZONE_CHEST = 4)
	for(var/zone in list(BODY_ZONE_HEAD, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		if(zone_to_limb(zone))
			.[zone] = 1

/**
 * How much of this projectile's damage goes to a pilot, 0-1; the exosuit takes the rest. Only
 * shots on the chest (the cockpit) can reach one, in one of two ways:
 * - Through an opening: past the chassis's cover (none once it's wrecked; on some cockpits, like
 *   the crawler's open seat, it depends on the side). All of the shot, or from behind only what's
 *   left after the frame takes its share.
 * - Through the armour: a shot the cover stops can still punch through if its penetration beats
 *   the chassis's armour (see get_cockpit_penetration()), as on NTF's own mechs.
 * Either way it then only finds a pilot pilot_exposure percent of the time: the rest pass them by.
 */
/obj/vehicle/sealed/mecha/modular/proc/get_pilot_share(atom/movable/projectile/hitting_projectile)
	if(!LAZYLEN(occupants) || (mecha_flags & SILICON_PILOT))
		return 0
	if(hitting_projectile.def_zone != BODY_ZONE_CHEST)
		return 0
	if(!body)
		return 1
	var/attack_dir = REVERSE_DIR(hitting_projectile.dir)
	var/share
	if(body.is_wrecked() || !prob(body.get_pilot_coverage(attack_dir, dir)))
		share = body.get_hit_side(attack_dir, dir) == MECH_HIT_REAR ? 1 - body.rear_frame_share : 1
	else
		share = get_cockpit_penetration(hitting_projectile.ammo.armor_type, hitting_projectile.penetration, attack_dir) * MECH_PENETRATION_TRANSFER
	if(share <= 0 || !prob(body.pilot_exposure))
		return 0
	return share

/// A random living pilot, or null.
/obj/vehicle/sealed/mecha/modular/proc/pick_pilot()
	var/list/pilots = list()
	for(var/mob/living/pilot in occupants)
		pilots += pilot
	return length(pilots) ? pick(pilots) : null

/**
 * How much of a hit gets through the chassis's armour into the cockpit, 0-1. NTF's mech formula:
 * the penetration past cockpit_armor times the armour, over the armour. Thinner from behind.
 */
/obj/vehicle/sealed/mecha/modular/proc/get_cockpit_penetration(armor_type, penetration, attack_dir)
	if(!body || !armor_type)
		return 0
	var/rating = get_cockpit_rating(armor_type, attack_dir)
	return clamp((penetration - rating * body.cockpit_armor) / max(rating, 1), 0, 1)

/obj/vehicle/sealed/mecha/modular/proc/get_cockpit_rating(armor_type, attack_dir)
	var/datum/armor/armour = get_hit_armor(body)
	var/rating = armour.getRating(armor_type)
	if(body.get_hit_side(attack_dir, dir) == MECH_HIT_REAR)
		rating *= body.rear_armor_multiplier
	return rating

/**
 * An overwhelming blow or blast on the chest: if it's strong enough to get through the chassis
 * (its damage counts towards its penetration), part of it reaches the pilots, shared between them,
 * from the hull bending in on them or the exosuit being thrown about. Less than a shot that gets
 * through would do. Returns the damage that went to the pilots, which the exosuit doesn't take.
 */
/obj/vehicle/sealed/mecha/modular/proc/crush_pilots(amount, damage_type, armor_type, armour_penetration, attack_dir)
	if(amount <= 0 || !LAZYLEN(occupants) || (mecha_flags & SILICON_PILOT))
		return 0
	var/list/pilots = list()
	for(var/mob/living/pilot in occupants)
		pilots += pilot
	if(!length(pilots))
		return 0
	var/through = amount * MECH_CRUSH_TRANSFER * get_cockpit_penetration(armor_type, armour_penetration + amount * MECH_CRUSH_FORCE_PENETRATION, attack_dir)
	if(through < 1)
		return 0
	// Shields soak up their cut before it reaches the cockpit. Either way it's off the exosuit's share.
	var/reaching = apply_shields(through, damage_type, attack_dir)
	if(reaching < 1)
		return through
	var/each = reaching / length(pilots)
	for(var/mob/living/pilot as anything in pilots)
		pilot.take_overall_damage(each, damage_type == BURN ? BURN : BRUTE, armor_type, FALSE, FALSE, TRUE, armour_penetration, 2)
		to_chat(pilot, span_userdanger(armor_type == BOMB ? "The blast slams you around the cockpit!" : "The cockpit buckles in on you!"))
	log_message("[reaching] damage got through the chassis to the pilots ([armor_type]).", LOG_MECHA)
	return through

/obj/vehicle/sealed/mecha/modular/attackby(obj/item/W, mob/user, params)
	// No access locks on modular exosuits: the maintenance panel takes a screwdriver.
	if(isidcard(W) && !(user in occupants))
		to_chat(user, span_notice("[src] has no card reader. Its maintenance lock takes a screwdriver."))
		return
	// A pen renames the exosuit while the maintenance panel is open.
	if(istype(W, /obj/item/tool/pen) && parts_accessible() && !LAZYLEN(occupants))
		rename_exosuit(user)
		return
	if(istype(W, /obj/item/mech_part))
		try_install_part_from(W, user)
		return
	// Bolt material goes into a mounted crossbow with room for it.
	if(istype(W, /obj/item/stack) && get_modular_mech_bolt_material(W))
		var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/loading
		for(var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow/crossbow in flat_equipment)
			loading = crossbow
			if(crossbow.has_room())
				break
		// Metal makes new line for a winch, unless there's a crossbow to load first.
		var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_winch()
		if(!loading?.has_room() && winch?.restock(W, user))
			return
		if(!loading?.has_room() && load_resin_builder(W, user))
			return
		if(loading)
			loading.load_bolts(W, user)
			return
	if(istype(W, /obj/item/stack/sheet) && load_resin_builder(W, user))
		return
	if(try_install_subpart_from(W, user))
		return
	if(istype(W, /obj/item/mecha_parts/mecha_equipment))
		try_mount_from(W, user)
		return
	if(isliving(user))
		var/mob/living/living_user = user
		pending_hit_zone = living_user.zone_selected
	. = ..()
	pending_hit_zone = null

/// TRUE if `user` can rename it, from the controls or with a pen on the open maintenance panel.
/obj/vehicle/sealed/mecha/modular/proc/can_rename(mob/living/user)
	if(QDELETED(src) || QDELETED(user) || user.incapacitated(TRUE))
		return FALSE
	if(user in occupants)
		return user in return_controllers_with_flag(VEHICLE_CONTROL_SETTINGS)
	return parts_accessible() && !LAZYLEN(occupants) && user.modular_mech_can_reach(src) && istype(user.get_active_held_item(), /obj/item/tool/pen)

/// Asks `user` for a new name.
/obj/vehicle/sealed/mecha/modular/proc/rename_exosuit(mob/living/user)
	if(!user.client || !can_rename(user))
		return FALSE
	// Not encoded, as clean_player_name() removes unsafe characters.
	var/new_name = tgui_input_text(user, "Choose a new name for the exosuit (up to [MECH_MAX_PLAYER_NAME] characters).", "Rename exosuit", strip_improper(name), MECH_MAX_PLAYER_NAME, encode = FALSE)
	// They may have climbed out or walked off while typing.
	if(isnull(new_name) || !can_rename(user))
		return FALSE
	return set_player_name(new_name, user)

/**
 * Like reject_bad_name(), but keeps the case as typed. Strips anything that isn't a letter, number, space or
 * HTML-safe symbol, and anything before the first letter. Returns null if the result isn't a valid name.
 */
/proc/clean_player_name(text, max_length = MAX_NAME_LEN)
	var/static/regex/unsafe = regex(@"[^A-Za-z0-9 '.~|@:#$%*+-]", "g")
	var/static/regex/lead_in = regex(@"^[^A-Za-z]+")
	var/static/regex/spaces = regex(@" {2,}", "g")
	text = lead_in.Replace(unsafe.Replace("[text]", ""), "")
	text = trim(copytext(spaces.Replace(text, " "), 1, max_length + 1))
	// Rejects names that are too short or reserved.
	return reject_bad_name(text, allow_numbers = TRUE, max_length = max_length) ? text : null

/// Renames it after cleaning and filtering `new_name`. Returns TRUE if it was renamed.
/obj/vehicle/sealed/mecha/modular/proc/set_player_name(new_name, mob/living/user)
	new_name = clean_player_name(new_name, MECH_MAX_PLAYER_NAME)
	if(!new_name)
		to_chat(user, span_warning("That isn't a valid name. Use letters, numbers and basic punctuation, with at least two letters or numbers."))
		return FALSE
	if(is_ic_filtered(new_name) || is_soft_ic_filtered(new_name))
		to_chat(user, span_warning("That name contains a prohibited word."))
		return FALSE
	var/old_name = name
	name = new_name
	log_game("[key_name(user)] renamed the exosuit [old_name] to [new_name] at [AREACOORD(src)].")
	to_chat(user, span_notice("The exosuit is now called \"[new_name]\"."))
	update_hud()
	return TRUE

/obj/vehicle/sealed/mecha/modular/attackby_alternate(obj/item/weapon, mob/user, params)
	// Base mechs use right-click to mount in the right arm. Modular exosuits pick a hardpoint instead.
	if(istype(weapon, /obj/item/mecha_parts/mecha_equipment))
		try_mount_from(weapon, user)
		return TRUE
	// Right-click tools: a wrench unbolts a bare chassis, a crowbar takes parts off.
	if(iswrench(weapon))
		wrench_act_secondary(user, weapon)
		return TRUE
	if(iscrowbar(weapon))
		crowbar_act_secondary(user, weapon)
		return TRUE
	return ..()

/obj/vehicle/sealed/mecha/modular/emp_act(severity)
	. = ..()
	for(var/obj/item/mech_part/part as anything in get_parts())
		part.emp_act(severity)

// Welding repairs the part aimed at (or the most damaged one); with nothing left to fix on the parts,
// it patches the chassis's frame as on any exosuit.
/obj/vehicle/sealed/mecha/modular/welder_act(mob/living/user, obj/item/W)
	if(user.a_intent == INTENT_HARM)
		return ..()
	var/obj/item/mech_part/damaged = get_repair_target(user)
	if(!damaged)
		return ..()
	. = TRUE
	damaged.weld_repair(user, W, src)
	update_hud()

/**
 * Which part a repair goes to: the one the user aims at (arm and leg zones by side, head for
 * sensors, anything else the chassis) if it's damaged, otherwise the most damaged part. Built-in
 * parts count. Null if nothing needs it.
 */
/obj/vehicle/sealed/mecha/modular/proc/get_repair_target(mob/living/user)
	var/obj/item/mech_part/aimed = zone_to_part(user?.zone_selected)
	if(aimed?.damage)
		return aimed
	var/obj/item/mech_part/worst
	var/worst_amount = 0
	for(var/obj/item/mech_part/part as anything in get_parts())
		var/amount = part.damage
		if(amount > worst_amount)
			worst = part
			worst_amount = amount
	return worst

/obj/vehicle/sealed/mecha/modular/full_repair(charge_cell)
	. = ..()
	for(var/obj/item/mech_part/part as anything in get_parts())
		part.damage = 0
		part.update_health()

/*
 * Maintenance: installing and removing parts on a built exosuit.
 */

/obj/vehicle/sealed/mecha/modular/proc/try_install_part_from(obj/item/mech_part/part, mob/user)
	if(!parts_accessible())
		to_chat(user, span_warning("Open [src]'s maintenance panel first."))
		return FALSE
	if(LAZYLEN(occupants))
		to_chat(user, span_warning("[src] can't be worked on while it's occupied."))
		return FALSE
	var/side
	if(istype(part, /obj/item/mech_part/arms) && body && !body.allows_arms)
		to_chat(user, span_warning("[src]'s [body.name] has its own manipulators built in: it takes no arms."))
		return FALSE
	if(istype(part, /obj/item/mech_part/sensors) && body && !body.allows_sensors)
		to_chat(user, span_warning("[src]'s [body.name] has no mount for sensors: its pilot looks out for themselves."))
		return FALSE
	var/is_limb = istype(part, /obj/item/mech_part/arms) || istype(part, /obj/item/mech_part/legs)
	if(is_limb)
		if(!length(get_free_sides_for(part)))
			to_chat(user, span_warning("[src] has no room for [part][part.paired ? ": both sides need to be free" : ""]."))
			return FALSE
		if(!part.paired)
			side = pick_limb_side(part, user)
			if(!side)
				return FALSE
	else if(istype(part, /obj/item/mech_part/chassis) ? body : (istype(part, /obj/item/mech_part/sensors) && head))
		to_chat(user, span_warning("[src] already has a part in that slot."))
		return FALSE
	// Parts go on without their stock parts; they just won't do that part's job yet.
	var/list/missing = part.get_missing_parts()
	if(length(missing))
		to_chat(user, span_warning("[part] has no [english_list(missing)]. It'll go on, but won't work properly until it does."))
	var/where = side ? " on the [side]" : ""
	user.visible_message(span_notice("[user] starts fitting [part] to [src][where]."), span_notice("You start fitting [part] to [src][where]."))
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return FALSE
	if(!user.temporarilyRemoveItemFromInventory(part))
		return FALSE
	if(!install_part(part, FALSE, side))
		user.put_in_hands(part)
		to_chat(user, span_warning("[src] already has a part in that slot."))
		return FALSE
	refresh_parts()
	user.visible_message(span_notice("[user] fits [part] to [src][where]."), span_notice("You fit [part] to [src][where]."))
	playsound(src, 'sound/items/ratchet.ogg', 50, TRUE)
	return TRUE

/**
 * Which side a single arm or leg goes on: the side the fitter is aiming at (arm zones for arms,
 * leg zones for legs). Otherwise the only free side, or a prompt if both are free.
 * Returns MECH_SIDE_* or null.
 */
/obj/vehicle/sealed/mecha/modular/proc/pick_limb_side(obj/item/mech_part/part, mob/user)
	var/list/free = get_free_sides_for(part)
	var/is_arm = istype(part, /obj/item/mech_part/arms)
	var/limb_word = is_arm ? "arm" : "leg"
	var/aimed
	switch(user?.zone_selected)
		if(BODY_ZONE_L_ARM, BODY_ZONE_PRECISE_L_HAND)
			aimed = is_arm ? MECH_SIDE_LEFT : null
		if(BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_R_HAND)
			aimed = is_arm ? MECH_SIDE_RIGHT : null
		if(BODY_ZONE_L_LEG, BODY_ZONE_PRECISE_L_FOOT)
			aimed = is_arm ? null : MECH_SIDE_LEFT
		if(BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_R_FOOT)
			aimed = is_arm ? null : MECH_SIDE_RIGHT
	if(aimed)
		if(aimed in free)
			return aimed
		to_chat(user, span_warning("[src] already has a [aimed] [limb_word]."))
		return null
	if(length(free) == 1)
		return free[1]
	var/list/choices = list()
	for(var/side in free)
		choices["[side] [limb_word]"] = side
	var/picked = modular_mech_pick(user, src, choices)
	if(!picked || !(picked in get_free_sides_for(part)) || (user && !user.modular_mech_can_reach(src)))
		return null
	return picked

// A bare chassis (nothing fitted, panel open) unbolts back into a chassis item.
/obj/vehicle/sealed/mecha/modular/wrench_act_secondary(mob/living/user, obj/item/tool)
	. = TRUE
	if(!parts_accessible() || LAZYLEN(occupants))
		to_chat(user, span_warning("Open [src]'s maintenance panel and empty the cockpit first."))
		return
	if(length(get_removable_parts()) || !body || length(flat_equipment))
		to_chat(user, span_warning("Take every part and piece of equipment off [src] before unbolting the chassis."))
		return
	user.visible_message(span_notice("[user] starts unbolting [src]."), span_notice("You start unbolting [src]."))
	if(!tool.use_tool(src, user, 3 SECONDS, volume = 50) || length(get_removable_parts()) || length(flat_equipment) || LAZYLEN(occupants))
		return
	// Built-in parts are rebuilt when the chassis is next set up.
	for(var/obj/item/mech_part/part as anything in get_parts())
		if(part.integrated)
			qdel(part)
	var/obj/item/mech_part/chassis/chassis = remove_part(body, drop_location())
	user.visible_message(span_notice("[user] unbolts [chassis]."), span_notice("You unbolt [chassis]."))
	qdel(src)

/obj/vehicle/sealed/mecha/modular/crowbar_act_secondary(mob/living/user, obj/item/tool)
	. = TRUE
	if(!parts_accessible())
		to_chat(user, span_warning("Open [src]'s maintenance panel first."))
		return
	if(LAZYLEN(occupants))
		to_chat(user, span_warning("[src] can't be worked on while it's occupied."))
		return
	// Label -> part or equipment.
	var/list/choices = list()
	for(var/hardpoint in hardpoints)
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		if(equip?.detachable)
			choices["[equip.name] ([hardpoint])"] = equip
	for(var/obj/item/mech_part/part as anything in get_removable_parts())
		choices["[part.side ? "[part.side] " : ""][part.name]"] = part
	choices += get_removable_subparts()
	if(!length(choices))
		to_chat(user, span_warning("There's nothing to remove. The chassis can't be removed from a built exosuit."))
		return
	var/obj/item/thing = modular_mech_pick(user, src, choices)
	var/atom/holder = thing?.loc
	if(!thing || !(holder == src || (holder in get_parts()) || (holder in flat_equipment)) || !user.modular_mech_can_reach(src))
		return
	user.visible_message(span_notice("[user] starts removing [thing] from [src]."), span_notice("You start removing [thing] from [src]."))
	if(!tool.use_tool(src, user, 3 SECONDS, volume = 50) || thing.loc != holder || LAZYLEN(occupants))
		return
	if(istype(thing, /obj/item/mech_part))
		remove_part(thing, drop_location())
	else if(istype(thing, /obj/item/mecha_parts/mecha_equipment))
		var/obj/item/mecha_parts/mecha_equipment/equip = thing
		equip.detach(drop_location())
	else if(istype(holder, /obj/item/mecha_parts/mecha_equipment/backup_battery))
		thing.forceMove(drop_location())
		thing.update_appearance()
	else
		// A sub-part inside one of the mech parts.
		var/obj/item/mech_part/part = holder
		thing.forceMove(drop_location())
		part.update_components()
		refresh_parts()
	user.put_in_hands(thing)
	user.visible_message(span_notice("[user] removes [thing] from [src]."), span_notice("You remove [thing] from [src]."))

/*
 * Wreckage: the parts survive (damaged) and can be pried out.
 * It's drawn as the exosuit's parts tipped over on their side and burnt black, with no
 * equipment, so it can't be mistaken for a working exosuit.
 */

/obj/structure/mecha_wreckage/modular
	name = "exosuit wreckage"
	icon = 'ntf_modular/icons/mecha/modular/mech_parts.dmi'
	icon_state = "backbone"
	pixel_x = -8
	appearance_flags = KEEP_TOGETHER
	// Not rebuilt in place like other wrecks: its parts are pried out and reused instead.
	is_repairable = FALSE

/// Draws the wreck from `mech`'s parts: toppled, charred, unpainted and stripped of equipment.
/obj/structure/mecha_wreckage/modular/proc/build_wreck_appearance(obj/vehicle/sealed/mecha/modular/mech)
	icon_state = ""
	dir = EAST
	cut_overlays()
	for(var/obj/item/mech_part/part as anything in list(mech.body, mech.head) + mech.get_leg_parts() + mech.get_arm_parts())
		var/image/part_image = part?.get_mech_image(painted = FALSE, broken = TRUE)
		if(part_image)
			add_overlay(part_image)
	if(!length(overlays))
		icon_state = "backbone"
	// Burnt black, keeping a little of the metal's shine.
	add_filter("wreck_char", 1, color_matrix_filter(list(0.3,0.27,0.25,0, 0.3,0.27,0.25,0, 0.3,0.27,0.25,0, 0,0,0,1, 0,0,0,0)))
	var/matrix/toppled = matrix()
	toppled.Turn(90)
	toppled.Translate(0, -10)
	transform = toppled

/// A broken frame: the exosuit falls apart into a wreck holding all of its parts and equipment.
/// The chassis comes out with its frame still broken (see chassis/deploy_chassis()).
/obj/vehicle/sealed/mecha/modular/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	var/obj/structure/mecha_wreckage/modular/wreck = new(loc)
	wreck.name = "[name] wreckage"
	wreck.desc = "The broken-apart remains of [src], lying on its side. Its parts could be pried out."
	wreck.build_wreck_appearance(src)
//	if(body)
//		body.frame_integrity = 0 // let's add proper wreck repair later
	// Equipment first: taking the parts off would drop it on the floor.
	for(var/obj/item/mecha_parts/mecha_equipment/equipment as anything in LAZYCOPY(flat_equipment))
		if(equipment.detachable)
			wreck.crowbar_salvage += equipment
			equipment.detach(wreck)
			equipment.activated = TRUE
		else
			equipment.detach(loc)
			qdel(equipment)
	for(var/obj/item/mech_part/part as anything in get_parts())
		if(part.integrated)
			qdel(part)
			continue
		remove_part(part, wreck)
		wreck.crowbar_salvage += part
	return ..()

/// Parts that can be taken off with a crowbar: everything but the chassis and its built-in parts.
/obj/vehicle/sealed/mecha/modular/proc/get_removable_parts()
	. = list()
	for(var/obj/item/mech_part/part as anything in get_parts())
		if(part != body && !part.integrated)
			. += part

/*
 * Fire and acid on the ground. NTF's mechs shrug both off; modular exosuits get their legs burnt
 * (the chassis, with no legs), at most once a second, through each part's fire or acid armour.
 */

/obj/vehicle/sealed/mecha/modular/fire_act(burn_level)
	. = ..()
	if(burn_level <= 0 || TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_GROUND_FIRE))
		return
	TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_GROUND_FIRE, 1 SECONDS)
	burn_from_below(burn_level * MECH_GROUND_FIRE_DAMAGE_MULT, FIRE)

/obj/vehicle/sealed/mecha/modular/acid_spray_act(mob/living/carbon/xenomorph/xeno, skip_cooldown)
	if(!skip_cooldown && TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_GROUND_ACID))
		return TRUE
	TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_GROUND_ACID, 1 SECONDS)
	burn_from_below(xeno.xeno_caste.acid_spray_structure_damage * MECH_GROUND_ACID_DAMAGE_MULT, ACID)
	return TRUE

/// `amount` of burn damage, through `armor_type`, shared between the legs, or the chassis if it
/// has none. Returns the damage done.
/obj/vehicle/sealed/mecha/modular/proc/burn_from_below(amount, armor_type)
	if(amount <= 0 || (resistance_flags & INDESTRUCTIBLE) || obj_integrity <= 0)
		return 0
	var/list/legs = get_leg_parts()
	if(!length(legs))
		return take_damage(amount, BURN, armor_type)
	. = 0
	for(var/obj/item/mech_part/legs/leg as anything in legs)
		. += take_limb_damage(leg, amount / length(legs), BURN, armor_type, FALSE)

// Xeno slashes land on the part the xeno aims at, as a person's blows do.
/obj/vehicle/sealed/mecha/modular/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(xeno_attacker.a_intent == INTENT_GRAB && xeno_grab(xeno_attacker))
		return TRUE
	pending_hit_zone = xeno_attacker.zone_selected
	. = ..()
	pending_hit_zone = null

