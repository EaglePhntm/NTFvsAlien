/datum/chemical_reaction
	/// Set to TRUE for reactions that only make sense in a container. Unlike mob_react this does not stop other reactions.
	var/skip_in_mobs = FALSE

/// Reactions of cooking ingredients. These never happen inside somebody.
/datum/chemical_reaction/food
	skip_in_mobs = TRUE
	mix_message = "The ingredients come together."
	/// Food made by this reaction, if it makes something solid
	var/resulting_food_path

/datum/chemical_reaction/food/on_reaction(datum/reagents/holder, created_volume)
	if(!resulting_food_path)
		return
	var/turf/spawn_turf = get_turf(holder.get_holder())
	if(!spawn_turf)
		return
	for(var/i in 1 to min(created_volume, 30))
		var/obj/item/reagent_containers/food/snacks/made = new resulting_food_path(spawn_turf)
		if(istype(made))
			made.chef_made = TRUE
		if(created_volume > 1)
			made.pixel_x = rand(-6, 6)
			made.pixel_y = rand(-6, 6)

/datum/chemical_reaction/food/uncooked_rice
	resulting_food_path = /obj/item/food/uncooked_rice

/datum/chemical_reaction/food/imitationcarpmeat/on_reaction(datum/reagents/holder, created_volume)
	var/atom/tofu = holder.get_holder()
	new /obj/item/reagent_containers/food/snacks/carpmeat(get_turf(tofu))
	qdel(tofu)

/datum/reagent/water/salt
	name = "Saltwater"
	description = "Water with salt in it. Good for boiling pasta, bad for drinking."
	taste_description = "the sea"
	color = "#AAAAAA77"

/datum/chemical_reaction/food/saltwater
	required_reagents = list(/datum/reagent/water = 4, /datum/reagent/consumable/sodiumchloride = 1)
	results = list(/datum/reagent/water/salt = 5)
	mix_message = "The salt dissolves in the water."

/datum/reagent/consumable/liquidgibs
	name = "Liquid Gibs"
	description = "You don't even want to think about what's in here."
	color = "#CC4633"
	taste_description = "meat"

/**
 * Soups. These do not happen by themselves, the soup pot looks through them once its contents are hot enough.
 * Along with the soup, everything that was in the ingredients ends up in the pot.
 */
/datum/chemical_reaction/food/soup
	required_temp = SOUP_COOK_TEMP
	required_other = TRUE
	required_container = /obj/item/reagent_containers/cup/soup_pot
	mix_message = "You smell something good coming from the steaming pot of soup."
	/// What has to be in the pot, and how many of it
	var/list/required_ingredients
	/// How much of the reagents in the ingredients ends up in the soup
	var/ingredient_reagent_multiplier = 0.8
	/// How much of the nutriment in the ingredients turns into more soup
	var/percentage_of_nutriment_converted = 0.25

/// How many batches of this can be made out of what is in a pot
/datum/chemical_reaction/food/soup/proc/get_batches(obj/item/reagent_containers/cup/soup_pot/pot)
	. = INFINITY
	for(var/reagent in required_reagents)
		. = min(., round(pot.reagents.get_reagent_amount(reagent) / required_reagents[reagent]))
	for(var/reagent in required_catalysts)
		if(!pot.reagents.has_reagent(reagent, required_catalysts[reagent]))
			return 0
	for(var/ingredient in required_ingredients)
		var/found = 0
		for(var/obj/item/thing AS in pot.added_ingredients)
			if(!istype(thing, ingredient))
				continue
			var/obj/item/stack/stack_thing = thing
			found += istype(stack_thing) ? stack_thing.amount : 1
		. = min(., round(found / required_ingredients[ingredient]))
	if(. == INFINITY)
		return 0

