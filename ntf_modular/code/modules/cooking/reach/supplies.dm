// Where the ingredients, seeds and tools come from

/// Everything a cook needs to get going
/obj/item/storage/box/cooking_kit
	name = "cooking kit"
	desc = "Tools and basic ingredients for somebody who wants to cook."
	storage_type = /datum/storage/box/cooking_kit

/datum/storage/box/cooking_kit
	storage_slots = 20
	max_w_class = WEIGHT_CLASS_BULKY
	max_storage_space = 80

/obj/item/storage/box/cooking_kit/PopulateContents()
	new /obj/item/reagent_containers/cup/soup_pot(src)
	new /obj/item/plate/oven_tray(src)
	new /obj/item/tool/kitchen/rollingpin(src)
	new /obj/item/tool/kitchen/knife(src)
	new /obj/item/reagent_containers/cup/bowl(src)
	new /obj/item/reagent_containers/cup/bowl(src)
	new /obj/item/reagent_containers/glass/beaker/large(src)
	new /obj/item/plate(src)
	new /obj/item/reagent_containers/food/condiment/packaged/flour(src)
	new /obj/item/reagent_containers/food/condiment/packaged/rice(src)
	new /obj/item/reagent_containers/food/condiment/packaged/milk(src)
	new /obj/item/reagent_containers/food/condiment/packaged/vegetable_oil(src)
	new /obj/item/reagent_containers/food/condiment/sugar(src)
	new /obj/item/reagent_containers/food/condiment/saltshaker(src)
	new /obj/item/storage/fancy/egg_box(src)

/obj/item/storage/box/condiments
	name = "box of condiments"
	desc = "Sauces and spices from all over."
	storage_type = /datum/storage/box/cooking_kit

/obj/item/storage/box/condiments/PopulateContents()
	for(var/condiment in list(
		/obj/item/reagent_containers/food/condiment/packaged/soysauce,
		/obj/item/reagent_containers/food/condiment/packaged/vinegar,
		/obj/item/reagent_containers/food/condiment/packaged/olive_oil,
		/obj/item/reagent_containers/food/condiment/packaged/mayonnaise,
		/obj/item/reagent_containers/food/condiment/packaged/ketchup,
		/obj/item/reagent_containers/food/condiment/packaged/mustard,
		/obj/item/reagent_containers/food/condiment/packaged/bbqsauce,
		/obj/item/reagent_containers/food/condiment/packaged/worcestershire,
		/obj/item/reagent_containers/food/condiment/packaged/red_bay,
		/obj/item/reagent_containers/food/condiment/packaged/curry_powder,
		/obj/item/reagent_containers/food/condiment/packaged/dashi_concentrate,
		/obj/item/reagent_containers/food/condiment/packaged/peanut_butter,
		/obj/item/reagent_containers/food/condiment/packaged/cherryjelly,
		/obj/item/reagent_containers/food/condiment/packaged/honey,
		/obj/item/reagent_containers/food/condiment/enzyme,
		/obj/item/reagent_containers/food/condiment/peppermill,
	))
		new condiment(src)

// ---- The chef starts with a kitchen ----

/datum/outfit/job/survivor/chef
	l_hand = /obj/item/storage/box/cooking_kit
	r_hand = /obj/item/machine_kit/range

/datum/job/survivor/chef/get_spawn_message_information(mob/new_player)
	. = ..()
	. += separator_hr("[span_role_header("<b>Cooking</b>")]")
	. += span_role_body("Use the flat-packed range in your hand to set up a kitchen. Press <b>Cook</b> in the crafting menu to see what you can make and what it takes. \
		Food can also be examined to see how to cut, bake, fry or dry it. Dinnerware vendors have tools and flour, and more machines come in supply crates.")

// ---- Vendors ----

/obj/machinery/vending/dinnerware/Initialize(mapload)
	products = products + list(
		/obj/item/reagent_containers/cup/soup_pot = 3,
		/obj/item/plate/oven_tray = 4,
		/obj/item/reagent_containers/cup/bowl = 20,
		/obj/item/plate = 10,
		/obj/item/plate/large = 5,
		/obj/item/plate/small = 5,
		/obj/item/popsicle_stick = 20,
		/obj/item/storage/box/condiments = 3,
		/obj/item/reagent_containers/food/condiment/packaged/flour = 10,
		/obj/item/reagent_containers/food/condiment/packaged/rice = 10,
		/obj/item/reagent_containers/food/condiment/packaged/cornmeal = 5,
		/obj/item/reagent_containers/food/condiment/packaged/milk = 10,
		/obj/item/reagent_containers/food/condiment/packaged/soymilk = 5,
		/obj/item/reagent_containers/food/condiment/packaged/coconut_milk = 5,
		/obj/item/reagent_containers/food/condiment/packaged/yoghurt = 5,
		/obj/item/reagent_containers/food/condiment/packaged/vegetable_oil = 5,
		/obj/item/reagent_containers/food/condiment/sugar = 5,
		/obj/item/reagent_containers/food/condiment/saltshaker = 5,
		/obj/item/storage/fancy/egg_box = 5,
		/obj/item/food/butter = 10,
	)
	return ..()

