// Unit tests for geological surveys and deposit drills. Only compiled into unit test builds.
// NTF's runner only runs one focused test: build with -DGEO_SURVEY_TEST_FOCUS to run this one.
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

/**
 * Runs every geo survey test one after another (the smoke test below and the scripted playthrough),
 * logging each result to tests.log. NTF's runner only runs one focused test, so building with
 * -DGEO_SURVEY_TEST_FOCUS focuses this one.
 */
/datum/unit_test/geo_survey_all
	priority = TEST_DEL_WORLD
#ifdef GEO_SURVEY_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/geo_survey_all/Run()
	if(!focus)
		return
	for(var/test_type in list(/datum/unit_test/geo_survey, /datum/unit_test/geo_survey_playthrough))
		var/datum/unit_test/test = new test_type
		GLOB.current_test = test
		var/started = REALTIMEOFDAY
		test.Run()
		GLOB.current_test = src
		var/list/entry = list("[test.succeeded ? "PASS" : "FAIL"]: [test_type] [(REALTIMEOFDAY - started) / 10]s")
		for(var/i in 1 to LAZYLEN(test.fail_reasons))
			entry += "\tREASON #[i]: [test.fail_reasons[i]]"
			Fail("[test_type]: [test.fail_reasons[i]]")
		log_test(entry.Join("\n"))
		qdel(test)

/datum/unit_test/geo_survey

