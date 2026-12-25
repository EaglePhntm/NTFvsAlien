// What the kitchen machines we already had learn from the cooking port. Everything they could do before still works.

// ---- Griddle ----

/obj/machinery/griddle/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/storage/kitchen_tray))
		var/added = 0
		for(var/obj/item/reagent_containers/food/snacks/thing in I)
			if(length(griddled_objects) >= max_items)
				break
			if(!I.storage_datum.remove_from_storage(thing, src, user))
				continue
			place_food(thing, rand(-10, 10), rand(-8, 8))
			added++
		balloon_alert(user, "[added] item\s placed")
		return TRUE
	if(istype(I, /obj/item/reagent_containers/food/snacks/egg))
		if(length(griddled_objects) >= max_items)
			balloon_alert(user, "full!")
			return TRUE
		var/obj/item/food/rawegg/cracked = new(src)
		place_food(cracked, rand(-10, 10), rand(-8, 8))
		playsound(src, 'sound/effects/splat.ogg', 25, TRUE)
		to_chat(user, span_notice("You crack [I] onto [src]."))
		qdel(I)
		return TRUE
	if(istype(I, /obj/item/reagent_containers) && I.is_open_container())
		if(I.reagents.get_reagent_amount(/datum/reagent/consumable/pancakebatter) < 5)
			balloon_alert(user, "needs pancake batter!")
			return TRUE
		if(length(griddled_objects) >= max_items)
			balloon_alert(user, "full!")
			return TRUE
		I.reagents.remove_reagent(/datum/reagent/consumable/pancakebatter, 5)
		var/obj/item/food/pancakes/raw/batter = new(src)
		place_food(batter, rand(-10, 10), rand(-8, 8))
		to_chat(user, span_notice("You pour some batter onto [src]."))
		return TRUE
	var/obj/item/reagent_containers/food/snacks/food = I
	if(istype(food))
		food.prepare_cooking()
		if(!food.GetComponent(/datum/component/grillable))
			food.make_grillable()
	return ..()

/// Puts food on the griddle without somebody clicking on a specific spot
/obj/machinery/griddle/proc/place_food(obj/item/reagent_containers/food/snacks/food, x_offset, y_offset)
	food.prepare_cooking()
	food.pixel_x = x_offset
	food.pixel_y = y_offset
	AddToGrill(food)
	update_icon()

// ---- Grill ----

/obj/machinery/grill/attackby(obj/item/I, mob/user, params)
	var/obj/item/reagent_containers/food/snacks/food = I
	if(istype(food))
		food.prepare_cooking()
		// Food that has nothing to turn into gets grill marks here, it does not burn like on a griddle
		var/datum/component/grillable/cooking = food.GetComponent(/datum/component/grillable)
		if(cooking && !cooking.positive_result)
			qdel(cooking)
	return ..()

// ---- Microwave ----

/obj/machinery/microwave/attackby(obj/item/I, mob/user, params)
	if(broken || dirty == 100 || operating || user.a_intent == INTENT_HARM)
		return ..()
	var/obj/item/reagent_containers/food/snacks/food = I
	if(istype(food) && !is_type_in_list(food, acceptable_items))
		food.prepare_cooking()
		if(food.microwave_result)
			if(length(contents) >= max(max_n_of_items, 6))
				balloon_alert(user, "it's full!")
				return TRUE
			if(user.transferItemToLoc(food, src))
				balloon_alert(user, "added")
			return TRUE
	return ..()

/obj/machinery/microwave/cook()
	if((machine_stat & (NOPOWER|BROKEN)) || operating)
		return
	var/list/to_heat = list()
	for(var/obj/item/thing in contents)
		var/obj/item/reagent_containers/food/snacks/food = thing
		if(!istype(food))
			return ..()
		food.prepare_cooking()
		if(!food.microwave_result)
			return ..()
		to_heat += food
	if(!length(to_heat) || reagents.total_volume)
		return ..()
	var/datum/recipe/old_recipe = select_recipe(available_recipes, src)
	if(old_recipe && !istype(old_recipe, /datum/recipe/donkpocket/warm)) // That one forgets the flavour
		return ..()
	start()
	if(!wzhzhzh(6))
		abort()
		return
	for(var/obj/item/reagent_containers/food/snacks/food AS in to_heat)
		if(QDELETED(food) || food.loc != src)
			continue
		var/obj/item/heated = new food.microwave_result(loc)
		food.become_cooked(heated)
		qdel(food)
	stop()

// ---- Food processor ----

