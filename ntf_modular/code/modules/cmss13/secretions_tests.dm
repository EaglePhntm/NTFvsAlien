#if defined(UNIT_TESTS)

/// The resin menu picks by position, so every caste's list has to match it.
/datum/unit_test/resin_menu_order

/datum/unit_test/resin_menu_order/Run()
	for(var/ability_type in typesof(/datum/action/ability/activable/xeno/secrete_resin))
		var/datum/action/ability/activable/xeno/secrete_resin/ability = new ability_type
		ability.sort_buildable_structures()
		for(var/i in 1 to length(GLOB.resin_images_list))
			var/menu_name = GLOB.resin_images_list[i]
			var/path = LAZYACCESS(ability.buildable_structures, i)
			TEST_ASSERT_EQUAL(GLOB.xeno_resin_keys[path], menu_name, "[ability_type] builds [path] for the menu's [menu_name]")
		qdel(ability)

/// Maturing keeps the design abilities, and evolving keeps what counts towards the limits.
/datum/unit_test/builder_growing_up

/datum/unit_test/builder_growing_up/Run()
	var/mob/living/carbon/xenomorph/drone/builder = allocate(/mob/living/carbon/xenomorph/drone)
	builder.upgrade_xeno(XENO_UPGRADE_PRIMO, TRUE)
	for(var/path in list(/datum/action/ability/activable/xeno/place_design, /datum/action/ability/activable/xeno/place_mark, /datum/action/ability/xeno_action/follow_marks))
		TEST_ASSERT_NOTNULL(builder.actions_by_path[path], "Maturing took away [path]")

	var/obj/alien/resin/design/speed_node/node = allocate(/obj/alien/resin/design/speed_node, run_loc_floor_bottom_left, builder.hivenumber, builder)
	LAZYADD(builder.limited_structures, WEAKREF(node))
	LAZYADD(builder.resin_marks, WEAKREF(node))
	var/mob/living/carbon/xenomorph/evolved = builder.finish_evolve(/mob/living/carbon/xenomorph/hivelord)
	TEST_ASSERT(node in evolved.design_nodes, "Evolving lost track of a design node")
	TEST_ASSERT_EQUAL(node.designer, evolved, "The node still belongs to the old body")
	TEST_ASSERT_EQUAL(length(evolved.limited_structures), 1, "Evolving reset the building limits")
	TEST_ASSERT_EQUAL(length(evolved.resin_marks), 1, "Evolving reset the resin marks")
	qdel(evolved)

#endif
