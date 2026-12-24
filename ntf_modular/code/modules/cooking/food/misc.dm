// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: misc.dm

/obj/item/food/watermelonmush
	name = "watermelon mush"
	desc = "A plop of watery goodness."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "watermelonpulp"
	list_reagents = list(
		/datum/reagent/water = 2,
		/datum/reagent/consumable/nutriment/vitamin = 0.1,
		/datum/reagent/consumable/nutriment = 0.5,
	)
	tastes = list("watermelon" = 1)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/watermelonmush/juice_typepath()
	return /datum/reagent/consumable/watermelonjuice

/obj/item/food/holymelonslice
	name = "holymelon slice"
	desc = "A slice of holy goodness."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "holymelonslice"
	list_reagents = list(
		/datum/reagent/water = 0.5,
		/datum/reagent/consumable/nutriment/vitamin = 0.2,
		/datum/reagent/consumable/nutriment = 1,
	)
	tastes = list("holymelon" = 1)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/holymelonslice/juice_typepath()
	return /datum/reagent/water

/obj/item/food/holymelonmush
	name = "holymelon mush"
	desc = "A plop of holy goodness."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "holymelonpulp"
	list_reagents = list(
		/datum/reagent/water = 1,
		/datum/reagent/consumable/nutriment/vitamin = 0.1,
		/datum/reagent/consumable/nutriment = 0.5,
	)
	tastes = list("holymelon" = 1)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/holymelonmush/juice_typepath()
	return /datum/reagent/water

/obj/item/food/barrelmelonslice
	name = "barrelmelon slice"
	desc = "A slice of beery goodness."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "barrelmelonslice"
	list_reagents = list(
		/datum/reagent/consumable/ethanol/beer = 1,
		/datum/reagent/consumable/nutriment/vitamin = 0.2,
		/datum/reagent/consumable/nutriment = 1,
	)
	tastes = list("beer" = 1)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/barrelmelonslice/juice_typepath()
	return /datum/reagent/consumable/ethanol/beer

/obj/item/food/barrelmelonmush
	name = "barrelmelon mush"
	desc = "A plop of beery goodness."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "barrelmelonpulp"
	list_reagents = list(
		/datum/reagent/consumable/ethanol/beer = 2,
		/datum/reagent/consumable/nutriment/vitamin = 0.1,
		/datum/reagent/consumable/nutriment = 0.5,
	)
	tastes = list("beer" = 1)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/barrelmelonmush/juice_typepath()
	return /datum/reagent/consumable/ethanol/beer

/obj/item/food/appleslice
	name = "apple slice"
	desc = "The perfect after-school snack."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "appleslice"
	list_reagents = list(
		/datum/reagent/consumable/applejuice = 1,
		/datum/reagent/consumable/nutriment/vitamin = 0.2,
		/datum/reagent/consumable/nutriment = 1,
	)
	tastes = list("apple" = 1)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/appleslice/juice_typepath()
	return /datum/reagent/consumable/applejuice

