/*
 * Trenches, after the ones on IS12 Warfare and 40K Eipharius. Only the idea is theirs: IS12's art is all
 * rights reserved, so don't bring its sprites or sounds in.
 *
 * Right-clicking dirt, sand or snow with a shovel digs a trench tile, and digging the tile next to it
 * widens it. Shots and shrapnel pass over anyone down in one, unless they come from the same stretch of
 * trench or from right at its edge. Shooting out of a trench leaves you exposed for a few seconds.
 *
 * People climb out in a second or so, xenomorphs scramble out. Small vehicles roll over a gap one tile
 * wide, tanks over wider ones; anything wider and they drop in and have to grind their way out. Exosuits
 * always drop in, hard, and may trip, then slowly haul themselves up; TGMC mechs just hop in and out.
 * Right-clicking a trench tile with a shovel cuts it into a ramp, which lets everything in and out.
 *
 * The dirt dug out is left in piles beside it (TRENCH_DIRT a tile), and tipping as much back in fills the
 * trench and brings back the ground that was there.
 */

/// What trenches with something built over them were like, by "x,y,z", so they come back the same.
GLOBAL_LIST_EMPTY(covered_trenches)

/turf/open/floor/plating/ground/trench
	name = "trench"
	desc = "A deep, narrow cut in the ground, shored up with planks."
	icon = 'ntf_modular/icons/turf/trench.dmi'
	icon_state = "floor_1"
	color = "#8a6a4a"
	allow_construction = FALSE
	/// DIRT_TYPE_* it was dug in.
	var/dirt_type = DIRT_TYPE_GROUND
	/// Its edges have been cut down, so anything can walk or drive in and out.
	var/is_ramp = FALSE
	/// Dirt tipped back in so far, out of TRENCH_DIRT.
	var/fill = 0
	/// The ground it was dug in, given back when it's filled.
	var/old_type = /turf/open/floor/plating/ground/dirt
	var/old_icon_state
	var/old_dir
	var/old_baseturfs
	/// How churned up the grass was: its wear, stage and sprite variant.
	var/list/old_mud
	/// Being filled in for good.
	var/closing = FALSE

/turf/open/floor/plating/ground/trench/ramp
	name = "trench ramp"
	is_ramp = TRUE

/turf/open/floor/plating/ground/trench/Initialize(mapload)
	. = ..()
	icon_state = "floor_[rand(1, 4)]"
	if(mapload)
		AddElement(/datum/element/submerge)
	RegisterSignals(src, list(COMSIG_TURF_JUMP_ENDED_HERE, COMSIG_TURF_THROW_ENDED_HERE), PROC_REF(on_landed))
	update_appearance(UPDATE_OVERLAYS)

/turf/open/floor/plating/ground/trench/AfterChange(flags, oldType)
	. = ..()
	var/where = "[x],[y],[z]"
	var/list/kept = GLOB.covered_trenches[where]
	if(kept)
		GLOB.covered_trenches -= where
		for(var/detail in kept)
			vars[detail] = kept[detail]
	// Added after the change, or it would take the place of other things' signals on this turf.
	AddElement(/datum/element/submerge)
	// Whatever was here already is down in it now.
	for(var/atom/movable/thing as anything in src)
		if(!HAS_TRAIT(thing, TRAIT_NOSUBMERGE))
			thing.set_submerge_level(src, null, duration = 0.5 SECONDS)
	update_trenches_around(src)

// However it goes, the trenches next to it close their sides, and it's remembered in case it's only covered.
/turf/open/floor/plating/ground/trench/ChangeTurf(path, list/new_baseturfs, flags)
	var/list/kept
	if(!closing)
		kept = list()
		for(var/detail in list("name", "color", "dirt_type", "is_ramp", "fill", "old_type", "old_icon_state", "old_dir", "old_baseturfs", "old_mud"))
			kept[detail] = vars[detail]
	var/where = "[x],[y],[z]"
	. = ..()
	var/turf/changed = .
	if(!istype(changed))
		return
	if(!istype(changed, /turf/open/floor/plating/ground/trench))
		if(kept)
			GLOB.covered_trenches[where] = kept
		// Tall grass and the like still hides what's in it.
		if(changed.get_submerge_height())
			changed.AddElement(/datum/element/submerge)
			for(var/atom/movable/thing as anything in changed)
				if(!HAS_TRAIT(thing, TRAIT_NOSUBMERGE))
					thing.set_submerge_level(changed, null, duration = 0.1)
	update_trenches_around(changed)

