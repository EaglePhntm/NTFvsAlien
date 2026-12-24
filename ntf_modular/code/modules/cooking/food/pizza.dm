// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: pizza.dm

/obj/item/food/pizza
	name = "bugged pizza"
	desc = "This pizza should not be."
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	volume = 80
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 28,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/tomatojuice = 6,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	tastes = list("crust" = 1, "tomato" = 1)
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pizza/raw
	foodtypes = GRAIN | RAW
	slice_type = null
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pizza/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/pizza, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizzaslice
	name = "bugged pizza slice"
	desc = "This slice of pizza should not be"
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	foodtypes = GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pizza/margherita
	parent_type = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/margherita
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "pizza margherita"
	desc = "The most cheezy pizza in galaxy."
	icon_state = "pizzamargherita"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 25,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/tomatojuice = 6,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	tastes = list(
		"crust" = 1,
		"tomato" = 1,
		"cheese" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY
	slice_type = /obj/item/reagent_containers/food/snacks/pizzapasta/margheritaslice
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/margherita/raw
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "raw pizza margherita"
	icon_state = "pizzamargherita_raw"
	foodtypes = GRAIN | VEGETABLES | DAIRY | RAW
	slice_type = null

/obj/item/food/pizza/margherita/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/margherita, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizza/margherita/robo
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 25,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/tomatojuice = 6,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)

/obj/item/food/pizza/meat
	parent_type = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/meatpizza
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "meatpizza"
	desc = "Greasy pizza with delicious meat."
	icon_state = "meatpizza"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 25,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/tomatojuice = 6,
		/datum/reagent/consumable/nutriment/vitamin = 8,
	)
	foodtypes = GRAIN | VEGETABLES| DAIRY | MEAT
	slice_type = /obj/item/reagent_containers/food/snacks/pizzapasta/meatpizzaslice
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/meat/raw
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "raw meatpizza"
	icon_state = "meatpizza_raw"
	foodtypes = GRAIN | VEGETABLES| DAIRY | MEAT | RAW
	slice_type = null

