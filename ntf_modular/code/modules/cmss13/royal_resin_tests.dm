#if defined(UNIT_TESTS)

/// Boons reach the xenos of their own hive, old and new, and leave no trace once they end
/datum/unit_test/hive_boons

/datum/unit_test/hive_boons/Run()
	var/datum/hive_status/hive = GLOB.hive_datums[XENO_HIVE_ALPHA]
	var/mob/living/carbon/xenomorph/sister = allocate(/mob/living/carbon/xenomorph/runner, null, TRUE, XENO_HIVE_ALPHA)
	var/mob/living/carbon/xenomorph/stranger = allocate(/mob/living/carbon/xenomorph/runner, null, TRUE, XENO_HIVE_BETA)
	var/list/before = get_stats(sister)
	var/evolution_before = get_evolution_gain(sister)

	var/list/datum/hive_boon/boons = list()
	for(var/boon_type in list(/datum/hive_boon/fire, /datum/hive_boon/aggression/major, /datum/hive_boon/evolution))
		boons += hive.start_boon(boon_type)
	var/mob/living/carbon/xenomorph/newcomer = allocate(/mob/living/carbon/xenomorph/runner, null, TRUE, XENO_HIVE_ALPHA)

	for(var/mob/living/carbon/xenomorph/blessed_xeno AS in list(sister, newcomer))
		TEST_ASSERT_EQUAL(blessed_xeno.modify_by_armor(100, FIRE), 0, "Fire still hurts a blessed xeno")
		TEST_ASSERT_EQUAL(get_slash_bonus(blessed_xeno), 10, "A blessed xeno got the wrong slash bonus")
	TEST_ASSERT(stranger.modify_by_armor(100, FIRE) > 0, "Another hive got the fire boon")
	TEST_ASSERT_EQUAL(get_slash_bonus(stranger), 0, "Another hive got the slash boon")

	TEST_ASSERT_EQUAL(get_evolution_gain(sister), evolution_before * 2, "Evolution isn't twice as fast")

	// Being blessed again doesn't stack
	for(var/datum/hive_boon/boon AS in boons)
		boon.add_xeno(sister)
	TEST_ASSERT_EQUAL(get_slash_bonus(sister), 10, "The slash bonus stacked with itself")

	newcomer.transfer_to_hive(XENO_HIVE_BETA)
	TEST_ASSERT(newcomer.modify_by_armor(100, FIRE) > 0, "The fire boon followed a xeno to another hive")
	TEST_ASSERT_EQUAL(get_slash_bonus(newcomer), 0, "The slash boon followed a xeno to another hive")

	for(var/datum/hive_boon/boon AS in boons)
		boon.expire()
	TEST_ASSERT_EQUAL(length(hive.active_boons), 0, "An expired boon is still active")
	TEST_ASSERT_EQUAL(get_slash_bonus(sister), 0, "The slash bonus outlived its boon")
	TEST_ASSERT_EQUAL(get_evolution_gain(sister), evolution_before, "Evolution didn't go back to normal")
	var/list/after = get_stats(sister)
	for(var/stat in before)
		TEST_ASSERT_EQUAL(after[stat], before[stat], "Boons changed [stat] for good")

/datum/unit_test/hive_boons/proc/get_stats(mob/living/carbon/xenomorph/xeno)
	return list(
		"max health" = xeno.maxHealth,
		"melee modifier" = xeno.xeno_melee_damage_modifier,
		"fire armor" = xeno.get_soft_armor(FIRE),
		"fire damage" = xeno.modify_by_armor(100, FIRE),
		"flammability" = !HAS_TRAIT(xeno, TRAIT_NON_FLAMMABLE),
	)

/datum/unit_test/hive_boons/proc/get_evolution_gain(mob/living/carbon/xenomorph/xeno)
	xeno.evolution_stored = 0
	xeno.update_evolving(2)
	return xeno.evolution_stored

/// How much damage signal handlers add to a slash
/datum/unit_test/hive_boons/proc/get_slash_bonus(mob/living/carbon/xenomorph/xeno)
	var/list/damage_mod = list()
	SEND_SIGNAL(xeno, COMSIG_XENOMORPH_ATTACK_LIVING, xeno, 10, damage_mod, list())
	. = 0
	for(var/bonus in damage_mod)
		. += bonus

/// A cluster takes a tower, and the tower is free again once the pylon is gone
/datum/unit_test/relay_pylon

/datum/unit_test/relay_pylon/Run()
	var/datum/hive_status/hive = GLOB.hive_datums[XENO_HIVE_ALPHA]
	var/resin_before = hive.royal_resin
	var/obj/machinery/telecomms/relay/preset/tower/mapcomms/tower = allocate(/obj/machinery/telecomms/relay/preset/tower/mapcomms)
	var/obj/structure/xeno/cm/cluster/cluster = allocate(/obj/structure/xeno/cm/cluster, get_step(run_loc_floor_bottom_left, NORTHEAST), XENO_HIVE_ALPHA)

	tower.capture_with(cluster)
	TEST_ASSERT(QDELETED(cluster), "The cluster is still there after it took a tower")
	TEST_ASSERT(tower.corrupted, "The tower wasn't taken")
	TEST_ASSERT_EQUAL(length(hive.relay_pylons), 1, "The hive doesn't hold the pylon")
	TEST_ASSERT_EQUAL(hive.royal_resin, resin_before + 1, "The first capture gave no royal resin")

	qdel(tower.relay_pylon)
	TEST_ASSERT_NULL(tower.relay_pylon, "The tower still has its lost pylon")
	TEST_ASSERT(!tower.corrupted, "The tower is still taken without a pylon")
	TEST_ASSERT_EQUAL(length(hive.relay_pylons), 0, "The hive still holds a lost pylon")
	hive.royal_resin = resin_before

#endif
