// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_cake.dm

/datum/crafting_recipe/food/carrotcake
	name = "Carrot cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/carrot = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/carrotcake
	category = CAT_CAKE

/datum/crafting_recipe/food/cheesecake
	name = "Cheese cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/cheesewedge = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/cheesecake
	category = CAT_CAKE

/datum/crafting_recipe/food/applecake
	name = "Apple cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/apple = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/applecake
	category = CAT_CAKE

/datum/crafting_recipe/food/orangecake
	name = "Orange cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/orange = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/orangecake
	category = CAT_CAKE

/datum/crafting_recipe/food/limecake
	name = "Lime cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/lime = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/limecake
	category = CAT_CAKE

/datum/crafting_recipe/food/lemoncake
	name = "Lemon cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/lemon = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/lemoncake
	category = CAT_CAKE

/datum/crafting_recipe/food/chocolatecake
	name = "Chocolate cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/chocolatebar = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/chocolatecake
	category = CAT_CAKE

/datum/crafting_recipe/food/birthdaycake
	name = "Birthday cake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/tool/candle = 1,
		/datum/reagent/consumable/sugar = 5,
		/datum/reagent/consumable/caramel = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake
	added_foodtypes = JUNKFOOD
	category = CAT_CAKE

/datum/crafting_recipe/food/braincake
	name = "Brain cake"
	reqs = list(/obj/item/organ/brain = 1, /obj/item/food/cake/plain = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/braincake
	added_foodtypes = MEAT | GORE
	category = CAT_CAKE

/datum/crafting_recipe/food/pumpkinspicecake
	name = "Pumpkin spice cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/pumpkin = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/pumpkinspicecake
	category = CAT_CAKE

/datum/crafting_recipe/food/holycake
	name = "Angel food cake"
	reqs = list(/datum/reagent/water = 15, /obj/item/food/cake/plain = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/holy_cake
	category = CAT_CAKE

/datum/crafting_recipe/food/poundcake
	name = "Pound cake"
	reqs = list(/obj/item/food/cake/plain = 4)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/poundcake
	added_foodtypes = JUNKFOOD
	category = CAT_CAKE

/datum/crafting_recipe/food/hardwarecake
	name = "Hardware cake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/circuitboard = 2,
		/datum/reagent/toxin/acid = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/hardware_cake
	added_foodtypes = GROSS
	category = CAT_CAKE

/datum/crafting_recipe/food/berry_chocolate_cake
	name = "strawberry chocolate cake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 2,
		/obj/item/reagent_containers/food/snacks/grown/berries = 5,
	)
	result = /obj/item/food/cake/berry_chocolate_cake
	removed_foodtypes = JUNKFOOD
	category = CAT_CAKE

/datum/crafting_recipe/food/pavlovacream
	name = "Pavlova with cream"
	reqs = list(
		/datum/reagent/consumable/eggwhite = 12,
		/datum/reagent/consumable/sugar = 15,
		/datum/reagent/consumable/whipped_cream = 10,
		/obj/item/reagent_containers/food/snacks/grown/berries = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/pavlova
	added_foodtypes = SUGAR|DAIRY
	category = CAT_CAKE

/datum/crafting_recipe/food/pavlovakorta
	name = "Pavlova with korta cream"
	reqs = list(
		/datum/reagent/consumable/eggwhite = 12,
		/datum/reagent/consumable/sugar = 15,
		/datum/reagent/consumable/korta_milk = 10,
		/obj/item/reagent_containers/food/snacks/grown/berries = 5,
	)
	result = /obj/item/food/cake/pavlova/nuts
	added_foodtypes = SUGAR|NUTS
	category = CAT_CAKE

/datum/crafting_recipe/food/berry_vanilla_cake
	name = "blackberry and strawberry vanilla cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/reagent_containers/food/snacks/grown/berries = 5)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/bsvc
	category = CAT_CAKE

/datum/crafting_recipe/food/clowncake
	name = "clown cake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/reagent_containers/food/snacks/frozen/sundae = 2,
		/obj/item/reagent_containers/food/snacks/grown/banana = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/clown_cake
	category = CAT_CAKE

/datum/crafting_recipe/food/vanillacake
	name = "vanilla cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/food/grown/vanillapod = 2)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/vanilla_cake
	category = CAT_CAKE

/datum/crafting_recipe/food/trumpetcake
	name = "Spaceman's Cake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/food/grown/trumpet = 2,
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/berryjuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/trumpet
	added_foodtypes = FRUIT
	category = CAT_CAKE

/datum/crafting_recipe/food/fruitcake
	name = "english fruitcake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/reagent_containers/food/snacks/no_raisin = 1,
		/obj/item/reagent_containers/food/snacks/grown/cherries = 1,
		/datum/reagent/consumable/ethanol/rum = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/fruitcake
	removed_foodtypes = JUNKFOOD
	category = CAT_CAKE

/datum/crafting_recipe/food/plumcake
	name = "Plum cake"
	reqs = list(/obj/item/food/cake/plain = 1, /obj/item/food/grown/plum = 2)
	result = /obj/item/food/cake/plum
	category = CAT_CAKE

/datum/crafting_recipe/food/weddingcake
	name = "Wedding cake"
	reqs = list(/obj/item/food/cake/plain = 4, /datum/reagent/consumable/sugar = 120)
	result = /obj/item/food/cake/wedding
	category = CAT_CAKE

/datum/crafting_recipe/food/pineapple_cream_cake
	name = "Pineapple cream cake"
	reqs = list(
		/obj/item/food/cake/plain = 1,
		/obj/item/food/grown/pineapple = 1,
		/datum/reagent/consumable/cream = 20,
	)
	result = /obj/item/food/cake/pineapple_cream_cake
	category = CAT_CAKE

/datum/crafting_recipe/food/energycake
	name = "Energy cake"
	reqs = list(/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake = 1, /obj/item/weapon/energy/sword = 1)
	blacklist = list(/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake/energy)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake/energy
	category = CAT_CAKE

/datum/crafting_recipe/food/slimecake
	name = "Slime cake"
	reqs = list(/datum/reagent/toxin/slimejelly = 1, /obj/item/food/cake/plain = 1)
	result = /obj/item/reagent_containers/food/snacks/pastries/sliceableslimecake
	category = CAT_CAKE

/datum/crafting_recipe/food/cak
	name = "Living cat/cake hybrid"
	reqs = list(
		/obj/item/organ/brain = 1,
		/obj/item/organ/heart = 1,
		/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake = 1,
		/obj/item/reagent_containers/food/snacks/meat = 3,
		/datum/reagent/blood = 30,
		/datum/reagent/consumable/sprinkles = 5,
		/datum/reagent/consumable/liquidelectricity/enriched = 1,
	)
	parts = list(/obj/item/organ/brain, /obj/item/organ/heart)
	result = /mob/living/simple_animal/pet_food/cak
	category = CAT_CAKE
