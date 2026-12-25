// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: pineapple.dm

/obj/item/food/grown/pineapple
	plantname = "pineapple"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "pineapples"
	desc = "Blorble."
	icon_state = "pineapple"
	w_class = WEIGHT_CLASS_NORMAL
	foodtypes = FRUIT | PINEAPPLE
	tastes = list("pineapple" = 1)

/obj/item/food/grown/pineapple/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/pineappleslice, 3, 15, action_verb = "Cut")

/obj/item/food/grown/pineapple/juice_typepath()
	return /datum/reagent/consumable/pineapplejuice
