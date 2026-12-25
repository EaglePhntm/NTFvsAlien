// More places to get things from: everything tgstation sells and we did not

/obj/item/machine_kit/coffeemaker
	machine_type = /obj/machinery/coffeemaker

/obj/item/machine_kit/impressa
	machine_type = /obj/machinery/coffeemaker/impressa

/obj/item/machine_kit/monkey_recycler
	machine_type = /obj/machinery/monkey_recycler

/obj/item/machine_kit/dehydrator
	machine_type = /obj/machinery/drying_rack/dehydrator

/obj/item/machine_kit/food_fridge
	machine_type = /obj/machinery/smartfridge/food

/obj/item/machine_kit/disk_fridge
	machine_type = /obj/machinery/smartfridge/disks

/obj/item/machine_kit/food_cart
	machine_type = /obj/machinery/food_cart

/obj/item/machine_kit/restaurant_portal
	machine_type = /obj/machinery/restaurant_portal

/obj/item/machine_kit/bar_portal
	machine_type = /obj/machinery/restaurant_portal/bar

/obj/item/machine_kit/wireless_microwave
	machine_type = /obj/machinery/microwave/engineering

// ---- Vendors ----

/obj/machinery/vending/snack/Initialize(mapload)
	products = (products || list()) + list(
		/obj/item/reagent_containers/food/snacks/chips = 10,
		/obj/item/food/chips/shrimp = 10,
		/obj/item/food/cornchips/random = 10,
		/obj/item/food/peanuts = 10,
		/obj/item/food/peanuts/random = 10,
		/obj/item/food/cnds = 10,
		/obj/item/food/cnds/random = 10,
		/obj/item/food/semki = 10,
		/obj/item/food/energybar = 10,
		/obj/item/food/hot_shots = 10,
		/obj/item/food/sticko = 10,
		/obj/item/food/sticko/random = 10,
		/obj/item/food/shok_roks = 10,
		/obj/item/food/shok_roks/random = 10,
		/obj/item/reagent_containers/food/snacks/syndicake = 10,
		/obj/item/food/spacers_sidekick = 10,
		/obj/item/food/pistachios = 10,
		/obj/item/food/swirl_lollipop = 10,
		/obj/item/food/gumball = 10,
		/obj/item/food/bubblegum = 10,
		/obj/item/food/bubblegum/wake_up = 5,
		/obj/item/food/bubblegum/nicotine = 5,
		/obj/item/reagent_containers/food/snacks/candy = 10,
		/obj/item/reagent_containers/food/snacks/no_raisin = 10,
		/obj/item/reagent_containers/food/snacks/sosjerky = 10,
		/obj/item/reagent_containers/food/snacks/spacetwinkie = 10,
		/obj/item/reagent_containers/food/snacks/cheesiehonkers = 10,
		/obj/item/food/peanuts/ban_appeal = 2,
		/obj/item/food/candy/bronx = 2,
		/obj/item/storage/box/coffeepack = 3,
	)
	return ..()

/obj/machinery/vending/coffee/Initialize(mapload)
	products = (products || list()) + list(
		/obj/item/reagent_containers/cup/glass/coffee_cup = 20,
		/obj/item/coffee_cartridge = 5,
		/obj/item/coffee_cartridge/fancy = 3,
		/obj/item/coffee_cartridge/decaf = 3,
		/obj/item/storage/box/coffeepack = 3,
		/obj/item/storage/box/coffeepack/robusta = 3,
		/obj/item/reagent_containers/food/condiment/coffee_pack/sugar = 20,
		/obj/item/reagent_containers/food/condiment/coffee_pack/astrotame = 20,
		/obj/item/reagent_containers/food/condiment/coffee_pack/creamer = 20,
	)
	return ..()

