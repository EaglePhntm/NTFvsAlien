/*
 * Components inside the chest: the power cell, wiring harness, control module and whatever is on the
 * back. A shot that gets through the chassis's armour and misses the pilot can hit one. Damage to them
 * is on top of what the shot does to the exosuit.
 *
 * They use their own integrity. A broken component stays where it is and stops working; nanopaste
 * repairs it from any state.
 */

/obj/item
	/// Damage it takes to break this as an exosuit component, or 0 if it isn't one.
	var/mech_component_health = 0

/obj/item/cell
	mech_component_health = 100
	/// What maxcharge was before it was damaged, or null if it isn't.
	var/undamaged_maxcharge

/obj/item/mech_software_module
	mech_component_health = 60

/obj/item/mecha_parts/mecha_equipment
	mech_component_health = 150

/**
 * Runs the exosuit's power from the cell to everything else. Damaged, the power cuts out now and then.
 * Broken or missing, there's no power at all.
 */
/obj/item/mech_wiring_harness
	name = "exosuit wiring harness"
	desc = "The bundle of cables that carries power around an exosuit. Fits in the chassis. Thin enough that most shots miss it."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_wire"
	w_class = WEIGHT_CLASS_SMALL
	mech_component_health = 30

/// Integrity as a fraction, 0-1. Equipment counts as broken at 1 integrity, as in NTF's own checks.
/obj/item/proc/get_component_condition()
	return is_component_broken() ? 0 : obj_integrity / max_integrity

/obj/item/proc/is_component_broken()
	return obj_integrity <= 1

/// "intact", "damaged (40%)" or "broken".
/obj/item/proc/get_component_status()
	if(is_component_broken())
		return "broken"
	return obj_integrity < max_integrity ? "damaged ([max(round(100 * get_component_condition()), 1)]%)" : "intact"

/// Damages it by `amount` out of mech_component_health. Never destroys it.
/obj/item/proc/damage_component(amount)
	if(amount <= 0 || !mech_component_health || is_component_broken())
		return
	obj_integrity = max(obj_integrity - amount * max_integrity / mech_component_health, 1)
	update_component()

/obj/item/proc/repair_component(fraction)
	obj_integrity = min(obj_integrity + max_integrity * fraction, max_integrity)
	// Not left a hair short by the point a broken one keeps.
	if(max_integrity - obj_integrity <= 2)
		obj_integrity = max_integrity
	update_component()

/// Called when its condition changes.
/obj/item/proc/update_component()
	var/obj/vehicle/sealed/mecha/modular/mech = get_component_mech()
	mech?.component_changed(src)

/// The modular exosuit it's fitted in, or null.
/obj/item/proc/get_component_mech()
	var/obj/item/mech_part/holder = loc
	return istype(holder) ? holder.owner : null

/obj/item/mecha_parts/mecha_equipment/get_component_mech()
	return istype(chassis, /obj/vehicle/sealed/mecha/modular) ? chassis : null

// A damaged cell holds less charge, down to a quarter. A broken one can't be used (see get_power_cells())
// but keeps what charge it has left.
/obj/item/cell/update_component()
	if(isnull(undamaged_maxcharge))
		undamaged_maxcharge = maxcharge
	maxcharge = undamaged_maxcharge * (0.25 + 0.75 * get_component_condition())
	if(obj_integrity >= max_integrity)
		maxcharge = undamaged_maxcharge
		undamaged_maxcharge = null
	charge = min(charge, maxcharge)
	update_appearance()
	return ..()

/obj/item/mecha_parts/mecha_equipment/shield_generator/update_component()
	if(is_component_broken())
		set_raised(FALSE)
	return ..()

/obj/item/mecha_parts/mecha_equipment/towing_winch/update_component()
	if(is_component_broken())
		stow_hook()
		release()
	return ..()

// Its hook can't be taken off by hand, or the motor started from outside, either.
/obj/item/mecha_parts/mecha_equipment/towing_winch/is_motor_running()
	return !is_component_broken() && ..()

