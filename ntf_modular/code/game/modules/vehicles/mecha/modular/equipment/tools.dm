/obj/item/mecha_parts/mecha_equipment/modular_clamp
	name = "exosuit clamp"
	desc = "A pair of heavy hydraulic jaws. Picks up crates, machinery and anything else not bolted down."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_clamp"
	mech_overlay_state = "mech_clamp"
	range = MECHA_MELEE
	equip_cooldown = 1 SECONDS
	energy_drain = POWER_USAGE_LOW
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// What the clamp is holding.
	var/atom/movable/carrying

/obj/item/mecha_parts/mecha_equipment/modular_clamp/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/modular_clamp/Destroy()
	drop_carried(get_turf(src))
	return ..()

/obj/item/mecha_parts/mecha_equipment/modular_clamp/detach(atom/moveto)
	drop_carried(get_turf(chassis) || get_turf(src))
	return ..()

/obj/item/mecha_parts/mecha_equipment/modular_clamp/examine(mob/user)
	. = ..()
	if(carrying)
		. += span_notice("It is holding [carrying]. Right-clicking the clamp's button on the exosuit's display lets go of it, even with the clamp broken or the power off.")

/obj/item/mecha_parts/mecha_equipment/modular_clamp/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == carrying)
		carrying = null
		// It came apart in the clamp: whatever it left behind falls out.
		if(QDELING(gone))
			drop_carried(get_turf(src))

/// Can the clamp pick this up?
/obj/item/mecha_parts/mecha_equipment/modular_clamp/proc/can_grab(atom/movable/target)
	if(!istype(target) || !isobj(target) || target.anchored || ismob(target))
		return FALSE
	if(istype(target, /obj/effect) || istype(target, /obj/vehicle))
		return FALSE
	// Anyone buckled to it would be shut in the clamp with it.
	if(LAZYLEN(target.buckled_mobs))
		return FALSE
	if(target.resistance_flags & INDESTRUCTIBLE)
		return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/modular_clamp/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	// Pulls a toppled exosuit back onto its feet.
	if(mech_clamp_right_exosuit(src, source, target))
		return ..()
	var/obj/holder = target
	if(carrying && isobj(holder) && holder.accept_from_clamp(carrying))
		chassis.visible_message(span_notice("[chassis] loads something onto [holder]."))
		playsound(chassis, 'sound/mecha/hydraulic.ogg', 50, TRUE)
		return ..()
	if(!carrying && isobj(holder) && holder.get_clamp_cargo())
		target = holder.get_clamp_cargo()
	if(carrying)
		var/turf/drop_turf = get_turf(target)
		if(!drop_turf || drop_turf.density || !chassis.Adjacent(drop_turf))
			return FALSE
		for(var/atom/movable/blocker in drop_turf)
			// Small things can go on top of tables and the like.
			if(blocker.density && blocker != chassis && (carrying.density || !is_walkable_cover(blocker)))
				to_chat(source, "[icon2html(src, source)][span_warning("There's no room to put [carrying] down there.")]")
				return FALSE
		chassis.visible_message(span_notice("[chassis] sets down [carrying]."))
		playsound(chassis, 'sound/mecha/hydraulic.ogg', 50, TRUE)
		drop_carried(drop_turf)
		return ..()
	if(!can_grab(target))
		return FALSE
	var/atom/movable/grabbed = target
	chassis.visible_message(span_notice("[chassis] grips [grabbed] in its clamp."))
	playsound(chassis, 'sound/mecha/hydraulic.ogg', 50, TRUE)
	// Off a rack or trailer, it's the rack or trailer that has to be in reach.
	var/atom/movable/reached = holder == grabbed || !istype(holder) ? grabbed : holder
	if(!do_after_mecha(reached, source, 1 SECONDS) || carrying || !can_grab(grabbed) || !chassis.Adjacent(reached))
		return FALSE
	grabbed.forceMove(src)
	carrying = grabbed
	log_message("Picked up [grabbed].", LOG_MECHA)
	update_mech_hud()
	return ..()

/obj/item/mecha_parts/mecha_equipment/modular_clamp/proc/drop_carried(turf/where)
	if(!where)
		return
	carrying = null
	for(var/atom/movable/dropping as anything in contents)
		if(!QDELING(dropping))
			dropping.forceMove(where)
	update_mech_hud()

/obj/item/mecha_parts/mecha_equipment/modular_clamp/proc/update_mech_hud()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech) && !QDELING(mech))
		mech.update_hud()

