/// Food made with the cooking side of the crafting menu. Anybody can do it, no building skill needed.
/datum/crafting_recipe/food
	skill_req = 0
	crafting_flags = NONE
	time = 1.5 SECONDS
	/// Food types the dish has on top of what is in the ingredients
	var/added_foodtypes = NONE
	/// Food types of the ingredients that the dish does not have
	var/removed_foodtypes = NONE
	/// Food types of the ingredients used in the dish being made right now
	var/tmp/gathered_foodtypes = NONE

/datum/crafting_recipe/food/crafting_ui_data()
	var/list/data = list()
	var/obj/item/reagent_containers/food/snacks/dish = result
	if(!ispath(dish, /obj/item/reagent_containers/food/snacks))
		return data
	data["foodtypes"] = bitfield_to_list((initial(dish.foodtypes) | added_foodtypes) & ~removed_foodtypes, FOOD_FLAGS)
	data["complexity"] = initial(dish.crafting_complexity)
	return data

/// Called with everything that is about to be used up, so that dishes can have what is in their ingredients
/datum/crafting_recipe/proc/gather_ingredients(list/consumed, list/parts)
	return

/// Moves the used reagents into the result
/datum/crafting_recipe/proc/transfer_ingredients(atom/movable/made, datum/reagents/holder)
	if(istype(made, /obj/item/reagent_containers) || !made.reagents)
		return
	made.reagents.clear_reagents()
	holder.trans_to(made.reagents, holder.total_volume, no_react = TRUE)

/datum/crafting_recipe/food/gather_ingredients(list/consumed, list/parts)
	gathered_foodtypes = NONE
	var/datum/reagents/holder = locate() in parts
	for(var/obj/item/reagent_containers/food/snacks/ingredient in consumed)
		gathered_foodtypes |= ingredient.foodtypes
		if(!ingredient.reagents?.total_volume)
			continue
		if(!holder)
			holder = new(INFINITY, NO_REACT)
			parts += holder
		ingredient.reagents.trans_to(holder, ingredient.reagents.total_volume, no_react = TRUE)

/datum/crafting_recipe/food/transfer_ingredients(atom/movable/made, datum/reagents/holder)
	var/obj/item/reagent_containers/food/snacks/dish = made
	if(!istype(dish))
		return ..()
	dish.chef_made = TRUE
	dish.foodtypes = (initial(dish.foodtypes) | gathered_foodtypes | added_foodtypes) & ~removed_foodtypes
	if(!dish.reagents || holder.total_volume < 1)
		return
	dish.reagents.reagent_flags |= NO_REACT
	dish.take_ingredients(holder)

/datum/crafting_recipe/food/on_craft_completion(mob/user, atom/result)
	var/obj/item/reagent_containers/food/snacks/dish = result
	if(istype(dish))
		dish.on_food_crafted(user, src)

/// Entries that only explain how to make something, the making happens in a cup, a pot or a machine
/datum/crafting_recipe/food/reaction
	category = CAT_MISCFOOD
	non_craftable = TRUE

/datum/crafting_recipe/food/reaction/New()
	if(ispath(reaction, /datum/chemical_reaction))
		var/datum/chemical_reaction/details = new reaction()
		setup_reaction_details(details)
		qdel(details)
	return ..()

/// Fills in our ingredients from the reaction we describe
/datum/crafting_recipe/food/reaction/proc/setup_reaction_details(datum/chemical_reaction/details)
	reqs = details.required_reagents?.Copy() || list()
	chem_catalysts = details.required_catalysts?.Copy() || list()
	var/datum/chemical_reaction/food/food_details = details
	if(istype(food_details) && food_details.resulting_food_path)
		result ||= food_details.resulting_food_path
	if(!result && length(details.results))
		result = details.results[1]
		result_amount = details.results[result]

/datum/crafting_recipe/food/reaction/soup
	machinery = list(/obj/machinery/stove = CRAFTING_MACHINERY_USE)
	category = CAT_SOUP

/datum/crafting_recipe/food/reaction/soup/setup_reaction_details(datum/chemical_reaction/details)
	. = ..()
	var/datum/chemical_reaction/food/soup/soup_details = details
	if(!istype(soup_details))
		return
	for(var/ingredient in soup_details.required_ingredients)
		reqs[ingredient] = soup_details.required_ingredients[ingredient]

/datum/crafting_recipe/food/reaction/soup/crafting_ui_data()
	if(!ispath(result, /datum/reagent))
		return ..()
	var/list/data = list()
	var/datum/glass_style/has_foodtype/soup_style = GLOB.glass_style_singletons[/obj/item/reagent_containers/cup/bowl]?[result]
	if(istype(soup_style))
		data["foodtypes"] = bitfield_to_list(soup_style.drink_type, FOOD_FLAGS)
	return data
