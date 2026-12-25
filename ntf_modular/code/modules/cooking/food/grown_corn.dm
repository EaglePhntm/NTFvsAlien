// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: corn.dm

/obj/item/food/grown/peppercorn
	plantname = "peppercorn"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "ear of pepper-peppercorn"
	desc = "This dusty monster needs god..."
	icon_state = "peppercorn"
	foodtypes = VEGETABLES
	tastes = list("pepper" = 1, "sneezing" = 1)

/obj/item/food/grown/peppercorn/grind_results()
	return list(/datum/reagent/consumable/blackpepper = 0)
