/*
 * Exosuit shields. Modular exosuits only.
 *
 * Ballistic shield: held in a hand. Raised (one click on its hardpoint button; needs power to
 * unfold but draws none, and folds when the power goes), it blocks most of
 * any hit from the front and its hand's side, taking the blocked damage itself until it breaks;
 * folded, it blocks nothing. Needs a working arm to hold it up. Sprite from CEV-Eris (CC BY-SA 3.0).
 *
 * Energy shield: mounted on the back. While raised and powered, absorbs most incoming damage,
 * paying for it from the exosuit's cell. Collapses when the cell can't pay. Raised and lowered by
 * one click on its hardpoint button.
 */

/// Runs incoming damage through mounted shields. Returns the damage left over.
/obj/vehicle/sealed/mecha/modular/proc/apply_shields(damage, damage_type, attack_dir)
	if(damage <= 0)
		return damage
	if(damage_type != BRUTE && damage_type != BURN)
		return damage
	for(var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/shield in flat_equipment)
		damage = shield.block_hit(damage, attack_dir)
	for(var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator in flat_equipment)
		damage = generator.absorb(damage)
	return damage

/obj/item/mecha_parts/mecha_equipment/ballistic_shield
	name = "exosuit ballistic shield"
	desc = "A folding slab of armour plating with a handle. Raised, it blocks most hits from the front and its own side."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_shield"
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/ballistic_shield.dmi'
	mech_overlay_state = "mech_shield"
	// Bare armour plate: keeps its own colour.
	takes_paint = FALSE
	// One big plate: held on the far side, the exosuit stands in front of it.
	hides_behind_on_far_side = TRUE
	max_integrity = 400
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// Fraction of a frontal hit the shield takes instead of the exosuit.
	var/block_fraction = 0.75
	/// Unfolded and held up. Only a raised shield blocks.
	var/raised = FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/detach(atom/moveto)
	set_raised(FALSE)
	return ..()

/**
 * Raises or folds the shield. Raising needs a working arm and the exosuit's power (the unfolding
 * mechanism is powered, though holding it up draws nothing); losing power folds it again.
 * Returns TRUE if it changed.
 */
/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/set_raised(new_raised, mob/user)
	if(raised == new_raised)
		return FALSE
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(new_raised && (!istype(mech) || !mech.get_arm_for_hand(mounted_hardpoint)?.is_functional()))
		if(user && mech)
			mech.balloon_alert(user, "no arm to hold it up!")
		return FALSE
	if(new_raised && mech.power != MECH_POWER_ON)
		if(user)
			mech.balloon_alert(user, "no power!")
		return FALSE
	raised = new_raised
	mech_overlay_state = raised ? "mech_shield_on" : "mech_shield"
	if(mech)
		playsound(mech, 'sound/mecha/hydraulic.ogg', 40, TRUE)
		if(user)
			mech.balloon_alert(user, "shield [raised ? "raised" : "folded"]")
		mech.update_appearance()
		mech.update_hud()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/hud_toggle(mob/user)
	set_raised(!raised, user)

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/get_hud_state_text()
	return raised ? "UP" : "DOWN"

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/action(mob/source, atom/target, list/modifiers)
	// Nothing to click with. Bash with it instead: same as a punch.
	return FALSE

/**
 * TRUE if the shield is up and facing the attack: the front and both front corners, plus the side
 * of the hand holding it (a left-hand shield guards the left flank, a right-hand one the right).
 */
