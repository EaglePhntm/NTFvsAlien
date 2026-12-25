// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: berries.dm

/obj/item/food/grown/toechtauese
	plantname = "toechtauese"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "töchtaüse berries"
	desc = "A branch with töchtaüse berries on it. They're a favourite on the Mothic Fleet, but not in this form."
	icon_state = "toechtauese_branch"
	foodtypes = FRUIT
	tastes = list("fiery itchy pain" = 1)

/obj/item/food/grown/toechtauese/juice_typepath()
	return /datum/reagent/consumable/toechtauese_juice

/obj/item/food/grown/lanternfruit
	plantname = "lanternfruit"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "lanternfruits"
	desc = "A softly glowing fruit with a handle-shaped stem, an Ethereal favorite!"
	icon_state = "lanternfruit"
	foodtypes = FRUIT
	tastes = list(
		"tv static" = 1,
		"sour pear" = 1,
		"grapefruit" = 1,
	)
