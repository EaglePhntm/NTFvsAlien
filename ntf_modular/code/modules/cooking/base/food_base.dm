/**
 * The cooking side of food.
 *
 * Food from tgstation keeps its own type path (/obj/item/food/...) but is an ordinary snack underneath,
 * so everything that already works with snacks works with it, and the other way around.
 */
/obj/item/food
	parent_type = /obj/item/reagent_containers/food/snacks
	name = "food"
	desc = "you eat this"
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	w_class = WEIGHT_CLASS_SMALL
	bitesize = 2
	reagent_flags = INJECTABLE|NO_REACT

/// Fresh produce ported from tgstation, grows from the seeds in plants/seeds.dm
/obj/item/food/grown
	parent_type = /obj/item/reagent_containers/food/snacks/grown
	name = "fresh produce"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	w_class = WEIGHT_CLASS_SMALL
	/// What this looks like once it has been primed, for plants that explode
	var/alt_icon

/obj/item/reagent_containers/food/snacks
	/// What kind of food this is (MEAT, DAIRY...), decides who likes it
	var/foodtypes = NONE
	/// How elaborate this dish is, see FOOD_COMPLEXITY_X
	var/crafting_complexity = FOOD_COMPLEXITY_0
	/// Was this cooked or put together by somebody, rather than coming out of a box?
	var/chef_made = FALSE
	/// How many units this soaks up when dunked into a drink
	var/dunk_amount = 0
	/// What this turns into in a microwave
	var/microwave_result
	/// What this turns into on a drying rack
	var/dry_result
	/// What a knife turns this into, for dishes that are cut into slices
	var/slice_type
	/// How many slices that gives
	var/slice_yield = 5
	/// How many scoops of ice cream fit on this
	var/max_scoops = 0
	/// Offsets of the ice cream scoops
	var/scoop_x = 0
	var/scoop_y = 0
	/// Names of the ice cream flavours on this
	var/list/scoops
	/// Colors of the ice cream scoops on this
	var/list/scoop_colors
	/// Have the ways to cook this been worked out yet? See prepare_cooking()
	var/cooking_prepared = FALSE
	/// Lists describing what tools turn this into, filled by add_processing()
	var/list/processing_options

/**
 * Works out what can be done with this food. Only done once somebody actually looks at it or cooks it,
 * most food is never touched by a cook and there is a lot of it around.
 */
/obj/item/reagent_containers/food/snacks/proc/prepare_cooking()
	if(cooking_prepared)
		return
	cooking_prepared = TRUE
	make_grillable()
	make_bakeable()
	make_microwaveable()
	make_processable()

/// What happens on a grill or griddle. Burns, unless overridden.
/obj/item/reagent_containers/food/snacks/proc/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/badrecipe, rand(20 SECONDS, 30 SECONDS), FALSE)

/// What happens in an oven. Burns, unless overridden.
/obj/item/reagent_containers/food/snacks/proc/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/badrecipe, rand(25 SECONDS, 40 SECONDS), FALSE)

/// Sets microwave_result, if there is one
/obj/item/reagent_containers/food/snacks/proc/make_microwaveable()
	return

/// Calls add_processing() for everything a tool can turn this into
/obj/item/reagent_containers/food/snacks/proc/make_processable()
	return

/// The reagent this gives in a juicer, or null
/obj/item/reagent_containers/food/snacks/proc/juice_typepath()
	return

/// List of reagent = amount this gives in a grinder. An amount of 0 converts the nutriment in the food.
/obj/item/reagent_containers/food/snacks/proc/grind_results()
	return

/// Called on food made with the crafting menu, after the reagents of the ingredients went in
/obj/item/reagent_containers/food/snacks/proc/on_food_crafted(mob/user, datum/crafting_recipe/food/recipe)
	return

/obj/item/reagent_containers/food/snacks/badrecipe/prepare_cooking()
	cooking_prepared = TRUE

/// Passes everything that was in the raw food on to the cooked food
/obj/item/reagent_containers/food/snacks/proc/become_cooked(obj/item/result, made_by_somebody = TRUE, list/added_reagents)
	if(!result)
		return
	result.pixel_x = pixel_x
	result.pixel_y = pixel_y
	var/obj/item/reagent_containers/food/snacks/cooked_food = result
	if(!istype(cooked_food))
		return
	if(istype(cooked_food, /obj/item/reagent_containers/food/snacks/badrecipe))
		return
	cooked_food.chef_made = made_by_somebody
	if(!reagents?.total_volume || !cooked_food.reagents)
		return
	cooked_food.take_ingredients(reagents)
	for(var/added in added_reagents)
		cooked_food.reagents.add_reagent(added, added_reagents[added], no_react = TRUE)

