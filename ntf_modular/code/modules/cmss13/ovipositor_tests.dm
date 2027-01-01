#if defined(UNIT_TESTS)

/// A Queen on her own weeds, ready to grow an ovipositor
/datum/unit_test/proc/make_ovipositor_queen()
	var/mob/living/carbon/xenomorph/queen/queen = allocate(/mob/living/carbon/xenomorph/queen)
	allocate(/obj/alien/weeds/node, queen.loc, queen.hivenumber)
	return queen

/// Attaching roots the Queen and swaps her abilities, and detaching puts everything back.
/datum/unit_test/ovipositor_detach

/datum/unit_test/ovipositor_detach/Run()
	var/mob/living/carbon/xenomorph/queen/queen = make_ovipositor_queen()
	var/turf/start = queen.loc
	var/old_icon = queen.icon
	var/old_move_resist = queen.get_move_resist()
	var/datum/action/ability/grow_ability = queen.actions_by_path[/datum/action/ability/xeno_action/grow_ovipositor]
	var/datum/action/ability/detach_ability = queen.actions_by_path[/datum/action/ability/xeno_action/detach_ovipositor]
	var/datum/action/ability/spit_ability = queen.actions_by_path[/datum/action/ability/activable/xeno/xeno_spit]
	var/datum/action/ability/activable/xeno/plant_weeds/weed_ability = queen.actions_by_path[/datum/action/ability/activable/xeno/plant_weeds]
	var/old_weed_cost = weed_ability.ability_cost
	TEST_ASSERT(grow_ability.should_show() && !detach_ability.should_show(), "A standing Queen has the wrong ovipositor ability")

	TEST_ASSERT(queen.attach_ovipositor(), "The Queen didn't attach")
	TEST_ASSERT(!queen.canmove, "An attached Queen can walk")
	TEST_ASSERT(!queen.Move(get_step(queen, EAST)) && queen.loc == start, "An attached Queen was moved")
	TEST_ASSERT(!queen.can_be_pulled(null, INFINITY), "An attached Queen can be pulled")
	TEST_ASSERT(!grow_ability.should_show() && detach_ability.should_show(), "An attached Queen has the wrong ovipositor ability")
	TEST_ASSERT(!spit_ability.can_use_action(TRUE), "An attached Queen can spit")
	TEST_ASSERT(weed_ability.ability_cost > old_weed_cost, "Planting weeds from afar costs no more than before")

	TEST_ASSERT(queen.detach_ovipositor(), "The Queen didn't detach")
	TEST_ASSERT(queen.canmove && !queen.anchored, "A detached Queen is still stuck")
	TEST_ASSERT_EQUAL(queen.icon, old_icon, "A detached Queen kept the ovipositor's sprite")
	TEST_ASSERT_EQUAL(queen.pixel_w, 0, "A detached Queen's sprite is still shifted")
	TEST_ASSERT_EQUAL(queen.get_move_resist(), old_move_resist, "A detached Queen kept her move resist")
	TEST_ASSERT_EQUAL(weed_ability.ability_cost, old_weed_cost, "A detached Queen still pays more for weeds")
	TEST_ASSERT_EQUAL(weed_ability.max_range, 0, "A detached Queen can still plant weeds from afar")
	TEST_ASSERT(!grow_ability.action_cooldown_finished(), "Detaching didn't start the cooldown")
	var/obj/structure/ovipositor/sac = locate() in start
	TEST_ASSERT_NOTNULL(sac, "Detaching left no sac")
	qdel(sac)

/// The eye stays near our weeds, feeds the hive's evolution and goes away with the ovipositor.
/datum/unit_test/queen_eye