/// Destroyed, it caves in, back to the ground it was dug in.
/turf/open/floor/plating/ground/trench/ScrapeAway(amount = 1, flags)
	if(!amount)
		return
	return fill_completely()

/turf/open/floor/plating/ground/trench/Destroy(force)
	UnregisterSignal(src, list(COMSIG_TURF_JUMP_ENDED_HERE, COMSIG_TURF_THROW_ENDED_HERE))
	RemoveElement(/datum/element/submerge)
	for(var/atom/movable/thing as anything in src)
		REMOVE_TRAIT(thing, TRAIT_NOSUBMERGE, TRENCH_TRAIT)
	return ..()

/turf/open/floor/plating/ground/trench/broken_states()
	return icon_state

/turf/open/floor/plating/ground/trench/get_dirt_type()
	return NO_DIRT

/turf/open/floor/plating/ground/trench/examine(mob/user)
	. = ..()
	. += span_notice((is_ramp ? "Its edges are cut down into a ramp." : "Right-click it with a shovel to cut a ramp into it."))
	if(fill)
		. += span_notice("It's been part filled in: [fill] of [TRENCH_DIRT] shovelfuls of dirt.")
	else
		. += span_notice("Tipping [TRENCH_DIRT] dirt into it would fill it in.")

/turf/open/floor/plating/ground/trench/get_submerge_height(turf_only = FALSE)
	. = ..()
	if(!turf_only)
		. += is_ramp ? 4 : 11

/turf/open/floor/plating/ground/trench/get_submerge_depth()
	return is_ramp ? -3 : -7

/// Draws the sides that aren't trench, and lets the tiles around it do the same.
/turf/open/floor/plating/ground/trench/update_overlays()
	. = ..()
	for(var/side in GLOB.cardinals)
		if(istype(get_step(src, side), /turf/open/floor/plating/ground/trench))
			continue
		var/mutable_appearance/edge = mutable_appearance(icon, "[is_ramp ? "ramp" : "side"]_[dir2text(side)]")
		if(is_ramp)
			edge.color = null // Takes the dirt's colour.
		else
			edge.appearance_flags = RESET_COLOR
		. += edge
	if(fill)
		var/mutable_appearance/heap = mutable_appearance(icon, fill > TRENCH_DIRT / 2 ? "pile_3" : "pile_2")
		. += heap

/proc/update_trenches_around(turf/where)
	for(var/turf/open/floor/plating/ground/trench/trench in RANGE_TURFS(1, where))
		trench.update_appearance(UPDATE_OVERLAYS)

/*
 * Digging and filling.
 */

/// Why a trench can't be dug here, or null if one can.
/turf/proc/get_trench_problem()
	return "You can't dig a trench in that."

/turf/open/get_trench_problem()
	if(!get_dirt_type())
		return ..()
	if(!allow_construction)
		return "You can't dig here."
	var/area/our_area = get_area(src)
	if(our_area.area_flags & NO_CONSTRUCTION)
		return "You can't dig here."
	for(var/obj/thing in src)
		if(istype(thing, /obj/hitbox) || isvehicle(thing))
			return "[thing] is in the way."
		if(thing.anchored && (thing.density || ismachinery(thing)))
			return "[thing] is in the way."
	return null

