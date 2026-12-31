/// About what an armored vest gives. The best that NPC colonists and ordinary separatists can have.
GLOBAL_LIST_INIT(worn_out_armor, list(MELEE = 20, BULLET = 30, LASER = 30, ENERGY = 15, BOMB = 15, BIO = 10, FIRE = 15, ACID = 10))

/// Lowers what their suit and helmet protect against to at most this much, and takes away flat damage reduction. Lower values stay as they are.
/mob/living/carbon/human/proc/cap_worn_armor(list/cap)
	for(var/obj/item/worn in list(wear_suit, head))
		var/list/values = worn.soft_armor.getList()
		for(var/kind in values)
			values[kind] = min(values[kind], cap[kind])
		remove_limb_armor(worn) // Their body goes by a copy.
		worn.soft_armor = getArmor(arglist(values))
		worn.hard_armor = getArmor()
		add_limb_armor(worn)

#if defined(UNIT_TESTS)

// code/modules/unit_tests takes this one away again at its end.
#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/// Separatists wear no more armor than they should, and their body knows it.
/datum/unit_test/separatist_armor

/datum/unit_test/separatist_armor/Run()
	var/mob/living/carbon/human/advisor = allocate(/mob/living/carbon/human)
	var/datum/limb/chest = advisor.get_limb(BODY_ZONE_CHEST)
	var/bare = chest.soft_armor.getRating(BULLET)
	var/obj/item/clothing/suit/modular/tdf/heavy/tyr_two/suit = new(advisor)
	advisor.equip_to_slot_or_del(suit, SLOT_WEAR_SUIT)
	advisor.cap_worn_armor(MARINE_ARMOR_MEDIUM)
	var/list/cap = MARINE_ARMOR_MEDIUM
	TEST_ASSERT(suit.soft_armor.getRating(BULLET) == cap[BULLET], "The suit has the wrong armor")
	TEST_ASSERT(!suit.hard_armor.getRating(BULLET), "The suit still has hard armor")
	TEST_ASSERT(chest.soft_armor.getRating(BULLET) == bare + cap[BULLET], "The body went by the old armor")
	advisor.dropItemToGround(suit)
	TEST_ASSERT(chest.soft_armor.getRating(BULLET) == bare, "Taking it off left some armor behind, or took too much")

#endif
