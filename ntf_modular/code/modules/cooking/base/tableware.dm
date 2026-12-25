/// Holds soup, or a salad of your own making
/obj/item/reagent_containers/cup/bowl
	name = "bowl"
	desc = "A simple bowl, used for soups and salads."
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	icon_state = "bowl"
	base_icon_state = "bowl"
	w_class = WEIGHT_CLASS_NORMAL
	volume = SOUP_SERVING_SIZE + 5
	amount_per_transfer_from_this = SOUP_SERVING_SIZE
	possible_transfer_amounts = list(5, 10, 15, 20, 25, 30)
	gulp_size = 3
	/// Has somebody been told how good this soup is yet?
	var/praised = FALSE

/obj/item/reagent_containers/cup/bowl/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/takes_reagent_appearance, CALLBACK(src, PROC_REF(on_cup_change)), CALLBACK(src, PROC_REF(on_cup_reset)), /obj/item/reagent_containers/cup/bowl)
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/salad/empty, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 6)

/obj/item/reagent_containers/cup/bowl/on_reagent_change(changetype)
	. = ..()
	if(!reagents.total_volume)
		praised = FALSE
	update_appearance()

/obj/item/reagent_containers/cup/bowl/attack(mob/living/target_mob, mob/living/user, obj/target)
	var/had = reagents.total_volume
	var/is_soup = locate(/datum/reagent/consumable/nutriment/soup) in reagents.reagent_list
	. = ..()
	if(praised || !is_soup || reagents.total_volume >= had || !ishuman(target_mob))
		return
	praised = TRUE
	target_mob.apply_status_effect(/datum/status_effect/good_meal, FOOD_COMPLEXITY_2)

/// Bowls that come with soup in them
/obj/item/reagent_containers/cup/bowl/soup
	/// What is in it
	var/initial_reagent
	/// How much of it
	var/initial_portion = SOUP_SERVING_SIZE

/obj/item/reagent_containers/cup/bowl/soup/Initialize(mapload)
	. = ..()
	if(initial_reagent)
		reagents.add_reagent(initial_reagent, initial_portion)

/obj/item/reagent_containers/cup/soup_pot
	name = "soup pot"
	desc = "A tall pot designed to cook all kinds of soup. Put it on a stove, fill it with water, add ingredients and turn up the heat."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "pot"
	base_icon_state = "pot"
	volume = 200
	amount_per_transfer_from_this = 50
	possible_transfer_amounts = list(20, 50, 100, 200)
	w_class = WEIGHT_CLASS_BULKY
	force = 10
	/// How many ingredients fit
	var/max_ingredients = 24
	/// Everything solid in the pot
	var/list/obj/item/added_ingredients
	/// How long the soup being made has been cooking
	var/cook_ticks = 0
	/// Which soup is being made
	var/datum/chemical_reaction/food/soup/current_soup

/obj/item/reagent_containers/cup/soup_pot/Destroy()
	current_soup = null
	for(var/obj/item/thing AS in added_ingredients)
		thing.forceMove(drop_location())
	added_ingredients = null
	return ..()

/obj/item/reagent_containers/cup/soup_pot/examine(mob/user)
	. = ..()
	if(length(added_ingredients))
		var/list/names = list()
		for(var/obj/item/thing AS in added_ingredients)
			names[thing.name] += 1
		for(var/thing_name in names)
			. += "&bull; [names[thing_name]] [thing_name]"
	. += span_notice("There's room for <b>[max_ingredients - length(added_ingredients)]</b> more ingredients.")
	if(reagents.total_volume)
		if(reagents.chem_temp >= SOUP_COOK_TEMP)
			. += span_notice("It is hot enough to cook soup in.")
		else if(reagents.chem_temp >= T0C + 100)
			. += span_notice("It is boiling.")
	. += span_notice("<b>Right click</b> with an empty hand to take an ingredient out. Use a bowl on it to serve the soup.")

/obj/item/reagent_containers/cup/soup_pot/Exited(atom/movable/gone, direction)
	. = ..()
	LAZYREMOVE(added_ingredients, gone)
	update_appearance(UPDATE_OVERLAYS)

