/**
 * # Modular exosuit part
 *
 * The four big pieces a modular exosuit is assembled from: chassis, arms, legs and sensors.
 * Parts are real items with their own health, stats and internal sub-parts. They stay inside the
 * exosuit once built, so they can be swapped, repaired and salvaged.
 *
 * Design reference: Baystation12 code/modules/mechs/components. No Bay code is used.
 */
/obj/item/mech_part
	name = "exosuit part"
	icon = 'ntf_modular/icons/mecha/modular/mech_parts_held.dmi'
	w_class = WEIGHT_CLASS_HUGE
	atom_flags = CONDUCT
	gender = PLURAL
	color = MECH_COLOR_GUNMETAL

	/// Icon used when drawn on an exosuit.
	var/on_mech_icon = 'ntf_modular/icons/mecha/modular/mech_parts.dmi'
	/// State drawn on an exosuit, if it isn't icon_state (single arms). Painted through
	/// "[icon_state]_mask" from mech_parts.dmi when on_mech_icon has no mask of its own.
	var/on_mech_state
	/// Short description used in the exosuit's examine text.
	var/exosuit_desc_string
	/// Physical damage taken.
	var/brute_damage = 0
	/// Electrical and heat damage taken.
	var/burn_damage = 0
	/// Damage at which the part is wrecked.
	var/max_damage = 60
	/// One of the MECH_PART_* damage states.
	var/damage_state = MECH_PART_UNDAMAGED
	/// Hardpoints this part gives to the exosuit.
	var/list/has_hardpoints = list()
	/// Decal icon_state from mech_decals.dmi, or null.
	var/decal
	/// Power drained per second while the exosuit is powered on.
	var/power_use = 0
	/// The exosuit this part is installed in.
	var/obj/vehicle/sealed/mecha/modular/owner
	/// Arms and legs: TRUE for a pair (or two-in-one legs like quadlegs and tracks), which fills
	/// both sides of the exosuit. FALSE for a single arm or leg, which fills one side.
	var/paired = TRUE
	/// Single arms and legs: the side it's fitted on (MECH_SIDE_*), or null when not fitted.
	var/side
	/// Damage taken while already wrecked. Enough of it blows the part off (MECH_LIMB_SEVER_FRACTION).
	var/sever_damage = 0
	/// Built into the chassis: can't be taken off, shot off or salvaged; goes with the chassis.
	var/integrated = FALSE
	/// This part's own armour. Every hit goes through the armour of the part it lands on. Heavier
	/// parts are better armoured.
	var/list/part_armor = list(MELEE = 20, BULLET = 15, LASER = 10, ENERGY = 10, BOMB = 10)
	/// Cached armour datum for part_armor.
	var/datum/armor/part_armor_datum

/obj/item/mech_part/Destroy()
	owner?.part_destroyed(src)
	owner = null
	return ..()

/obj/item/mech_part/examine(mob/user)
	. = ..()
	. += span_notice("It is [get_damage_string()].")
	. += span_notice("Armour: [get_armor_summary()].")
	var/list/missing = get_missing_parts()
	if(length(missing))
		. += span_warning("It is missing [english_list(missing)]. It can still be fitted, but won't do everything until it has them.")
	else
		. += span_notice("It is ready for installation.")
	if(!paired)
		. += span_notice("It can go on either side of an exosuit. Aim at the side you want when fitting it.")

/// This part's armour as an armour datum. Fire, acid and bio protection come from the exosuit itself.
/obj/item/mech_part/proc/get_part_armor()
	if(!part_armor_datum)
		var/list/full = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 100)
		for(var/armor_type in part_armor)
			full[armor_type] = part_armor[armor_type]
		part_armor_datum = getArmor(arglist(full))
	return part_armor_datum

