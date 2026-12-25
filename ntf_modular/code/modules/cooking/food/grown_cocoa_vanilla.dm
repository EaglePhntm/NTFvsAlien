// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: cocoa_vanilla.dm

/obj/item/food/grown/vanillapod
	plantname = "vanillapod"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "vanilla pod"
	desc = "Fattening... Mmmmm... vanilla."
	icon_state = "vanillapod"
	foodtypes = FRUIT
	tastes = list("vanilla" = 1)

/obj/item/food/grown/bungofruit
	plantname = "bungofruit"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "bungo fruit"
	desc = "A strange fruit, tough leathery skin protects its juicy flesh and large poisonous seed."
	icon_state = "bungo"
	foodtypes = FRUIT
	tastes = list("bungo" = 2, "tropical fruitiness" = 1)

/obj/item/food/grown/bungofruit/juice_typepath()
	return /datum/reagent/consumable/bungojuice