/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/covers(attack_dir)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!raised || !istype(mech) || !attack_dir || !mech.get_arm_for_hand(mounted_hardpoint)?.is_functional())
		return FALSE
	// Clockwise angle of the attack from straight ahead: 0 front, 90 right, 270 left.
	var/relative = (dir2angle(attack_dir) - dir2angle(mech.dir) + 360) % 360
	if(relative == 0 || relative == 45 || relative == 315)
		return TRUE
	return relative == (mounted_hardpoint == HARDPOINT_LEFT_HAND ? 270 : 90)

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/block_hit(damage, attack_dir)
	if(!covers(attack_dir))
		return damage
	var/blocked = damage * block_fraction
	playsound(chassis, 'sound/effects/shieldbash.ogg', 50, TRUE)
	var/obj/vehicle/sealed/mecha/mech = chassis
	take_damage(blocked, BRUTE, MELEE, FALSE)
	if(QDELETED(src))
		to_chat(mech?.occupants, span_userdanger("The ballistic shield breaks apart!"))
	return damage - blocked

/obj/item/mecha_parts/mecha_equipment/shield_generator
	name = "exosuit energy shield"
	desc = "A back-mounted shield projector. Absorbs most incoming damage while raised, at the cost of a lot of power."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "shield_droid"
	mech_overlay_state = "shield_droid"
	modular_hardpoints = list(HARDPOINT_BACK)
	range = MECHA_MELEE | MECHA_RANGED
	activated = FALSE
	/// Fraction of incoming damage absorbed.
	var/absorb_fraction = 0.75
	/// Energy spent per point of damage absorbed.
	var/energy_per_damage = 20
	/// Energy drained per second while raised.
	var/idle_drain = 10

/obj/item/mecha_parts/mecha_equipment/shield_generator/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/shield_generator/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/shield_generator/detach(atom/moveto)
	set_raised(FALSE)
	return ..()

/// TRUE if the exosuit can power the shield.
/obj/item/mecha_parts/mecha_equipment/shield_generator/proc/powered()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	return istype(mech) && mech.power == MECH_POWER_ON && mech.get_charge()

/obj/item/mecha_parts/mecha_equipment/shield_generator/proc/set_raised(raise)
	if(activated == raise)
		return
	activated = raise
	mech_overlay_state = raise ? "shield_droid_a" : "shield_droid"
	if(raise)
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)
	if(chassis)
		playsound(chassis, raise ? 'sound/items/eshield_recharge.ogg' : 'sound/items/eshield_down.ogg', 50, TRUE)
		to_chat(chassis.occupants, "[icon2html(src, chassis.occupants)][span_notice("Energy shield [raise ? "raised" : "lowered"].")]")
		chassis.update_appearance()

// Clicking anywhere with the shield selected raises or lowers it.
/obj/item/mecha_parts/mecha_equipment/shield_generator/action(mob/source, atom/target, list/modifiers)
	if(!chassis)
		return FALSE
	hud_toggle(source)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/shield_generator/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/shield_generator/hud_toggle(mob/user)
	if(!activated && !powered())
		to_chat(user, "[icon2html(src, user)][span_warning("Not enough power to raise the shield.")]")
		return
	set_raised(!activated)

/obj/item/mecha_parts/mecha_equipment/shield_generator/process(delta_time)
	if(!activated)
		return PROCESS_KILL
	if(!powered() || !chassis.use_power(idle_drain * delta_time))
		set_raised(FALSE)

/// Absorbs part of `damage`, paying from the cell. Returns the damage left over.
/obj/item/mecha_parts/mecha_equipment/shield_generator/proc/absorb(damage)
	if(!activated || !powered())
		return damage
	var/wanted = damage * absorb_fraction
	var/affordable = chassis.get_charge() / energy_per_damage
	var/absorbed = min(wanted, affordable)
	chassis.use_power(absorbed * energy_per_damage)
	playsound(chassis, 'sound/effects/shieldbash.ogg', 40, TRUE)
	if(absorbed < wanted)
		to_chat(chassis.occupants, "[icon2html(src, chassis.occupants)][span_danger("Energy shield overloaded!")]")
		set_raised(FALSE)
	return damage - absorbed

/obj/item/mecha_parts/mecha_equipment/shield_generator/get_hud_status_value()
	return null

/obj/item/mecha_parts/mecha_equipment/shield_generator/get_hud_state_text()
	return activated ? "UP" : "DOWN"
