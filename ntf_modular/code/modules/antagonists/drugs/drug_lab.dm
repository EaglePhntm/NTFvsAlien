/// The most pills one press run makes.
#define MAX_PILLS_PER_RUN 12

/*
 * A drug lab that fits in one bag. Every tool works in your hand or on a table:
 * put a beaker in, then use the tool. Click it with an empty hand to take the beaker out.
 */
/obj/item/drug_tool
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	w_class = WEIGHT_CLASS_SMALL
	var/obj/item/reagent_containers/container
	var/busy = FALSE

/obj/item/drug_tool/Destroy()
	QDEL_NULL(container)
	return ..()

/obj/item/drug_tool/examine(mob/user)
	. = ..()
	if(!container)
		. += span_notice("It needs a beaker.")
		return
	. += span_notice("It holds \a [container]. Alt-click to take it out.")
	for(var/datum/reagent/contained AS in container.reagents.reagent_list)
		. += span_notice("- [round(contained.volume, 0.1)] units of [contained.name]")

/obj/item/drug_tool/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/reagent_containers/glass) && I.is_open_container())
		if(container)
			balloon_alert(user, "already has a beaker!")
			return TRUE
		if(!user.transferItemToLoc(I, src))
			return TRUE
		container = I
		balloon_alert(user, "beaker in")
		update_appearance()
		return TRUE
	return ..()

/obj/item/drug_tool/AltClick(mob/user)
	if(!container || !user.Adjacent(src) || user.incapacitated())
		return ..()
	if(busy)
		balloon_alert(user, "still working!")
		return
	take_container(user)

/obj/item/drug_tool/proc/take_container(mob/user)
	var/obj/item/taken = container
	container = null
	taken.forceMove(get_turf(user))
	user.put_in_hands(taken)
	update_appearance()

/// Lying on a table, it can be used without picking it up.
/obj/item/drug_tool/attack_hand_alternate(mob/living/user)
	operate(user)
	return TRUE

/obj/item/drug_tool/attack_self(mob/user)
	. = ..()
	operate(user)

/obj/item/drug_tool/update_overlays()
	. = ..()
	if(container)
		. += "beaker_in"

/obj/item/drug_tool/proc/operate(mob/living/user)
	if(busy)
		balloon_alert(user, "still working!")
		return FALSE
	if(!container)
		balloon_alert(user, "needs a beaker!")
		return FALSE
	busy = TRUE
	work(user)
	busy = FALSE
	return TRUE

/obj/item/drug_tool/proc/work(mob/living/user)
	return

// ---- Grinder ----

/obj/item/drug_tool/grinder
	name = "hand grinder"
	desc = "A coffee grinder that will never grind coffee again. Put plants in and turn the handle: what comes out runs into the beaker."
	icon_state = "grinder"

/obj/item/drug_tool/grinder/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/drug_ingredient))
		return ..()
	if(length(contents) - (container ? 1 : 0) >= 6)
		balloon_alert(user, "full!")
		return TRUE
	if(user.transferItemToLoc(I, src))
		balloon_alert(user, "in the hopper")
	return TRUE

/obj/item/drug_tool/grinder/examine(mob/user)
	. = ..()
	for(var/obj/item/drug_ingredient/plant in contents)
		. += span_notice("There is \a [plant] in the hopper.")

/obj/item/drug_tool/grinder/Destroy()
	for(var/obj/item/drug_ingredient/plant in contents)
		qdel(plant)
	return ..()

/obj/item/drug_tool/grinder/work(mob/living/user)
	if(!(locate(/obj/item/drug_ingredient) in contents))
		balloon_alert(user, "nothing in the hopper!")
		return
	for(var/obj/item/drug_ingredient/plant in contents)
		if(container.reagents.maximum_volume - container.reagents.total_volume < plant.ground_amount)
			balloon_alert(user, "beaker is full!")
			return
		playsound(src, 'sound/machines/blender.ogg', 15, TRUE)
		if(!do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_GENERIC) || !container || plant.loc != src)
			return
		container.reagents.add_reagent(plant.ground_reagent, plant.ground_amount)
		qdel(plant)
	balloon_alert(user, "ground")

// ---- Still and burner ----

/obj/item/drug_tool/cooker
	/// Which recipes it can do.
	var/tool_kind
	var/cook_time = 8 SECONDS
	var/cook_sound = 'sound/effects/bubbles.ogg'

/obj/item/drug_tool/cooker/still
	name = "pocket still"
	desc = "Two flasks and a coil that fold up into a tin. It separates things that belong together, and the other way round."
	icon_state = "still"
	tool_kind = DRUG_TOOL_STILL