/obj/machinery/vending/boozeomat/Initialize(mapload)
	products = (products || list()) + list(
		/obj/item/reagent_containers/cup/glass/bottle/curacao = 5,
		/obj/item/reagent_containers/cup/glass/bottle/applejack = 5,
		/obj/item/reagent_containers/cup/glass/bottle/wine_voltaic = 5,
		/obj/item/reagent_containers/cup/glass/bottle/grenadine = 5,
		/obj/item/reagent_containers/cup/glass/bottle/hcider = 5,
		/obj/item/reagent_containers/cup/glass/bottle/amaretto = 5,
		/obj/item/reagent_containers/cup/glass/bottle/ale = 5,
		/obj/item/reagent_containers/cup/glass/bottle/grappa = 5,
		/obj/item/reagent_containers/cup/glass/bottle/navy_rum = 5,
		/obj/item/reagent_containers/cup/glass/bottle/maltliquor = 5,
		/obj/item/reagent_containers/cup/glass/bottle/sake = 5,
		/obj/item/reagent_containers/cup/glass/bottle/coconut_rum = 5,
		/obj/item/reagent_containers/cup/glass/bottle/yuyake = 5,
		/obj/item/reagent_containers/cup/glass/bottle/shochu = 5,
		/obj/item/reagent_containers/cup/glass/bottle/juice/pineapplejuice = 5,
		/obj/item/reagent_containers/cup/glass/bottle/juice/menthol = 5,
		/obj/item/reagent_containers/cup/glass/bottle/hakka_mate = 5,
		/obj/item/reagent_containers/cup/glass/bottle/fernet = 5,
		/obj/item/reagent_containers/cup/glass/bottle/champagne = 5,
		/obj/item/reagent_containers/cup/glass/bottle/trappist = 5,
		/obj/item/reagent_containers/cup/glass/bottle/bitters = 5,
		/obj/item/reagent_containers/cup/glass/bottle/goldschlager = 5,
		/obj/item/reagent_containers/cup/glass/bottle/patron = 5,
		/obj/item/reagent_containers/cup/glass/bottle/rootbeer = 5,
		/obj/item/reagent_containers/cup/glass/bottle/mushi_kombucha = 5,
		/obj/item/reagent_containers/cup/glass/bottle/juice/dreadnog = 5,
		/obj/item/reagent_containers/cup/glass/bottle/small = 10,
		/obj/item/reagent_containers/cup/glass/bottle = 20,
		/obj/item/reagent_containers/cup/soda_cans/beer/rice = 10,
		/obj/item/reagent_containers/cup/soda_cans/sol_dry = 10,
		/obj/item/reagent_containers/cup/soda_cans/melon_soda = 10,
		/obj/item/reagent_containers/cup/glass/drinkingglass/shotglass = 20,
		/obj/item/reagent_containers/cup/glass/colocup = 20,
		/obj/item/reagent_containers/food/drinks/shaker = 3,
	)
	return ..()

/obj/machinery/vending/cola/Initialize(mapload)
	products = (products || list()) + list(
		/obj/item/reagent_containers/cup/soda_cans/space_mountain_wind = 10,
		/obj/item/reagent_containers/cup/soda_cans/dr_gibb = 10,
		/obj/item/reagent_containers/cup/soda_cans/starkist = 10,
		/obj/item/reagent_containers/cup/soda_cans/space_up = 10,
		/obj/item/reagent_containers/cup/soda_cans/pwr_game = 10,
		/obj/item/reagent_containers/cup/soda_cans/lemon_lime = 10,
		/obj/item/reagent_containers/cup/soda_cans/sol_dry = 10,
		/obj/item/reagent_containers/cup/soda_cans/volt_energy = 10,
		/obj/item/reagent_containers/cup/soda_cans/thirteenloko = 10,
		/obj/item/reagent_containers/cup/soda_cans/shamblers = 10,
		/obj/item/reagent_containers/cup/soda_cans/wellcheers = 10,
		/obj/item/reagent_containers/cup/soda_cans/air = 10,
		/obj/item/reagent_containers/cup/soda_cans/monkey_energy = 10,
		/obj/item/reagent_containers/cup/soda_cans/grey_bull = 10,
		/obj/item/reagent_containers/cup/glass/bottle/mushi_kombucha = 5,
		/obj/item/reagent_containers/cup/glass/bottle/rootbeer = 5,
	)
	return ..()

// Added on top of what supplies.dm adds
/obj/machinery/vending/dinnerware/Initialize(mapload)
	products = products + list(
		/obj/item/reagent_containers/cup/soup_ladle = 3,
		/obj/item/reagent_containers/cup/glass/sillycup = 20,
		/obj/item/reagent_containers/food/condiment/packaged/grounding_solution = 5,
		/obj/item/tool/kitchen/tongs = 3,
		/obj/item/reagent_containers/food/condiment/coffee_pack/astrotame = 10,
		/obj/item/reagent_containers/food/condiment/coffee_pack/sugar = 10,
	)
	return ..()

