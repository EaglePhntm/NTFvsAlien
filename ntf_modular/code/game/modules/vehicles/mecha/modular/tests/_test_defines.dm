// The unit test assertion macros, for the modular exosuit tests. code/modules/unit_tests/_unit_tests.dm
// #undefs these at its end, and ntf_modular is compiled after it.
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

#ifndef TEST_ASSERT_NOTEQUAL
#define TEST_ASSERT_NOTEQUAL(a, b, message) do { \
	var/lhs = ##a; \
	var/rhs = ##b; \
	if (lhs == rhs) { \
		return Fail("Expected [isnull(lhs) ? "null" : lhs] to not be equal to [isnull(rhs) ? "null" : rhs].[message ? " [message]" : ""]"); \
	} \
} while (FALSE)
#endif

#endif

#if defined(UNIT_TESTS)
/**
 * Runs every modular exosuit test, one after another. NTF's test runner runs only the first
 * focused test it finds, so building with -DMODULAR_MECH_TEST_FOCUS focuses this one test, which
 * runs the rest and reports each result to tests.log.
 */
/// A human to pilot with. It gets a HUD, as a player's mob has: NTF's mech code expects one.
/datum/unit_test/proc/allocate_pilot(atom/location)
	var/mob/living/carbon/human/pilot = location ? allocate(/mob/living/carbon/human, location) : allocate(/mob/living/carbon/human)
	if(!pilot.hud_used)
		pilot.hud_used = new /datum/hud(pilot)
	return pilot

/datum/unit_test/modular_mech_all
	priority = TEST_DEL_WORLD
#ifdef MODULAR_MECH_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/modular_mech_all/Run()
	// Only as a focused run: in a full test run each modular test runs on its own anyway.
	if(!focus)
		return
	var/passed = 0
	var/failed = 0
	for(var/test_type in subtypesof(/datum/unit_test) - type)
		if(!findtext("[test_type]", "/datum/unit_test/modular_mech_"))
			continue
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
		if(test.succeeded)
			passed++
		else
			failed++
		qdel(test)
	log_test("MODULAR MECH TESTS: [passed] passed, [failed] failed.")
#endif
