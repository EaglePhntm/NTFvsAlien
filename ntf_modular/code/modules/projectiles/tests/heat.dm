#if defined(UNIT_TESTS)
/datum/unit_test/heat_warheads
#ifdef HEAT_TEST_FOCUS
	focus = TRUE
#endif
	var/hits = 0
	var/jet_damage
	var/jet_penetration
	var/jet_angle
	var/atom/weapon
	var/list/delivered = list()

/// Limb damage alone omits a possible 50% transfer to an internal organ.
/datum/unit_test/heat_warheads/proc/record_damage(mob/living/carbon/human/target, amount)
	SIGNAL_HANDLER
	delivered[target] += amount

/datum/unit_test/heat_warheads/proc/human_at(turf/location)
	var/mob/living/carbon/human/target = allocate_pilot(location)
	RegisterSignal(target, COMSIG_HUMAN_DAMAGE_TAKEN, PROC_REF(record_damage))
	delivered[target] = 0
	return target

/datum/unit_test/heat_warheads/proc/record_hit(datum/source, atom/movable/projectile/shot)
	SIGNAL_HANDLER
	hits++
	jet_damage = shot.damage
	jet_penetration = shot.penetration
	jet_angle = shot.dir_angle
	weapon = shot.shot_from

/datum/unit_test/heat_warheads/Run()
	for(var/round_type in list(/datum/ammo/rocket/recoilless/heat, /datum/ammo/rocket/recoilless/heat/mech, /datum/ammo/rocket/som/heat, /datum/ammo/rocket/icc_lowvel_heat, /datum/ammo/rocket/recoilless/heat/exosuit))
		var/datum/ammo/rocket/round = GLOB.ammo_list[round_type]
		TEST_ASSERT(!round.damage && !round.penetration, "[round_type] still does direct damage")
		TEST_ASSERT(ispath(round.heat_jet_type, /datum/ammo/heat_jet), "[round_type] lacks a metal jet")

	check_human_blast()
	check_frames()
	check_mechs()
	check_overpenetration()

/// Fire from one tile away. Force accuracy, but still use the real flight, hit and blast paths.
/datum/unit_test/heat_warheads/proc/fire_at_target(atom/target, ammo_type = /datum/ammo/rocket/recoilless/heat)
	var/turf/start = get_step(target, WEST)
	var/atom/movable/projectile/rocket = new(start)
	rocket.generate_bullet(ammo_type)
	rocket.accuracy = 400
	rocket.fire_at(target, null, start, angle = 90)

/// Wait for this detonation to resolve before putting new targets in the room.
/datum/unit_test/heat_warheads/proc/finish_blast(turf/center)
	var/deadline = world.time + 5 SECONDS
	while((center in SSexplosions.weakTurf) && world.time < deadline)
		sleep(1)
	TEST_ASSERT(!(center in SSexplosions.weakTurf), "Explosion subsystem didn't process the HEAT blast")

/datum/unit_test/heat_warheads/proc/check_human_blast()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/carbon/human/target = human_at(center)
	var/mob/living/carbon/human/bystander = human_at(get_step(center, NORTH))
	fire_at_target(target)
	TEST_ASSERT_EQUAL(delivered[target], 30, "Unarmored contact damage")
	TEST_ASSERT(target.getBruteLoss() > 0 && target.getBruteLoss() <= 30, "Missing or excessive visible wounds")
	TEST_ASSERT_EQUAL(delivered[bystander], 0, "Jet hit someone off its axis")
	TEST_ASSERT_EQUAL(length(SSexplosions.weakTurf[center]), 1, "Expected exactly one weak detonation")
	// Burn hits that change a damage overlay can return before the damage signal.
	// Read the actual new wounds for the blast, preserving the jet's internal damage.
	var/jet_injury = delivered[target]
	var/before_blast = target.getBruteLoss()
	finish_blast(center)
	var/total = jet_injury + target.getBruteLoss() - before_blast + target.getFireLoss()
	var/splash = bystander.getBruteLoss() + bystander.getFireLoss()
	log_test("HEAT human: [jet_injury] jet, [total] combined, [splash] adjacent splash")
	TEST_ASSERT(total >= 65 && total <= 75, "Missing or excessive blast damage on the direct target")
	TEST_ASSERT_EQUAL(splash, 40, "Wrong splash away from the jet")
	qdel(target)
	qdel(bystander)

/datum/unit_test/heat_warheads/proc/check_frames()
	check_plate(/obj/item/clothing/suit/modular, /obj/item/armor_module/armor/chest/marine, 69, 90)
	check_plate(/obj/item/clothing/suit/modular/vsd_exoskeleton, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit, 103, 120)
	check_plate(/obj/item/clothing/suit/modular/vsd_exoskeleton/nt, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit/clementia, 103, 120)
	check_plate(/obj/item/clothing/suit/modular/vsd_exoskeleton/nt, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit/clementia, 103, 120, /datum/ammo/rocket/recoilless/heat/exosuit)

