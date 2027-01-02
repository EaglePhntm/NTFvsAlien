/*
 * Shots going through walls.
 *
 * There is only ever one lot of damage. The wall takes its share out of the shot, and whatever is left flies on, so a
 * 40 damage round which loses 30 to the wall does 10 to whoever is behind it.
 *
 * How much gets through is the shot's penetration compared to the panel's armour: against 60 armour, 30 penetration gets half
 * of the damage in.
 */

/// What the panel's armour is worth at the moment. It wears down to half with damage, and a wreck only has its plate left.
/obj/structure/realspace/wall/proc/get_panel_armour(armour_type)
	. = broken ? 0 : soft_armor.getRating(armour_type) * (0.5 + 0.5 * obj_integrity / max_integrity)
	if(plate)
		. += plate.armour

/obj/structure/realspace/wall/windshield/get_panel_armour(armour_type)
	. = ..()
	if(shuttered && !broken)
		. += 25

/datum/ammo
	/// This counts as an explosive, but really is made to go through armour
	var/is_penetrator = FALSE

/datum/ammo/rocket/ap
	is_penetrator = TRUE

/datum/ammo/rocket/recoilless/heat
	is_penetrator = TRUE

/datum/ammo/rocket/atgun_shell/apcr
	is_penetrator = TRUE

/datum/ammo/rocket/icc_lowvel_heat
	is_penetrator = TRUE

/**
 * Lets a shot through if it's strong enough, minus what it loses to the wall. Returns whether it got through.
 * One that doesn't is stopped, and hits the wall like it would any other object.
 */
/obj/structure/realspace/wall/proc/try_pierce(atom/movable/projectile/proj)
	// Anything can go through the holes in a wreck, except for what goes off when it hits something
	if(!proj.ammo.is_penetrator && (proj.ammo.armor_type == BOMB || (!broken && !(proj.ammo.ammo_behavior_flags & AMMO_BALLISTIC))))
		return FALSE
	var/armour = get_panel_armour(proj.ammo.armor_type)
	var/share = broken ? REALSPACE_WRECK_PIERCE : REALSPACE_MAX_PIERCE
	if(armour > 0)
		share = clamp(proj.penetration / armour, 0, share)
	var/remaining = proj.damage * share
	if(!remaining || (armour > 0 && remaining < REALSPACE_MIN_PIERCE))
		return FALSE
	var/absorbed = proj.damage - remaining
	proj.hit_atoms += src
	overwhelmed = proj.damage >= REALSPACE_OVERWHELMING // even if most of it isn't meant for us
	proj.penetration *= share
	proj.sundering *= share
	proj.damage = remaining
	visible_message(span_danger("\The [proj] goes through [src]!"), visible_message_flags = COMBAT_MESSAGE)
	play_impact('sound/effects/metalhit.ogg', 15)
	take_damage(absorbed, BRUTE, null, FALSE, REVERSE_DIR(proj.dir), 0, isliving(proj.firer) ? proj.firer : null)
	overwhelmed = FALSE
	if(broken && !isnull(proj.fired_from_place) && loc && GLOB.fake_z_rooms[loc] == vehicle)
		show_shot()
	return TRUE

/// Ends a shot which would otherwise carry on with all of its damage after hitting something
/atom/movable/projectile/proc/spend_in_realspace_vehicle()
	damage = 0
	proj_max_range = min(proj_max_range, distance_travelled)

/obj/structure/realspace/do_projectile_hit(atom/movable/projectile/proj)
	var/old_struck_from = GLOB.realspace_struck_from
	var/old_struck = GLOB.realspace_struck
	var/old_penetration = GLOB.realspace_struck_penetration
	GLOB.realspace_struck_from = get_struck_side(proj)
	GLOB.realspace_struck = (GLOB.realspace_struck_from && !broken) ? vehicle : null
	GLOB.realspace_struck_penetration = GLOB.realspace_struck_from ? proj.penetration : 0
	GLOB.fake_z_impact = max(get_fake_z(src), FAKE_Z_GROUND)
	var/datum/realspace_vehicle/hit = outside ? vehicle : null // it may not be ours anymore afterwards
	if(hit)
		hit.hull_noise = TRUE
	. = ..()
	if(hit)
		hit.hull_noise = FALSE
	GLOB.realspace_struck_from = old_struck_from
	GLOB.realspace_struck = old_struck
	GLOB.realspace_struck_penetration = old_penetration
	GLOB.fake_z_impact = FAKE_Z_GROUND
	proj.spend_in_realspace_vehicle()

/mob/living/do_projectile_hit(atom/movable/projectile/proj)
	var/riding = HAS_TRAIT(src, TRAIT_REALSPACE_RIDER) // being hit can throw them out
	GLOB.fake_z_impact = max(get_fake_z(src), FAKE_Z_GROUND)
	. = ..()
	GLOB.fake_z_impact = FAKE_Z_GROUND
	if(riding)
		proj.spend_in_realspace_vehicle()

/// Heavy rounds throw people, and somebody aboard hitting the wall they're behind anyway shouldn't add to what it did
/obj/structure/realspace/wall/hitby(atom/movable/AM, speed = 5)
	if(isliving(AM) && HAS_TRAIT(AM, TRAIT_REALSPACE_RIDER))
		visible_message(span_warning("[AM] is thrown against [src]."), visible_message_flags = COMBAT_MESSAGE)
		return TRUE
	return ..()