/obj/machinery/vending/hydroseeds/Initialize(mapload)
	var/list/new_seeds = list()
	for(var/seed in list(
		/obj/item/seeds/grassseed,
		/obj/item/seeds/grass_carpet,
		/obj/item/seeds/shrub,
		/obj/item/seeds/bamboo,
		/obj/item/seeds/towermycelium,
		/obj/item/seeds/steelcap,
		/obj/item/seeds/ambrosiavulgarisseed,
		/obj/item/seeds/cherryseed,
		/obj/item/seeds/berryseed,
		/obj/item/seeds/glowshroom,
		/obj/item/seeds/chantermycelium,
		/obj/item/seeds/plumpmycelium,
		/obj/item/seeds/reishimycelium,
		/obj/item/seeds/amanitamycelium,
		/obj/item/seeds/libertymycelium,
		/obj/item/seeds/nettleseed,
	))
		if(!products[seed])
			new_seeds[seed] = 5
	products = products + new_seeds
	return ..()

// ---- Crates ----

/datum/supply_packs/imports/coffee_equipment
	name = "Coffee equipment (coffeemaker, cartridges, beans)"
	contains = list(
		/obj/item/machine_kit/coffeemaker,
		/obj/item/storage/box/coffee_cart_rack,
		/obj/item/storage/box/coffeepack,
		/obj/item/storage/box/coffeepack/robusta,
		/obj/item/reagent_containers/cup/coffeepot,
		/obj/item/reagent_containers/food/condiment/packaged/milk,
		/obj/item/reagent_containers/food/condiment/sugar,
	)
	cost = 10

/datum/supply_packs/imports/coffee_impressa
	name = "Impressa coffeemaker (makes coffee from beans)"
	contains = list(
		/obj/item/machine_kit/impressa,
		/obj/item/storage/box/coffeepack,
		/obj/item/storage/box/coffeepack,
		/obj/item/storage/box/coffeepack/robusta,
	)
	cost = 15

/datum/supply_packs/imports/food_cart
	name = "Food cart (griddle, fridge and table in one)"
	contains = list(
		/obj/item/machine_kit/food_cart,
	)
	cost = 15

/datum/supply_packs/imports/restaurant
	name = "Restaurant for robot tourists (portal, seat placer)"
	contains = list(
		/obj/item/machine_kit/restaurant_portal,
		/obj/item/restaurant_seater,
	)
	cost = 15

/datum/supply_packs/imports/restaurant_bar
	name = "Bar for robot tourists (portal, seat placer)"
	contains = list(
		/obj/item/machine_kit/bar_portal,
		/obj/item/restaurant_seater/bar,
	)
	cost = 15

/datum/supply_packs/imports/kitchen_storage
	name = "Food storage (food fridge, dehydrator, disk storage)"
	contains = list(
		/obj/item/machine_kit/food_fridge,
		/obj/item/machine_kit/dehydrator,
		/obj/item/machine_kit/disk_fridge,
	)
	cost = 10

/datum/supply_packs/imports/monkey_recycler
	name = "Monkey recycler and cubes"
	contains = list(
		/obj/item/machine_kit/monkey_recycler,
		/obj/item/reagent_containers/food/snacks/monkeycube,
		/obj/item/reagent_containers/food/snacks/monkeycube,
		/obj/item/reagent_containers/food/snacks/monkeycube,
		/obj/item/reagent_containers/food/snacks/monkeycube,
		/obj/item/food/monkeycube/chicken,
		/obj/item/food/monkeycube/chicken,
		/obj/item/food/monkeycube/bee,
	)
	cost = 10

/datum/supply_packs/imports/odd_cubes
	name = "Mystery animal cubes"
	contains = list(
		/obj/item/food/monkeycube/random,
		/obj/item/food/monkeycube/random,
		/obj/item/food/monkeycube/random,
		/obj/item/food/monkeycube/random,
	)
	cost = 10

/datum/supply_packs/imports/wireless_microwave
	name = "Wireless microwave"
	contains = list(
		/obj/item/machine_kit/wireless_microwave,
	)
	cost = 8

/datum/supply_packs/imports/grilling_kit
	name = "Grilling starter kit"
	contains = list(
		/obj/item/machine_kit/grill,
		/obj/item/stack/sheet/wood,
		/obj/item/stack/sheet/wood,
		/obj/item/stack/sheet/wood,
		/obj/item/stack/sheet/wood,
		/obj/item/stack/sheet/wood,
		/obj/item/tool/kitchen/tongs,
		/obj/item/reagent_containers/cup/soda_cans/monkey_energy,
		/obj/item/reagent_containers/cup/soda_cans/monkey_energy,
	)
	cost = 8

