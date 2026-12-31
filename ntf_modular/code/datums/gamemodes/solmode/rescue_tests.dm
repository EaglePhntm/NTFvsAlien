#if defined(UNIT_TESTS)

/// Stranded colonists aren't in anything that counts players, whether they live, die or get revived.
/datum/unit_test/rescue_survivor_counts

/datum/unit_test/rescue_survivor_counts/proc/check_lists(mob/living/carbon/human/rescue_survivor/survivor, when)
	if(survivor in GLOB.human_mob_list)
		Fail("In human_mob_list [when]")
	if(survivor in GLOB.alive_human_list)
		Fail("In alive_human_list [when]")
	if(survivor in GLOB.dead_human_list)
		Fail("In dead_human_list [when]")
	for(var/faction in GLOB.alive_human_list_faction)
		if(survivor in GLOB.alive_human_list_faction[faction])
			Fail("In alive_human_list_faction for [faction] [when]")

/datum/unit_test/rescue_survivor_counts/Run()
	var/mob/living/carbon/human/rescue_survivor/survivor = allocate(/mob/living/carbon/human/rescue_survivor)
	var/level = "[survivor.z]"
	if(!(survivor.age >= 21))
		Fail("Not an adult")
	check_lists(survivor, "after spawning")
	if(!(survivor in GLOB.humans_by_zlevel[level]))
		Fail("Xenos can't find them")

	var/people = length(GLOB.humans_by_zlevel[level])
	var/list/hidden = hide_rescue_survivors()
	if(survivor in GLOB.humans_by_zlevel[level])
		Fail("Still counted while hidden")
	return_rescue_survivors(hidden)
	if(!(survivor in GLOB.humans_by_zlevel[level]))
		Fail("Not returned after hiding")
	if(length(GLOB.humans_by_zlevel[level]) != people)
		Fail("Hiding changed the number of people")

	survivor.death()
	check_lists(survivor, "after dying")
	survivor.revive(TRUE)
	check_lists(survivor, "after being revived")

/// A colonist pays once, and only alive.
/datum/unit_test/rescue_survivor_reward

/datum/unit_test/rescue_survivor_reward/Run()
	initialize_funds()
	var/mob/living/carbon/human/rescue_survivor/survivor = allocate(/mob/living/carbon/human/rescue_survivor)
	var/before = get_requisitions_budget(FACTION_TERRAGOV)
	survivor.be_rescued(FACTION_TERRAGOV)
	var/after = get_requisitions_budget(FACTION_TERRAGOV)
	if(!(after > before))
		Fail("Nothing was paid")
	survivor.be_rescued(FACTION_TERRAGOV)
	if(get_requisitions_budget(FACTION_TERRAGOV) != after)
		Fail("Paid twice")

	var/mob/living/carbon/human/rescue_survivor/corpse = allocate(/mob/living/carbon/human/rescue_survivor)
	corpse.death()
	corpse.be_rescued(FACTION_TERRAGOV)
	if(get_requisitions_budget(FACTION_TERRAGOV) != after)
		Fail("Paid for a corpse")

#endif