/// Fills this with what its ingredients had in them. It never ends up poorer than the same food out of a box.
/obj/item/reagent_containers/food/snacks/proc/take_ingredients(datum/reagents/ingredients)
	var/list/own_reagents = list()
	for(var/datum/reagent/thing AS in reagents.reagent_list)
		own_reagents[thing.type] = thing.volume
	reagents.clear_reagents()
	reagents.maximum_volume = max(reagents.maximum_volume, ingredients.total_volume)
	ingredients.trans_to(reagents, ingredients.total_volume, no_react = TRUE)
	for(var/thing_type in own_reagents)
		var/missing = own_reagents[thing_type] - reagents.get_reagent_amount(thing_type)
		if(missing <= 0)
			continue
		reagents.maximum_volume = max(reagents.maximum_volume, reagents.total_volume + missing)
		reagents.add_reagent(thing_type, missing, no_react = TRUE)
	refresh_taste()

/// Null safe, some food has no list of tastes
/obj/item/reagent_containers/food/snacks/refresh_taste()
	if(length(tastes))
		return ..()

// ---- Cutting, flattening and slicing ----

/// Which kind of kitchen tool an item counts as
/proc/get_kitchen_tool(obj/item/tool)
	if(!istype(tool))
		return null
	if(istype(tool, /obj/item/tool/kitchen/rollingpin))
		return TOOL_ROLLINGPIN
	if(tool.tool_behaviour && tool.tool_behaviour != TOOL_KNIFE)
		return tool.tool_behaviour
	if(tool.sharp >= IS_SHARP_ITEM_ACCURATE || istype(tool, /obj/item/tool/kitchen/utensil/knife) || istype(tool, /obj/item/tool/kitchen/utensil/pknife))
		return TOOL_KNIFE
	return null

/**
 * Lets a tool turn this food into something else.
 *
 * * tool - TOOL_KNIFE, TOOL_ROLLINGPIN...
 * * result - what you get
 * * amount - how many you get
 * * time - how long it takes
 * * table_required - whether this only works on a table or a tray
 * * action_verb - what the tool does, shown to people nearby
 */
/obj/item/reagent_containers/food/snacks/proc/add_processing(tool, result, amount = 3, time = 2 SECONDS, table_required = FALSE, action_verb = "Cut")
	if(!result)
		return
	LAZYADD(processing_options, list(list("tool" = tool, "result" = result, "amount" = amount, "time" = time, "table" = table_required, "verb" = action_verb)))

/// Is this on something you can work on?
/obj/item/reagent_containers/food/snacks/proc/on_work_surface()
	if(istype(loc, /obj/item/storage/kitchen_tray) || istype(loc, /obj/item/plate))
		return TRUE
	return isturf(loc) && ((locate(/obj/structure/table) in loc) || (locate(/obj/item/storage/kitchen_tray) in loc) || (locate(/obj/item/plate) in loc))

/// Tries to cut or flatten this food with a tool. Returns TRUE if the tool did or could do something.
/obj/item/reagent_containers/food/snacks/proc/try_process(obj/item/tool, mob/living/user)
	var/tool_type = get_kitchen_tool(tool)
	if(!tool_type || !isliving(user))
		return FALSE
	prepare_cooking()
	var/list/possible = list()
	var/list/choices = list()
	for(var/list/option AS in processing_options)
		if(option["tool"] != tool_type)
			continue
		var/obj/item/result_type = option["result"]
		var/option_name = capitalize(replacetext(initial(result_type.name), "\improper ", ""))
		possible[option_name] = option
		choices[option_name] = image(initial(result_type.icon), icon_state = initial(result_type.icon_state))
	if(!length(possible))
		return FALSE
	if(user.do_actions)
		return TRUE
	var/picked = possible[1]
	if(length(possible) > 1)
		picked = show_radial_menu(user, src, choices, require_near = TRUE, tooltips = TRUE)
		if(!picked || QDELETED(src) || QDELETED(tool) || user.get_active_held_item() != tool || !user.Adjacent(src) || user.incapacitated())
			return TRUE
	var/list/chosen = possible[picked]
	if(chosen["table"] && !on_work_surface())
		balloon_alert(user, "needs a table or tray!")
		return TRUE
	if(tool_type == TOOL_ROLLINGPIN)
		playsound(src, pick(
			'ntf_modular/sound/items/rolling_pin/rolling_pin_rolling1.ogg',
			'ntf_modular/sound/items/rolling_pin/rolling_pin_rolling2.ogg',
			'ntf_modular/sound/items/rolling_pin/rolling_pin_rolling3.ogg',
			'ntf_modular/sound/items/rolling_pin/rolling_pin_rolling4.ogg',
			'ntf_modular/sound/items/rolling_pin/rolling_pin_rolling5.ogg',
			'ntf_modular/sound/items/rolling_pin/rolling_pin_rolling6.ogg',
		), 40, TRUE)
	else
		playsound(src, 'sound/weapons/slice.ogg', 15, TRUE)
	var/action = lowertext(chosen["verb"])
	user.visible_message(span_notice("[user] starts to [action] [src]."), span_notice("You start to [action] [src]."))
	if(!do_after(user, chosen["time"], TRUE, src, BUSY_ICON_GENERIC) || QDELETED(src))
		return TRUE
	if(chosen["table"] && !on_work_surface())
		return TRUE
	process_into(chosen["result"], chosen["amount"], user)
	return TRUE

