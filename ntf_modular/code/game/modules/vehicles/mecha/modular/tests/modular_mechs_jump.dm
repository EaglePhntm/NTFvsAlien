// Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/*
 * Jumping, crawling and clambering over low cover, and crashing through windows mid-jump.
 */

/// A powered, piloted exosuit of `type` at `where`, facing east.
/datum/unit_test/proc/allocate_jumping_mech(type, turf/where)
	var/obj/vehicle/sealed/mecha/modular/mech = allocate(type, where)
	var/mob/living/carbon/human/pilot = allocate_pilot(where)
	pilot.forceMove(mech)
	mech.add_occupant(pilot)
	mech.power = MECH_POWER_ON
	mech.setDir(EAST)
	return mech

/// Gives `mech` a full run-up, as if it had just taken several steps east.
/proc/modular_mech_test_run_up(obj/vehicle/sealed/mecha/modular/mech)
	mech.momentum = MECH_JUMP_MAX_MOMENTUM
	mech.last_step_time = world.time
	mech.last_step_dir = EAST

/// Deletes `mech` and its pilots, so no pilot is left standing in the way of the next test.
/proc/modular_mech_test_scrap(obj/vehicle/sealed/mecha/modular/mech)
	for(var/mob/living/pilot in mech.occupants)
		mech.remove_occupant(pilot)
		qdel(pilot)
	qdel(mech)

/// One step `direction` by `mech`'s pilot, whatever the move cooldown.
/proc/modular_mech_test_step(obj/vehicle/sealed/mecha/modular/mech, direction)
	// A fall can throw the pilot out: then there's no one to step it.
	if(!LAZYLEN(mech.occupants))
		return FALSE
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	return mech.vehicle_move(mech.occupants[1], direction)

/// Damage across all of `mech`'s parts, and its frame.
/proc/modular_mech_test_total_damage(obj/vehicle/sealed/mecha/modular/mech)
	. = mech.max_integrity - mech.obj_integrity
	for(var/obj/item/mech_part/part as anything in mech.get_parts())
		. += part.get_total_damage()

/datum/unit_test/modular_mech_jumping