/datum/supply_packs/imports/theatre_props
	name = "Theatre props (clown, mime and wizard costumes)"
	contains = list(
		/obj/item/clothing/mask/gas/clown_hat,
		/obj/item/clothing/shoes/clown_shoes,
		/obj/item/clothing/mask/gas/mime,
		/obj/item/toy/crayon/mime,
		/obj/item/toy/crayon/mime,
		/obj/item/clothing/mask/fakemoustache,
		/obj/item/clothing/head/wizard/fake,
		/obj/item/ectoplasm,
		/obj/item/ectoplasm,
	)
	cost = 8

/datum/supply_packs/imports/beekeeper_suits
	name = "Beekeeper suits"
	contains = list(
		/obj/item/clothing/head/beekeeper_head,
		/obj/item/clothing/head/beekeeper_head,
		/obj/item/clothing/suit/beekeeper_suit,
		/obj/item/clothing/suit/beekeeper_suit,
		/obj/item/weapon/flyswatter,
		/obj/item/weapon/flyswatter,
	)
	cost = 5

/datum/supply_packs/imports/fruit
	name = "Fruit variety pack"
	contains = list(
		/obj/item/reagent_containers/food/snacks/grown/lime,
		/obj/item/reagent_containers/food/snacks/grown/orange,
		/obj/item/reagent_containers/food/snacks/grown/watermelon,
		/obj/item/reagent_containers/food/snacks/grown/apple,
		/obj/item/reagent_containers/food/snacks/grown/berries,
		/obj/item/reagent_containers/food/snacks/grown/lemon,
		/obj/item/reagent_containers/food/snacks/grown/banana,
		/obj/item/food/grown/pineapple,
		/obj/item/reagent_containers/food/snacks/grown/grapes,
		/obj/item/reagent_containers/food/snacks/grown/cherries,
	)
	cost = 5

/datum/supply_packs/imports/vegetables
	name = "Vegetable variety pack"
	contains = list(
		/obj/item/reagent_containers/food/snacks/grown/chili,
		/obj/item/reagent_containers/food/snacks/grown/corn,
		/obj/item/reagent_containers/food/snacks/grown/tomato,
		/obj/item/reagent_containers/food/snacks/grown/potato,
		/obj/item/reagent_containers/food/snacks/grown/carrot,
		/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle,
		/obj/item/food/grown/onion,
		/obj/item/reagent_containers/food/snacks/grown/pumpkin,
		/obj/item/food/grown/cucumber,
		/obj/item/reagent_containers/food/snacks/grown/cabbage,
		/obj/item/reagent_containers/food/snacks/grown/eggplant,
		/obj/item/food/grown/garlic,
	)
	cost = 5

/datum/supply_packs/imports/meat_variety
	name = "Excellent meat"
	contains = list(
		/obj/item/food/meat/slab/human/mutant/slime,
		/obj/item/food/meat/slab/killertomato,
		/obj/item/reagent_containers/food/snacks/bearmeat,
		/obj/item/reagent_containers/food/snacks/meat/xeno,
		/obj/item/food/meat/slab/spider,
		/obj/item/food/meat/slab/penguin,
		/obj/item/reagent_containers/food/snacks/meat/human,
		/obj/item/food/meat/slab/human/mutant/lizard,
		/obj/item/food/meat/slab/human/mutant/ethereal,
		/obj/item/food/meat/slab/gondola,
		/obj/item/food/meat/slab/human/mutant/golem,
		/obj/item/food/meat/slab/human/mutant/moth,
		/obj/item/food/meat/slab/human/mutant/fly,
		/obj/item/food/meat/slab/human/mutant/shadow,
		/obj/item/food/meat/slab/goliath,
		/obj/item/food/meat/rawbacon,
		/obj/item/reagent_containers/food/snacks/carpmeat,
		/obj/item/food/spiderleg,
	)
	randomised_num_contained = 8
	cost = 10

/datum/supply_packs/imports/pizza
	name = "Pizzas"
	contains = list(
		/obj/item/pizzabox/margherita,
		/obj/item/pizzabox/mushroom,
		/obj/item/pizzabox/meat,
		/obj/item/pizzabox/vegetable,
		/obj/item/pizzabox/pineapple,
		/obj/item/pizzabox/donkpocket,
		/obj/item/pizzabox/dank,
		/obj/item/pizzabox/sassysage,
	)
	randomised_num_contained = 5
	cost = 8