/obj/item/mecha_parts/mecha_equipment/towing_winch/take_hook(mob/living/user)
	if(is_component_broken())
		chassis?.balloon_alert(user, "winch is broken!")
		return FALSE
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/update_component()
	if(is_component_broken())
		go_out()
	return ..()

// Checked again once they're about to go in, so it can't break halfway and take them anyway.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/patient_insertion_check(mob/living/carbon/human/target, mob/user)
	if(is_component_broken())
		to_chat(user, "[icon2html(src, user)][span_warning("[src] is broken!")]")
		return FALSE
	return ..()

/obj/item/mecha_parts/mecha_equipment/generator/update_component()
	if(activated && is_component_broken())
		activated = FALSE
		STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/repair_droid/update_component()
	if(activated && is_component_broken() && chassis)
		STOP_PROCESSING(SSobj, src)
		switch_off()
	return ..()

// Modules used from an action button (smoke, zoom, night vision...) lose the button while they're broken.
/obj/item/mecha_parts/mecha_equipment/ability
	/// The button is gone because it's broken.
	var/ability_withdrawn = FALSE

/obj/item/mecha_parts/mecha_equipment/ability/update_component()
	update_broken_ability()
	return ..()

/obj/item/mecha_parts/mecha_equipment/ability/attach(obj/vehicle/sealed/mecha/M, attach_right)
	. = ..()
	ability_withdrawn = FALSE
	update_broken_ability()

/obj/item/mecha_parts/mecha_equipment/ability/proc/update_broken_ability()
	if(!get_component_mech() || ability_withdrawn == is_component_broken())
		return
	ability_withdrawn = !ability_withdrawn
	if(ability_withdrawn)
		if(flag_controller)
			chassis.destroy_controller_action_type(ability_to_grant, flag_controller)
		else
			chassis.destroy_passenger_action_type(ability_to_grant)
	else if(flag_controller)
		chassis.initialize_controller_action_type(ability_to_grant, flag_controller)
	else
		chassis.initialize_passenger_action_type(ability_to_grant)

/obj/item/cell/examine(mob/user)
	. = ..()
	if(obj_integrity < max_integrity)
		. += span_warning("It's [get_component_status()]. Nanopaste would fix it.")

/obj/item/mech_software_module/examine(mob/user)
	. = ..()
	if(obj_integrity < max_integrity)
		. += span_warning("It's [get_component_status()]. Nanopaste would fix it.")

/obj/item/mech_wiring_harness/examine(mob/user)
	. = ..()
	if(obj_integrity < max_integrity)
		. += span_warning("It's [get_component_status()]. Nanopaste would fix it.")

/*
 * Hits.
 */

/// TRUE for a shaped charge: its jet always finds a component, whether or not it hits the pilot.
/obj/vehicle/sealed/mecha/modular/proc/is_shaped_charge(datum/ammo/ammo)
	var/static/list/shaped_charges = typecacheof(list(
		/datum/ammo/rocket/recoilless/heat,
		/datum/ammo/rocket/som/heat,
		/datum/ammo/rocket/icc_lowvel_heat,
	))
	return !!shaped_charges[ammo.type]

/// How much of a shot at the chest gets inside, 0-1.
/obj/vehicle/sealed/mecha/modular/proc/get_component_share(atom/movable/projectile/shot, attack_dir)
	if(shot.def_zone != BODY_ZONE_CHEST || !body)
		return 0
	// High explosive goes off on the hull. Of the blast weapons, only these go through it.
	var/static/list/penetrators = typecacheof(list(/datum/ammo/rocket/ap, /datum/ammo/rocket/atgun_shell/apcr))
	if(shot.ammo.armor_type == BOMB && !is_shaped_charge(shot.ammo) && !penetrators[shot.ammo.type])
		return 0
	if(body.is_wrecked())
		return 1
	return get_cockpit_penetration(shot.ammo.armor_type, shot.penetration, attack_dir)

