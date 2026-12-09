// Ported from Daedalus. Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/*
 * Modular exosuit tests for reaching out of the cockpit, the upgraded mounted sleeper (chemicals,
 * CPR, temperature, cryostasis) and the exosuit mender's modes.
 */

/// With the hatch open and HANDS on, the pilot uses their own hands on the tiles around them.
/datum/unit_test/modular_mech_reach_out

/datum/unit_test/modular_mech_reach_out/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/mech = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.setDir(NORTH)
	var/obj/item/tool/crowbar/near = allocate(/obj/item/tool/crowbar, get_step(mech, EAST))
	var/obj/item/tool/crowbar/far = allocate(/obj/item/tool/crowbar, locate(mech.x + 2, mech.y, mech.z))

	TEST_ASSERT(HAS_TRAIT(pilot, TRAIT_HANDS_BLOCKED), "Pilot's hands are free without reaching out")
	TEST_ASSERT(!pilot.Adjacent(near), "Pilot reaches out without HANDS on")
	mech.set_hatch(FALSE, null)
	mech.set_reaching_out(TRUE, null)
	TEST_ASSERT(mech.can_reach_out(), "Can't reach out with the hatch open and HANDS on")
	TEST_ASSERT(!HAS_TRAIT(pilot, TRAIT_HANDS_BLOCKED), "Reaching out didn't free the pilot's hands")
	TEST_ASSERT(pilot.Adjacent(near), "Pilot can't reach the next tile")
	TEST_ASSERT(!pilot.Adjacent(far), "Pilot reaches two tiles away")

	// A real click picks the crowbar up.
	pilot.next_click = 0
	pilot.next_move = 0
	pilot.ClickOn(near)
	TEST_ASSERT_EQUAL(near.loc, pilot, "Clicking an item next to the open cockpit didn't pick it up")

	// Shutting the hatch pulls the hands back in.
	mech.set_hatch(TRUE, null)
	TEST_ASSERT(HAS_TRAIT(pilot, TRAIT_HANDS_BLOCKED), "Closing the hatch left the pilot's hands free")
	TEST_ASSERT(!mech.can_reach_out(), "Reaching out through a closed hatch")
	mech.remove_occupant(pilot)
	qdel(mech)

	// The crawler's pilot can't reach anything in front of it.
	var/obj/vehicle/sealed/mecha/modular/premade/crawler/crawler = new(run_loc_floor_bottom_left)
	var/mob/living/carbon/human/rider = allocate_pilot()
	rider.forceMove(crawler)
	crawler.add_occupant(rider)
	crawler.setDir(NORTH)
	crawler.set_reaching_out(TRUE, null)
	var/obj/item/tool/crowbar/ahead = allocate(/obj/item/tool/crowbar, get_step(crawler, NORTH))
	var/obj/item/tool/crowbar/ahead_corner = allocate(/obj/item/tool/crowbar, get_step(crawler, NORTHEAST))
	var/obj/item/tool/crowbar/beside = allocate(/obj/item/tool/crowbar, get_step(crawler, EAST))
	TEST_ASSERT(!rider.Adjacent(ahead), "Crawler pilot reaches in front")
	TEST_ASSERT(!rider.Adjacent(ahead_corner), "Crawler pilot reaches the front corner")
	TEST_ASSERT(rider.Adjacent(beside), "Crawler pilot can't reach to the side")
	crawler.remove_occupant(rider)
	qdel(crawler)

/// The sleeper's own chemicals, life support, temperature regulation and cryostasis.
/datum/unit_test/modular_mech_sleeper

/datum/unit_test/modular_mech_sleeper/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/light/mech = new(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/medical/sleeper/sleeper = mech.hardpoints[HARDPOINT_BACK]
	TEST_ASSERT(istype(sleeper), "Light premade has no sleeper")
	var/mob/living/carbon/human/patient = allocate_pilot()
	patient.forceMove(sleeper)
	sleeper.patient = patient

	// Chemicals, with a dose cap.
	TEST_ASSERT(length(sleeper.synth_chems) >= 15, "Sleeper offers too few chemicals")
	TEST_ASSERT(sleeper.inject_synth(/datum/reagent/medicine/bicaridine, null), "Couldn't inject bicaridine")
	TEST_ASSERT_EQUAL(patient.reagents.get_reagent_amount(/datum/reagent/medicine/bicaridine), 10, "Injected the wrong amount")
	TEST_ASSERT(sleeper.inject_synth(/datum/reagent/medicine/bicaridine, null), "Couldn't give a second dose")
	TEST_ASSERT(!sleeper.inject_synth(/datum/reagent/medicine/bicaridine, null), "Went over the safe dose")
	TEST_ASSERT(!sleeper.inject_synth(/datum/reagent/toxin, null), "Injected something it doesn't make")

	// Temperature towards normal.
	patient.bodytemperature = BODYTEMP_NORMAL - 30
	sleeper.regulate_temperature(2)
	TEST_ASSERT(patient.bodytemperature > BODYTEMP_NORMAL - 30, "Sleeper didn't warm a cold patient")
	patient.bodytemperature = BODYTEMP_NORMAL + 30
	sleeper.regulate_temperature(2)
	TEST_ASSERT(patient.bodytemperature < BODYTEMP_NORMAL + 30, "Sleeper didn't cool a hot patient")

	// Life support keeps them breathing.
	patient.adjustOxyLoss(40)
	var/oxy_before = patient.getOxyLoss()
	mech.power = MECH_POWER_ON
	sleeper.process(2)
	TEST_ASSERT(patient.getOxyLoss() < oxy_before, "Life support didn't help the patient breathe")

	// Cryostasis.
	sleeper.set_cryostasis(TRUE, null)
	TEST_ASSERT(HAS_TRAIT(patient, TRAIT_STASIS), "Cryostasis didn't put the patient in stasis")
	sleeper.set_cryostasis(FALSE, null)
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_STASIS), "Patient stayed in stasis with cryostasis off")
	sleeper.set_cryostasis(TRUE, null)
	sleeper.go_out()
	TEST_ASSERT(!HAS_TRAIT(patient, TRAIT_STASIS), "Ejected patient stayed in stasis")
	TEST_ASSERT(isturf(patient.loc), "Patient wasn't ejected")
	qdel(mech)

