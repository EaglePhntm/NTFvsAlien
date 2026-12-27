/*
 * Turning assayed ore from deposit drills into sheets, one for each ore. There are three ways:
 * - The ore refinery. Needs power. Feed it ore by hand, drag a crate of ore onto it, or run a conveyor
 *   belt into it. Fed by a belt, it drops the sheets out of the opposite side; otherwise use it to take
 *   them out.
 * - A factory line: drag a crate of ore onto an unboxer, then run it through a heater and a former
 *   (ore_factory.dm).
 * - A lit welding tool on loose ore. Slow, one ore at a time, but needs no power.
 *
 * Refined sheets sell for GEO_REFINE_MULTIPLIER times the raw price at an export pad or on the
 * requisitions elevator. Metal, glass, plastic and phoron are cheap or free elsewhere, so those only
 * sell for that much if they were refined from ore: see refined_amount.
 */

/// Ore type -> the sheet it's refined into
GLOBAL_LIST_INIT(geo_refined_forms, list(
	/obj/item/ore/glass = /obj/item/stack/sheet/glass/glass,
	/obj/item/ore/coal = /obj/item/stack/sheet/mineral/plastic,
	/obj/item/ore/iron = /obj/item/stack/sheet/metal,
	/obj/item/ore/silver = /obj/item/stack/sheet/mineral/silver,
	/obj/item/ore/phoron = /obj/item/stack/sheet/mineral/phoron,
	/obj/item/ore/gold = /obj/item/stack/sheet/mineral/gold,
	/obj/item/ore/uranium = /obj/item/stack/sheet/mineral/uranium,
	/obj/item/ore/osmium = /obj/item/stack/sheet/mineral/platinum,
	/obj/item/ore/hydrogen = /obj/item/stack/sheet/mineral/mhydrogen,
	/obj/item/ore/diamond = /obj/item/stack/sheet/mineral/diamond,
))

/// Refines this many ores of a type: puts the sheets at the destination, where they stack up.
/proc/geo_make_sheets(ore_type, amount, atom/destination)
	var/obj/item/stack/sheet/sheet_type = GLOB.geo_refined_forms[ore_type]
	while(sheet_type && amount > 0)
		var/batch = min(amount, initial(sheet_type.max_amount))
		var/obj/item/stack/sheet/sheets = new sheet_type(null, batch)
		sheets.refined_amount = batch
		sheets.forceMove(destination)
		amount -= batch

/obj/item/stack/sheet
	/// How many of these sheets were refined from assayed ore
	var/refined_amount = 0

/obj/item/stack/sheet/merge(obj/item/stack/sheet/other)
	var/had = refined_amount
	. = ..()
	if(!. || !istype(other))
		return
	var/moved = min(had, .)
	other.refined_amount += moved
	refined_amount = had - moved

/obj/item/stack/sheet/on_split(obj/item/stack/sheet/new_stack)
	new_stack.refined_amount = min(refined_amount, new_stack.amount)
	refined_amount -= new_stack.refined_amount

/obj/item/stack/sheet/use(used)
	. = ..()
	refined_amount = min(refined_amount, amount) // uses up the others first

/// Supply points one sheet sells for if it was refined from ore.
/obj/item/stack/sheet/proc/refined_value()
	for(var/ore_type in GLOB.geo_refined_forms)
		if(istype(src, GLOB.geo_refined_forms[ore_type]))
			return round(GLOB.geo_ore_values[ore_type] * GEO_REFINE_MULTIPLIER)
	return 0

/// Supply points one sheet sells for wherever it came from. Metal, glass and plastic are free from
/// vendors, and phoron has to stay under what its cargo pack costs per sheet (200 for 30).
/obj/item/stack/sheet/proc/plain_value()
	return 0

/obj/item/stack/sheet/mineral/plain_value()
	return refined_value()

/obj/item/stack/sheet/mineral/plastic/plain_value()
	return 0

/obj/item/stack/sheet/mineral/phoron/plain_value()
	return 5

/obj/item/stack/sheet/get_export_value()
	var/value = refined_amount * refined_value() + (amount - refined_amount) * plain_value()
	return list(value, round(value / 2))

/obj/item/stack/sheet/supply_export(faction_selling, mob/user)
	. = ..()
	if(.)
		GLOB.round_statistics.points_from_mining += refined_amount * refined_value()

