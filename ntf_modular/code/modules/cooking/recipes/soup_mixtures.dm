// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: soup_mixtures.dm

/datum/chemical_reaction/food/soup/meatballsoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/meatball = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/meatball_soup = 30, /datum/reagent/water = 9)

/datum/chemical_reaction/food/soup/vegetable_soup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/vegetable_soup = 30, /datum/reagent/water = 9)

/datum/chemical_reaction/food/soup/nettlesoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/grown/nettle = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/nettle = 30,
		/datum/reagent/water = 9,
		/datum/reagent/medicine/tricordrazine = 6,
	)
	ingredient_reagent_multiplier = 0.2
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/wingfangchu
	required_reagents = list(/datum/reagent/water = 50, /datum/reagent/consumable/soysauce = 5)
	required_ingredients = list(/obj/item/food/meat/cutlet/xeno = 2)
	results = list(/datum/reagent/consumable/nutriment/soup/wingfangchu = 30, /datum/reagent/consumable/soysauce = 10)

/datum/chemical_reaction/food/soup/hotchili
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/hotchili = 30,
		/datum/reagent/consumable/tomatojuice = 10,
		/* /datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 4 */,
	)
	ingredient_reagent_multiplier = 0.33
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/coldchili
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/grown/icepepper = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/coldchili = 30, /datum/reagent/consumable/tomatojuice = 10)
	ingredient_reagent_multiplier = 0.33
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/clownchili
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/clothing/shoes/clown_shoes = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/clownchili = 30,
		/datum/reagent/consumable/tomatojuice = 8,
		/datum/reagent/consumable/laughter = 4,
		/datum/reagent/consumable/banana = 4,
	)
	percentage_of_nutriment_converted = 0.15

/datum/chemical_reaction/food/soup/chili_sin_carne
	required_reagents = list(/datum/reagent/water = 30, /datum/reagent/water/salt = 10)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/chili_sin_carne = 30, /datum/reagent/consumable/tomatojuice = 10)

/datum/chemical_reaction/food/soup/tomatosoup
	required_reagents = list(/datum/reagent/water = 50, /datum/reagent/consumable/cream = 5)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/tomato = 2)
	results = list(
		/datum/reagent/consumable/nutriment/soup/tomato = 30,
		/datum/reagent/consumable/tomatojuice = 30,
		/* /datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/vitamin = 3 */,
	)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/eyeballsoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/tomato = 2, /obj/item/organ/eyes = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/eyeball = 20,
		/datum/reagent/consumable/nutriment/soup/tomato = 10,
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/tomatojuice = 6,
		/datum/reagent/consumable/liquidgibs = 6,
	)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/misosoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/soydope = 2, /obj/item/reagent_containers/food/snacks/tofu = 2)
	results = list(/datum/reagent/consumable/nutriment/soup/miso = 30, /datum/reagent/water = 10)
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/bloodsoup
	required_reagents = list(/datum/reagent/water = 10, /datum/reagent/blood = 10)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/bloodtomato = 2)
	results = list(
		/datum/reagent/blood = 10,
		/datum/reagent/water = 8,
		/datum/reagent/consumable/nutriment/protein = 7,
	)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/mysterysoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/badrecipe = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/mystery = 30)
	percentage_of_nutriment_converted = 0.33

/datum/chemical_reaction/food/soup/monkey
	required_reagents = list(
		/datum/reagent/water = 20,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/water/salt = 10,
		/datum/reagent/consumable/blackpepper = 5,
	)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/monkeycube = 1,
		/obj/item/reagent_containers/food/snacks/grown/banana = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/monkey = 30,
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/sodiumchloride = 4,
		/datum/reagent/consumable/blackpepper = 4,
	)

/datum/chemical_reaction/food/soup/mushroomsoup
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/milk = 10)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/mushroom = 30,
		/datum/reagent/consumable/nutriment = 9,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/milk = 2,
	)

/datum/chemical_reaction/food/soup/beetsoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/whitebeet = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/white_beet = 30, /datum/reagent/water = 10)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/stew
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 3,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/stew = 30, /datum/reagent/consumable/tomatojuice = 10)

