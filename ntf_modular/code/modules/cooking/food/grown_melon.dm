// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: melon.dm

/obj/item/food/grown/holymelon
	plantname = "holymelon"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "holymelon"
	desc = "The water within this melon has been blessed by some deity that's particularly fond of watermelon."
	icon_state = "holymelon"
	w_class = WEIGHT_CLASS_NORMAL
	foodtypes = FRUIT

/obj/item/food/grown/holymelon/juice_typepath()
	return /datum/reagent/water

/obj/item/food/grown/holymelon/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/holymelonslice, 5, 20, action_verb = "Slice")

/obj/item/food/grown/barrelmelon
	plantname = "barrelmelon"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "barrelmelon"
	desc = "The nutriments within this melon have been compressed and fermented into rich alcohol."
	icon_state = "barrelmelon"

/obj/item/food/grown/barrelmelon/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/barrelmelonslice, 5, 20, action_verb = "Chop")
