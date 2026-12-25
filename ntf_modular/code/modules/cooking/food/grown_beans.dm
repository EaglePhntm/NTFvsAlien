// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: beans.dm

/obj/item/food/grown/koibeans
	plantname = "koibeans"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "koibean"
	desc = "Something about these seems fishy, they seem really soft, almost squeezable!"
	icon_state = "koibeans"
	foodtypes = VEGETABLES
	tastes = list("koi" = 1)

/obj/item/food/grown/butterbeans
	plantname = "butterbeans"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "butterbean"
	desc = "Soft, creamy and milky... You could almost smear them over toast."
	icon_state = "butterbeans"
	foodtypes = VEGETABLES | DAIRY
	tastes = list("creamy butter" = 1)

/obj/item/food/grown/greenbeans
	plantname = "greenbeans"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "green beans"
	desc = "Simple and healthy, what more do you need?"
	gender = PLURAL
	icon_state = "greenbean"
	foodtypes = FRUIT
	tastes = list("beans" = 1)

/obj/item/food/grown/jumpingbeans
	plantname = "jumpingbeans"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "jumping bean"
	desc = "Umm, what's causing it to move like that?"
	icon_state = "jumpingbean"
	foodtypes = FRUIT | BUGS
	tastes = list("bugs" = 1)
