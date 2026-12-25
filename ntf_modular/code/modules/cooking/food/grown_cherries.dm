// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: cherries.dm

/obj/item/food/grown/bluecherries
	plantname = "bluecherries"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "blue cherries"
	desc = "They're cherries that are blue."
	icon_state = "bluecherry"
	foodtypes = FRUIT
	tastes = list("blue cherry" = 1)

/obj/item/food/grown/bluecherries/grind_results()
	return list(/datum/reagent/consumable/bluecherryjelly = 0)

/obj/item/food/grown/cherrybulbs
	plantname = "cherrybulbs"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "cherry bulbs"
	desc = "They're like little Space Christmas lights!"
	icon_state = "cherry_bulb"
	foodtypes = FRUIT
	tastes = list("cherry" = 1)

/obj/item/food/grown/cherrybulbs/grind_results()
	return list(/datum/reagent/consumable/cherryjelly = 0)