/obj/item/food/popcorn
	parent_type = /obj/item/reagent_containers/food/snacks/popcorn
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "popcorn"
	desc = "Now let's find some cinema."
	icon_state = "popcorn"
	trash = /obj/item/trash/popcorn
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	bitesize = 0.1
	tastes = list("popcorn" = 3, "butter" = 1)
	foodtypes = JUNKFOOD
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/popcorn/salty
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "salty popcorn"
	icon_state = "salty_popcorn"
	desc = "Salty popcorn, a classic for all time."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sodiumchloride = 2)
	tastes = list("salt" = 2, "popcorn" = 1)
	trash = /obj/item/trash/popcorn
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/popcorn/caramel
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "caramel popcorn"
	icon_state = "caramel_popcorn"
	desc = "Caramel-covered popcorn. Sweet!"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/caramel = 4)
	tastes = list("caramel" = 2, "popcorn" = 1)
	foodtypes = JUNKFOOD | SUGAR
	trash = /obj/item/trash/popcorn
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/spidereggs
	name = "spider eggs"
	desc = "A cluster of juicy spider eggs. A great side dish for when you care not for your health."
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "spidereggs"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/toxin = 2)
	tastes = list("cobwebs" = 1)
	foodtypes = MEAT | TOXIC | BUGS
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/spidereggs/processed
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "processed spider eggs"
	desc = "A cluster of juicy spider eggs. Pops in your mouth without making you sick."
	icon_state = "spidereggs"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4)
	tastes = list("cobwebs" = 1)
	foodtypes = MEAT | BUGS
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/spiderling
	name = "spiderling"
	desc = "It's slightly twitching in your hand. Ew..."
	icon = 'ntf_modular/icons/obj/food/misc_food.dmi'
	icon_state = "spiderling_dead"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/toxin = 4)
	tastes = list("cobwebs" = 1, "guts" = 2)
	foodtypes = MEAT | TOXIC | BUGS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/melonfruitbowl
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "melon fruit bowl"
	desc = "For people who want to experience an explosion of flavour."
	icon_state = "melonfruitbowl"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 4)
	w_class = WEIGHT_CLASS_NORMAL
	tastes = list("melon" = 1)
	foodtypes = VEGETABLES|FRUIT|ORANGES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/melonkeg
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "melon keg"
	desc = "Who knew vodka was a fruit?"
	icon_state = "melonkeg"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 9,
		/datum/reagent/consumable/ethanol/vodka = 15,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	volume = 80
	bitesize = 5
	tastes = list("grain alcohol" = 1, "fruit" = 1)
	foodtypes = FRUIT | ALCOHOL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/honeybar
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "honey nut bar"
	desc = "Oats and nuts compressed together into a bar, held together with a honey glaze."
	icon_state = "honeybar"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/honey = 5)
	tastes = list(
		"oats" = 3,
		"nuts" = 2,
		"honey" = 1,
	)
	foodtypes = GRAIN | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/powercrepe
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "Powercrepe"
	desc = "With great power, comes great crepes.  It looks like a pancake filled with jelly but packs quite a punch."
	icon_state = "powercrepe"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/vitamin = 5,
		/datum/reagent/consumable/cherryjelly = 5,
	)
	w_class = WEIGHT_CLASS_BULKY
	tastes = list("cherry" = 1, "crepe" = 1)
	foodtypes = GRAIN | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/food/branrequests
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "bran requests cereal"
	desc = "A dry cereal that satiates your requests for bran. Tastes uniquely like raisins and salt."
	icon_state = "bran_requests"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/sodiumchloride = 8,
	)
	tastes = list(
		"bran" = 4,
		"raisins" = 3,
		"salt" = 1,
	)
	foodtypes = SUGAR|GRAIN|FRUIT|BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/butter
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "stick of butter"
	desc = "A stick of delicious, golden, fatty goodness."
	icon_state = "butter"
	list_reagents = list(/datum/reagent/consumable/nutriment/fat = 6)
	tastes = list("butter" = 1)
	foodtypes = DAIRY
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/butter/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/butterslice, 3, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/food/butter/on_a_stick
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "butter on a stick"
	desc = "delicious, golden, fatty goodness on a stick."
	icon_state = "butteronastick"
	trash = /obj/item/stack/rods

