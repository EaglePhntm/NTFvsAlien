/*
 * Ore refinery: turns assayed ore from deposit drills into refined ingots, which sell for
 * GEO_REFINE_MULTIPLIER times the raw price at an export pad or on the requisitions elevator.
 * Needs power. Feed it ore by hand or drag a crate of ore onto it, then use it to take the ingots out.
 */

/// Ore type -> list(refined name, sheet type used for the ingot sprite)
GLOBAL_LIST_INIT(geo_refined_forms, list(
	/obj/item/ore/glass = list("glass", /obj/item/stack/sheet/glass),
	/obj/item/ore/coal = list("graphite", /obj/item/stack/sheet/mineral/sandstone),
	/obj/item/ore/iron = list("iron", /obj/item/stack/sheet/mineral/iron),
	/obj/item/ore/silver = list("silver", /obj/item/stack/sheet/mineral/silver),
	/obj/item/ore/phoron = list("phoron", /obj/item/stack/sheet/mineral/phoron),
	/obj/item/ore/gold = list("gold", /obj/item/stack/sheet/mineral/gold),
	/obj/item/ore/uranium = list("uranium", /obj/item/stack/sheet/mineral/uranium),
	/obj/item/ore/osmium = list("platinum", /obj/item/stack/sheet/mineral/platinum),
	/obj/item/ore/hydrogen = list("metallic hydrogen", /obj/item/stack/sheet/mineral/mhydrogen),
	/obj/item/ore/diamond = list("cut diamond", /obj/item/stack/sheet/mineral/diamond),
))

/obj/machinery/ore_refinery
	name = "ore refinery"
	desc = "A compact smelter and refining line. It turns assayed ore into refined ingots that fetch a much better price. Feed it ore, or drag a crate of ore onto it; use it to take out the ingots."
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

/obj/machinery/ore_refinery/Destroy()
	for(var/obj/item/ore/ore AS in queue)
		ore.forceMove(get_turf(src))
	queue.Cut()
	eject_ingots(get_turf(src))
	return ..()

/obj/machinery/ore_refinery/examine(mob/user)
	. = ..()
	if(!is_operational())
		. += span_warning("It's not running. It needs power.")
	if(length(queue))
		. += span_notice("[length(queue)] ore\s waiting to be refined, about [DisplayTimeText(length(queue) * refine_time, 1)] left.")
	var/ingot_count = 0
	for(var/ore_type in refined)
		ingot_count += refined[ore_type][1]
	if(ingot_count)
		. += span_notice("[ingot_count] ingot\s ready. Use it to take them out.")

/obj/machinery/ore_refinery/proc/can_refine(obj/item/ore/ore, mob/user)
	if(!ore.assay_value || !GLOB.geo_refined_forms[ore.type])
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
	var/list/obj/item/ore/found = list()
	for(var/obj/item/ore/ore in crate.contents)
		if(can_refine(ore))
			found += ore
	if(crate.opened)
		for(var/obj/item/ore/ore in get_turf(crate))
			if(can_refine(ore))
				found += ore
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
	desc = "Refined ingots, stamped with an assay mark. Sell them at a logistics export pad or on the requisitions elevator."
	icon = 'icons/obj/items/items.dmi'
	icon_state = "coin_iron"
	w_class = WEIGHT_CLASS_NORMAL
	export_points = 0
	/// How many ingots are in the bundle
	var/count = 0

/obj/item/research_product/refined_ingots/Initialize(mapload, ore_type, count, value)
	. = ..()
	src.count = count
	export_points = value
	var/list/form = GLOB.geo_refined_forms[ore_type]
	if(form)
		name = "refined [form[1]] ingots ([count])"
		var/obj/item/sheet_type = form[2]
		icon = initial(sheet_type.icon)
		icon_state = initial(sheet_type.icon_state)

/obj/item/research_product/refined_ingots/examine(mob/user)
	. = ..()
	. += span_notice("The assay mark values the bundle at [export_points] supply points.")

/obj/item/research_product/refined_ingots/supply_export(faction_selling, mob/user)
	if(!export_points)
		return FALSE
	var/credited = SSpoints.add_supply_points(faction_selling, export_points, FALSE, TRUE)
	//SSpoints.add_dropship_points(faction_selling, round(export_points / 2))
	GLOB.round_statistics.points_from_mining += credited
	return list(new /datum/export_report(credited, name, faction_selling, round(export_points / 2)))