/// How picky this recipe is. The pickiest one that fits what is in the pot gets made.
/datum/chemical_reaction/food/soup/proc/get_priority()
	. = length(required_reagents) + length(required_catalysts)
	for(var/ingredient in required_ingredients)
		. += 10 * required_ingredients[ingredient]

/// Makes the soup
/datum/chemical_reaction/food/soup/proc/cook(obj/item/reagent_containers/cup/soup_pot/pot, batches)
	var/datum/reagents/holder = pot.reagents
	var/temperature = holder.chem_temp
	for(var/reagent in required_reagents)
		holder.remove_reagent(reagent, required_reagents[reagent] * batches)
	var/list/used = list()
	for(var/ingredient in required_ingredients)
		var/needed = required_ingredients[ingredient] * batches
		for(var/obj/item/thing AS in pot.added_ingredients)
			if(needed <= 0)
				break
			if(!istype(thing, ingredient) || (thing in used))
				continue
			var/obj/item/stack/stack_thing = thing
			if(istype(stack_thing))
				var/taken = min(stack_thing.amount, needed)
				needed -= taken
				stack_thing.use(taken)
				continue
			used += thing
			needed--
	// Anything edible that is not part of the recipe dissolves as well
	for(var/obj/item/reagent_containers/food/thing in pot.added_ingredients)
		if(!(thing in used) && !is_type_in_list(thing, required_ingredients))
			used += thing

	if(resulting_food_path)
		for(var/i in 1 to batches)
			var/obj/item/reagent_containers/food/snacks/made = new resulting_food_path(get_turf(pot))
			made.pixel_y = 8
			if(istype(made))
				made.chef_made = TRUE

	var/extra_soup = 0
	var/datum/reagents/broth = new(INFINITY, NO_REACT)
	for(var/obj/item/thing AS in used)
		if(thing.reagents?.total_volume)
			var/nutriment = thing.reagents.get_reagent_amount(/datum/reagent/consumable/nutriment)
			if(nutriment && percentage_of_nutriment_converted)
				thing.reagents.remove_reagent(/datum/reagent/consumable/nutriment, nutriment * percentage_of_nutriment_converted)
				extra_soup += nutriment * percentage_of_nutriment_converted
			thing.reagents.trans_to(broth, thing.reagents.total_volume, ingredient_reagent_multiplier, no_react = TRUE)
		qdel(thing)

	for(var/reagent in results)
		var/amount = results[reagent] * batches
		if(reagent == results[1])
			amount += extra_soup
		holder.add_reagent(reagent, amount, null, temperature, no_react = TRUE)
	if(broth.total_volume)
		broth.trans_to(holder, min(broth.total_volume, holder.maximum_volume - holder.total_volume), no_react = TRUE)
	qdel(broth)
	holder.chem_temp = temperature

/// What you get when nothing in particular was planned
/datum/chemical_reaction/food/soup/custom
	required_reagents = list(/datum/reagent/water = 30)
	results = list(/datum/reagent/consumable/nutriment/soup/custom = 30)
	mix_message = "You smell... something coming from the steaming pot of soup."
	required_temp = 500
	percentage_of_nutriment_converted = 0
	/// How many ingredients have to be in the pot
	var/num_ingredients_needed = 3

/datum/chemical_reaction/food/soup/custom/get_batches(obj/item/reagent_containers/cup/soup_pot/pot)
	var/edible = 0
	for(var/obj/item/reagent_containers/food/thing in pot.added_ingredients)
		edible++
	if(edible < num_ingredients_needed)
		return 0
	return min(..(), 1)

/datum/chemical_reaction/food/soup/custom/get_priority()
	return -1

/datum/reagent/consumable/nutriment/soup/custom
	name = "Homemade Soup"
	description = "Nobody planned this, but it is soup."
	color = "#9d6b3f"
	taste_description = "leftovers"

/datum/glass_style/has_foodtype/soup/custom
	required_drink_type = /datum/reagent/consumable/nutriment/soup/custom
	icon_state = "mysterysoup"
