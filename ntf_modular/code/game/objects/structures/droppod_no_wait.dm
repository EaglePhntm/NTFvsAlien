// Drop pods can launch from round start: no "the ship has not yet reached the combat area" wait.
// TGMC holds drop pods until the mode's deploy time lock has passed. This file only overrides; droppod.dm and
// droppod_control.dm are left as they are.

/// Every drop pod starts ready to launch.
/obj/structure/droppod/Initialize(mapload)
	. = ..()
	operation_started = TRUE
	update_icon()

/// The launch computer's "launch all" works from round start too.
/obj/machinery/computer/droppod_control/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(action != "launchall")
		return ..()
	if(machine_stat & (NOPOWER|BROKEN))
		return TRUE
	log_game("[usr] has dropped all currently linked droppods, total:[LAZYLEN(linked_pods)]")
	for(var/obj/structure/droppod/pod AS in linked_pods)
		if(!length(pod.buckled_mobs))
			continue
		var/predroptime = rand(3, 1 SECONDS) // staggered a little, like TGMC's own
		addtimer(CALLBACK(pod, TYPE_PROC_REF(/obj/structure/droppod, start_launch_pod), pod.buckled_mobs[1]), predroptime)
	LAZYCLEARLIST(linked_pods)
	return TRUE

// Unit test, only in unit test builds. Build with -DDROPPOD_NO_WAIT_TEST_FOCUS to run it.
#if defined(UNIT_TESTS)
#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif
/datum/unit_test/droppod_no_wait
#ifdef DROPPOD_NO_WAIT_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/droppod_no_wait/Run()
	var/obj/structure/droppod/pod = allocate(/obj/structure/droppod, run_loc_floor_bottom_left)
	TEST_ASSERT(pod.operation_started, "a new drop pod still waits for the ship to reach the combat area")
	if(pod.launch_allowed)
		TEST_ASSERT(findtext(pod.icon_state, "_active"), "a ready drop pod shows as [pod.icon_state], not active")
#endif