/datum/chemical_reaction/food/soup/sweetpotatosoup
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/milk = 10)
	required_ingredients = list(/obj/item/food/grown/potato/sweet = 2)
	results = list(/datum/reagent/consumable/nutriment/soup/sweetpotato = 30, /datum/reagent/water = 10)

/datum/chemical_reaction/food/soup/redbeetsoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(/obj/item/food/grown/redbeet = 1, /obj/item/reagent_containers/food/snacks/grown/cabbage = 1)
	results = list(/datum/reagent/consumable/nutriment/soup/red_beet = 30, /datum/reagent/water = 10)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/onionsoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(/obj/item/food/grown/onion = 1, /obj/item/reagent_containers/food/snacks/cheesewedge = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/french_onion = 30,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/tomatojuice = 8,
	)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/bisque
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(/obj/item/food/meat/crab = 1, /obj/item/reagent_containers/food/snacks/soup/boiledrice = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/bisque = 30,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/water = 5,
	)

/datum/chemical_reaction/food/soup/bungocurry
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/cream = 10)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/chili = 1, /obj/item/food/grown/bungofruit = 1)
	results = list(/datum/reagent/consumable/nutriment/soup/bungo = 30, /datum/reagent/consumable/bungojuice = 15)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/electron
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/water/salt = 10)
	required_ingredients = list(/obj/item/food/grown/mushroom/jupitercup = 1)
	results = list(/datum/reagent/consumable/nutriment/soup/electrons = 30, /datum/reagent/consumable/liquidelectricity/enriched = 10)
	percentage_of_nutriment_converted = 0.10

/datum/chemical_reaction/food/soup/peasoup
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/food/grown/peas = 2,
		/obj/item/food/grown/parsnip = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/pea = 30, /datum/reagent/water = 10)

/datum/chemical_reaction/food/soup/indian_curry
	required_reagents = list(/datum/reagent/water = 50, /datum/reagent/consumable/cream = 5)
	required_ingredients = list(
		/obj/item/food/meat/slab/chicken = 1,
		/obj/item/food/grown/onion = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/food/grown/garlic = 1,
		/obj/item/food/butterslice = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/indian_curry = 30)

/datum/chemical_reaction/food/soup/oatmeal
	required_reagents = list(/datum/reagent/consumable/milk = 20)
	required_ingredients = list(/obj/item/food/grown/oat = 2)
	results = list(/datum/reagent/consumable/nutriment/soup/oatmeal = 20, /datum/reagent/consumable/nutriment/vitamin = 8)
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/zurek
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/flour = 10)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/food/grown/onion = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/zurek = 30)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/cullen_skink
	required_reagents = list(
		/datum/reagent/water = 40,
		/datum/reagent/consumable/milk = 10,
		/datum/reagent/consumable/blackpepper = 4,
	)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/cullen_skink = 30,
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/water = 6,
	)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/chicken_noodle_soup
	required_reagents = list(/datum/reagent/water = 30)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/food/meat/slab/chicken = 1,
		/obj/item/reagent_containers/food/snacks/pizzapasta/boiledspaghetti = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/chicken_noodle_soup = 30,
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment/protein = 5,
	)

/datum/chemical_reaction/food/soup/corn_chowder
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/cream = 5)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/food/meat/bacon = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/corn_chowder = 30,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/nutriment = 2,
	)

/datum/chemical_reaction/food/soup/atrakor_dumplings
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/soysauce = 10)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/rawcutlet = 2,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/lizard_dumplings = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/atrakor_dumplings = 30, /datum/reagent/water = 10)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.2

/datum/chemical_reaction/food/soup/meatball_noodles
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/rawcutlet = 2,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/spaghetti/nizaya = 1,
		/obj/item/reagent_containers/food/snacks/meatball = 2,
		/obj/item/reagent_containers/food/snacks/grown/peanut = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/meatball_noodles = 30, /datum/reagent/water = 10)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/black_broth
	required_reagents = list(
		/datum/reagent/water = 40,
		/datum/reagent/consumable/vinegar = 8,
		/datum/reagent/blood = 8,
		/datum/reagent/consumable/ice = 4,
	)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/lizard_sausage = 1, /obj/item/food/grown/onion = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/black_broth = 30,
		/datum/reagent/blood = 8,
		/datum/reagent/consumable/liquidgibs = 7,
		/datum/reagent/consumable/vinegar = 5,
	)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/jellyfish_stew
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/food/canned/jellyfish = 1,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
		/obj/item/food/grown/redbeet = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/jellyfish = 30, /datum/reagent/water = 5)

