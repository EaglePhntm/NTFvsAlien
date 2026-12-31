/*
 * Puddles: spilled liquids stay on the floor, run into the next tiles, join up and dry out.
 * Modelled on the liquids of Rivermist Hollow (Vanderlin), but much simpler: every tile holds its own share,
 * and liquid only moves at the moment more of it is spilled.
 * Fuel isn't kept in puddles. It already has its own, see [/obj/effect/decal/cleanable/liquid_fuel].
 */

/// How much one tile holds before the rest runs off to its neighbours.
#define PUDDLE_TILE_VOLUME 20
/// The most tiles one spill can cover. Past that the puddle just gets deeper.
#define PUDDLE_MAX_TILES 25
/// The most one tile can hold.
#define PUDDLE_MAX_VOLUME 500
/// Less than this isn't worth a puddle.
#define PUDDLE_MIN_VOLUME 3
/// From this volume on people can slip in it.
#define PUDDLE_SLIP_VOLUME 10
/// The most puddle tiles there can be at once, so a long fight can't slow the server down.
#define PUDDLE_LIMIT 750

SUBSYSTEM_DEF(puddles)
	name = "Puddles"
	flags = SS_NO_INIT|SS_BACKGROUND
	wait = 5 SECONDS
	runlevels = RUNLEVEL_GAME|RUNLEVEL_POSTGAME
	/// Every puddle there is.
	var/list/puddles = list()
	/// The puddles this run has yet to dry.
	var/list/current_run = list()

/datum/controller/subsystem/puddles/stat_entry(msg)
	msg += "P:[length(puddles)]"
	return ..()

/datum/controller/subsystem/puddles/fire(resumed)
	if(!resumed)
		current_run = puddles.Copy()
	while(length(current_run))
		var/obj/effect/decal/cleanable/puddle/liquid/puddle = current_run[length(current_run)]
		current_run.len--
		if(!QDELETED(puddle))
			puddle.dry_up()
		if(MC_TICK_CHECK)
			return

/// Shared by everything that lies on the floor as a puddle: the looks, and joining up with its own kind.
/obj/effect/decal/cleanable/puddle
	name = "puddle"
	desc = "Something has been spilled here."
	icon = 'ntf_modular/icons/effects/puddles.dmi'
	icon_state = "puddle"
	anchored = TRUE
	alpha = 190

/obj/effect/decal/cleanable/puddle/Destroy()
	var/turf/old_turf = loc
	. = ..()
	if(isturf(old_turf))
		update_neighbours(old_turf)

/// Redraws the puddles of the same kind next to this tile, so that they join up or come apart.
/obj/effect/decal/cleanable/puddle/proc/update_neighbours(turf/center)
	for(var/direction in CARDINAL_DIRS)
		var/obj/effect/decal/cleanable/puddle/neighbour = locate(type) in get_step(center, direction)
		neighbour?.update_appearance(UPDATE_ICON)

/obj/effect/decal/cleanable/puddle/update_icon_state()
	. = ..()
	var/joined = ""
	// The names of the icon states list the directions in this order.
	for(var/direction in list(SOUTH, NORTH, WEST, EAST))
		if(locate(type) in get_step(src, direction))
			joined += "[direction]"
	icon_state = joined || "puddle"

/// A real liquid, with whatever chemicals were spilled in it.
/obj/effect/decal/cleanable/puddle/liquid

/obj/effect/decal/cleanable/puddle/liquid/Initialize(mapload)
	. = ..()
	create_reagents(PUDDLE_MAX_VOLUME, NO_REACT)
	SSpuddles.puddles += src
	var/static/list/connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_cross),
	)
	AddElement(/datum/element/connect_loc, connections)

/obj/effect/decal/cleanable/puddle/liquid/Destroy()
	SSpuddles.puddles -= src
	SSpuddles.current_run -= src
	return ..()

/obj/effect/decal/cleanable/puddle/liquid/examine(mob/user)
	. = ..()
	. += span_notice("There are about [CEILING(reagents.total_volume, 1)] units here. An open container can scoop some up, and a mop gets rid of it.")

