// Reaper unit tests. Only compiled into unit test builds; build with -DREAPER_TEST_FOCUS to run just these.
#if defined(UNIT_TESTS)

#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif
#ifndef TEST_ASSERT_EQUAL
#define TEST_ASSERT_EQUAL(a, b, message) do { \
	var/lhs = ##a; \
	var/rhs = ##b; \
	if (lhs != rhs) { \
		return Fail("Expected [isnull(lhs) ? "null" : lhs] to be equal to [isnull(rhs) ? "null" : rhs].[message ? " [message]" : ""]"); \
	} \
} while (FALSE)
#endif

/// The caste exists in every upgrade, is offered to tier ones, devolves to drone and has its sprites.
/datum/unit_test/reaper_caste

/datum/unit_test/reaper_caste/Run()
	var/list/castes = GLOB.xeno_caste_datums[/datum/xeno_caste/reaper]
	TEST_ASSERT(castes, "No Reaper caste datums")
	for(var/upgrade in list(XENO_UPGRADE_BASETYPE, XENO_UPGRADE_NORMAL, XENO_UPGRADE_PRIMO))
		TEST_ASSERT(castes[upgrade], "No Reaper caste for upgrade [upgrade]")
	var/datum/xeno_caste/reaper/caste = castes[XENO_UPGRADE_BASETYPE]
	TEST_ASSERT_EQUAL(caste.tier, XENO_TIER_TWO, "The Reaper isn't tier two")
	TEST_ASSERT_EQUAL(caste.deevolves_to, /datum/xeno_caste/drone, "The Reaper doesn't devolve to Drone")

	var/mob/living/carbon/xenomorph/drone/drone = allocate(/mob/living/carbon/xenomorph/drone, run_loc_floor_bottom_left)
	TEST_ASSERT(/datum/xeno_caste/reaper in drone.get_evolution_options(), "A Drone can't evolve into a Reaper")
	TEST_ASSERT(!(/datum/xeno_caste/reaper in GLOB.xeno_types_tier_two), "The global tier two list was changed")

	var/list/states = icon_states('ntf_modular/icons/Xeno/castes/reaper.dmi')
	for(var/state in list("Reaper Walking", "Reaper Running", "Reaper Sleeping", "Reaper Knocked Down", "Reaper Dead", "reaper_wounded_1", "reaper_wounded_resting_2", "reaper_wounded_stunned_3", "gibbed-a"))
		TEST_ASSERT(state in states, "reaper.dmi has no '[state]' state")
	var/list/action_states = icon_states('ntf_modular/icons/Xeno/actions/reaper.dmi')
	var/mob/living/carbon/xenomorph/reaper/reaper = allocate(/mob/living/carbon/xenomorph/reaper, run_loc_floor_bottom_left)
	var/found = 0
	for(var/datum/action/ability/activable/xeno/reaper/ability in reaper.actions)
		TEST_ASSERT(ability.action_icon_state in action_states, "[ability.type] has no icon '[ability.action_icon_state]'")
		found++
	TEST_ASSERT_EQUAL(found, 6, "The Reaper doesn't have its six abilities")

/// Passive gain stops at 300, slashes and spending work, and the total caps at 1000.
/datum/unit_test/reaper_flesh

