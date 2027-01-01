/obj/item/mech_part/legs
	/// How well these legs jump. Zero: they can't, beyond a hop on the spot (they clamber instead).
	var/jump_agility = 0
	/// Crawls over low cover instead of jumping (spider legs), with jump_agility as its agility.
	var/crawls = FALSE

/obj/vehicle/sealed/mecha/modular
	/// In the air.
	var/jumping = FALSE
	/// Steps still to take in the air this jump.
	var/jump_steps_left = 0
	/// Low cover cleared this jump, each a chance to come down badly.
	var/jump_cleared = 0
	/// Jump potential of the jump in progress.
	var/jump_potential = 0
	/// This jump slammed into something, and has had its fall chance already.
	var/jump_slammed = FALSE
	/// Crawling or clambering over something.
	var/climbing = FALSE
	/// Steps taken in a row in the same direction, up to MECH_JUMP_MAX_MOMENTUM.
	var/momentum = 0
	/// When the last step was taken.
	var/last_step_time = 0
	/// Direction of the last step.
	var/last_step_dir = 0
	/// Spider legs crawl over low cover they walk into.
	var/auto_crawl = TRUE
	/// Pivot turning, set by the pilot, or null for what the legs do by default.
	var/pivot_turn_choice

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	if(.)
		RegisterSignal(M, COMSIG_KB_LIVING_JUMP_DOWN, PROC_REF(on_pilot_jump), override = TRUE)

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	UnregisterSignal(M, COMSIG_KB_LIVING_JUMP_DOWN)
	return ..()

/obj/vehicle/sealed/mecha/modular/proc/on_pilot_jump(mob/living/pilot)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(try_jump), pilot)

// Steps build up a run-up; nothing moves the exosuit by hand while it's in the air or climbing.
/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(climbing)
		return FALSE
	var/turf/next
	var/had_cover = FALSE
	if(jumping && !COOLDOWN_FINISHED(src, cooldown_vehicle_move))
		return FALSE
	if(jumping && jump_steps_left <= 0)
		// A hop or a collision still stops movement until the timed landing.
		if(!jump_potential || jump_slammed)
			return FALSE
		touch_down()
		if(flipped || !(user in occupants))
			return FALSE
	if(jumping)
		next = get_step(src, direction)
		if(next && direction == dir)
			if(!jump_through_windows(next))
				jump_slammed = TRUE
				jump_steps_left = 0
				return FALSE
			had_cover = !!get_low_cover(next)
	var/atom/old_loc = loc
	// Checked after any landing above, so a landing on cover carries on over the cover next to it.
	var/walking_over = !jumping && can_walk_over_cover(direction)
	if(walking_over)
		add_pass_flags(PASS_LOW_STRUCTURE, MECHA_JUMP_TRAIT)
	. = ..()
	if(walking_over)
		remove_pass_flags(PASS_LOW_STRUCTURE, MECHA_JUMP_TRAIT)
	if(loc == old_loc)
		return
	if(jumping)
		jump_steps_left--
		if(had_cover)
			jump_cleared++
	var/in_stride = (direction == last_step_dir) && (world.time - last_step_time <= move_delay * 2 + 2)
	momentum = in_stride ? min(momentum + 1, MECH_JUMP_MAX_MOMENTUM) : 1
	last_step_time = world.time
	last_step_dir = direction

// Spider legs with auto crawl on crawl over low cover they walk into.
/obj/vehicle/sealed/mecha/modular/Bump(atom/obstacle)
	if(auto_crawl && !jumping && !climbing && ismovable(obstacle) && is_low_cover(obstacle) && get_crawling_legs())
		var/list/drivers = return_drivers()
		if(length(drivers))
			INVOKE_ASYNC(src, PROC_REF(climb_over_cover), drivers[1], get_turf(obstacle))
			return
	return ..()

/// TRUE for cover low enough to jump, crawl or clamber over: tables, window frames, railings.
/proc/is_low_cover(atom/movable/thing)
	return thing.density && thing.is_jumpable()