// ---- Bolt-on armour ----

/obj/item/realspace_plate
	name = "steel armour plate"
	desc = "A plate which can be bolted onto the wall of a vehicle. It takes the damage for it until it breaks."
	icon = 'icons/obj/stack_objects.dmi'
	icon_state = "sheet-plasteel"
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 300
	/// Added to that of the wall
	var/armour = 15

/obj/item/realspace_plate/ceramic
	name = "ceramic armour plate"
	desc = "A plate which can be bolted onto the wall of a vehicle. It stops heavier shots than steel, but doesn't last as long."
	color = "#d8d0c0"
	max_integrity = 160
	armour = 30

/obj/structure/realspace/wall/examine(mob/user)
	. = ..()
	if(plate)
		. += span_notice("It has \a [plate] bolted onto it, at [round(plate.obj_integrity / plate.max_integrity * 100)]%. A crowbar gets it off.")

/obj/structure/realspace/wall
	/// Being hit by something strong enough to finish off a wreck
	var/overwhelmed = FALSE

/// There isn't much left of a wreck to hit
/obj/structure/realspace/wall/proc/soften_damage(damage_amount, armor_type)
	if(!broken || overwhelmed || armor_type == BOMB || damage_amount >= REALSPACE_OVERWHELMING)
		return damage_amount
	return damage_amount * REALSPACE_WRECK_DAMAGE

/obj/structure/realspace/wall/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	if(!plate || damage_amount <= 0)
		return ..(soften_damage(damage_amount, armor_type), damage_type, armor_type, effects, attack_dir, armour_penetration, blame_mob)
	var/soaked = min(damage_amount, plate.obj_integrity)
	plate.obj_integrity -= soaked
	if(plate.obj_integrity <= 0)
		visible_message(span_danger("\The [plate] on [src] shatters!"))
		QDEL_NULL(plate)
	if(damage_amount <= soaked)
		if(effects)
			play_attack_sound(damage_amount, damage_type, armor_type)
		return 0
	return ..(soften_damage(damage_amount - soaked, armor_type), damage_type, armor_type, effects, attack_dir, armour_penetration, blame_mob)

/obj/structure/realspace/wall/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/realspace_plate) || user.a_intent == INTENT_HARM)
		return ..()
	if(plate)
		balloon_alert(user, "already has a plate")
		return TRUE
	if(!vehicle || vehicle.speed)
		balloon_alert(user, "can't do that now")
		return TRUE
	balloon_alert_to_viewers("bolting on...")
	if(!do_after(user, 5 SECONDS, TRUE, src, BUSY_ICON_BUILD) || plate || !user.transferItemToLoc(I, src))
		return TRUE
	plate = I
	playsound(src, 'sound/items/ratchet.ogg', 25, TRUE)
	return TRUE

/obj/structure/realspace/wall/crowbar_act(mob/living/user, obj/item/I)
	if(!plate)
		return FALSE
	balloon_alert_to_viewers("prying plate off...")
	if(I.use_tool(src, user, 4 SECONDS, 0, 25, null, BUSY_ICON_BUILD) && plate)
		plate.forceMove(get_turf(user))
		plate = null
	return TRUE

// ---- Things built into the wall ----

/// Something built into this wall which can be worked on through it
/obj/structure/realspace/wall/proc/get_built_in(damaged_only)
	if(!vehicle)
		return
	for(var/obj/structure/realspace/part/part in loc)
		if(part.built_in && part.vehicle == vehicle && part.get_side_name() == get_side_name() && (!damaged_only || part.obj_integrity < part.max_integrity))
			return part

/// With nothing left to weld on the wall, a welder goes on to what's in it
/obj/structure/realspace/wall/welder_act(mob/living/user, obj/item/I)
	if(obj_integrity >= max_integrity)
		var/obj/structure/realspace/part/part = get_built_in(TRUE)
		if(part)
			return part.welder_act(user, I)
	return ..()

/// The instruments are part of the wall in some vehicles
/obj/structure/realspace/wall/attack_hand(mob/living/user)
	. = ..()
	if(. || !vehicle?.footprint[user.loc] || !isnull(vehicle.underneath[user]))
		return
	for(var/obj/structure/realspace/part/camera_console/console in loc)
		if(console.built_in && console.vehicle == vehicle && console.get_side_name() == get_side_name())
			return console.attack_hand(user)

/obj/structure/realspace/wall/wrench_act(mob/living/user, obj/item/I)
	var/list/parts = list()
	for(var/obj/structure/realspace/part/part in loc)
		if(vehicle && part.built_in && part.vehicle == vehicle && part.get_side_name() == get_side_name())
			parts += part
	if(!length(parts))
		return ..()
	var/obj/structure/realspace/part/chosen = parts[1]
	if(length(parts) > 1)
		chosen = tgui_input_list(user, "What do you want to unbolt?", name, parts)
	if(chosen?.vehicle && user.Adjacent(src) && user.get_active_held_item() == I)
		chosen.wrench_act(user, I)
	return TRUE
