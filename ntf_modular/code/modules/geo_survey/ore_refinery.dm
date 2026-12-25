/*
 * Turning assayed ore from deposit drills into refined ingots. There are three ways:
 * - The ore refinery. Needs power. Feed it ore by hand or drag a crate of ore onto it, then use it
 *   to take the ingots out.
 * - A factory line: drag a crate of ore onto an unboxer, then run it through a heater and a former
 *   (ore_factory.dm).
 * - A lit welding tool on loose ore. Slow, one ore at a time, but needs no power.
 *
 * Ingots sell for GEO_REFINE_MULTIPLIER times the raw price at an export pad or on the requisitions
 * elevator. Using them in hand breaks them down into sheets instead, one for each ore. Sheets sell for
 * as much as the ingots, apart from the ones that are cheap or free elsewhere: see geo_sheet_value().
 */

/// Ore type -> list(refined name, sheet type the ingots break down into and look like)
GLOBAL_LIST_INIT(geo_refined_forms, list(
	/obj/item/ore/glass = list("glass", /obj/item/stack/sheet/glass/glass),
	/obj/item/ore/coal = list("carbon polymer", /obj/item/stack/sheet/mineral/plastic),
	/obj/item/ore/iron = list("iron", /obj/item/stack/sheet/metal),
	/obj/item/ore/silver = list("silver", /obj/item/stack/sheet/mineral/silver),
	/obj/item/ore/phoron = list("phoron", /obj/item/stack/sheet/mineral/phoron),
	/obj/item/ore/gold = list("gold", /obj/item/stack/sheet/mineral/gold),
	/obj/item/ore/uranium = list("uranium", /obj/item/stack/sheet/mineral/uranium),
	/obj/item/ore/osmium = list("platinum", /obj/item/stack/sheet/mineral/platinum),
	/obj/item/ore/hydrogen = list("metallic hydrogen", /obj/item/stack/sheet/mineral/mhydrogen),
	/obj/item/ore/diamond = list("cut diamond", /obj/item/stack/sheet/mineral/diamond),
))

/**
 * Supply points one sheet of this type sells for. Metal, glass and plastic are free from vendors, so
 * they're worth nothing, and phoron has to stay under what its cargo pack costs per sheet (200 for 30).
 */
/proc/geo_sheet_value(obj/item/stack/sheet/sheet)
	if(!istype(sheet, /obj/item/stack/sheet/mineral) || istype(sheet, /obj/item/stack/sheet/mineral/plastic))
		return 0
	if(istype(sheet, /obj/item/stack/sheet/mineral/phoron))
		return 5
	for(var/ore_type in GLOB.geo_refined_forms)
		if(istype(sheet, GLOB.geo_refined_forms[ore_type][2]))
			return round(GLOB.geo_ore_values[ore_type] * GEO_REFINE_MULTIPLIER)
	return 0

/obj/item/stack/sheet/mineral/get_export_value()
	var/value = geo_sheet_value(src) * amount
	return list(value, round(value / 2))

/obj/item/stack/sheet/mineral/examine(mob/user)
	. = ..()
	var/value = geo_sheet_value(src) * amount
	if(value)
		. += span_notice("Worth [value] supply points at a logistics export pad or on the requisitions elevator.")

/// Every assayed ore in a crate, and on the same tile if the crate is open.
/proc/geo_ore_in_crate(obj/structure/closet/crate)
	. = list()
	for(var/obj/item/ore/ore in crate.contents)
		if(ore.can_smelt())
			. += ore
	if(crate.opened)
		for(var/obj/item/ore/ore in get_turf(crate))
			if(ore.can_smelt())
				. += ore

/// Whether this ore came out of a deposit drill and has a refined form.
/obj/item/ore/proc/can_smelt()
	return assay_value && GLOB.geo_refined_forms[type]

/obj/item/ore/welder_act(mob/user, obj/item/tool)
	if(!can_smelt())
		to_chat(user, span_warning("[src] is too impure to smelt by hand. Only assayed ore from a deposit drill will do."))
		return TRUE
	if(!isturf(loc))
		balloon_alert(user, "put it down first")
		return TRUE
	if(!tool.tool_start_check(user, amount = 1))
		return TRUE
	user.visible_message(span_notice("[user] starts smelting [src] with [tool]."), span_notice("You start smelting [src] with [tool]."))
	var/turf/work_turf = loc
	var/obj/item/ore/ore = src
	// Keeps going through the same kind of ore on the tile until it's gone or the welder stops.
	while(ore && tool.use_tool(ore, user, GEO_WELD_SMELT_TIME, amount = 1, volume = 25))
		if(QDELETED(ore) || ore.loc != work_turf)
			break
		new /obj/item/research_product/refined_ingots(work_turf, ore.type, 1, round(ore.assay_value * GEO_REFINE_MULTIPLIER))
		var/ore_type = ore.type
		qdel(ore)
		ore = null
		for(var/obj/item/ore/next in work_turf)
			if(next.type == ore_type && next.can_smelt())
				ore = next
				break
	return TRUE

