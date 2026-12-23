/obj/vehicle/sealed/mecha/modular/proc/apply_shields(damage, damage_type, attack_dir)
	if(damage <= 0)
		return damage
	if(damage_type != BRUTE && damage_type != BURN)
		return damage
	for(var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator in flat_equipment)
		damage = generator.absorb(damage)
	return damage

/// A raised ballistic shield standing between an attack from `attack_dir` and `part`, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_covering_plate(obj/item/mech_part/part, attack_dir)
	if(!part || !attack_dir)
		return null
	for(var/obj/item/mecha_parts/mecha_equipment/ballistic_shield/shield in flat_equipment)
		if(shield.covers(attack_dir) && shield.covers_part(part))
			return shield
	return null

/obj/item/mecha_parts/mecha_equipment/ballistic_shield
	name = "exosuit ballistic shield"
	desc = "A telescoped ballistic shield, about half an inch of plasteel, using electromagnets to unfold and maintain position."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_shield"
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/ballistic_shield.dmi'
	mech_overlay_state = "mech_shield"
	takes_paint = TRUE
	hides_behind_on_far_side = TRUE
	max_integrity = 400
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	var/list/plate_armor = list(MELEE = 70, BULLET = 50, LASER = 50, ENERGY = 15, BOMB = 35)
	var/worn_rating = 0.5
	var/stop_wear = 0.5
	var/raised = FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/detach(atom/moveto)
	set_raised(FALSE)
	return ..()

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/set_raised(new_raised, mob/user)
	if(raised == new_raised)
		return FALSE
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	var/obj/item/mech_part/arms/holding_arm = istype(mech) ? mech.get_arm_for_hand(mounted_hardpoint) : null
	if(new_raised && (!holding_arm?.is_functional()))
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
	var/obj/item/mech_part/arms/holding_arm = istype(mech) ? mech.get_arm_for_hand(mounted_hardpoint) : null
	if(!raised || !istype(mech) || !attack_dir || !holding_arm?.is_functional())
		return FALSE
	// Clockwise angle of the attack from straight ahead: 0 front, 90 right, 270 left.
	var/relative = (dir2angle(attack_dir) - dir2angle(mech.dir) + 360) % 360
	if(relative == 0 || relative == 45 || relative == 315)
		return TRUE
	return relative == (mounted_hardpoint == HARDPOINT_LEFT_HAND ? 270 : 90)

/// TRUE if the plate stands in front of `part`: the chassis and the arm holding it.
/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/covers_part(obj/item/mech_part/part)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!istype(mech) || !part)
		return FALSE
	return part == mech.body || part == mech.get_arm_for_hand(mounted_hardpoint)

/// The plate's armour against `armor_type` as it is now: less the more worn it is.
/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/get_plate_rating(armor_type)
	var/base = plate_armor[armor_type] || 0
	return base * (worn_rating + (1 - worn_rating) * obj_integrity / max_integrity)

/**
 * A hit on the plate, before it reaches anything behind it. Stopped dead if its penetration doesn't
 * beat the plate's rating; otherwise it punches through with what NTF's mech formula lets past
 * (penetration over the rating, as a share of the rating). The plate takes the rest as wear.
 * Returns list(damage that carries on, the plate's rating, to take off the hit's penetration).
 */
/obj/item/mecha_parts/mecha_equipment/ballistic_shield/proc/plate_hit(damage, armor_type, penetration)
	if(damage <= 0 || !armor_type)
		return list(damage, 0)
	var/rating = get_plate_rating(armor_type)
	var/through = clamp((penetration - rating) / max(rating, 1), 0, 1)
	var/passed = damage * through
	var/obj/vehicle/sealed/mecha/mech = chassis
	if(passed < DAMAGE_PRECISION)
		passed = 0
		playsound(mech, pick('sound/bullets/bullet_ricochet1.ogg', 'sound/bullets/bullet_ricochet2.ogg', 'sound/bullets/bullet_ricochet3.ogg'), 40, TRUE)
		take_damage(damage * stop_wear, BRUTE, null, FALSE)
	else
		playsound(mech, 'sound/effects/clang.ogg', 50, TRUE)
		to_chat(mech?.occupants, span_danger("Something punches through the ballistic shield!"))
		// Punched clean through: it's holed, even when a round overmatches it completely.
		take_damage(max(damage - passed, damage * stop_wear * 0.5), BRUTE, null, FALSE)
	if(QDELETED(src))
		to_chat(mech?.occupants, span_userdanger("The ballistic shield breaks apart!"))
	return list(passed, rating)