/datum/food_processor_process
	/// How many of the output this gives
	var/multiplier = 1

/datum/food_processor_process/process(loc, what)
	var/obj/item/reagent_containers/food/snacks/raw = what
	if(output && loc)
		for(var/i in 1 to multiplier)
			var/obj/item/made = new output(loc)
			made.pixel_x = rand(-6, 6)
			made.pixel_y = rand(-6, 6)
			var/obj/item/reagent_containers/food/snacks/food = made
			if(!istype(food) || !istype(raw) || !raw.reagents?.total_volume || !food.reagents)
				continue
			food.chef_made = TRUE
			food.reagents.clear_reagents()
			var/share = raw.reagents.total_volume / (multiplier - i + 1)
			food.reagents.maximum_volume = max(food.reagents.maximum_volume, share)
			raw.reagents.trans_to(food, share, no_react = TRUE)
			food.refresh_taste()
	if(what)
		qdel(what)

/// Picks the recipe that fits best, so that sweet potatoes are not treated like any other potato
/obj/machinery/processor/select_recipe(X)
	var/static/list/recipes
	if(!recipes)
		recipes = list()
		for(var/recipe_type in subtypesof(/datum/food_processor_process))
			recipes += new recipe_type()
	var/datum/food_processor_process/best
	for(var/datum/food_processor_process/recipe AS in recipes)
		if(istype(X, recipe.input) && (!best || ispath(recipe.input, best.input)))
			best = recipe
	return best || 0

/datum/food_processor_process/cutlet
	input = /obj/item/reagent_containers/food/snacks/cutlet
	output = /obj/item/reagent_containers/food/snacks/rawmeatball

/datum/food_processor_process/meat
	multiplier = 3

/datum/food_processor_process/meat/chicken
	input = /obj/item/food/meat/slab/chicken
	output = /obj/item/food/raw_meatball/chicken

/datum/food_processor_process/doughslice
	input = /obj/item/reagent_containers/food/snacks/doughslice
	output = /obj/item/reagent_containers/food/snacks/pizzapasta/raw

/datum/food_processor_process/potatowedges
	input = /obj/item/food/grown/potato/wedges
	output = /obj/item/reagent_containers/food/snacks/fries

/datum/food_processor_process/sweet_potato
	input = /obj/item/food/grown/potato/sweet
	output = /obj/item/food/tatortot

/datum/food_processor_process/rawsticks
	input = /obj/item/reagent_containers/food/snacks/rawsticks
	output = /obj/item/food/tatortot

/datum/food_processor_process/parsnip
	input = /obj/item/food/grown/parsnip
	output = /obj/item/food/roastparsnip

/datum/food_processor_process/cornchips
	input = /obj/item/reagent_containers/food/snacks/tortilla
	output = /obj/item/food/cornchips

/datum/food_processor_process/tempeh
	input = /obj/item/food/tempehstarter
	output = /obj/item/food/tempeh
	multiplier = 2

/datum/food_processor_process/spidereggs
	input = /obj/item/food/spidereggs
	output = /obj/item/food/spidereggs/processed

/datum/food_processor_process/canned_ink
	input = /obj/item/food/ink_sac
	output = /obj/item/food/canned/squid_ink

/datum/food_processor_process/bacon
	input = /obj/item/food/meat/rawcutlet
	output = /obj/item/food/meat/rawbacon

/datum/food_processor_process/rawcutlet
	input = /obj/item/reagent_containers/food/snacks/rawcutlet
	output = /obj/item/food/meat/rawbacon

/datum/food_processor_process/towercap
	input = /obj/item/grown/log
	output = /obj/item/popsicle_stick
	multiplier = 3

// Every kind of meat makes its own meatballs

/datum/food_processor_process/meat/human
	input = /obj/item/reagent_containers/food/snacks/meat/human
	output = /obj/item/food/raw_meatball/human

/datum/food_processor_process/meat/corgi
	input = /obj/item/reagent_containers/food/snacks/meat/corgi
	output = /obj/item/food/raw_meatball/corgi

/datum/food_processor_process/meat/xeno
	input = /obj/item/reagent_containers/food/snacks/meat/xeno
	output = /obj/item/food/raw_meatball/xeno

/datum/food_processor_process/meat/bear
	input = /obj/item/reagent_containers/food/snacks/bearmeat
	output = /obj/item/food/raw_meatball/bear

/datum/food_processor_process/cutlet/human
	input = /obj/item/food/meat/cutlet/plain/human
	output = /obj/item/food/raw_meatball/human