/// Digs this tile into a trench, leaving the dirt on `spoil`. Returns the trench.
/turf/open/proc/dig_trench(turf/spoil)
	var/dug_type = get_dirt_type()
	if(!dug_type)
		return null
	// The snow on top goes on a pile of its own; it's dirt underneath.
	if(dug_type == DIRT_TYPE_SNOW)
		drop_dirt(spoil, slayer * 5, DIRT_TYPE_SNOW)
		slayer = 0
		dug_type = DIRT_TYPE_GROUND
	var/ground_type = type
	var/ground_state = initial(icon_state) == icon_state ? null : icon_state
	var/ground_dir = dir
	var/list/ground_baseturfs = islist(baseturfs) ? baseturfs.Copy() : baseturfs
	var/turf/open/ground/grass/grass = src
	var/list/ground_mud
	if(istype(grass) && grass.moist)
		ground_mud = list(grass.mud_wear, grass.mud_stage, grass.mud_variant)
		if(grass.icon != initial(grass.icon))
			ground_state = null // The mud's, not the grass's.
	GLOB.covered_trenches -= "[x],[y],[z]"
	var/turf/open/floor/plating/ground/trench/trench = PlaceOnTop(/turf/open/floor/plating/ground/trench)
	trench.old_type = ground_type
	trench.old_icon_state = ground_state
	trench.old_dir = ground_dir
	trench.old_baseturfs = ground_baseturfs
	trench.old_mud = ground_mud
	trench.dirt_type = dug_type
	trench.color = GLOB.dirt_colours["[dug_type]"]
	drop_dirt(spoil || trench, TRENCH_DIRT, dug_type)
	update_trenches_around(trench)
	return trench

/turf/open/floor/plating/ground/trench/dig_trench(turf/spoil)
	return src

/// Cuts the edges down so vehicles can get in and out.
/turf/open/floor/plating/ground/trench/proc/make_ramp()
	if(is_ramp)
		return FALSE
	is_ramp = TRUE
	name = "trench ramp"
	playsound(src, 'sound/effects/thud.ogg', 40, TRUE, 6)
	// Lifts everyone and everything standing on it to the new level.
	for(var/atom/movable/stander as anything in src)
		if(HAS_TRAIT(stander, TRAIT_NOSUBMERGE) || !HAS_TRAIT(stander, TRAIT_SUBMERGED))
			continue
		is_ramp = FALSE
		stander.set_submerge_level(null, src, duration = 0.1)
		is_ramp = TRUE
		stander.set_submerge_level(src, null, duration = 0.2 SECONDS)
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/// Tips up to `amount` of dirt in. Returns how much of it went in.
/turf/open/floor/plating/ground/trench/proc/fill_in(amount, mob/user)
	. = min(amount, TRENCH_DIRT - fill)
	if(. <= 0)
		return 0
	if(fill + . >= TRENCH_DIRT)
		for(var/atom/movable/thing as anything in src)
			if(isliving(thing) || isvehicle(thing) || istype(thing, /obj/hitbox))
				if(user)
					to_chat(user, span_warning("You can't bury [thing]!"))
				return 0
	fill += .
	playsound(src, SFX_RUSTLE, 40, TRUE, 6)
	if(fill >= TRENCH_DIRT)
		user?.visible_message(span_notice("[user] fills in [src]."))
		fill_completely()
		return
	update_appearance(UPDATE_OVERLAYS)

/// Shovels dirt back out of a part filled trench.
/turf/open/floor/plating/ground/trench/proc/dig_out_fill(obj/item/tool/shovel/shovel, mob/user)
	playsound(user, 'sound/effects/thud.ogg', 40, TRUE, 6)
	if(!do_after(user, shovel.shovelspeed, NONE, src, BUSY_ICON_BUILD) || shovel.dirt_amt || fill <= 0)
		return
	shovel.dirt_amt = min(fill, shovel.dirt_amt_per_dig)
	shovel.dirt_type = dirt_type
	fill -= shovel.dirt_amt
	shovel.update_appearance(UPDATE_ICON)
	update_appearance(UPDATE_OVERLAYS)

