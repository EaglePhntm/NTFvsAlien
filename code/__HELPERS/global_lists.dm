#define ALLTIPS (SSstrings.get_list_from_file("tips/marine") + SSstrings.get_list_from_file("tips/xeno") + SSstrings.get_list_from_file("tips/meme") + SSstrings.get_list_from_file("tips/meta") + SSstrings.get_list_from_file("tips/HvH"))

#define SYNTH_TYPES list("Synthetic","Early Synthetic","Robot")

#define ROBOT_TYPES list("Basic","Hammerhead","Chilvaris","Ratcher","Sterling","Synskin")

#define DIGITIGRADE_LEG_TYPES list("Normal", "Digitigrade", "Digitigrade 2")

#define SYNTHETIC_BODY_BASES list("Human")

#define ROBOT_BODY_BASES list("Combat Robot", "Hammerhead", "Chilvaris", "Ratcher", "Sterling", "Synskin", "Android", "Dark Android", "Human", "Lizard", "Anthro", "Morpheus Cyberkinetics", "Bishop Cyberkinetics", "Bishop Cyberkinetics 2.0", "Hephaestus Industries", "Hephaestus Industries 2.0", "Shellguard Munitions", "Ward-Takahashi Manufacturing", "Xion Manufacturing Group", "Xion Manufacturing Group 2.0", "Zeng-Hu Pharmaceuticals", "E3N AI")

#define ROBOT_HEAD_BASES list("Combat Robot", "Hammerhead", "Chilvaris", "Ratcher", "Sterling", "Synskin", "Android", "Dark Android", "Human", "Lizard", "Anthro", "Morpheus Cyberkinetics", "Bishop Cyberkinetics", "Bishop Cyberkinetics 2.0", "Hephaestus Industries", "Hephaestus Industries 2.0", "Shellguard Munitions", "Ward-Takahashi Manufacturing", "Xion Manufacturing Group", "Xion Manufacturing Group 2.0", "Zeng-Hu Pharmaceuticals", "E3N AI")

#define SUPERSOLDIER_BODY_BASES list("Human", "Lizard", "Anthro", "Akula", "Aquatic", "Insectoid", "Skrell", "Resurgentis", "Xenomorph Hybrid", "Teshari")

#define SUPERSOLDIER_HEAD_BASES list("Human", "Lizard", "Anthro", "Akula", "Aquatic", "Insectoid", "Skrell", "Resurgentis", "Xenomorph Hybrid", "Teshari")


// Posters
GLOBAL_LIST_INIT(poster_designs, subtypesof(/datum/poster))


//////////////////////////
/////Initial Building/////
//////////////////////////

/proc/init_sprite_accessories()
	init_sprite_accessory_subtypes(/datum/sprite_accessory/hair, GLOB.hair_styles_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/hair_gradient, GLOB.hair_gradients_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/facial_hair, GLOB.facial_hair_styles_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/moth_wings, GLOB.moth_wings_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/lizard_tail, GLOB.lizard_tails_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/snout, GLOB.snouts_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/ears, GLOB.ears_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/horns, GLOB.horns_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/wings, GLOB.wings_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/synth_antenna, GLOB.synth_antennas_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/fluff, GLOB.fluffs_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/taur, GLOB.taur_bodies_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/xenodorsal, GLOB.xenodorsals_list)
	init_sprite_accessory_subtypes(/datum/sprite_accessory/xenohead, GLOB.xenoheads_list)


/proc/init_species()
	var/rkey = 0

	// Species
	for(var/T in subtypesof(/datum/species))
		rkey++
		var/datum/species/S = new T
		S.race_key = rkey //Used in mob icon caching.
		GLOB.all_species[S.name] = S
		if(S.joinable_roundstart)
			GLOB.roundstart_species[S.name] = S

/proc/init_language_datums()
	for(var/L in subtypesof(/datum/language))
		var/datum/language/language = L
		if(!initial(language.key))
			continue

		GLOB.all_languages += language

		var/datum/language/instance = new language

		GLOB.language_datum_instances[language] = instance

/proc/init_emote_list()
	//Emotes
	for(var/path in subtypesof(/datum/emote))
		var/datum/emote/E = new path()
		E.emote_list[E.key] = E

