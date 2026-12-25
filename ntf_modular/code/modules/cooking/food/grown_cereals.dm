// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: cereals.dm

/obj/item/food/grown/oat
	plantname = "oat"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "oat"
	desc = "Eat oats, do squats."
	gender = PLURAL
	icon_state = "oat"
	foodtypes = GRAIN
	tastes = list("oat" = 1)

/obj/item/food/grown/oat/grind_results()
	return list(/datum/reagent/consumable/flour = 0)

/obj/item/food/grown/meatwheat
	plantname = "meatwheat"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "meatwheat"
	desc = "Some blood-drenched wheat stalks. You can crush them into what passes for meat if you squint hard enough."
	icon_state = "meatwheat"
	gender = PLURAL
	foodtypes = MEAT
	tastes = list("meatwheat" = 1)

/obj/item/food/grown/meatwheat/grind_results()
	return list(/datum/reagent/consumable/flour = 0, /datum/reagent/blood = 0)