/// Puts the old ground back, and returns it.
/turf/open/floor/plating/ground/trench/proc/fill_completely()
	var/ground_state = old_icon_state
	var/ground_dir = old_dir
	var/ground_baseturfs = old_baseturfs
	var/list/ground_mud = old_mud
	closing = TRUE
	var/turf/open/ground = ChangeTurf(old_type, ground_baseturfs)
	if(ground_baseturfs)
		ground.baseturfs = ground_baseturfs
	if(ground_dir)
		ground.setDir(ground_dir)
	var/turf/open/ground/grass/grass = ground
	if(istype(grass) && ground_mud)
		grass.mud_wear = ground_mud[1]
		grass.mud_variant = ground_mud[3]
		if(grass.mud_stage != ground_mud[2])
			grass.set_mud_stage(ground_mud[2])
	if(istype(ground, /turf/open/floor/plating/ground/snow))
		// The snow that was on it is in a pile somewhere.
		var/turf/open/floor/plating/ground/snow/cleared = ground
		cleared.slayer = 0
		cleared.update_appearance()
		cleared.update_sides()
	else if(ground_state)
		ground.icon_state = ground_state
	return ground

/// Where dirt dug out of `target` by `digger` goes: beside the trench, on the digger's side if there's room.
/proc/get_spoil_turf(turf/target, atom/digger)
	var/turf/digger_turf = get_turf(digger)
	if(digger_turf != target && isopenturf(digger_turf) && !istype(digger_turf, /turf/open/floor/plating/ground/trench))
		return digger_turf
	for(var/side in GLOB.alldirs)
		var/turf/beside = get_step(target, side)
		if(isopenturf(beside) && !istype(beside, /turf/open/floor/plating/ground/trench) && !isspaceturf(beside) && !istype(beside, /turf/open/liquid))
			return beside
	return digger_turf

/*
 * Getting in and out.
 */

/turf/open/floor/plating/ground/trench/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	var/obj/vehicle/vehicle = arrived
	var/bridging = istype(vehicle) && (vehicle.hovers_over_trenches() || (!is_ramp && vehicle.spans_trench(src, get_dir(old_loc, src) || vehicle.dir)))
	if(bridging)
		ADD_TRAIT(vehicle, TRAIT_NOSUBMERGE, TRENCH_TRAIT)
	. = ..()
	if(bridging || is_ramp || istype(old_loc, /turf/open/floor/plating/ground/trench))
		return
	drop_in(arrived)

/turf/open/floor/plating/ground/trench/Exited(atom/movable/gone, direction)
	. = ..()
	if(HAS_TRAIT_FROM(gone, TRAIT_NOSUBMERGE, TRENCH_TRAIT))
		REMOVE_TRAIT(gone, TRAIT_NOSUBMERGE, TRENCH_TRAIT)

/turf/open/floor/plating/ground/trench/proc/on_landed(datum/source, atom/movable/lander)
	SIGNAL_HANDLER
	if(ismovable(lander) && !is_ramp)
		drop_in(lander)

/// Something arrives over the edge.
/turf/open/floor/plating/ground/trench/proc/drop_in(atom/movable/arrived)
	if(arrived.throwing || HAS_TRAIT(arrived, TRAIT_NOSUBMERGE) || (arrived.status_flags & INCORPOREAL))
		return
	if(ishuman(arrived))
		var/mob/living/carbon/human/dropper = arrived
		dropper.next_move_slowdown += 2
		return
	if(isvehicle(arrived))
		var/obj/vehicle/vehicle = arrived
		INVOKE_ASYNC(vehicle, TYPE_PROC_REF(/obj/vehicle, drop_into_trench), src)

/turf/open/floor/plating/ground/trench/Exit(atom/movable/leaving, direction, list/knownblockers = list())
	if(holds(leaving, direction))
		return FALSE
	return ..()