/**
 * The field an energy shield projects in front of the exosuit. An object of its own rather than one
 * of the exosuit's overlays, so its animations play through and don't restart when the exosuit is redrawn.
 */
/obj/effect/abstract/mech_energy_field
	name = "energy shield"
	icon = 'ntf_modular/icons/mecha/modular/shield.dmi'
	icon_state = "shield_raise"
	pixel_y = 4
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	vis_flags = VIS_INHERIT_DIR|VIS_INHERIT_PLANE
	/// The exosuit it's drawn on.
	var/obj/vehicle/sealed/mecha/modular/mech
	/// Set once it's on its way out.
	var/collapsing = FALSE

/obj/effect/abstract/mech_energy_field/Initialize(mapload, obj/vehicle/sealed/mecha/modular/new_mech)
	. = ..()
	if(!new_mech)
		return INITIALIZE_HINT_QDEL
	mech = new_mech
	mech.vis_contents += src
	RegisterSignal(mech, COMSIG_ATOM_DIR_CHANGE, PROC_REF(on_mech_turned))
	RegisterSignal(mech, COMSIG_QDELETING, PROC_REF(on_mech_deleted))
	set_facing(mech.dir)
	addtimer(CALLBACK(src, PROC_REF(settle)), MECH_ENERGY_FIELD_RAISE_TIME, TIMER_UNIQUE|TIMER_OVERRIDE)

/obj/effect/abstract/mech_energy_field/Destroy()
	if(mech)
		mech.vis_contents -= src
		mech = null
	return ..()

/obj/effect/abstract/mech_energy_field/proc/on_mech_turned(datum/source, old_dir, new_dir)
	SIGNAL_HANDLER
	set_facing(new_dir)

/obj/effect/abstract/mech_energy_field/proc/on_mech_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/// It's projected in front of the exosuit, so facing away from the viewer it goes behind.
/obj/effect/abstract/mech_energy_field/proc/set_facing(facing)
	layer = mech.layer + (facing == NORTH ? -0.01 : 0.01)

/// Flashes where it was hit, then flickers for a moment.
/obj/effect/abstract/mech_energy_field/proc/take_hit()
	if(collapsing)
		return
	icon_state = "damaged"
	flick("shield_impact", src)
	addtimer(CALLBACK(src, PROC_REF(settle)), MECH_ENERGY_FIELD_DAMAGED_TIME, TIMER_UNIQUE|TIMER_OVERRIDE)

/// Goes back to normal after being raised or hit.
/obj/effect/abstract/mech_energy_field/proc/settle()
	if(!collapsing)
		icon_state = "shield"

/// Plays the shutdown animation, then goes away.
/obj/effect/abstract/mech_energy_field/proc/collapse()
	collapsing = TRUE
	icon_state = "shield_drop"
	QDEL_IN(src, MECH_ENERGY_FIELD_DROP_TIME)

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
	/// The field in front of the exosuit, while raised.
	var/obj/effect/abstract/mech_energy_field/field

/obj/item/mecha_parts/mecha_equipment/shield_generator/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/shield_generator/Destroy()
	STOP_PROCESSING(SSobj, src)
	QDEL_NULL(field)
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
	field?.collapse()
	field = (raise && chassis) ? new(null, chassis) : null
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
	field?.take_hit()
	if(absorbed < wanted)
		to_chat(chassis.occupants, "[icon2html(src, chassis.occupants)][span_danger("Energy shield overloaded!")]")
		set_raised(FALSE)
	return damage - absorbed

/obj/item/mecha_parts/mecha_equipment/shield_generator/get_hud_status_value()
	return null

/obj/item/mecha_parts/mecha_equipment/shield_generator/get_hud_state_text()
	return activated ? "UP" : "DOWN"

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark
	name = "exosuit bulwark shield"
	desc = "A slab of hardened plasteel, about an inch thick, bolted securely into the exosuit's wrist."
	mech_overlay_icon = 'ntf_modular/icons/mecha/modular/ballistic_shield_bulwark.dmi'
	mech_overlay_state = "mech_shield"
	// Two-piece sprite: the handle behind the exosuit, the plate in front.
	hides_behind_on_far_side = FALSE
	max_integrity = 600
	slowdown = 1
	plate_armor = list(MELEE = 80, BULLET = 60, LASER = 50, ENERGY = 35, BOMB = 60)
	raised = TRUE

// Nothing to fold: always up, power or not.
/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark/set_raised(new_raised, mob/user)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark/can_hud_toggle()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark/hud_instant_toggle()
	return FALSE

/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark/get_hud_state_text()
	return "UP"