/// What a shot from `attack_dir` could hit inside the chest. Component -> weight. From behind, what's
/// on the back is in the way.
/obj/vehicle/sealed/mecha/modular/proc/get_hittable_components(attack_dir)
	. = list()
	var/from_behind = body.get_hit_side(attack_dir, dir) == MECH_HIT_REAR
	if(body.cell)
		.[body.cell] = from_behind ? 4 : 3
	if(body.software)
		.[body.software] = from_behind ? 1 : 2
	if(body.harness)
		.[body.harness] = 1
	var/obj/item/on_back = hardpoints[HARDPOINT_BACK]
	if(on_back)
		.[on_back] = from_behind ? 5 : 1
	for(var/obj/item/component as anything in .)
		if(component.is_component_broken())
			. -= component

/// `amount` of damage got into the chest: it hits one component, or nothing unless `always_hits`.
/obj/vehicle/sealed/mecha/modular/proc/hit_component(amount, attack_dir, always_hits = FALSE)
	for(var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator in flat_equipment)
		if(generator.activated && generator.powered())
			amount *= 1 - generator.absorb_fraction
	if(amount < 1 || !body)
		return null
	var/list/components = get_hittable_components(attack_dir)
	if(!length(components))
		return null
	if(!always_hits)
		components["nothing"] = 4
	var/obj/item/component = pick_weight(components)
	if(!istype(component))
		return null
	component.damage_component(amount)
	var/broken = component.is_component_broken()
	playsound(src, broken ? 'sound/mecha/critdestr.ogg' : SFX_SPARKS, 50, TRUE)
	spark_system?.start()
	to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("[capitalize(component.name)] [broken ? "broken" : "hit"]!")]")
	log_message("[component] took [amount] damage and is [component.get_component_status()].", LOG_MECHA)
	return component

/// Called when a fitted component is damaged or repaired.
/obj/vehicle/sealed/mecha/modular/proc/component_changed(obj/item/component)
	if(istype(component, /obj/item/mech_software_module) || istype(component, /obj/item/mech_wiring_harness))
		refresh_parts()
	else
		update_backup_power()
		update_hud()

/*
 * The wiring harness.
 */

/obj/vehicle/sealed/mecha/modular
	/// The damaged wiring has cut the power, which will come back by itself.
	var/power_flickering = FALSE

/// TRUE if power can get from the cells to the rest of the exosuit.
/obj/vehicle/sealed/mecha/modular/proc/is_wired()
	return body?.harness && !body.harness.is_component_broken()

/// Damaged wiring cuts the power now and then, more often the worse it is.
/obj/vehicle/sealed/mecha/modular/proc/check_wiring(delta_time)
	if(power != MECH_POWER_ON || !is_wired())
		return
	var/missing = 1 - body.harness.get_component_condition()
	if(missing > 0 && prob(missing * MECH_WIRING_FLICKER_CHANCE * delta_time))
		flicker_power()

/// Cuts the power for a moment.
/obj/vehicle/sealed/mecha/modular/proc/flicker_power()
	if(power != MECH_POWER_ON)
		return
	var/was_locked = hardpoints_locked
	var/list/lights = list()
	for(var/obj/item/mecha_parts/mecha_equipment/spotlight/spotlight in flat_equipment)
		if(spotlight.lit)
			lights += spotlight
	power_flickering = TRUE
	power_down("The power cuts out!")
	playsound(src, SFX_SPARKS, 40, TRUE)
	spark_system?.start()
	addtimer(CALLBACK(src, PROC_REF(end_flicker), was_locked, lights), rand(1 SECONDS, 3 SECONDS), TIMER_UNIQUE|TIMER_OVERRIDE)