/datum/unit_test/reaper_flesh/Run()
	var/mob/living/carbon/xenomorph/reaper/reaper = allocate(/mob/living/carbon/xenomorph/reaper, run_loc_floor_bottom_left)
	reaper.set_flesh(0)
	reaper.passive_flesh_gain(10)
	TEST_ASSERT_EQUAL(reaper.flesh, 20, "10 seconds of passive gain")
	reaper.passive_flesh_gain(1000)
	TEST_ASSERT_EQUAL(reaper.flesh, REAPER_FLESH_PASSIVE_CAP, "Passive gain went past its cap")
	reaper.add_flesh(5000)
	TEST_ASSERT_EQUAL(reaper.flesh, REAPER_FLESH_MAX, "Flesh went past its maximum")
	reaper.passive_flesh_gain(10)
	TEST_ASSERT_EQUAL(reaper.flesh, REAPER_FLESH_MAX, "Passive gain pulled flesh down to its cap")
	TEST_ASSERT(reaper.use_flesh(400, TRUE), "Couldn't spend flesh")
	TEST_ASSERT_EQUAL(reaper.flesh, 600, "Spending")
	TEST_ASSERT(!reaper.use_flesh(601, TRUE), "Spent more flesh than it had")
	TEST_ASSERT_EQUAL(reaper.flesh, 600, "A failed spend took flesh")

	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	reaper.on_slash(reaper, victim, 20, list())
	TEST_ASSERT_EQUAL(reaper.flesh, 600 + REAPER_FLESH_MELEE_GAIN, "A slash on a human gave no flesh")
	var/mob/living/carbon/xenomorph/drone/sister = allocate(/mob/living/carbon/xenomorph/drone, run_loc_floor_top_right)
	reaper.on_slash(reaper, sister, 20, list())
	TEST_ASSERT_EQUAL(reaper.flesh, 600 + REAPER_FLESH_MELEE_GAIN, "A slash on a xeno gave flesh")

/// Only the permanently dead can be harvested, once, for 150 flesh and four limbs.
/datum/unit_test/reaper_harvest

/datum/unit_test/reaper_harvest/Run()
	var/mob/living/carbon/xenomorph/reaper/reaper = allocate(/mob/living/carbon/xenomorph/reaper, run_loc_floor_bottom_left)
	var/datum/action/ability/activable/xeno/reaper/flesh_harvest/harvest = reaper.actions_by_path[/datum/action/ability/activable/xeno/reaper/flesh_harvest]
	TEST_ASSERT(harvest, "No Flesh Harvest")
	var/mob/living/carbon/human/corpse = allocate(/mob/living/carbon/human, get_step(run_loc_floor_bottom_left, EAST))
	TEST_ASSERT(!harvest.reaper_can_harvest(corpse, TRUE), "Harvested a living human")
	corpse.death()
	TEST_ASSERT(!harvest.reaper_can_harvest(corpse, TRUE), "Harvested a revivable corpse")
	corpse.set_undefibbable()
	TEST_ASSERT(harvest.reaper_can_harvest(corpse, TRUE), "Couldn't harvest a permanently dead corpse")

	reaper.set_flesh(0)
	harvest.finish_harvest(corpse)
	TEST_ASSERT_EQUAL(reaper.flesh, REAPER_HARVEST_GAIN, "Harvest gain")
	for(var/limb_name in list("l_arm", "r_arm", "l_leg", "r_leg"))
		var/datum/limb/limb = corpse.get_limb(limb_name)
		TEST_ASSERT(limb.limb_status & LIMB_DESTROYED, "[limb_name] is still attached")
	TEST_ASSERT(!harvest.reaper_can_harvest(corpse, TRUE), "Harvested the same corpse twice")
	for(var/obj/item/limb/limb_item in range(4, run_loc_floor_bottom_left))
		qdel(limb_item)

/// Bloom tiles hurt enemies and heal the hive; red gas skips the hive.
/datum/unit_test/reaper_tiles

