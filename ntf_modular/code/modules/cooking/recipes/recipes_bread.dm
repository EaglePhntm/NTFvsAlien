// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_bread.dm

/datum/crafting_recipe/food/meatbread
	name = "Meat bread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/sandwiches/meatbread
	category = CAT_BREAD

/datum/crafting_recipe/food/xenomeatbread
	name = "Xenomeat bread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/food/meat/cutlet/xeno = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/sandwiches/xenomeatbread
	category = CAT_BREAD

/datum/crafting_recipe/food/spidermeatbread
	name = "Spidermeat bread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/food/meat/cutlet/spider = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 3,
	)
	result = /obj/item/food/bread/spidermeat
	category = CAT_BREAD

/datum/crafting_recipe/food/sausagebread
	name = "Sausage bread"
	reqs = list(/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1, /obj/item/reagent_containers/food/snacks/sausage = 2)
	result = /obj/item/food/bread/sausage
	removed_foodtypes = BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/banananutbread
	name = "Banana nut bread"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 3,
		/obj/item/reagent_containers/food/snacks/grown/banana = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/sandwiches/bananabread
	removed_foodtypes = BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/tofubread
	name = "Tofu bread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/sandwiches/tofubread
	category = CAT_BREAD

/datum/crafting_recipe/food/creamcheesebread
	name = "Cream cheese bread"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/sandwiches/creamcheesebread
	category = CAT_BREAD

/datum/crafting_recipe/food/mimanabread
	name = "Mimana bread"
	reqs = list(
		/datum/reagent/consumable/soymilk = 5,
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 3,
		/obj/item/food/grown/banana/mime = 1,
	)
	result = /obj/item/food/bread/mimana
	category = CAT_BREAD

/datum/crafting_recipe/food/garlicbread
	name = "Garlic Bread"
	time = 4 SECONDS
	reqs = list(
		/obj/item/food/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1,
		/obj/item/food/butterslice = 1,
	)
	result = /obj/item/food/garlicbread
	category = CAT_BREAD

/datum/crafting_recipe/food/butterbiscuit
	name = "Butter Biscuit"
	reqs = list(/obj/item/reagent_containers/food/snacks/burger/bun = 1, /obj/item/food/butterslice = 1)
	result = /obj/item/food/butterbiscuit
	added_foodtypes = BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/butterdog
	name = "Butterdog"
	reqs = list(/obj/item/reagent_containers/food/snacks/burger/bun = 1, /obj/item/food/butter = 1)
	result = /obj/item/food/butterdog
	category = CAT_BREAD

/datum/crafting_recipe/food/baguette
	name = "Baguette"
	time = 4 SECONDS
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 1,
		/datum/reagent/consumable/blackpepper = 1,
		/obj/item/reagent_containers/food/snacks/doughslice = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/baguette
	category = CAT_BREAD

/datum/crafting_recipe/food/raw_breadstick
	name = "Raw breadstick"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/datum/reagent/consumable/sodiumchloride = 1,
		/obj/item/food/butterslice = 1,
	)
	result = /obj/item/food/raw_breadstick
	category = CAT_BREAD

/datum/crafting_recipe/food/raw_croissant
	name = "Raw croissant"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/datum/reagent/consumable/sugar = 1,
		/obj/item/food/butterslice = 1,
	)
	result = /obj/item/food/raw_croissant
	category = CAT_BREAD

/datum/crafting_recipe/food/throwing_croissant
	name = "Throwing croissant"
	reqs = list(/obj/item/food/croissant = 1, /obj/item/stack/rods = 1)
	result = /obj/item/food/croissant/throwing
	category = CAT_BREAD

/datum/crafting_recipe/food/jelliedyoast
	name = "Jellied toast"
	reqs = list(/datum/reagent/consumable/cherryjelly = 5, /obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1)
	result = /obj/item/food/jelliedtoast/cherry
	added_foodtypes = FRUIT | SUGAR | BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/butteredtoast
	name = "Buttered Toast"
	reqs = list(/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1, /obj/item/food/butterslice = 1)
	result = /obj/item/reagent_containers/food/snacks/sandwiches/butteredtoast
	added_foodtypes = BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/twobread
	name = "Two bread"
	reqs = list(/datum/reagent/consumable/ethanol/wine = 5, /obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 2)
	result = /obj/item/reagent_containers/food/snacks/sandwiches/twobread
	category = CAT_BREAD

/datum/crafting_recipe/food/frenchtoast
	name = "Raw french toast"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1,
		/obj/item/reagent_containers/food/snacks/egg = 2,
		/datum/reagent/consumable/milk = 5,
	)
	result = /obj/item/food/raw_frenchtoast
	added_foodtypes = BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/breaddog
	name = "Living dog/bread hybrid"
	reqs = list(
		/obj/item/organ/brain = 1,
		/obj/item/organ/heart = 1,
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 2,
		/obj/item/reagent_containers/food/snacks/meat = 3,
		/datum/reagent/blood = 30,
		/datum/reagent/consumable/liquidelectricity/enriched = 1,
	)
	parts = list(/obj/item/organ/brain, /obj/item/organ/heart)
	result = /mob/living/simple_animal/pet_food/breaddog
	category = CAT_BREAD

/datum/crafting_recipe/food/slimetoast
	name = "Slime toast"
	reqs = list(/datum/reagent/toxin/slimejelly = 5, /obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1)
	result = /obj/item/food/jelliedtoast/slime
	added_foodtypes = TOXIC | BREAKFAST
	category = CAT_BREAD

/datum/crafting_recipe/food/moldybread
	name = "Moldy Bread"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom/amanita = 1,
	)
	result = /obj/item/food/breadslice/moldy
	removed_foodtypes = VEGETABLES|GRAIN
	added_foodtypes = GROSS
	category = CAT_BREAD

/datum/crafting_recipe/food/breadcat
	name = "Bread cat/bread hybrid"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sandwiches/bread = 1,
		/obj/item/clothing/head/cat = 2,
		/obj/item/reagent_containers/food/snacks/meat = 3,
		/datum/reagent/blood = 50,
		/datum/reagent/medicine/tricordrazine = 5,
	)
	result = /mob/living/simple_animal/pet_food/breadcat
	category = CAT_BREAD