/// The mender's modes, priority and medical HUD.
/datum/unit_test/modular_mech_mender

/datum/unit_test/modular_mech_mender/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/light/mech = new(run_loc_floor_bottom_left)
	var/obj/item/mecha_parts/mecha_equipment/mender/mender = mech.hardpoints[HARDPOINT_RIGHT_HAND]
	TEST_ASSERT(istype(mender), "Light premade has no mender")
	var/mob/living/carbon/human/patient = allocate_pilot(get_step(mech, NORTH))
	var/mob/living/carbon/human/pilot = allocate_pilot()
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	TEST_ASSERT(pilot in mech.medical_hud_viewers, "Mender didn't give the pilot a medical HUD")

	// Treat: works on the most damaged limb (with damage priority), healing it.
	var/datum/limb/arm = patient.get_limb(BODY_ZONE_L_ARM)
	arm.take_damage_limb(30, 0, updating_health = TRUE)
	mender.set_priority("damage", null)
	TEST_ASSERT_EQUAL(mender.get_treatment_limb(patient), arm, "Treat doesn't pick the most damaged limb")
	var/before = arm.brute_dam
	TEST_ASSERT(mender.work_on(patient, pilot), "Treat did nothing")
	TEST_ASSERT(arm.brute_dam < before, "Treat didn't heal the limb")
	TEST_ASSERT(mender.heal_rate > 5, "Mender isn't any faster")

	// Splint: sets a broken leg.
	var/datum/limb/leg = patient.get_limb(BODY_ZONE_R_LEG)
	leg.fracture()
	mender.set_mode("splint", null)
	TEST_ASSERT(mender.needs_work(patient), "Splint mode doesn't see the broken leg")
	TEST_ASSERT(mender.work_on(patient, pilot), "Splint mode did nothing")
	TEST_ASSERT(leg.limb_status & LIMB_SPLINTED, "Broken leg wasn't splinted")
	TEST_ASSERT(!mender.needs_work(patient), "Splint mode still wants to splint a splinted leg")

	// Antibiotics: scrubs germs.
	arm.germ_level = 300
	mender.set_mode("antibiotics", null)
	mender.work_on(patient, pilot)
	TEST_ASSERT(arm.germ_level < 300, "Antibiotics didn't reduce the germ level")

	// Painkiller: a little painkiller through the skin, never a full dose.
	patient.traumatic_shock = 50
	mender.set_mode("painkiller", null)
	TEST_ASSERT(mender.work_on(patient, pilot), "Painkiller mode did nothing")
	TEST_ASSERT(patient.reagents.get_reagent_amount(/datum/reagent/medicine/paracetamol) > 0, "Painkiller mode gave nothing")
	for(var/i in 1 to 20)
		mender.work_on(patient, pilot)
	TEST_ASSERT(patient.reagents.get_reagent_amount(/datum/reagent/medicine/paracetamol) <= 5, "Painkiller mode gave a full drug dose")

	// Analyze: a scan, no treatment.
	mender.set_mode("analyze", null)
	TEST_ASSERT_EQUAL(mender.get_hud_state_text(), "SCAN", "Analyze mode isn't shown on the HUD")
	TEST_ASSERT(!mender.set_mode("tourniquet", null), "Mender took a mode it doesn't have")

	// Taking the mender off takes the HUD away.
	mender.detach(run_loc_floor_bottom_left)
	TEST_ASSERT(!(pilot in mech.medical_hud_viewers), "Medical HUD stayed after the mender came off")
	mech.remove_occupant(pilot)
	qdel(mech)


#endif