/// The low cover on `target` blocking the way, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_low_cover(turf/target)
	for(var/atom/movable/thing in target)
		if(is_low_cover(thing))
			return thing

/// TRUE for cover with a top to stand on: tables and window frames, but not railings or flipped tables.
/proc/is_walkable_cover(atom/movable/thing)
	return thing.density && (thing.allow_pass_flags & PASS_WALKOVER) && !(thing.atom_flags & ON_BORDER)

/// TRUE if the exosuit is standing on low cover and can walk straight onto more of it, as people can.
/obj/vehicle/sealed/mecha/modular/proc/can_walk_over_cover(direction)
	if(!isturf(loc) || !direction || ISDIAGONALDIR(direction))
		return FALSE
	var/on_cover = FALSE
	for(var/atom/movable/thing in loc)
		if(!thing.density || thing == src)
			continue
		// Anything along the edge between the two still has to be jumped.
		if((thing.atom_flags & ON_BORDER) && (thing.dir & direction))
			return FALSE
		if(is_walkable_cover(thing))
			on_cover = TRUE
	if(!on_cover)
		return FALSE
	var/cover_ahead = FALSE
	for(var/atom/movable/thing in get_step(src, direction))
		if(!thing.density)
			continue
		if((thing.atom_flags & ON_BORDER) && (thing.dir & REVERSE_DIR(direction)))
			return FALSE
		if(is_walkable_cover(thing))
			cover_ahead = TRUE
	return cover_ahead

/// The working legs, if they're spider legs (they crawl), or null.
/obj/vehicle/sealed/mecha/modular/proc/get_crawling_legs()
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		if(leg.crawls && leg.is_functional())
			return leg

/**
 * How well the exosuit can jump (or crawl) right now: the worst working leg's agility, scaled by
 * the exosuit's weight and, unless crawling, its run-up. Light legs on a light exosuit at full tilt
 * come to about 4.5; at a standstill, or on a mid-weight exosuit, nearer 3; combat legs, 1 to 2.
 */
/obj/vehicle/sealed/mecha/modular/proc/get_jump_potential(crawling = FALSE)
	if(get_working_leg_sides() < 2)
		return 0
	var/agility = INFINITY
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		agility = min(agility, leg.jump_agility)
	if(!agility || agility == INFINITY)
		return 0
	var/weight = clamp(MECH_JUMP_LIGHT_MASS / max(get_tow_mass(), 1), 0.3, 1.2)
	if(crawling)
		return agility * weight
	// A run-up counts only while it's still going.
	var/stride = (world.time - last_step_time <= move_delay * 2 + 2) ? momentum : 0
	var/run_up = 0.7 + 0.1 * stride
	return agility * weight * run_up

/// Chance, in percent, of a fall clearing one obstacle at `potential`.
/proc/mech_jump_risk(potential)
	return max(0, (MECH_JUMP_SAFE_POTENTIAL - potential) * MECH_JUMP_RISK_PER_POINT)

/// The jump key: a jump, a hop on the spot, or a clamber over the low cover ahead, by the legs.
/obj/vehicle/sealed/mecha/modular/proc/try_jump(mob/living/pilot)
	if(jumping || climbing || flipped || power != MECH_POWER_ON || !(pilot in occupants) || pilot.stat != CONSCIOUS)
		return FALSE
	if(TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_JUMP) || check_legs_locked(pilot))
		return FALSE
	if(get_working_leg_sides() < 2)
		balloon_alert(pilot, "legs can't take it")
		return FALSE
	var/turf/ahead = get_step(src, dir)
	if(get_crawling_legs())
		if(ahead && get_low_cover(ahead))
			return climb_over_cover(pilot, ahead)
		balloon_alert(pilot, "spider legs can't jump")
		return FALSE
	var/potential = get_jump_potential()
	if(potential < MECH_JUMP_MIN_POTENTIAL)
		if(ahead && get_low_cover(ahead))
			return climb_over_cover(pilot, ahead)
		return hop()
	return jump(potential)

/// Uses the shared animation and jump timer, with an early landing for modular exosuits.
/datum/component/jump/modular_mech
	/// An early landing already ran. The original timer still needs to fire once.
	var/awaiting_landing_timer = FALSE

