#if defined(UNIT_TESTS)

/// Every cybernetic installs, works, and lets go of its owner when removed.
/datum/unit_test/cybernetics_install_and_remove

/datum/unit_test/cybernetics_install_and_remove/Run()
	for(var/implanter_type in subtypesof(/obj/item/implanter/cybernetic))
		var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
		var/obj/item/implanter/implanter = allocate(implanter_type)
		var/obj/item/implant/cybernetic/implant = implanter.imp
		TEST_ASSERT(implant.install_into(user), "[implant.type] didn't install into [implant.install_zone]")
		implanter.imp = null
		TEST_ASSERT(implant.online, "[implant.type] isn't working once installed")
		qdel(implant)
		TEST_ASSERT(isnull(implant.implant_owner), "[implant.type] kept its owner after removal")

/// A body holds one cybernetic of each kind.
/datum/unit_test/cybernetics_one_per_body

/datum/unit_test/cybernetics_one_per_body/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/meson = allocate(/obj/item/implant/cybernetic/eyes/vision/meson)
	var/obj/item/implant/cybernetic/welding = allocate(/obj/item/implant/cybernetic/eyes/welding)
	var/obj/item/implant/cybernetic/left_legs = allocate(/obj/item/implant/cybernetic/legs)
	var/obj/item/implant/cybernetic/right_legs = allocate(/obj/item/implant/cybernetic/legs)
	var/obj/item/implant/cybernetic/heart = allocate(/obj/item/implant/cybernetic/heart)
	TEST_ASSERT(meson.install_into(user), "Meson optics didn't install")
	TEST_ASSERT(!welding.install_into(user), "A second set of eyes installed")
	TEST_ASSERT(left_legs.install_into(user, BODY_ZONE_L_LEG), "Leg actuators didn't install")
	TEST_ASSERT(!right_legs.install_into(user, BODY_ZONE_R_LEG), "A second set of actuators installed in the other leg")
	TEST_ASSERT(heart.install_into(user), "A heart pump wouldn't fit beside the others")

/// Vision eyes add their vision mode and can switch it off; welding eyes protect fully until removed.
/datum/unit_test/cybernetics_eyes

/datum/unit_test/cybernetics_eyes/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/eyes/vision/meson/meson = allocate(/obj/item/implant/cybernetic/eyes/vision/meson)
	meson.install_into(user)
	user.set_sight(NONE)
	meson.apply_vision(user)
	TEST_ASSERT(user.sight & SEE_TURFS, "Meson optics didn't add meson vision")
	meson.vision_on = FALSE
	user.set_sight(NONE)
	meson.apply_vision(user)
	TEST_ASSERT(!(user.sight & SEE_TURFS), "Meson vision stayed on when switched off")
	qdel(meson)
	var/obj/item/implant/cybernetic/eyes/vision/night/night = allocate(/obj/item/implant/cybernetic/eyes/vision/night)
	night.install_into(user)
	user.lighting_cutoff = 0
	night.apply_vision(user)
	TEST_ASSERT(user.lighting_cutoff >= LIGHTING_CUTOFF_MEDIUM, "Low-light optics didn't raise the light cutoff")
	qdel(night)
	var/before = user.get_eye_protection()
	var/obj/item/implant/cybernetic/eyes/welding/welding = allocate(/obj/item/implant/cybernetic/eyes/welding)
	welding.install_into(user)
	TEST_ASSERT_EQUAL(user.get_eye_protection(), 2, "Flash-hardened optics don't give full eye protection")
	qdel(welding)
	TEST_ASSERT_EQUAL(user.get_eye_protection(), before, "Eye protection stayed after the optics were removed")

/// Leg actuators speed you up; an EMP stops them until they reboot.
/datum/unit_test/cybernetics_legs_and_emp

/datum/unit_test/cybernetics_legs_and_emp/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/legs/legs = allocate(/obj/item/implant/cybernetic/legs)
	var/speed_id = legs.type
	legs.install_into(user)
	TEST_ASSERT(LAZYACCESS(user.movespeed_modification, speed_id), "Leg actuators didn't speed the user up")
	user.emp_act(1)
	TEST_ASSERT(!legs.online, "An EMP didn't knock the actuators offline")
	TEST_ASSERT(!LAZYACCESS(user.movespeed_modification, speed_id), "The speed bonus stayed through an EMP")
	legs.emp_recover()
	TEST_ASSERT(LAZYACCESS(user.movespeed_modification, speed_id), "The speed bonus didn't come back after the reboot")
	qdel(legs)
	TEST_ASSERT(!LAZYACCESS(user.movespeed_modification, speed_id), "The speed bonus stayed after removal")

/// Knuckle plating adds punch damage until removed.
/datum/unit_test/cybernetics_knuckles

/datum/unit_test/cybernetics_knuckles/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/base_damage = user.melee_damage
	var/obj/item/implant/cybernetic/knuckles/knuckles = allocate(/obj/item/implant/cybernetic/knuckles)
	knuckles.install_into(user)
	TEST_ASSERT_EQUAL(user.melee_damage, base_damage + knuckles.damage_bonus, "Knuckle plating didn't add punch damage")
	qdel(knuckles)
	TEST_ASSERT_EQUAL(user.melee_damage, base_damage, "Punch damage stayed raised after removal")

/// The trauma pump doses in crit or severe pain, once per refill, and never while offline.
/datum/unit_test/cybernetics_trauma_pump

