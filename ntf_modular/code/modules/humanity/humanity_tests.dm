#if defined(UNIT_TESTS)

/// Characters in different slots keep their own humanity, cybernetics and therapy cooldown.
/datum/unit_test/humanity_character_slots

/datum/unit_test/humanity_character_slots/Run()
	var/test_ckey = "humanityunittest"
	load_humanity_records()
	var/mob/living/carbon/human/first = allocate(/mob/living/carbon/human)
	first.humanity.load_for(test_ckey, 1)
	var/obj/item/implant/cybernetic/legs/legs = new(first)
	TEST_ASSERT(legs.install_into(first), "The cybernetic didn't install")
	first.humanity.adjust(-30, TRUE)
	first.humanity.last_therapy = world.realtime
	first.humanity.store_record()

	var/mob/living/carbon/human/second = allocate(/mob/living/carbon/human)
	second.humanity.load_for(test_ckey, 2)
	TEST_ASSERT_EQUAL(second.humanity.current, HUMANITY_CAP, "A new character took on another slot's humanity")
	TEST_ASSERT_EQUAL(second.humanity.maximum, HUMANITY_CAP, "A new character took on another slot's cybernetics")
	TEST_ASSERT(second.humanity.can_have_therapy(), "A new character took on another slot's therapy cooldown")

	// Next round: the same character joins again.
	first.humanity.stop_saving()
	GLOB.humanity_join_granted -= "[test_ckey]-1"
	var/mob/living/carbon/human/next_round = allocate(/mob/living/carbon/human)
	next_round.humanity.load_for(test_ckey, 1)
	TEST_ASSERT_EQUAL(next_round.humanity.maximum, HUMANITY_CAP - legs.humanity_cost, "The cybernetic wasn't restored")
	TEST_ASSERT(!next_round.humanity.can_have_therapy(), "The therapy cooldown was lost")

	var/expected = next_round.humanity.current
	var/mob/living/carbon/human/respawned = allocate(/mob/living/carbon/human)
	respawned.humanity.load_for(test_ckey, 1)
	TEST_ASSERT_EQUAL(respawned.humanity.current, expected, "Humanity wasn't restored, or joining paid out twice in a round")
	TEST_ASSERT_EQUAL(respawned.humanity.maximum, HUMANITY_CAP, "Respawning copied the old body's cybernetics")
	TEST_ASSERT_EQUAL(next_round.humanity.maximum, HUMANITY_CAP - legs.humanity_cost, "The old body lost its cybernetics")
	TEST_ASSERT_NULL(next_round.humanity.saved_ckey, "The old body still saves over the new one")

	erase_humanity_record(test_ckey, 1)
	TEST_ASSERT_NULL(get_humanity_record(test_ckey, 1), "Deleting a character kept its record")
	second.humanity.stop_saving()
	respawned.humanity.stop_saving()
	GLOB.humanity_records -= test_ckey
	GLOB.humanity_join_granted -= list("[test_ckey]-1", "[test_ckey]-2")
	save_humanity_records(TRUE)

/// Losing a limb drops its cybernetic and gives the maximum back.
/datum/unit_test/humanity_limb_loss

/datum/unit_test/humanity_limb_loss/Run()
	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/pry_arm/arm = allocate(/obj/item/implant/cybernetic/pry_arm)
	TEST_ASSERT(arm.install_into(user), "The cybernetic didn't install")
	TEST_ASSERT_EQUAL(user.humanity.maximum, HUMANITY_CAP - arm.humanity_cost, "Installing it didn't lower the maximum")
	var/before = user.humanity.current
	var/datum/limb/limb = user.get_limb(BODY_ZONE_R_ARM)
	limb.droplimb()
	TEST_ASSERT(!QDELETED(arm), "The cybernetic was destroyed with the arm")
	TEST_ASSERT(isturf(arm.loc), "The cybernetic didn't drop to the floor")
	TEST_ASSERT_EQUAL(user.humanity.maximum, HUMANITY_CAP, "The maximum didn't come back")
	TEST_ASSERT_EQUAL(user.humanity.current, before - HUMANITY_LOSS_LIMB, "Losing an arm didn't cost exactly one limb")

/// Horrors cost a witness once per cooldown, never the victim, and dying of one isn't charged on top.
/datum/unit_test/humanity_horrors

/datum/unit_test/humanity_horrors/Run()
	var/mob/living/carbon/human/witness = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human)
	TEST_ASSERT(!victim.humanity.witness_horror(victim, HUMANITY_LOSS_SEE_GIB, "test"), "The victim was charged as a witness")
	TEST_ASSERT(witness.humanity.witness_horror(victim, HUMANITY_LOSS_SEE_GIB, "test"), "The witness wasn't charged")
	TEST_ASSERT(!witness.humanity.witness_horror(victim, HUMANITY_LOSS_SEE_GIB, "test"), "The witness was charged twice")
	victim.faction = witness.faction
	witness.humanity.on_any_death(SSdcs, victim)
	TEST_ASSERT_EQUAL(witness.humanity.current, HUMANITY_CAP - HUMANITY_LOSS_SEE_GIB, "The death was charged on top of the horror")

/// Spilled blood starts fresh; tracks, oil and xeno blood never count.
/datum/unit_test/humanity_fresh_blood

/datum/unit_test/humanity_fresh_blood/Run()
	var/obj/effect/decal/cleanable/blood/gibs/gore = allocate(/obj/effect/decal/cleanable/blood/gibs)
	TEST_ASSERT(gore.fresh_until > world.time, "Fresh gore wasn't fresh")
	var/obj/effect/decal/cleanable/blood/gibs/xeno/xeno_gore = allocate(/obj/effect/decal/cleanable/blood/gibs/xeno)
	TEST_ASSERT_EQUAL(xeno_gore.fresh_until, 0, "Xeno gore counted as human blood")

/// Recloning moves cybernetics to the body left behind rather than copying them.
/datum/unit_test/humanity_reclone

/datum/unit_test/humanity_reclone/Run()
	var/mob/living/carbon/human/recloned = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/old_body = allocate(/mob/living/carbon/human)
	var/obj/item/implant/cybernetic/pry_arm/arm = allocate(/obj/item/implant/cybernetic/pry_arm)
	TEST_ASSERT(arm.install_into(recloned), "The cybernetic didn't install")
	recloned.leave_cybernetics_in(old_body)
	TEST_ASSERT_EQUAL(arm.implant_owner, old_body, "The old body didn't get the cybernetic")
	TEST_ASSERT_EQUAL(recloned.humanity.maximum, HUMANITY_CAP, "The new body still pays for the cybernetic")

#endif
