/*
 * Mounted sleeper, for modular exosuits. Goes on the back.
 *
 * Select the back hardpoint and click a person next to the exosuit (in front of it) to load them.
 * While they're inside, the sleeper keeps them stable:
 *
 * - Its own chemical synthesiser: inject from the control menu (right-click the sleeper's hardpoint
 *   button) or the patient status window. Each dose costs power. Doses are capped the way a
 *   sleeper machine caps them.
 * - Life support: keeps the patient breathing (stops suffocation damage building up).
 * - Temperature regulation: brings the patient's body temperature back towards normal.
 * - Cryostasis: holds the patient in stasis (nothing gets better or worse). Off by default.
 */

/// Units injected per dose.
#define MECH_SLEEPER_DOSE 10
/// Most of a chemical the sleeper will put in a patient's blood.
#define MECH_SLEEPER_MAX_DOSE 20
/// Power per unit synthesised.
#define MECH_SLEEPER_SYNTH_COST 30
/// Below this health only stabilising chemicals can be given (as on a sleeper machine).
#define MECH_SLEEPER_MIN_HEALTH -25
/// Kelvin per second the sleeper moves body temperature towards normal.
#define MECH_SLEEPER_TEMP_RATE 6

/obj/item/mecha_parts/mecha_equipment/medical/sleeper
	name = "mounted sleeper"
	desc = "A sleeper pod built to ride on an exosuit's back. It keeps a patient stable and can synthesise and inject medicine."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_sleeper"
	mech_overlay_state = "mech_sleeper"
	modular_hardpoints = list(HARDPOINT_BACK)
	required_software = MECH_SOFTWARE_MEDICAL
	equipment_slot = MECHA_UTILITY
	energy_drain = 20
	range = MECHA_MELEE
	equip_cooldown = 2 SECONDS
	mech_flags = NONE
	/// The person loaded in the sleeper.
	var/mob/living/carbon/human/patient
	/// Chemicals the sleeper can synthesise and inject.
	var/list/synth_chems = list(
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/dexalin,
		/datum/reagent/medicine/saline_glucose,
		/datum/reagent/medicine/quickclot,
		/datum/reagent/medicine/bicaridine,
		/datum/reagent/medicine/kelotane,
		/datum/reagent/medicine/dermaline,
		/datum/reagent/medicine/dylovene,
		/datum/reagent/medicine/tricordrazine,
		/datum/reagent/medicine/spaceacillin,
		/datum/reagent/medicine/tramadol,
		/datum/reagent/medicine/paracetamol,
		/datum/reagent/medicine/alkysine,
		/datum/reagent/medicine/imidazoline,
		/datum/reagent/medicine/ryetalyn,
		/datum/reagent/medicine/hyronalin,
		/datum/reagent/medicine/leporazine,
	)
	/// Chemicals allowed even below MECH_SLEEPER_MIN_HEALTH.
	var/list/stabilising_chems = list(
		/datum/reagent/medicine/inaprovaline,
		/datum/reagent/medicine/dexalin,
	)
	/// Keeps the patient breathing.
	var/life_support = TRUE
	/// Brings the patient's body temperature towards normal.
	var/temperature_regulation = TRUE
	/// Holds the patient in stasis.
	var/cryostasis = FALSE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Needs a modular exosuit's back hardpoint.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/Destroy()
	go_out()
	for(var/atom/movable/content as anything in src)
		content.forceMove(get_turf(src))
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/examine(mob/user)
	. = ..()
	if(patient)
		. += span_notice("[patient] is inside.")

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/detach(atom/moveto)
	if(patient)
		go_out()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/action(mob/source, atom/atomtarget, list/modifiers)
	if(!action_checks(atomtarget))
		return
	if(!ishuman(atomtarget))
		return
	var/mob/living/carbon/human/target = atomtarget
	if(!patient_insertion_check(target, source))
		return
	to_chat(source, "[icon2html(src, source)][span_notice("You start putting [target] into [src]...")]")
	chassis.visible_message(span_warning("[chassis] starts putting [target] into \the [src]."))
	if(!do_after(source, equip_cooldown, NONE, target, BUSY_ICON_MEDICAL, extra_checks = CALLBACK(src, PROC_REF(patient_insertion_check), target, source)))
		return
	if(!chassis || !chassis.Adjacent(target))
		return
	target.forceMove(src)
	patient = target
	if(cryostasis)
		set_patient_stasis(TRUE)
	START_PROCESSING(SSobj, src)
	to_chat(source, "[icon2html(src, source)][span_notice("[target] successfully loaded into [src]. Life support functions engaged.")]")
	chassis.visible_message(span_warning("[chassis] loads [target] into [src]."))
	log_message("[target] loaded. Life support functions engaged.", LOG_MECHA)
	return ..()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/patient_insertion_check(mob/living/carbon/human/target, mob/user)
	if(target.buckled)
		to_chat(user, "[icon2html(src, user)][span_warning("[target] will not fit into the sleeper because [target.p_theyre()] buckled to [target.buckled]!")]")
		return FALSE
	if(LAZYLEN(target.buckled_mobs))
		to_chat(user, "[icon2html(src, user)][span_warning("[target] will not fit into the sleeper because of what's attached to [target.p_them()]!")]")
		return FALSE
	if(patient)
		to_chat(user, "[icon2html(src, user)][span_warning("The sleeper is already occupied!")]")
		return FALSE
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/go_out()
	if(!patient)
		return
	set_patient_stasis(FALSE)
	patient.forceMove(get_turf(src))
	if(chassis)
		to_chat(chassis.occupants, "[icon2html(src, chassis.occupants)][span_notice("[patient] ejected. Life support functions disabled.")]")
	log_message("[patient] ejected. Life support functions disabled.", LOG_MECHA)
	STOP_PROCESSING(SSobj, src)
	patient = null

// A conscious patient can climb out on their own, as from NTF's sleepers.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/relaymove(mob/living/user, direct)
	if(user != patient || user.incapacitated(TRUE))
		return
	go_out()

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == patient)
		set_patient_stasis(FALSE)
		patient = null
		STOP_PROCESSING(SSobj, src)

/// Stasis source for this sleeper's patient.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/get_stasis_source()
	return "mech_sleeper_[REF(src)]"

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/set_patient_stasis(on)
	if(!patient)
		return
	if(on)
		ADD_TRAIT(patient, TRAIT_STASIS, get_stasis_source())
	else
		REMOVE_TRAIT(patient, TRAIT_STASIS, get_stasis_source())

/// Switches cryostasis. Returns TRUE if it changed.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/set_cryostasis(on, mob/user)
	if(cryostasis == on)
		return FALSE
	cryostasis = on
	set_patient_stasis(on && !!patient)
	if(chassis)
		to_chat(chassis.occupants, "[icon2html(src, chassis.occupants)][span_notice("Cryostasis [on ? "engaged" : "disengaged"].")]")
		playsound(chassis, on ? 'sound/machines/twobeep.ogg' : 'sound/machines/click.ogg', 30, TRUE)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/process(delta_time)
	if(!chassis || !patient || QDELETED(patient) || patient.loc != src)
		return PROCESS_KILL
	if(!chassis.use_power(energy_drain))
		return
	if(cryostasis)
		set_patient_stasis(TRUE) // Nothing else to do: everything's on hold.
		return
	if(life_support && patient.stat != DEAD)
		patient.adjustOxyLoss(-2 * delta_time)
	if(temperature_regulation)
		regulate_temperature(delta_time)

/// Moves the patient's body temperature towards normal.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/regulate_temperature(delta_time)
	var/difference = BODYTEMP_NORMAL - patient.bodytemperature
	if(abs(difference) < 0.5)
		return
	var/step = clamp(difference, -MECH_SLEEPER_TEMP_RATE * delta_time, MECH_SLEEPER_TEMP_RATE * delta_time)
	patient.adjust_bodytemperature(step)
	chassis.use_power(abs(step) * 5)

