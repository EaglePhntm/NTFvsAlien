// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: olive.dm

/obj/item/food/grown/olive
	plantname = "olive"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "olive"
	desc = "A small cylindrical salty fruit closely related to mangoes. Can be ground into a paste and mixed with water to make quality oil."
	icon_state = "olive"
	foodtypes = FRUIT
	tastes = list("olive" = 1)

/obj/item/food/grown/olive/grind_results()
	return list(/datum/reagent/consumable/olivepaste = 0)