/datum/unit_test/reaper_tiles/Run()
	var/turf/spot = run_loc_floor_top_right
	var/mob/living/carbon/xenomorph/reaper/reaper = allocate(/mob/living/carbon/xenomorph/reaper, run_loc_floor_bottom_left)
	var/mob/living/carbon/xenomorph/drone/sister = allocate(/mob/living/carbon/xenomorph/drone, spot)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human, spot)
	sister.adjustBruteLoss(50)
	sister.adjustFireLoss(50)
	sister.updatehealth()
	var/brute = sister.getBruteLoss()
	var/burn = sister.getFireLoss()
	var/victim_tox = victim.getToxLoss()
	var/obj/effect/xenomorph/reaper_bloom/bloom = new(spot, reaper)
	TEST_ASSERT_EQUAL(sister.getBruteLoss(), brute - REAPER_BLOOM_HEAL, "The bloom didn't heal brute")
	TEST_ASSERT_EQUAL(sister.getFireLoss(), burn - REAPER_BLOOM_HEAL, "The bloom didn't heal burn")
	TEST_ASSERT(victim.getToxLoss() > victim_tox, "The bloom didn't hurt the human")
	TEST_ASSERT(victim.slowdown > 0, "The bloom didn't slow the human")
	qdel(bloom)

	brute = sister.getBruteLoss()
	victim_tox = victim.getToxLoss()
	var/obj/effect/xenomorph/reaper_gas/gas = new(spot, reaper)
	TEST_ASSERT(victim.getToxLoss() > victim_tox, "The gas didn't hurt the human")
	TEST_ASSERT_EQUAL(sister.getBruteLoss(), brute, "The gas hurt a sister")
	qdel(gas)

	TEST_ASSERT_EQUAL(reaper_gas_width(1, 9), 1, "Gas width at the start")
	TEST_ASSERT_EQUAL(reaper_gas_width(5, 9), 2, "Gas width in the middle")
	TEST_ASSERT_EQUAL(reaper_gas_width(9, 9), 3, "Gas width at the end")

	// Each gas tile costs flesh, and the line stops when it runs out.
	var/datum/action/ability/activable/xeno/reaper/red_gas/red_gas = reaper.actions_by_path[/datum/action/ability/activable/xeno/reaper/red_gas]
	reaper.set_flesh(REAPER_GAS_COST * 2)
	var/turf/start = run_loc_floor_bottom_left
	var/turf/other = get_step(start, EAST)
	red_gas.gas_step(list(start, other), 2, NORTH)
	TEST_ASSERT(reaper.flesh < REAPER_GAS_COST, "Red gas didn't spend flesh per tile")
	for(var/obj/effect/xenomorph/reaper_gas/leftover in range(3, start))
		qdel(leftover)

/// The mantle adds armor, soaks damage and stops knockdowns, and takes it all back off.
/datum/unit_test/reaper_mantle

/datum/unit_test/reaper_mantle/Run()
	var/mob/living/carbon/xenomorph/drone/sister = allocate(/mob/living/carbon/xenomorph/drone, run_loc_floor_bottom_left)
	var/armor_before = sister.soft_armor.getRating(BULLET)
	sister.apply_status_effect(/datum/status_effect/reaper_carrion_mantle)
	TEST_ASSERT_EQUAL(sister.soft_armor.getRating(BULLET), armor_before + REAPER_MANTLE_ARMOR, "Mantle armor")
	var/brute = sister.getBruteLoss()
	sister.adjustBruteLoss(50)
	TEST_ASSERT_EQUAL(sister.getBruteLoss(), brute, "The shield didn't soak the hit")
	sister.Knockdown(2 SECONDS)
	TEST_ASSERT(!sister.IsKnockdown(), "A mantled xeno was knocked down")
	sister.remove_status_effect(/datum/status_effect/reaper_carrion_mantle)
	TEST_ASSERT_EQUAL(sister.soft_armor.getRating(BULLET), armor_before, "The mantle armor stayed")
	sister.adjustBruteLoss(10)
	TEST_ASSERT_EQUAL(sister.getBruteLoss(), brute + 10, "Damage still soaked after the mantle")

/// Reanimation: who can be raised, the freshness window, and the hive-wide cooldown.
/datum/unit_test/reaper_revive

