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

	// Every TGMC weather the extras know, plus the colony's own events, dims the daylight while it's on.
	var/datum/controller/subsystem/colony_weather/weather = SScolony_weather
	var/list/old_levels = weather.ground_levels
	weather.ground_levels = list(start.z)
	var/area/test_area = get_area(start)
	var/old_ceiling = test_area.ceiling
	test_area.ceiling = CEILING_NONE
	weather.apply_effects(null, TRUE)
	var/clear_light = SSdaylight.get_phase_light_state()["intensity"]
	TEST_ASSERT(weather.light_multiplier == 1 && weather.fog_alpha == 0 && GLOB.mud_wear_multiplier == 1, "a clear sky still has weather effects")
	for(var/weather_type in weather.effects_by_type)
		var/datum/weather/test_weather = new weather_type(list(start.z))
		test_weather.stage = MAIN_STAGE
		TEST_ASSERT(weather.effects_by_type_of(test_weather) == weather.effects_by_type[weather_type], "[weather_type] got another weather's effects")
		weather.apply_effects(test_weather, TRUE)
		weather.update_viewers()
		var/light = SSdaylight.get_phase_light_state()["intensity"]
		TEST_ASSERT(light < clear_light || clear_light <= 0, "[weather_type] doesn't dim the daylight ([light] vs [clear_light])")
		test_weather.stage = STARTUP_STAGE
		weather.apply_effects(test_weather)
		TEST_ASSERT(weather.strength == 0.5, "[weather_type] isn't at half strength while it gathers")
		qdel(test_weather)
	// Rain makes mud, and the thunderstorm brings thunder.
	var/datum/weather/storm = new /datum/weather/acid_rain/harmless/colony_storm(list(start.z))
	storm.stage = MAIN_STAGE
	weather.apply_effects(storm, TRUE)
	TEST_ASSERT(GLOB.mud_wear_multiplier > 1, "a storm doesn't make mud wear faster")
	TEST_ASSERT(weather.effects_by_type_of(storm).thunder_min > 0, "the thunderstorm has no thunder")
	// With two weathers going at once, the extras follow the darker one, whichever comes first.
	var/datum/weather/overcast = new /datum/weather/colony_sky/overcast(list(start.z))
	overcast.stage = MAIN_STAGE
	SSweather.processing.Insert(1, overcast)
	SSweather.processing += storm
	weather.update_active()
	TEST_ASSERT(weather.active == storm, "with overcast and a storm both on, the extras follow [weather.active?.name]")
	SSweather.processing -= overcast
	SSweather.processing -= storm
	weather.update_active()
	TEST_ASSERT(isnull(weather.active), "the extras still follow a weather that's gone")
	qdel(overcast)
	qdel(storm)
	// The colony's own events only go on maps that ask for them, so TGMC's maps keep their usual weather.
	for(var/datum/weather/colony_type AS in list(/datum/weather/acid_rain/harmless/colony_storm, /datum/weather/colony_sky/fog, /datum/weather/colony_sky/overcast))
		TEST_ASSERT(initial(colony_type.target_trait) == "weather_colony", "[colony_type] would run on maps that didn't ask for it")

	// Lightning hurts whoever it hits.
	var/burn_before = walker.getFireLoss()
	weather.lightning_strike(start)
	TEST_ASSERT(walker.getFireLoss() > burn_before, "lightning didn't burn the person it hit")
	weather.thunder(FALSE)

	// Out of a test the light eases toward the weather rather than jumping.
	weather.apply_effects(null, TRUE)
	var/datum/weather/easing_storm = new /datum/weather/acid_rain/harmless/colony_storm(list(start.z))
	easing_storm.stage = MAIN_STAGE
	weather.apply_effects(easing_storm)
	TEST_ASSERT(weather.light_multiplier > weather.target_light_multiplier && weather.light_multiplier < 1, "the storm's dimming didn't ease in ([weather.light_multiplier] toward [weather.target_light_multiplier])")
	weather.apply_effects(null, TRUE)
	qdel(easing_storm)
	weather.ground_levels = old_levels
	test_area.ceiling = old_ceiling
	mapped.ChangeTurf(old_wet_type)
	grass.ChangeTurf(old_type)

#endif
