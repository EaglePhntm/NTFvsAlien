// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: sandwichtoast.dm

/obj/item/food/sandwich
	parent_type = /obj/item/reagent_containers/food/snacks/sandwiches/sandwich
	slice_path = null
	slices_num = 0
	name = "sandwich"
	desc = "A grand creation of meat, cheese, bread, and several leaves of lettuce! Arthur Dent would be proud."
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	icon_state = "sandwich"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list(
		"meat" = 2,
		"cheese" = 1,
		"bread" = 2,
		"lettuce" = 1,
	)
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/sandwich/jelly
	parent_type = /obj/item/reagent_containers/food/snacks/sandwiches/jellysandwich
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "jelly sandwich"
	desc = "You wish you had some peanut butter to go with this..."
	icon_state = "jellysandwich"
	bitesize = 3
	tastes = list("bread" = 1, "jelly" = 1)
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/sandwich/jelly/slime
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 4)
	foodtypes = GRAIN | TOXIC

/obj/item/food/sandwich/jelly/cherry
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/cherryjelly = 8,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	foodtypes = GRAIN | FRUIT | SUGAR

/obj/item/food/griddle_toast
	name = "griddle toast"
	desc = "Thick cut bread, griddled to perfection."
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	icon_state = "griddle_toast"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("toast" = 1)
	foodtypes = GRAIN
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/jelliedtoast
	parent_type = /obj/item/reagent_containers/food/snacks/sandwiches/jelliedtoast
	slice_path = null
	slices_num = 0
	name = "jellied toast"
	desc = "A slice of toast covered with delicious jam."
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	icon_state = "jellytoast"
	bitesize = 3
	tastes = list("toast" = 1, "jelly" = 1)
	foodtypes = GRAIN | BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/jelliedtoast/cherry
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/cherryjelly = 8,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	foodtypes = GRAIN | FRUIT | SUGAR | BREAKFAST

/obj/item/food/jelliedtoast/slime
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/nutriment/vitamin = 4)
	foodtypes = GRAIN | TOXIC | BREAKFAST

/obj/item/food/hotdog
	parent_type = /obj/item/reagent_containers/food/snacks/hotdog
	slice_path = null
	slices_num = 0
	name = "hotdog"
	desc = "Fresh footlong ready to go down on."
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "hotdog"
	bitesize = 3
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 1,
		/datum/reagent/consumable/ketchup = 3,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list("bun" = 3, "meat" = 2)
	foodtypes = GRAIN | MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/hotdog/debug

/obj/item/food/danish_hotdog
	name = "danish hotdog"
	desc = "Appetizing bun, with a sausage in the middle, covered with sauce, fried onion and pickles rings"
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "danish_hotdog"
	bitesize = 4
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 5,
		/datum/reagent/consumable/nutriment/protein = 1,
		/datum/reagent/consumable/ketchup = 3,
		/datum/reagent/consumable/nutriment/vitamin = 7,
	)
	tastes = list(
		"bun" = 3,
		"meat" = 2,
		"fried onion" = 1,
		"pickles" = 1,
	)
	foodtypes = GRAIN | MEAT | VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/sandwich/peanut_butter_jelly
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "peanut butter and jelly sandwich"
	desc = "A classic PB&J sandwich, just like your mom used to make."
	icon_state = "peanut_butter_jelly_sandwich"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"peanut butter" = 1,
		"jelly" = 1,
		"bread" = 2,
	)
	foodtypes = GRAIN | FRUIT | NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/sandwich/peanut_butter_banana
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "peanut butter and banana sandwich"
	desc = "A peanut butter sandwich with banana slices mixed in, a good high protein treat."
	icon_state = "peanut_butter_banana_sandwich"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/banana = 5,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"peanut butter" = 1,
		"banana" = 1,
		"bread" = 2,
	)
	foodtypes = GRAIN | FRUIT | NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/sandwich/philly_cheesesteak
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "Philly cheesesteak"
	desc = "A popular sandwich made of sliced meat, onions, melted cheese in a long hoagie roll. Mouthwatering doesn't even begin to describe it."
	icon_state = "philly_cheesesteak"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 8,
	)
	tastes = list(
		"bread" = 1,
		"juicy meat" = 1,
		"melted cheese" = 1,
		"onions" = 1,
	)
	foodtypes = GRAIN | MEAT | DAIRY | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/sandwich/toast_sandwich
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "toast sandwich"
	desc = "A piece of buttered toast between two slices of bread. Why would you make this?"
	icon_state = "toast_sandwich"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list(
		"bread" = 2,
		"Britain" = 1,
		"butter" = 1,
		"toast" = 1,
	)
	foodtypes = GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/sandwich/death
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "death sandwich"
	desc = "Eat it right, or you die!"
	icon_state = "death_sandwich"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/protein = 14,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list(
		"bread" = 1,
		"meat" = 1,
		"tomato sauce" = 1,
		"death" = 1,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN
