// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: donkpocket.dm

/obj/item/food/donkpocket
	parent_type = /obj/item/reagent_containers/food/snacks/donkpocket
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Donk-pocket"
	desc = "The food of choice for the seasoned traitor."
	icon_state = "donkpocket"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/protein = 2)
	tastes = list(
		"umami" = 2,
		"dough" = 2,
		"laziness" = 1,
	)
	foodtypes = GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm
	positive_result = TRUE
	baking_time_short = 25 SECONDS
	baking_time_long = 30 SECONDS
	omnizine_to_add = 6

/obj/item/food/donkpocket/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/food/donkpocket/make_microwaveable()
	microwave_result = warm_type

/obj/item/food/donkpocket/warm
	parent_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm
	slice_path = null
	slices_num = 0
	name = "warm Donk-pocket"
	desc = "The heated food of choice for the seasoned traitor."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/medicine/tricordrazine = 6,
	)
	tastes = list(
		"umami" = 2,
		"dough" = 2,
		"laziness" = 1,
	)
	foodtypes = GRAIN
	warm_type = /obj/item/reagent_containers/food/snacks/badrecipe
	positive_result = FALSE
	baking_time_short = 10 SECONDS
	baking_time_long = 15 SECONDS
	omnizine_to_add = 0

/obj/item/food/donkpocket/homemade
	foodtypes = MEAT|GRAIN
	tastes = list(
		"meat" = 2,
		"dough" = 2,
		"comfiness" = 1,
	)
	warm_type = /obj/item/food/donkpocket/warm/homemade

/obj/item/food/donkpocket/warm/homemade
	foodtypes = MEAT|GRAIN
	tastes = list(
		"meat" = 2,
		"dough" = 2,
		"comfiness" = 1,
	)

/obj/item/food/donkpocket/warm/dank
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Dank-pocket"
	desc = "The food of choice for the seasoned botanist."
	icon_state = "dankpocket"
	list_reagents = list(
		/datum/reagent/space_drugs = 3,
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/medicine/tricordrazine = 2,
	)
	tastes = list("weed" = 2, "dough" = 2)
	foodtypes = GRAIN|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/donkpocket/spicy
	parent_type = /obj/item/reagent_containers/food/snacks/donkpocket/spicy
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Spicy-pocket"
	desc = "The classic snack food, now with a heat-activated spicy flair."
	icon_state = "donkpocketspicy"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/capsaicin = 2,
	)
	tastes = list(
		"umami" = 2,
		"dough" = 2,
		"spice" = 1,
	)
	foodtypes = VEGETABLES|GRAIN
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/spicy
	omnizine_to_add = 2

/obj/item/food/donkpocket/warm/spicy
	parent_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/spicy
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Spicy-pocket"
	desc = "The classic snack food, now maybe a bit too spicy."
	icon_state = "donkpocketspicy"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/medicine/tricordrazine = 2,
		/datum/reagent/consumable/capsaicin = 5,
	)
	tastes = list(
		"umami" = 2,
		"dough" = 2,
		"weird spices" = 2,
	)
	foodtypes = VEGETABLES|GRAIN

/obj/item/food/donkpocket/spicy/homemade
	tastes = list(
		"meat" = 2,
		"dough" = 2,
		"spice" = 1,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN
	warm_type = /obj/item/food/donkpocket/warm/spicy/homemade

/obj/item/food/donkpocket/warm/spicy/homemade
	tastes = list(
		"meat" = 2,
		"dough" = 2,
		"weird spices" = 1,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN

/obj/item/food/donkpocket/teriyaki
	parent_type = /obj/item/reagent_containers/food/snacks/donkpocket/teriyaki
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Teriyaki-pocket"
	desc = "An east-asian take on the classic stationside snack."
	icon_state = "donkpocketteriyaki"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/soysauce = 2,
	)
	tastes = list(
		"umami" = 2,
		"dough" = 2,
		"soy sauce" = 2,
	)
	foodtypes = GRAIN
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/teriyaki
	omnizine_to_add = 2

/obj/item/food/donkpocket/warm/teriyaki
	parent_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/teriyaki
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Teriyaki-pocket"
	desc = "An east-asian take on the classic stationside snack, now steamy and warm."
	icon_state = "donkpocketteriyaki"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/medicine/tricordrazine = 2,
		/datum/reagent/consumable/soysauce = 2,
	)
	tastes = list(
		"umami" = 2,
		"dough" = 2,
		"soy sauce" = 2,
	)
	foodtypes = GRAIN