/// Takes its colour and name from what is in it.
/obj/effect/decal/cleanable/puddle/liquid/proc/update_contents()
	var/datum/reagent/main = reagents.get_master_reagent()
	if(!main)
		return
	var/new_color = mix_color_from_reagents(reagents.reagent_list)
	if(istype(main, /datum/reagent/blood))
		name = "pool of blood"
		new_color = (islist(main.data) && main.data["blood_colour"]) || new_color
	else
		name = "puddle of [lowertext(main.name)]"
	color = new_color

/// Loses a little to the air. Blood takes the longest.
/obj/effect/decal/cleanable/puddle/liquid/proc/dry_up()
	if(!isopenturf(loc) || isspaceturf(loc))
		qdel(src)
		return
	reagents.remove_all(istype(reagents.get_master_reagent(), /datum/reagent/blood) ? 0.3 : 0.6)
	if(reagents.total_volume < PUDDLE_MIN_VOLUME)
		qdel(src)

/obj/effect/decal/cleanable/puddle/liquid/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/reagent_containers) && I.is_refillable())
		var/obj/item/reagent_containers/container = I
		if(container.reagents.holder_full())
			to_chat(user, span_warning("[container] is full."))
			return TRUE
		var/scooped = reagents.trans_to(container, container.amount_per_transfer_from_this)
		to_chat(user, span_notice("You scoop [scooped] unit\s of [src] into [container]."))
		if(reagents.total_volume < PUDDLE_MIN_VOLUME)
			qdel(src)
		else
			update_contents()
		return TRUE
	return ..()

/obj/effect/decal/cleanable/puddle/liquid/proc/on_cross(datum/source, atom/movable/crosser, oldloc, oldlocs)
	SIGNAL_HANDLER
	if(!isliving(crosser) || crosser.throwing || CHECK_MULTIPLE_BITFIELDS(crosser.pass_flags, HOVERING))
		return
	var/mob/living/walker = crosser
	if(walker.buckled || (walker.status_flags & INCORPOREAL))
		return
	if(prob(30))
		playsound(src, pick('sound/effects/footstep/waterstep1.ogg', 'sound/effects/footstep/waterstep2.ogg', 'sound/effects/footstep/waterstep3.ogg'), 15, TRUE, SHORT_SOUND_RANGE)
	var/slippery_volume = 0
	for(var/datum/reagent/liquid AS in reagents.reagent_list)
		if(istype(liquid, /datum/reagent/water))
			liquid.reaction_mob(walker, TOUCH, min(liquid.volume, 10), FALSE)
		else if(istype(liquid, /datum/reagent/toxin/acid))
			burn_feet(walker, liquid)
		if(!istype(liquid, /datum/reagent/blood)) // Fights leave a lot of blood behind, and nobody should lose one to it.
			slippery_volume += liquid.volume
	if(slippery_volume >= PUDDLE_SLIP_VOLUME)
		walker.slip(src, 0.5 SECONDS, 0.3 SECONDS, TRUE)

/// Acid burns whoever steps in it, less so through armour. Xenomorphs don't mind it.
/obj/effect/decal/cleanable/puddle/liquid/proc/burn_feet(mob/living/walker, datum/reagent/toxin/acid/acid)
	if(isxeno(walker) || walker.stat == DEAD || acid.volume < PUDDLE_MIN_VOLUME)
		return
	to_chat(walker, span_danger("[src] burns your feet!"))
	walker.apply_damage(4 * acid.toxpwr, BURN, pick(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT), ACID, updating_health = TRUE)

/obj/effect/decal/cleanable/puddle/liquid/fire_act(burn_level)
	. = ..()
	var/alcohol = 0
	for(var/datum/reagent/consumable/ethanol/drink in reagents.reagent_list)
		alcohol += drink.volume
	var/turf/burning_turf = loc
	// Strong drink burns off. Anything else just boils away faster.
	if(alcohol >= PUDDLE_MIN_VOLUME && alcohol >= reagents.total_volume * 0.5 && isturf(burning_turf))
		qdel(src)
		burning_turf.ignite(10, 10, "blue")
		return
	reagents.remove_all(5)
	if(reagents.total_volume < PUDDLE_MIN_VOLUME)
		qdel(src)

/// Whether liquid can lie on this tile.
/turf/proc/can_hold_puddle()
	return FALSE

/turf/open/can_hold_puddle()
	return TRUE