/obj/item/drug_tool/cooker/burner
	name = "spirit burner"
	desc = "A little burner under a wire stand. Warms a beaker slowly and evenly."
	icon_state = "burner"
	tool_kind = DRUG_TOOL_BURNER

/obj/item/drug_tool/cooker/work(mob/living/user)
	var/datum/drug_recipe/recipe = find_recipe()
	if(!container.reagents.total_volume)
		balloon_alert(user, "beaker is empty!")
		return
	playsound(src, cook_sound, 25, TRUE)
	if(!do_after(user, cook_time, NONE, src, BUSY_ICON_GENERIC) || !container)
		return
	if(!recipe || recipe != find_recipe())
		// The wrong things together, or the wrong tool.
		container.reagents.clear_reagents()
		container.reagents.add_reagent(/datum/reagent/toxin, 5)
		balloon_alert(user, "ruined!")
		to_chat(user, span_warning("It turns black and stinks. That wasn't in the notebook."))
		return
	recipe.cook(container.reagents)
	var/datum/reagent/result = recipe.result
	balloon_alert(user, "[LOWER_TEXT(initial(result.name))]")
	to_chat(user, span_notice("You end up with [initial(result.name)]."))
	var/datum/antagonist/colony/drug_dealer/dealer = user.mind?.has_antag_datum(/datum/antagonist/colony/drug_dealer)
	if(dealer && recipe.result == /datum/reagent/street/product/comet)
		var/datum/objective/colony/master_batch/goal = locate() in dealer.objectives
		goal?.add_progress()

/obj/item/drug_tool/cooker/proc/find_recipe()
	for(var/datum/drug_recipe/recipe AS in get_drug_recipes())
		if(recipe.tool == tool_kind && recipe.is_pure(container.reagents) && recipe.count_batches(container.reagents) >= 1)
			return recipe
	return null

// ---- Pill press ----

/obj/item/drug_tool/pill_press
	name = "pill press"
	desc = "A lever, a die and a lot of pressure. Turns whatever is in the beaker into pills. Put a pill box on it and they go straight in."
	icon_state = "pill_press"
	var/obj/item/storage/pill_bottle/box

/obj/item/drug_tool/pill_press/Destroy()
	QDEL_NULL(box)
	return ..()

/obj/item/drug_tool/pill_press/examine(mob/user)
	. = ..()
	if(box)
		. += span_notice("\A [box] is waiting for the pills.")

/obj/item/drug_tool/pill_press/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/storage/pill_bottle))
		return ..()
	if(box)
		balloon_alert(user, "already has a box!")
		return TRUE
	if(user.transferItemToLoc(I, src))
		box = I
		balloon_alert(user, "box in")
	return TRUE

/obj/item/drug_tool/pill_press/AltClick(mob/user)
	if(box && !busy && user.Adjacent(src) && !user.incapacitated())
		var/obj/item/taken = box
		box = null
		taken.forceMove(get_turf(user))
		user.put_in_hands(taken)
		return
	return ..()

/obj/item/drug_tool/pill_press/work(mob/living/user)
	if(!container.reagents.total_volume)
		balloon_alert(user, "beaker is empty!")
		return
	var/size = tgui_input_number(user, "Units in each pill", "Pill press", 5, 15, 1)
	if(!size || !container?.reagents.total_volume || user.incapacitated() || !user.Adjacent(src))
		return
	var/label = tgui_input_text(user, "What do you call them?", "Pill press", "pill", MAX_NAME_LEN) || "pill"
	if(!container?.reagents.total_volume || user.incapacitated() || !user.Adjacent(src))
		return
	var/amount = clamp(CEILING(container.reagents.total_volume / size, 1), 1, MAX_PILLS_PER_RUN)
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	if(!do_after(user, 1 SECONDS * amount, NONE, src, BUSY_ICON_GENERIC) || !container)
		return
	var/look = "pill[rand(2, 21)]"
	for(var/i in 1 to amount)
		if(!container.reagents.total_volume)
			break
		var/obj/item/reagent_containers/pill/pill = new(get_turf(user))
		pill.name = label
		pill.pill_desc = "A homemade pill."
		pill.icon_state = look
		container.reagents.trans_to(pill, size)
		if(box?.storage_datum.can_be_inserted(pill, user, FALSE))
			box.storage_datum.handle_item_insertion(pill, TRUE, user)
	balloon_alert(user, "[amount] pills")

// ---- The bag, boxes and notebook ----

/obj/item/storage/pill_bottle/unmarked
	name = "unmarked pill box"
	desc = "A flat plastic box for pills, with the label peeled off."
	greyscale_colors = "#444444#888888"

