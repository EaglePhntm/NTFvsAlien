/**
 * Lets you pile anything edible onto a base (bread, pizza bread, a bowl, pasta...) to make your own dish.
 * The first ingredient names the dish, and everything in the ingredients ends up in it.
 */
/datum/component/ingredients_holder
	/// What the base turns into once the first ingredient goes on. Null to keep the base.
	var/replacement
	/// How the ingredients are drawn, see CUSTOM_INGREDIENT_ICON_X
	var/fill_type
	/// How many ingredients fit
	var/max_ingredients = 12
	/// Names of what is in it
	var/list/ingredient_names
	/// Colors of what is in it
	var/list/filling_colors
	/// Name the first ingredient gave this dish
	var/custom_name

/datum/component/ingredients_holder/Initialize(replacement, fill_type, max_ingredients = 12)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	src.replacement = replacement
	src.fill_type = fill_type
	src.max_ingredients = max_ingredients

/datum/component/ingredients_holder/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ATOM_ATTACKBY, PROC_REF(on_attackby))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(parent, COMSIG_ATOM_UPDATE_OVERLAYS, PROC_REF(on_update_overlays))
	ADD_TRAIT(parent, TRAIT_INGREDIENTS_HOLDER, REF(src))

/datum/component/ingredients_holder/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ATOM_ATTACKBY, COMSIG_ATOM_EXAMINE, COMSIG_ATOM_UPDATE_OVERLAYS))
	REMOVE_TRAIT(parent, TRAIT_INGREDIENTS_HOLDER, REF(src))

/datum/component/ingredients_holder/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(length(ingredient_names))
		examine_list += span_notice("It contains [english_list(ingredient_names)].")
	if(length(ingredient_names) < max_ingredients)
		examine_list += span_notice("You can put more food on it.")

/datum/component/ingredients_holder/proc/on_attackby(obj/item/source, obj/item/reagent_containers/food/snacks/ingredient, mob/user)
	SIGNAL_HANDLER
	if(user.a_intent == INTENT_HARM || !istype(ingredient) || HAS_TRAIT(ingredient, TRAIT_INGREDIENTS_HOLDER))
		return
	if(istype(source, /obj/item/reagent_containers/cup) && source.reagents.total_volume)
		return
	var/obj/item/reagent_containers/food/snacks/base = source
	if(istype(base) && base.has_own_recipe(ingredient))
		return
	if(length(ingredient_names) >= max_ingredients)
		source.balloon_alert(user, "too full!")
		return COMPONENT_NO_AFTERATTACK
	if(!user.temporarilyRemoveItemFromInventory(ingredient))
		return COMPONENT_NO_AFTERATTACK
	add_ingredient(ingredient, user)
	return COMPONENT_NO_AFTERATTACK

/datum/component/ingredients_holder/proc/add_ingredient(obj/item/reagent_containers/food/snacks/ingredient, mob/user)
	var/obj/item/dish = parent
	if(replacement)
		var/obj/item/new_dish = new replacement(dish.drop_location())
		var/datum/component/ingredients_holder/new_holder = new_dish.GetComponent(/datum/component/ingredients_holder)
		if(!new_holder)
			new_holder = new_dish.AddComponent(/datum/component/ingredients_holder, null, fill_type, max_ingredients)
		new_holder.replacement = null // Some of these are made from their own base, and would replace themselves forever
		new_dish.pixel_x = dish.pixel_x
		new_dish.pixel_y = dish.pixel_y
		new_dish.reagents?.clear_reagents()
		var/obj/item/reagent_containers/food/snacks/old_food = dish
		if(istype(old_food))
			new_holder.take_contents(old_food)
		var/was_held = dish.loc == user
		if(was_held)
			user.temporarilyRemoveItemFromInventory(dish)
		new_holder.add_ingredient(ingredient, user)
		qdel(dish)
		if(was_held)
			user.put_in_hands(new_dish)
		return
	LAZYADD(ingredient_names, ingredient.name)
	LAZYADD(filling_colors, ingredient.get_filling_color())
	custom_name ||= ingredient.name
	take_contents(ingredient)
	dish.name = "[get_size_name()] [custom_name] [initial(dish.name)]"
	var/obj/item/reagent_containers/food/snacks/dish_food = dish
	if(istype(dish_food))
		dish_food.chef_made = TRUE
		dish_food.crafting_complexity = clamp(1 + round(length(ingredient_names) / 3), FOOD_COMPLEXITY_1, FOOD_COMPLEXITY_4)
	dish.balloon_alert(user, "[ingredient.name] added")
	qdel(ingredient)
	dish.update_appearance(UPDATE_OVERLAYS)