/proc/init_chemistry()
	for(var/path in subtypesof(/datum/reagent))
		var/datum/reagent/D = new path()
		GLOB.chemical_reagents_list[path] = D

	for(var/path in subtypesof(/datum/chemical_reaction))
		var/datum/chemical_reaction/D = new path()
		if(D.required_other) // never happens on its own, whatever needs it (soup pots) looks it up itself
			continue
		var/list/reaction_ids = list()

		if(length(D.required_reagents))
			for(var/reaction in D.required_reagents)
				reaction_ids += reaction

		// Create filters based on each reagent id in the required reagents list
		for(var/id in reaction_ids)
			if(!GLOB.chemical_reactions_list[id])
				GLOB.chemical_reactions_list[id] = list()
			GLOB.chemical_reactions_list[id] += D
			break // Don't bother adding ourselves to other reagent ids, it is redundant

/proc/init_namepool()
	for(var/path in typesof(/datum/namepool))
		var/datum/namepool/NP = new path
		GLOB.namepool[path] = NP

	for(var/path in typesof(/datum/operation_namepool))
		var/datum/operation_namepool/NP = new path
		GLOB.operation_namepool[path] = NP


/// These should be replaced with proper _INIT macros
/proc/make_datum_reference_lists()
	populate_seed_list()
	init_sprite_accessories()
	init_species()
	init_language_datums()
	init_emote_list()
	init_chemistry()
	init_namepool()
	init_keybindings()
	init_crafting_recipes()
	init_crafting_recipes_atoms()

/// Inits crafting recipe lists
/proc/init_crafting_recipes(list/crafting_recipes)
	for(var/path in subtypesof(/datum/crafting_recipe))
		if(ispath(path, /datum/crafting_recipe/stack))
			continue
		var/datum/crafting_recipe/recipe = new path()
		var/is_cooking = (recipe.category in GLOB.crafting_category_food)
		recipe.reqs = sort_list(recipe.reqs, GLOBAL_PROC_REF(cmp_crafting_req_priority))
		if(recipe.name != "" && recipe.result)
			if(is_cooking)
				GLOB.cooking_recipes += recipe
			else
				GLOB.crafting_recipes += recipe

	for(var/stack in GLOB.stack_recipes)
		for(var/item in GLOB.stack_recipes[stack])
			var/stack_recipe = GLOB.stack_recipes[stack][item]
			if(istype(stack_recipe, /datum/stack_recipe_list))
				var/datum/stack_recipe_list/stack_recipe_list = stack_recipe
				for(var/nested_recipe in stack_recipe_list.recipes)
					if(!nested_recipe)
						continue
					var/datum/crafting_recipe/stack/recipe = new/datum/crafting_recipe/stack(stack, nested_recipe)
					if(recipe.name != "" && recipe.result)
						GLOB.crafting_recipes += recipe
			else
				if(!stack_recipe)
					continue
				var/datum/crafting_recipe/stack/recipe = new/datum/crafting_recipe/stack(stack, stack_recipe)
				if(recipe.name != "" && recipe.result)
					GLOB.crafting_recipes += recipe

/// Inits atoms used in crafting recipes
/proc/init_crafting_recipes_atoms()
	var/list/recipe_lists = list(
		GLOB.crafting_recipes,
		GLOB.cooking_recipes,
	)
	var/list/atom_lists = list(
		GLOB.crafting_recipes_atoms,
		GLOB.cooking_recipes_atoms,
	)

	for(var/list_index in 1 to length(recipe_lists))
		var/list/recipe_list = recipe_lists[list_index]
		var/list/atom_list = atom_lists[list_index]
		for(var/datum/crafting_recipe/recipe as anything in recipe_list)
			// Result
			atom_list |= recipe.result
			// Ingredients
			for(var/atom/req_atom as anything in recipe.reqs)
				atom_list |= req_atom
			// Catalysts
			for(var/atom/req_atom as anything in recipe.chem_catalysts)
				atom_list |= req_atom
			// Reaction data - required container
			if(recipe.reaction)
				var/required_container = initial(recipe.reaction.required_container)
				if(required_container)
					atom_list |= required_container
			// Tools
			for(var/atom/req_atom as anything in recipe.tool_paths)
				atom_list |= req_atom
			// Machinery
			for(var/atom/req_atom as anything in recipe.machinery)
				atom_list |= req_atom
			// Structures
			for(var/atom/req_atom as anything in recipe.structures)
				atom_list |= req_atom

//creates every subtype of prototype (excluding prototype) and adds it to list L.
//if no list/L is provided, one is created.
/proc/init_subtypes(prototype, list/L)
	if(!istype(L))
		L = list()
	for(var/path in subtypesof(prototype))
		L += new path()
	return L