/obj/item/food/butterslice
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "butter slice"
	desc = "A slice of butter, for your buttering needs."
	icon_state = "butterslice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("butter" = 1)
	foodtypes = DAIRY
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/onionrings
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "onion rings"
	desc = "Onion slices coated in batter."
	icon_state = "onionrings"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3)
	gender = PLURAL
	tastes = list("batter" = 3, "onion" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/pineappleslice
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "pineapple slice"
	desc = "A sliced piece of juicy pineapple."
	icon_state = "pineapple_slice"
	tastes = list("pineapple" = 1)
	foodtypes = FRUIT | PINEAPPLE
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/pineappleslice/juice_typepath()
	return /datum/reagent/consumable/pineapplejuice

/obj/item/food/crab_rangoon
	name = "crab rangoon"
	desc = "Has many names, like crab puffs, cheese won'tons, crab dumplings? Whatever you call them, they're a fabulous blast of cream cheesy crab."
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "crabrangoon"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 5,
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	w_class = WEIGHT_CLASS_SMALL
	tastes = list(
		"cream cheese" = 4,
		"crab" = 3,
		"crispiness" = 2,
	)
	foodtypes = MEAT | DAIRY | GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pesto
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "pesto"
	desc = "A combination of firm cheese, salt, herbs, garlic, oil, and pine nuts. Frequently used as a sauce for pasta or pizza, or eaten on bread."
	icon_state = "pesto"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("pesto" = 1)
	foodtypes = VEGETABLES | DAIRY | NUTS
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/tomato_sauce
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "tomato sauce"
	desc = "Tomato sauce, perfect for pizza or pasta. Mamma mia!"
	icon_state = "tomato_sauce"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("tomato" = 1, "herbs" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/bechamel_sauce
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "béchamel sauce"
	desc = "A classic white sauce common to several European cultures."
	icon_state = "bechamel_sauce"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("cream" = 1)
	foodtypes = DAIRY | GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/roasted_bell_pepper
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "roasted bell pepper"
	desc = "A blackened, blistered bell pepper. Great for making sauces."
	icon_state = "roasted_bell_pepper"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/vitamin = 5,
		/datum/reagent/carbon = 1,
	)
	tastes = list("bell pepper" = 1, "char" = 1)
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/pierogi
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "pierogi"
	desc = "A dumpling made by wrapping unleavened dough around a savoury or sweet filling and cooking in boiling water. This one is filled with a potato and onion mixture."
	icon_state = "pierogi"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("potato" = 1, "onions" = 1)
	foodtypes = GRAIN | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/stuffed_cabbage
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "stuffed cabbage"
	desc = "A savoury mixture of ground meat and rice wrapped in cooked cabbage leaves and topped with a tomato sauce. To die for."
	icon_state = "stuffed_cabbage"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list(
		"juicy meat" = 1,
		"rice" = 1,
		"cabbage" = 1,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/seaweedsheet
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "seaweed sheet"
	desc = "A dried sheet of seaweed used for making sushi. Use an ingredient on it to start making custom sushi!"
	icon_state = "seaweedsheet"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("seaweed" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/seaweedsheet/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/sushi/empty, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 6)

/obj/item/food/seaweedsheet/saltcane
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "dried saltcane sheathe"
	desc = "A dried sheet of saltcane sheathe can used for making sushi. Use an ingredient on it to start making custom sushi!"
	icon_state = "seaweedsheet"
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("seaweed" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/granola_bar
	name = "granola bar"
	desc = "A dried mixture of oats, nuts, fruits, and chocolate condensed into a chewy bar. Makes a great snack while space-hiking."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "granola_bar"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/nutriment/protein = 4,
	)
	tastes = list(
		"granola" = 1,
		"nuts" = 1,
		"chocolate" = 1,
		"raisin" = 1,
	)
	foodtypes = GRAIN|NUTS|FRUIT|SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/onigiri
	name = "onigiri"
	desc = "A ball of cooked rice surrounding a filling formed into a triangular shape and wrapped in seaweed. Can be added fillings!"
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "onigiri"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("rice" = 1, "dried seaweed" = 1)
	foodtypes = VEGETABLES|GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/onigiri/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/onigiri/empty, CUSTOM_INGREDIENT_ICON_NOCHANGE, max_ingredients = 4)

/obj/item/food/onigiri/empty
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "onigiri"
	desc = "A ball of cooked rice surrounding a filling formed into a triangular shape and wrapped in seaweed."
	icon_state = "onigiri"
	foodtypes = VEGETABLES|GRAIN

/obj/item/food/pacoca
	name = "paçoca"
	desc = "A traditional Brazilian treat made of ground peanuts, sugar, and salt compressed into a cylinder."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "pacoca"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/protein = 2,
	)
	tastes = list("peanuts" = 1, "sweetness" = 1)
	foodtypes = NUTS | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/pickle
	name = "pickle"
	desc = "Slightly shriveled darkish cucumber. Smelling something sour, but incredibly inviting."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "pickle"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/consumable/pickle = 1,
		/datum/reagent/medicine/ethylredoxrazine = 2,
	)
	tastes = list(
		"pickle" = 1,
		"spices" = 1,
		"salt water" = 2,
	)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/pickle/juice_typepath()
	return /datum/reagent/consumable/pickle

/obj/item/food/springroll
	name = "spring roll"
	desc = "A plate of translucent rice wrappers filled with fresh vegetables, served with sweet chili sauce. You either love them or hate them."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "springroll"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/vitamin = 5,
		/datum/reagent/consumable/capsaicin = 2,
	)
	tastes = list(
		"rice wrappers" = 1,
		"spice" = 1,
		"crunchy veggies" = 1,
	)
	foodtypes = GRAIN | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cheese_pierogi
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "cheese pierogi"
	desc = "A dumpling made by wrapping unleavened dough around a savoury or sweet filling and cooking in boiling water. This one is filled with a potato and cheese mixture."
	icon_state = "cheese_pierogi"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("potato" = 1, "cheese" = 1)
	foodtypes = GRAIN | VEGETABLES | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/meat_pierogi
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "meat pierogi"
	desc = "A dumpling made by wrapping unleavened dough around a savoury or sweet filling and cooking in boiling water. This one is filled with a potato and meat mixture."
	icon_state = "meat_pierogi"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/protein = 2,
	)
	tastes = list("potato" = 1, "cheese" = 1)
	foodtypes = GRAIN | VEGETABLES | MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/stuffed_eggplant
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "stuffed eggplant"
	desc = "A cooked half of an eggplant, with the insides scooped out and mixed with meat, cheese, and veggies."
	icon_state = "stuffed_eggplant"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 4,
	)
	tastes = list(
		"cooked eggplant" = 5,
		"cheese" = 4,
		"ground meat" = 3,
		"veggies" = 2,
	)
	foodtypes = VEGETABLES | MEAT | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/moussaka
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "moussaka"
	desc = "A layered Mediterranean dish made of eggplants, mixed veggies, and meat with a topping of bechamel sauce. Sliceable"
	icon_state = "moussaka"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 30,
		/datum/reagent/consumable/nutriment/vitamin = 10,
		/datum/reagent/consumable/nutriment/protein = 20,
	)
	tastes = list(
		"cooked eggplant" = 5,
		"potato" = 1,
		"baked veggies" = 2,
		"meat" = 4,
		"bechamel sauce" = 3,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/moussaka/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/food/moussaka_slice, 4, 3 SECONDS, table_required = TRUE,  action_verb = "Cut")