/datum/supply_packs/imports/donkpockets
	name = "Donk-pocket variety pack"
	contains = list(
		/obj/item/reagent_containers/food/snacks/donkpocket,
		/obj/item/reagent_containers/food/snacks/donkpocket/spicy,
		/obj/item/reagent_containers/food/snacks/donkpocket/teriyaki,
		/obj/item/reagent_containers/food/snacks/donkpocket/pizza,
		/obj/item/reagent_containers/food/snacks/donkpocket/honk,
		/obj/item/reagent_containers/food/snacks/donkpocket/berry,
		/obj/item/reagent_containers/food/snacks/donkpocket/gondola,
		/obj/item/reagent_containers/food/snacks/donkpocket/dankpocket,
	)
	cost = 5

/datum/supply_packs/imports/ready_donk
	name = "Ready-Donk variety pack"
	contains = list(
		/obj/item/food/ready_donk,
		/obj/item/food/ready_donk/mac_n_cheese,
		/obj/item/food/ready_donk/donkhiladas,
		/obj/item/food/ready_donk/nachos_grandes,
		/obj/item/food/ready_donk/donkrange_chicken,
		/obj/item/food/ready_donk/salisbury_steak,
		/obj/item/food/ready_donk/country_chicken,
	)
	cost = 5

/datum/supply_packs/imports/odd_rations
	name = "Expired rations and odd sweets"
	contains = list(
		/obj/item/food/sustenance_bar,
		/obj/item/food/sustenance_bar/neapolitan,
		/obj/item/food/sustenance_bar/cheese,
		/obj/item/food/sustenance_bar/mint,
		/obj/item/food/sustenance_bar/wonka,
		/obj/item/food/rationpack,
		/obj/item/food/canned/peaches/maint,
		/obj/item/food/virtual_chocolate,
		/obj/item/food/bubblegum/happiness,
		/obj/item/food/bubblegum/bubblegum,
	)
	randomised_num_contained = 6
	cost = 4

/datum/supply_packs/imports/seeds_rare
	name = "Rare seeds (seedlings, bamboo, replica pods and more)"
	contains = list(
		/obj/item/seeds/amanitamycelium,
		/obj/item/seeds/bamboo,
		/obj/item/seeds/eggy,
		/obj/item/seeds/libertymycelium,
		/obj/item/seeds/nettleseed,
		/obj/item/seeds/odious_puffball,
		/obj/item/seeds/plumpmycelium,
		/obj/item/seeds/replicapod,
		/obj/item/seeds/reishimycelium,
		/obj/item/seeds/rainbow_flower,
		/obj/item/seeds/seedling,
		/obj/item/seeds/shrub,
		/obj/item/seeds/random,
		/obj/item/seeds/organ_tree,
		/obj/item/seeds/snapcorn,
		/obj/item/seeds/durathread,
	)
	randomised_num_contained = 8
	cost = 10

/datum/supply_packs/imports/seeds_smuggled
	name = "Smuggled seeds (some of these bite, shoot or explode)"
	contains = list(
		/obj/item/seeds/gatfruit,
		/obj/item/seeds/kronkus,
		/obj/item/seeds/starthistle,
		/obj/item/seeds/cherry_bomb,
		/obj/item/seeds/novaflower,
		/obj/item/seeds/killertomatoseed,
		/obj/item/seeds/deathnettleseed,
		/obj/item/seeds/ambrosiadeusseed,
		/obj/item/seeds/cannabis,
		/obj/item/seeds/corpse_flower,
		/obj/item/seeds/galaxythistle,
		/obj/item/seeds/banana_bluespace,
		/obj/item/seeds/seedling_evil,
	)
	randomised_num_contained = 5
	cost = 20

/datum/supply_packs/imports/tiziran
	name = "Tiziran food box"
	contains = list(
		/obj/item/food/canned/larvae,
		/obj/item/food/canned/desert_snails,
		/obj/item/food/canned/jellyfish,
		/obj/item/food/grown/korta_nut,
		/obj/item/food/grown/korta_nut,
		/obj/item/reagent_containers/cup/glass/bottle/mushi_kombucha,
		/obj/item/food/meat/slab/goliath,
		/obj/item/food/moonfish_eggs,
		/obj/item/food/fishmeat/moonfish,
		/obj/item/food/fishmeat/armorfish,
		/obj/item/food/fishmeat/gunner_jellyfish/supply,
		/obj/item/food/meat/slab/human/mutant/lizard,
		/obj/item/reagent_containers/cup/glass/bottle/bitters,
	)
	cost = 8

