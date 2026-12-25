// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: salad.dm

/obj/item/food/salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	trash = /obj/item/reagent_containers/cup/bowl
	bitesize = 3
	w_class = WEIGHT_CLASS_NORMAL
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("leaves" = 1)
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/salad/herbsalad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "herb salad"
	desc = "A tasty salad with apples on top."
	icon_state = "herbsalad"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("leaves" = 1, "apple" = 1)
	foodtypes = VEGETABLES | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/salad/fruit
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "fruit salad"
	desc = "Your standard fruit salad."
	icon_state = "fruitsalad"
	list_reagents = list(/datum/reagent/consumable/nutriment = 9, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("fruit" = 1)
	foodtypes = FRUIT|ORANGES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/jungle
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "jungle salad"
	desc = "Exotic fruits in a bowl."
	icon_state = "junglesalad"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 11,
		/datum/reagent/consumable/banana = 5,
		/datum/reagent/consumable/nutriment/vitamin = 7,
	)
	tastes = list("fruit" = 1, "the jungle" = 1)
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/citrusdelight
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "citrus delight"
	desc = "Citrus overload!"
	icon_state = "citrusdelight"
	list_reagents = list(/datum/reagent/consumable/nutriment = 11, /datum/reagent/consumable/nutriment/vitamin = 7)
	tastes = list("sourness" = 1, "leaves" = 1)
	foodtypes = FRUIT | ORANGES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/uncooked_rice
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "uncooked rice"
	desc = "A clump of raw rice."
	icon_state = "uncooked_rice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("rice" = 1)
	foodtypes = GRAIN | RAW

/obj/item/food/uncooked_rice/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/soup/boiledrice, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE)

/obj/item/food/uncooked_rice/make_microwaveable()
	microwave_result = /obj/item/reagent_containers/food/snacks/soup/boiledrice

/obj/item/food/salad/ricepork
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "rice and pork"
	desc = "Well, it looks like pork..."
	icon_state = "riceporkbowl"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 3,
	)
	tastes = list("rice" = 1, "meat" = 1)
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/salad/risotto
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "risotto"
	desc = "Proof the Italians mastered every carb."
	icon_state = "risotto"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("rice" = 1, "cheese" = 1)
	foodtypes = GRAIN|DAIRY|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/eggbowl
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "egg bowl"
	desc = "A bowl of rice with a fried egg."
	icon_state = "eggbowl"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("rice" = 1, "egg" = 1)
	foodtypes = MEAT|VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/salad/edensalad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "\improper Salad of Eden"
	desc = "A salad brimming with untapped potential."
	icon_state = "edensalad"
	list_reagents = list(/datum/reagent/consumable/nutriment = 7, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("extreme bitterness" = 3, "hope" = 1)
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/gumbo
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "black eyed gumbo"
	desc = "A spicy and savory meat and rice dish."
	icon_state = "gumbo"
	list_reagents = list(
		/datum/reagent/consumable/capsaicin = 2,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment = 5,
	)
	tastes = list("building heat" = 2, "savory meat and vegtables" = 1)
	foodtypes = GRAIN | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/empty
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "salad"
	foodtypes = NONE
	icon_state = "bowl"
	desc = "A delicious customized salad."

/obj/item/food/salad/kale_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "kale salad"
	desc = "A healthy kale salad drizzled in oil, perfect for warm summer months."
	icon_state = "kale_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 12, /datum/reagent/consumable/nutriment = 12)
	tastes = list("healthy greens" = 2, "olive dressing" = 1)
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/greek_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "Greek salad"
	desc = "A popular salad made of tomatoes, onions, feta cheese, and olives all drizzled in olive oil. Though it feels like it's missing something..."
	icon_state = "greek_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 13, /datum/reagent/consumable/nutriment = 14)
	tastes = list(
		"healthy greens" = 2,
		"olive dressing" = 1,
		"feta cheese" = 1,
	)
	foodtypes = VEGETABLES|FRUIT|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/salad/caesar_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "Caesar salad"
	desc = "A simple yet flavorful salad of onions, lettuce, croutons, and shreds of cheese dressed in oil. Comes with a slice of pita bread!"
	icon_state = "caesar_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 12, /datum/reagent/consumable/nutriment = 12)
	tastes = list(
		"healthy greens" = 2,
		"olive dressing" = 2,
		"feta cheese" = 2,
		"pita bread" = 1,
	)
	foodtypes = VEGETABLES | DAIRY | GRAIN
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/salad/spring_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "spring salad"
	desc = "A simple salad of carrots, lettuce and peas drizzled in oil with a pinch of salt."
	icon_state = "spring_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 12, /datum/reagent/consumable/nutriment = 12)
	tastes = list(
		"crisp greens" = 2,
		"olive dressing" = 2,
		"salt" = 1,
	)
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/potato_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "potato salad"
	desc = "A dish of boiled potatoes mixed with boiled eggs, onions, and mayonnaise. A staple of every self-respecting barbecue."
	icon_state = "potato_salad"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 12,
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/nutriment/protein = 4,
	)
	tastes = list(
		"creamy potatoes" = 2,
		"eggs" = 2,
		"mayonnaise" = 1,
		"onions" = 1,
	)
	foodtypes = MEAT|VEGETABLES|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/spinach_fruit_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "spinach fruit salad"
	desc = "A vibrant fruit salad made of spinach, berries, and pineapple chunks all drizzled in oil. Yummy!"
	icon_state = "spinach_fruit_salad"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 12, /datum/reagent/consumable/nutriment = 12)
	tastes = list(
		"spinach" = 2,
		"berries" = 2,
		"pineapple" = 2,
		"dressing" = 1,
	)
	foodtypes = VEGETABLES|FRUIT|PINEAPPLE
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/salad/antipasto_salad
	icon = 'ntf_modular/icons/obj/food/soupsalad.dmi'
	name = "antipasto salad"
	desc = "A traditional Italian salad made of salami, mozzarella cheese, olives, and tomatoes. Often served as a first course meal."
	icon_state = "antipasto_salad"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 12,
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list(
		"lettuce" = 2,
		"salami" = 2,
		"mozzarella cheese" = 2,
		"tomatoes" = 2,
		"dressing" = 1,
	)
	foodtypes = MEAT|VEGETABLES|FRUIT|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4
