// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: aloe.dm

/obj/item/food/grown/aloe
	plantname = "aloe"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "aloe"
	desc = "Cut leaves from the aloe plant."
	icon_state = "aloe"
	foodtypes = VEGETABLES

/obj/item/food/grown/aloe/juice_typepath()
	return /datum/reagent/consumable/aloejuice