/datum/unit_test/modular_mech_jumping/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/turf/one_ahead = locate(corner.x + 1, corner.y, corner.z)
	var/turf/two_ahead = locate(corner.x + 2, corner.y, corner.z)
	var/turf/three_ahead = locate(corner.x + 3, corner.y, corner.z)
	var/obj/structure/table/table = allocate(/obj/structure/table, one_ahead)

	// Light exosuit, running: a long jump clears the table and lands beyond it, safely.
	var/obj/vehicle/sealed/mecha/modular/premade/light/light = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/light, corner)
	var/mob/living/light_pilot = light.occupants[1]
	modular_mech_test_run_up(light)
	var/potential = light.get_jump_potential()
	TEST_ASSERT(potential >= MECH_JUMP_SAFE_POTENTIAL, "A running light exosuit's jump potential is only [potential]")
	light.momentum = 0
	TEST_ASSERT(light.get_jump_potential() < potential, "A standing jump is as good as a running one")
	modular_mech_test_run_up(light)
	var/ground_z = light.pixel_z
	light.try_jump(light_pilot)
	// The rise and fall are one animation: the exosuit's own height is back to the ground already.
	TEST_ASSERT_EQUAL(light.pixel_z, ground_z, "The jump leaves the exosuit hanging in the air")
	// The jump only lifts it: the pilot steers it over, two steps on a long jump and no more.
	TEST_ASSERT(light.jumping && light.loc == corner, "The jump moved the exosuit by itself")
	modular_mech_test_step(light, EAST)
	modular_mech_test_step(light, EAST)
	TEST_ASSERT_EQUAL(light.loc, two_ahead, "The light exosuit didn't jump the table")
	TEST_ASSERT(light.jumping, "The jump ended before the second airborne step finished")
	light.vehicle_move(light_pilot, EAST)
	TEST_ASSERT(light.jumping && light.loc == two_ahead, "Moving on cooldown caused an early landing")
	modular_mech_test_step(light, EAST)
	TEST_ASSERT_EQUAL(light.loc, three_ahead, "The first ground step stalled behind the landing timer")
	TEST_ASSERT_EQUAL(light.momentum, MECH_JUMP_MAX_MOMENTUM, "A clean landing lost the run-up")
	TEST_ASSERT(!light.flipped, "A safe jump knocked the exosuit over")
	TEST_ASSERT(!light.jumping && !(light.pass_flags & PASS_LOW_STRUCTURE), "The exosuit is still in the air after landing")
	TEST_ASSERT(TIMER_COOLDOWN_RUNNING(light, COOLDOWN_MECHA_JUMP), "Jumping has no cooldown")
	TEST_ASSERT_EQUAL(light.pixel_z, ground_z, "The exosuit didn't come back down")
	modular_mech_test_scrap(light)

	// Combat exosuit: a short hop up onto the table.
	var/obj/vehicle/sealed/mecha/modular/premade/combat/combat = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/combat, corner)
	modular_mech_test_run_up(combat)
	potential = combat.get_jump_potential()
	TEST_ASSERT(potential >= MECH_JUMP_MIN_POTENTIAL && potential < MECH_JUMP_LONG_POTENTIAL, "A combat exosuit's jump potential is [potential], not a short hop")
	combat.try_jump(combat.occupants[1])
	modular_mech_test_step(combat, EAST)
	TEST_ASSERT_EQUAL(combat.loc, one_ahead, "The combat exosuit didn't hop onto the table")
	var/obj/structure/table/second_table = allocate(/obj/structure/table, two_ahead)
	combat.bumpsmash = FALSE
	modular_mech_test_step(combat, EAST)
	TEST_ASSERT_EQUAL(combat.loc, one_ahead, "A short jump let the next ground step pass through a table")
	TEST_ASSERT(!combat.jumping && !(combat.pass_flags & PASS_LOW_STRUCTURE), "The short jump didn't land before the next step")
	qdel(second_table)
	modular_mech_test_scrap(combat)

	// Power loader: no real jump. It hops on the spot, and clambers over the table instead.
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/loader = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/powerloader, corner)
	TEST_ASSERT(loader.get_jump_potential() < MECH_JUMP_MIN_POTENTIAL, "The power loader can jump")
	loader.setDir(NORTH)
	loader.try_jump(loader.occupants[1])
	modular_mech_test_step(loader, NORTH)
	TEST_ASSERT_EQUAL(loader.loc, corner, "The power loader's hop moved it")
	loader.touch_down()
	TIMER_COOLDOWN_END(loader, COOLDOWN_MECHA_JUMP)
	loader.setDir(EAST)
	loader.try_jump(loader.occupants[1])
	TEST_ASSERT(!loader.climbing, "The power loader is still clambering")
	TEST_ASSERT(loader.loc == corner || loader.loc == one_ahead, "Clambering took the power loader somewhere odd")
	modular_mech_test_scrap(loader)

	// Spider legs: walking into the table crawls over it, with auto crawl on.
	var/obj/vehicle/sealed/mecha/modular/premade/pod/crawler = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/pod, corner)
	TEST_ASSERT(crawler.get_crawling_legs(), "The pod exosuit has no spider legs")
	TEST_ASSERT(crawler.get_jump_potential(TRUE) >= MECH_JUMP_MIN_POTENTIAL, "The pod exosuit is too heavy to crawl over a table")
	crawler.Bump(table)
	sleep(MECH_CRAWL_TIME + 5)
	TEST_ASSERT_EQUAL(crawler.loc, one_ahead, "Walking into the table didn't crawl over it")
	crawler.forceMove(corner)
	crawler.auto_crawl = FALSE
	crawler.Bump(table)
	sleep(MECH_CRAWL_TIME + 5)
	TEST_ASSERT_EQUAL(crawler.loc, corner, "The crawler crawled over the table with auto crawl off")
	modular_mech_test_scrap(crawler)
	qdel(table)

/datum/unit_test/modular_mech_jump_windows

