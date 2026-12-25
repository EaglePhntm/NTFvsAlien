// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_mexican.dm

/datum/crafting_recipe/food/burrito
	name ="Burrito"
	reqs = list(/obj/item/reagent_containers/food/snacks/tortilla = 1, /obj/item/reagent_containers/food/snacks/grown/soybeans = 2)
	result = /obj/item/reagent_containers/food/snacks/mexican/burrito
	category = CAT_MEXICAN

/datum/crafting_recipe/food/cheesyburrito
	name ="Cheesy burrito"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/cheesyburrito
	category = CAT_MEXICAN

/datum/crafting_recipe/food/carneburrito
	name ="Carne de asada burrito"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/carneburrito
	category = CAT_MEXICAN

/datum/crafting_recipe/food/fuegoburrito
	name ="Fuego plasma burrito"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/food/grown/ghost_chili = 2,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/fuegoburrito
	category = CAT_MEXICAN

/datum/crafting_recipe/food/nachos
	name ="Nachos"
	reqs = list(/datum/reagent/consumable/sodiumchloride = 1, /obj/item/reagent_containers/food/snacks/tortilla = 1)
	result = /obj/item/reagent_containers/food/snacks/mexican/nachos
	added_foodtypes = FRIED
	category = CAT_MEXICAN

/datum/crafting_recipe/food/cheesynachos
	name ="Cheesy nachos"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/cheesynachos
	added_foodtypes = FRIED
	category = CAT_MEXICAN

/datum/crafting_recipe/food/cubannachos
	name ="Cuban nachos"
	reqs = list(
		/datum/reagent/consumable/ketchup = 5,
		/obj/item/reagent_containers/food/snacks/grown/chili = 2,
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/cubannachos
	added_foodtypes = FRIED
	category = CAT_MEXICAN

/datum/crafting_recipe/food/taco
	name ="Classic Taco"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/taco
	category = CAT_MEXICAN

/datum/crafting_recipe/food/tacoplain
	name ="Plain Taco"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/taco/plain
	category = CAT_MEXICAN

/datum/crafting_recipe/food/enchiladas
	name = "Enchiladas"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 2,
		/obj/item/reagent_containers/food/snacks/tortilla = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/mexican/enchiladas
	category = CAT_MEXICAN

/datum/crafting_recipe/food/chipsandsalsa
	name = "Chips and salsa"
	reqs = list(
		/obj/item/food/cornchips = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/cup/bowl = 1,
	)
	result = /obj/item/food/chipsandsalsa
	removed_foodtypes = JUNKFOOD
	category = CAT_MEXICAN

/datum/crafting_recipe/food/classic_chimichanga
	name = "Classic Chimichanga"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/food/grown/onion = 1,
	)
	result = /obj/item/food/classic_chimichanga
	added_foodtypes = FRIED
	category = CAT_MEXICAN

/datum/crafting_recipe/food/vegetarian_chimichanga
	name = "Vegetarian Chimichanga"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
	)
	result = /obj/item/food/vegetarian_chimichanga
	added_foodtypes = FRIED
	category = CAT_MEXICAN

/datum/crafting_recipe/food/classic_hard_shell_taco
	name = "Classic Hard-Shell Taco"
	reqs = list(
		/obj/item/food/hard_taco_shell = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
	)
	result = /obj/item/food/classic_hard_shell_taco
	category = CAT_MEXICAN

/datum/crafting_recipe/food/plain_hard_shell_taco
	name = "Plain Hard-Shell Taco"
	reqs = list(/obj/item/food/hard_taco_shell = 1, /obj/item/reagent_containers/food/snacks/cutlet = 1)
	result = /obj/item/food/plain_hard_shell_taco
	category = CAT_MEXICAN

/datum/crafting_recipe/food/refried_beans
	name = "Refried Beans"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 2,
		/datum/reagent/water = 5,
		/obj/item/food/grown/onion = 1,
	)
	result = /obj/item/food/refried_beans
	added_foodtypes = FRIED
	category = CAT_MEXICAN

/datum/crafting_recipe/food/spanish_rice
	name = "Spanish Rice"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/datum/reagent/consumable/sodiumchloride = 1,
		/datum/reagent/consumable/blackpepper = 1,
	)
	result = /obj/item/food/spanish_rice
	removed_foodtypes = BREAKFAST
	category = CAT_MEXICAN

/datum/crafting_recipe/food/pineapple_salsa
	name = "Pineapple salsa"
	reqs = list(
		/obj/item/food/pineappleslice = 2,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/cup/bowl = 1,
	)
	result = /obj/item/food/pineapple_salsa
	category = CAT_MEXICAN

/datum/crafting_recipe/food/stuffedlegion
	name = "Stuffed legion"
	time = 4 SECONDS
	reqs = list(
		/obj/item/food/meat/steak/goliath = 1,
		/obj/item/organ/heart = 1,
		/datum/reagent/consumable/ketchup = 2,
		/datum/reagent/consumable/capsaicin = 2,
	)
	result = /obj/item/food/stuffedlegion
	category = CAT_MEXICAN