/datum/chemical_reaction/food/soup/jellyfish_stew_two
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/food/fishmeat/gunner_jellyfish = 1,
		/obj/item/reagent_containers/food/snacks/grown/soybeans = 1,
		/obj/item/food/grown/redbeet = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/jellyfish = 50)

/datum/chemical_reaction/food/soup/rootbread_soup
	required_reagents = list(
		/datum/reagent/water = 50,
		/datum/reagent/consumable/eggyolk = 2,
		/datum/reagent/consumable/eggwhite = 4,
	)
	required_ingredients = list(
		/obj/item/food/breadslice/root = 2,
		/obj/item/food/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/rootbread = 30, /datum/reagent/consumable/nutriment/protein = 8)
	percentage_of_nutriment_converted = 0.2

/datum/chemical_reaction/food/soup/cottonball
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/stack/sheet/cloth = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/food/oven_baked_corn = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/cottonball = 30)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/cheese
	required_reagents = list(/datum/reagent/water = 30, /datum/reagent/consumable/milk = 10)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/doughslice = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/food/butterslice = 1,
		/obj/item/food/grown/potato/sweet = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/cheese = 30,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/milk = 2,
	)

/datum/chemical_reaction/food/soup/beans
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/food/canned/beans = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/food/oven_baked_corn = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/beans = 30,
		/datum/reagent/consumable/nutriment/protein = 10,
		/datum/reagent/water = 10,
	)
	ingredient_reagent_multiplier = 0.5
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/moth_oats
	required_reagents = list(/datum/reagent/water = 50)
	required_ingredients = list(
		/obj/item/food/grown/oat = 1,
		/obj/item/food/grown/potato/sweet = 1,
		/obj/item/food/grown/parsnip = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/moth_oats = 30)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/fire_soup
	required_reagents = list(
		/datum/reagent/water = 30,
		/datum/reagent/consumable/yoghurt = 15,
		/datum/reagent/consumable/vinegar = 5,
	)
	required_ingredients = list(/obj/item/food/grown/ghost_chili = 1, /obj/item/reagent_containers/food/snacks/tofu = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/fire_soup = 30,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/vinegar = 2,
	)
	ingredient_reagent_multiplier = 0.33
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/rice_porridge
	required_reagents = list(/datum/reagent/water = 20, /datum/reagent/water/salt = 10)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1)
	results = list(/datum/reagent/consumable/nutriment/soup/rice_porridge = 20, /datum/reagent/consumable/sodiumchloride = 5)
	percentage_of_nutriment_converted = 0.15

/datum/chemical_reaction/food/soup/cornmeal_porridge
	required_reagents = list(/datum/reagent/consumable/cornmeal = 20, /datum/reagent/water = 20)
	results = list(/datum/reagent/consumable/nutriment/soup/cornmeal_porridge = 20)

/datum/chemical_reaction/food/soup/cheese_porridge
	required_reagents = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/nutriment/soup/cornmeal_porridge = 20,
		/datum/reagent/water = 20,
	)
	required_ingredients = list(
		/obj/item/food/cheese/firm_cheese_slice = 1,
		/obj/item/food/cheese/curd_cheese = 1,
		/obj/item/food/butterslice = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/cheese_porridge = 30,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 4,
	)

/datum/chemical_reaction/food/soup/toechtauese_rice_porridge
	required_reagents = list(
		/datum/reagent/consumable/nutriment/soup/rice_porridge = 20,
		/datum/reagent/consumable/toechtauese_syrup = 10,
		/datum/reagent/water = 10,
	)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/chili = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/toechtauese_rice_porridge = 30,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/toechtauese_syrup = 6,
	)