/obj/machinery/vending/hydroseeds/Initialize(mapload)
	var/list/new_seeds = list()
	for(var/seed in list(
		/obj/item/seeds/aloe,
		/obj/item/seeds/greenbeans,
		/obj/item/seeds/toechtauese,
		/obj/item/seeds/lanternfruit,
		/obj/item/seeds/bell_pepper,
		/obj/item/seeds/cucumber,
		/obj/item/seeds/rose,
		/obj/item/seeds/garlic,
		/obj/item/seeds/herbs,
		/obj/item/seeds/korta_nut,
		/obj/item/seeds/olive,
		/obj/item/seeds/onion,
		/obj/item/seeds/onion_red,
		/obj/item/seeds/peas,
		/obj/item/seeds/pineapple,
		/obj/item/seeds/plum,
		/obj/item/seeds/rainbow_flower,
		/obj/item/seeds/tea,
		/obj/item/seeds/coffee,
		/obj/item/seeds/tobacco,
		/obj/item/seeds/cotton,
		/obj/item/seeds/oat,
		/obj/item/seeds/redbeet,
		/obj/item/seeds/parsnip,
		/obj/item/seeds/potato_sweet,
		/obj/item/seeds/vanillapod,
		/obj/item/seeds/bluecherries,
		/obj/item/seeds/ghost_chili,
		/obj/item/seeds/koibeans,
		/obj/item/seeds/butterbeans,
		/obj/item/seeds/peppercorn,
		/obj/item/seeds/lily,
		/obj/item/seeds/geranium,
	))
		new_seeds[seed] = 10
	products = products + new_seeds
	return ..()

// ---- Requisitions ----

/datum/supply_packs/imports/kitchen_basic
	name = "Kitchen starter pack (range, griddle, cooking kit)"
	contains = list(/obj/item/machine_kit/range, /obj/item/machine_kit/griddle, /obj/item/storage/box/cooking_kit)
	cost = 10

/datum/supply_packs/imports/kitchen_advanced
	name = "Kitchen expansion pack (fryer, processor, grinder, microwave)"
	contains = list(/obj/item/machine_kit/deep_fryer, /obj/item/machine_kit/processor, /obj/item/machine_kit/grinder, /obj/item/machine_kit/microwave)
	cost = 15

/datum/supply_packs/imports/kitchen_sweets
	name = "Ice cream vat and drying rack"
	contains = list(/obj/item/machine_kit/icecream_vat, /obj/item/machine_kit/drying_rack)
	cost = 10

/datum/supply_packs/imports/kitchen_boards
	name = "Kitchen circuit boards"
	contains = list(
		/obj/item/circuitboard/machine/kitchen/oven,
		/obj/item/circuitboard/machine/kitchen/range,
		/obj/item/circuitboard/machine/kitchen/stove,
		/obj/item/circuitboard/machine/kitchen/deep_fryer,
		/obj/item/circuitboard/machine/kitchen/griddle,
		/obj/item/circuitboard/machine/kitchen/processor,
		/obj/item/circuitboard/machine/kitchen/microwave,
		/obj/item/circuitboard/machine/kitchen/grinder,
		/obj/item/circuitboard/machine/kitchen/biogenerator,
		/obj/item/circuitboard/machine/kitchen/seed_extractor,
	)
	cost = 10

/datum/supply_packs/imports/cooking_ingredients
	name = "Cooking ingredients"
	contains = list(
		/obj/item/storage/box/condiments,
		/obj/item/reagent_containers/food/condiment/packaged/flour,
		/obj/item/reagent_containers/food/condiment/packaged/flour,
		/obj/item/reagent_containers/food/condiment/packaged/rice,
		/obj/item/reagent_containers/food/condiment/packaged/cornmeal,
		/obj/item/reagent_containers/food/condiment/packaged/milk,
		/obj/item/reagent_containers/food/condiment/packaged/milk,
		/obj/item/reagent_containers/food/condiment/packaged/coconut_milk,
		/obj/item/reagent_containers/food/condiment/packaged/yoghurt,
		/obj/item/storage/fancy/egg_box,
		/obj/item/storage/fancy/egg_box,
		/obj/item/food/butter,
		/obj/item/food/butter,
	)
	cost = 5

