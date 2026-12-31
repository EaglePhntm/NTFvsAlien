#if defined(UNIT_TESTS)

/// A spill covers as many tiles as it needs, keeps its volume, joins up, and small ones don't last.
/datum/unit_test/puddles

/datum/unit_test/puddles/Run()
	var/turf/center = run_loc_floor_bottom_left
	center.spill(list(/datum/reagent/water = 50))
	var/found = 0
	var/volume = 0
	for(var/obj/effect/decal/cleanable/puddle/puddle in range(5, center))
		found++
		volume += puddle.reagents.total_volume
	TEST_ASSERT_EQUAL(found, 3, "50 units of water should cover three tiles")
	TEST_ASSERT(abs(volume - 50) < 0.5, "Spreading out changed the volume from 50 to [volume]")
	var/obj/effect/decal/cleanable/puddle/middle = locate() in center
	TEST_ASSERT_NOTNULL(middle, "No puddle where the water was spilled")
	TEST_ASSERT(middle.icon_state != "puddle", "Puddles next to each other didn't join up")

	// Fuel has its own puddles, so it must not end up in these.
	center.spill(list(/datum/reagent/fuel = 50))
	TEST_ASSERT(!middle.reagents.has_reagent(/datum/reagent/fuel), "Fuel ended up in a puddle")

	for(var/obj/effect/decal/cleanable/puddle/puddle in range(5, center))
		qdel(puddle)
	center.spill(list(/datum/reagent/water = 1))
	TEST_ASSERT_NULL(locate(/obj/effect/decal/cleanable/puddle) in center, "One unit of water left a puddle")

#endif
