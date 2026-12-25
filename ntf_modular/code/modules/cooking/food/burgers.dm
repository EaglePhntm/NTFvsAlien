// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: burgers.dm

/obj/item/food/burger
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	icon_state = "hburger"
	bitesize = 3
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("bun" = 2, "beef patty" = 4)
	foodtypes = GRAIN | MEAT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/burger/plain
	parent_type = /obj/item/reagent_containers/food/snacks/burger/plain
	slice_path = null
	slices_num = 0
	name = "plain burger"
	desc = "The cornerstone of every nutritious breakfast."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/burger/human
	name = "human burger"
	desc = "A bloody burger."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 5,
	)
	tastes = list("bun" = 2, "long pig" = 4)
	foodtypes = MEAT | GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/burger/corgi
	name = "corgi burger"
	desc = "You monster."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list("bun" = 4, "corgi meat" = 2)
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/burger/roburger
	parent_type = /obj/item/reagent_containers/food/snacks/burger/roburger
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "roburger"
	desc = "The lettuce is the only organic component. Beep."
	icon_state = "roburger"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list(
		"bun" = 4,
		"lettuce" = 2,
		"sludge" = 1,
	)
	foodtypes = GRAIN | TOXIC

/obj/item/food/burger/roburger/big
	desc = "This massive patty looks like poison. Beep."
	volume = 120
	list_reagents = list(/datum/reagent/consumable/nutriment = 11, /datum/reagent/consumable/nutriment/vitamin = 15)

/obj/item/food/burger/jelly
	parent_type = /obj/item/reagent_containers/food/snacks/burger/jelly
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "jelly burger"
	desc = "Culinary delight..?"
	icon_state = "jellyburger"
	tastes = list("bun" = 4, "jelly" = 2)
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/burger/jelly/slime
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 6)
	foodtypes = GRAIN | TOXIC

/obj/item/food/burger/jelly/cherry
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/cherryjelly = 6,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	foodtypes = GRAIN | FRUIT

/obj/item/food/burger/rat
	parent_type = /obj/item/reagent_containers/food/snacks/burger/rat
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "rat burger"
	desc = "Pretty much what you'd expect..."
	icon_state = "ratburger"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list("dead rat" = 4, "bun" = 2)
	foodtypes = GRAIN | MEAT | GORE | RAW
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/burger/empty
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "burger"
	desc = "A crazy, custom burger made by a mad cook."
	icon_state = "custburg"
	tastes = list("bun")
	foodtypes = GRAIN

/obj/item/food/burger/sloppy_moe
	icon = 'ntf_modular/icons/obj/food/burgerbread.dmi'
	name = "sloppy moe"
	desc = "Ground meat mixed with onions and barbecue sauce, sloppily plopped onto a burger bun. Delicious, but guaranteed to get your hands dirty."
	icon_state = "sloppy_moe"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list(
		"juicy meat" = 4,
		"BBQ sauce" = 3,
		"onions" = 2,
		"bun" = 2,
	)
	foodtypes = MEAT|VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3
