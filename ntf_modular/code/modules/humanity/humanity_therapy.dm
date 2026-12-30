/// How long a patient must wait between courses, in real time, so it survives a round ending.
/proc/humanity_therapy_cooldown()
	return HUMANITY_THERAPY_COOLDOWN_DAYS * economy_cycle_length()

/// Whether this character is clear to take another course.
/datum/humanity/proc/can_have_therapy()
	return !last_therapy || world.realtime >= last_therapy + humanity_therapy_cooldown()

/// Stamps the time of this course so the next one is held off.
/datum/humanity/proc/record_therapy()
	last_therapy = world.realtime
	store_record()
	save_humanity_records()

/**
 * A couch a patient sits in for a course of chemical therapy. The patient pays, with tax, unless
 * someone from Medical chooses to put it on the department. A patient can only take one course every
 * in-game week.
 */
/obj/machinery/chem_therapy
	name = "chemical therapy couch"
	desc = "A padded couch under a dosing column. The drip restores something of a person that \
		surgery cannot reach, slowly, and at somebody's expense."
	icon = 'icons/obj/objects.dmi'
	icon_state = "sofa"
	buckle_flags = CAN_BUCKLE
	buckle_lying = 0
	density = FALSE // Patients have to be on its tile to be buckled in.
	anchored = TRUE
	/// Set while a course is running so two people cannot start one at once.
	var/running_course = FALSE

/obj/machinery/chem_therapy/examine(mob/user)
	. = ..()
	. += "It can be [anchored ? "unbolted from" : "bolted to"] the floor with a wrench[anchored ? "" : ", and has to be before it will run"]."
	. += "Buckle a patient in, then right-click with an empty hand to start a course."
	. += "A course costs the patient [humanity_therapy_personal_cost()] credits, tax included. Medical staff can charge their department [HUMANITY_THERAPY_COST] instead."
	. += "A patient can take one course every [HUMANITY_THERAPY_COOLDOWN_DAYS] days."

/obj/machinery/chem_therapy/wrench_act(mob/living/user, obj/item/tool)
	if(LAZYLEN(buckled_mobs))
		balloon_alert(user, "patient on it")
		return TRUE
	anchored = !anchored
	balloon_alert(user, "[anchored ? "" : "un"]anchored")
	tool.play_tool_sound(src)
	return TRUE

// A left click lets the patient out, as with anything people are buckled to.
/obj/machinery/chem_therapy/attack_hand_alternate(mob/living/user)
	. = ..()
	if(.)
		return
	start_course(user)
	return TRUE

/// What a course costs someone paying for it themselves.
/proc/humanity_therapy_personal_cost()
	return HUMANITY_THERAPY_COST + supply_personal_purchase_tax(HUMANITY_THERAPY_COST)

/// Whether `user` may spend their medical department's money: the same access its fund needs at the bank.
/obj/machinery/chem_therapy/proc/can_charge_medical(mob/living/carbon/human/user)
	return ishuman(user) && id_has_department_access(user.get_idcard(), "Medical")

/// Settles who pays and takes the money. Asks first, so the patient is never charged without agreeing. TRUE if paid.
/obj/machinery/chem_therapy/proc/take_payment(mob/living/user, mob/living/carbon/human/patient)
	var/personal_cost = humanity_therapy_personal_cost()
	var/charge_medical = FALSE
	if(can_charge_medical(user))
		var/medical_option = "Medical ([HUMANITY_THERAPY_COST]c)"
		var/patient_option = "Patient ([personal_cost]c)"
		var/choice = tgui_alert(user, "Who pays for [patient]'s course?", "Chemical therapy", list(medical_option, patient_option, "Cancel"), 30 SECONDS)
		if(choice != medical_option && choice != patient_option)
			return FALSE
		charge_medical = (choice == medical_option)
	if(!charge_medical)
		if(user != patient)
			balloon_alert(user, "asking patient")
		if(tgui_alert(patient, "Pay [personal_cost] credits from your own account for a course of chemical therapy? That includes [personal_cost - HUMANITY_THERAPY_COST] in tax.", "Chemical therapy", list("Pay", "Refuse"), 30 SECONDS) != "Pay")
			balloon_alert(user, "patient didn't agree")
			return FALSE
	// Anything could have happened while they were deciding.
	if(QDELETED(src) || QDELETED(user) || QDELETED(patient))
		return FALSE
	if(!anchored || patient.buckled != src || patient.stat == DEAD || user.incapacitated() || !user.Adjacent(src))
		return FALSE
	if(charge_medical)
		if(!can_charge_medical(user) || !withdraw_from_account(get_department_fund(user.get_true_faction(), "Medical"), HUMANITY_THERAPY_COST, "[patient.real_name]", "Chemical therapy authorised by [user.real_name]", "Chem Therapy Couch"))
			balloon_alert(user, "medical can't pay")
			return FALSE
		return TRUE
	if(!withdraw_from_account(get_or_create_account(patient), personal_cost, "Medical", "Chemical therapy, tax included", "Chem Therapy Couch"))
		balloon_alert(user, "patient can't pay")
		return FALSE
	deposit_to_account(get_department_fund(patient.get_true_faction(), COMMAND_DEPARTMENT), personal_cost - HUMANITY_THERAPY_COST, "[patient.real_name]", "Personal purchase tax - Chemical therapy", "Chem Therapy Couch")
	return TRUE

/// Runs one course on whoever is strapped in, once it has been paid for.
/obj/machinery/chem_therapy/proc/start_course(mob/living/user)
	if(running_course)
		balloon_alert(user, "already running")
		return
	if(!anchored)
		balloon_alert(user, "bolt it down first")
		return
	if(!LAZYLEN(buckled_mobs))
		balloon_alert(user, "no patient")
		return
	var/mob/living/carbon/human/patient = buckled_mobs[1]
	if(!ishuman(patient) || !patient.humanity)
		balloon_alert(user, "no readings")
		return
	if(patient.stat == DEAD)
		balloon_alert(user, "patient is dead")
		return
	if(!patient.humanity.can_have_therapy())
		balloon_alert(user, "too soon for them")
		return
	if(patient.humanity.current >= patient.humanity.maximum)
		balloon_alert(user, "nothing to restore")
		return
	running_course = TRUE // Held while they decide who pays, too.
	if(!take_payment(user, patient))
		running_course = FALSE
		return
	balloon_alert(user, "course started")
	to_chat(patient, span_notice("The column clicks, and something cold works its way into your arm."))
	if(!do_after(user, HUMANITY_THERAPY_DURATION, NONE, src, BUSY_ICON_MEDICAL))
		running_course = FALSE
		balloon_alert(user, "course interrupted")
		return
	running_course = FALSE
	if(QDELETED(patient) || patient.buckled != src)
		balloon_alert(user, "patient left")
		return
	var/restored = patient.humanity.adjust(roll_humanity_dice(), TRUE)
	patient.humanity.record_therapy()
	balloon_alert(user, "course finished")
	to_chat(patient, span_notice("The drip stops. Things feel a little further away than they did, in a good way."))
	log_game("[key_name(user)] ran chemical therapy on [key_name(patient)], restoring [restored] humanity.")