/// TRUE if `leaving` can't just walk out towards `direction`. Starts it climbing if it can climb.
/// `steering` is what its driver is pressing, if that isn't the way it's going.
/turf/open/floor/plating/ground/trench/proc/holds(atom/movable/leaving, direction, steering = direction)
	if(is_ramp || leaving.throwing || HAS_TRAIT(leaving, TRAIT_LEAVING_TRENCH) || HAS_TRAIT(leaving, TRAIT_NOSUBMERGE) || (leaving.status_flags & INCORPOREAL))
		return FALSE
	var/turf/beyond = get_step(src, direction)
	if(!beyond || istype(beyond, /turf/open/floor/plating/ground/trench))
		return FALSE
	// Dragged out.
	if(leaving.moving_from_pull || leaving.pulledby)
		return FALSE
	if(isliving(leaving))
		var/mob/living/climber = leaving
		if(climber.buckled)
			return FALSE
		// Claws make short work of it, and those without a player behind them can't hold a key down.
		if(!ishuman(climber) || !climber.client)
			climber.next_move_slowdown += 3
			return FALSE
		if(!beyond.density && !LAZYLEN(climber.do_actions))
			INVOKE_ASYNC(src, PROC_REF(climb_out), climber, direction)
		return TRUE
	if(isvehicle(leaving))
		var/obj/vehicle/vehicle = leaving
		if(!vehicle.gets_stuck_in_trench())
			return FALSE
		if(!beyond.density && !HAS_TRAIT(vehicle, TRAIT_CLIMBING_TRENCH))
			INVOKE_ASYNC(vehicle, TYPE_PROC_REF(/obj/vehicle, climb_out_of_trench), src, steering)
		return TRUE
	return FALSE

/turf/open/floor/plating/ground/trench/proc/climb_out(mob/living/climber, direction)
	if(!do_after(climber, TRENCH_CLIMB_TIME, IGNORE_HELD_ITEM, src, BUSY_ICON_GENERIC) || climber.loc != src)
		return
	ADD_TRAIT(climber, TRAIT_LEAVING_TRENCH, TRENCH_TRAIT)
	climber.Move(get_step(src, direction), direction)
	REMOVE_TRAIT(climber, TRAIT_LEAVING_TRENCH, TRENCH_TRAIT)

/*
 * Vehicles.
 */

/obj/vehicle
	/// Widest trench it drives straight over, in tiles.
	var/trench_span = 1
	/// How long it takes to climb out of one.
	var/trench_climb_time = TRENCH_CLIMB_TIME_VEHICLE

/obj/vehicle/sealed/armored
	trench_climb_time = TRENCH_CLIMB_TIME_ARMORED

// On legs: there's nothing to bridge a gap with.
/obj/vehicle/sealed/mecha
	trench_span = 0
	trench_climb_time = TRENCH_CLIMB_TIME_MECH

/// Widest trench it can drive over: for one with a hitbox, a tile less than its length.
/obj/vehicle/proc/get_trench_span()
	return hitbox ? max(trench_span, round(max(hitbox.vehicle_length, hitbox.vehicle_width) / world.icon_size) - 1) : trench_span

/// TRUE if it's long enough to pass over `trench` going `direction` instead of dropping in.
/obj/vehicle/proc/spans_trench(turf/trench, direction)
	if(hovers_over_trenches())
		return TRUE
	var/span = get_trench_span()
	if(!span)
		return FALSE
	var/across = get_trench_width(trench, direction, span + 1)
	// Anything wider than a tile straddles a narrow trench it's driving along, too.
	if(span > 1)
		across = min(across, get_trench_width(trench, turn(direction, 90), span + 1))
	return across <= span

/// TRUE for hover tanks, hover bikes and flying drones, which float over any trench as they do over barricades.
/obj/vehicle/proc/hovers_over_trenches()
	return !!(initial(pass_flags) & PASS_DEFENSIVE_STRUCTURE)

// A vehicle long enough to cross a trench goes over the heads of anyone down in it.
/mob/living/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	var/turf/open/floor/plating/ground/trench/trench = loc
	if(. || !istype(trench) || trench.is_ramp)
		return
	var/obj/vehicle/vehicle = mover
	if(isliving(mover)) // Whoever's riding it goes over with it.
		var/mob/living/rider = mover
		vehicle = rider.buckled
	if(!istype(vehicle))
		return
	var/heading = get_dir(vehicle, src)
	if(!heading || ISDIAGONALDIR(heading)) // Off to one side of something wide.
		heading = vehicle.dir
	return vehicle.spans_trench(trench, heading)

