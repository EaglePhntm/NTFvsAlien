#define DRUG_TOOL_STILL "still"
#define DRUG_TOOL_BURNER "burner"

/// One step of a cook: what goes in, which tool, what comes out. The notebook is written from these.
/datum/drug_recipe
	var/tool = DRUG_TOOL_BURNER
	/// Reagent types and the parts of each.
	var/list/ingredients = list()
	var/result
	/// Units that come out of one set of parts.
	var/result_amount = 10

/datum/drug_recipe/lantern_paste
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/glimmer = 10, /datum/reagent/street/syrup = 5)
	result = /datum/reagent/street/lantern_paste

/datum/drug_recipe/dusk_resin
	tool = DRUG_TOOL_STILL
	ingredients = list(/datum/reagent/street/dusk = 10, /datum/reagent/street/grit = 5)
	result = /datum/reagent/street/dusk_resin

/datum/drug_recipe/halo
	tool = DRUG_TOOL_STILL
	ingredients = list(/datum/reagent/street/lantern_paste = 10, /datum/reagent/street/grit = 5)
	result = /datum/reagent/street/product/halo

/datum/drug_recipe/slowfall
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/dusk_resin = 10, /datum/reagent/street/syrup = 5)
	result = /datum/reagent/street/product/slowfall

/datum/drug_recipe/redline
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/product/halo = 10, /datum/reagent/street/jelly = 10)
	result = /datum/reagent/street/product/redline

/datum/drug_recipe/ghostlight
	tool = DRUG_TOOL_STILL
	ingredients = list(/datum/reagent/street/product/slowfall = 10, /datum/reagent/street/glimmer = 10)
	result = /datum/reagent/street/product/ghostlight

/datum/drug_recipe/comet
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/product/redline = 10, /datum/reagent/street/product/ghostlight = 10, /datum/reagent/street/lantern_paste = 5)
	result = /datum/reagent/street/product/comet

/proc/get_drug_recipes()
	var/static/list/recipes
	if(!recipes)
		recipes = list()
		for(var/recipe_type in subtypesof(/datum/drug_recipe))
			recipes += new recipe_type
	return recipes

/// How many sets of parts the holder has for this recipe.
/datum/drug_recipe/proc/count_batches(datum/reagents/holder)
	. = INFINITY
	for(var/ingredient in ingredients)
		. = min(., FLOOR(holder.get_reagent_amount(ingredient) / ingredients[ingredient], 1))

/// Whether everything in the holder belongs in it. Anything else spoils the batch.
/datum/drug_recipe/proc/is_pure(datum/reagents/holder)
	for(var/datum/reagent/contained AS in holder.reagent_list)
		if(!(contained.type in ingredients))
			return FALSE
	return TRUE

/datum/drug_recipe/proc/cook(datum/reagents/holder)
	var/batches = count_batches(holder)
	for(var/ingredient in ingredients)
		holder.remove_reagent(ingredient, ingredients[ingredient] * batches)
	holder.add_reagent(result, result_amount * batches)

/datum/drug_recipe/proc/describe()
	var/list/parts = list()
	for(var/datum/reagent/ingredient AS in ingredients)
		parts += "[ingredients[ingredient]] [initial(ingredient.name)]"
	var/datum/reagent/product = result
	return "[parts.Join(" + ")] &rarr; <b>[tool]</b> &rarr; [result_amount] <b>[initial(product.name)]</b>"