/// TRUE if `chem` can be given to the patient now. Explains why not to `user` if not.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/can_inject(chem, mob/user)
	if(!patient)
		if(user)
			to_chat(user, "[icon2html(src, user)][span_warning("There's no patient in [src].")]")
		return FALSE
	if(!(chem in synth_chems))
		return FALSE
	if(patient.health < MECH_SLEEPER_MIN_HEALTH && !(chem in stabilising_chems))
		if(user)
			to_chat(user, "[icon2html(src, user)][span_warning("The patient is too far gone: only stabilising drugs now.")]")
		return FALSE
	if(patient.reagents.get_reagent_amount(chem) + MECH_SLEEPER_DOSE > MECH_SLEEPER_MAX_DOSE)
		if(user)
			to_chat(user, "[icon2html(src, user)][span_warning("The patient has as much of that as is safe.")]")
		return FALSE
	return TRUE

/// Synthesises a dose of `chem` and injects it. Returns TRUE if it was given.
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/inject_synth(chem, mob/user)
	if(!can_inject(chem, user))
		return FALSE
	if(!chassis?.use_power(MECH_SLEEPER_DOSE * MECH_SLEEPER_SYNTH_COST))
		if(user)
			to_chat(user, "[icon2html(src, user)][span_warning("Not enough power to synthesise it.")]")
		return FALSE
	var/datum/reagent/chem_type = chem
	patient.reagents.add_reagent(chem, MECH_SLEEPER_DOSE)
	to_chat(chassis.occupants, "[icon2html(src, chassis.occupants)][span_notice("Injecting [patient] with [MECH_SLEEPER_DOSE] units of [initial(chem_type.name)].")]")
	log_message("Injected [patient] with [MECH_SLEEPER_DOSE] units of [initial(chem_type.name)].", LOG_MECHA)
	if(user)
		log_combat(user, patient, "injected", "[name] ([initial(chem_type.name)] - [MECH_SLEEPER_DOSE] units)")
	return TRUE

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/get_patient_stats()
	if(!patient)
		return
	return {"<html>
				<head>
				<meta http-equiv='Content-Type' content='text/html; charset=UTF-8'>
				<title>[patient] statistics</title>
				<style>
				h3 {margin-bottom:2px;font-size:14px;}
				#lossinfo, #reagents, #injectwith {padding-left:15px;}
				</style>
				</head>
				<body>
				<h3>Health statistics</h3>
				<div id="lossinfo">
				[get_patient_dam()]
				</div>
				<h3>Reagents in bloodstream</h3>
				<div id="reagents">
				[get_patient_reagents()]
				</div>
				<div id="injectwith">
				[get_available_reagents()]
				</div>
				</body>
				</html>"}

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/get_patient_dam()
	var/state_text
	switch(patient.stat)
		if(CONSCIOUS)
			state_text = "Conscious"
		if(UNCONSCIOUS)
			state_text = "Unconscious"
		if(DEAD)
			state_text = "*dead*"
		else
			state_text = "Unknown"
	return {"<font color="[patient.health > 50 ? "#3d5bc3" : "#c51e1e"]"><b>Health:</b> [patient.stat == DEAD ? "[state_text]" : "[round(patient.health)]% ([state_text])"]</font><br />
				<font color="[patient.bodytemperature > 300 ? "#3d5bc3" : "#c51e1e"]"><b>Body Temperature:</b> [round(patient.bodytemperature - T0C, 0.1)]&deg;C</font><br />
				<font color="[patient.getBruteLoss() < 60 ? "#3d5bc3" : "#c51e1e"]"><b>Brute Damage:</b> [round(patient.getBruteLoss())]%</font><br />
				<font color="[patient.getOxyLoss() < 60 ? "#3d5bc3" : "#c51e1e"]"><b>Respiratory Damage:</b> [round(patient.getOxyLoss())]%</font><br />
				<font color="[patient.getToxLoss() < 60 ? "#3d5bc3" : "#c51e1e"]"><b>Toxin Content:</b> [round(patient.getToxLoss())]%</font><br />
				<font color="[patient.getFireLoss() < 60 ? "#3d5bc3" : "#c51e1e"]"><b>Burn Severity:</b> [round(patient.getFireLoss())]%</font><br />
				[patient.getCloneLoss() ? span_danger("Subject appears to have cellular damage.<br />") : ""]
				[patient.getBrainLoss() ? span_danger("Significant brain damage detected.<br />") : ""]
				Life support: [life_support ? "on" : "off"]. Temperature regulation: [temperature_regulation ? "on" : "off"]. Cryostasis: [cryostasis ? "<b>ON</b>" : "off"].<br />
				"}

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/get_patient_reagents()
	if(patient.reagents)
		for(var/datum/reagent/R in patient.reagents.reagent_list)
			if(R.volume > 0)
				. += "[R]: [round(R.volume, 0.01)]<br />"
	return . || "None"

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/get_available_reagents()
	. = ""
	for(var/chem in synth_chems)
		var/datum/reagent/chem_type = chem
		. += "<a href='byond://?src=[REF(src)];synth=[chem]'>Inject [initial(chem_type.name)] ([MECH_SLEEPER_DOSE]u)</a><br />"

/obj/item/mecha_parts/mecha_equipment/medical/sleeper/Topic(href, href_list)
	. = ..()
	if(.)
		return
	if(!chassis || !(usr in chassis.occupants) || !href_list["synth"])
		return
	var/chem = text2path(href_list["synth"])
	if(chem && inject_synth(chem, usr))
		usr << browse(get_patient_stats(), "window=msleeper")

/**
 * The control menu (right-click the sleeper's hardpoint button): inject, life support, temperature,
 * cryostasis, patient status, eject. Stays open until closed.
 */
/obj/item/mecha_parts/mecha_equipment/medical/sleeper/proc/open_control_menu(mob/user)
	while(chassis && (user in chassis.occupants))
		var/list/choices = list()
		if(patient)
			choices["inject"] = "inject"
		choices["life support: [life_support ? "on" : "off"]"] = "life_support"
		choices["temp: [temperature_regulation ? "on" : "off"]"] = "temperature"
		choices["cryo: [cryostasis ? "on" : "off"]"] = "cryo"
		if(patient)
			choices["status"] = "status"
			choices["eject"] = "eject"
		var/picked = modular_mech_pick(user, chassis, choices)
		if(!picked || !chassis || !(user in chassis.occupants))
			return
		switch(picked)
			if("inject")
				var/list/chem_choices = list()
				for(var/chem in synth_chems)
					var/datum/reagent/chem_type = chem
					chem_choices["[initial(chem_type.name)]"] = chem
				var/chem = modular_mech_pick(user, chassis, chem_choices)
				if(chem)
					inject_synth(chem, user)
			if("life_support")
				life_support = !life_support
				chassis.balloon_alert(user, "life support [life_support ? "on" : "off"]")
			if("temperature")
				temperature_regulation = !temperature_regulation
				chassis.balloon_alert(user, "temperature regulation [temperature_regulation ? "on" : "off"]")
			if("cryo")
				set_cryostasis(!cryostasis, user)
			if("status")
				user << browse(get_patient_stats(), "window=msleeper")
				onclose(user, "msleeper")
				return
			if("eject")
				go_out()
				return

#undef MECH_SLEEPER_DOSE
#undef MECH_SLEEPER_MAX_DOSE
#undef MECH_SLEEPER_SYNTH_COST
#undef MECH_SLEEPER_MIN_HEALTH
#undef MECH_SLEEPER_TEMP_RATE
