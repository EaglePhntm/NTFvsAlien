// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: herbs.dm

/obj/item/food/grown/herbs
	plantname = "herbs"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "bundle of herbs"
	desc = "A bundle of various herbs. Somehow, you're always able to pick what you need out."
	icon_state = "herbs"
	foodtypes = VEGETABLES
	tastes = list("nondescript herbs" = 1)

/obj/item/food/grown/herbs/grind_results()
	return list(/datum/reagent/consumable/nutriment = 0)

/obj/item/food/grown/herbs/juice_typepath()
	return /datum/reagent/consumable/nutriment
