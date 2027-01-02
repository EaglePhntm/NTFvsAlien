/// Fastest speed band the vehicle can manage in its current state, 0 if it can't move under its own power
/datum/realspace_vehicle/proc/get_top_speed()
	var/fuelled = FALSE
	var/geared = FALSE
	var/working_wheels = 0
	var/obj/structure/realspace/part/engine/engine
	for(var/obj/structure/realspace/part/part in pieces)
		if(part.broken)
			continue
		if(istype(part, /obj/structure/realspace/part/wheel))
			working_wheels++
		else if(istype(part, /obj/structure/realspace/part/fuel_tank))
			fuelled ||= part.reagents.total_volume > 0
		else if(istype(part, /obj/structure/realspace/part/engine))
			engine ||= part
		else if(istype(part, /obj/structure/realspace/part/gearbox))
			geared = TRUE
	if(!fuelled || !engine || !wheel_slots)
		return 0
	// All wheels gives full speed, three in four a band less, half of them a crawl, and less than that nothing.
	. = clamp(FLOOR(working_wheels / wheel_slots * 4, 1) - 1, 0, length(step_delays))
	if(engine.obj_integrity < engine.max_integrity * 0.5)
		. = min(., 2)
	if(!geared)
		. = min(., 1)

/datum/realspace_vehicle/proc/use_fuel(amount)
	for(var/obj/structure/realspace/part/fuel_tank/tank AS in get_pieces(/obj/structure/realspace/part/fuel_tank))
		if(tank.reagents.remove_reagent(/datum/reagent/fuel, amount))
			return

/*
 * Steering. Pressing to a side while moving shifts the vehicle one tile over without turning it, and holding the key for
 * longer turns it. Standing still it turns at once.
 */
/datum/realspace_vehicle
	/// Side the driver is steering to
	var/steer_dir = NONE
	/// When they started
	var/steer_since = 0
	/// Side to move over to with the next step
	var/lane_change = NONE
	/// Direction the driver was still holding when we turned out of it. Doesn't count as steering until they let go.
	var/turned_from = NONE
	/// When the next step is due
	var/next_drive = 0
	/// Speed band the vehicle keeps to by itself, -1 is reverse
	var/throttle = 0
	/// Whether the brakes come on whenever nothing is driving the vehicle. Without them it rolls on for much longer.
	var/auto_brake = TRUE
	/// Steps taken since it last lost a speed band
	var/steps_slowing = 0

/// Moves the throttle lever. It stays where it's put, so the vehicle keeps going without anybody on the pedals.
/datum/realspace_vehicle/proc/set_throttle(new_throttle, mob/living/user)
	new_throttle = clamp(new_throttle, -1, length(step_delays))
	if(new_throttle == throttle)
		return
	if(new_throttle && !speed && !start_engine())
		user?.balloon_alert(user, get_start_problem())
		return
	throttle = new_throttle
	if(throttle > 1 && !get_working_part(/obj/structure/realspace/part/gearbox))
		user?.balloon_alert(user, "gearbox is broken, stuck in first!")
	else
		user?.balloon_alert(user, "throttle: [get_throttle_text()]")
	playsound(footprint[1], 'sound/machines/click.ogg', 25, TRUE)
	update_controls()
	if(!drive_timer)
		drive_tick()

/datum/realspace_vehicle/proc/get_throttle_text()
	if(!throttle)
		return "off"
	return throttle < 0 ? "reverse" : "[throttle] of [length(step_delays)]"

/// Loses a speed band every so many steps
/datum/realspace_vehicle/proc/slow_down(braking)
	if(!speed)
		return
	steps_slowing++
	// Heavier vehicles take longer to stop
	if(steps_slowing < (braking ? max(round(mass / 2), 1) : mass))
		return
	steps_slowing = 0
	speed--

/// Called for as long as the driver holds a movement key
/datum/realspace_vehicle/proc/handle_input(direction)
	var/steer = direction & ~(dir|REVERSE_DIR(dir))
	if(world.time - last_input > REALSPACE_INPUT_TIME)
		steer_dir = NONE
		turned_from = NONE
	if(steer != turned_from)
		turned_from = NONE
	if(turned_from)
		steer = NONE
	if(steer != steer_dir)
		steer_dir = steer
		steer_since = world.time
		if(steer && speed)
			lane_change = steer
	input_dir = direction
	last_input = world.time
	if(!drive_timer)
		drive_tick()

