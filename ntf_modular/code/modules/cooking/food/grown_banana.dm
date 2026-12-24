// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: banana.dm

/obj/item/food/grown/banana
	parent_type = /obj/item/reagent_containers/food/snacks/grown/banana
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "banana"
	desc = "It's an excellent prop for a clown."
	icon_state = "banana"
	foodtypes = FRUIT

/obj/item/food/grown/banana/juice_typepath()
	return /datum/reagent/consumable/banana

/obj/item/food/grown/banana/mime
	plantname = "banana_mime"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "mimana"
	desc = "It's an excellent prop for a mime."
	icon_state = "mimana"