/obj/item/reagent_containers/cup/soup_pot/on_reagent_change(changetype)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/item/reagent_containers/cup/soup_pot/proc/can_add_ingredient(obj/item/ingredient)
	if(ingredient.is_open_container() || istype(ingredient, /obj/item/reagent_containers/food/condiment))
		return FALSE
	if(ingredient.w_class >= WEIGHT_CLASS_BULKY || ingredient.tool_behaviour || ingredient.storage_datum)
		return FALSE
	if((ingredient.item_flags & (ITEM_ABSTRACT|DELONDROP)) || HAS_TRAIT(ingredient, TRAIT_NODROP) || (ingredient.resistance_flags & INDESTRUCTIBLE))
		return FALSE
	return TRUE

/obj/item/reagent_containers/cup/soup_pot/attackby(obj/item/attacking_item, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	// Tells people it worked even if the pot is on a stove
	var/atom/movable/balloon_loc = ismovable(loc) && !ismob(loc) ? loc : src
	if(istype(attacking_item, /obj/item/storage/kitchen_tray))
		var/added = 0
		for(var/obj/item/thing in attacking_item)
			if(length(added_ingredients) >= max_ingredients)
				break
			if(!can_add_ingredient(thing) || !attacking_item.storage_datum.remove_from_storage(thing, src, user))
				continue
			LAZYADD(added_ingredients, thing)
			added++
		balloon_loc.balloon_alert(user, "[added] ingredient\s added")
		update_appearance(UPDATE_OVERLAYS)
		return TRUE
	if(!can_add_ingredient(attacking_item))
		return ..()
	if(length(added_ingredients) >= max_ingredients)
		balloon_loc.balloon_alert(user, "too many ingredients!")
		return TRUE
	if(!user.transferItemToLoc(attacking_item, src))
		return TRUE
	LAZYADD(added_ingredients, attacking_item)
	balloon_loc.balloon_alert(user, "ingredient added")
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/item/reagent_containers/cup/soup_pot/attack_hand_alternate(mob/living/user)
	. = ..()
	if(. || !length(added_ingredients))
		return
	var/obj/item/removed = added_ingredients[length(added_ingredients)]
	removed.forceMove(drop_location())
	user.put_in_hands(removed)
	var/atom/movable/balloon_loc = ismovable(loc) && !ismob(loc) ? loc : src
	balloon_loc.balloon_alert(user, "ingredient removed")
	return TRUE

/obj/item/reagent_containers/cup/soup_pot/update_overlays()
	. = ..()
	if(!length(added_ingredients) && !reagents?.total_volume)
		return
	var/mutable_appearance/filling = mutable_appearance(icon, "[base_icon_state]_filling_overlay")
	var/list/colors_from = list()
	colors_from += reagents.reagent_list
	for(var/obj/item/thing AS in added_ingredients)
		if(thing.reagents)
			colors_from += thing.reagents.reagent_list
	if(length(colors_from))
		filling.color = mix_color_from_reagents(colors_from)
	. += filling

/// Called every two seconds while this is on a burning stove
/obj/item/reagent_containers/cup/soup_pot/proc/cook_soup(atom/movable/stove)
	if(reagents.chem_temp < SOUP_COOK_TEMP)
		return
	var/static/list/soups
	if(!soups)
		soups = list()
		for(var/soup_type in subtypesof(/datum/chemical_reaction/food/soup))
			var/datum/chemical_reaction/food/soup/soup = new soup_type()
			if(length(soup.required_reagents) || length(soup.required_ingredients))
				soups += soup
	var/datum/chemical_reaction/food/soup/best
	var/best_priority = -INFINITY
	for(var/datum/chemical_reaction/food/soup/soup AS in soups)
		if(reagents.chem_temp < soup.required_temp)
			continue
		var/priority = soup.get_priority()
		if(priority <= best_priority || !soup.get_batches(src))
			continue
		best = soup
		best_priority = priority
	if(best != current_soup)
		current_soup = best
		cook_ticks = 0
	if(!best)
		return
	cook_ticks++
	if(cook_ticks < 4)
		return
	cook_ticks = 0
	current_soup = null
	best.cook(src, best.get_batches(src))
	stove.visible_message(span_notice(best.mix_message))
	update_appearance(UPDATE_OVERLAYS)

/// Holds food. Good for morale when you're not eating your spaghetti off of a desk.
/obj/item/plate
	name = "plate"
	desc = "Holds food, powerful. Good for morale when you're not eating your spaghetti off of a desk."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "plate"
	w_class = WEIGHT_CLASS_BULKY
	/// How many things fit on this
	var/max_items = 8
	/// How far from the middle things can be put
	var/max_x_offset = 4
	var/max_height_offset = 5
	/// Offset of where the click is calculated from, due to how food is positioned in its icons
	var/placement_offset = -15
	/// The largest size of item that fits, see WEIGHT_CLASS_X
	var/biggest_w_class = WEIGHT_CLASS_NORMAL

/obj/item/plate/Destroy()
	for(var/obj/item/thing in src)
		thing.forceMove(drop_location())
	return ..()

/obj/item/plate/examine(mob/user)
	. = ..()
	if(length(contents))
		. += span_notice("On it, you can see [english_list(contents)].")
	. += span_notice("<b>Use it in your hand</b> to take everything off it.")

/obj/item/plate/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/storage/kitchen_tray))
		var/added = 0
		for(var/obj/item/reagent_containers/food/snacks/thing in I)
			if(length(contents) >= max_items)
				break
			if(thing.w_class > biggest_w_class || !I.storage_datum.remove_from_storage(thing, src, user))
				continue
			add_to_plate(thing, rand(-max_x_offset, max_x_offset), rand(-max_height_offset, max_height_offset))
			added++
		balloon_alert(user, "[added] item\s placed")
		return TRUE
	if(!istype(I, /obj/item/reagent_containers/food/snacks))
		return ..()
	if(I.w_class > biggest_w_class)
		balloon_alert(user, "too big!")
		return TRUE
	if(length(contents) >= max_items)
		balloon_alert(user, "can't fit!")
		return TRUE
	if(!user.transferItemToLoc(I, src))
		return TRUE
	var/list/modifiers = params2list(params)
	var/click_x = text2num(LAZYACCESS(modifiers, "icon-x")) || 16
	var/click_y = text2num(LAZYACCESS(modifiers, "icon-y")) || -placement_offset
	add_to_plate(I, clamp(click_x - 16, -max_x_offset, max_x_offset), clamp(click_y + placement_offset, -max_height_offset, max_height_offset))
	return TRUE