/datum/component/jump/modular_mech/proc/land_early()
	awaiting_landing_timer = TRUE
	end_jump(parent, jumper_allow_pass_flags, early = TRUE)

/datum/component/jump/modular_mech/end_jump(atom/movable/jumper, old_pass_flags, early = FALSE)
	if(awaiting_landing_timer && !early)
		awaiting_landing_timer = FALSE
		return
	return ..(jumper, old_pass_flags)

/// Only try_jump() drives this component, so the pilot's jump key checks the legs first.
/obj/vehicle/sealed/mecha/modular/proc/get_jump_component()
	var/datum/component/jump/modular_mech/jumper = GetExactComponent(/datum/component/jump/modular_mech)
	if(!jumper)
		jumper = AddComponent(/datum/component/jump/modular_mech)
		jumper.UnregisterSignal(src, COMSIG_VEHICLE_GRANT_CONTROL_FLAG)
	return jumper

/// A hop on the spot: all the jump some legs have in them.
/obj/vehicle/sealed/mecha/modular/proc/hop()
	jump_potential = 0
	return leave_ground(0, 0.4 SECONDS, 5, NONE)

/**
 * Leaps into the air with `potential`. The jump moves nothing by itself: the pilot steers it, and it
 * carries the exosuit two steps on a long jump, one otherwise, over low cover and through weak
 * windows (see vehicle_move()). The landing follows the last airborne step at walking cadence.
 */
/obj/vehicle/sealed/mecha/modular/proc/jump(potential)
	var/reach = potential >= MECH_JUMP_LONG_POTENTIAL ? 2 : 1
	jump_potential = potential
	// Include whatever remains of the current ground step, then time the arc to the air steps.
	var/air_time = COOLDOWN_TIMELEFT(src, cooldown_vehicle_move) + reach * max(move_delay, world.tick_lag) + world.tick_lag
	return leave_ground(reach, air_time, 8 + 4 * reach, PASS_LOW_STRUCTURE|PASS_FIRE|PASS_TANK)

/// Jumps with NTF's jump component, `steps` steps of steering, and the pass flags it gets in the air.
/obj/vehicle/sealed/mecha/modular/proc/leave_ground(steps, air_time, height, air_pass_flags)
	var/datum/component/jump/modular_mech/jumper = get_jump_component()
	if(jumper.awaiting_landing_timer)
		return FALSE
	jumper.set_vars(air_time, MECH_JUMP_COOLDOWN, 0, height, null, JUMP_SHADOW, air_pass_flags)
	jumping = TRUE
	jump_steps_left = steps
	jump_cleared = 0
	jump_slammed = FALSE
	TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_JUMP, MECH_JUMP_COOLDOWN)
	jumper.do_jump(src)
	return TRUE

/// Land before the next ground step so it uses ordinary collision rules and step sounds.
/obj/vehicle/sealed/mecha/modular/proc/touch_down()
	if(!jumping)
		return
	var/datum/component/jump/modular_mech/jumper = get_jump_component()
	jumper.land_early()

// Landing: NTF's dust and stomp, then a clumsy jump can come down badly on whatever it cleared.
/obj/vehicle/sealed/mecha/modular/on_jump_land_async()
	. = ..()
	INVOKE_ASYNC(src, PROC_REF(on_jump_land_finish))

/obj/vehicle/sealed/mecha/modular/proc/on_jump_land_finish()
	if(!jumping)
		return
	jumping = FALSE
	jump_steps_left = 0
	var/cleared = jump_cleared
	jump_cleared = 0
	if(jump_slammed || !jump_potential)
		momentum = 0
		return
	for(var/i in 1 to cleared)
		if(try_topple(mech_jump_risk(jump_potential), "lands badly", MECH_FLIP_FRONT))
			momentum = 0
			break

/**
 * Before a jump carries the exosuit onto `next`: crashes through the windows in the way, if they're
 * no stronger than a reinforced window. Anything stronger stops the jump: the exosuit slams into it,
 * and may go over. Returns FALSE if the jump stops here.
 */
