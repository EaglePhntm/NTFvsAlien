/datum/crafting_recipe/molotov
	name = "Molotov Cocktail"
	time = 5 SECONDS
	// The fuel comes first, so that the bottle it was in counts as empty and gets used up.
	reqs = list(
		/datum/reagent/fuel = 50,
		/obj/item/reagent_containers/cup/glass/bottle = 1,
		/obj/item/stack/medical/heal_pack/gauze = 1,
	)
	result = /obj/item/explosive/grenade/incendiary/molotov
	category = CAT_WEAPON_RANGED

/// Cartons count as bottles, but they don't break
/datum/crafting_recipe/molotov/New()
	blacklist += typesof(/obj/item/reagent_containers/cup/glass/bottle/juice)
	return ..()
