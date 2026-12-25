// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: plum.dm

/obj/item/food/grown/plum
	plantname = "plum"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "plum"
	desc = "A poet's favorite fruit. Noice."
	icon_state = "plum"
	foodtypes = FRUIT
	tastes = list("plum" = 1)

/obj/item/food/grown/plum/juice_typepath()
	return /datum/reagent/consumable/plumjuice
