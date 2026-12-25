// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: vegetables.dm

/obj/item/food/yakiimo
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "yaki imo"
	desc = "Made with roasted sweet potatoes!"
	icon_state = "yakiimo"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("sweet potato" = 1)
	foodtypes = VEGETABLES | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/roastparsnip
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "roast parsnip"
	desc = "Sweet and crunchy."
	icon_state = "roastparsnip"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("parsnip" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/tatortot
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "tator tot"
	desc = "A large fried potato nugget that may or may not try to valid you."
	icon_state = "tatortot"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("potato" = 3, "valids" = 1)
	foodtypes = FRIED | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1
	dunk_amount = 10

/obj/item/food/mashed_potatoes
	name = "mashed potatoes"
	desc = "A creamy serving of mashed potatoes, a staple of many Thanksgiving dinners."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "mashed_potatoes"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("creamy mashed potatoes" = 1, "garlic" = 1)
	foodtypes = VEGETABLES | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/baked_potato
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "baked potato"
	desc = "A piping hot potato baked in an oven. A bit bland by itself."
	icon_state = "baked_potato"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("baked potato" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/buttered_baked_potato
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "buttered baked potato"
	desc = "A piping hot baked potato, now with a slice of butter mixed in. Perfection."
	icon_state = "buttered_baked_potato"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("baked potato" = 1)
	foodtypes = VEGETABLES | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/poutine
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "poutine"
	desc = "Fries covered in cheese curds and gravy."
	icon_state = "poutine"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7)
	tastes = list(
		"potato" = 3,
		"gravy" = 1,
		"squeaky cheese" = 1,
	)
	foodtypes = VEGETABLES|DAIRY|FRIED|MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/food/sauteed_eggplant
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "sauteed eggplant"
	desc = "Thick-cut slices of eggplant sauteed in oil and minced garlic, creating a soft, crispy, healthy snack."
	icon_state = "sauteed_eggplant"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list(
		"fried eggplant" = 4,
		"garlic" = 2,
		"olive oil" = 3,
	)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/baba_ghanoush
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "baba ghanoush"
	desc = "A thick dip made from mashed eggplant, olive oil, garlic, and lemon juice with some pita bread for dipping. You'll either love it or hate it."
	icon_state = "baba_ghanoush"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list(
		"mashed eggplant" = 5,
		"pita bread" = 4,
		"garlic" = 3,
		"olive oil" = 4,
		"lemon juice" = 2,
	)
	foodtypes = VEGETABLES | GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/falafel
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "falafel"
	desc = "Beans, herbs, onions, and garlic mashed together and formed into a ball, then deep-fried. The herbs give the interior a unique green color."
	icon_state = "falafel"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list(
		"fava beans" = 5,
		"garlic" = 3,
		"onion" = 2,
		"fresh herbs" = 4,
	)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3