/obj/item/food/donkpocket/teriyaki/homemade
	tastes = list(
		"meat" = 2,
		"dough" = 2,
		"soy sauce" = 2,
	)
	foodtypes = MEAT|GRAIN
	warm_type = /obj/item/food/donkpocket/warm/teriyaki/homemade

/obj/item/food/donkpocket/warm/teriyaki/homemade
	tastes = list(
		"meat" = 2,
		"dough" = 2,
		"soy sauce" = 2,
	)
	foodtypes = MEAT|GRAIN

/obj/item/food/donkpocket/deluxe
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Donk-pocket Deluxe"
	desc = "Donk Co's latest product. Its recipe is a closely guarded secret."
	icon_state = "donkpocketdeluxe"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/medicine/tricordrazine = 2,
	)
	tastes = list(
		"quality meat" = 2,
		"dough" = 2,
		"raw fanciness" = 1,
	)
	foodtypes = GRAIN|MEAT|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4
	warm_type = /obj/item/food/donkpocket/warm/deluxe

/obj/item/food/donkpocket/deluxe/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/food/donkpocket/deluxe/make_microwaveable()
	microwave_result = warm_type

/obj/item/food/donkpocket/warm/deluxe
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Donk-pocket Deluxe"
	desc = "Donk Co's latest product. It's crispy warm and oh-so perfectly toasted. Damn, that's a good looking Donk."
	icon_state = "donkpocketdeluxe"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/medicine/tricordrazine = 10,
	)
	tastes = list(
		"quality meat" = 2,
		"dough" = 2,
		"fanciness" = 1,
	)
	foodtypes = GRAIN|MEAT|VEGETABLES|FRIED

/obj/item/food/donkpocket/deluxe/nocarb
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Meat-pocket"
	desc = "The food of choice for the carnivorous traitor."
	icon_state = "donkpocketdeluxenocarb"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/medicine/tricordrazine = 2,
	)
	tastes = list(
		"raw meat" = 2,
		"more meat" = 2,
		"no carbs" = 1,
	)
	foodtypes = MEAT|RAW
	crafting_complexity = FOOD_COMPLEXITY_4
	warm_type = /obj/item/food/donkpocket/warm/deluxe/nocarb

/obj/item/food/donkpocket/warm/deluxe/nocarb
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Meat-pocket"
	desc = "The warm food of choice for the carnivorous traitor."
	icon_state = "donkpocketdeluxenocarb"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/medicine/tricordrazine = 10,
	)
	tastes = list(
		"meat" = 2,
		"more meat" = 2,
		"no carbs" = 1,
	)
	foodtypes = MEAT

/obj/item/food/donkpocket/deluxe/vegan
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Donk-roll"
	desc = "The classic station snack, now with rice! Certified vegan and cruelty free by the Animal Liberation Front."
	icon_state = "donkpocketdeluxevegan"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/medicine/tricordrazine = 2,
	)
	tastes = list(
		"rice patty" = 2,
		"dough" = 2,
		"peppery kick" = 1,
	)
	foodtypes = GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4
	warm_type = /obj/item/food/donkpocket/warm/deluxe/vegan

/obj/item/food/donkpocket/warm/deluxe/vegan
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Donk-roll"
	desc = "The classic station snack, now with rice! It's been fried to perfection."
	icon_state = "donkpocketdeluxevegan"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/medicine/tricordrazine = 10,
	)
	tastes = list(
		"rice patty" = 2,
		"fried dough" = 2,
		"peppery kick" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | FRIED
