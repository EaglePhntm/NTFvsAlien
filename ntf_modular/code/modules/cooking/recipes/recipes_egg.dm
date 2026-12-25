// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_egg.dm

/datum/crafting_recipe/food/sausageegg
	name = "Egg with sausage"
	reqs = list(/obj/item/reagent_containers/food/snacks/sausage = 1, /obj/item/reagent_containers/food/snacks/friedegg = 1)
	result = /obj/item/food/eggsausage
	category = CAT_EGG

/datum/crafting_recipe/food/omelette
	name = "Omelette du fromage"
	reqs = list(/obj/item/reagent_containers/food/snacks/egg = 2, /obj/item/reagent_containers/food/snacks/cheesewedge = 2)
	result = /obj/item/reagent_containers/food/snacks/omelette
	added_foodtypes = BREAKFAST
	removed_foodtypes = RAW
	category = CAT_EGG

/datum/crafting_recipe/food/chocolateegg
	name = "Chocolate egg"
	reqs = list(/obj/item/reagent_containers/food/snacks/boiledegg = 1, /obj/item/reagent_containers/food/snacks/chocolatebar = 1)
	result = /obj/item/reagent_containers/food/snacks/chocolateegg
	removed_foodtypes = MEAT|BREAKFAST
	category = CAT_EGG

/datum/crafting_recipe/food/eggsbenedict
	name = "Eggs benedict"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/friedegg = 1,
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
		/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1,
	)
	result = /obj/item/food/benedict
	category = CAT_EGG

/datum/crafting_recipe/food/eggbowl
	name = "Egg bowl"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
	)
	result = /obj/item/food/salad/eggbowl
	removed_foodtypes = BREAKFAST
	category = CAT_EGG

/datum/crafting_recipe/food/wrap
	name = "Egg Wrap"
	reqs = list(
		/datum/reagent/consumable/soysauce = 10,
		/obj/item/reagent_containers/food/snacks/friedegg = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
	)
	result = /obj/item/food/eggwrap
	removed_foodtypes = BREAKFAST
	category = CAT_EGG

/datum/crafting_recipe/food/chawanmushi
	name = "Chawanmushi"
	reqs = list(
		/datum/reagent/water = 5,
		/datum/reagent/consumable/soysauce = 5,
		/obj/item/reagent_containers/food/snacks/boiledegg = 2,
		/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/chawanmushi
	removed_foodtypes = BREAKFAST
	category = CAT_EGG