/datum/unit_test/modular_mech_jump_windows/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/turf/one_ahead = locate(corner.x + 1, corner.y, corner.z)
	var/turf/two_ahead = locate(corner.x + 2, corner.y, corner.z)

	// A reinforced window goes to pieces under a jumping exosuit.
	var/obj/structure/window/framed/mainship/window = allocate(/obj/structure/window/framed/mainship, one_ahead)
	var/obj/vehicle/sealed/mecha/modular/premade/light/light = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/light, corner)
	modular_mech_test_run_up(light)
	light.try_jump(light.occupants[1])
	modular_mech_test_step(light, EAST)
	TEST_ASSERT(QDELETED(window), "The jump didn't break the reinforced window")
	modular_mech_test_step(light, EAST)
	light.touch_down()
	TEST_ASSERT_EQUAL(light.loc, two_ahead, "The exosuit didn't jump through the window")

	// The shared animation timer still runs after early touchdown. It must come and go
	// before a new jump can start, even if the test resets the cooldown manually.
	var/datum/component/jump/modular_mech/jumper = light.get_jump_component()
	TEST_ASSERT(jumper.awaiting_landing_timer, "Early touchdown didn't account for the shared timer")
	TIMER_COOLDOWN_END(light, COOLDOWN_MECHA_JUMP)
	TEST_ASSERT(!light.try_jump(light.occupants[1]), "The exosuit jumped before its previous timer cleared")
	sleep(jumper.jump_duration + 0.5 SECONDS)
	TEST_ASSERT(!jumper.awaiting_landing_timer && !light.jumping, "The shared timer didn't clear after early touchdown")
	for(var/obj/structure/window_frame/frame in one_ahead)
		qdel(frame)
	for(var/obj/item/shard/shard in one_ahead)
		qdel(shard)

	// A toughened one stops it dead.
	light.forceMove(corner)
	light.setDir(EAST)
	TIMER_COOLDOWN_END(light, COOLDOWN_MECHA_JUMP)
	var/obj/structure/window/framed/mainship/toughened/tough = allocate(/obj/structure/window/framed/mainship/toughened, one_ahead)
	var/damage_before = modular_mech_test_total_damage(light)
	modular_mech_test_run_up(light)
	light.try_jump(light.occupants[1])
	modular_mech_test_step(light, EAST)
	TEST_ASSERT(!QDELETED(tough), "The jump broke a toughened window")
	TEST_ASSERT_EQUAL(light.loc, corner, "The exosuit got past a toughened window")
	modular_mech_test_step(light, EAST)
	TEST_ASSERT_EQUAL(light.loc, corner, "The exosuit carried on after slamming into the window")
	TEST_ASSERT(modular_mech_test_total_damage(light) > damage_before, "Slamming into the window didn't hurt the exosuit")

/datum/unit_test/modular_mech_pivot_turn

/// Light legs and quadlegs pivot turn by default: they step off on the same step they turn. Other
/// legs turn on the spot first. The pilot can switch it either way.
/datum/unit_test/modular_mech_pivot_turn/Run()
	var/turf/corner = run_loc_floor_bottom_left
	var/turf/above = locate(corner.x, corner.y + 1, corner.z)
	var/obj/vehicle/sealed/mecha/modular/premade/light/light = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/light, corner)
	TEST_ASSERT(light.uses_pivot_turn(), "Light legs don't pivot turn")
	modular_mech_test_step(light, NORTH)
	TEST_ASSERT_EQUAL(light.loc, above, "Turning north didn't step the light exosuit north")
	TEST_ASSERT_EQUAL(light.dir, NORTH, "The light exosuit didn't turn north")
	light.pivot_turn_choice = FALSE
	modular_mech_test_step(light, EAST)
	TEST_ASSERT_EQUAL(light.loc, above, "Pivot turning switched off, the light exosuit still stepped off as it turned")
	modular_mech_test_scrap(light)

	var/obj/vehicle/sealed/mecha/modular/premade/combat/combat = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/combat, corner)
	TEST_ASSERT(!combat.uses_pivot_turn(), "Combat legs pivot turn")
	modular_mech_test_step(combat, NORTH)
	TEST_ASSERT_EQUAL(combat.loc, corner, "The combat exosuit stepped off as it turned")
	TEST_ASSERT_EQUAL(combat.dir, NORTH, "The combat exosuit didn't turn")
	modular_mech_test_scrap(combat)

	var/obj/vehicle/sealed/mecha/modular/premade/pod/pod = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/pod, corner)
	TEST_ASSERT(pod.uses_pivot_turn(), "Quadlegs don't pivot turn")
	modular_mech_test_scrap(pod)

/datum/unit_test/modular_mech_exit_time

/// Getting out takes as long as the chassis takes to climb into.
/datum/unit_test/modular_mech_exit_time/Run()
	var/obj/vehicle/sealed/mecha/modular/premade/powerloader/loader = allocate_jumping_mech(/obj/vehicle/sealed/mecha/modular/premade/powerloader, run_loc_floor_bottom_left)
	loader.hatch_locked = TRUE
	loader.resisted_against(loader.occupants[1])
	TEST_ASSERT_EQUAL(loader.exit_delay, loader.body.climb_time, "Getting out doesn't take the chassis's climb time")
	modular_mech_test_scrap(loader)

#endif