/obj/item/food/moussaka_slice
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "moussaka slice"
	desc = "A layered Mediterranean dish made of eggplants, mixed veggies, and meat with a topping of bechamel sauce. Delish!"
	icon_state = "moussaka_slice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/protein = 5,
	)
	tastes = list(
		"cooked eggplant" = 5,
		"potato" = 1,
		"baked veggies" = 2,
		"meat" = 4,
		"bechamel sauce" = 3,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/candied_pineapple
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "candied pineapple"
	desc = "A chunk of pineapple coated in sugar and dried into a chewy treat."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	icon_state = "candied_pineapple_1"
	base_icon_state = "candied_pineapple"
	tastes = list("sugar" = 2, "chewy pineapple" = 4)
	foodtypes = SUGAR|FRUIT|PINEAPPLE
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/candied_pineapple/Initialize(mapload)
	. = ..()
	icon_state = "[base_icon_state]_[rand(1, 3)]"

/obj/item/food/raw_pita_bread
	name = "raw pita bread"
	desc = "a sticky disk of raw pita bread."
	icon = 'ntf_modular/icons/obj/food/food_ingredients.dmi'
	icon_state = "raw_pita_bread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("dough" = 2)
	foodtypes = GRAIN
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/raw_pita_bread/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/pita_bread, rand(15 SECONDS, 30 SECONDS), TRUE, TRUE)

/obj/item/food/raw_pita_bread/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/pita_bread, rand(15 SECONDS, 30 SECONDS), TRUE, TRUE)

/obj/item/food/pita_bread
	name = "pita bread"
	desc = "a multi-purposed sweet flatbread of Mediterranean origins."
	icon = 'ntf_modular/icons/obj/food/food_ingredients.dmi'
	icon_state = "pita_bread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("pita bread" = 2)
	foodtypes = GRAIN
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/tzatziki_sauce
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "tzatziki sauce"
	desc = "A garlic-based sauce or dip widely used in Mediterranean and Middle Eastern cuisine. Delicious on its own when dipped with pita bread or vegetables."
	icon_state = "tzatziki_sauce"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list(
		"garlic" = 4,
		"cucumber" = 2,
		"olive oil" = 2,
	)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/tzatziki_and_pita_bread
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "tzatziki and pita bread"
	desc = "Tzatziki sauce, now with pita bread for dipping. Very healthy and delicious all in one."
	icon_state = "tzatziki_and_pita_bread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 8)
	tastes = list(
		"pita bread" = 4,
		"tzatziki sauce" = 2,
		"olive oil" = 2,
	)
	foodtypes = VEGETABLES | GRAIN
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/grilled_beef_gyro
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "grilled beef gyro"
	desc = "A traditional Greek dish of meat wrapped in pita bread with tomato, cabbage, onion, and tzatziki sauce."
	icon_state = "grilled_beef_gyro"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	tastes = list(
		"pita bread" = 4,
		"tender meat" = 2,
		"tzatziki sauce" = 2,
		"mixed veggies" = 2,
	)
	foodtypes = VEGETABLES | GRAIN | MEAT
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/vegetarian_gyro
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "vegetarian gyro"
	desc = "A traditional Greek gyro with cucumbers substituted for meat. Still full of intense flavor and very nourishing."
	icon_state = "vegetarian_gyro"
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 12)
	tastes = list(
		"pita bread" = 4,
		"cucumber" = 2,
		"tzatziki sauce" = 2,
		"mixed veggies" = 2,
	)
	foodtypes = VEGETABLES | GRAIN
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/ink_sac
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "ink sac"
	desc = "the ink sac from some sort of fish or mollusk. It could be canned with a processor."
	icon_state = "ink_sac"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sodiumchloride = 5)
	tastes = list("seafood" = 3)
	foodtypes = SEAFOOD|RAW
