// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: pumpkin.dm

/obj/item/food/grown/pumpkin
	parent_type = /obj/item/reagent_containers/food/snacks/grown/pumpkin
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "pumpkin"
	desc = "It's large and scary."
	icon_state = "pumpkin"
	foodtypes = VEGETABLES

/obj/item/food/grown/pumpkin/juice_typepath()
	return /datum/reagent/consumable/pumpkinjuice

/obj/item/food/grown/pumpkin/blumpkin
	plantname = "blumpkin"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "blumpkin"
	desc = "The pumpkin's toxic sibling."
	icon_state = "blumpkin"

/obj/item/food/grown/pumpkin/blumpkin/juice_typepath()
	return /datum/reagent/consumable/blumpkinjuice
