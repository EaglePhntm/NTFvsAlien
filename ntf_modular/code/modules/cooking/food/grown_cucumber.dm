// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: cucumber.dm

/obj/item/food/grown/cucumber
	plantname = "cucumber"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "cucumber"
	desc = "Oblong and green, with pimples, the standard of salads."
	icon_state = "cucumber"
	foodtypes = VEGETABLES
	tastes = list("cucumber" = 1)

/obj/item/food/grown/cucumber/juice_typepath()
	return /datum/reagent/consumable/cucumberjuice
