/*
 * Body sections of a powered frame: torso, arms and legs.
 *
 * A section's plating is the jaeger plate in its slot (chest, shoulder or knee), or built in on the
 * Jaeger Mk.II. Plating:
 * - soaks hits up to a damage threshold, after armor, and loses integrity for it,
 * - protects less as it wears: a penalty comes off the armor of the limbs it covers,
 * - misbehaves when badly damaged (power_frame_effects.dm, power_frame_terrain.dm).
 * A bare section (no plate fitted) has nothing to soak or wear out.
 *
 * A plate keeps its damage when taken off. Weld a loose plate to repair it, or nanopaste the frame.
 */

/// Share of a plate's armor rating that becomes its damage threshold, at full integrity.
#define POWER_SECTION_THRESHOLD_FACTOR 0.15

/obj/item/armor_module/armor
	/// Plating integrity on a powered frame. Null means undamaged.
	var/pa_integrity

/// Integrity of this plate as power armor plating.
/obj/item/armor_module/armor/proc/pa_max_integrity()
	return round(40 + soft_armor.getRating(BULLET) * 3)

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
		if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_BUILD) || !welder.remove_fuel(2, user))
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
	/// Built-in plating's armor (Jaeger Mk.II), already scaled for this section. Null for plate frames.
	var/datum/armor/built_in_armor
	var/integrity = 0
	var/max_integrity = 0
	/// The armor penalty for wear currently on the wearer's limbs.
	var/datum/armor/applied_penalty
	var/mob/living/carbon/human/penalized_mob
	var/applied_step = -1

/datum/power_section/New(datum/power_frame/new_frame, new_name, new_parts, new_slot, datum/armor/built_in, built_in_scale)
	. = ..()
	frame = new_frame
	name = new_name
	covered_parts = new_parts
	plate_slot = new_slot
	if(built_in)
		built_in_armor = built_in.scaleAllRatings(built_in_scale, 1)
		max_integrity = round(40 + built_in_armor.getRating(BULLET) * 3)
		integrity = max_integrity

/datum/power_section/Destroy()
	remove_penalty()
	store_to_plate()
	plate = null
	frame = null
	return ..()

/datum/power_section/proc/has_plating()
	return plate || built_in_armor

/// The armor the plating is rated for, for the threshold and the wear penalty.
/datum/power_section/proc/get_basis()
	if(plate)
		return plate.soft_armor
	return built_in_armor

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
	else if(!built_in_armor)
		max_integrity = 0
		integrity = 0
	if(frame.wearer)
		apply_penalty(frame.wearer)

/// Writes the current integrity back to the plate, so it keeps its damage when taken off.
/datum/power_section/proc/store_to_plate()
	if(!plate)
		return
	plate.pa_integrity = integrity >= max_integrity ? null : integrity

/// Damage soaked per hit: the threshold, scaled down as the plating wears.
/datum/power_section/proc/get_threshold(armor_type)
	if(!has_plating() || is_broken())
		return 0
	var/datum/armor/basis = get_basis()
	return basis.getRating(armor_type) * POWER_SECTION_THRESHOLD_FACTOR * integrity_fraction()

/// Soaks `damage` (already through armor). Returns what's left to hurt the wearer.
/datum/power_section/proc/absorb(damage, armor_type)
	if(damage <= 0)
		return 0
	if(!has_plating())
		return damage
	var/soaked = min(damage, get_threshold(armor_type))
	take_damage(damage)
	return damage - soaked

/datum/power_section/proc/take_damage(amount)
	if(amount <= 0 || !has_plating() || is_broken())
		return
	var/was_damaged = is_damaged()
	integrity = max(0, integrity - amount)
	store_to_plate()
	refresh_penalty()
	frame.on_section_damaged(src, was_damaged)

/datum/power_section/proc/repair(amount)
	if(!has_plating())
		return
	integrity = min(max_integrity, integrity + amount)
	store_to_plate()
	refresh_penalty()
	frame.update_effects()

// Wear: worn plating protects less. The lost share comes off the limbs this section covers.

/// Integrity rounded down to tenths, so the penalty isn't rebuilt on every hit.
/datum/power_section/proc/integrity_step()
	if(!has_plating())
		return 1
	if(is_broken())
		return 0
	return max(0.1, FLOOR(integrity_fraction() * 10, 1) * 0.1)

/// Share of the plating's armor still working: down to 40% when nearly wrecked, 15% wrecked.
/datum/power_section/proc/armor_multiplier(step)
	if(step <= 0)
		return 0.15
	return 0.4 + 0.6 * step

/datum/power_section/proc/apply_penalty(mob/living/carbon/human/target)
	remove_penalty()
	penalized_mob = target
	applied_step = integrity_step()
	var/datum/armor/basis = get_basis()
	if(!basis || applied_step >= 1)
		return
	applied_penalty = basis.scaleAllRatings(-(1 - armor_multiplier(applied_step)), 1)
	for(var/datum/limb/limb AS in target.limbs)
		if(limb.body_part & covered_parts)
			limb.add_limb_soft_armor(applied_penalty)

/datum/power_section/proc/remove_penalty()
	if(penalized_mob && applied_penalty)
		for(var/datum/limb/limb AS in penalized_mob.limbs)
			if(limb.body_part & covered_parts)
				limb.remove_limb_soft_armor(applied_penalty)
	applied_penalty = null
	penalized_mob = null
	applied_step = -1

/datum/power_section/proc/refresh_penalty()
	if(!frame.wearer || applied_step == integrity_step())
		return
	apply_penalty(frame.wearer)

#undef POWER_SECTION_THRESHOLD_FACTOR