/turf/open/space/can_hold_puddle()
	return FALSE

/turf/open/liquid/can_hold_puddle()
	return FALSE

/turf/open/openspace/can_hold_puddle()
	return FALSE

/**
 * Spills liquid on this tile. What doesn't fit runs into the tiles around it.
 *
 * * spilled - how much of each reagent, as list(type = volume)
 * * spilled_data - the data of the reagents that have any, as list(type = data)
 */
/turf/proc/spill(list/spilled, list/spilled_data)
	if(!can_hold_puddle())
		return
	var/list/pool = list()
	var/list/pool_data = spilled_data ? spilled_data.Copy() : list()
	var/total = 0
	for(var/reagent_type in spilled)
		if(ispath(reagent_type, /datum/reagent/fuel) || spilled[reagent_type] <= 0)
			continue
		pool[reagent_type] = spilled[reagent_type]
		total += spilled[reagent_type]
	if(total <= 0)
		return

	// Find the tiles it covers, and take up what already lies there so that it mixes.
	var/list/turf/covered = list(src)
	var/index = 1
	total += take_up_puddle(pool, pool_data)
	if(total < PUDDLE_MIN_VOLUME)
		return
	while(index <= length(covered) && length(covered) < PUDDLE_MAX_TILES && total > length(covered) * PUDDLE_TILE_VOLUME)
		var/turf/current = covered[index++]
		for(var/direction in shuffle(CARDINAL_DIRS))
			if(length(covered) >= PUDDLE_MAX_TILES || total <= length(covered) * PUDDLE_TILE_VOLUME)
				break
			var/turf/next = get_step(current, direction)
			if(!next?.can_hold_puddle() || (next in covered) || LinkBlocked(current, next, PASS_LOW_STRUCTURE))
				continue
			covered += next
			total += next.take_up_puddle(pool, pool_data)

	for(var/turf/wet_turf AS in covered)
		var/obj/effect/decal/cleanable/puddle/liquid/puddle = locate() in wet_turf
		if(!puddle)
			if(length(SSpuddles.puddles) >= PUDDLE_LIMIT)
				continue
			puddle = new(wet_turf)
		for(var/reagent_type in pool)
			puddle.reagents.add_reagent(reagent_type, pool[reagent_type] / length(covered), pool_data[reagent_type], no_react = TRUE)
		puddle.update_contents()
	for(var/turf/wet_turf AS in covered)
		var/obj/effect/decal/cleanable/puddle/liquid/puddle = locate() in wet_turf
		if(!puddle)
			continue
		puddle.update_appearance(UPDATE_ICON)
		puddle.update_neighbours(wet_turf)

/// Adds what lies on this tile to the pool and empties the puddle. Returns how much that was.
/turf/proc/take_up_puddle(list/pool, list/pool_data)
	var/obj/effect/decal/cleanable/puddle/liquid/puddle = locate() in src
	if(!puddle)
		return 0
	. = puddle.reagents.total_volume
	for(var/datum/reagent/liquid AS in puddle.reagents.reagent_list)
		pool[liquid.type] += liquid.volume
		if(liquid.data && !pool_data[liquid.type])
			pool_data[liquid.type] = liquid.data
	puddle.reagents.clear_reagents()

/// Spills a part of what is in here on the floor under the target, or under itself if the target is a wall.
/// It doesn't take anything out: the caller empties or destroys the container.
/datum/reagents/proc/spill_at(atom/target, part = 1)
	var/turf/floor = get_turf(target)
	if(!floor?.can_hold_puddle())
		floor = get_turf(get_holder())
	if(!floor || !total_volume)
		return
	var/list/spilled = list()
	var/list/spilled_data = list()
	for(var/datum/reagent/liquid AS in reagent_list)
		spilled[liquid.type] = liquid.volume * part
		if(liquid.data)
			spilled_data[liquid.type] = liquid.data
	floor.spill(spilled, spilled_data)

#undef PUDDLE_TILE_VOLUME
#undef PUDDLE_MAX_TILES
#undef PUDDLE_MAX_VOLUME
#undef PUDDLE_MIN_VOLUME
#undef PUDDLE_SLIP_VOLUME
#undef PUDDLE_LIMIT
