/*
 * Body sections of a powered frame: torso, arms and legs.
 *
 * A section's plating is the jaeger plate in its slot (chest, shoulder or knee).
 * Plating:
 * - soaks hits up to a damage threshold, after armor, and loses integrity for it,
 * - soaks no fire or acid, which wear it by the whole hit rather than what gets past its armor,
 * - keeps its normal rating until broken, then loses half the plating on that section,
 * - misbehaves when badly damaged (power_frame_effects.dm, power_frame_terrain.dm).
 * A bare section (no plate fitted) has nothing to soak or wear out.
 *
 * A plate keeps its damage when taken off. Weld a loose plate to repair it, or nanopaste the frame.
 */

/// Xeno slash soak: the share of a plate's melee rating it takes off a xeno's melee hits, whose claws
/// rend it. Everyone else's use POWER_ARMOR_FLAT_FACTOR (0.4). 0 soaks nothing. Admins can change it mid-round.
GLOBAL_VAR_INIT(power_armor_xeno_slash_soak, 0.1)
/// The same for Super-Heavy plates.
GLOBAL_VAR_INIT(power_armor_xeno_slash_soak_superheavy, 0.15)
/// Stamina damage from a xeno's melee hit that the plates stop completely.
GLOBAL_VAR_INIT(power_armor_blocked_slash_stamina, 5)

/obj/item/armor_module/armor
	/// Plating integrity on a powered frame. Null means undamaged.
	var/pa_integrity

/datum/armor/proc/power_plate_integrity(scale = 1)
	return min(POWER_ARMOR_MAX_INTEGRITY, 40 + round(getRating(BULLET) * scale, 1) * 3)

/obj/item/armor_module/armor/proc/pa_max_integrity()
	return soft_armor.power_plate_integrity()

/// The armor that decides how big a hit the plate soaks.
/obj/item/armor_module/armor/proc/pa_armor()
	return soft_armor

/// Share of its melee rating the plate takes off a xeno's melee hits.
/obj/item/armor_module/armor/proc/xeno_slash_soak()
	return GLOB.power_armor_xeno_slash_soak

/obj/item/armor_module/armor/chest/marine/vsd_hardsuit/xeno_slash_soak()
	return GLOB.power_armor_xeno_slash_soak_superheavy

/obj/item/armor_module/armor/arms/marine/vsd_hardsuit/xeno_slash_soak()
	return GLOB.power_armor_xeno_slash_soak_superheavy

/obj/item/armor_module/armor/legs/marine/vsd_hardsuit/xeno_slash_soak()
	return GLOB.power_armor_xeno_slash_soak_superheavy

/obj/item/armor_module/armor/proc/pa_current_integrity()
	return isnull(pa_integrity) ? pa_max_integrity() : pa_integrity

/obj/item/armor_module/armor/examine(mob/user)
	. = ..()
	if(!isnull(pa_integrity) && pa_integrity < pa_max_integrity())
		. += span_warning("Its plating is at [round(100 * pa_integrity / pa_max_integrity())]%. Weld it to repair it.")

/obj/item/armor_module/armor/attackby(obj/item/I, mob/user, params)
	if(!iswelder(I) || isnull(pa_integrity) || pa_integrity >= pa_max_integrity())
		return ..()
	var/obj/item/tool/weldingtool/welder = I
	if(!welder.isOn())
		balloon_alert(user, "turn it on")
		return TRUE
	if(parent)
		balloon_alert(user, "take it off first")
		return TRUE
	user.visible_message(span_notice("[user] starts welding [src]."), span_notice("You start welding [src]."))
	while(pa_integrity < pa_max_integrity())
		playsound(src, 'sound/items/welder2.ogg', 25, TRUE)
		if(!do_after(user, 3 SECONDS, TRUE, src, BUSY_ICON_BUILD) || parent || isnull(pa_integrity) || QDELETED(welder) || !welder.remove_fuel(2, user))
			break
		pa_integrity = min(pa_max_integrity(), pa_integrity + pa_max_integrity() * 0.35)
	if(pa_integrity >= pa_max_integrity())
		pa_integrity = null
		user.visible_message(span_notice("[user] finishes welding [src]."), span_notice("You finish welding [src]."))
	return TRUE

/datum/power_section
	/// POWER_ARMOR_TORSO, _ARMS or _LEGS.
	var/name
	var/datum/power_frame/frame
	/// The limbs (body_part flags) it covers.
	var/covered_parts
	/// The jaeger attachment slot its plate goes in.
	var/plate_slot
	/// The plate fitted, if any.
	var/obj/item/armor_module/armor/plate
	var/integrity = 0
	var/max_integrity = 0
	/// The armor penalty for wear currently on the wearer's limbs.
	var/datum/armor/applied_penalty

/datum/power_section/New(datum/power_frame/new_frame, new_name, new_parts, new_slot)
	. = ..()
	frame = new_frame
	name = new_name
	covered_parts = new_parts
	plate_slot = new_slot

/datum/power_section/Destroy()
	remove_penalty()
	store_to_plate()
	plate = null
	frame = null
	return ..()

/datum/power_section/proc/has_plating()
	return !!plate

/datum/power_section/proc/integrity_fraction()
	if(!has_plating() || !max_integrity)
		return 1
	return clamp(integrity / max_integrity, 0, 1)

