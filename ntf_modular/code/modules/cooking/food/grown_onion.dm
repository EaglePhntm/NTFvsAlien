// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: onion.dm

/obj/item/food/grown/onion
	plantname = "onion"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "onion"
	desc = "Nothing to cry over."
	icon_state = "onion"
	tastes = list("onions" = 1)
	foodtypes = VEGETABLES

/obj/item/food/grown/onion/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/onion_slice, 2, 15, action_verb = "Cut")

/obj/item/food/grown/onion/red
	plantname = "onion_red"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "red onion"
	desc = "Purple despite the name."
	icon_state = "onion_red"

/obj/item/food/grown/onion/red/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/onion_slice/red, 2, 15, action_verb = "Cut")

/obj/item/food/onion_slice
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "onion slice"
	desc = "Ring, not for wearing."
	icon_state = "onionslice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/nutriment/vitamin = 2)
	w_class = WEIGHT_CLASS_TINY
	foodtypes = VEGETABLES

/obj/item/food/onion_slice/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/onionrings, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE)

/obj/item/food/onion_slice/make_microwaveable()
	microwave_result = /obj/item/food/onionrings

/obj/item/food/onion_slice/red
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "red onion slice"
	desc = "It shines like an exceptionally low quality amethyst."
	icon_state = "onionslice_red"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 5,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/tearjuice = 2.5,
	)