/obj/item/food/pizza/meat/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/meatpizza, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizzaslice/meat
	parent_type = /obj/item/reagent_containers/food/snacks/pizzapasta/meatpizzaslice
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "meatpizza slice"
	desc = "A nutritious slice of meatpizza."
	icon_state = "meatpizzaslice"
	tastes = list(
		"crust" = 1,
		"tomato" = 1,
		"cheese" = 1,
		"meat" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizzaslice/meat/pizzeria
	name = "pizzeria meatpizza slice"
	desc = "An ostensibly nutritious slice of meatpizza from a long-closed pizzeria."
	tastes = list(
		"crust" = 1,
		"ketchup" = 1,
		"'cheese'" = 1,
		"mystery meat" = 1,
		"glue" = 1,
	)
	foodtypes = null

/obj/item/food/pizza/mushroom
	parent_type = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/mushroompizza
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "mushroom pizza"
	desc = "Very special pizza."
	icon_state = "mushroompizza"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 28,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	tastes = list(
		"crust" = 1,
		"tomato" = 1,
		"cheese" = 1,
		"mushroom" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY
	slice_type = /obj/item/reagent_containers/food/snacks/pizzapasta/mushroompizzaslice
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pizza/mushroom/raw
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "raw mushroom pizza"
	icon_state = "mushroompizza_raw"
	foodtypes = GRAIN | VEGETABLES | DAIRY | RAW
	slice_type = null

/obj/item/food/pizza/mushroom/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/mushroompizza, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizza/vegetable
	parent_type = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/vegetablepizza
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "vegetable pizza"
	desc = "No one of Tomatoes Sapiens were harmed during making this pizza."
	icon_state = "vegetablepizza"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 25,
		/datum/reagent/consumable/tomatojuice = 6,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	tastes = list(
		"crust" = 1,
		"tomato" = 2,
		"cheese" = 1,
		"carrot" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY
	slice_type = /obj/item/reagent_containers/food/snacks/pizzapasta/vegetablepizzaslice

/obj/item/food/pizza/vegetable/raw
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "raw vegetable pizza"
	icon_state = "vegetablepizza_raw"
	foodtypes = GRAIN | VEGETABLES | DAIRY | RAW
	slice_type = null
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/vegetable/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/vegetablepizza, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizzaslice/moldy
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "moldy pizza slice"
	desc = "This was once a perfectly good slice of pizza pie, but now it lies here, rancid and bursting with spores. What a bummer! But we should not dwell on the past, only look towards the future."
	icon_state = "moldy_slice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/peptides = 3,
		/datum/reagent/consumable/tomatojuice = 1,
		/datum/reagent/toxin/amatoxin = 2,
	)
	tastes = list(
		"stale crust" = 1,
		"rancid cheese" = 2,
		"mushroom" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY | GROSS

/obj/item/food/pizzaslice/moldy/bacteria
	name = "bacteria rich moldy pizza slice"
	desc = "Not only is this once delicious pizza encrusted with a layer of spore-spewing fungus, it also seems to shift and slide when unattended, teeming with new life."

/obj/item/food/pizza/energy
	name = "energy pizza"
	desc = "You could probably power a RIPLEY with this. You should avoid eating this if you aren't an Ethereal."
	icon_state ="energypizza"
	list_reagents = list(/datum/reagent/consumable/nutriment = 18, /datum/reagent/consumable/liquidelectricity/enriched = 18)
	tastes = list("pure electricity" = 4, "pizza" = 2)
	slice_type = /obj/item/food/pizzaslice/energy
	foodtypes = GRAIN|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pizza/energy/raw
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "raw energy pizza"
	icon_state = "energypizza_raw"
	foodtypes = GRAIN|TOXIC|RAW
	slice_type = null

/obj/item/food/pizza/energy/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/pizza/energy, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizzaslice/energy
	name = "energy pizza slice"
	desc = "You're thinking about using this to power your modsuit. You should avoid eating this if you aren't an Ethereal."
	icon_state ="energypizzaslice"
	tastes = list("pure electricity" = 4, "pizza" = 2)
	foodtypes = GRAIN|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/raw_meat_calzone
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "raw meat calzone"
	desc = "A raw calzone, ready to be put in the oven."
	icon_state = "raw_calzone"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/protein = 2,
	)
	tastes = list(
		"raw dough" = 1,
		"raw meat" = 1,
		"cheese" = 1,
		"tomato sauce" = 1,
	)
	foodtypes = GRAIN|VEGETABLES|DAIRY|MEAT|RAW
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/raw_meat_calzone/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/meat_calzone, rand(20 SECONDS, 40 SECONDS), TRUE, TRUE)

/obj/item/food/meat_calzone
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "meat calzone"
	desc = "A calzone filled with cheese, meat, and a tomato sauce. Don't burn your tongue!."
	icon_state = "meat_calzone"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list(
		"baked dough" = 1,
		"juicy meat" = 1,
		"melted cheese" = 1,
		"tomato sauce" = 1,
	)
	foodtypes = GRAIN|VEGETABLES|DAIRY|MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/raw_vegetarian_calzone
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "raw vegetarian calzone"
	desc = "A raw calzone, ready to be put in the oven."
	icon_state = "raw_calzone"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list(
		"raw dough" = 1,
		"vegetables" = 1,
		"tomato sauce" = 1,
	)
	foodtypes = GRAIN|VEGETABLES|RAW
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/raw_vegetarian_calzone/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/vegetarian_calzone, rand(20 SECONDS, 40 SECONDS), TRUE, TRUE)

/obj/item/food/vegetarian_calzone
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "vegetarian calzone"
	desc = "A calzone filled with mixed vegetables and a tomato sauce. A healthier, yet less satisfying alternative."
	icon_state = "vegetarian_calzone"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list(
		"baked dough" = 1,
		"baked vegetables" = 1,
		"tomato sauce" = 1,
	)
	foodtypes = GRAIN | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizzaslice/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/stack/sheet/pizza, 1, 1 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/food/pizza/arnold
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "\improper Arnold pizza"
	desc = "Hello, you've reached Arnold's pizza shop. I'm not here now, I'm out killing pepperoni."
	icon_state = "arnoldpizza"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 25,
		/datum/reagent/consumable/nutriment/protein = 9,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/iron = 10,
		/datum/reagent/medicine/tricordrazine = 30,
	)
	tastes = list(
		"crust" = 1,
		"tomato" = 1,
		"cheese" = 1,
		"pepperoni" = 2,
		"9 millimeter bullets" = 2,
	)
	slice_type = /obj/item/food/pizzaslice/arnold
	foodtypes = MEAT|GRAIN|DAIRY|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/pizza/arnold/raw
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "raw Arnold pizza"
	icon_state = "arnoldpizza_raw"
	foodtypes = MEAT|GRAIN|DAIRY|VEGETABLES|RAW
	slice_type = null

/obj/item/food/pizza/arnold/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/pizza/arnold, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/food/pizzaslice/arnold
	icon = 'ntf_modular/icons/obj/food/pizza.dmi'
	name = "\improper Arnold pizza slice"
	desc = "I come over, maybe I give you a pizza, maybe I break off your arm."
	icon_state = "arnoldpizzaslice"
	tastes = list(
		"crust" = 1,
		"tomato" = 1,
		"cheese" = 1,
		"pepperoni" = 2,
		"9 millimeter bullets" = 2,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_4