/datum/food_processor_process/cutlet/xeno
	input = /obj/item/food/meat/cutlet/xeno
	output = /obj/item/food/raw_meatball/xeno

/datum/food_processor_process/cutlet/bear
	input = /obj/item/food/meat/cutlet/bear
	output = /obj/item/food/raw_meatball/bear

/datum/food_processor_process/cutlet/chicken
	input = /obj/item/food/meat/cutlet/chicken
	output = /obj/item/food/raw_meatball/chicken

/datum/food_processor_process/fishmeat
	input = /obj/item/reagent_containers/food/snacks/carpmeat
	output = /obj/item/food/fishmeat

// ---- Grinder ----

/// Can the grinder handle food by itself right now?
/obj/machinery/reagentgrinder/proc/can_process_food()
	power_change()
	return !(machine_stat & (NOPOWER|BROKEN)) && beaker && beaker.reagents.total_volume < beaker.reagents.maximum_volume

/obj/machinery/reagentgrinder/grind()
	if(!can_process_food())
		return
	for(var/obj/item/reagent_containers/food/snacks/food in holdingitems)
		var/list/results = food.grind_results()
		if(!length(results) || length(get_allowed_snack_by_id(food)))
			continue
		var/nutriment = food.reagents.get_reagent_amount(/datum/reagent/consumable/nutriment)
		for(var/reagent in results)
			var/amount = results[reagent] || nutriment
			beaker.reagents.add_reagent(reagent, amount)
		food.reagents.del_reagent(/datum/reagent/consumable/nutriment)
		food.reagents.trans_to(beaker, food.reagents.total_volume)
		remove_object(food)
	return ..()

/obj/machinery/reagentgrinder/juice()
	if(!can_process_food())
		return
	var/list/cannot_juice = list()
	for(var/obj/item/reagent_containers/food/snacks/food in holdingitems)
		if(get_allowed_juice_by_id(food))
			continue
		var/juice_type = food.juice_typepath()
		if(!juice_type)
			cannot_juice += food
			continue
		beaker.reagents.add_reagent(juice_type, max(get_juice_amount(food), food.reagents.get_reagent_amount(/datum/reagent/consumable/nutriment)))
		remove_object(food)
	// The original stops at the first thing it can't juice, so keep those out of its way
	holdingitems -= cannot_juice
	. = ..()
	holdingitems += cannot_juice

/// Churns milk into butter, beats egg yolk into mayonnaise and whips cream
/obj/machinery/reagentgrinder/proc/mix()
	power_change()
	if((machine_stat & (NOPOWER|BROKEN)) || !beaker || operating)
		return
	operate_for(5 SECONDS, juicing = TRUE)
	var/butter = round(beaker.reagents.get_reagent_amount(/datum/reagent/consumable/milk) / MILK_TO_BUTTER_COEFF)
	beaker.reagents.remove_reagent(/datum/reagent/consumable/milk, butter * MILK_TO_BUTTER_COEFF)
	for(var/i in 1 to butter)
		var/obj/item/food/butter/churned = new(drop_location())
		churned.chef_made = TRUE
	var/yolk = beaker.reagents.get_reagent_amount(/datum/reagent/consumable/eggyolk)
	if(yolk)
		beaker.reagents.remove_reagent(/datum/reagent/consumable/eggyolk, yolk)
		beaker.reagents.add_reagent(/datum/reagent/consumable/mayonnaise, yolk)
	var/cream = beaker.reagents.get_reagent_amount(/datum/reagent/consumable/cream)
	if(cream)
		beaker.reagents.remove_reagent(/datum/reagent/consumable/cream, cream)
		beaker.reagents.add_reagent(/datum/reagent/consumable/whipped_cream, cream)

/obj/item/reagent_containers/food/snacks/grown/wheat/grind_results()
	return list(/datum/reagent/consumable/flour = 10)

// ---- Built from circuit boards ----

// These treat everything inside of them as food, so the parts they are built from are kept somewhere else
/obj/machinery/microwave/on_construction()
	. = ..()
	put_away_parts()

/obj/machinery/microwave/Destroy()
	QDEL_LIST_NULL(component_parts)
	return ..()

/obj/machinery/processor/on_construction()
	. = ..()
	put_away_parts()

/obj/machinery/processor/Destroy()
	QDEL_LIST_NULL(component_parts)
	return ..()

/// Moves the parts this was built from out of its contents. Taking it apart still gives them back.
/obj/machinery/proc/put_away_parts()
	for(var/obj/item/part AS in component_parts)
		part.moveToNullspace()
