/*
 * Fix: humans deleted inside something (a mech, closet, body bag, sleeper...) stayed in
 * GLOB.humans_by_zlevel forever.
 *
 * The list is keyed by the z-level of the turf the human is on, but /mob/living/carbon/human/Destroy()
 * removes the human using its own `z`, which is 0 while it's inside another object. The entry under
 * the real z-level was left behind, so the human could never be garbage collected and was hard
 * deleted instead (a full reference scan, which stalls the server), taking anything it referenced
 * with it.
 *
 * This removes the human from every z-level's list before the normal Destroy() runs.
 */
/mob/living/carbon/human/Destroy()
	for(var/level in GLOB.humans_by_zlevel)
		LAZYREMOVE(GLOB.humans_by_zlevel[level], src)
	return ..()

#if defined(UNIT_TESTS)
/// A human deleted while inside an object leaves no reference in GLOB.humans_by_zlevel.
/datum/unit_test/human_zlevel_leak

/datum/unit_test/human_zlevel_leak/Run()
	var/mob/living/carbon/human/victim = new(run_loc_floor_bottom_left)
	var/obj/structure/closet/box = new(run_loc_floor_bottom_left)
	var/level = "[victim.z]"
	if(!(victim in GLOB.humans_by_zlevel[level]))
		Fail("A new human on z [level] isn't in humans_by_zlevel")
	victim.forceMove(box)
	qdel(victim)
	for(var/key in GLOB.humans_by_zlevel)
		if(victim in GLOB.humans_by_zlevel[key])
			Fail("A human deleted inside [box] is still in humans_by_zlevel\[[key]\]")
	qdel(box)
#endif
