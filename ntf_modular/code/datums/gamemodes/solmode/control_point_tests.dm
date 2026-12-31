#if defined(UNIT_TESTS)

// code/modules/unit_tests takes this one away again at its end.
#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/// Points are claimed, contested, defended and taken by whoever is around them.
/datum/unit_test/control_point_claiming

/datum/unit_test/control_point_claiming/Run()
	var/obj/structure/control_point/point = allocate(/obj/structure/control_point)
	var/list/hive = list(FACTION_XENO_NORMAL = 1)
	var/list/alpha = list(FACTION_XENO_ALPHA = 1)

	point.advance(hive, 20)
	TEST_ASSERT(!point.holder && point.claimant == FACTION_XENO_NORMAL, "It should be half claimed")
	TEST_ASSERT(point.taker == FACTION_XENO_NORMAL, "It should show that it's being claimed")
	var/before = point.progress
	point.advance(hive + alpha, 20)
	TEST_ASSERT(point.contested && point.progress == before, "Enemies who are there together should stop it")
	point.advance(list(), 200)
	TEST_ASSERT(!point.claimant && !point.progress && !point.contested, "Leaving should undo the claim")

	point.advance(hive, 46)
	TEST_ASSERT(point.holder == FACTION_XENO_NORMAL, "One person should have claimed it by now")
	point.advance(alpha, 20)
	TEST_ASSERT(point.holder == FACTION_XENO_NORMAL && point.progress < 100, "It should be half taken")
	TEST_ASSERT(point.taker == FACTION_XENO_ALPHA, "It should show who is taking it")
	point.advance(hive, 46)
	TEST_ASSERT(point.progress == 100, "Its holder should have won it back")
	TEST_ASSERT(!point.taker, "It should have stopped showing that it's being taken")
	point.advance(alpha, 46)
	TEST_ASSERT(!point.holder, "It should have been taken away")
	point.advance(alpha, 46)
	TEST_ASSERT(point.holder == FACTION_XENO_ALPHA, "The other hive should have it now")
	point.advance(list(FACTION_NEUTRAL = 1), 200)
	TEST_ASSERT(point.holder == FACTION_XENO_ALPHA && point.progress == 100, "People without a side took it")

#endif