/datum/unit_test/queen_eye/Run()
	var/mob/living/carbon/xenomorph/queen/queen = make_ovipositor_queen()
	queen.hive.set_ruler(queen)
	var/old_boost = queen.hive.get_evolution_boost()
	var/old_sight = queen.sight
	queen.attach_ovipositor()
	TEST_ASSERT(queen.hive.get_evolution_boost() > old_boost, "An ovipositor doesn't help the hive evolve")

	var/mob/camera/queen_eye/eye = allocate(/mob/camera/queen_eye, queen.loc, queen)
	TEST_ASSERT_EQUAL(queen.queen_eye, eye, "The Queen didn't get her eye")
	TEST_ASSERT(eye.can_look_at(queen.loc), "The eye can't look at its own weeds")
	eye.relaymove(queen, EAST)
	TEST_ASSERT_EQUAL(eye.loc, get_step(queen, EAST), "The eye didn't move")

	queen.detach_ovipositor()
	TEST_ASSERT(QDELETED(eye) && !queen.queen_eye && !queen.remote_control, "The eye outlived the ovipositor")
	TEST_ASSERT_EQUAL(queen.sight, old_sight, "The Queen kept the eye's sight")

/// Eggs come out next to the Queen, grow once planted on weeds, and stop at the limit.
/datum/unit_test/ovipositor_eggs

/datum/unit_test/ovipositor_eggs/Run()
	var/mob/living/carbon/xenomorph/queen/queen = make_ovipositor_queen()
	queen.attach_ovipositor()
	TEST_ASSERT(queen.lay_ovipositor_egg(), "No egg was laid")
	var/obj/item/xeno_egg/egg = locate() in range(1, queen)
	TEST_ASSERT_NOTNULL(egg, "The egg isn't next to the Queen")
	TEST_ASSERT_EQUAL(egg.hivenumber, queen.hivenumber, "The egg belongs to another hive")

	var/turf/egg_turf = get_step(queen, EAST)
	egg.forceMove(queen.loc)
	for(var/obj/alien/weeds/spread_weeds in egg_turf)
		qdel(spread_weeds)
	TEST_ASSERT(!egg.can_plant(queen, egg_turf, TRUE), "An egg can be planted without weeds")
	allocate(/obj/alien/weeds/node, egg_turf, queen.hivenumber)
	TEST_ASSERT(egg.can_plant(queen, egg_turf, TRUE), "An egg can't be planted on free weeds")
	qdel(egg)

	for(var/i in 1 to 25)
		allocate(/obj/item/xeno_egg, queen.loc, queen.hivenumber)
	TEST_ASSERT(!queen.lay_ovipositor_egg(), "Eggs pile up past the limit")

/// Dying, changing hive, being teleported and being deleted all end it.
/datum/unit_test/ovipositor_forced_off

/datum/unit_test/ovipositor_forced_off/Run()
	var/mob/living/carbon/xenomorph/queen/queen = make_ovipositor_queen()
	var/datum/hive_status/hive = queen.hive
	hive.set_ruler(queen)
	TEST_ASSERT(!hive.ruler_on_ovipositor(), "A standing Queen counts as attached")
	queen.attach_ovipositor()
	TEST_ASSERT(hive.ruler_on_ovipositor(), "The hive doesn't see its Queen's ovipositor")

	queen.forceMove(get_step(queen, EAST))
	TEST_ASSERT(!queen.is_on_ovipositor(), "A teleported Queen is still attached")

	queen.attach_ovipositor()
	queen.transfer_to_hive(XENO_HIVE_CORRUPTED)
	TEST_ASSERT(!queen.is_on_ovipositor(), "A Queen who changed hive is still attached")

	queen.attach_ovipositor()
	queen.death()
	TEST_ASSERT(!queen.is_on_ovipositor() && !queen.anchored, "A dead Queen is still attached")
	TEST_ASSERT_EQUAL(queen.icon, initial(queen.icon), "A dead Queen kept the ovipositor's sprite")

	var/mob/living/carbon/xenomorph/queen/deleted_queen = make_ovipositor_queen()
	deleted_queen.attach_ovipositor()
	qdel(deleted_queen)
	TEST_ASSERT(!deleted_queen.is_on_ovipositor(), "A deleted Queen is still attached")
	for(var/obj/structure/ovipositor/sac in range(3, run_loc_floor_bottom_left))
		qdel(sac)

#endif
