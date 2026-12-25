// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: chili.dm

/obj/item/food/grown/ghost_chili
	plantname = "ghost_chili"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "ghost chili"
	desc = "It seems to be vibrating gently."
	icon_state = "ghostchilipepper"
	foodtypes = VEGETABLES

/obj/item/food/grown/bell_pepper
	plantname = "bell_pepper"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "bell pepper"
	desc = "A big mild pepper that's good for many things."
	icon_state = "bell_pepper"
	foodtypes = VEGETABLES

/obj/item/food/grown/bell_pepper/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/roasted_bell_pepper, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)