/obj/item/storage/box/field_lab
	name = "canvas kit bag"
	desc = "A rolled-up canvas bag with a lot of small pockets."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "kit_bag"
	w_class = WEIGHT_CLASS_NORMAL
	storage_type = /datum/storage/box/field_lab

/datum/storage/box/field_lab
	storage_slots = null
	max_storage_space = 40
	max_w_class = WEIGHT_CLASS_SMALL
	allow_quick_gather = TRUE
	use_to_pickup = TRUE

/datum/storage/box/field_lab/New(atom/parent)
	. = ..()
	set_holdable(can_hold_list = list(
		/obj/item/drug_tool,
		/obj/item/drug_ingredient,
		/obj/item/drug_notebook,
		/obj/item/reagent_containers,
		/obj/item/storage/pill_bottle,
	))

/obj/item/storage/box/field_lab/PopulateContents()
	new /obj/item/drug_notebook(src)
	new /obj/item/drug_tool/grinder(src)
	new /obj/item/drug_tool/cooker/still(src)
	new /obj/item/drug_tool/cooker/burner(src)
	new /obj/item/drug_tool/pill_press(src)
	for(var/i in 1 to 3)
		new /obj/item/reagent_containers/glass/beaker(src)
	new /obj/item/reagent_containers/dropper(src)
	for(var/i in 1 to 3)
		new /obj/item/storage/pill_bottle/unmarked(src)
	for(var/plant_type in subtypesof(/obj/item/drug_ingredient))
		new plant_type(src)
		new plant_type(src)

/// The guidebook. Written from the recipes and the plants, so it is always right.
/obj/item/drug_notebook
	name = "grease-stained notebook"
	desc = "Somebody's recipes, with drawings of plants in the margins."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "notebook"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/drug_notebook/attack_self(mob/user)
	. = ..()
	var/datum/browser/popup = new(user, "drug_notebook", "Grease-stained notebook", 620, 720)
	popup.set_content(write_pages())
	popup.open()

/obj/item/drug_notebook/proc/write_pages()
	var/list/page = list()
	page += "<h2>How it works</h2>"
	page += "<ol><li>Pick plants, and put them in the <b>grinder</b>. Each gives 10 units into the beaker.</li>"
	page += "<li>Mix in a beaker what a recipe asks for, and nothing else. Cook it in the tool it names. Twice the parts make twice the batch.</li>"
	page += "<li>Put the beaker in the <b>pill press</b>, with a pill box to catch the pills.</li></ol>"
	page += "<p>Every tool: put a beaker in, then use it in your hand, or right-click it on a table. Alt-click takes the beaker out. Anything that isn't in this book turns to poison.</p>"

	page += "<h2>Recipes</h2>"
	for(var/datum/drug_recipe/recipe AS in get_drug_recipes())
		page += "<p>[recipe.describe()]</p>"

	page += "<h2>What goes into what</h2><ul>"
	for(var/datum/drug_recipe/recipe AS in get_drug_recipes())
		if(ispath(recipe.result, /datum/reagent/street/product))
			page += write_tree(recipe.result)
	page += "</ul>"

	page += "<h2>What it does</h2>"
	for(var/product_type in subtypesof(/datum/reagent/street/product))
		var/datum/reagent/street/product/product = product_type
		page += "<p><b>[initial(product.name)]</b>: [initial(product.notes)] Dangerous above [initial(product.overdose_threshold)] units.</p>"

	page += "<h2>Where it grows</h2>"
	var/list/places = list()
	for(var/obj/structure/drug_plant/plant AS in GLOB.drug_plants)
		var/obj/item/drug_ingredient/crop = plant.harvest
		var/datum/reagent/juice = initial(crop.ground_reagent)
		LAZYOR(places["<b>[capitalize(initial(plant.name))]</b>, ground into [initial(juice.name)]"], get_area_name(plant, TRUE))
	for(var/plant_name in places)
		page += "<p>[plant_name]: [english_list(places[plant_name])]. Grows back a few minutes after picking.</p>"
	if(!length(places))
		page += "<p>Nothing grows around here.</p>"
	return page.Join()

/// One product with everything it is made of under it, down to the plants.
/obj/item/drug_notebook/proc/write_tree(reagent_type)
	var/datum/reagent/wanted = reagent_type
	. = "<li>[initial(wanted.name)]"
	for(var/datum/drug_recipe/recipe AS in get_drug_recipes())
		if(recipe.result != reagent_type)
			continue
		. += " <i>([recipe.tool])</i><ul>"
		for(var/ingredient in recipe.ingredients)
			. += write_tree(ingredient)
		. += "</ul>"
	. += "</li>"

#undef MAX_PILLS_PER_RUN
#undef DRUG_TOOL_STILL
#undef DRUG_TOOL_BURNER
