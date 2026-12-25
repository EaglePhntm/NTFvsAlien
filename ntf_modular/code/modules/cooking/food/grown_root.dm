// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: root.dm

/obj/item/food/grown/parsnip
	plantname = "parsnip"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "parsnip"
	desc = "Closely related to carrots."
	icon_state = "parsnip"
	foodtypes = VEGETABLES

/obj/item/food/grown/parsnip/juice_typepath()
	return /datum/reagent/consumable/parsnipjuice

/obj/item/food/grown/cahnroot
	plantname = "cahnroot"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "cahn'root"
	desc = "Heavily modified version of terran carrot, originally made to survive the scarciest of environments by an enterprising scientist of Moth Flotilla, Cahn'Mang."
	icon_state = "cahn'root"
	foodtypes = VEGETABLES
	tastes = list("sweet dirt" = 1)

/obj/item/food/grown/cahnroot/juice_typepath()
	return null

/obj/item/food/grown/redbeet
	plantname = "redbeet"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "red beet"
	desc = "You can't beat red beet."
	icon_state = "redbeet"
	foodtypes = VEGETABLES
