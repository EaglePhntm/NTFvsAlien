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
	check_cover()
	check_overpenetration()
	check_durand()
	check_vehicle()

/// Force accuracy but still use the real flight, hit and blast paths.
/datum/unit_test/heat_warheads/proc/fire_at_target(atom/target, ammo_type = /datum/ammo/rocket/recoilless/heat, turf/start)
	if(!start)
		start = get_step(target, WEST)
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
	check_plate(/obj/item/clothing/suit/modular, /obj/item/armor_module/armor/chest/marine, 70.5, 90)
	check_plate(/obj/item/clothing/suit/modular/vsd_exoskeleton, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit, 102, 120)
	check_plate(/obj/item/clothing/suit/modular/vsd_exoskeleton/nt, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit/clementia, 102, 120)
	check_plate(/obj/item/clothing/suit/modular/vsd_exoskeleton/nt, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit/clementia, 61.2, 78, /datum/ammo/rocket/recoilless/heat/exosuit)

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
	TEST_ASSERT(abs(delivered[wearer] - expected_injury) < 0.15, "Wrong wearer damage or duplicate armor pass")
	TEST_ASSERT_EQUAL(wearer.AmountKnockdown(), 8 SECONDS, "Plated hit missed its knockdown")
	var/datum/ammo/rocket/round = GLOB.ammo_list[ammo_type]
	var/datum/ammo/heat_jet/jet = GLOB.ammo_list[round.heat_jet_type]
	TEST_ASSERT(abs(delivered[behind] - (jet.damage - delivered[wearer]) * 0.15) < 0.15, "Jet reused damage after passing through [plate]")
	TEST_ASSERT(!torso.frame.pending_projectile, "Frame retained the jet after impact")
	var/jet_injury = delivered[wearer]
	var/before_blast = wearer.getBruteLoss()
	finish_blast(center)
	TEST_ASSERT(torso.is_broken() && plate.pa_current_integrity() == 0, "Jet and blast failed to destroy [plate]")
	var/total = jet_injury + wearer.getBruteLoss() - before_blast + wearer.getFireLoss()
	log_test("HEAT [plate.name]: [wear] plate wear, [jet_injury] wearer injury. With blast: [torso.max_integrity - torso.integrity] wear, [total] injury")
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
	delivered[wearer] = 0
	apply_jet(wearer, BODY_ZONE_CHEST)
	TEST_ASSERT(delivered[wearer] > 30 && delivered[wearer] < expected_injury, "Damaged [plate] did not reduce spread")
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
	// The same perforation costs the frame the same amount with or without a pilot.
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, 33.3, 0, FALSE)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, 33.3, 0)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, 33.3, 95.8)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons, 46.7, 114.2)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, 33.3, 112.7, TRUE, /obj/item/clothing/suit/modular, /obj/item/armor_module/armor/chest/marine)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/combat, 33.3, 125.8, TRUE, /obj/item/clothing/suit/modular/vsd_exoskeleton, /obj/item/armor_module/armor/chest/marine/vsd_hardsuit)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/powerloader, 0, 30, coverage = 0)
	check_chassis(/obj/vehicle/sealed/mecha/modular/premade/powerloader, 16.7, 66.5, coverage = 100)

/datum/unit_test/heat_warheads/proc/check_chassis(mech_type, expected_hull, expected_injury, occupied = TRUE, suit_type, plate_type, coverage = null)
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
		mech.body.pilot_exposure = expected_injury ? 100 : 0
	if(!isnull(coverage))
		mech.body.pilot_coverage = coverage
	var/list/components = mech.get_hittable_components(WEST)
	var/frame_before = mech.obj_integrity
	var/mob/living/carbon/human/behind = human_at(get_step(center, EAST))
	fire_at_target(mech, /datum/ammo/rocket/recoilless/heat/mech)
	var/hull = frame_before - mech.obj_integrity
	var/pilot_injury = pilot ? delivered[pilot] : 0
	var/damaged = 0
	for(var/obj/item/component as anything in components)
		if(component.get_component_condition() < 1)
			damaged++
	log_test("HEAT [mech.name]: [hull] frame, [pilot_injury] pilot, [damaged] damaged components")
	TEST_ASSERT_EQUAL(damaged, 1, "Jet didn't damage exactly one internal component")
	TEST_ASSERT_EQUAL(delivered[behind], 0, "Jet continued through a solid mech")
	TEST_ASSERT(abs(mech.body.get_total_damage() - hull) < 0.15, "Frame and chassis damage differ")
	TEST_ASSERT(abs(pilot_injury - expected_injury) < 0.15, "Unexpected pilot damage")
	TEST_ASSERT(abs(hull - expected_hull) < 0.15, "Unexpected frame damage from a perforation")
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