/obj/machinery/ore_refinery
	name = "ore refinery"
	desc = "A compact smelter and refining line. It turns assayed ore into refined ingots, to sell or to break down into sheets. Feed it ore, or drag a crate of ore onto it; use it to take out the ingots."
	icon = 'icons/obj/machines/mining_machines.dmi'
	icon_state = "furnace"
	density = TRUE
	anchored = TRUE
	wrenchable = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 50
	active_power_usage = 2000
	interaction_flags = INTERACT_MACHINE_DEFAULT
	resistance_flags = XENO_DAMAGEABLE
	max_integrity = 300
	/// Ores waiting to be refined
	var/list/obj/item/ore/queue = list()
	/// Refined so far: ore type -> list(count, total value)
	var/list/refined = list()
	/// Time to refine one ore
	var/refine_time = 1.5 SECONDS
	/// world.time the next ore is done
	var/next_refine = 0

/// How requisitions delivers it: unbolted, ready to drag into place.
/obj/machinery/ore_refinery/packed
	anchored = FALSE

/obj/machinery/ore_refinery/is_operational()
	return anchored && ..()

/obj/machinery/ore_refinery/Destroy()
	for(var/obj/item/ore/ore AS in queue)
		ore.forceMove(get_turf(src))
	queue.Cut()
	eject_ingots(get_turf(src))
	return ..()

/obj/machinery/ore_refinery/examine(mob/user)
	. = ..()
	if(!anchored)
		. += span_warning("It's not bolted down. Wrench it into place in a powered area.")
	else if(!is_operational())
		. += span_warning("It's not running. It needs power.")
	if(length(queue))
		. += span_notice("[length(queue)] ore\s waiting to be refined, about [DisplayTimeText(length(queue) * refine_time, 1)] left.")
	var/ingot_count = 0
	for(var/ore_type in refined)
		ingot_count += refined[ore_type][1]
	if(ingot_count)
		. += span_notice("[ingot_count] ingot\s ready. Use it to take them out.")

/obj/machinery/ore_refinery/proc/can_refine(obj/item/ore/ore, mob/user)
	if(!ore.can_smelt())
		if(user)
			to_chat(user, span_warning("[src] only takes assayed ore from a deposit drill."))
		return FALSE
	return TRUE

/obj/machinery/ore_refinery/proc/queue_ore(obj/item/ore/ore)
	ore.forceMove(src)
	queue += ore
	if(!(datum_flags & DF_ISPROCESSING))
		next_refine = world.time + refine_time
		start_processing()
		use_power = ACTIVE_POWER_USE

/obj/machinery/ore_refinery/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/ore))
		if(!can_refine(I, user))
			return TRUE
		if(!user.temporarilyRemoveItemFromInventory(I))
			return TRUE
		queue_ore(I)
		to_chat(user, span_notice("You feed [I] into [src]."))
		return TRUE
	return ..()

/obj/machinery/ore_refinery/MouseDrop_T(atom/dropping, mob/user, params)
	if(!istype(dropping, /obj/structure/closet) || !ishuman(user) || !user.Adjacent(src) || !user.Adjacent(dropping))
		return ..()
	var/obj/structure/closet/crate = dropping
	if(!crate.Adjacent(src))
		return ..()
	var/list/obj/item/ore/found = geo_ore_in_crate(crate)
	if(!length(found))
		to_chat(user, span_warning("There's no assayed ore in [crate]."))
		return TRUE
	user.visible_message(span_notice("[user] starts tipping [crate] into [src]."), span_notice("You start tipping [crate] into [src]."))
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return TRUE
	var/loaded = 0
	for(var/obj/item/ore/ore AS in found)
		if(QDELETED(ore) || !(ore.loc == crate || ore.loc == get_turf(crate)))
			continue
		queue_ore(ore)
		loaded++
	playsound(src, 'sound/effects/rocksfalling1.ogg', 30, TRUE)
	to_chat(user, span_notice("You load [loaded] ore\s into [src]."))
	return TRUE

/obj/machinery/ore_refinery/process()
	if(!length(queue))
		finish_batch()
		return
	if(!is_operational())
		next_refine = world.time + refine_time
		return
	while(length(queue) && world.time >= next_refine)
		var/obj/item/ore/ore = queue[1]
		queue.Cut(1, 2)
		if(!QDELETED(ore))
			var/list/entry = refined[ore.type]
			if(!entry)
				entry = list(0, 0)
				refined[ore.type] = entry
			entry[1] += 1
			entry[2] += round(ore.assay_value * GEO_REFINE_MULTIPLIER)
			qdel(ore)
		next_refine += refine_time
	if(!length(queue))
		finish_batch()

/obj/machinery/ore_refinery/proc/finish_batch()
	stop_processing()
	use_power = IDLE_POWER_USE
	playsound(src, 'sound/machines/ding.ogg', 30, FALSE)
	say("Batch complete.")

/obj/machinery/ore_refinery/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!ishuman(user))
		return
	if(!length(refined))
		to_chat(user, span_notice(length(queue) ? "[src] is still refining: [length(queue)] ore\s to go." : "[src] is empty. Feed it assayed ore."))
		return TRUE
	eject_ingots(get_turf(user))
	user.visible_message(span_notice("[user] takes the ingots out of [src]."), span_notice("You take the ingots out of [src]."))
	return TRUE