/// A slice of something homemade is homemade too
/obj/item/reagent_containers/food/snacks/proc/pass_on_care(obj/item/reagent_containers/food/snacks/slice)
	if(!istype(slice))
		return
	slice.chef_made = chef_made
	slice.crafting_complexity = max(slice.crafting_complexity, crafting_complexity)

/// Turns this into an amount of something else, sharing out everything that is in it
/obj/item/reagent_containers/food/snacks/proc/process_into(result_type, amount, mob/living/user)
	var/turf/drop_turf = drop_location()
	var/total = reagents?.total_volume
	var/datum/component/ingredients_holder/custom_dish = GetComponent(/datum/component/ingredients_holder)
	var/list/results = list()
	for(var/i in 1 to amount)
		var/obj/item/piece = new result_type(drop_turf)
		results += piece
		if(amount > 1)
			piece.pixel_x = pixel_x + rand(-8, 8)
			piece.pixel_y = pixel_y + rand(-8, 8)
		else
			piece.pixel_x = pixel_x
			piece.pixel_y = pixel_y
		var/obj/item/reagent_containers/food/snacks/food_piece = piece
		if(!istype(food_piece))
			continue
		food_piece.chef_made = chef_made
		if(custom_dish)
			custom_dish.copy_to(food_piece)
		if(!total || !food_piece.reagents)
			continue
		food_piece.reagents.clear_reagents()
		food_piece.reagents.maximum_volume = max(food_piece.reagents.maximum_volume, total / amount)
		reagents.trans_to(food_piece, total / amount, no_react = TRUE)
	if(length(results) == 1 && loc == user)
		user.temporarilyRemoveItemFromInventory(src)
		user.put_in_hands(results[1])
	qdel(src)
	return results

/obj/item/reagent_containers/food/snacks/attackby(obj/item/I, mob/user, params)
	if(user.a_intent != INTENT_HARM && try_process(I, user))
		return TRUE
	return ..()

// ---- Looking at it ----

/obj/item/reagent_containers/food/snacks/examine(mob/user)
	prepare_cooking()
	. = ..()
	for(var/list/option AS in processing_options)
		var/obj/item/result_type = option["result"]
		var/tool_name = option["tool"] == TOOL_ROLLINGPIN ? "rolling pin" : option["tool"]
		. += span_notice("It can be turned into [option["amount"]] [initial(result_type.name)] with a <b>[tool_name]</b>.")
	if(microwave_result)
		var/obj/item/result_type = microwave_result
		. += span_notice("It can be <b>microwaved</b> into [initial(result_type.name)].")
	if(get_dry_result() && get_dry_result() != type)
		var/obj/item/result_type = dry_result
		. += span_notice("It can be <b>dried</b> into [initial(result_type.name)].")
	if(max_scoops)
		if(length(scoops))
			. += span_notice("It is topped with [english_list(scoops)] ice cream.")
		if(length(scoops) < max_scoops)
			. += span_notice("An ice cream vat could put some ice cream on it.")
	if(foodtypes)
		. += span_notice("It is [lowertext(english_list(bitfield_to_list(foodtypes, FOOD_FLAGS_IC)))].")
	if(chef_made && crafting_complexity)
		. += span_notice("Somebody put some care into making this.")

// ---- Dunking ----

/obj/item/reagent_containers/food/snacks/afterattack(atom/target, mob/user, proximity, params)
	if(proximity && dunk_amount && istype(target, /obj/item/reagent_containers/cup) && target.reagents)
		if(!target.reagents.total_volume)
			balloon_alert(user, "nothing to dunk it in!")
			return
		if(reagents.holder_full())
			balloon_alert(user, "completely soaked!")
			return
		target.reagents.trans_to(src, dunk_amount, no_react = TRUE)
		balloon_alert(user, "dunked")
		target.update_appearance()
		return
	return ..()

// ---- Deep frying ----