/// Check before the queued blast so splash cannot masquerade as penetration.
/datum/unit_test/heat_warheads/proc/check_cover()
	for(var/ammo_type in list(/datum/ammo/rocket/recoilless/heat/exosuit, /datum/ammo/rocket/recoilless/heat))
		for(var/cover_type in list(/obj/structure/window, /obj/structure/window/full, /obj/machinery/door/airlock, /obj/machinery/door/poddoor/shutters, /obj/machinery/door/poddoor/shutters/transit))
			check_object(ammo_type, cover_type)
		check_wall(ammo_type)
		check_layers(ammo_type)
		check_range(ammo_type)

/datum/unit_test/heat_warheads/proc/check_object(ammo_type, cover_type)
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/cover = allocate(cover_type, center)
	cover.setDir(WEST)
	var/mob/living/carbon/human/behind = human_at(get_step(center, EAST))
	var/before = cover.obj_integrity
	var/indestructible = cover.resistance_flags & INDESTRUCTIBLE
	// Aim past the obstacle to exercise flight instead of the adjacent-target shortcut.
	fire_at_target(behind, ammo_type, get_step(center, WEST))
	var/injury = delivered[behind]
	var/damaged = QDELETED(cover) || cover.obj_integrity < before
	finish_blast(center)
	qdel(behind)
	if(!QDELETED(cover))
		qdel(cover)
	log_test("[ammo_type] through [cover_type]: [injury] jet injury")
	var/bare_hit = ammo_type == /datum/ammo/rocket/recoilless/heat/exosuit ? 18 : 30
	TEST_ASSERT(indestructible ? !injury : (injury > 0 && injury <= bare_hit), "Wrong penetration through [cover_type] with [ammo_type]")
	TEST_ASSERT(indestructible || damaged, "Jet skipped [cover_type] without hitting it")

/datum/unit_test/heat_warheads/proc/check_wall(ammo_type)
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/floor_type = center.type
	var/turf/closed/wall/wall = center.ChangeTurf(/turf/closed/wall)
	var/mob/living/carbon/human/behind = human_at(get_step(wall, EAST))
	fire_at_target(wall, ammo_type)
	var/injury = delivered[behind]
	var/holes = wall.current_bulletholes
	finish_blast(wall)
	wall.ChangeTurf(floor_type)
	qdel(behind)
	log_test("[ammo_type] through wall: [injury] jet injury, [holes] bullet holes")
	TEST_ASSERT_EQUAL(holes, 1, "Expected one ballistic hit on the wall")
	TEST_ASSERT_EQUAL(injury, ammo_type == /datum/ammo/rocket/recoilless/heat/exosuit ? 15 : 25, "Wall did not consume its share of the jet")

/// The second obstacle is on the far edge of its tile, resolved on exit.
/datum/unit_test/heat_warheads/proc/check_layers(ammo_type)
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	var/obj/machinery/door/poddoor/shutters/shutter = allocate(/obj/machinery/door/poddoor/shutters, center)
	var/obj/structure/window/pane = allocate(/obj/structure/window, get_step(center, EAST))
	pane.setDir(EAST)
	var/mob/living/carbon/human/behind = human_at(get_step(pane, EAST))
	// At the far edge the jet is entering tile two. Against 130 total armor, 40mm has 100 left and a rocket has 150.
	pane.soft_armor = getArmor(bullet = 15)
	pane.hard_armor = getArmor(bullet = 15)
	fire_at_target(shutter, ammo_type)
	var/injury = delivered[behind]
	var/shattered = QDELETED(pane)
	finish_blast(center)
	qdel(behind)
	if(!QDELETED(shutter))
		qdel(shutter)
	if(!QDELETED(pane))
		qdel(pane)
	log_test("[ammo_type] through layered cover: [injury] jet injury")
	TEST_ASSERT(shattered, "Jet skipped the far edge of the window")
	TEST_ASSERT_EQUAL(injury, ammo_type == /datum/ammo/rocket/recoilless/heat/exosuit ? 0 : 17, "Distance or accumulated bullet armor ignored")

/datum/unit_test/heat_warheads/proc/check_range(ammo_type)
	var/turf/origin = run_loc_floor_bottom_left
	var/mob/living/carbon/human/third = human_at(get_ranged_target_turf(origin, NORTH, 3))
	var/mob/living/carbon/human/fourth = human_at(get_step(third, NORTH))
	var/atom/movable/projectile/rocket = new(origin)
	rocket.generate_bullet(ammo_type)
	rocket.dir_angle = 0
	rocket.ammo.do_at_max_range(origin, rocket)
	qdel(rocket)
	var/grenade = ammo_type == /datum/ammo/rocket/recoilless/heat/exosuit
	TEST_ASSERT_EQUAL(delivered[third], grenade ? 18 : 30, "Jet stopped short of tile three")
	TEST_ASSERT_EQUAL(delivered[fourth], grenade ? 0 : 25.5, "Wrong jet range for [ammo_type]")
	finish_blast(origin)
	qdel(third)
	qdel(fourth)