/obj/machinery/ore_refinery/interact(mob/user)
	return FALSE // handled in attack_hand

/// Drops one bundle of ingots per ore type.
/obj/machinery/ore_refinery/proc/eject_ingots(atom/destination)
	for(var/ore_type in refined)
		var/list/entry = refined[ore_type]
		new /obj/item/research_product/refined_ingots(destination, ore_type, entry[1], entry[2])
	refined.Cut()

/obj/item/research_product/refined_ingots
	name = "refined ingots"
	desc = "Refined ingots, stamped with an assay mark. Sell them at a logistics export pad or on the requisitions elevator, or use them in hand to break them down into sheets."
	icon = 'icons/obj/items/items.dmi'
	icon_state = "coin_iron"
	w_class = WEIGHT_CLASS_NORMAL
	export_points = 0
	/// The ore they were made from. Bundles of the same kind merge when they share a tile.
	var/ore_type
	/// How many ingots are in the bundle
	var/count = 0

/obj/item/research_product/refined_ingots/Initialize(mapload, ore_type, count, value)
	// Set first: a bundle already on the tile merges into this one during the parent call.
	src.ore_type = ore_type
	src.count = count
	export_points = value
	. = ..()
	var/list/form = GLOB.geo_refined_forms[ore_type]
	if(form)
		var/obj/item/sheet_type = form[2]
		icon = initial(sheet_type.icon)
		icon_state = initial(sheet_type.icon_state)
	update_count()
	var/static/list/connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_cross),
		COMSIG_ATOM_INITIALIZED_ON = PROC_REF(on_cross),
	)
	AddElement(/datum/element/connect_loc, connections)

/obj/item/research_product/refined_ingots/proc/update_count()
	var/list/form = GLOB.geo_refined_forms[ore_type]
	if(form)
		name = "refined [form[1]] ingots ([count])"

/obj/item/research_product/refined_ingots/proc/on_cross(datum/source, obj/item/research_product/refined_ingots/other)
	SIGNAL_HANDLER
	if(istype(other) && !other.throwing)
		merge_into(other)

/// Adds this bundle to another one of the same kind. Returns whether it did.
/obj/item/research_product/refined_ingots/proc/merge_into(obj/item/research_product/refined_ingots/other)
	if(other == src || QDELETED(src) || QDELETED(other) || !ore_type || other.ore_type != ore_type)
		return FALSE
	other.count += count
	other.export_points += export_points
	other.update_count()
	count = 0
	export_points = 0
	qdel(src)
	return TRUE

/obj/item/research_product/refined_ingots/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/research_product/refined_ingots))
		var/obj/item/research_product/refined_ingots/held = I
		if(merge_into(held))
			to_chat(user, span_notice("You gather them up: [held]."))
		else
			balloon_alert(user, "different material")
		return TRUE
	return ..()

/obj/item/research_product/refined_ingots/attack_self(mob/user)
	. = ..()
	if(!GLOB.geo_refined_forms[ore_type])
		return
	var/amount = count
	if(count > 1 && user.client)
		amount = tgui_input_number(user, "Break how many down into sheets?[ispath(GLOB.geo_refined_forms[ore_type][2], /obj/item/stack/sheet/mineral) && ore_type != /obj/item/ore/coal && ore_type != /obj/item/ore/phoron ? "" : " These sheets sell for little or nothing."]", "Refined ingots", count, count, 0)
	if(!amount || QDELETED(src) || user.get_active_held_item() != src)
		return
	if(!do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return
	break_down(amount, user)

/// Turns some of the ingots into the same number of sheets, dropped at the user's feet.
/obj/item/research_product/refined_ingots/proc/break_down(amount, mob/user)
	amount = min(amount, count)
	var/list/form = GLOB.geo_refined_forms[ore_type]
	if(QDELETED(src) || amount < 1 || !form)
		return
	var/obj/item/stack/sheet_type = form[2]
	var/atom/destination = user ? get_turf(user) : drop_location()
	export_points -= round(export_points * amount / count)
	count -= amount
	if(user)
		to_chat(user, span_notice("You break the ingots down into [amount] [initial(sheet_type.singular_name) || "sheet"]\s."))
	new sheet_type(destination, amount)
	playsound(destination, 'sound/items/deconstruct.ogg', 25, TRUE)
	if(count)
		update_count()
	else
		qdel(src)

/obj/item/research_product/refined_ingots/examine(mob/user)
	. = ..()
	. += span_notice("The assay mark values the bundle at [export_points] supply points. Or use it in hand to break it down into sheets.")

/obj/item/research_product/refined_ingots/supply_export(faction_selling, mob/user)
	if(!export_points)
		return FALSE
	SSpoints.add_supply_points(faction_selling, export_points)
	SSpoints.add_dropship_points(faction_selling, round(export_points / 2))
	GLOB.round_statistics.points_from_mining += export_points
	return list(new /datum/export_report(export_points, name, faction_selling, round(export_points / 2)))
