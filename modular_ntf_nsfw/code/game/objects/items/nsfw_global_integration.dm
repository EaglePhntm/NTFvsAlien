// Restore adult entries in global item/recipe/research registries at runtime.
/proc/initialize_nsfw_global_integration()
	// Restore the adult mortar shell to the engineer gear loadout lists.
	if(GLOB.engineer_gear_listed_products)
		GLOB.engineer_gear_listed_products[/obj/item/mortal_shell/smoke/aphrotox] = list(CAT_ENGSUP, "Aphrotoxin Mortar shell", 1, "engi-artillery")
	if(GLOB.pmc_engineer_gear_listed_products)
		GLOB.pmc_engineer_gear_listed_products[/obj/item/mortal_shell/smoke/aphrotox] = list(CAT_ENGSUP, "Aphrotoxin Mortar shell", 1, "engi-artillery")
	if(GLOB.som_engineer_gear_listed_products)
		GLOB.som_engineer_gear_listed_products[/obj/item/mortal_shell/smoke/aphrotox] = list(CAT_ENGSUP, "Aphrotoxin Mortar Shell", 1, "engi-artillery")
	if(GLOB.vsd_engineer_gear_listed_products)
		GLOB.vsd_engineer_gear_listed_products[/obj/item/mortal_shell/smoke/aphrotox] = list(CAT_ENGSUP, "Aphrotoxin Mortar Shell", 1, "engi-artillery")
	// Restore the gear harness to the synthetic clothing loadout list.
	if(GLOB.synthetic_clothes_listed_products)
		GLOB.synthetic_clothes_listed_products[/obj/item/clothing/under/lewd/gear_harness] = list(CAT_STD, "Gear harness", 0, "black")
	// Restore the adult construction kits to the metal crafting menu.
	if(GLOB.metal_recipes)
		if(!(/obj/item/construction_kit/bdsm/bed in GLOB.metal_recipes))
			GLOB.metal_recipes[/obj/item/construction_kit/bdsm/bed] = new /datum/stack_recipe("kinky bed", /obj/item/construction_kit/bdsm/bed, 2, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND)
		if(!(/obj/item/construction_kit/bdsm/x_stand in GLOB.metal_recipes))
			GLOB.metal_recipes[/obj/item/construction_kit/bdsm/x_stand] = new /datum/stack_recipe("x stand", /obj/item/construction_kit/bdsm/x_stand, 2, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND)
		if(!(/obj/item/construction_kit/pole in GLOB.metal_recipes))
			GLOB.metal_recipes[/obj/item/construction_kit/pole] = new /datum/stack_recipe("stripper pole", /obj/item/construction_kit/pole, 2, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND)
	// Restore the adult research samples to the destructive analyzer value table.
	rnd_item_value_table()
	if(GLOB.rnd_item_values)
		GLOB.rnd_item_values[/obj/item/research_resource/xenocum] = list(50, null, 0)
		GLOB.rnd_item_values[/obj/item/research_resource/humancum] = list(30, null, 0)