/// The power comes back, unless something else is keeping it off or the pilot is already restarting it.
/obj/vehicle/sealed/mecha/modular/proc/end_flicker(was_locked, list/lights)
	if(!power_flickering)
		return
	power_flickering = FALSE
	if(power != MECH_POWER_OFF || !is_complete() || !has_power_to_start())
		return
	switch_on()
	if(was_locked)
		hardpoints_locked = TRUE
	for(var/obj/item/mecha_parts/mecha_equipment/spotlight/spotlight as anything in lights)
		if(!QDELETED(spotlight) && spotlight.chassis == src)
			spotlight.set_lit(TRUE)
	playsound(src, 'sound/machines/terminal_on.ogg', 40, TRUE)
	to_chat(occupants, "[icon2html(src, occupants)][span_notice("Power restored.")]")
	update_hud()

/*
 * Nanopaste. Works on a fitted component from outside, panel open or not, or on one in the open.
 */

/obj/item/stack/nanopaste/preattack(atom/target, mob/user, params)
	. = ..()
	if(. || user.a_intent == INTENT_HARM)
		return
	if(istype(target, /obj/vehicle/sealed/mecha/modular) || istype(target, /obj/item/mech_part/chassis))
		INVOKE_ASYNC(src, PROC_REF(repair_mech), target, user)
		return TRUE
	var/obj/item/component = target
	if(istype(component) && component.mech_component_health && component.obj_integrity < component.max_integrity)
		INVOKE_ASYNC(src, PROC_REF(repair_mech_component), component, component, user)
		return TRUE

/// Repairs a loose chassis's frame, or a component in it or in an exosuit.
/obj/item/stack/nanopaste/proc/repair_mech(obj/target, mob/user)
	var/obj/item/mech_part/chassis/loose = target
	if(istype(loose) && loose.get_paste_cost())
		repair_chassis(loose, user)
		return
	var/list/damaged = list()
	var/list/components
	if(istype(loose))
		components = loose.contents
	else
		var/obj/vehicle/sealed/mecha/modular/mech = target
		components = mech.flat_equipment ? mech.flat_equipment.Copy() : list()
		if(mech.body)
			components += mech.body.contents
		if(mech.head)
			components += mech.head.contents
		for(var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery in mech.flat_equipment)
			components += battery.contents
	for(var/obj/item/component in components)
		if(component.mech_component_health && component.obj_integrity < component.max_integrity)
			damaged["[component.name]: [component.get_component_status()]"] = component
	if(!length(damaged))
		target.balloon_alert(user, "no damaged components")
		return
	var/obj/item/picked = length(damaged) == 1 ? damaged[damaged[1]] : modular_mech_pick(user, target, damaged)
	if(picked && !QDELETED(src) && user.modular_mech_can_reach(target))
		repair_mech_component(picked, target, user)

/// Works paste into `component`, inside `where`, until it's fixed or the paste runs out.
/obj/item/stack/nanopaste/proc/repair_mech_component(obj/item/component, obj/where, mob/user)
	if(user.do_actions)
		return
	var/atom/holder = component.loc
	user.visible_message(span_notice("[user] starts working nanopaste into [where]."), span_notice("You start working nanopaste into [component]."))
	while(component.obj_integrity < component.max_integrity)
		if(!do_after(user, MECH_NANOPASTE_TIME, NONE, where, BUSY_ICON_FRIENDLY))
			return
		if(QDELETED(src) || QDELETED(component) || component.loc != holder)
			return
		component.repair_component(MECH_NANOPASTE_REPAIR)
		playsound(where, 'sound/items/ratchet.ogg', 25, TRUE)
		to_chat(user, span_notice("[capitalize(component.name)] is [component.get_component_status()]."))
		// Deletes itself with the last of it.
		if(amount <= 1)
			use(1)
			return
		use(1)