/// "melee 40, bullet 40, laser 30, energy 10, explosive 30".
/obj/item/mech_part/proc/get_armor_summary()
	var/datum/armor/rating = get_part_armor()
	return "melee [rating.getRating(MELEE)], bullet [rating.getRating(BULLET)], laser [rating.getRating(LASER)], energy [rating.getRating(ENERGY)], explosive [rating.getRating(BOMB)]"

/// Hardpoints this part gives the exosuit as currently fitted.
/obj/item/mech_part/proc/get_hardpoints()
	return has_hardpoints

/// Line for the exosuit's examine text.
/obj/item/mech_part/proc/get_exosuit_desc()
	var/line = exosuit_desc_string || name
	return side ? "[line] on the [side]" : line

/// Builds the part with all of its sub-parts. Used by premade exosuits.
/obj/item/mech_part/proc/prebuild()
	return

/// Returns a list of names of sub-parts this part still needs before it can be installed.
/obj/item/mech_part/proc/get_missing_parts()
	return list()

/// TRUE if this part has everything it needs to go on an exosuit.
/obj/item/mech_part/proc/ready_to_install()
	return !length(get_missing_parts())

/// Re-finds sub-parts after contents change.
/obj/item/mech_part/proc/update_components()
	return

/obj/item/mech_part/proc/get_total_damage()
	return min(brute_damage + burn_damage, max_damage)

/// TRUE if the part is too damaged to work.
/obj/item/mech_part/proc/is_wrecked()
	return damage_state >= MECH_PART_WRECKED

/**
 * Applies damage to this part.
 *
 * Returns the damage that did not fit because the part was already at max damage.
 */
/obj/item/mech_part/proc/take_part_damage(amount, damage_type = BRUTE)
	if(amount <= 0)
		return 0
	var/room = max_damage - get_total_damage()
	var/absorbed = min(room, amount)
	if(damage_type == BURN)
		burn_damage += absorbed
	else
		brute_damage += absorbed
	update_health()
	return amount - absorbed

/// Repairs damage of one type. Returns the amount repaired.
/obj/item/mech_part/proc/repair_part_damage(amount, damage_type = BRUTE)
	if(amount <= 0)
		return 0
	. = 0
	if(damage_type == BURN)
		. = min(burn_damage, amount)
		burn_damage -= .
	else
		. = min(brute_damage, amount)
		brute_damage -= .
	update_health()

/obj/item/mech_part/proc/update_health()
	var/prev_state = damage_state
	var/ratio = max_damage ? get_total_damage() / max_damage : 1
	if(ratio >= 1)
		damage_state = MECH_PART_WRECKED
	else
		damage_state = clamp(round(ratio * 4) + 1, MECH_PART_UNDAMAGED, MECH_PART_DAMAGED_BAD)
		sever_damage = 0 // Repaired: no longer hanging on by a thread.

	if(damage_state == prev_state)
		return
	if(damage_state > prev_state)
		if(damage_state == MECH_PART_DAMAGED_BAD)
			playsound(src, 'sound/machines/warning-buzzer.ogg', 40, TRUE)
		else if(damage_state == MECH_PART_WRECKED)
			playsound(src, 'sound/mecha/critdestr.ogg', 50)
	owner?.part_state_changed(src, prev_state)

/obj/item/mech_part/proc/get_damage_string()
	switch(damage_state)
		if(MECH_PART_UNDAMAGED)
			return "undamaged"
		if(MECH_PART_DAMAGED)
			return "damaged"
		if(MECH_PART_DAMAGED_BAD)
			return "badly damaged"
	return "wrecked"

/// Integrity as a whole-number percentage.
/obj/item/mech_part/proc/get_integrity_percent()
	if(!max_damage)
		return 0
	return round(100 * (max_damage - get_total_damage()) / max_damage)

/// Lines for diagnostics readouts.
/obj/item/mech_part/proc/get_diagnostics()
	return list("[capitalize(name)]: [get_integrity_percent()]% ([get_damage_string()])", " - Armour: [get_armor_summary()]")

