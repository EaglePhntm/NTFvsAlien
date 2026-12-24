// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: korta_nut.dm

/obj/item/food/grown/korta_nut
	plantname = "korta_nut"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "korta nut"
	desc = "A little nut of great importance. Has a peppery shell which can be ground into flour and a soft, pulpy interior that produces a milky fluid when juiced. Or you can eat them whole, as a quick snack."
	icon_state = "korta_nut"
	foodtypes = NUTS
	tastes = list("peppery heat" = 1)

/obj/item/food/grown/korta_nut/grind_results()
	return list(/datum/reagent/consumable/korta_flour = 0)

/obj/item/food/grown/korta_nut/juice_typepath()
	return /datum/reagent/consumable/korta_milk

/obj/item/food/grown/korta_nut/sweet
	plantname = "korta_nut_sweet"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "sweet korta nut"
	desc = "A sweet treat lizards love to eat."
	icon_state = "korta_nut"
	tastes = list("peppery sweet" = 1)

/obj/item/food/grown/korta_nut/sweet/grind_results()
	return list(/datum/reagent/consumable/korta_flour = 0)

/obj/item/food/grown/korta_nut/sweet/juice_typepath()
	return /datum/reagent/consumable/korta_nectar
