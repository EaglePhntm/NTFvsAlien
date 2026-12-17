// Unit tests for the colony disasters. Only compiled into unit test builds.
// NTF's runner only runs one focused test: build with -DCOLONY_DISASTER_TEST_FOCUS to run this one.
#if defined(UNIT_TESTS)

#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/datum/unit_test/colony_disasters
	priority = TEST_DEL_WORLD
#ifdef COLONY_DISASTER_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/colony_disasters/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/area/test_area = get_area(start)
	var/old_ceiling = test_area.ceiling
	test_area.ceiling = CEILING_NONE

	// The normal event pool never picks a colony disaster; only their own timer (or an admin) does.
	for(var/datum/round_event_control/colony_disaster/disaster in SSevents.control)
		TEST_ASSERT(!disaster.can_spawn_event(100, null), "[disaster] could be picked by the normal event pool")

	// Nothing to hit: the drone falls back to valuables.
	var/obj/structure/swarm_drone/drone = allocate(/obj/structure/swarm_drone, start)
	drone.lifetime_end = 0
	var/obj/structure/closet/crate/crate = allocate(/obj/structure/closet/crate, locate(start.x + 3, start.y + 2, start.z))
	drone.acquire_target()
	TEST_ASSERT(drone.target == crate, "with nobody around, the drone went for [drone.target || "nothing"] instead of the crate")
	drone.lose_target()

	var/mob/living/carbon/human/friend = allocate(/mob/living/carbon/human, locate(start.x + 1, start.y, start.z))
	friend.faction = FACTION_TERRAGOV
	var/mob/living/carbon/human/enemy = allocate(/mob/living/carbon/human, locate(start.x + 4, start.y, start.z))
	enemy.faction = FACTION_SOM

	// No friendly factions: everyone is a target.
	TEST_ASSERT(drone.can_target(friend) && drone.can_target(enemy), "a fully hostile drone spared someone")

	drone.friendly_factions = list(FACTION_TERRAGOV)
	TEST_ASSERT(!drone.can_target(friend), "a drone targeted a friendly faction")
	TEST_ASSERT(drone.can_target(enemy), "a drone didn't target an enemy in the open")

	// A roof hides you.
	test_area.ceiling = CEILING_METAL
	TEST_ASSERT(!drone.can_target(enemy), "a drone targeted someone under a metal roof")
	test_area.ceiling = CEILING_NONE

	// People come before valuables, even when the crate is closer.
	drone.acquire_target()
	TEST_ASSERT(drone.target == enemy, "a drone locked onto [drone.target || "nothing"] instead of the enemy")
	TEST_ASSERT(GLOB.swarm_drone_claims[enemy] == 1, "the enemy wasn't claimed by the drone")

	// The friend stands right next to the drone: blowing up there would hit them, so it holds off.
	TEST_ASSERT(drone.friendlies_near(get_turf(friend), 2), "the friend wasn't seen as near")
	TEST_ASSERT(!drone.friendlies_near(get_turf(enemy), 2), "a friend was seen near the enemy")

	drone.lose_target()
	TEST_ASSERT(!(enemy in GLOB.swarm_drone_claims), "the claim wasn't cleared")

	// Dead people aren't targets.
	enemy.death()
	TEST_ASSERT(!drone.can_target(enemy), "a drone targeted a dead enemy")

	// Shooting it down blows it up without runtimes.
	drone.take_damage(drone.max_integrity, BRUTE, BULLET)
	TEST_ASSERT(QDELETED(drone), "the drone survived losing all its integrity")

	// The in-character warnings don't runtime.
	colony_disaster_radio(list(FACTION_TERRAGOV, FACTION_SOM), "Sensor Network", "Test broadcast.", start)
	colony_disaster_hive_message("Test hive message.", start)

	// A shell going off: the shrapnel ammo exists and the blast hurts someone nearby.
	TEST_ASSERT(GLOB.ammo_list[/datum/ammo/bullet/colony_artillery_shrapnel], "the shrapnel ammo isn't in the ammo list")
	var/health_before = friend.health
	colony_artillery_detonate(locate(start.x + 2, start.y + 2, start.z), 12)
	sleep(3 SECONDS)
	TEST_ASSERT(QDELETED(friend) || friend.health < health_before, "a shell landing next to someone didn't hurt them")

	test_area.ceiling = old_ceiling

#endif
