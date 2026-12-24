// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_pizza.dm

/datum/crafting_recipe/food/pizza
	added_foodtypes = RAW
	category = CAT_PIZZA

/datum/crafting_recipe/food/pizza/margherita
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 4,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/food/pizza/margherita/raw

/datum/crafting_recipe/food/pizza/meatpizza
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/rawcutlet = 4,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/food/pizza/meat/raw

/datum/crafting_recipe/food/pizza/mushroom
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 5,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/food/pizza/mushroom/raw

/datum/crafting_recipe/food/pizza/vegetable
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/grown/eggplant = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/food/pizza/vegetable/raw

/datum/crafting_recipe/food/pizza/donkpocket
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/donkpocket = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	added_foodtypes = parent_type::added_foodtypes|JUNKFOOD
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/donkpocket/raw

/datum/crafting_recipe/food/pizza/dank
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiavulgaris = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/dank/raw

/datum/crafting_recipe/food/pizza/sassysage
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/rawmeatball = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/sassysage/raw

/datum/crafting_recipe/food/pizza/pineapple
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/rawcutlet = 2,
		/obj/item/food/pineappleslice = 3,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple/raw

/datum/crafting_recipe/food/pizza/energy
	reqs = list(/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1, /obj/item/cell = 2)
	result = /obj/item/food/pizza/energy/raw
	added_foodtypes = parent_type::added_foodtypes|TOXIC

/datum/crafting_recipe/food/pizza/raw_meat_calzone
	name = "Meat calzone"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/rawcutlet = 3,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/food/raw_meat_calzone

/datum/crafting_recipe/food/pizza/raw_vegetarian_calzone
	name = "Vegetarian calzone"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/food/grown/onion = 1,
	)
	result = /obj/item/food/raw_vegetarian_calzone

/datum/crafting_recipe/food/pizza/arnold
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/obj/item/reagent_containers/food/snacks/rawcutlet = 3,
		/obj/item/ammo_magazine/handful = 8,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/food/pizza/arnold/raw

/datum/crafting_recipe/food/pizza/ants
	reqs = list(/obj/item/reagent_containers/food/snacks/pizzapasta/margheritaslice = 1, /datum/reagent/ants = 4)
	result = /obj/item/reagent_containers/food/snacks/pizzapasta/ants
	added_foodtypes = BUGS