/// How many tiles of trench run through `trench` along `direction`, counting no further than `limit`.
/proc/get_trench_width(turf/trench, direction, limit = 6)
	. = 1
	for(var/way in list(direction, REVERSE_DIR(direction)))
		var/turf/next = get_step(trench, way)
		while(. < limit && istype(next, /turf/open/floor/plating/ground/trench))
			.++
			next = get_step(next, way)

/// FALSE for vehicles that step in and out of trenches freely, and ones with nobody driving.
/obj/vehicle/proc/gets_stuck_in_trench()
	return length(return_drivers()) > 0

/obj/vehicle/sealed/mecha/combat/greyscale/gets_stuck_in_trench()
	return FALSE

/// It goes over the edge.
/obj/vehicle/proc/drop_into_trench(turf/open/floor/plating/ground/trench/trench)
	visible_message(span_danger("[src] drops into [trench] with a crash!"))
	playsound(src, 'sound/effects/metal_crash.ogg', 60, TRUE)
	take_damage(TRENCH_FALL_DAMAGE, BRUTE, 0, FALSE)
	for(var/mob/living/rider in return_occupants())
		shake_camera(rider, 3, 2)

/obj/vehicle/sealed/mecha/combat/greyscale/drop_into_trench(turf/open/floor/plating/ground/trench/trench)
	return

/obj/vehicle/sealed/mecha/modular/drop_into_trench(turf/open/floor/plating/ground/trench/trench)
	// Lands in it at the end of a jump instead. Spider legs climb down.
	if(jumping || get_crawling_legs())
		return
	momentum = 0
	pending_hit_zone = pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG) // Lands on its legs.
	. = ..()
	if(!QDELETED(src))
		try_topple(TRENCH_FALL_TOPPLE, "drops into [trench]", MECH_FLIP_FRONT)

/obj/vehicle/sealed/mecha/modular/on_jump_land_finish()
	var/was_jumping = jumping
	. = ..()
	var/turf/open/floor/plating/ground/trench/trench = loc
	if(was_jumping && !jumping && istype(trench) && !trench.is_ramp)
		drop_into_trench(trench)

/// Works its way out towards `direction`.
/obj/vehicle/proc/climb_out_of_trench(turf/open/floor/plating/ground/trench/trench, direction)
	var/list/drivers = return_drivers()
	if(!length(drivers))
		return
	var/mob/living/driver = drivers[1]
	if(LAZYLEN(driver.do_actions))
		return
	ADD_TRAIT(src, TRAIT_CLIMBING_TRENCH, TRENCH_TRAIT)
	visible_message(span_notice("[src] starts hauling itself out of [trench]."))
	playsound(src, 'sound/mecha/hydraulic.ogg', 40, TRUE)
	var/done = do_after(driver, trench_climb_time * get_trench_climb_multiplier(), IGNORE_HELD_ITEM, src, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_keep_climbing_trench), trench))
	REMOVE_TRAIT(src, TRAIT_CLIMBING_TRENCH, TRENCH_TRAIT)
	if(!done || QDELETED(src))
		return
	ADD_TRAIT(src, TRAIT_LEAVING_TRENCH, TRENCH_TRAIT)
	step_out_of_trench(driver, direction)
	REMOVE_TRAIT(src, TRAIT_LEAVING_TRENCH, TRENCH_TRAIT)

/obj/vehicle/proc/can_keep_climbing_trench(turf/trench)
	return loc == trench

/obj/vehicle/proc/get_trench_climb_multiplier()
	return 1

/obj/vehicle/proc/step_out_of_trench(mob/living/driver, direction)
	Move(get_step(src, direction), direction)