/datum/unit_test/heat_warheads/proc/fit_torso(mob/living/carbon/human/wearer, suit_type, plate_type)
	wearer.equip_to_slot_or_del(new /obj/item/clothing/under/marine, SLOT_W_UNIFORM)
	var/obj/item/clothing/suit/modular/suit = allocate(suit_type, get_turf(wearer))
	var/datum/component/attachment_handler/handler = suit.GetComponent(/datum/component/attachment_handler)
	var/obj/item/armor_module/armor/plate = new plate_type(get_turf(wearer))
	handler.handle_attachment(plate, null, TRUE)
	if(!wearer.equip_to_slot_if_possible(suit, SLOT_WEAR_SUIT, TRUE, FALSE, FALSE))
		return
	var/datum/power_section/torso = suit.power.sections[POWER_ARMOR_TORSO]
	return torso.plate == plate ? torso : null

/datum/unit_test/heat_warheads/proc/check_plate(suit_type, plate_type, expected_injury, expected_total, ammo_type = /datum/ammo/rocket/som/heat)
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/mob/living/carbon/human/wearer = human_at(center)
	var/datum/power_section/torso = fit_torso(wearer, suit_type, plate_type)
	TEST_ASSERT(torso, "Missing powered torso section")
	var/obj/item/armor_module/armor/plate = torso.plate
	var/mob/living/carbon/human/behind = human_at(get_step(center, EAST))
	fire_at_target(wearer, ammo_type)
	var/wear = torso.max_integrity - torso.integrity
	TEST_ASSERT_EQUAL(wear, 85, "Wrong plate wear on [plate]")
	TEST_ASSERT_EQUAL(plate.pa_current_integrity(), torso.integrity, "Plate and section disagree")
	TEST_ASSERT_EQUAL(delivered[wearer], expected_injury, "Wrong wearer damage or duplicate armor pass")
	TEST_ASSERT_EQUAL(wearer.AmountKnockdown(), 8 SECONDS, "Plated hit missed its knockdown")
	TEST_ASSERT_EQUAL(delivered[behind], 30, "Passing through [plate] changed damage to the next human")
	TEST_ASSERT(!torso.frame.pending_projectile, "Frame retained the jet after impact")
	var/before_blast = wearer.getBruteLoss()
	finish_blast(center)
	TEST_ASSERT(torso.is_broken() && plate.pa_current_integrity() == 0, "Jet and blast failed to destroy [plate]")
	var/total = expected_injury + wearer.getBruteLoss() - before_blast + wearer.getFireLoss()
	log_test("HEAT [plate.name]: [wear] plate wear, [expected_injury] wearer injury. With blast: [torso.max_integrity - torso.integrity] wear, [total] injury")
	TEST_ASSERT(abs(total - expected_total) <= 15, "Combined injury [total] too far from [expected_total] on [plate]")
	qdel(behind)

	// Test the blast separately from the jet, then check exposed and broken sections.
	wearer.revive()
	torso.repair(torso.max_integrity)
	wearer.ex_act(EXPLODE_WEAK)
	TEST_ASSERT_EQUAL(torso.max_integrity - torso.integrity, 10, "Weak blast wear should apply once")
	torso.repair(torso.max_integrity)
	wearer.ex_act(EXPLODE_LIGHT)
	TEST_ASSERT_EQUAL(torso.max_integrity - torso.integrity, 60, "Light blast wear should apply once")
	wearer.revive()
	delivered[wearer] = 0
	apply_jet(wearer, BODY_ZONE_L_ARM)
	TEST_ASSERT_EQUAL(delivered[wearer], 30, "Exposed arm took the plated damage bonus")
	TEST_ASSERT_EQUAL(torso.max_integrity - torso.integrity, 60, "An unplated arm hit wore the chest")
	apply_jet(wearer, BODY_ZONE_CHEST)
	TEST_ASSERT(torso.is_broken(), "A jet should finish a plate already hit by a light blast")
	wearer.revive()
	delivered[wearer] = 0
	apply_jet(wearer, BODY_ZONE_CHEST)
	TEST_ASSERT_EQUAL(delivered[wearer], 30, "Broken plating still spread the jet")
	qdel(wearer)

/datum/unit_test/heat_warheads/proc/apply_jet(mob/living/carbon/human/wearer, zone)
	var/atom/movable/projectile/jet = new(get_turf(wearer))
	jet.generate_bullet(/datum/ammo/heat_jet)
	jet.starting_turf = get_turf(wearer)
	jet.def_zone = zone
	wearer.do_projectile_hit(jet)
	qdel(jet)

/datum/unit_test/heat_warheads/proc/check_mechs()
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, FALSE)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons, TRUE)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, TRUE, /obj/item/clothing/suit/modular, /obj/item/armor_module/armor/chest/marine, 69)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, TRUE, /obj/item/clothing/suit/modular/vsd_exoskeleton, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit, 103)

/datum/unit_test/heat_warheads/proc/check_chassis(mech_type, occupied, suit_type, plate_type, expected_injury = 30)
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/vehicle/sealed/mecha/modular/mech = allocate(mech_type, center)
	mech.setDir(WEST)
	var/mob/living/carbon/human/pilot
	var/datum/power_section/torso
	if(occupied)
		pilot = human_at(center)
		if(suit_type)
			torso = fit_torso(pilot, suit_type, plate_type)
			TEST_ASSERT(torso, "Couldn't equip the armored pilot")
		pilot.forceMove(mech)
		mech.add_occupant(pilot)
		mech.body.pilot_exposure = 100
	var/list/components = mech.get_hittable_components(WEST)
	var/frame_before = mech.obj_integrity
	var/mob/living/carbon/human/behind = human_at(get_step(center, EAST))
	fire_at_target(mech, /datum/ammo/rocket/recoilless/heat/mech)
	var/hull = frame_before - mech.obj_integrity
	var/pilot_injury = pilot ? delivered[pilot] : 0
	var/broken = 0
	for(var/obj/item/component as anything in components)
		if(component.is_component_broken())
			broken++
	log_test("HEAT [mech.name]: [hull] frame, [pilot_injury] pilot, [broken] broken components")
	TEST_ASSERT_EQUAL(broken, 1, "Jet didn't damage exactly one internal component")
	TEST_ASSERT_EQUAL(delivered[behind], 0, "Jet continued through a solid mech")
	TEST_ASSERT_EQUAL(mech.body.get_total_damage(), hull, "Frame and chassis damage differ")
	TEST_ASSERT_EQUAL(pilot_injury, occupied ? expected_injury : 0, "Unexpected pilot damage")
	TEST_ASSERT_EQUAL(hull + pilot_injury, 200, "A pilot hit lost or duplicated jet damage")
	if(torso)
		TEST_ASSERT_EQUAL(torso.max_integrity - torso.integrity, 35, "Cockpit jet missed the pilot's plate")
		TEST_ASSERT_EQUAL(pilot.AmountKnockdown(), 8 SECONDS, "Plated pilot escaped knockdown")
	finish_blast(center)
	log_test("HEAT [mech.name] with blast: [frame_before - mech.obj_integrity] frame damage")
	TEST_ASSERT(frame_before - mech.obj_integrity > hull, "The blast missed the mech entirely")
	if(pilot)
		mech.remove_occupant(pilot)
		qdel(pilot)
	qdel(mech)
	qdel(behind)

/datum/unit_test/heat_warheads/proc/check_overpenetration()
	var/turf/start = run_loc_floor_bottom_left
	var/mob/living/carbon/human/first = human_at(get_step(start, EAST))
	var/mob/living/carbon/human/second = human_at(get_step(first, EAST))
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/security, get_step(second, EAST))
	RegisterSignal(mech, COMSIG_ATOM_BULLET_ACT, PROC_REF(record_hit))
	var/atom/movable/projectile/rocket = new(start)
	rocket.generate_bullet(/datum/ammo/rocket/recoilless/heat)
	rocket.accuracy = 300
	rocket.fire_at(first, null, start, angle = 90)
	TEST_ASSERT_EQUAL(delivered[first], 30, "Direct hit bypassed the human damage limit or hit twice")
	TEST_ASSERT_EQUAL(delivered[second], 30, "Jet failed to pass through the first human")
	TEST_ASSERT_EQUAL(hits, 1, "Jet failed to hit the mech exactly once")
	TEST_ASSERT_EQUAL(jet_damage, 200, "Overpenetration changed the jet's damage against armor")
	TEST_ASSERT_EQUAL(jet_penetration, 300, "Jet lost its AP")
	TEST_ASSERT_EQUAL(jet_angle, 90, "Jet changed direction")
	TEST_ASSERT_EQUAL(weapon, start, "Jet lost the original source")

	// A contact hit should use the zone the shell rolled and stop at the hull.
	rocket = new(start)
	rocket.generate_bullet(/datum/ammo/rocket/som/heat)
	rocket.dir_angle = 73
	mech.rolled_projectile = rocket
	mech.rolled_zone = BODY_ZONE_CHEST
	rocket.def_zone = BODY_ZONE_L_ARM
	var/frame_before = mech.obj_integrity
	mech.do_projectile_hit(rocket)
	qdel(rocket)
	TEST_ASSERT_EQUAL(hits, 2, "Contact hit counted the carrier as a second projectile")
	TEST_ASSERT_EQUAL(jet_angle, 73, "Jet snapped an oblique angle to a compass direction")
	TEST_ASSERT(mech.obj_integrity < frame_before, "Contact jet missed the part struck by the rocket")

	// North is angle zero. A range detonation has no direct victim.
	var/mob/living/carbon/human/beyond = human_at(get_step(run_loc_floor_top_right, WEST))
	var/mob/living/carbon/human/edge = human_at(get_step(beyond, SOUTH))
	var/turf/origin = get_step(second, EAST)
	qdel(mech)
	rocket = new(origin)
	rocket.generate_bullet(/datum/ammo/rocket/icc_lowvel_heat)
	rocket.dir_angle = 0
	rocket.ammo.do_at_max_range(origin, rocket)
	qdel(rocket)
	TEST_ASSERT_EQUAL(delivered[edge], 30, "Jet failed to reach the third tile north")
	TEST_ASSERT_EQUAL(delivered[beyond], 0, "Jet travelled beyond its short range")
	finish_blast(origin)
#endif