/datum/power_section/proc/is_broken()
	return has_plating() && integrity <= 0

/datum/power_section/proc/is_damaged()
	return has_plating() && integrity_fraction() < POWER_ARMOR_MODULE_DAMAGED

/datum/power_section/proc/needs_repair()
	return has_plating() && integrity < max_integrity

/// Picks up a newly fitted plate, or lets go of a removed one.
/datum/power_section/proc/refresh()
	var/obj/item/armor_module/armor/fitted = frame.suit.attachments_by_slot[plate_slot]
	if(!istype(fitted))
		fitted = null
	if(fitted == plate)
		return
	remove_penalty()
	store_to_plate()
	plate = fitted
	if(plate)
		max_integrity = plate.pa_max_integrity()
		integrity = plate.pa_current_integrity()
	else
		max_integrity = 0
		integrity = 0

/// Writes the current integrity back to the plate, so it keeps its damage when taken off.
/datum/power_section/proc/store_to_plate()
	if(!plate)
		return
	plate.pa_integrity = integrity >= max_integrity ? null : integrity

/datum/power_section/proc/is_xeno_attacker(atom/attacker)
	return isxeno(attacker) || isfacehugger(attacker)

/// Flat protection is independent of hit size and remaining integrity until the plate breaks.
/datum/power_section/proc/get_threshold(armor_type, atom/attacker)
	if(!has_plating() || is_broken())
		return 0
	if(!(armor_type in list(BULLET, LASER, MELEE, BOMB, ENERGY)))
		return 0
	var/datum/armor/plating = plate.pa_armor()
	var/factor = POWER_ARMOR_FLAT_FACTOR
	if(armor_type == MELEE && is_xeno_attacker(attacker))
		factor = plate.xeno_slash_soak()
	return clamp(plating.getRating(armor_type) * factor, 0, POWER_ARMOR_MAX_REDUCTION)

/// Armor and penetration have already been resolved. Never apply the percentage twice.
/// Fire and acid use raw damage. Explosions wear each section once in ex_act.
/datum/power_section/proc/absorb(damage, armor_type, raw_damage = damage, atom/attacker)
	. = max(0, damage)
	if(!has_plating() || is_broken())
		return
	. = max(0, damage - get_threshold(armor_type, attacker))
	if(armor_type != BOMB || !frame.resolving_blast)
		take_damage((armor_type == FIRE || armor_type == ACID ? raw_damage : damage) * POWER_ARMOR_WEAR_RATE)

/datum/power_section/proc/take_damage(amount)
	if(amount <= 0 || !has_plating() || is_broken())
		return
	var/was_damaged = is_damaged()
	integrity = max(0, integrity - amount)
	store_to_plate()
	if(is_broken() && frame.wearer)
		apply_penalty()
	frame.on_section_damaged(src, was_damaged)

/datum/power_section/proc/repair(amount)
	if(!has_plating())
		return
	integrity = min(max_integrity, integrity + amount)
	store_to_plate()
	if(frame.wearer)
		apply_penalty()
	frame.update_effects()

/// Limit stacked bullet and laser protection, and lower fire and acid protection for the gaps
/// between plates (a Mimir seals them against acid). A broken section also loses half the combined Jaeger plating. Other clothing is unaffected.
/datum/power_section/proc/apply_penalty()
	remove_penalty()
	var/datum/armor/ratings = frame.suit.soft_armor
	var/bullet = min(0, POWER_ARMOR_BALLISTIC_CAP - ratings.getRating(BULLET))
	var/laser = min(0, POWER_ARMOR_BALLISTIC_CAP - ratings.getRating(LASER))
	applied_penalty = getArmor(bullet = bullet, laser = laser)
	if(is_broken())
		var/datum/armor/basis = getArmor()
		for(var/key in frame.sections)
			var/datum/power_section/other = frame.sections[key]
			if(other.plate)
				basis = basis.attachArmor(other.plate.soft_armor)
		applied_penalty = applied_penalty.attachArmor(basis.scaleAllRatings(POWER_ARMOR_BROKEN_FRACTION - 1))
	// Of whatever fire and acid armor is left.
	var/fire = ratings.getRating(FIRE) + applied_penalty.getRating(FIRE)
	var/acid = ratings.getRating(ACID) + applied_penalty.getRating(ACID)
	var/sealed_acid = acid * POWER_ARMOR_GAP_FACTOR
	if(istype(frame.suit.attachments_by_slot[ATTACHMENT_SLOT_MODULE], /obj/item/armor_module/module/mimir_environment_protection))
		sealed_acid = min(acid - POWER_ARMOR_FRAME_RATING, POWER_ARMOR_SEALED_ACID_CAP) // As if it weren't powered.
	applied_penalty = applied_penalty.modifyRating(fire = round(fire * (POWER_ARMOR_GAP_FACTOR - 1), 1), acid = round(sealed_acid - acid, 1))
	for(var/datum/limb/limb AS in frame.wearer.limbs)
		if(limb.body_part & covered_parts)
			limb.add_limb_soft_armor(applied_penalty)

/datum/power_section/proc/remove_penalty()
	if(frame.wearer && applied_penalty)
		for(var/datum/limb/limb AS in frame.wearer.limbs)
			if(limb.body_part & covered_parts)
				limb.remove_limb_soft_armor(applied_penalty)
	applied_penalty = null