// Armoured vehicles don't use Move(), so the edge of a trench has to be asked first.
/obj/vehicle/sealed/armored/vehicle_move(mob/living/user, direction)
	var/turf/open/floor/plating/ground/trench/trench = loc
	if(istype(trench))
		var/heading = get_heading(direction)
		if(heading && trench.holds(src, heading, direction))
			return FALSE
	return ..()

/// Which way its middle would go if its driver pressed `direction`, or null if it would only turn.
/obj/vehicle/sealed/armored/proc/get_heading(direction)
	// Trucks go forwards, go backwards and turn, whichever way they face.
	if(istype(hitbox, /obj/hitbox/two_three))
		switch(direction)
			if(NORTH)
				return dir
			if(SOUTH)
				return REVERSE_DIR(dir)
			if(NORTHEAST)
				return turn(dir, -45)
			if(SOUTHEAST)
				return turn(dir, -135)
		return null
	return (direction == dir || direction == REVERSE_DIR(dir)) ? direction : null

/obj/vehicle/sealed/armored/step_out_of_trench(mob/living/driver, direction)
	vehicle_move(driver, direction)

/obj/vehicle/sealed/mecha/modular/can_keep_climbing_trench(turf/trench)
	return ..() && !flipped && power == MECH_POWER_ON && get_working_leg_sides()

// Spider legs walk up the side, and a lame leg makes slow work of it.
/obj/vehicle/sealed/mecha/modular/get_trench_climb_multiplier()
	if(get_crawling_legs())
		return 0.4
	return get_working_leg_sides() < 2 ? 2 : 1

/*
 * Cover.
 */

/mob/living
	/// Shooting out of a trench leaves them exposed until then.
	var/trench_exposed_until = 0

/// TRUE if `proj` goes over `target`'s head, down in a trench.
/proc/trench_covers(atom/movable/target, atom/movable/projectile/proj)
	var/turf/open/floor/plating/ground/trench/trench = target.loc
	if(!istype(trench) || HAS_TRAIT(target, TRAIT_NOSUBMERGE))
		return FALSE
	var/turf/origin = proj.starting_turf
	// From right at the edge, you can shoot down into it.
	if(!origin || get_dist(origin, trench) <= 1 || shares_trench(origin, trench))
		return FALSE
	var/cover = TRENCH_COVER
	if(trench.is_ramp)
		cover = TRENCH_COVER_PARTIAL
	if(isliving(target))
		var/mob/living/hider = target
		if(hider.mob_size >= MOB_SIZE_BIG)
			cover = TRENCH_COVER_PARTIAL
		if(hider.trench_exposed_until > world.time)
			cover = min(cover, TRENCH_COVER_EXPOSED)
	else if(isvehicle(target))
		cover = TRENCH_COVER_PARTIAL
	return prob(cover)

/// TRUE if a straight line between the two stays in a trench all the way.
/proc/shares_trench(turf/origin, turf/end)
	if(!istype(origin, /turf/open/floor/plating/ground/trench))
		return FALSE
	for(var/turf/between as anything in get_line(origin, end))
		if(!istype(between, /turf/open/floor/plating/ground/trench))
			return FALSE
	return TRUE

/mob/living/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	return !trench_covers(src, proj) && ..()

/obj/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	return !trench_covers(src, proj) && ..()

/obj/vehicle/sealed/mecha/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	return !trench_covers(src, proj) && ..()

/// Shooting out of a trench means putting your head up.
/proc/note_trench_shooter(mob/living/shooter)
	if(isliving(shooter) && IN_TRENCH(shooter))
		shooter.trench_exposed_until = world.time + TRENCH_EXPOSED_TIME

/atom/movable/projectile/fire_at(atom/target, mob/living/shooter, atom/source, range, speed, angle, recursivity, suppress_light = FALSE, atom/loc_override = source, scan_loc = FALSE)
	note_trench_shooter(shooter)
	return ..()

/atom/movable/projectile/hitscan/fire_at(atom/target, mob/living/shooter, atom/source, range, speed, angle, recursivity, suppress_light, atom/loc_override = source, scan_loc = FALSE)
	note_trench_shooter(shooter)
	return ..()
