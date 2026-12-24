// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_frozen.dm

/datum/crafting_recipe/food/icecreamsandwich
	name = "Icecream sandwich"
	reqs = list(
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/ice = 5,
		/obj/item/food/icecream = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/icecreamsandwich
	category = CAT_ICE

/datum/crafting_recipe/food/strawberryicecreamsandwich
	name = "Strawberry ice cream sandwich"
	reqs = list(
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/ice = 5,
		/obj/item/reagent_containers/food/snacks/grown/berries = 2,
		/obj/item/food/icecream = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/strawberryicecreamsandwich
	category = CAT_ICE

/datum/crafting_recipe/food/spacefreezy
	name ="Space freezy"
	reqs = list(
		/datum/reagent/consumable/bluecherryjelly = 5,
		/datum/reagent/consumable/spacemountainwind = 15,
		/obj/item/food/icecream = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/spacefreezy
	added_foodtypes = FRUIT
	category = CAT_ICE

/datum/crafting_recipe/food/sundae
	name ="Sundae"
	reqs = list(
		/datum/reagent/consumable/cream = 5,
		/obj/item/reagent_containers/food/snacks/grown/cherries = 1,
		/obj/item/reagent_containers/food/snacks/grown/banana = 1,
		/obj/item/food/icecream = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/sundae
	category = CAT_ICE

/datum/crafting_recipe/food/honkdae
	name ="Honkdae"
	reqs = list(
		/datum/reagent/consumable/cream = 5,
		/obj/item/clothing/mask/gas/clown_hat = 1,
		/obj/item/reagent_containers/food/snacks/grown/cherries = 1,
		/obj/item/reagent_containers/food/snacks/grown/banana = 2,
		/obj/item/food/icecream = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/honkdae
	category = CAT_ICE

/datum/crafting_recipe/food/cornuto
	name = "Cornuto"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/chocolatebar = 1,
		/datum/reagent/consumable/cream = 4,
		/datum/reagent/consumable/ice = 2,
		/datum/reagent/consumable/sugar = 4,
		/obj/item/food/icecream = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/cornuto
	removed_foodtypes = JUNKFOOD
	category = CAT_ICE

/datum/crafting_recipe/food/snowcone
	name = "Flavorless snowcone"
	reqs = list(/obj/item/reagent_containers/cup/glass/sillycup = 1, /datum/reagent/consumable/ice = 15)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones
	category = CAT_ICE

/datum/crafting_recipe/food/snowcone/pineapple
	name = "Pineapple snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/pineapplejuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/pineapple

/datum/crafting_recipe/food/snowcone/lime
	name = "Lime snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/limejuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/lime

/datum/crafting_recipe/food/snowcone/lemon
	name = "Lemon snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/lemonjuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/lemon

/datum/crafting_recipe/food/snowcone/apple
	name = "Apple snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/applejuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/apple

/datum/crafting_recipe/food/snowcone/grape
	name = "Grape snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/grapejuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/grape

/datum/crafting_recipe/food/snowcone/orange
	name = "Orange snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/orangejuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/orange

/datum/crafting_recipe/food/snowcone/blue
	name = "Bluecherry snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/bluecherryjelly= 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/blue

/datum/crafting_recipe/food/snowcone/red
	name = "Cherry snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/cherryjelly= 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/red

/datum/crafting_recipe/food/snowcone/berry
	name = "Berry snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/berryjuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/berry

/datum/crafting_recipe/food/snowcone/fruitsalad
	name = "Fruit Salad snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/water = 5,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/orangejuice = 5,
		/datum/reagent/consumable/limejuice = 5,
		/datum/reagent/consumable/lemonjuice = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/fruitsalad

/datum/crafting_recipe/food/snowcone/mime
	name = "Mime snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/nothing = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/mime

/datum/crafting_recipe/food/snowcone/clown
	name = "Clown snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/laughter = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/clown

/datum/crafting_recipe/food/snowcone/soda
	name = "Space Cola snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/space_cola = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/soda

/datum/crafting_recipe/food/snowcone/spacemountainwind
	name = "Space Mountain Wind snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/spacemountainwind = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/spacemountainwind

/datum/crafting_recipe/food/snowcone/pwrgame
	name = "Pwrgame snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/pwr_game = 15,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/pwrgame

/datum/crafting_recipe/food/snowcone/honey
	name = "Honey snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/consumable/honey = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/honey

/datum/crafting_recipe/food/orange_popsicle
	name = "Orange popsicle"
	reqs = list(
		/obj/item/popsicle_stick = 1,
		/datum/reagent/consumable/orangejuice = 4,
		/datum/reagent/consumable/ice = 2,
		/datum/reagent/consumable/cream = 2,
		/datum/reagent/consumable/vanilla = 2,
		/datum/reagent/consumable/sugar = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/popsicle/creamsicle_orange
	category = CAT_ICE

/datum/crafting_recipe/food/berry_popsicle
	name = "Berry popsicle"
	reqs = list(
		/obj/item/popsicle_stick = 1,
		/datum/reagent/consumable/berryjuice = 4,
		/datum/reagent/consumable/ice = 2,
		/datum/reagent/consumable/cream = 2,
		/datum/reagent/consumable/vanilla = 2,
		/datum/reagent/consumable/sugar = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/popsicle/creamsicle_berry
	category = CAT_ICE

/datum/crafting_recipe/food/jumbo
	name = "Jumbo icecream"
	reqs = list(
		/obj/item/popsicle_stick = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 1,
		/datum/reagent/consumable/ice = 2,
		/datum/reagent/consumable/cream = 2,
		/datum/reagent/consumable/vanilla = 3,
		/datum/reagent/consumable/sugar = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/popsicle/jumbo
	added_foodtypes = DAIRY
	removed_foodtypes = JUNKFOOD
	category = CAT_ICE

/datum/crafting_recipe/food/licorice_creamsicle
	name = "Licorice popsicle"
	reqs = list(
		/obj/item/popsicle_stick = 1,
		/datum/reagent/consumable/blumpkinjuice = 4,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/ice = 2,
		/datum/reagent/consumable/cream = 2,
		/datum/reagent/consumable/vanilla = 2,
		/datum/reagent/consumable/sugar = 2,
	)
	result = /obj/item/food/popsicle/licorice_creamsicle
	category = CAT_ICE

/datum/crafting_recipe/food/meatsicle
	name = "Meatsicle"
	reqs = list(
		/obj/item/popsicle_stick = 1,
		/obj/item/reagent_containers/food/snacks/meat = 1,
		/datum/reagent/consumable/ice = 2,
		/datum/reagent/consumable/sugar = 2,
	)
	result = /obj/item/food/popsicle/meatsicle
	added_foodtypes = SUGAR
	category = CAT_ICE

/datum/crafting_recipe/food/snowcone/rainbow
	name = "Rainbow snowcone"
	reqs = list(
		/obj/item/reagent_containers/cup/glass/sillycup = 1,
		/datum/reagent/consumable/ice = 15,
		/datum/reagent/colorful_reagent = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/frozen/snowcones/rainbow