/datum/unit_test/reaper_revive/Run()
	GLOB.reaper_revive_cooldown_until.Cut()
	var/mob/living/carbon/xenomorph/reaper/reaper = allocate(/mob/living/carbon/xenomorph/reaper, run_loc_floor_bottom_left)
	var/datum/action/ability/activable/xeno/reaper/reanimate/reanimate = reaper.actions_by_path[/datum/action/ability/activable/xeno/reaper/reanimate]
	TEST_ASSERT(reanimate, "No Reanimate Xeno")
	var/mob/living/carbon/xenomorph/drone/sister = allocate(/mob/living/carbon/xenomorph/drone, get_step(run_loc_floor_bottom_left, EAST))
	reaper.set_flesh(REAPER_FLESH_MAX)
	var/flags = ABILITY_IGNORE_SELECTED_ABILITY
	TEST_ASSERT(!reanimate.can_use_ability(sister, TRUE, flags), "Tried to raise a living sister")
	sister.death()
	TEST_ASSERT(reanimate.can_use_ability(sister, TRUE, flags), "Couldn't start raising a fresh corpse")
	sister.timeofdeath = world.time - REAPER_REVIVE_MAX_DEATH_AGE - 1
	TEST_ASSERT(!reanimate.can_use_ability(sister, TRUE, flags), "Started raising a stale corpse")
	sister.timeofdeath = world.time
	TEST_ASSERT(reaper_can_revive_caste(sister), "A drone counts as unraisable")
	var/mob/living/carbon/xenomorph/queen/queen = allocate(/mob/living/carbon/xenomorph/queen, run_loc_floor_top_right)
	TEST_ASSERT(!reaper_can_revive_caste(queen), "A queen counts as raisable")

	reaper.set_flesh(100)
	var/hivenumber = reaper.get_xeno_hivenumber()
	reanimate.start_hive_cooldown(hivenumber)
	reanimate.ritual_broken(reaper, hivenumber)
	TEST_ASSERT_EQUAL(reaper.flesh, 100 + REAPER_REVIVE_COST, "A broken binding didn't refund the flesh")
	TEST_ASSERT_EQUAL(reaper_revive_cooldown_left(hivenumber), 0, "A broken binding left the hive's cooldown")
	TEST_ASSERT(reanimate.action_cooldown_finished(), "A broken binding left the button on cooldown")

	TEST_ASSERT(reanimate.finish_revive(sister), "The ritual's end didn't raise her")
	TEST_ASSERT(sister.stat != DEAD, "She's still dead")

	reanimate.start_hive_cooldown(reaper.get_xeno_hivenumber())
	TEST_ASSERT(reaper_revive_cooldown_left(reaper.get_xeno_hivenumber()) > 0, "No hive cooldown")
	TEST_ASSERT(!reanimate.action_cooldown_finished(), "The Reaper's own button isn't on cooldown")
	var/mob/living/carbon/xenomorph/reaper/second = allocate(/mob/living/carbon/xenomorph/reaper, run_loc_floor_top_right)
	var/datum/action/ability/activable/xeno/reaper/reanimate/second_reanimate = second.actions_by_path[/datum/action/ability/activable/xeno/reaper/reanimate]
	TEST_ASSERT(!second_reanimate.action_cooldown_finished(), "A new Reaper skipped the hive's cooldown")
	sister.death()
	TEST_ASSERT(!reanimate.can_use_ability(sister, TRUE, flags | ABILITY_IGNORE_COOLDOWN), "Raised during the hive's cooldown")
	GLOB.reaper_revive_cooldown_until.Cut()

/**
 * Runs every Reaper test. NTF's test runner runs only the first focused test it finds, so building
 * with -DREAPER_TEST_FOCUS focuses this one, which runs the rest.
 */
/datum/unit_test/reaper_all
#ifdef REAPER_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/reaper_all/Run()
	if(!focus)
		return
	var/passed = 0
	var/failed = 0
	for(var/test_type in subtypesof(/datum/unit_test) - type)
		if(!findtext("[test_type]", "/datum/unit_test/reaper_"))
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
	log_test("REAPER TESTS: [passed] passed, [failed] failed.")

#endif
