// Whoever a xeno hauls is off the ground, so they don't set off what that xeno's own hive has put there.

/// Whether a xeno of our hive is hauling them.
/atom/proc/is_carried_by_sister(atom/movable/crosser)
	if(!ishuman(crosser) || !HAS_TRAIT(crosser, TRAIT_HAULED))
		return FALSE
	var/mob/living/carbon/human/hauled = crosser
	return hauled.devouring_mob && issamexenohive(hauled.devouring_mob)

/obj/structure/xeno/acidwell/on_cross(datum/source, atom/movable/A, oldloc, oldlocs)
	if(is_carried_by_sister(A))
		return
	return ..()

/obj/structure/xeno/acid_mine/oncrossed(datum/source, atom/movable/A, oldloc, oldlocs)
	if(is_carried_by_sister(A))
		return
	return ..()

/obj/item/clothing/mask/facehugger/HasProximity(atom/movable/AM)
	if(is_carried_by_sister(AM))
		return FALSE
	return ..()

/obj/alien/egg/should_proc_burst(mob/living/carbon/carbon_mover)
	return !is_carried_by_sister(carbon_mover) && ..()

// Sticky weeds slow down whoever walks through them.
/obj/alien/weeds/slow_down_crosser(atom/movable/crosser, slow_amount = cross_slowdown)
	if(is_carried_by_sister(crosser))
		return
	return ..()

// Hive buildings tell the whole hive when a hostile comes near.
/obj/structure/xeno/HasProximity(atom/movable/hostile)
	if(is_carried_by_sister(hostile))
		return
	return ..()

/obj/structure/xeno/hivemindcore/hivemind_proxy_alert(datum/source, atom/movable/hostile)
	if(is_carried_by_sister(hostile))
		return
	return ..()

/obj/structure/xeno/xeno_turret/scan()
	. = ..()
	for(var/mob/living/carbon/human/target in potential_hostiles)
		if(is_carried_by_sister(target))
			potential_hostiles -= target

// Puddles of acid
/mob/living/carbon/human/acid_spray_entered(datum/source, obj/effect/xenomorph/spray/acid_spray, acid_damage, slow_amt)
	if(HAS_TRAIT(src, TRAIT_HAULED) && devouring_mob)
		// Nobody knows whose it is once its maker is gone, so then it counts as ours.
		if(!acid_spray.xeno_owner || acid_spray.xeno_owner.issamexenohive(devouring_mob))
			return
	return ..()

#if defined(UNIT_TESTS)

// code/modules/unit_tests takes this one away again at its end.
#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/// Hauled people don't set off their hauler's traps, but do set off those of other hives.
/datum/unit_test/hauled_over_traps

/datum/unit_test/hauled_over_traps/Run()
	var/mob/living/carbon/xenomorph/runner/hauler = allocate(/mob/living/carbon/xenomorph/runner)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	var/obj/structure/xeno/trap/ours = allocate(/obj/structure/xeno/trap, run_loc_floor_bottom_left, hauler.get_xeno_hivenumber())
	var/obj/structure/xeno/trap/theirs = allocate(/obj/structure/xeno/trap, run_loc_floor_bottom_left, XENO_HIVE_ALPHA)
	TEST_ASSERT(!ours.is_carried_by_sister(victim), "Somebody on foot counts as carried")
	hauler.eaten_mob = victim
	victim.handle_haul(hauler)
	TEST_ASSERT(ours.is_carried_by_sister(victim), "They'd set off a trap of the hive that carries them")
	TEST_ASSERT(!theirs.is_carried_by_sister(victim), "They're safe from another hive's trap")
	ours.trap_type = TRAP_ACID_WEAK
	ours.trigger_trap(null, victim)
	TEST_ASSERT(ours.trap_type == TRAP_ACID_WEAK, "They set off the trap")
	var/obj/alien/egg/our_egg = allocate(/obj/alien/egg/hugger, run_loc_floor_bottom_left, hauler.get_xeno_hivenumber())
	TEST_ASSERT(!our_egg.should_proc_burst(victim), "They'd make an egg burst")
	victim.handle_unhaul()
	TEST_ASSERT(!ours.is_carried_by_sister(victim), "They're still safe after being put down")
	TEST_ASSERT(our_egg.should_proc_burst(victim), "Eggs ignore them after they've been put down")

#endif