/obj/item/stack/sheet/examine(mob/user)
	. = ..()
	var/value = get_export_value()[1]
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
		geo_make_sheets(ore.type, 1, work_turf)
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
	desc = "A compact smelter and refining line. It turns assayed ore into sheets, to sell or to build with. Feed it ore, drag a crate of ore onto it, or run a conveyor belt into it: it drops what the belt brings out of the other side."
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
	/// Refined so far: ore type -> count
	var/list/refined = list()
	/// The side it drops sheets out of: opposite the belt that last pushed something in. 0 keeps them inside.
	var/output_dir = 0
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
	eject_sheets(get_turf(src))
	return ..()

/obj/machinery/ore_refinery/examine(mob/user)
	. = ..()
	if(!anchored)
		. += span_warning("It's not bolted down. Wrench it into place in a powered area.")
	else if(!is_operational())
		. += span_warning("It's not running. It needs power.")
	if(length(queue))
		. += span_notice("[length(queue)] ore\s waiting to be refined, about [DisplayTimeText(length(queue) * refine_time, 1)] left.")
	if(output_dir)
		. += span_notice("It drops sheets out to the [dir2text(output_dir)]. Unwrench it to reset that.")
	var/sheet_count = 0
	for(var/ore_type in refined)
		sheet_count += refined[ore_type]
	if(sheet_count)
		. += span_notice("[sheet_count] sheet\s ready. Use it to take them out.")

/obj/machinery/ore_refinery/proc/can_refine(obj/item/ore/ore, mob/user)
	if(!ore.can_smelt())
		if(user)
			to_chat(user, span_warning("[src] only takes assayed ore from a deposit drill."))
		return FALSE
	return TRUE

/obj/machinery/ore_refinery/proc/queue_ore(obj/item/ore/ore)
	if(!length(queue))
		next_refine = max(next_refine, world.time + refine_time)
	ore.forceMove(src)
	queue += ore
	if(!(datum_flags & DF_ISPROCESSING))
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

/obj/machinery/ore_refinery/wrench_act(mob/living/user, obj/item/I)
	. = ..()
	if(!anchored)
		output_dir = 0

/// Takes ore, loose or in a crate, from a conveyor belt. Anything else goes straight through, so it doesn't clog the belt.
/obj/machinery/ore_refinery/Bumped(atom/movable/bumper)
	. = ..()
	if(!is_operational() || !(locate(/obj/machinery/conveyor) in bumper.loc))
		return
	var/is_crate = istype(bumper, /obj/structure/closet)
	if(!is_crate && !isitem(bumper))
		return
	output_dir = get_dir(bumper, src)
	if(is_crate)
		for(var/obj/item/ore/ore AS in geo_ore_in_crate(bumper))
			queue_ore(ore)
	else if(istype(bumper, /obj/item/ore))
		var/obj/item/ore/ore = bumper
		if(ore.can_smelt())
			queue_ore(ore)
			return
	var/turf/output = output_turf()
	if(output)
		bumper.forceMove(output)

/// Where things come out while it's fed by a belt, or null if that side is blocked.
/obj/machinery/ore_refinery/proc/output_turf()
	var/turf/output = output_dir && get_step(src, output_dir)
	if(!output || output.density)
		return null
	for(var/atom/movable/thing in output)
		if(thing.density && !(thing.atom_flags & ON_BORDER))
			return null
	return output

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
	if(!is_operational())
		next_refine = world.time + refine_time
		return
	while(length(queue) && world.time >= next_refine)
		var/obj/item/ore/ore = queue[1]
		queue.Cut(1, 2)
		if(!QDELETED(ore))
			refined[ore.type] += 1
			qdel(ore)
		next_refine += refine_time
	var/turf/output = length(refined) && output_turf()
	if(output)
		eject_sheets(output)
	if(!length(queue) && !(output_dir && length(refined))) // with the way out blocked, it keeps trying
		finish_batch()

/obj/machinery/ore_refinery/proc/finish_batch()
	stop_processing()
	use_power = IDLE_POWER_USE
	if(!length(refined))
		return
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
	eject_sheets(get_turf(user))
	user.visible_message(span_notice("[user] takes the sheets out of [src]."), span_notice("You take the sheets out of [src]."))
	return TRUE

/obj/machinery/ore_refinery/interact(mob/user)
	return FALSE // handled in attack_hand

/// Drops everything it has refined.
/obj/machinery/ore_refinery/proc/eject_sheets(atom/destination)
	var/list/ready = refined
	refined = list()
	for(var/ore_type in ready)
		geo_make_sheets(ore_type, ready[ore_type], destination)