/datum/chemical_reaction/food/soup/red_porridge
	required_temp = T0C + 100
	required_reagents = list(
		/datum/reagent/consumable/vanilla = 10,
		/datum/reagent/consumable/yoghurt = 20,
		/datum/reagent/consumable/sugar = 10,
	)
	required_ingredients = list(/obj/item/food/grown/redbeet = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/red_porridge = 24,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/sugar = 8,
	)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/boilednoodles
	required_reagents = list(/datum/reagent/consumable/sodiumchloride = 2)
	required_ingredients = list(/obj/item/food/spaghetti/rawnoodles = 1)
	required_catalysts = list(/datum/reagent/water/salt = 10)
	resulting_food_path = /obj/item/food/spaghetti/boilednoodles
	ingredient_reagent_multiplier = 0

/datum/chemical_reaction/food/soup/dashi
	required_reagents = list(/datum/reagent/consumable/dashi_concentrate = 5, /datum/reagent/water = 40)
	results = list(/datum/reagent/consumable/nutriment/soup/dashi = 40)

/datum/chemical_reaction/food/soup/teriyaki
	required_reagents = list(
		/datum/reagent/consumable/soysauce = 10,
		/datum/reagent/consumable/ethanol/sake = 10,
		/datum/reagent/consumable/honey = 5,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/teriyaki = 20)

/datum/chemical_reaction/food/soup/curry_sauce
	required_reagents = list(
		/datum/reagent/water = 30,
		/datum/reagent/consumable/curry_powder = 10,
		/datum/reagent/consumable/soysauce = 5,
		/datum/reagent/consumable/corn_starch = 5,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/curry_sauce = 40)

/datum/chemical_reaction/food/soup/shoyu_ramen
	required_reagents = list(/datum/reagent/consumable/nutriment/soup/dashi = 20, /datum/reagent/consumable/nutriment/soup/teriyaki = 15)
	required_ingredients = list(
		/obj/item/food/spaghetti/boilednoodles = 1,
		/obj/item/food/kamaboko_slice = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/shoyu_ramen = 30,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 8,
	)
	percentage_of_nutriment_converted = 0.2

/datum/chemical_reaction/food/soup/gyuramen
	required_reagents = list(/datum/reagent/consumable/nutriment/soup/dashi = 20, /datum/reagent/consumable/soysauce = 5)
	required_ingredients = list(
		/obj/item/food/spaghetti/boilednoodles = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/food/onion_slice = 2,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/gyuramen = 30,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/protein = 10,
	)
	percentage_of_nutriment_converted = 0.15

/datum/chemical_reaction/food/soup/new_osaka_sunrise
	required_reagents = list(/datum/reagent/consumable/nutriment/soup/miso = 15)
	required_ingredients = list(
		/obj/item/food/grown/herbs = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/food/onion_slice = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/new_osaka_sunrise = 30,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 2,
	)
	percentage_of_nutriment_converted = 0.15

/datum/chemical_reaction/food/soup/satsuma_black
	required_reagents = list(/datum/reagent/consumable/nutriment/soup/dashi = 20)
	required_ingredients = list(
		/obj/item/food/spaghetti/boilednoodles = 1,
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/obj/item/food/canned/squid_ink = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/satsuma_black = 30,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	percentage_of_nutriment_converted = 0.15

/datum/chemical_reaction/food/soup/dragon_ramen
	required_reagents = list(
		/datum/reagent/consumable/nutriment/soup/dashi = 20,
		/datum/reagent/consumable/nutriment/soup/teriyaki = 10,
		/datum/reagent/consumable/red_bay = 5,
	)
	required_ingredients = list(
		/obj/item/food/spaghetti/boilednoodles = 1,
		/obj/item/food/grown/ghost_chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/food/kamaboko_slice = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/dragon_ramen = 30,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/nutriment/protein = 6,
	)
	ingredient_reagent_multiplier = 0.3

/datum/chemical_reaction/food/soup/hong_kong_borscht
	required_reagents = list(/datum/reagent/water = 50, /datum/reagent/consumable/soysauce = 5)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/hong_kong_borscht = 30,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/nutriment/protein = 2,
	)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/hong_kong_macaroni
	required_reagents = list(/datum/reagent/water = 30, /datum/reagent/consumable/cream = 10)
	required_ingredients = list(
		/obj/item/reagent_containers/food/snacks/pizzapasta/boiledspaghetti = 1,
		/obj/item/food/meat/cutlet/chicken = 1,
		/obj/item/food/meat/bacon = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/hong_kong_macaroni = 30, /datum/reagent/consumable/nutriment/protein = 6)
	percentage_of_nutriment_converted = 0.2

