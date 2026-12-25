// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: frozen.dm

/obj/item/food/snowcones
	parent_type = /obj/item/reagent_containers/food/snacks/frozen/snowcones
	slice_path = null
	slices_num = 0
	name = "flavorless snowcone"
	desc = "It's just shaved ice. Still fun to chew on."
	icon = 'ntf_modular/icons/obj/food/frozen_treats.dmi'
	icon_state = "flavorless_sc"
	w_class = WEIGHT_CLASS_SMALL
	trash = /obj/item/reagent_containers/cup/glass/sillycup
	list_reagents = list(/datum/reagent/water = 11)
	tastes = list("ice" = 1, "water" = 1)
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/popsicle
	parent_type = /obj/item/reagent_containers/food/snacks/frozen/popsicle
	slice_path = null
	slices_num = 0
	name = "bug popsicle"
	desc = "Mmmm, this should not exist."
	icon = 'ntf_modular/icons/obj/food/frozen_treats.dmi'
	icon_state = "popsicle_stick_s"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/cream = 2,
		/datum/reagent/consumable/vanilla = 2,
		/datum/reagent/consumable/sugar = 4,
	)
	tastes = list("beetle juice")
	trash = /obj/item/popsicle_stick
	w_class = WEIGHT_CLASS_SMALL
	foodtypes = DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/popsicle/licorice_creamsicle
	name = "Void Bar™"
	desc = "A salty licorice ice cream. A salty frozen treat."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/sodiumchloride = 1,
		/datum/reagent/consumable/cream = 2,
		/datum/reagent/consumable/vanilla = 1,
		/datum/reagent/consumable/sugar = 4,
	)
	tastes = list("salty liquorice")
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/popsicle/meatsicle
	name = "Meatsicle"
	desc = "A horrific abomination of raw meat, glazed with sugar on a stick, then frozen."
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/fat = 2,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/sugar = 4,
	)
	foodtypes = RAW | MEAT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4