/datum/unit_test/heat_warheads/proc/check_overpenetration()
	var/turf/start = run_loc_floor_bottom_left
	var/mob/living/carbon/human/first = human_at(get_step(start, EAST))
	var/mob/living/carbon/human/second = human_at(get_step(first, EAST))
	var/obj/vehicle/sealed/mecha/modular/premade/security/mech = allocate(/obj/vehicle/sealed/mecha/modular/premade/security, get_step(second, EAST))
	// The bullet signal reports the frame's share after the cockpit split.
	// Close the cockpit to penetration so this shot measures the entire incoming jet.
	mech.mecha_flags |= CANNOT_OVERPENETRATE
	RegisterSignal(mech, COMSIG_ATOM_BULLET_ACT, PROC_REF(record_hit))
	var/atom/movable/projectile/rocket = new(start)
	rocket.generate_bullet(/datum/ammo/rocket/recoilless/heat)
	rocket.accuracy = 300
	rocket.fire_at(first, null, start, angle = 90)
	TEST_ASSERT_EQUAL(delivered[first], 30, "Unexpected initial damage transfer")
	TEST_ASSERT_EQUAL(delivered[second], 25.5, "Jet failed to pass through the first human")
	TEST_ASSERT_EQUAL(hits, 1, "Jet failed to hit the mech exactly once")
	TEST_ASSERT_EQUAL(jet_damage + delivered[first] + delivered[second], 200, "Lost or duplicated damage through two people")
	TEST_ASSERT(abs(jet_penetration - 216.75) < 0.01, "Passing through people did not consume AP")
	TEST_ASSERT_EQUAL(jet_angle, 90, "Jet changed direction")
	TEST_ASSERT_EQUAL(weapon, start, "Jet lost the original source")

	mech.mecha_flags &= ~CANNOT_OVERPENETRATE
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
	TEST_ASSERT_EQUAL(delivered[edge], 27, "Jet failed to reach the third tile north")
	TEST_ASSERT_EQUAL(delivered[beyond], 0, "Jet travelled beyond its short range")
	finish_blast(origin)

/// The Durand splits one cockpit hit across the occupants before its facing modifier.
/datum/unit_test/heat_warheads/proc/check_durand()
	var/turf/center = get_step(run_loc_floor_bottom_left, NORTHEAST)
	for(var/count in 0 to 2)
		var/obj/vehicle/sealed/mecha/ntf/durand/mech = allocate(/obj/vehicle/sealed/mecha/ntf/durand, center)
		var/list/crew = list()
		for(var/i in 1 to count)
			var/mob/living/carbon/human/pilot = human_at(center)
			pilot.forceMove(mech)
			mech.add_occupant(pilot)
			crew += pilot
		mech.setDir(WEST)
		var/start = mech.obj_integrity
		fire_at_target(mech)
		var/hull = start - mech.obj_integrity
		for(var/mob/living/carbon/human/pilot in crew)
			TEST_ASSERT(abs(delivered[pilot] - 90.525 / count) < 0.11, "Durand crew got the wrong share")
		TEST_ASSERT(abs(hull - 30 * 0.75) < 0.11, "Durand frame damage changed with crew count or ignored frontal armor")
		finish_blast(center)
		log_test("Durand: [count] crew, [hull] jet, [start - mech.obj_integrity] total hull damage")
		for(var/mob/living/carbon/human/pilot in crew)
			mech.remove_occupant(pilot)
			qdel(pilot)
		qdel(mech)

/// Fire through the Hades' overlapping chassis and collision box. The carrier
/// must detonate, and the jet must register once regardless of contact order.
/datum/unit_test/heat_warheads/proc/check_vehicle()
	var/turf/center = get_ranged_target_turf(run_loc_floor_bottom_left, NORTHEAST, 2)
	var/obj/vehicle/sealed/armored/multitile/medium/tank = allocate(/obj/vehicle/sealed/armored/multitile/medium, center)
	tank.setDir(WEST)
	for(var/ammo_type in list(/datum/ammo/rocket/recoilless/heat, /datum/ammo/rocket/recoilless/heat/exosuit))
		var/start = tank.obj_integrity
		fire_at_target(tank, ammo_type, get_ranged_target_turf(center, WEST, 2))
		finish_blast(center)
		TEST_ASSERT_EQUAL(start - tank.obj_integrity, ammo_type == /datum/ammo/rocket/recoilless/heat ? 110 : 66, "Carrier bounced or jet hit the same vehicle twice")
	qdel(tank)
#endif
