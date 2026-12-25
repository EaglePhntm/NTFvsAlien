// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: tea_coffee.dm

/obj/item/food/grown/tea
	plantname = "tea"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "Tea Aspera tips"
	desc = "These aromatic tips of the tea plant can be dried to make tea."
	icon_state = "tea_aspera_leaves"

/obj/item/food/grown/tea/grind_results()
	return list(/datum/reagent/consumable/tea = 0)

/obj/item/food/grown/tea/astra
	plantname = "tea_astra"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "Tea Astra tips"
	icon_state = "tea_astra_leaves"

/obj/item/food/grown/tea/astra/grind_results()
	return list(/datum/reagent/consumable/tea = 0, /datum/reagent/water/salt = 0)

/obj/item/food/grown/coffee
	plantname = "coffee"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "coffee arabica beans"
	desc = "Dry them out to make coffee."
	icon_state = "coffee_arabica"

/obj/item/food/grown/coffee/grind_results()
	return list(/datum/reagent/consumable/coffee = 0)

/obj/item/food/grown/coffee/robusta
	plantname = "robusta"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "coffee robusta beans"
	desc = "Increases robustness by 37 percent!"
	icon_state = "coffee_robusta"