/obj/vehicle/sealed/mecha/modular/proc/jump_through_windows(turf/next)
	var/list/obj/structure/window/in_the_way = list()
	var/travel = get_dir(loc, next)
	for(var/obj/structure/window/window in next)
		if(window.density && (window.is_full_window() || window.dir == REVERSE_DIR(travel)))
			in_the_way += window
	for(var/obj/structure/window/window in loc)
		if(window.density && !window.is_full_window() && window.dir == travel)
			in_the_way += window
	for(var/obj/structure/window/window as anything in in_the_way)
		if(window.max_integrity > MECH_JUMP_WINDOW_BREAK_INTEGRITY || (window.resistance_flags & (INDESTRUCTIBLE|UNACIDABLE)))
			slam_into(window)
			return FALSE
		visible_message(span_danger("[src] crashes through [window]!"))
		window.deconstruct(FALSE)
	// Walls and anything else solid stop the jump too.
	if(next.density)
		slam_into(next)
		return FALSE
	return TRUE

/// Slams into `obstacle` mid-jump.
/obj/vehicle/sealed/mecha/modular/proc/slam_into(atom/obstacle)
	visible_message(span_danger("[src] slams into [obstacle]!"))
	playsound(src, 'sound/effects/metal_crash.ogg', 70, TRUE)
	take_damage(MECH_JUMP_SLAM_DAMAGE, BRUTE, MELEE)
	momentum = 0 // Stopped dead: it can't fall on through what it hit.
	try_topple(MECH_JUMP_SLAM_TOPPLE, "slams into [obstacle]", MECH_FLIP_BACK)

/**
 * Crawls (spider legs) or clambers (everything else) over the low cover on `target`. Crawling goes
 * by the same jump potential as a jump, and risks a fall the same way. Clambering is slow, fails
 * often and can end with the exosuit on its side.
 */
/obj/vehicle/sealed/mecha/modular/proc/climb_over_cover(mob/living/pilot, turf/target)
	if(jumping || climbing || flipped || power != MECH_POWER_ON || !target)
		return FALSE
	var/atom/movable/cover = get_low_cover(target)
	if(!cover || get_dist(src, target) != 1)
		return FALSE
	var/crawling = !!get_crawling_legs()
	if(crawling && get_jump_potential(TRUE) < MECH_JUMP_MIN_POTENTIAL)
		balloon_alert(pilot, "too heavy to crawl over")
		return FALSE
	climbing = TRUE
	setDir(get_dir(src, target))
	visible_message(span_notice("[src] starts to [crawling ? "crawl" : "clamber"] over [cover]."))
	var/done = do_after(pilot, crawling ? MECH_CRAWL_TIME : MECH_CLIMB_TIME, NONE, src, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_keep_climbing), pilot, target))
	climbing = FALSE
	if(!done)
		return FALSE
	if(!crawling && prob(MECH_CLIMB_FAIL_CHANCE))
		visible_message(span_warning("[src] can't get a footing on [cover]!"))
		try_topple(MECH_CLIMB_FAIL_TOPPLE, "loses its footing on [cover]", MECH_FLIP_BACK)
		return FALSE
	add_pass_flags(PASS_LOW_STRUCTURE, MECHA_JUMP_TRAIT)
	Move(target, get_dir(src, target))
	remove_pass_flags(PASS_LOW_STRUCTURE, MECHA_JUMP_TRAIT)
	if(loc != target)
		return FALSE
	playsound(src, 'sound/mecha/mechstep.ogg', 50, TRUE)
	try_topple(crawling ? mech_jump_risk(get_jump_potential(TRUE)) : MECH_CLIMB_TOPPLE, "topples off [cover]", MECH_FLIP_FRONT)
	return TRUE

/obj/vehicle/sealed/mecha/modular/proc/can_keep_climbing(mob/living/pilot, turf/target)
	return !flipped && power == MECH_POWER_ON && (pilot in occupants) && get_dist(src, target) == 1 && get_low_cover(target)
