/*
 * The chef's recipe book. It lists every recipe of the crafting menu's cooking side, with how to make each of its ingredients.
 */

/// Gathers the recipes for the book. The crafting menu does the same for whoever has it open.
/datum/component/personal_crafting/recipe_book
	mode = TRUE
	forced_mode = TRUE

/obj/item/book/manual/chef_recipes
	desc = "Every dish anyone has ever cooked, and how it's done. The pages stick together a little."
	var/datum/component/personal_crafting/recipe_book/recipes
	/// What the last reader could make with the things around them.
	var/list/can_make
	COOLDOWN_DECLARE(look_around)

/obj/item/book/manual/chef_recipes/Destroy()
	recipes = null
	return ..()

/obj/item/book/manual/chef_recipes/attack_self(mob/user)
	ui_interact(user)

/obj/item/book/manual/chef_recipes/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/book/manual/chef_recipes/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/spritesheet/crafting),
		get_asset_datum(/datum/asset/spritesheet/crafting/cooking),
	)

/obj/item/book/manual/chef_recipes/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(ui)
		return
	if(!recipes)
		recipes = AddComponent(/datum/component/personal_crafting/recipe_book)
	can_make = null
	ui = new(user, src, "RecipeBook", name)
	ui.set_autoupdate(FALSE)
	ui.open()

/obj/item/book/manual/chef_recipes/ui_static_data(mob/user)
	return recipes.ui_static_data(user)

/obj/item/book/manual/chef_recipes/ui_data(mob/user)
	return list("can_make" = can_make)

/obj/item/book/manual/chef_recipes/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(action == "look_around")
		if(!COOLDOWN_FINISHED(src, look_around))
			return
		COOLDOWN_START(src, look_around, 2 SECONDS)
		can_make = recipes.find_possible_dishes(ui.user)
		return TRUE

/// The recipes this person has everything for, within reach.
/datum/component/personal_crafting/recipe_book/proc/find_possible_dishes(mob/user)
	. = list()
	var/list/surroundings = get_surroundings(user)
	for(var/datum/crafting_recipe/recipe AS in GLOB.cooking_recipes)
		if(is_recipe_available(recipe, user) && check_contents(user, recipe, surroundings) && check_tools(user, recipe, surroundings))
			. += REF(recipe)