/datum/unit_test/cybernetics_trauma_pump/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/heart/heart = allocate(/obj/item/implant/cybernetic/heart)
	heart.install_into(user)
	var/datum/reagent/tracer = heart.dose[1]
	heart.on_pain_changed(user, heart.pain_threshold - 1)
	TEST_ASSERT(!user.reagents.has_reagent(tracer), "Mild pain set off the pump")
	heart.on_pain_changed(user, heart.pain_threshold)
	TEST_ASSERT(user.reagents.has_reagent(tracer), "Severe pain didn't set off the pump")
	user.reagents.clear_reagents()
	user.health = user.health_threshold_crit - 1
	heart.on_stat_changed(user, CONSCIOUS, UNCONSCIOUS)
	TEST_ASSERT(!user.reagents.has_reagent(tracer), "The pump dosed again before refilling")
	COOLDOWN_RESET(heart, refill_cooldown)
	heart.on_stat_changed(user, CONSCIOUS, UNCONSCIOUS)
	TEST_ASSERT(user.reagents.has_reagent(tracer), "Going into crit didn't set off the pump")
	user.reagents.clear_reagents()
	COOLDOWN_RESET(heart, refill_cooldown)
	user.emp_act(1)
	heart.on_stat_changed(user, CONSCIOUS, UNCONSCIOUS)
	TEST_ASSERT(!user.reagents.has_reagent(tracer), "An offline pump dosed")

/// The pry arm deploys jaws into the hand, takes them back, and won't force a bolted airlock.
/datum/unit_test/cybernetics_pry_arm

/datum/unit_test/cybernetics_pry_arm/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/pry_arm/arm = allocate(/obj/item/implant/cybernetic/pry_arm)
	arm.install_into(user)
	arm.activate()
	TEST_ASSERT_EQUAL(user.r_hand, arm.jaws, "The jaws didn't deploy into the right hand")
	COOLDOWN_RESET(arm, activation_cooldown)
	arm.activate()
	TEST_ASSERT_EQUAL(arm.jaws.loc, arm, "The jaws didn't retract")
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock, locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	door.locked = TRUE
	arm.jaws.force_airlock(door, user)
	TEST_ASSERT(door.density, "The jaws forced a bolted airlock")
	door.locked = FALSE

/// Loadout entries install their cybernetic; one that doesn't fit is handed over instead.
/datum/unit_test/cybernetics_loadout

/datum/unit_test/cybernetics_loadout/Run()
	var/found = 0
	for(var/name in GLOB.gear_datums)
		var/datum/gear/entry = GLOB.gear_datums[name]
		if(!ispath(entry.path, /obj/item/implanter/cybernetic))
			continue
		found++
		TEST_ASSERT(entry.cost <= MAX_GEAR_COST, "[name] costs more than a loadout holds")
		var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
		TEST_ASSERT(user.install_loadout_cybernetic(entry.path), "[name] didn't install")
	TEST_ASSERT_EQUAL(found, length(subtypesof(/obj/item/implanter/cybernetic)), "Not every cybernetic is in the loadout")
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	user.install_loadout_cybernetic(/obj/item/implanter/cybernetic/meson_eyes)
	TEST_ASSERT(!user.install_loadout_cybernetic(/obj/item/implanter/cybernetic/night_eyes), "Two sets of eyes installed from the loadout")
	var/obj/item/implanter/handed = (locate(/obj/item/implanter/cybernetic/night_eyes) in user) || (locate(/obj/item/implanter/cybernetic/night_eyes) in get_turf(user))
	TEST_ASSERT(handed, "The cybernetic that didn't fit wasn't handed over")
	allocated += handed

/// Cybernetics turn up as loot.
/datum/unit_test/cybernetics_loot

/datum/unit_test/cybernetics_loot/Run()
	var/obj/effect/landmark/excavation_site_spawner/site = allocate(/obj/effect/landmark/excavation_site_spawner)
	SSexcavation.excavation_site_spawners -= site
	TEST_ASSERT(/datum/excavation_rewards/cybernetics in site.rewards_datums, "Excavation sites can't turn up cybernetics")
	var/turf/spot = locate(run_loc_floor_bottom_left.x + 3, run_loc_floor_bottom_left.y + 3, run_loc_floor_bottom_left.z)
	new /obj/effect/spawner/random/medical/cybernetic(spot)
	var/obj/item/implanter/cybernetic/loot = locate() in spot
	TEST_ASSERT(loot?.imp, "The cybernetic spawner didn't leave a loaded implanter")
	allocated += loot

/// Runs every cybernetics test, one after another (NTF's runner only runs the first focused test).
/datum/unit_test/cybernetics_all
#ifdef CYBERNETICS_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/cybernetics_all/Run()
	if(!focus)
		return
	var/passed = 0
	var/failed = 0
	for(var/test_type in subtypesof(/datum/unit_test) - type)
		if(!findtext("[test_type]", "/datum/unit_test/cybernetics_"))
			continue
		var/datum/unit_test/test = new test_type
		GLOB.current_test = test
		test.Run()
		GLOB.current_test = src
		var/list/entry = list("[test.succeeded ? "PASS" : "FAIL"]: [test_type]")
		for(var/i in 1 to LAZYLEN(test.fail_reasons))
			entry += "\tREASON #[i]: [test.fail_reasons[i]]"
			Fail("[test_type]: [test.fail_reasons[i]]")
		log_test(entry.Join("\n"))
		if(test.succeeded)
			passed++
		else
			failed++
		qdel(test)
	log_test("CYBERNETICS TESTS: [passed] passed, [failed] failed.")

#endif