/datum/supply_packs/imports/mothic
	name = "Mothic food box"
	contains = list(
		/obj/item/food/canned/tomatoes,
		/obj/item/food/canned/pine_nuts,
		/obj/item/food/canned/squid_ink,
		/obj/item/food/grown/toechtauese,
		/obj/item/food/grown/herbs,
		/obj/item/food/grown/herbs,
		/obj/item/food/grown/garlic,
		/obj/item/food/grown/garlic,
		/obj/item/reagent_containers/food/condiment/packaged/cornmeal,
		/obj/item/reagent_containers/food/condiment/packaged/flour,
		/obj/item/reagent_containers/food/condiment/packaged/yoghurt,
		/obj/item/reagent_containers/food/condiment/packaged/olive_oil,
		/obj/item/reagent_containers/food/condiment/packaged/vinegar,
		/obj/item/reagent_containers/food/condiment/packaged/milk,
	)
	cost = 8

/datum/supply_packs/imports/sauces
	name = "Odd ingredients (slime jelly, caramel, laughin syrup)"
	contains = list(
		/obj/item/reagent_containers/glass/bottle/cooking/slimejelly,
		/obj/item/reagent_containers/glass/bottle/cooking/slimejelly,
		/obj/item/reagent_containers/glass/bottle/cooking/caramel,
		/obj/item/reagent_containers/glass/bottle/cooking/laughsyrup,
		/obj/item/reagent_containers/glass/bottle/cooking/korta_nectar,
		/obj/item/reagent_containers/glass/bottle/cooking/enriched_electricity,
	)
	cost = 8

/datum/supply_packs/imports/party
	name = "Party supplies"
	contains = list(
		/obj/item/reagent_containers/food/drinks/shaker,
		/obj/item/reagent_containers/cup/glass/bottle/patron,
		/obj/item/reagent_containers/cup/glass/bottle/goldschlager,
		/obj/item/reagent_containers/cup/glass/bottle/champagne,
		/obj/item/reagent_containers/cup/soda_cans/beer,
		/obj/item/reagent_containers/cup/soda_cans/beer,
		/obj/item/reagent_containers/cup/soda_cans/beer,
		/obj/item/reagent_containers/cup/soda_cans/beer,
		/obj/item/reagent_containers/cup/soda_cans/beer,
		/obj/item/reagent_containers/cup/soda_cans/beer,
		/obj/item/reagent_containers/cup/soda_cans/cola,
		/obj/item/reagent_containers/cup/soda_cans/cola,
		/obj/item/reagent_containers/cup/soda_cans/cola,
		/obj/item/reagent_containers/cup/soda_cans/cola,
	)
	cost = 8

/datum/supply_packs/imports/wedding
	name = "Wedding flowers"
	contains = list(
		/obj/item/bouquet,
		/obj/item/bouquet/sunflower,
		/obj/item/bouquet/poppy,
		/obj/item/bouquet/rose,
		/obj/item/reagent_containers/cup/glass/bottle/champagne,
	)
	cost = 5

// ---- Bottles of things that are hard to make ----

/obj/item/reagent_containers/glass/bottle/cooking
	name = "syrup bottle"
	desc = "A bottle of something to cook with."

/obj/item/reagent_containers/glass/bottle/cooking/slimejelly
	name = "slime jelly bottle"
	list_reagents = list(/datum/reagent/toxin/slimejelly = 60)

/obj/item/reagent_containers/glass/bottle/cooking/caramel
	name = "caramel syrup bottle"
	list_reagents = list(/datum/reagent/consumable/caramel = 60)

/obj/item/reagent_containers/glass/bottle/cooking/laughsyrup
	name = "laughin' syrup bottle"
	list_reagents = list(/datum/reagent/consumable/laughsyrup = 60)

/obj/item/reagent_containers/glass/bottle/cooking/korta_nectar
	name = "korta nectar bottle"
	list_reagents = list(/datum/reagent/consumable/korta_nectar = 60)

/obj/item/reagent_containers/glass/bottle/cooking/enriched_electricity
	name = "enriched liquid electricity bottle"
	list_reagents = list(/datum/reagent/consumable/liquidelectricity/enriched = 60)