/// A big glob rebuilds a loose chassis: a whole tube if it's broken apart, less if it's only damaged.
/obj/item/stack/nanopaste/proc/repair_chassis(obj/item/mech_part/chassis/chassis, mob/user)
	var/cost = chassis.get_paste_cost()
	if(user.do_actions)
		return
	if(amount < cost)
		to_chat(user, span_warning("[chassis] needs [cost] uses of nanopaste. You have [amount]."))
		return
	user.visible_message(span_notice("[user] starts packing nanopaste into [chassis]'s frame."), span_notice("You start packing nanopaste into [chassis]'s frame."))
	playsound(chassis, 'sound/effects/metal_creaking.ogg', 40, TRUE)
	if(!do_after(user, MECH_NANOPASTE_CHASSIS_TIME, NONE, chassis, BUSY_ICON_BUILD) || QDELETED(src) || QDELETED(chassis) || chassis.owner)
		return
	cost = chassis.get_paste_cost()
	if(!cost || !use(cost))
		return
	chassis.frame_integrity = null
	chassis.repair_part_damage(chassis.damage)
	chassis.update_item_icon()
	playsound(chassis, 'sound/items/ratchet.ogg', 50, TRUE)
	user.visible_message(span_notice("[user] knits [chassis] back together with nanopaste."), span_notice("The nanites knit [chassis] back together. It's as good as new."))

/// Uses of nanopaste a full repair takes, or 0 if it's undamaged. Its components are separate.
/obj/item/mech_part/chassis/proc/get_paste_cost()
	var/missing = isnull(frame_integrity) ? 0 : 1 - frame_integrity / mech_health
	missing = max(missing, max_damage ? get_total_damage() / max_damage * 0.5 : 0)
	return missing > 0 ? clamp(CEILING(missing * MECH_NANOPASTE_CHASSIS_COST, 1), 1, MECH_NANOPASTE_CHASSIS_COST) : 0

/*
 * Taking a wreck apart. It falls apart once its chassis is out, or there's nothing left in it.
 */

/obj/structure/mecha_wreckage/modular/examine(mob/user)
	. = ..()
	if(length(crowbar_salvage))
		. += span_notice("A crowbar would pry out [english_list(crowbar_salvage)]. Without its chassis, the rest would fall apart.")

/obj/structure/mecha_wreckage/modular/crowbar_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(user.do_actions)
		return
	if(!length(crowbar_salvage))
		collapse()
		return
	// Mobs without a player can't pick from a menu.
	var/obj/item/taken = user.client ? modular_mech_pick(user, src, crowbar_salvage) : pick(crowbar_salvage)
	if(!taken || !(taken in crowbar_salvage) || !user.modular_mech_can_reach(src))
		return
	var/is_chassis = istype(taken, /obj/item/mech_part/chassis)
	user.visible_message(span_notice("[user] starts prying [taken] out of [src]."), span_notice("You start prying [taken] out of [src]."))
	playsound(src, is_chassis ? 'sound/effects/metal_creaking.ogg' : 'sound/items/crowbar.ogg', 50, TRUE)
	if(!tool.use_tool(src, user, is_chassis ? MECH_WRECK_CHASSIS_TIME : MECH_WRECK_PART_TIME, volume = 50) || !(taken in crowbar_salvage))
		return
	crowbar_salvage -= taken
	taken.forceMove(drop_location())
	user.visible_message(span_notice("[user] pries [taken] out of [src]."), span_notice("You pry [taken] out of [src]."))
	if(is_chassis || !length(crowbar_salvage))
		collapse()

/// Falls apart, dropping whatever is left in it.
/obj/structure/mecha_wreckage/modular/proc/collapse()
	if(QDELETED(src))
		return
	var/turf/here = drop_location()
	visible_message(span_warning("[src] falls apart!"), blind_message = span_hear("You hear metal crash to the ground."))
	playsound(here, 'sound/effects/metal_crash.ogg', 60, TRUE)
	for(var/obj/item/salvage as anything in crowbar_salvage)
		salvage.forceMove(here)
	crowbar_salvage.Cut()
	qdel(src)
