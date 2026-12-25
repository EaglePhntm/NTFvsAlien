/// This component lets an item be baked in an oven
/datum/component/bakeable
	dupe_mode = COMPONENT_DUPE_UNIQUE_PASSARGS // So you can change bake results with various cookstuffs
	/// Result atom type of baking this object
	var/atom/bake_result
	/// Amount of time required to bake the food
	var/required_bake_time = 2 MINUTES
	/// Is this a positive bake result?
	var/positive_result = TRUE
	/// Time spent baking so far
	var/current_bake_time = 0
	/// Did somebody put this in the oven?
	var/made_by_somebody = FALSE
	/// Reagents that should be added to the result
	var/list/added_reagents

/datum/component/bakeable/Initialize(bake_result, required_bake_time, positive_result, use_large_steam_sprite, list/added_reagents)
	. = ..()
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	src.bake_result = bake_result
	src.required_bake_time = required_bake_time
	src.positive_result = positive_result
	src.added_reagents = added_reagents

/datum/component/bakeable/InheritComponent(datum/component/bakeable/new_comp, original, bake_result, required_bake_time, positive_result, use_large_steam_sprite)
	if(!original)
		return
	if(bake_result)
		src.bake_result = bake_result
	if(required_bake_time)
		src.required_bake_time = required_bake_time
	if(positive_result)
		src.positive_result = positive_result

/datum/component/bakeable/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ITEM_OVEN_PLACED_IN, PROC_REF(on_baking_start))
	RegisterSignal(parent, COMSIG_ITEM_OVEN_PROCESS, PROC_REF(on_bake))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/bakeable/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_ITEM_OVEN_PLACED_IN, COMSIG_ITEM_OVEN_PROCESS, COMSIG_ATOM_EXAMINE))

/datum/component/bakeable/proc/on_baking_start(datum/source, atom/used_oven, mob/baker)
	SIGNAL_HANDLER
	made_by_somebody = !!baker

/// Ran every time an item is baked by something
/datum/component/bakeable/proc/on_bake(datum/source, atom/used_oven, seconds = 2)
	SIGNAL_HANDLER
	. = COMPONENT_HANDLED_BAKING | (positive_result ? COMPONENT_BAKING_GOOD_RESULT : COMPONENT_BAKING_BAD_RESULT)
	current_bake_time += seconds SECONDS
	if(current_bake_time >= required_bake_time)
		finish_baking(used_oven)

/// Ran when an object finished baking
/datum/component/bakeable/proc/finish_baking(atom/used_oven)
	var/obj/item/original = parent
	var/obj/item/plate/tray = original.loc
	var/obj/item/baked = new bake_result(tray)
	if(istype(original, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/original_food = original
		original_food.become_cooked(baked, made_by_somebody, added_reagents)
	if(istype(tray))
		tray.add_to_plate(baked, original.pixel_x, original.pixel_y + original.pixel_z)
	if(positive_result)
		used_oven.visible_message(span_notice("You smell something great coming from [used_oven]."))
	else
		used_oven.visible_message(span_warning("You smell a burnt smell coming from [used_oven]."))
	qdel(original)

/datum/component/bakeable/proc/on_examine(atom/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(!current_bake_time)
		if(positive_result)
			examine_list += span_notice("[parent] can be <b>baked</b> into \a [initial(bake_result.name)].")
		return
	if(!positive_result)
		examine_list += span_danger("[parent] should probably not be put in the oven.")
	else if(current_bake_time <= required_bake_time * 0.75)
		examine_list += span_notice("[parent] probably needs to be baked a bit longer!")
	else
		examine_list += span_notice("[parent] seems to be almost finished baking!")

// ---- Grilling already existed here. This makes the cooked food keep what was in the raw food. ----

/datum/component/grillable
	/// Reagents that should be added to the result
	var/list/added_reagents

/datum/component/grillable/Initialize(cook_result, required_cook_time, positive_result, use_large_steam_sprite, list/added_reagents)
	. = ..()
	src.added_reagents = added_reagents

/datum/component/grillable/FinishGrilling(atom/grill_source)
	var/obj/item/original = parent
	var/obj/item/grilled = new cook_result(original.loc)
	grilled.pixel_x = original.pixel_x
	grilled.pixel_y = original.pixel_y
	if(istype(original, /obj/item/reagent_containers/food/snacks))
		var/obj/item/reagent_containers/food/snacks/original_food = original
		original_food.become_cooked(grilled, TRUE, added_reagents)
	grill_source.visible_message("<span class='[positive_result ? "notice" : "warning"]'>[parent] turns into \a [grilled]!</span>")
	SEND_SIGNAL(parent, COMSIG_GRILL_COMPLETED, grilled)
	currently_grilling = FALSE
	qdel(parent)