/// One beat of driving. Reschedules itself for as long as the vehicle is moving or being driven.
/datum/realspace_vehicle/proc/drive_tick()
	drive_timer = null
	if(QDELETED(src))
		return
	var/mob/living/driver = get_driver()
	if(!driver || driver.incapacitated() || world.time - last_input > REALSPACE_INPUT_TIME)
		input_dir = NONE
		steer_dir = NONE
	var/old_speed = speed
	var/ahead = input_dir & (dir|REVERSE_DIR(dir))
	// Pressing a pedal starts the engine, but steering a vehicle that's rolling doesn't
	var/top_speed = start_engine(!input_dir || (speed && !ahead)) ? get_top_speed() : 0
	var/turned = FALSE
	var/braking = FALSE
	var/wanted = throttle
	if(ahead)
		wanted = (ahead == dir) ? length(step_delays) : -1
		if(speed && (wanted < 0) != reversing)
			braking = TRUE
			if(throttle)
				throttle = 0
				update_controls()
	if(steer_dir && (speed ? world.time - steer_since >= REALSPACE_TURN_TIME : (top_speed && input_dir == steer_dir)))
		turned = turn_to(steer_dir)
	else if(braking || (speed && wanted && (wanted < 0) != reversing))
		slow_down(TRUE)
	else if(wanted && top_speed)
		reversing = wanted < 0
		var/limit = reversing ? 1 : min(wanted, top_speed)
		if(speed > limit)
			slow_down(auto_brake)
		else
			steps_slowing = 0
			accelerate(limit)
	else
		slow_down(auto_brake)
	if(speed != old_speed)
		momentum = 0
	if(QDELETED(src))
		return
	if(speed && !turned)
		if(try_step(reversing ? REVERSE_DIR(dir) : dir, speed))
			momentum++
			if(engine_running && wanted)
				use_fuel(0.2 * speed)
			change_lane()
		else if(!QDELETED(src) && throttle)
			throttle = 0 // or it would keep ramming whatever this is
			update_controls()
	if(QDELETED(src))
		return
	if(!speed)
		lane_change = NONE
	if(!speed != !old_speed)
		update_engine_sound()
	if(!speed && !input_dir && !(throttle && top_speed))
		return
	// Counted from when this step was due, so that a late tick doesn't turn into a pause
	if(world.time - next_drive > 2 * world.tick_lag)
		next_drive = world.time
	next_drive += step_delays[max(speed, 1)]
	drive_timer = addtimer(CALLBACK(src, PROC_REF(drive_tick)), max(next_drive - world.time, world.tick_lag), TIMER_STOPPABLE)

/// Turns towards the side the driver is holding. Returns whether that took up this step.
/datum/realspace_vehicle/proc/turn_to(new_dir)
	var/kept = input_dir & (dir|REVERSE_DIR(dir))
	var/was_moving = speed
	lane_change = NONE
	if(!try_turn(new_dir))
		if(!QDELETED(src))
			steer_since = world.time // try again in a while, and carry on ahead until then
			speed = min(speed, 1)
		return !was_moving
	reversing = FALSE
	steer_dir = NONE
	turned_from = kept
	speed = was_moving ? max(was_moving - 1, 1) : 0
	return TRUE

/// Moves over by one tile, in the same go as a step ahead, so that it's one diagonal movement
/datum/realspace_vehicle/proc/change_lane()
	var/side = lane_change & ~(dir|REVERSE_DIR(dir))
	lane_change = NONE
	if(!side || !speed)
		return
	var/speed_before = speed
	if(!try_step(side, 1) && !QDELETED(src))
		speed = min(speed_before, 1)

/// Shifts up once enough steps have been taken in the current speed band
/datum/realspace_vehicle/proc/accelerate(top_speed)
	if(speed > top_speed)
		speed = top_speed
		return
	if(speed == top_speed || (speed && momentum < speed * 2))
		return
	speed++
	if(COOLDOWN_FINISHED(src, rev_cooldown))
		COOLDOWN_START(src, rev_cooldown, 3 SECONDS)
		play_hull_noise(footprint[1], rev_sound, 35)