/// Installs a sub-part from a user's hand. Returns TRUE on success.
/obj/item/mech_part/proc/install_subpart(obj/item/thing, mob/user)
	if(user && !user.transferItemToLoc(thing, src))
		return FALSE
	if(!user)
		thing.forceMove(src)
	user?.visible_message(span_notice("[user] installs [thing] in [src]."), span_notice("You install [thing] in [src]."))
	update_components()
	owner?.refresh_parts()
	return TRUE

/// Sub-parts that can be pried out with a screwdriver.
/obj/item/mech_part/proc/get_removable_subparts()
	var/list/removable = list()
	for(var/obj/item/thing in contents)
		removable += thing
	return removable

/obj/item/mech_part/screwdriver_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(owner && !owner.parts_accessible())
		to_chat(user, span_warning("Open [owner]'s maintenance panel first."))
		return
	var/list/removable = get_removable_subparts()
	if(!length(removable))
		to_chat(user, span_warning("There is nothing to remove from [src]."))
		return
	var/obj/item/removed = length(removable) == 1 ? removable[1] : modular_mech_pick(user, src, removable)
	if(!removed || !(removed in contents) || !user.modular_mech_can_reach(src))
		return
	tool.play_tool_sound(src)
	removed.forceMove(drop_location())
	user.put_in_hands(removed)
	user.visible_message(span_notice("[user] removes [removed] from [src]."), span_notice("You remove [removed] from [src]."))
	update_components()
	owner?.refresh_parts()

/obj/item/mech_part/welder_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(!brute_damage)
		to_chat(user, span_notice("[src] has no damage to weld."))
		return
	if(!tool.tool_start_check(user, amount = 1))
		return
	user.visible_message(span_notice("[user] begins welding the damage on [src]."), span_notice("You begin welding the damage on [src]."))
	if(!tool.use_tool(src, user, 2 SECONDS, amount = 1, volume = 50))
		return
	repair_part_damage(15, BRUTE)
	to_chat(user, span_notice("You mend some of the damage to [src]."))

/obj/item/mech_part/attackby(obj/item/tool, mob/user, params)
	if(istype(tool, /obj/item/stack/cable_coil))
		repair_wiring(tool, user)
		return TRUE
	if(try_install_subpart(tool, user))
		return TRUE
	return ..()

/// Override to accept sub-parts. Returns TRUE if the item was handled.
/obj/item/mech_part/proc/try_install_subpart(obj/item/thing, mob/user)
	return FALSE

/obj/item/mech_part/proc/repair_wiring(obj/item/stack/cable_coil/coil, mob/user)
	if(!burn_damage)
		to_chat(user, span_notice("[src]'s wiring doesn't need replacing."))
		return
	if(coil.get_amount() < 3)
		to_chat(user, span_warning("You need at least 3 lengths of cable to rewire [src]."))
		return
	user.visible_message(span_notice("[user] begins replacing the wiring of [src]."), span_notice("You begin replacing the wiring of [src]."))
	if(!do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_GENERIC) || !burn_damage)
		return
	if(QDELETED(coil) || !coil.use(3))
		return
	repair_part_damage(25, BURN)
	playsound(src, 'sound/items/deconstruct.ogg', 25, TRUE)
	to_chat(user, span_notice("You replace some of [src]'s wiring."))

/obj/item/mech_part/emp_act(severity)
	. = ..()
	take_part_damage(rand(10 - severity * 3, 15 - severity * 4), BURN)

/// Recolours the part. Returns TRUE if the colour changed.
/obj/item/mech_part/proc/set_part_color(new_color)
	if(color == new_color)
		return FALSE
	color = new_color
	owner?.update_appearance()
	return TRUE

/obj/item/mech_part/multitool_act(mob/living/user, obj/item/tool)
	. = TRUE
	to_chat(user, boxed_message(jointext(get_diagnostics(), "\n")))
