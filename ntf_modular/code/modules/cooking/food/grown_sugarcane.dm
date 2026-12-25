// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: sugarcane.dm

/obj/item/food/grown/sugarcane
	parent_type = /obj/item/reagent_containers/food/snacks/grown/sugarcane
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "sugarcane"
	desc = "Sickly sweet."
	icon_state = "sugarcane"
	foodtypes = VEGETABLES | SUGAR

/obj/item/food/grown/sugarcane/saltcane
	plantname = "saltcane"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "saltcane"
	desc = "Ungodly salty, bane of slugs, treasure of horses."
	icon_state = "saltcane"
	foodtypes = VEGETABLES | GROSS
