// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: mexican.dm

/obj/item/food/taco
	parent_type = /obj/item/reagent_containers/food/snacks/mexican/taco
	slice_path = null
	slices_num = 0
	name = "classic taco"
	desc = "A traditional taco with meat, cheese, and lettuce."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "taco"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"taco" = 4,
		"meat" = 2,
		"cheese" = 2,
		"lettuce" = 1,
	)
	foodtypes = MEAT | DAIRY | GRAIN | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/taco/fish
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	name = "fish taco"
	desc = "A taco with fish, cheese, and cabbage."
	icon_state = "fishtaco"
	tastes = list(
		"taco" = 4,
		"fish" = 2,
		"cheese" = 2,
		"cabbage" = 1,
	)
	foodtypes = SEAFOOD | DAIRY | GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/stuffedlegion
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "stuffed legion"
	desc = "The former skull of a damned human, filled with goliath meat. It has a decorative lava pool made of ketchup and hotsauce."
	icon_state = "stuffed_legion"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/consumable/nutriment/vitamin = 5,
		/datum/reagent/consumable/capsaicin = 2,
	)
	tastes = list(
		"death" = 2,
		"rock" = 1,
		"meat" = 1,
		"hot peppers" = 1,
	)
	foodtypes = MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/food/chipsandsalsa
	name = "chips and salsa"
	desc = "Some tortilla chips with a cup of zesty salsa. Highly addictive!"
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "chipsandsalsa"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/capsaicin = 2,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list(
		"peppers" = 1,
		"salsa" = 3,
		"tortilla chips" = 1,
		"onion" = 1,
	)
	foodtypes = VEGETABLES|FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/classic_chimichanga
	name = "classic chimichanga"
	desc = "A deep-fried burrito packed with a generous amount of meat and cheese."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "classic_chimichanga"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list(
		"deep-fried tortilla" = 1,
		"meat" = 3,
		"cheese" = 1,
		"onions" = 1,
	)
	foodtypes = MEAT | GRAIN | VEGETABLES | DAIRY | FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/vegetarian_chimichanga
	name = "vegetarian chimichanga"
	desc = "A deep-fried burrito packed with a generous amount of baked vegetables, for the non-meat eaters."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "vegetarian_chimichanga"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list(
		"deep-fried tortilla" = 1,
		"cabbage" = 3,
		"onions" = 1,
		"peppers" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/hard_taco_shell
	name = "hard taco shell"
	desc = "A hard taco shell, just waiting to be stuffed with ingredients. Use an ingredient on it to start making custom tacos!"
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "hard_taco_shell"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("hard corn tortilla" = 1)
	foodtypes = GRAIN | FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/hard_taco_shell/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/hard_taco_shell/empty, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 6)

/obj/item/food/hard_taco_shell/empty
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	name = "hard-shell taco"
	foodtypes = NONE
	icon_state = "hard_taco_shell"
	desc = "A customized hard-shell taco."
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/classic_hard_shell_taco
	name = "classic hard-shell taco"
	desc = "A classically-made hard-shell taco, the most satisfying crunch in the galaxy."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "classic_hard_shell_taco"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list(
		"crunchy taco shell" = 1,
		"cabbage" = 3,
		"tomatoes" = 1,
		"ground meat" = 1,
		"cheese" = 1,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN|DAIRY|FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/plain_hard_shell_taco
	name = "plain hard-shell taco"
	desc = "A hard-shell taco with just meat, for the picky eaters and children in us all."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "plain_hard_shell_taco"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list("crunchy taco shell" = 1, "ground meat" = 1)
	foodtypes = MEAT|GRAIN|FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/refried_beans
	name = "refried beans"
	desc = "A steaming bowl of delicious refried beans, a common staple in Mexican cuisine."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "refried_beans"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 4,
	)
	trash = /obj/item/reagent_containers/cup/bowl
	tastes = list("mashed beans" = 1, "onion" = 3)
	foodtypes = VEGETABLES | FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/spanish_rice
	name = "spanish rice"
	desc = "A bowl of delicious spanish rice, cooked in a tomato sauce which gives it the orange color."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "spanish_rice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 6)
	trash = /obj/item/reagent_containers/cup/bowl
	tastes = list("zesty rice" = 1, "tomato sauce" = 3)
	foodtypes = VEGETABLES|GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pineapple_salsa
	name = "pineapple salsa"
	desc = "A not-so liquid salsa made of pineapples, tomatoes, onions, and chilis. Makes for delightfully contrasting flavors."
	icon = 'ntf_modular/icons/obj/food/mexican.dmi'
	icon_state = "pineapple_salsa"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list(
		"pineapple" = 4,
		"tomato" = 3,
		"onion" = 2,
		"chili" = 2,
	)
	foodtypes = VEGETABLES | FRUIT | PINEAPPLE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3