/datum/unit_test/geo_survey/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human, start)
	user.faction = FACTION_TERRAGOV

	// Vendors that sell binoculars sell locators too, in the same tab, right after them.
	var/list/stock = list("Utility" = list(/obj/item/flashlight = -1, /obj/item/binoculars = 5, /obj/item/compass = -1))
	geo_add_locators(stock)
	var/list/utility = stock["Utility"]
	TEST_ASSERT_EQUAL(utility.Find(/obj/item/survey_locator), 3, "locators weren't added right after binoculars")
	TEST_ASSERT_EQUAL(utility[/obj/item/survey_locator], 5, "locators weren't stocked like binoculars")
	geo_add_locators(stock)
	TEST_ASSERT_EQUAL(length(utility), 4, "locators were added twice")

	// The survey computer: a shallow survey runs, finishes, logs itself and cools down.
	var/obj/machinery/computer/geo_survey/computer = new(locate(start.x + 1, start.y + 4, start.z))
	computer.scatter_drills = 0
	computer.machine_stat &= ~NOPOWER
	TEST_ASSERT(computer.start_survey(GEO_SURVEY_SHALLOW, user), "a shallow survey didn't start")
	TEST_ASSERT(!computer.start_survey(GEO_SURVEY_DEEP, user), "a second survey started while one was running")
	computer.survey_progress = computer.survey_needed
	computer.last_tick = world.time
	computer.process()
	TEST_ASSERT(!computer.survey_type, "the survey didn't finish")
	TEST_ASSERT_EQUAL(length(computer.task_log), 1, "the finished survey wasn't logged")
	TEST_ASSERT(computer.on_cooldown(), "the arrays didn't start cooling down")
	TEST_ASSERT(!computer.start_survey(GEO_SURVEY_SHALLOW, user), "a survey started during cooldown")
	TEST_ASSERT(findtext(computer.screen_html(), "Survey log"), "the screen didn't render")
	for(var/obj/effect/geo_deposit/stray in GLOB.geo_deposits)
		qdel(stray)
	qdel(computer, TRUE)

	// A vein, drilled by an advanced drill.
	var/turf/vein_turf = locate(start.x + 2, start.y + 1, start.z)
	var/obj/effect/geo_deposit/vein = new(vein_turf, DEPOSIT_VEIN)
	var/obj/machinery/deposit_drill/advanced/drill = allocate(/obj/machinery/deposit_drill/advanced, start)
	TEST_ASSERT_EQUAL(drill.bearing_text(vein), "2 meters east, 1 meter north", "wrong precise bearing")
	drill.forceMove(vein_turf)
	drill.lock_on(vein, user)
	TEST_ASSERT_EQUAL(drill.drill_state, DRILL_STATE_DRILLING, "the drill didn't start drilling")
	TEST_ASSERT(drill.anchored, "the drill didn't bolt itself down")
	TEST_ASSERT_EQUAL(drill.faction, FACTION_TERRAGOV, "the drill didn't take its user's faction")

	// Forcing it loose keeps the progress on the deposit.
	drill.last_tick = world.time - drill.drill_time_vein / 2
	drill.process()
	var/half_done = vein.drill_fraction
	TEST_ASSERT(half_done > 0.4 && half_done < 0.6, "drilling progress was [half_done], not about half")
	drill.stop_drilling(TRUE)
	TEST_ASSERT(!vein.drill, "the vein still thinks it's being drilled")
	drill.lock_on(vein, user)
	TEST_ASSERT_EQUAL(vein.drill_fraction, half_done, "progress was lost when drilling stopped")

	drill.last_tick = world.time - drill.drill_time_vein
	drill.process()
	TEST_ASSERT(QDELETED(vein), "the vein wasn't drilled out")
	TEST_ASSERT_EQUAL(drill.drill_state, DRILL_STATE_IDLE, "the drill didn't stop after finishing")
	TEST_ASSERT(!drill.anchored, "the self-bolting drill didn't unbolt")
	TEST_ASSERT(locate(/obj/effect/geo_spent_borehole) in vein_turf, "no spent borehole was left")
	var/obj/structure/closet/crate/ore_haul/vein_crate
	for(var/obj/structure/closet/crate/ore_haul/crate in range(1, vein_turf))
		vein_crate = crate
	TEST_ASSERT(vein_crate, "the vein yielded no crate")
	allocated += vein_crate
	TEST_ASSERT(!(locate(/obj/item/disk/intel_disk/geo_survey) in range(1, vein_turf)), "a vein yielded a disk")
	var/ore_count = 0
	var/ore_value = 0
	for(var/obj/item/ore/ore in vein_crate)
		TEST_ASSERT(ore.assay_value > 0, "[ore] came out of the drill without an assay")
		ore_count++
		ore_value += ore.assay_value
	TEST_ASSERT(ore_count >= 8, "the vein only yielded [ore_count] ores")
	TEST_ASSERT_EQUAL(length(GLOB.geo_depleted_veins), 1, "the mined vein wasn't remembered")
	TEST_ASSERT(!geo_valid_deposit_turf(locate(start.x + 4, start.y + 1, start.z), DEPOSIT_VEIN), "a new vein could grow right next to a mined one")

	// Mapped ore is worth nothing; assayed ore is.
	var/obj/item/ore/gold/mapped_gold = allocate(/obj/item/ore/gold, start)
	TEST_ASSERT_EQUAL(mapped_gold.get_export_value()[1], 0, "un-assayed ore has a sale value")

	// The refinery turns the vein's ore into ingots worth more.
	var/obj/machinery/ore_refinery/refinery = allocate(/obj/machinery/ore_refinery, locate(start.x + 4, start.y + 3, start.z))
	refinery.machine_stat &= ~NOPOWER
	TEST_ASSERT(!refinery.can_refine(mapped_gold), "the refinery takes un-assayed ore")
	var/expected = 0
	for(var/obj/item/ore/ore in vein_crate)
		expected += round(ore.assay_value * GEO_REFINE_MULTIPLIER)
		refinery.queue_ore(ore)
	TEST_ASSERT_EQUAL(length(refinery.queue), ore_count, "not every ore was queued")
	refinery.next_refine = 0
	for(var/i in 1 to ore_count + 1)
		if(!length(refinery.queue))
			break
		refinery.next_refine = 0
		refinery.process()
	TEST_ASSERT(!length(refinery.queue), "the refinery didn't finish")
	refinery.eject_ingots(start)
	var/ingot_value = 0
	for(var/obj/item/research_product/refined_ingots/ingots in start)
		ingot_value += ingots.export_points
		allocated += ingots
	TEST_ASSERT_EQUAL(ingot_value, expected, "ingots are worth the wrong amount")
	TEST_ASSERT(ingot_value > ore_value, "refined ingots aren't worth more than the raw ore")

	// A large deposit, drilled by the basic drill: it needs a wrench, and yields a disk.
	var/turf/major_turf = locate(start.x + 6, start.y + 1, start.z)
	var/obj/effect/geo_deposit/major = new(major_turf, DEPOSIT_MAJOR)
	var/obj/machinery/deposit_drill/basic = allocate(/obj/machinery/deposit_drill, major_turf)
	TEST_ASSERT(!basic.anchored, "the basic drill started anchored")
	basic.lock_on(major, user)
	basic.last_tick = world.time - basic.drill_time_major
	basic.process()
	TEST_ASSERT(QDELETED(major), "the large deposit wasn't drilled out")
	TEST_ASSERT(basic.anchored, "the basic drill unbolted itself")
	var/obj/item/disk/intel_disk/geo_survey/disk = locate() in range(1, major_turf)
	TEST_ASSERT(disk, "the large deposit yielded no disk")
	allocated += disk
	TEST_ASSERT(disk.supply_reward >= 225, "the disk is only worth [disk.supply_reward]")
	var/obj/structure/closet/crate/ore_haul/major_crate = locate() in range(1, major_turf)
	TEST_ASSERT(major_crate, "the large deposit yielded no crate")
	allocated += major_crate

	// Selling: the crate sells whole, the disk sells for its reward.
	var/list/reports = major_crate.supply_export(FACTION_TERRAGOV, user)
	var/sold = 0
	for(var/datum/export_report/report in reports)
		sold += report.points
	TEST_ASSERT(sold > 0, "the ore crate sold for nothing")
	var/list/disk_reports = disk.supply_export(FACTION_TERRAGOV, user)
	TEST_ASSERT(length(disk_reports), "the disk didn't sell")

	for(var/obj/effect/geo_deposit/stray in GLOB.geo_deposits)
		qdel(stray)
	for(var/obj/effect/geo_spent_borehole/hole in world)
		qdel(hole)
	GLOB.geo_depleted_veins.Cut()

#endif