/obj/item/mecha_parts/mecha_equipment/modular_clamp/get_hud_status_value()
	return carrying ? 1 : null

/obj/item/mecha_parts/mecha_equipment/modular_clamp/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/modular_clamp/get_hud_control_label()
	return "drop"

// Letting go needs no power, and works with the clamp broken or the exosuit on its side.
/obj/item/mecha_parts/mecha_equipment/modular_clamp/hud_always_works()
	return !!carrying

/obj/item/mecha_parts/mecha_equipment/modular_clamp/get_hud_name()
	return carrying ? carrying.name : name

/// Its hardpoint button sets down whatever it's carrying: in front if there's room, otherwise underfoot.
/obj/item/mecha_parts/mecha_equipment/modular_clamp/hud_toggle(mob/user)
	if(!carrying || !chassis)
		return
	var/turf/drop_turf = get_step(chassis, chassis.dir)
	if(!drop_turf || drop_turf.density)
		drop_turf = get_turf(chassis)
	else
		for(var/atom/movable/blocker in drop_turf)
			if(blocker.density)
				drop_turf = get_turf(chassis)
				break
	chassis.visible_message(span_notice("[chassis] sets down [carrying]."))
	playsound(chassis, 'sound/mecha/hydraulic.ogg', 50, TRUE)
	drop_carried(drop_turf)

/**
 * The exosuit drill: NTF's mech drill, sized for exosuit hands. Cuts walls (not reinforced ones).
 */
/obj/item/mecha_parts/mecha_equipment/drill/modular
	name = "exosuit drill"
	desc = "A heavy exosuit drill."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_drill"
	mech_overlay_state = "mech_drill"
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	drill_delay = 5

/obj/item/mecha_parts/mecha_equipment/drill/modular/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/**
 * Exosuit flash. Blinds and confuses everyone looking at the exosuit nearby.
 */
