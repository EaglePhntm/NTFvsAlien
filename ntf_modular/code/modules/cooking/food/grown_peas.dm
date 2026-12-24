// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: peas.dm

/obj/item/food/grown/peas
	plantname = "peas"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "peapod"
	desc = "Finally... peas."
	icon_state = "peas"
	foodtypes = VEGETABLES

/obj/item/food/grown/laugh
	plantname = "laugh"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "pod of laughin' peas"
	desc = "Ridens Cicer, guaranteed to improve your mood dramatically upon consumption!"
	icon_state = "laughpeas"
	foodtypes = VEGETABLES

/obj/item/food/grown/laugh/juice_typepath()
	return /datum/reagent/consumable/laughsyrup

/obj/item/food/grown/peace
	plantname = "peace"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "cluster of world peas"
	desc = "A plant discovered through extensive genetic engineering, and iterative graft work. It's rumored to bring peace to any who consume it. In the wider AgSci community, it's attained the nickname of 'Pax Mundi'." //at last... world peas. I'm not sorry.
	icon_state = "worldpeas"
	foodtypes = VEGETABLES
