// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: spaghetti.dm

/obj/item/food/spaghetti
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/spaghetti/pastatomato
	parent_type = /obj/item/reagent_containers/food/snacks/pizzapasta/pastatomato
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "spaghetti"
	desc = "Spaghetti and crushed tomatoes. Just like your abusive father used to make!"
	icon_state = "pastatomato"
	bitesize = 4
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/tomatojuice = 10,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("pasta" = 1, "tomato" = 1)
	foodtypes = GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/spaghetti/pastatomato/soulful
	name = "soul food"
	desc = "Just how mom used to make it."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/tomatojuice = 10,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("nostalgia" = 1, "happiness" = 1)

/obj/item/food/spaghetti/shoyu_tonkotsu_ramen
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "shoyu tonkotsu ramen"
	desc = "A simple ramen made of meat, egg, onion, and a sheet of seaweed."
	icon_state = "shoyu_tonkotsu_ramen"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list(
		"noodles" = 5,
		"meat" = 3,
		"egg" = 4,
		"dried seaweed" = 2,
	)
	foodtypes = GRAIN | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/kitakata_ramen
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "kitakata ramen"
	desc = "A hearty ramen composed of meat, mushrooms, onion, and garlic. Often given to the sick to comfort them"
	icon_state = "kitakata_ramen"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 8,
	)
	tastes = list(
		"noodles" = 5,
		"meat" = 4,
		"mushrooms" = 3,
		"onion" = 2,
	)
	foodtypes = GRAIN | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/kitsune_udon
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "kitsune udon"
	desc = "A vegetarian udon made of fried tofu and onions, made sweet and savory with sugar and soy sauce. The name comes from an old folktale about a fox enjoying fried tofu."
	icon_state = "kitsune_udon"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/nutriment/vitamin = 10,
		/datum/reagent/consumable/nutriment/protein = 4,
	)
	tastes = list(
		"noodles" = 5,
		"tofu" = 4,
		"sugar" = 3,
		"soy sauce" = 2,
	)
	foodtypes = GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/nikujaga
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "nikujaga"
	desc = "A delightful Japanese stew of noodles, onions, potatoes, and meat with mixed vegetables."
	icon_state = "nikujaga"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 16,
		/datum/reagent/consumable/nutriment/vitamin = 12,
		/datum/reagent/consumable/nutriment/protein = 8,
	)
	tastes = list(
		"noodles" = 5,
		"meat" = 4,
		"potato" = 3,
		"onion" = 2,
		"mixed veggies" = 2,
	)
	foodtypes = GRAIN | VEGETABLES | MEAT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/pho
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "pho"
	desc = "A Vietnamese dish made of noodles, vegetables, herbs, and meat. Makes for a very popular street food."
	icon_state = "pho"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 8,
	)
	tastes = list(
		"noodles" = 5,
		"meat" = 4,
		"cabbage" = 3,
		"onion" = 2,
		"herbs" = 2,
	)
	foodtypes = GRAIN | VEGETABLES | MEAT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/pad_thai
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "pad thai"
	desc = "A stir-fried noodle dish popular in Thailand made of peanuts, tofu, lime, and onions."
	icon_state = "pad_thai"
	trash = /obj/item/reagent_containers/cup/bowl
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/vitamin = 10,
		/datum/reagent/consumable/nutriment/protein = 4,
	)
	tastes = list(
		"noodles" = 5,
		"fried tofu" = 4,
		"lime" = 2,
		"peanut" = 3,
		"onion" = 2,
	)
	foodtypes = GRAIN | VEGETABLES | NUTS | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/carbonara
	icon = 'ntf_modular/icons/obj/food/spaghetti.dmi'
	name = "spaghetti carbonara"
	desc = "Silky eggs, crispy pork, cheesy bliss. Mamma mia!"
	icon_state = "carbonara"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list(
		"spaghetti" = 1,
		"parmigiano reggiano" = 1,
		"guanciale" = 1,
	)
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4
