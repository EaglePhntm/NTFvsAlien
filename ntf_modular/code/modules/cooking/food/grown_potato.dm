// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: potato.dm

/obj/item/food/grown/potato
	parent_type = /obj/item/reagent_containers/food/snacks/grown/potato
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "potato"
	desc = "Boil 'em! Mash 'em! Stick 'em in a stew!"
	icon_state = "potato"
	foodtypes = VEGETABLES

/obj/item/food/grown/potato/juice_typepath()
	return /datum/reagent/consumable/potato_juice

/obj/item/food/grown/potato/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/baked_potato, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/food/grown/potato/wedges
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "potato wedges"
	desc = "Slices of neatly cut potato."
	icon_state = "potato_wedges"

/obj/item/food/grown/potato/sweet
	plantname = "potato_sweet"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "sweet potato"
	desc = "It's sweet."
	icon_state = "sweetpotato"

/obj/item/food/grown/potato/sweet/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/yakiimo, rand(15 SECONDS, 35 SECONDS), TRUE, TRUE)
