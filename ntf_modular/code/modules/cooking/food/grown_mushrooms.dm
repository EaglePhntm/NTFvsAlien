// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: mushrooms.dm

/obj/item/food/grown/mushroom
	parent_type = /obj/item/reagent_containers/food/snacks/grown/mushroom
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "mushroom"
	foodtypes = VEGETABLES
	icon_state = "plumphelmet"

/obj/item/food/grown/mushroom/jupitercup
	plantname = "jupitercup"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "jupiter cup"
	desc = "A strange red mushroom, its surface is moist and slick. You wonder how many tiny worms have met their fate inside."
	icon_state = "jupitercup"

/obj/item/food/grown/mushroom/glowshroom
	parent_type = /obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "glowshroom cluster"
	desc = "<I>Mycena Bregprox</I>: This species of mushroom glows in the dark."
	icon_state = "glowshroom"

/obj/item/food/grown/mushroom/glowshroom/glowcap
	plantname = "glowcap"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "glowcap cluster"
	desc = "<I>Mycena Ruthenia</I>: This species of mushroom glows in the dark, but isn't actually bioluminescent. They're warm to the touch..."
	icon_state = "glowcap"
	tastes = list("glowcap" = 1)

/obj/item/food/grown/mushroom/glowshroom/shadowshroom
	plantname = "shadowshroom"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "shadowshroom cluster"
	desc = "<I>Mycena Umbra</I>: This species of mushroom emits shadow instead of light."
	icon_state = "shadowshroom"
	tastes = list("shadow" = 1, "mushroom" = 1)

/obj/item/food/grown/mushroom/odious_puffball
	plantname = "odious_puffball"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	name = "odious puffball"
	desc = "<I>Lycoperdon Faetidus</I>: This puffball is considered a great nuisance not only because of the highly irritating nature of its spores, but also because of its considerable size and unsightly appearance."
	icon_state = "odious_puffball"
	tastes = list(
		"rotten garlic" = 2,
		"mushroom" = 1,
		"spores" = 1,
	)