/// Moves everything that is in some food into our dish
/datum/component/ingredients_holder/proc/take_contents(obj/item/reagent_containers/food/snacks/ingredient)
	var/obj/item/dish = parent
	var/obj/item/reagent_containers/food/snacks/dish_food = dish
	if(istype(dish_food))
		dish_food.foodtypes |= ingredient.foodtypes
		dish_food.reagents.reagent_flags |= NO_REACT
	if(!dish.reagents || !ingredient.reagents?.total_volume)
		return
	dish.reagents.maximum_volume = max(dish.reagents.maximum_volume, dish.reagents.total_volume + ingredient.reagents.total_volume)
	ingredient.reagents.trans_to(dish, ingredient.reagents.total_volume, no_react = TRUE)

/datum/component/ingredients_holder/proc/get_size_name()
	switch(length(ingredient_names))
		if(0 to 2)
			return "small"
		if(3 to 5)
			return "standard"
		if(6 to 8)
			return "big"
		if(9 to 11)
			return "ridiculous"
	return "monstrous"

/datum/component/ingredients_holder/proc/on_update_overlays(obj/item/source, list/overlays)
	SIGNAL_HANDLER
	if(!length(filling_colors) || fill_type == CUSTOM_INGREDIENT_ICON_NOCHANGE)
		return
	var/filling_state = "[initial(source.icon_state)]_filling"
	if(!icon_exists(source.icon, filling_state)) // Not every dish has a picture for this
		return
	if(fill_type == CUSTOM_INGREDIENT_ICON_FILL)
		var/mixed_color = filling_colors[1]
		for(var/i in 2 to length(filling_colors))
			mixed_color = BlendRGB(mixed_color, filling_colors[i], 0.5)
		var/mutable_appearance/whole_filling = mutable_appearance(source.icon, filling_state)
		whole_filling.color = mixed_color
		overlays += whole_filling
		return
	for(var/i in 1 to length(filling_colors))
		var/mutable_appearance/filling = mutable_appearance(source.icon, filling_state)
		filling.color = filling_colors[i]
		switch(fill_type)
			if(CUSTOM_INGREDIENT_ICON_SCATTER)
				filling.pixel_x = (i * 7) % 5 - 2
				filling.pixel_y = (i * 11) % 5 - 2
			if(CUSTOM_INGREDIENT_ICON_STACK, CUSTOM_INGREDIENT_ICON_STACKPLUSTOP)
				filling.pixel_x = i % 3 - 1
				filling.pixel_y = 3 * i - 1
			if(CUSTOM_INGREDIENT_ICON_LINE)
				filling.pixel_x = filling.pixel_y = (i * 5) % 11 - 8
		overlays += filling
	if(fill_type == CUSTOM_INGREDIENT_ICON_STACKPLUSTOP)
		var/mutable_appearance/top = mutable_appearance(source.icon, "[initial(source.icon_state)]_top")
		top.pixel_y = 3 * length(filling_colors) + 4
		overlays += top

/// Makes a piece cut off our dish look and read like the whole
/datum/component/ingredients_holder/proc/copy_to(obj/item/reagent_containers/food/snacks/piece)
	if(!length(ingredient_names))
		return
	var/obj/item/reagent_containers/food/snacks/dish = parent
	var/datum/component/ingredients_holder/new_holder = piece.GetComponent(/datum/component/ingredients_holder)
	if(!new_holder)
		new_holder = piece.AddComponent(/datum/component/ingredients_holder, null, fill_type, max_ingredients)
	new_holder.ingredient_names = ingredient_names.Copy()
	new_holder.filling_colors = filling_colors.Copy()
	new_holder.custom_name = custom_name
	piece.name = "[get_size_name()] [custom_name] [initial(piece.name)]"
	if(istype(dish))
		piece.foodtypes |= dish.foodtypes
		piece.crafting_complexity = dish.crafting_complexity
	piece.update_appearance(UPDATE_OVERLAYS)

/// Can this be turned into a specific dish by hand with this ingredient? Then it does not become a custom one.
/obj/item/reagent_containers/food/snacks/proc/has_own_recipe(obj/item/ingredient)
	return FALSE

/obj/item/reagent_containers/food/snacks/burger/bun/has_own_recipe(obj/item/ingredient)
	return istype(ingredient, /obj/item/reagent_containers/food/snacks/meatball) || istype(ingredient, /obj/item/reagent_containers/food/snacks/cutlet) || istype(ingredient, /obj/item/reagent_containers/food/snacks/sausage)

/// The average color of this food, for showing it on top of other food
/obj/item/reagent_containers/food/snacks/proc/get_filling_color()
	var/static/list/known_colors = list()
	var/key = "[icon]|[icon_state]|[color]"
	if(known_colors[key])
		return known_colors[key]
	var/icon/average = icon(icon, icon_state, SOUTH, 1)
	if(istext(color))
		average.Blend(color, ICON_MULTIPLY)
	average.Scale(1, 1)
	var/found = average.GetPixel(1, 1)
	known_colors[key] = found ? copytext(found, 1, 8) : filling_color
	return known_colors[key]
