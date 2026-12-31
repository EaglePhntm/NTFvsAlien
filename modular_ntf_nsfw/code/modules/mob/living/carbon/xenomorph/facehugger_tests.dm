#if defined(UNIT_TESTS)

/// Normal huggers can leave several embryos in one host, up to the limit, wherever they are attached.
/datum/unit_test/facehugger_embryos

/datum/unit_test/facehugger_embryos/Run()
	var/old_limit = GLOB.max_larva_count_per_mob
	GLOB.max_larva_count_per_mob = 2
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	var/list/slots = list(SLOT_WEAR_MASK, SLOT_UNDERWEAR, SLOT_SHIRT)
	var/list/embryos_after = list()
	for(var/slot in slots)
		var/obj/item/clothing/mask/facehugger/hugger = allocate(/obj/item/clothing/mask/facehugger)
		host.equip_to_slot(hugger, slot)
		hugger.try_impregnate(host)
		var/embryos = 0
		for(var/obj/item/alien_embryo/embryo in host)
			embryos++
		embryos_after += embryos
	var/takes_more = host.can_be_facehugged(allocate(/obj/item/clothing/mask/facehugger), provoked = TRUE)
	GLOB.max_larva_count_per_mob = old_limit

	TEST_ASSERT_EQUAL(embryos_after[1], 1, "A hugger on the face left no embryo")
	TEST_ASSERT_EQUAL(embryos_after[2], 2, "A second hugger left no embryo")
	TEST_ASSERT_EQUAL(embryos_after[3], 2, "Huggers went past the limit")
	TEST_ASSERT(!takes_more, "A full host can still be hugged")

/// Latching huggers stay on, and normal ones don't become latching ones.
/datum/unit_test/facehugger_latching

/datum/unit_test/facehugger_latching/Run()
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/mask/facehugger/latching/latching = allocate(/obj/item/clothing/mask/facehugger/latching)
	host.equip_to_slot(latching, SLOT_WEAR_MASK)
	latching.try_impregnate(host)
	TEST_ASSERT_EQUAL(host.wear_mask, latching, "A latching hugger fell off like a normal one")
	TEST_ASSERT_EQUAL(latching.wearer, host, "A latching hugger has no wearer")
	latching.kill_hugger()
	TEST_ASSERT_NULL(latching.wearer, "A dead latching hugger still holds on to its wearer")

#endif
