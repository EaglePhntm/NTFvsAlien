/// Something the biogenerator can make
/datum/biogenerator_product
	var/name
	/// How much biomass one of it takes
	var/cost = 1
	/// What item it makes...
	var/item_type
	/// ...or which reagent it puts in the container, ten units at a time
	var/reagent_type

/datum/biogenerator_product/New(name, cost, result)
	src.name = name
	src.cost = cost
	if(ispath(result, /datum/reagent))
		reagent_type = result
	else
		item_type = result

/// Turns plants into biomass, and biomass into useful things
/obj/machinery/biogenerator
	desc = "Converts plants into biomass, which can be used to construct useful items and ingredients."
	icon_state = "biogen-empty"
	active_power_usage = 400
	/// How much biomass is stored
	var/biomass = 0
	var/max_biomass = 1000
	/// Is it busy?
	var/working = FALSE
	/// What reagents are poured into
	var/obj/item/reagent_containers/container
	/// Everything this makes, name = datum
	var/static/list/products

/obj/machinery/biogenerator/Initialize(mapload)
	. = ..()
	if(!products)
		products = list()
		for(var/list/entry AS in list(
			list("Milk (10u)", 4, /datum/reagent/consumable/milk),
			list("Soy milk (10u)", 4, /datum/reagent/consumable/soymilk),
			list("Cream (10u)", 6, /datum/reagent/consumable/cream),
			list("Flour (10u)", 6, /datum/reagent/consumable/flour),
			list("Cornmeal (10u)", 6, /datum/reagent/consumable/cornmeal),
			list("Rice (10u)", 6, /datum/reagent/consumable/rice),
			list("Sugar (10u)", 6, /datum/reagent/consumable/sugar),
			list("Black pepper (10u)", 6, /datum/reagent/consumable/blackpepper),
			list("Universal enzyme (10u)", 6, /datum/reagent/consumable/enzyme),
			list("Vegetable oil (10u)", 6, /datum/reagent/consumable/nutriment/fat/oil),
			list("Ethanol (10u)", 6, /datum/reagent/consumable/ethanol),
			list("E-Z nutrient (10u)", 2, /datum/reagent/toxin/fertilizer/eznutrient),
			list("Left 4 Zed (10u)", 3, /datum/reagent/toxin/fertilizer/left4zed),
			list("Robust harvest (10u)", 3, /datum/reagent/toxin/fertilizer/robustharvest),
			list("Enduro grow (10u)", 3, /datum/reagent/toxin/fertilizer/endurogrow),
			list("Liquid earthquake (10u)", 3, /datum/reagent/toxin/fertilizer/liquidearthquake),
			list("Plant-B-Gone (10u)", 4, /datum/reagent/toxin/plantbgone),
			list("Pest killer (10u)", 4, /datum/reagent/diethylamine),
			list("Monkey cube", 50, /obj/item/food/monkeycube),
			list("Candle", 3, /obj/item/tool/candle),
			list("Egg", 8, /obj/item/reagent_containers/food/snacks/egg),
			list("Slab of synthetic meat", 20, /obj/item/reagent_containers/food/snacks/meat/syntiflesh),
			list("Seaweed sheet", 5, /obj/item/food/seaweedsheet),
			list("Sheet of cloth", 15, /obj/item/stack/sheet/cloth),
			list("Sheet of leather", 30, /obj/item/stack/sheet/leather),
			list("Sheet of cardboard", 8, /obj/item/stack/sheet/cardboard),
			list("Paper", 2, /obj/item/paper),
		))
			products[entry[1]] = new /datum/biogenerator_product(entry[1], entry[2], entry[3])
	update_appearance(UPDATE_ICON)

/obj/machinery/biogenerator/Destroy()
	container?.forceMove(drop_location())
	return ..()

/obj/machinery/biogenerator/update_icon_state()
	if(working)
		icon_state = "biogen-work"
	else
		icon_state = container ? "biogen-stand" : "biogen-empty"
	return ..()

/obj/machinery/biogenerator/examine(mob/user)
	. = ..()
	. += span_notice("It holds [round(biomass)] of [max_biomass] biomass. Put in fresh plants, or a whole plant bag, to add more.")
	if(container)
		. += span_notice("[container] is attached to it. <b>Right click</b> with an empty hand to take it.")
	else
		. += span_notice("Attach an open container to make liquids and powders.")

