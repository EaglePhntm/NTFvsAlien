// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_seafood.dm

/datum/crafting_recipe/food/cubancarp
	name = "Cuban carp"
	reqs = list(
		/datum/reagent/consumable/flour = 5,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/cubancarp
	added_foodtypes = GRAIN|FRIED
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/fishandchips
	name = "Fish and chips"
	reqs = list(/obj/item/reagent_containers/food/snacks/fries = 1, /obj/item/reagent_containers/food/snacks/carpmeat = 1)
	result = /obj/item/reagent_containers/food/snacks/fishandchips
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/fishfingers
	name = "Fish fingers"
	reqs = list(
		/datum/reagent/consumable/flour = 5,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/fishfingers
	added_foodtypes = FRIED
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/fishfry
	name = "Fish fry"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/food/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
	)
	result = /obj/item/food/fishfry
	added_foodtypes = FRIED
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/sashimi
	name = "Spider Sashimi"
	reqs = list(
		/datum/reagent/consumable/soysauce = 5,
		/obj/item/food/spidereggs = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
	)
	result = /obj/item/food/sashimi
	removed_foodtypes = TOXIC
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/fishtaco
	name ="Fish taco"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tortilla = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
	)
	result = /obj/item/food/taco/fish
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/vegetariansushiroll
	name ="Vegetarian sushi roll"
	reqs = list(
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
	)
	result = /obj/item/food/vegetariansushiroll
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/spicyfiletroll
	name ="Spicy filet sushi roll"
	reqs = list(
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/food/grown/onion = 1,
	)
	result = /obj/item/food/spicyfiletsushiroll
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/nigiri_sushi
	name ="Nigiri sushi"
	reqs = list(
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/datum/reagent/consumable/soysauce = 2,
	)
	result = /obj/item/food/nigiri_sushi
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/meat_poke
	name ="Meat poke"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 3,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/datum/reagent/consumable/soysauce = 1,
		/obj/item/food/grown/cucumber = 1,
	)
	result = /obj/item/food/meat_poke
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/fish_poke
	name ="Fish poke"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/reagent_containers/food/snacks/tofu = 1,
		/datum/reagent/consumable/soysauce = 1,
		/obj/item/food/grown/cucumber = 1,
	)
	result = /obj/item/food/fish_poke
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/futomaki_sushi_roll
	name ="Futomaki sushi roll"
	reqs = list(
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/food/grown/cucumber = 1,
	)
	result = /obj/item/food/futomaki_sushi_roll
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD

/datum/crafting_recipe/food/philadelphia_sushi_roll
	name ="Philadelphia sushi roll"
	reqs = list(
		/obj/item/food/seaweedsheet = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/food/grown/cucumber = 1,
	)
	result = /obj/item/food/philadelphia_sushi_roll
	removed_foodtypes = BREAKFAST
	category = CAT_SEAFOOD
