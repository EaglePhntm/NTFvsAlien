/*
 * Fix: the daylight system lit space, which made server startup take minutes and stalled the game
 * on every daylight change.
 *
 * /area/proc/initialize_daylight() makes every area whose ceiling is CEILING_GLASS or lower a daylight
 * area. /area/space has no ceiling (CEILING_NONE), so space on every z-level became a daylight area.
 * At startup SSdaylight then put the daylight overlay on every space turf and feathered it outward
 * (BYOND reported "Infinite loop suspected" in /area/proc/leak_daylight, and the Daylight Controller
 * took 80-110 seconds to initialize). After that, each daylight change set `luminosity` on every space
 * turf in one go, without yielding.
 *
 * Space is already fully lit (base_lighting_alpha = 255) and has its own starlight, so daylight there
 * does nothing visible. This keeps space out of the daylight system.
 */
/area/space/initialize_daylight(mapload = FALSE)
	daylight = FALSE
	return

#if defined(UNIT_TESTS)
/// Space is never a daylight area.
/datum/unit_test/daylight_skip_space

/datum/unit_test/daylight_skip_space/Run()
	for(var/area/space/space_area in SSdaylight.daylight_areas)
		return Fail("[space_area.type] is a daylight area")
#endif