/obj/machinery/biogenerator/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == container)
		container = null
		if(!QDELETED(src))
			update_appearance(UPDATE_ICON)

/// How much biomass a plant gives, 0 if it can't be used
/obj/machinery/biogenerator/proc/get_biomass(obj/item/thing)
	if(!istype(thing, /obj/item/reagent_containers/food/snacks/grown) && !istype(thing, /obj/item/grown))
		return 0
	return 5 + (thing.reagents?.get_reagent_amount(/datum/reagent/consumable/nutriment) || 0) * 2

/obj/machinery/biogenerator/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/storage/bag/plants))
		if(!is_operational())
			balloon_alert(user, "no power!")
			return TRUE
		var/added = 0
		for(var/obj/item/thing in I)
			var/amount = get_biomass(thing)
			if(!amount || biomass >= max_biomass || !I.storage_datum.remove_from_storage(thing, src, user))
				continue
			biomass = min(biomass + amount, max_biomass)
			qdel(thing)
			added++
		balloon_alert(user, "[added] plant\s ground up")
		if(added)
			playsound(src, 'sound/machines/blender.ogg', 25, TRUE)
		return TRUE
	var/amount = get_biomass(I)
	if(amount)
		if(!is_operational())
			balloon_alert(user, "no power!")
			return TRUE
		if(biomass >= max_biomass)
			balloon_alert(user, "full!")
			return TRUE
		if(!user.temporarilyRemoveItemFromInventory(I))
			return TRUE
		biomass = min(biomass + amount, max_biomass)
		playsound(src, 'sound/machines/blender.ogg', 25, TRUE)
		balloon_alert(user, "[round(biomass)] biomass")
		qdel(I)
		return TRUE
	if(istype(I, /obj/item/reagent_containers) && I.is_open_container())
		if(container)
			balloon_alert(user, "already has a container!")
			return TRUE
		if(user.transferItemToLoc(I, src))
			container = I
			balloon_alert(user, "attached")
			update_appearance(UPDATE_ICON)
		return TRUE
	return ..()

/obj/machinery/biogenerator/attack_hand_alternate(mob/living/user)
	. = ..()
	if(. || !container)
		return
	var/obj/item/removed = container
	removed.forceMove(drop_location())
	user.put_in_hands(removed)
	return TRUE

/obj/machinery/biogenerator/interact(mob/user)
	. = ..()
	if(.)
		return
	if(working)
		balloon_alert(user, "busy!")
		return TRUE
	var/list/choices = list()
	for(var/product_name in products)
		var/datum/biogenerator_product/product = products[product_name]
		choices["[product_name] - [product.cost] biomass"] = product
	var/choice = tgui_input_list(user, "What do you want to make? It holds [round(biomass)] biomass.", "Biogenerator", choices)
	if(!choice || QDELETED(src) || !user.Adjacent(src) || user.incapacitated())
		return TRUE
	make_product(choices[choice], user)
	return TRUE

/obj/machinery/biogenerator/proc/make_product(datum/biogenerator_product/product, mob/user)
	if(working || !is_operational())
		return
	if(biomass < product.cost)
		balloon_alert(user, "not enough biomass!")
		return
	if(product.reagent_type)
		if(!container)
			balloon_alert(user, "no container!")
			return
		if(container.reagents.holder_full())
			balloon_alert(user, "container full!")
			return
	biomass -= product.cost
	working = TRUE
	use_power(active_power_usage)
	playsound(src, 'sound/machines/blender.ogg', 25, TRUE)
	update_appearance(UPDATE_ICON)
	addtimer(CALLBACK(src, PROC_REF(finish_product), product), 2 SECONDS)

/obj/machinery/biogenerator/proc/finish_product(datum/biogenerator_product/product)
	working = FALSE
	update_appearance(UPDATE_ICON)
	if(product.item_type)
		new product.item_type(drop_location())
	else if(container)
		container.reagents.add_reagent(product.reagent_type, 10)
	else
		biomass += product.cost