/obj/item/mecha_parts/mecha_equipment/mech_flash
	name = "exosuit flash"
	desc = "A hugely oversized flashbulb assembly. Blinds and disorients everyone nearby who looks at it."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_flash"
	mech_overlay_state = "mech_flash"
	range = MECHA_MELEE | MECHA_RANGED
	equip_cooldown = 10 SECONDS
	energy_drain = POWER_USAGE_MED
	harmful = TRUE
	required_software = MECH_SOFTWARE_WEAPONS
	modular_hardpoints = list(HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	var/flash_range = 3

/obj/item/mecha_parts/mecha_equipment/mech_flash/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mech_flash/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_flash/get_hud_control_label()
	return "flash"

// Its hardpoint button flashes straight away, as Foundation's did, without clicking anything.
/obj/item/mecha_parts/mecha_equipment/mech_flash/hud_toggle(mob/user)
	action(user, chassis)

/obj/item/mecha_parts/mecha_equipment/mech_flash/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	. = ..()
	playsound(chassis, 'sound/weapons/flash.ogg', 100, TRUE)
	chassis.visible_message(span_danger("[chassis] emits a blinding flash!"))
	for(var/mob/living/victim in viewers(flash_range, chassis))
		if(victim in chassis.occupants)
			continue
		if(victim.flash_act(1))
			victim.Confused(6 SECONDS)
			log_combat(source, victim, "flashed", src)

/**
 * # Exosuit mender
 *
 * A medical arm for field stabilisation. Click someone next to the exosuit with its hand to work
 * on them, once a second while they're held still. What it does depends on its mode (right-click
 * its hardpoint button to change mode or priority):
 * - Treat: clamps the worst bleeding and knits brute and burn damage, one limb at a time. Which
 *   limb first follows the priority: bleeding limbs first (default) or the most damaged.
 * - Splint: sets fractured arms and legs in printed splints, one per second.
 * - Antibiotics: a superficial antiseptic wash: clears germs from limbs and disinfects wounds
 *   (not infections already deep inside; that's the sleeper's spaceacillin).
 * - Painkiller: a little painkiller through the skin (capped well below the sleeper's doses).
 * - Analyze: a full health scan, read out to the pilot.
 * Mounted, it also gives the pilot a medical HUD.
 */

#define MENDER_MODE_TREAT "treat"
#define MENDER_MODE_SPLINT "splint"
#define MENDER_MODE_ANTIBIOTICS "antibiotics"
#define MENDER_MODE_PAINKILLER "painkiller"
#define MENDER_MODE_ANALYZE "analyze"
#define MENDER_PRIORITY_BLEEDING "bleeding"
#define MENDER_PRIORITY_DAMAGE "damage"
/// Most topical painkiller (paracetamol) painkiller mode lets into the blood.
#define MENDER_TOPICAL_ANAESTHETIC_MAX 5
/// Shock (pain) below which painkiller mode has nothing to do.
#define MENDER_PAIN_THRESHOLD 20

/obj/item/mecha_parts/mecha_equipment/mender
	name = "exosuit mender"
	desc = "A medical arm with wound clamps, tissue regenerators, a splint printer, antiseptic and painkiller sprayers and a health scanner. Stabilises someone held still in front of it."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_mender"
	mech_overlay_state = "mech_mender"
	range = MECHA_MELEE
	energy_drain = POWER_USAGE_MED
	required_software = MECH_SOFTWARE_MEDICAL
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	/// Brute and burn healed per second in treat mode.
	var/heal_rate = 7
	/// Germ level scrubbed per second from each limb in antibiotics mode.
	var/germ_scrub = 100
	/// Power to print a splint.
	var/splint_cost = 500
	/// Strength of a printed splint.
	var/splint_strength = 15
	/// One of the MENDER_MODE_*.
	var/mode = MENDER_MODE_TREAT
	/// Which limb treat mode goes for first: MENDER_PRIORITY_BLEEDING or MENDER_PRIORITY_DAMAGE.
	var/priority = MENDER_PRIORITY_BLEEDING
	/// Health scanner for analyze mode.
	var/datum/health_scan/scanner

/obj/item/mecha_parts/mecha_equipment/mender/Initialize(mapload)
	. = ..()
	scanner = new(src, SKILL_MEDICAL_UNTRAINED)

/obj/item/mecha_parts/mecha_equipment/mender/Destroy()
	QDEL_NULL(scanner)
	return ..()

/obj/item/mecha_parts/mecha_equipment/mender/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mender/attach(obj/vehicle/sealed/mecha/new_mecha, attach_right)
	. = ..()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_medical_hud()

/obj/item/mecha_parts/mecha_equipment/mender/detach(atom/moveto)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	. = ..()
	if(istype(mech))
		mech.update_medical_hud()

/obj/item/mecha_parts/mecha_equipment/mender/action(mob/source, atom/target, list/modifiers)
	if(isturf(target))
		target = locate(/mob/living) in target
	if(!isliving(target) || !action_checks(target))
		return FALSE
	var/mob/living/patient = target
	if(mode == MENDER_MODE_ANALYZE)
		. = ..()
		playsound(chassis, 'sound/items/healthanalyzer.ogg', 30, TRUE)
		if(ishuman(patient))
			scanner.analyze_vitals(patient, source)
		else
			to_chat(source, "[icon2html(src, source)][span_notice("[patient]: [round(patient.health)]% healthy.")]")
		return
	if(!needs_work(patient))
		to_chat(source, "[icon2html(src, source)][span_notice("[patient] needs nothing the mender can do in [mode] mode.")]")
		return FALSE
	. = ..()
	chassis.visible_message(span_notice("[chassis] starts working on [patient] ([mode])."))
	while(do_after_mecha(patient, source, 1 SECONDS))
		if(!chassis.use_power(energy_drain))
			to_chat(source, "[icon2html(src, source)][span_warning("Not enough power to keep going.")]")
			break
		if(!work_on(patient, source) || !needs_work(patient))
			to_chat(source, "[icon2html(src, source)][span_notice("Done: nothing more to [mode == MENDER_MODE_TREAT ? "treat" : "do"] on [patient].")]")
			break

/// TRUE if the current mode has anything to do on `patient`.
/obj/item/mecha_parts/mecha_equipment/mender/proc/needs_work(mob/living/patient)
	var/mob/living/carbon/human/human_patient = patient
	switch(mode)
		if(MENDER_MODE_TREAT)
			return patient.getBruteLoss() || patient.getFireLoss() || (ishuman(patient) && get_bleeding_limb(human_patient))
		if(MENDER_MODE_SPLINT)
			return ishuman(patient) && get_unsplinted_fracture(human_patient)
		if(MENDER_MODE_ANTIBIOTICS)
			return ishuman(patient) && needs_disinfecting(human_patient)
		if(MENDER_MODE_PAINKILLER)
			return ishuman(patient) && human_patient.traumatic_shock > MENDER_PAIN_THRESHOLD && human_patient.reagents?.get_reagent_amount(/datum/reagent/medicine/paracetamol) < MENDER_TOPICAL_ANAESTHETIC_MAX
	return FALSE

/// One second's work. Returns FALSE if there was nothing to do.
/obj/item/mecha_parts/mecha_equipment/mender/proc/work_on(mob/living/patient, mob/user)
	if(!ishuman(patient))
		if(mode != MENDER_MODE_TREAT)
			return FALSE
		patient.heal_overall_damage(heal_rate, heal_rate, updating_health = TRUE)
		playsound(chassis, 'sound/effects/spray2.ogg', 25, TRUE)
		return TRUE
	var/mob/living/carbon/human/human_patient = patient
	switch(mode)
		if(MENDER_MODE_TREAT)
			return treat(human_patient)
		if(MENDER_MODE_SPLINT)
			return splint(human_patient)
		if(MENDER_MODE_ANTIBIOTICS)
			return disinfect(human_patient)
		if(MENDER_MODE_PAINKILLER)
			return ease_pain(human_patient)
	return FALSE

/// The limb treat mode works on next, by the priority setting.
/obj/item/mecha_parts/mecha_equipment/mender/proc/get_treatment_limb(mob/living/carbon/human/patient)
	var/datum/limb/best
	var/best_score = 0
	for(var/datum/limb/limb as anything in patient.limbs)
		if(limb.limb_status & LIMB_DESTROYED)
			continue
		var/bleed = (limb.limb_status & LIMB_BLEEDING) ? 1 : 0
		var/damage = limb.brute_dam + limb.burn_dam
		// Bleeding first by default: any bleeding outranks any amount of plain damage.
		var/score = priority == MENDER_PRIORITY_BLEEDING ? (bleed * 1000 + damage) : (damage * 1000 + bleed)
		if(score > best_score)
			best = limb
			best_score = score
	return best

/// A bleeding limb, or null if nothing's bleeding.
/obj/item/mecha_parts/mecha_equipment/mender/proc/get_bleeding_limb(mob/living/carbon/human/patient)
	for(var/datum/limb/limb as anything in patient.limbs)
		if((limb.limb_status & LIMB_BLEEDING) && !(limb.limb_wound_status & LIMB_WOUND_CLAMPED))
			return limb
	return null

/obj/item/mecha_parts/mecha_equipment/mender/proc/treat(mob/living/carbon/human/patient)
	var/datum/limb/limb = get_treatment_limb(patient)
	if(!limb)
		return FALSE
	if((limb.limb_status & LIMB_BLEEDING) && limb.clamp_bleeder())
		chassis.visible_message(span_notice("[chassis] clamps the bleeding on [patient]'s [limb.display_name]."))
		playsound(chassis, 'sound/items/hypospray.ogg', 30, TRUE)
	if(limb.brute_dam || limb.burn_dam)
		limb.heal_limb_damage(heal_rate, heal_rate, updating_health = TRUE)
		playsound(chassis, 'sound/effects/spray2.ogg', 25, TRUE)
	return TRUE

/// A fractured arm or leg without a splint, the most damaged first, or null.
/obj/item/mecha_parts/mecha_equipment/mender/proc/get_unsplinted_fracture(mob/living/carbon/human/patient)
	var/datum/limb/worst
	for(var/datum/limb/limb as anything in patient.limbs)
		if(!(limb.body_part & (ARM_LEFT|ARM_RIGHT|LEG_LEFT|LEG_RIGHT|HAND_LEFT|HAND_RIGHT|FOOT_LEFT|FOOT_RIGHT)))
			continue
		if(limb.limb_status & LIMB_DESTROYED)
			continue
		if(!(limb.limb_status & LIMB_BROKEN) || (limb.limb_status & (LIMB_SPLINTED|LIMB_STABILIZED)))
			continue
		if(!worst || limb.brute_dam > worst.brute_dam)
			worst = limb
	return worst

/obj/item/mecha_parts/mecha_equipment/mender/proc/splint(mob/living/carbon/human/patient)
	var/datum/limb/limb = get_unsplinted_fracture(patient)
	if(!limb || !chassis.use_power(splint_cost))
		return FALSE
	limb.add_limb_flags(LIMB_SPLINTED)
	limb.splint_health = splint_strength
	chassis.visible_message(span_notice("[chassis] sets [patient]'s [limb.display_name] in a splint."))
	playsound(chassis, 'sound/effects/clothcurtain.ogg', 30, TRUE)
	return TRUE

/// TRUE if any limb has germs to scrub or wounds to disinfect.
/obj/item/mecha_parts/mecha_equipment/mender/proc/needs_disinfecting(mob/living/carbon/human/patient)
	for(var/datum/limb/limb as anything in patient.limbs)
		if(limb.germ_level > 0)
			return TRUE
		if((limb.brute_dam || limb.burn_dam) && !(limb.limb_wound_status & LIMB_WOUND_DISINFECTED))
			return TRUE
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mender/proc/disinfect(mob/living/carbon/human/patient)
	var/worked = FALSE
	for(var/datum/limb/limb as anything in patient.limbs)
		if(limb.germ_level > 0)
			limb.germ_level = max(0, limb.germ_level - germ_scrub)
			worked = TRUE
		if((limb.brute_dam || limb.burn_dam) && !(limb.limb_wound_status & LIMB_WOUND_DISINFECTED))
			limb.limb_wound_status |= LIMB_WOUND_DISINFECTED
			worked = TRUE
	if(worked)
		playsound(chassis, 'sound/effects/spray2.ogg', 25, TRUE)
	return worked

/// A little painkiller through the skin: a light dose, far short of the sleeper's drugs.
/obj/item/mecha_parts/mecha_equipment/mender/proc/ease_pain(mob/living/carbon/human/patient)
	if(!patient.reagents || patient.reagents.get_reagent_amount(/datum/reagent/medicine/paracetamol) >= MENDER_TOPICAL_ANAESTHETIC_MAX)
		return FALSE
	patient.reagents.add_reagent(/datum/reagent/medicine/paracetamol, 1)
	playsound(chassis, 'sound/effects/spray2.ogg', 20, TRUE)
	return TRUE

// Right-click its hardpoint button: mode and priority.
/obj/item/mecha_parts/mecha_equipment/mender/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mender/get_hud_control_label()
	return "mode"

/obj/item/mecha_parts/mecha_equipment/mender/hud_toggle(mob/user)
	var/list/choices = list(
		"treat" = MENDER_MODE_TREAT,
		"splint" = MENDER_MODE_SPLINT,
		"antibiotics" = MENDER_MODE_ANTIBIOTICS,
		"painkiller" = MENDER_MODE_PAINKILLER,
		"analyze" = MENDER_MODE_ANALYZE,
		"first: [priority == MENDER_PRIORITY_BLEEDING ? "bleeding" : "damage"]" = "priority",
	)
	var/picked = modular_mech_pick(user, chassis, choices)
	if(!picked || !chassis || !(user in chassis.occupants))
		return
	if(picked == "priority")
		set_priority(priority == MENDER_PRIORITY_BLEEDING ? MENDER_PRIORITY_DAMAGE : MENDER_PRIORITY_BLEEDING, user)
		return
	set_mode(picked, user)

/obj/item/mecha_parts/mecha_equipment/mender/proc/set_mode(new_mode, mob/user)
	if(!(new_mode in list(MENDER_MODE_TREAT, MENDER_MODE_SPLINT, MENDER_MODE_ANTIBIOTICS, MENDER_MODE_PAINKILLER, MENDER_MODE_ANALYZE)))
		return FALSE
	mode = new_mode
	if(user)
		chassis?.balloon_alert(user, "mender: [mode]")
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mender/proc/set_priority(new_priority, mob/user)
	priority = new_priority
	if(user)
		chassis?.balloon_alert(user, "mender: [priority == MENDER_PRIORITY_BLEEDING ? "bleeding" : "worst damage"] first")

/obj/item/mecha_parts/mecha_equipment/mender/get_hud_state_text()
	switch(mode)
		if(MENDER_MODE_TREAT)
			return priority == MENDER_PRIORITY_BLEEDING ? "TREAT-B" : "TREAT-D"
		if(MENDER_MODE_SPLINT)
			return "SPLINT"
		if(MENDER_MODE_ANTIBIOTICS)
			return "GERMS"
		if(MENDER_MODE_PAINKILLER)
			return "PAIN"
	return "SCAN"

/obj/vehicle/sealed/mecha/modular
	/// Pilots shown the medical HUD by a mounted mender.
	var/list/medical_hud_viewers

/// Pilots of an exosuit with a mender see a medical HUD.
/obj/vehicle/sealed/mecha/modular/proc/update_medical_hud()
	var/wants_hud = !!(locate(/obj/item/mecha_parts/mecha_equipment/mender) in flat_equipment)
	var/datum/atom_hud/medical = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	for(var/mob/living/pilot in occupants)
		var/has_hud = (pilot in medical_hud_viewers)
		if(wants_hud && !has_hud)
			medical.add_hud_to(pilot)
			LAZYADD(medical_hud_viewers, pilot)
		else if(!wants_hud && has_hud)
			medical.remove_hud_from(pilot)
			LAZYREMOVE(medical_hud_viewers, pilot)

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	update_medical_hud()

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	if(M in medical_hud_viewers)
		var/datum/atom_hud/medical = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
		medical.remove_hud_from(M)
		LAZYREMOVE(medical_hud_viewers, M)
	return ..()

#undef MENDER_MODE_TREAT
#undef MENDER_MODE_SPLINT
#undef MENDER_MODE_ANTIBIOTICS
#undef MENDER_MODE_PAINKILLER
#undef MENDER_MODE_ANALYZE
#undef MENDER_PRIORITY_BLEEDING
#undef MENDER_PRIORITY_DAMAGE
#undef MENDER_TOPICAL_ANAESTHETIC_MAX
#undef MENDER_PAIN_THRESHOLD
