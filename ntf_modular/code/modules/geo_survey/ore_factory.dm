/*
 * Refining ore on a factory line: UNBOXER -> HEATER -> FORMER.
 * Drag a crate of assayed ore onto a bolted down unboxer. It feeds the ore out one at a time, and the
 * former stamps out the same ingots the ore refinery makes.
 */

GLOBAL_LIST_INIT(ore_factory_recipe, list(
	list(STEP_NEXT_MACHINE = FACTORY_MACHINE_HEATER, STEP_ICON_STATE = "uncutplate"),
	list(STEP_NEXT_MACHINE = FACTORY_MACHINE_FORMER, STEP_ICON_STATE = "steelingot"),
))

/obj/item/factory_part/ore
	name = "ore charge"
	desc = "A measured charge of ore. It needs a heater, then a former."
	result = /obj/item/research_product/refined_ingots
	/// The ore this was made from
	var/ore_type = /obj/item/ore/iron
	/// Supply points the finished ingot sells for
	var/ingot_value = 0

/obj/item/factory_part/ore/Initialize(mapload, obj/item/ore/ore)
	. = ..()
	recipe = GLOB.ore_factory_recipe
	if(ore)
		ore_type = ore.type
		ingot_value = round(ore.assay_value * GEO_REFINE_MULTIPLIER)
		name = "[ore.name] charge"

/obj/item/factory_part/ore/advance_stage()
	if(stage >= length(recipe))
		new result(loc, ore_type, 1, ingot_value)
		qdel(src)
		return
	. = ..()
	if(stage == 1) // still looks like the ore it is
		var/obj/item/ore/ore_path = ore_type
		icon = initial(ore_path.icon)
		icon_state = initial(ore_path.icon_state)
	else
		icon = initial(icon)

/obj/machinery/unboxer
	/// Assayed ore waiting to be fed out
	var/list/obj/item/ore/ore_queue

/obj/machinery/unboxer/Destroy()
	for(var/obj/item/ore/ore AS in ore_queue)
		if(!QDELETED(ore))
			ore.forceMove(drop_location())
	ore_queue = null
	return ..()

/obj/machinery/unboxer/examine(mob/user, distance, infix, suffix)
	. = ..()
	. += span_notice("Drag a crate of assayed ore onto it to refine it on a factory line: heater, then former.")

/obj/machinery/unboxer/MouseDrop_T(atom/dropping, mob/user, params)
	if(!istype(dropping, /obj/structure/closet) || !ishuman(user) || !user.Adjacent(src) || !user.Adjacent(dropping) || !dropping.Adjacent(src))
		return ..()
	if(!length(geo_ore_in_crate(dropping)))
		to_chat(user, span_warning("There's no assayed ore in [dropping]."))
		return TRUE
	if(!can_load_ore(user))
		return TRUE
	user.visible_message(span_notice("[user] starts tipping [dropping] into [src]."), span_notice("You start tipping [dropping] into [src]."))
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC) || !dropping.Adjacent(src) || !can_load_ore(user))
		return TRUE
	var/loaded = load_ore(geo_ore_in_crate(dropping))
	playsound(src, 'sound/effects/rocksfalling1.ogg', 30, TRUE)
	to_chat(user, span_notice("You load [loaded] ore\s into [src]."))
	return TRUE

/obj/machinery/unboxer/proc/can_load_ore(mob/user)
	if(!anchored)
		balloon_alert(user, "must be anchored!")
		return FALSE
	if(production_amount_left && !length(ore_queue))
		balloon_alert(user, "filler incompatible!")
		return FALSE
	if(production_amount_left >= max_fill_amount)
		balloon_alert(user, "full!")
		return FALSE
	return TRUE

/// Takes in as much of the ore as fits and starts feeding it out. Returns how many went in.
/obj/machinery/unboxer/proc/load_ore(list/obj/item/ore/ores)
	. = 0
	LAZYINITLIST(ore_queue)
	for(var/obj/item/ore/ore AS in ores)
		if(length(ore_queue) >= max_fill_amount)
			break
		ore.forceMove(src)
		ore_queue += ore
		.++
	// These two keep refill boxes out until the ore has run through.
	production_type = /obj/item/factory_part/ore
	production_amount_left = length(ore_queue)
	ticks_per_object = 1
	progress = 0
	maptext = "[production_amount_left || ""]"
	if(!on && production_amount_left)
		change_state()

/obj/machinery/unboxer/process()
	if(!length(ore_queue))
		return ..()
	var/obj/item/ore/ore = ore_queue[1]
	ore_queue.Cut(1, 2)
	production_amount_left = length(ore_queue)
	maptext = "[production_amount_left || ""]"
	if(QDELETED(ore))
		return
	new /obj/item/factory_part/ore(get_step(src, dir), ore)
	qdel(ore)
