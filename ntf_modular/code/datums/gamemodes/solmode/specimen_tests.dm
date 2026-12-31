#if defined(UNIT_TESTS)

// code/modules/unit_tests takes this one away again at its end.
#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/// Carrying takes both hands and slows the carrier, and all of it ends however the specimen leaves their hands.
/datum/unit_test/specimen_carrying

/datum/unit_test/specimen_carrying/Run()
	var/mob/living/carbon/human/carrier = allocate(/mob/living/carbon/human)
	var/obj/item/specimen/fossil/specimen = allocate(/obj/item/specimen/fossil)
	TEST_ASSERT(carrier.put_in_hands(specimen), "It couldn't be picked up")
	check_carried(specimen, carrier)
	TEST_ASSERT(specimen.shown_flags & MINIMAP_FLAG_XENO, "The hive can't see it being carried")

	carrier.dropItemToGround(specimen)
	check_dropped(specimen, carrier, "dropping it")
	TEST_ASSERT(!(specimen.shown_flags & MINIMAP_FLAG_XENO), "The hive still sees it on the ground")

	carrier.put_in_hands(specimen)
	qdel(specimen.second_grip)
	check_dropped(specimen, carrier, "letting go with one hand")

	var/obj/item/coin/coin = allocate(/obj/item/coin)
	carrier.put_in_l_hand(coin)
	carrier.put_in_r_hand(specimen)
	check_dropped(specimen, carrier, "picking it up with a full hand")
	TEST_ASSERT(carrier.l_hand == coin, "The other item was lost")
	carrier.dropItemToGround(coin)

	// Straight from one person to another.
	var/mob/living/carbon/human/receiver = allocate(/mob/living/carbon/human)
	carrier.put_in_hands(specimen)
	carrier.temporarilyRemoveItemFromInventory(specimen)
	receiver.put_in_hands(specimen)
	TEST_ASSERT(!carrier.has_movespeed_modifier(MOVESPEED_ID_SPECIMEN), "The giver is still slowed")
	check_carried(specimen, receiver)

	receiver.death()
	check_dropped(specimen, receiver, "dying")

	carrier.put_in_hands(specimen)
	var/obj/effect/specimen_tracker/tracker = specimen.tracker
	qdel(specimen)
	TEST_ASSERT(!carrier.has_movespeed_modifier(MOVESPEED_ID_SPECIMEN), "Deleting it left the carrier slowed")
	TEST_ASSERT(!carrier.l_hand && !carrier.r_hand, "Deleting it left a hand full")
	TEST_ASSERT(QDELETED(tracker) && !SSminimaps.removal_cbs[tracker], "Deleting it left its marker")
	TEST_ASSERT(!(specimen in SSspecimens.specimens), "Deleting it left it on the list")

/datum/unit_test/specimen_carrying/proc/check_carried(obj/item/specimen/specimen, mob/living/carbon/human/carrier)
	TEST_ASSERT(specimen.carrier == carrier, "It has the wrong carrier")
	TEST_ASSERT(carrier.l_hand && carrier.r_hand, "It doesn't take both hands")
	TEST_ASSERT(carrier.has_movespeed_modifier(MOVESPEED_ID_SPECIMEN), "The carrier isn't slowed")

/datum/unit_test/specimen_carrying/proc/check_dropped(obj/item/specimen/specimen, mob/living/carbon/human/carrier, how)
	TEST_ASSERT(isturf(specimen.loc), "It isn't on the ground after [how]")
	TEST_ASSERT_NULL(specimen.carrier, "It still has a carrier after [how]")
	TEST_ASSERT_NULL(specimen.second_grip, "It still has a second grip after [how]")
	TEST_ASSERT(!carrier.has_movespeed_modifier(MOVESPEED_ID_SPECIMEN), "The carrier is still slowed after [how]")

/// One specimen pays once, to one side, and can't be hidden.
/datum/unit_test/specimen_payout

/datum/unit_test/specimen_payout/Run()
	var/obj/item/specimen/egg/sold = allocate(/obj/item/specimen/egg)
	TEST_ASSERT(islist(sold.supply_export(FACTION_TERRAGOV)), "It didn't sell")
	var/budget = get_requisitions_budget(FACTION_TERRAGOV)
	TEST_ASSERT(!sold.supply_export(FACTION_TERRAGOV), "It sold twice")
	TEST_ASSERT(get_requisitions_budget(FACTION_TERRAGOV) == budget, "The second sale paid")
	var/mob/living/carbon/xenomorph/runner/claimer = allocate(/mob/living/carbon/xenomorph/runner)
	TEST_ASSERT(!sold.claim_for_hive(claimer), "A sold one was fed to a silo")

	var/obj/item/specimen/egg/fed = allocate(/obj/item/specimen/egg)
	TEST_ASSERT(!fed.is_at_silo(claimer.get_xeno_hivenumber()), "It found a silo where there is none")
	TEST_ASSERT(fed.claim_for_hive(claimer), "The hive couldn't claim it")
	TEST_ASSERT(QDELETED(fed), "The hive's claim left it around")
	TEST_ASSERT(!fed.supply_export(FACTION_TERRAGOV), "One fed to a silo was sold")

	var/obj/item/specimen/egg/hidden = allocate(/obj/item/specimen/egg)
	var/obj/structure/closet/closet = allocate(/obj/structure/closet)
	TEST_ASSERT(!hidden.closet_insertion_allowed(closet), "It fits in a closet")

/// Waves grow with the players, within their limits.
/datum/unit_test/specimen_wave_size

/datum/unit_test/specimen_wave_size/Run()
	TEST_ASSERT(SSspecimens.wave_size(0) == 2, "An empty server gets the wrong amount")
	TEST_ASSERT(SSspecimens.wave_size(30) == 3, "30 players get the wrong amount")
	TEST_ASSERT(SSspecimens.wave_size(200) == 5, "A full server gets the wrong amount")

/// Whatever spot is picked is open, sheltered and on the ground map.
/datum/unit_test/specimen_spots

/datum/unit_test/specimen_spots/Run()
	SSspecimens.find_spots()
	for(var/i in 1 to 20)
		var/turf/spot = SSspecimens.pick_spot()
		if(!spot) // The test map may have no room.
			return
		TEST_ASSERT(isopenturf(spot) && !is_space_or_openspace(spot), "[spot] at [AREACOORD(spot)] isn't a floor")
		TEST_ASSERT(is_ground_level(spot.z), "[AREACOORD(spot)] isn't on the ground map")
		TEST_ASSERT(SSspecimens.is_sheltered_turf(spot), "[AREACOORD(spot)] is out in the open")

#endif

#undef MOVESPEED_ID_SPECIMEN
#undef SPECIMEN_SLOWDOWN
