// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_salad.dm

/datum/crafting_recipe/food/herbsalad
	name = "Herb salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiavulgaris = 3,
		/obj/item/reagent_containers/food/snacks/grown/apple = 1,
	)
	result = /obj/item/food/salad/herbsalad
	category = CAT_SALAD

/datum/crafting_recipe/food/aesirsalad
	name = "Aesir salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiadeus = 3,
		/obj/item/reagent_containers/food/snacks/grown/goldapple = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/soup/aesirsalad
	category = CAT_SALAD

/datum/crafting_recipe/food/validsalad
	name = "Valid salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiavulgaris = 3,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/meatball = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/validsalad
	added_foodtypes = FRIED
	category = CAT_SALAD

/datum/crafting_recipe/food/fruitsalad
	name = "Fruit salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/apple = 1,
		/obj/item/reagent_containers/food/snacks/grown/grapes = 1,
		/obj/item/reagent_containers/food/snacks/grown/orange = 1,
		/obj/item/reagent_containers/food/snacks/watermelonslice = 2,
	)
	result = /obj/item/food/salad/fruit
	category = CAT_SALAD

/datum/crafting_recipe/food/junglesalad
	name = "Jungle salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/apple = 2,
		/obj/item/reagent_containers/food/snacks/grown/grapes = 2,
		/obj/item/reagent_containers/food/snacks/grown/banana = 2,
	)
	result = /obj/item/food/salad/jungle
	category = CAT_SALAD

/datum/crafting_recipe/food/citrusdelight
	name = "Citrus delight"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/lime = 1,
		/obj/item/reagent_containers/food/snacks/grown/lemon = 1,
		/obj/item/reagent_containers/food/snacks/grown/orange = 1,
	)
	result = /obj/item/food/salad/citrusdelight
	category = CAT_SALAD

/datum/crafting_recipe/food/edensalad
	name = "Salad of Eden"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiavulgaris = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiadeus = 1,
		/obj/item/food/grown/ambrosia/gaia = 1,
		/obj/item/food/grown/peace = 1,
	)
	result = /obj/item/food/salad/edensalad
	category = CAT_SALAD

/datum/crafting_recipe/food/kale_salad
	name = "Kale salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/food/onion_slice/red = 2,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/datum/reagent/consumable/nutriment/fat/oil/olive = 2,
	)
	result = /obj/item/food/salad/kale_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/greek_salad
	name = "Greek salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/food/grown/olive = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/food/onion_slice/red = 2,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/datum/reagent/consumable/nutriment/fat/oil/olive = 5,
		/obj/item/food/grown/cucumber = 1,
	)
	result = /obj/item/food/salad/greek_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/caesar_salad
	name = "Caesar salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2,
		/obj/item/food/onion_slice/red = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
		/datum/reagent/consumable/nutriment/fat/oil/olive = 5,
		/obj/item/reagent_containers/food/snacks/sandwiches/breadslice = 1,
	)
	result = /obj/item/food/salad/caesar_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/spring_salad
	name = "Spring salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/food/grown/peas = 1,
		/datum/reagent/consumable/nutriment/fat/oil/olive = 5,
	)
	result = /obj/item/food/salad/spring_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/potato_salad
	name = "Potato salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 2,
		/obj/item/reagent_containers/food/snacks/boiledegg = 2,
		/obj/item/food/grown/onion = 1,
		/datum/reagent/consumable/mayonnaise = 5,
	)
	result = /obj/item/food/salad/potato_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/spinach_fruit_salad
	name = "Spinach fruit salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/food/grown/herbs = 3,
		/obj/item/reagent_containers/food/snacks/grown/berries = 2,
		/obj/item/food/pineappleslice = 2,
		/datum/reagent/consumable/nutriment/fat/oil/olive = 2,
	)
	result = /obj/item/food/salad/spinach_fruit_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/antipasto_salad
	name = "Antipasto salad"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2,
		/obj/item/food/grown/olive = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
		/obj/item/food/cheese/mozzarella = 1,
	)
	result = /obj/item/food/salad/antipasto_salad
	category = CAT_SALAD

/datum/crafting_recipe/food/melonfruitbowl
	name ="Melon fruit bowl"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/grown/watermelon = 1,
		/obj/item/reagent_containers/food/snacks/grown/apple = 1,
		/obj/item/reagent_containers/food/snacks/grown/orange = 1,
		/obj/item/reagent_containers/food/snacks/grown/lemon = 1,
		/obj/item/reagent_containers/food/snacks/grown/banana = 1,
		/obj/item/reagent_containers/food/snacks/grown/ambrosiavulgaris = 1,
	)
	result = /obj/item/food/melonfruitbowl
	category = CAT_SALAD