/// Changes how this looks and tastes after some time in a deep fryer
/obj/item/reagent_containers/food/snacks/proc/apply_frying(fry_time)
	if(fry_time <= 0 || HAS_TRAIT(src, TRAIT_FOOD_FRIED))
		return
	ADD_TRAIT(src, TRAIT_FOOD_FRIED, "deep_fryer")
	foodtypes |= FRIED
	if(fry_time < FRYING_TIME_FRIED)
		color = "#d6b27a"
		name = "lightly-fried [name]"
		desc += " It's been lightly fried in a deep fryer."
	else if(fry_time < FRYING_TIME_PERFECT)
		color = "#c2925a"
		name = "fried [name]"
		desc += " It's been fried, increasing its tastiness value by [rand(1, 75)]%."
	else if(fry_time < FRYING_TIME_BURNT)
		color = "#a06a38"
		name = "deep-fried [name]"
		desc += " Deep-fried to perfection."
		crafting_complexity = max(crafting_complexity, FOOD_COMPLEXITY_1)
	else
		color = "#40302a"
		name = "the physical manifestation of the very concept of fried foods"
		desc = "A heavily-fried... something. Who can tell anymore?"
		crafting_complexity = FOOD_COMPLEXITY_0

// ---- Ice cream ----

/obj/item/reagent_containers/food/snacks/update_overlays()
	. = ..()
	for(var/i in 1 to length(scoop_colors))
		var/mutable_appearance/scoop = mutable_appearance('ntf_modular/icons/obj/service/kitchen.dmi', "icecream_custom")
		scoop.color = scoop_colors[i]
		scoop.appearance_flags |= RESET_COLOR
		scoop.pixel_x = scoop_x
		scoop.pixel_y = scoop_y + (i - 1) * 4
		. += scoop

// ---- Eating ----

/obj/item/reagent_containers/food/snacks/On_Consume(mob/consumer, mob/feeder)
	if(bitecount == 1 && ishuman(consumer))
		var/mob/living/carbon/human/eater = consumer
		eater.react_to_food(src)
	return ..()

/datum/species
	/// Kinds of food this species enjoys
	var/liked_food = NONE
	/// Kinds of food this species does not enjoy
	var/disliked_food = GROSS|RAW|CLOTH|BUGS|GORE

/datum/species/human
	liked_food = JUNKFOOD|FRIED

/datum/species/lizard
	liked_food = MEAT|SEAFOOD|NUTS|BUGS|GORE|RAW
	disliked_food = GRAIN|DAIRY|CLOTH|GROSS

/datum/species/moth
	liked_food = VEGETABLES|DAIRY|CLOTH
	disliked_food = FRUIT|GROSS|BUGS|GORE|MEAT|RAW|SEAFOOD

/datum/species/tajaran
	liked_food = DAIRY|SEAFOOD|MEAT
	disliked_food = GROSS|CLOTH|SUGAR

/datum/species/vulpkanin
	liked_food = MEAT|RAW|GORE
	disliked_food = GROSS|CLOTH|VEGETABLES

/datum/species/akula
	liked_food = SEAFOOD|RAW|MEAT
	disliked_food = GROSS|CLOTH|DAIRY

/// Reacts to the first bite of something, depending on who made it and whether we like that sort of thing
/mob/living/carbon/human/proc/react_to_food(obj/item/reagent_containers/food/snacks/meal)
	if(!meal.foodtypes || !species)
		return
	if(meal.foodtypes & species.disliked_food)
		to_chat(src, span_notice("That didn't taste very good..."))
		return
	var/quality = meal.chef_made ? meal.crafting_complexity : 0
	if(meal.foodtypes & species.liked_food)
		if(quality)
			quality++
		to_chat(src, span_notice("You love this taste!"))
	if(quality <= 0)
		return
	apply_status_effect(/datum/status_effect/good_meal, min(quality, FOOD_COMPLEXITY_5))

/// Small bonus for eating a home cooked meal: you get your breath back a little faster
/datum/status_effect/good_meal
	id = "good_meal"
	status_type = STATUS_EFFECT_REPLACE
	alert_type = /atom/movable/screen/alert/status_effect/good_meal
	/// From 1 to 5
	var/quality = 1

/datum/status_effect/good_meal/on_creation(mob/living/new_owner, new_quality = 1)
	quality = new_quality
	duration = (1 + quality) MINUTES
	return ..()

/datum/status_effect/good_meal/on_apply()
	owner.add_stamina_regen_modifier("good_meal", quality * 0.03)
	var/list/words = list("nice", "good", "very good", "fantastic", "amazing")
	to_chat(owner, span_nicegreen("That's a [words[quality]] meal!"))
	return TRUE

/datum/status_effect/good_meal/on_remove()
	owner.remove_stamina_regen_modifier("good_meal")

/atom/movable/screen/alert/status_effect/good_meal
	name = "Good Meal"
	desc = "Somebody cooked you a proper meal. You catch your breath a little faster."
	icon_state = "template"