/datum/supply_packs/imports/cooking_meat
	name = "Raw meat and fish"
	contains = list(
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/reagent_containers/food/snacks/meat,
		/obj/item/food/meat/slab/chicken,
		/obj/item/food/meat/slab/chicken,
		/obj/item/reagent_containers/food/snacks/carpmeat,
		/obj/item/reagent_containers/food/snacks/carpmeat,
		/obj/item/food/ink_sac,
	)
	cost = 5

/datum/supply_packs/imports/farming
	name = "Farming pack (two trays, seed extractor, biogenerator, tools)"
	contains = list(
		/obj/item/machine_kit/hydroponics,
		/obj/item/machine_kit/hydroponics,
		/obj/item/machine_kit/seed_extractor,
		/obj/item/machine_kit/biogenerator,
		/obj/item/storage/bag/plants,
		/obj/item/tool/minihoe,
		/obj/item/reagent_containers/glass/bucket,
	)
	cost = 15

/datum/supply_packs/imports/seeds_kitchen
	name = "Kitchen garden seeds"
	contains = list(
		/obj/item/seeds/onion,
		/obj/item/seeds/garlic,
		/obj/item/seeds/herbs,
		/obj/item/seeds/cucumber,
		/obj/item/seeds/peas,
		/obj/item/seeds/greenbeans,
		/obj/item/seeds/bell_pepper,
		/obj/item/seeds/olive,
		/obj/item/seeds/oat,
		/obj/item/seeds/redbeet,
		/obj/item/seeds/parsnip,
		/obj/item/seeds/potato_sweet,
		/obj/item/seeds/tomatoseed,
		/obj/item/seeds/potatoseed,
		/obj/item/seeds/wheatseed,
		/obj/item/seeds/carrotseed,
		/obj/item/seeds/cabbageseed,
	)
	cost = 5

/datum/supply_packs/imports/seeds_exotic
	name = "Exotic seeds"
	contains = list(
		/obj/item/seeds/pineapple,
		/obj/item/seeds/plum,
		/obj/item/seeds/tea,
		/obj/item/seeds/coffee,
		/obj/item/seeds/tobacco,
		/obj/item/seeds/cotton,
		/obj/item/seeds/aloe,
		/obj/item/seeds/korta_nut,
		/obj/item/seeds/toechtauese,
		/obj/item/seeds/lanternfruit,
		/obj/item/seeds/vanillapod,
		/obj/item/seeds/bluecherries,
		/obj/item/seeds/rose,
	)
	cost = 5

/datum/supply_packs/imports/cooking_seafood
	name = "Frozen seafood"
	contains = list(
		/obj/item/food/fishmeat/moonfish,
		/obj/item/food/fishmeat/moonfish,
		/obj/item/food/moonfish_eggs,
		/obj/item/food/fishmeat/armorfish,
		/obj/item/food/fishmeat/armorfish,
		/obj/item/food/fishmeat/octopus,
		/obj/item/food/fishmeat/octopus,
		/obj/item/food/fishmeat/gunner_jellyfish/supply,
		/obj/item/food/meat/slab/rawcrab,
		/obj/item/food/meat/slab/rawcrab,
	)
	cost = 5

/datum/supply_packs/imports/cooking_canned
	name = "Canned food"
	contains = list(
		/obj/item/food/canned/beans,
		/obj/item/food/canned/beans,
		/obj/item/food/canned/tomatoes,
		/obj/item/food/canned/tomatoes,
		/obj/item/food/canned/peaches,
		/obj/item/food/canned/pine_nuts,
		/obj/item/food/canned/chap,
		/obj/item/food/canned/chap,
		/obj/item/food/canned/squid_ink,
		/obj/item/food/canned/jellyfish,
		/obj/item/food/canned/desert_snails,
		/obj/item/food/canned/larvae,
	)
	cost = 5

/datum/supply_packs/imports/cooking_exotic_meat
	name = "Exotic meats"
	contains = list(
		/obj/item/food/meat/slab/spider,
		/obj/item/food/spidereggs,
		/obj/item/food/spiderling,
		/obj/item/reagent_containers/food/snacks/bearmeat,
		/obj/item/reagent_containers/food/snacks/meat/corgi,
		/obj/item/food/meat/slab/goliath,
		/obj/item/food/meat/slab/pig,
		/obj/item/food/meat/slab/penguin,
	)
	cost = 10

/datum/supply_packs/imports/cooking_snacks
	name = "Packaged snacks for cooking"
	contains = list(
		/obj/item/food/peanuts,
		/obj/item/food/peanuts,
		/obj/item/food/peanuts/salted,
		/obj/item/food/peanuts/salted,
		/obj/item/food/cnds,
		/obj/item/food/cnds,
		/obj/item/food/pickled_voltvine,
		/obj/item/food/ready_donk/mac_n_cheese,
		/obj/item/food/ready_donk/mac_n_cheese,
	)
	cost = 5