/datum/chemical_reaction/food/soup/foxs_prize_soup
	required_reagents = list(/datum/reagent/consumable/nutriment/soup/dashi = 30, /datum/reagent/consumable/eggwhite = 10)
	required_ingredients = list(/obj/item/food/meat/cutlet/chicken = 1, /obj/item/reagent_containers/food/snacks/tofu = 1)
	results = list(/datum/reagent/consumable/nutriment/soup/foxs_prize_soup = 30, /datum/reagent/consumable/nutriment/protein = 6)

/datum/chemical_reaction/food/soup/secret_noodle_soup
	required_reagents = list(/datum/reagent/consumable/nutriment/soup/dashi = 30)
	required_ingredients = list(
		/obj/item/food/meat/cutlet/chicken = 1,
		/obj/item/food/spaghetti/boilednoodles = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/secret_noodle_soup = 30, /datum/reagent/consumable/nutriment/protein = 6)

/datum/chemical_reaction/food/soup/budae_jjigae
	required_reagents = list(/datum/reagent/water = 30)
	required_ingredients = list(
		/obj/item/food/canned/beans = 1,
		/obj/item/food/spaghetti/rawnoodles = 1,
		/obj/item/food/sausage/american = 1,
		/obj/item/food/chapslice = 2,
		/obj/item/food/kimchi = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	results = list(/datum/reagent/consumable/nutriment/soup/budae_jjigae = 30, /datum/reagent/consumable/nutriment/protein = 6)
	percentage_of_nutriment_converted = 0.1

/datum/chemical_reaction/food/soup/volt_fish
	required_reagents = list(/datum/reagent/consumable/volt_energy = 15)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/carpmeat = 1)
	resulting_food_path = /obj/item/food/volt_fish
	ingredient_reagent_multiplier = 0
	mix_message = "The air fills with a hellish mix of fish and artificial flavouring."

/datum/chemical_reaction/food/soup/clownstears
	required_reagents = list(/datum/reagent/lube = 30)
	required_ingredients = list(/obj/item/reagent_containers/food/snacks/grown/banana = 1, /obj/item/stack/sheet/mineral/gold = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/clown_tears = 30,
		/datum/reagent/consumable/banana = 8,
		/datum/reagent/consumable/nutriment/vitamin = 12,
		/datum/reagent/lube = 5,
	)
	percentage_of_nutriment_converted = 0

/datum/chemical_reaction/food/soup/seed
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/consumable/vinegar = 10)
	required_ingredients = list(
		/obj/item/seeds/sunflowerseed = 1,
		/obj/item/seeds/lily = 1,
		/obj/item/seeds/ambrosiavulgarisseed = 1,
	)
	results = list(
		/datum/reagent/consumable/nutriment/soup/seed = 30,
		/datum/reagent/consumable/nutriment/vitamin = 13,
		/datum/reagent/consumable/nutriment = 12,
		/datum/reagent/consumable/vinegar = 8,
		/datum/reagent/water = 7,
	)

/datum/chemical_reaction/food/soup/slimesoup
	required_reagents = list(/datum/reagent/water = 40)
	required_ingredients = list(/obj/item/food/meat/slab/human/mutant/slime = 1)
	results = list(
		/datum/reagent/consumable/nutriment/soup/slime = 30,
		/datum/reagent/toxin/slimejelly = 20,
		/datum/reagent/consumable/nutriment = 7,
		/datum/reagent/consumable/nutriment/vitamin = 7,
		/datum/reagent/water = 6,
	)

/datum/chemical_reaction/food/soup/slimesoup/alt
	required_reagents = list(/datum/reagent/water = 40, /datum/reagent/toxin/slimejelly = 20)
	required_ingredients = null
