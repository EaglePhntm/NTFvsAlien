/// Flavours of ice cream. Every scoop uses two units of each ingredient.
/datum/ice_cream_flavour
	var/name = "vanilla"
	var/color = "#f2eede"
	var/list/ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/vanilla)
	/// What it tastes of
	var/reagent_type = /datum/reagent/consumable/vanilla

/datum/ice_cream_flavour/chocolate
	name = "chocolate"
	color = "#93683c"
	ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/coco)
	reagent_type = /datum/reagent/consumable/coco

/datum/ice_cream_flavour/strawberry
	name = "strawberry"
	color = "#f4cbcb"
	ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/berryjuice)
	reagent_type = /datum/reagent/consumable/berryjuice

/datum/ice_cream_flavour/blue
	name = "blue"
	color = "#cbd5f4"
	ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/ethanol/singulo)
	reagent_type = /datum/reagent/consumable/ethanol/singulo

/datum/ice_cream_flavour/lemon
	name = "lemon sorbet"
	color = "#ffff9f"
	ingredients = list(/datum/reagent/consumable/ice, /datum/reagent/consumable/lemonjuice)
	reagent_type = /datum/reagent/consumable/lemonjuice

/datum/ice_cream_flavour/caramel
	name = "caramel"
	color = "#d98736"
	ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/caramel)
	reagent_type = /datum/reagent/consumable/caramel

/datum/ice_cream_flavour/banana
	name = "banana"
	color = "#ffff00"
	ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/banana)
	reagent_type = /datum/reagent/consumable/banana

/datum/ice_cream_flavour/orange_cream
	name = "orangesicle"
	color = "#ffa980"
	ingredients = list(/datum/reagent/consumable/cream, /datum/reagent/consumable/ice, /datum/reagent/consumable/orangejuice)
	reagent_type = /datum/reagent/consumable/orangejuice

/datum/ice_cream_flavour/cherry_chocolate
	name = "cherry chocolate chip"
	color = "#800000"
	ingredients = list(/datum/reagent/consumable/milk, /datum/reagent/consumable/ice, /datum/reagent/consumable/coco, /datum/reagent/consumable/cherryjelly)
	reagent_type = /datum/reagent/consumable/cherryjelly

/obj/machinery/icecream_vat
	parent_type = /obj/machinery/kitchen_machine
	name = "ice cream vat"
	desc = "Ding-aling ding dong. Get your ice cream!"
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "icecream_vat"
	use_power = NO_POWER_USE
	/// The flavour that comes out
	var/datum/ice_cream_flavour/selected_flavour
	/// All flavours, name = datum
	var/static/list/flavours

/obj/machinery/icecream_vat/Initialize(mapload)
	. = ..()
	if(!flavours)
		flavours = list()
		for(var/flavour_type in typesof(/datum/ice_cream_flavour))
			var/datum/ice_cream_flavour/flavour = new flavour_type()
			flavours[flavour.name] = flavour
	selected_flavour = flavours["vanilla"]
	create_reagents(400, OPENCONTAINER|NO_REACT)
	var/list/starting_stock = list(/datum/reagent/consumable/flour = 20, /datum/reagent/consumable/sugar = 20)
	for(var/flavour_name in flavours)
		var/datum/ice_cream_flavour/flavour = flavours[flavour_name]
		for(var/ingredient in flavour.ingredients)
			starting_stock[ingredient] = (starting_stock[ingredient] || 0) + 6
	for(var/ingredient in starting_stock)
		reagents.add_reagent(ingredient, starting_stock[ingredient], no_react = TRUE)

/obj/machinery/icecream_vat/examine(mob/user)
	. = ..()
	. += span_notice("It is set to [selected_flavour.name]. Click it with an empty hand to make a cone or change the flavour, or with a cone to add a scoop.")

/obj/machinery/icecream_vat/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	var/list/choices = list()
	choices["waffle cone"] = image('ntf_modular/icons/obj/service/kitchen.dmi', icon_state = "icecream_cone_waffle")
	choices["chocolate cone"] = image('ntf_modular/icons/obj/service/kitchen.dmi', icon_state = "icecream_cone_chocolate")
	for(var/flavour_name in flavours)
		var/datum/ice_cream_flavour/flavour = flavours[flavour_name]
		var/image/scoop = image('ntf_modular/icons/obj/service/kitchen.dmi', icon_state = "icecream_custom")
		scoop.color = flavour.color
		choices[flavour_name] = scoop
	var/choice = show_radial_menu(user, src, choices, require_near = TRUE, tooltips = TRUE)
	if(!choice || QDELETED(src) || !can_interact(user))
		return TRUE
	if(flavours[choice])
		selected_flavour = flavours[choice]
		balloon_alert(user, "making [choice]")
		return TRUE
	make_cone(user, choice == "chocolate cone")
	return TRUE

/obj/machinery/icecream_vat/proc/make_cone(mob/living/user, chocolate = FALSE)
	var/list/needed = list(/datum/reagent/consumable/flour, /datum/reagent/consumable/sugar)
	if(chocolate)
		needed += /datum/reagent/consumable/coco
	if(!use_ingredients(needed, 1, user))
		return
	var/cone_type = chocolate ? /obj/item/food/icecream/chocolate : /obj/item/food/icecream
	var/obj/item/reagent_containers/food/snacks/cone = new cone_type(drop_location())
	cone.chef_made = TRUE
	user.put_in_hands(cone)
	balloon_alert(user, "cone made")

/// Takes some of every ingredient, or tells the user what is missing
/obj/machinery/icecream_vat/proc/use_ingredients(list/needed, amount, mob/user)
	for(var/datum/reagent/ingredient AS in needed)
		if(!reagents.has_reagent(ingredient, amount))
			balloon_alert(user, "out of [initial(ingredient.name)]!")
			return FALSE
	for(var/ingredient in needed)
		reagents.remove_reagent(ingredient, amount)
	return TRUE

/obj/machinery/icecream_vat/attackby(obj/item/I, mob/user, params)
	var/obj/item/reagent_containers/food/snacks/food = I
	if(user.a_intent == INTENT_HARM || !istype(food))
		return ..()
	if(!food.max_scoops)
		balloon_alert(user, "ice cream won't stay on that!")
		return TRUE
	if(length(food.scoops) >= food.max_scoops)
		balloon_alert(user, "no room for more!")
		return TRUE
	if(!use_ingredients(selected_flavour.ingredients, 2, user))
		return TRUE
	if(!length(food.scoops))
		food.name = "[selected_flavour.name] [initial(food.name)]"
	LAZYADD(food.scoops, selected_flavour.name)
	LAZYADD(food.scoop_colors, selected_flavour.color)
	food.foodtypes |= DAIRY|SUGAR
	food.crafting_complexity = max(food.crafting_complexity, FOOD_COMPLEXITY_1)
	food.chef_made = TRUE
	food.reagents.maximum_volume += 10
	food.reagents.add_reagent(selected_flavour.reagent_type, 3, reagtemp = T0C, no_react = TRUE)
	food.reagents.add_reagent(/datum/reagent/consumable/sugar, 2, reagtemp = T0C, no_react = TRUE)
	food.update_appearance(UPDATE_OVERLAYS)
	balloon_alert(user, "scoop added")
	return TRUE
