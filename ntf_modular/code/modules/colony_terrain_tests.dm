// Unit tests for moist grass and colony weather. Only compiled into unit test builds.
// NTF's runner only runs one focused test: build with -DCOLONY_TERRAIN_TEST_FOCUS to run this one.
#if defined(UNIT_TESTS)

#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/datum/unit_test/colony_terrain
	priority = TEST_DEL_WORLD
#ifdef COLONY_TERRAIN_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/colony_terrain/Run()
	var/turf/start = run_loc_floor_bottom_left
	var/turf/side = locate(start.x + 1, start.y, start.z)
	var/turf/old_type = side.type
	var/turf/open/ground/grass/grass = side.ChangeTurf(/turf/open/ground/grass)
	TEST_ASSERT(istype(grass), "couldn't make a grass turf")
	TEST_ASSERT(grass.mud_stage == 1, "new grass started at stage [grass.mud_stage]")

	// Walking back and forth wears it down, stage by stage.
	var/mob/living/carbon/human/walker = allocate(/mob/living/carbon/human, start)
	GLOB.mud_wear_multiplier = 1
	var/list/stages_seen = list()
	for(var/i in 1 to 200)
		walker.forceMove(grass)
		walker.forceMove(start)
		stages_seen |= grass.mud_stage
	TEST_ASSERT(grass.mud_stage == 5, "200 steps left the grass at stage [grass.mud_stage], not deep mud")
	TEST_ASSERT(length(stages_seen) == 5, "the grass skipped stages: [stages_seen.Join(", ")]")
	TEST_ASSERT(grass.icon == 'ntf_modular/icons/turf/moist_grass.dmi' && grass.icon_state == "mud5_[grass.mud_variant]", "deep mud shows [grass.icon_state]")
	TEST_ASSERT(grass.name == "deep mud", "deep mud is called [grass.name]")

	// Deep mud slows you down.
	walker.next_move_slowdown = 0
	walker.forceMove(grass)
	TEST_ASSERT(walker.next_move_slowdown >= 1.5, "deep mud only slowed by [walker.next_move_slowdown]")
	walker.forceMove(start)

	// Rain makes it wear faster.
	var/turf/open/ground/grass/wet = locate(start.x + 2, start.y, start.z)
	var/turf/old_wet_type = wet.type
	wet = wet.ChangeTurf(/turf/open/ground/grass)
	GLOB.mud_wear_multiplier = 2
	for(var/i in 1 to 30)
		walker.forceMove(wet)
		walker.forceMove(start)
	TEST_ASSERT(wet.mud_stage >= 3, "30 steps in the rain only reached stage [wet.mud_stage]")
	GLOB.mud_wear_multiplier = 1

	// Mapped-in mud starts muddy.
	var/turf/open/ground/grass/mapped = wet.ChangeTurf(/turf/open/ground/grass/grassy_mud)
	TEST_ASSERT(mapped.mud_stage == 4, "mapped grassy mud started at stage [mapped.mud_stage]")

	// Every weather state works, and clouds dim the daylight.
	var/datum/controller/subsystem/colony_weather/weather = SScolony_weather
	var/list/old_levels = weather.ground_levels
	weather.ground_levels = list(start.z)
	var/area/test_area = get_area(start)
	var/old_ceiling = test_area.ceiling
	test_area.ceiling = CEILING_NONE
	TEST_ASSERT(length(weather.states) == 5, "there are [length(weather.states)] weather states, not 5")
	for(var/state_name in weather.states)
		weather.set_weather(state_name)
		TEST_ASSERT(weather.current?.name == state_name, "couldn't set the weather to [state_name]")
		weather.update_viewers()
		var/list/light = SSdaylight.get_phase_light_state()
		TEST_ASSERT(islist(light) && isnum(light["intensity"]), "the daylight hook broke under [state_name]")
	weather.set_weather("Clear")
	var/clear_light = SSdaylight.get_phase_light_state()["intensity"]
	weather.set_weather("Thunderstorm")
	var/storm_light = SSdaylight.get_phase_light_state()["intensity"]
	TEST_ASSERT(storm_light < clear_light || clear_light <= 0, "a storm ([storm_light]) isn't darker than a clear sky ([clear_light])")
	TEST_ASSERT(GLOB.mud_wear_multiplier > 1, "a storm doesn't make mud wear faster")

	// Lightning hurts whoever it hits.
	var/burn_before = walker.getFireLoss()
	weather.lightning_strike(start)
	TEST_ASSERT(walker.getFireLoss() > burn_before, "lightning didn't burn the person it hit")
	weather.thunder()

	weather.set_weather("Clear", FALSE)
	weather.ground_levels = old_levels
	test_area.ceiling = old_ceiling
	mapped.ChangeTurf(old_wet_type)
	grass.ChangeTurf(old_type)

#endif
