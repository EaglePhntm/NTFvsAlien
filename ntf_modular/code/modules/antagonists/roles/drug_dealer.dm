/datum/antagonist/colony/drug_dealer
	name = "Drug Dealer"
	description = "You cook, press and sell your own drugs. Gather strange plants outside the colony, follow the recipes in your notebook, and find customers before the police find you."
	show_in_antagpanel = TRUE
	suspect_name = "Unidentified Drug Dealer"
	crime = "Drug trafficking"
	crime_details = "Somebody is cooking illegal drugs in the colony out of local plants, and selling them as pills in unmarked boxes."
	gear = list(/obj/item/storage/box/field_lab = 1)
	briefing = list(
		"There is money in giving bored colonists something to do. The police know there is a new cook in the colony, and nothing else.",
		"Your whole lab fits in one kit bag: grinder, still, burner, pill press, beakers and pill boxes. Read the notebook in it for the recipes and where the ingredients grow.",
		"Sell however you like. What counts is how many different people try what you make.",
	)

/datum/antagonist/colony/drug_dealer/on_gain()
	grow_drug_plants()
	return ..()

/datum/antagonist/colony/drug_dealer/make_objectives()
	add_objective(/datum/objective/colony/customers)
	add_objective(/datum/objective/colony/master_batch)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/customers
	name = "customers"
	target_amount = 4
	/// Everybody who tried something, as minds.
	var/list/customers = list()

/datum/objective/colony/customers/New(text)
	explanation_text = "Get [target_amount] different people to take your drugs."
	return ..()

/datum/objective/colony/master_batch
	name = "master batch"
	explanation_text = "Cook a batch of Comet, the hardest recipe in your notebook."

/// Somebody has one of the drugs in their body.
/proc/note_drug_customer(mob/living/customer)
	if(!customer.mind)
		return
	for(var/datum/antagonist/colony/drug_dealer/dealer in GLOB.antagonists)
		if(!dealer.owner || dealer.owner == customer.mind)
			continue
		var/datum/objective/colony/customers/goal = locate() in dealer.objectives
		if(!goal || (customer.mind in goal.customers))
			continue
		goal.customers += customer.mind
		goal.add_progress()
		dealer.add_to_record("A new user turned up. The pills are homemade.")