/// Shows something that was just put on this plate
/obj/item/plate/proc/add_to_plate(obj/item/thing, x_offset = 0, y_offset = 0)
	// Whatever is lower on the screen is drawn in front, and pixel_z doesn't count for that
	var/order = length(contents)
	thing.pixel_x = x_offset
	thing.pixel_y = -order
	thing.pixel_z = y_offset + order
	thing.vis_flags |= VIS_INHERIT_PLANE|VIS_INHERIT_LAYER
	vis_contents |= thing

/obj/item/plate/Exited(atom/movable/gone, direction)
	. = ..()
	gone.vis_flags &= ~(VIS_INHERIT_PLANE|VIS_INHERIT_LAYER)
	gone.pixel_y = 0
	gone.pixel_z = 0
	vis_contents -= gone

/obj/item/plate/attack_self(mob/user)
	. = ..()
	if(!length(contents))
		return
	for(var/obj/item/thing in src)
		var/height = thing.pixel_y + thing.pixel_z
		thing.forceMove(user.drop_location())
		thing.pixel_y = height
	balloon_alert(user, "emptied")

/// Feeding somebody with a plate feeds them what is on it
/obj/item/plate/attack(mob/living/M, mob/living/user)
	var/obj/item/reagent_containers/food/snacks/meal = locate() in src
	if(user.a_intent == INTENT_HARM || !meal)
		return ..()
	return meal.attack(M, user)

/obj/item/plate/large
	name = "buffet plate"
	desc = "A large plate made for the professional catering industry."
	icon_state = "plate_large"
	max_items = 12
	max_x_offset = 8
	max_height_offset = 12
	biggest_w_class = WEIGHT_CLASS_BULKY

/obj/item/plate/small
	name = "appetizer plate"
	desc = "A small plate, perfect for appetizers, desserts or trendy modern cuisine."
	icon_state = "plate_small"
	max_items = 4
	biggest_w_class = WEIGHT_CLASS_SMALL

/obj/item/plate/oven_tray
	name = "oven tray"
	desc = "Time to bake cookies!"
	icon_state = "oven_tray"
	max_items = 6
	max_x_offset = 8
	biggest_w_class = WEIGHT_CLASS_BULKY
