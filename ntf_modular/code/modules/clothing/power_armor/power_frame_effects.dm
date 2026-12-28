/*
 * What the frame does to its wearer: power and damage penalties, stability control against
 * knockdowns, EMPs, and the malfunctions of damaged plating.
 *
 * - Torso plating damaged: leaks power (see process()).
 * - Arm plating damaged: slower hands, and held items slip out.
 * - Leg plating damaged: slower and louder steps, and trips (power_frame_terrain.dm).
 * The suit's own slowdown (its plates included) applies as for any armor; this adds on top.
 */

/datum/power_frame/proc/get_section_fraction(name)
	var/datum/power_section/section = sections[name]
	return section ? section.integrity_fraction() : 1

/// Recomputes the wearer's extra slowdown and the HUD doll.
/datum/power_frame/proc/update_effects()
	if(!wearer)
		return
	var/total = 0
	var/datum/power_section/legs = sections[POWER_ARMOR_LEGS]
	if(legs.is_broken())
		total += 1.5
	else if(legs.is_damaged())
		total += (1 - legs.integrity_fraction())
	if(!is_powered())
		total += unpowered_slowdown()
	if(is_emped())
		total += 2
	if(total != applied_slowdown)
		applied_slowdown = total
		if(total)
			wearer.add_movespeed_modifier(MOVESPEED_ID_POWER_ARMOR, TRUE, 0, NONE, TRUE, total)
		else
			wearer.remove_movespeed_modifier(MOVESPEED_ID_POWER_ARMOR)
	hud_doll?.refresh()

/// do_after multiplier: EMPs, no power and damaged arms all make the wearer clumsy.
/datum/power_frame/proc/get_action_slowdown()
	. = 0
	if(is_emped())
		. += 1
	if(!is_powered())
		. += 0.5
	var/datum/power_section/arms = sections[POWER_ARMOR_ARMS]
	if(arms.is_damaged())
		. += (1 - arms.integrity_fraction()) * 0.75

/datum/power_frame/proc/on_do_after_coefficient(datum/source, list/mod_list)
	SIGNAL_HANDLER
	var/slowdown = get_action_slowdown()
	if(slowdown)
		mod_list += slowdown

/datum/power_frame/proc/process_section_effects(seconds_per_tick)
	if(!wearer || wearer.stat == DEAD)
		return
	var/datum/power_section/arms = sections[POWER_ARMOR_ARMS]
	if(!arms.is_damaged())
		return
	var/drop_chance = arms.is_broken() ? 15 : (POWER_ARMOR_MODULE_DAMAGED - arms.integrity_fraction()) * 20
	var/obj/item/held = wearer.get_active_held_item()
	if(held && !HAS_TRAIT(held, TRAIT_NODROP) && prob(drop_chance * seconds_per_tick * 0.5))
		wearer.dropItemToGround(held)
		wearer.visible_message(span_warning("[wearer]'s gauntlet spasms and drops [held]!"), span_danger("Your damaged gauntlet spasms and drops [held]!"))
		playsound(wearer, 'sound/mecha/hydraulic.ogg', 30, TRUE)

/datum/power_frame/proc/on_wearer_moved(datum/source, atom/old_loc, movement_dir, forced, list/old_locs)
	SIGNAL_HANDLER
	if(wearer.lying_angle)
		update_held_down()
	if(forced)
		return
	last_wearer_move = world.time
	use_power(step_drain())
	if(was_powered != is_powered())
		check_power_state()
	var/datum/power_section/legs = sections[POWER_ARMOR_LEGS]
	// Bare legs have zero max integrity. Healthy legs need neither a terrain scan nor a noise roll.
	if(!was_powered || legs.integrity < legs.max_integrity * POWER_ARMOR_MODULE_DAMAGED)
		step_noise(legs)
	if(legs.integrity < legs.max_integrity * POWER_ARMOR_TRIP_START)
		check_footing(old_loc)

/datum/power_frame/proc/on_lying_changed(datum/source, new_angle)
	SIGNAL_HANDLER
	update_held_down()
	if(new_angle)
		INVOKE_ASYNC(src, PROC_REF(check_drowning))
		INVOKE_ASYNC(src, PROC_REF(check_alarms))

/// Servo noise: only damaged legs or a dead frame are loud enough to hear.
/datum/power_frame/proc/step_noise(datum/power_section/legs)
	step_count++
	var/damaged = legs.is_damaged()
	if(!damaged && step_count % 2)
		return
	var/volume = 10 + (1 - legs.integrity_fraction()) * 45 + (is_powered() ? 0 : 15)
	playsound(wearer, damaged ? 'sound/mecha/mechstep.ogg' : 'sound/mecha/powerloader_step.ogg', volume, TRUE, round(volume / 6))

// Knockdowns.

/// Notes what hit the wearer this tick, so a knockdown that follows knows who to blame.
/datum/power_frame/proc/record_hit(atom/source, kind, strength)
	// Snapshot the hit, never retain the attacker beyond its lifetime.
	hit_strength = strength || get_strike_strength(source, kind)
	hit_ref = source ? ref(source) : null
	hit_kind = kind
	hit_time = world.time

/// Front, side or back, for something in `direction` from the wearer.
/datum/power_frame/proc/facing_side(direction)
	// Someone on the wearer's own tile is right up against them, not in front.
	if(!direction || !wearer)
		return POWER_ARMOR_FROM_SIDE
	var/difference = abs(dir2angle(wearer.dir) - dir2angle(direction))
	if(difference > 180)
		difference = 360 - difference
	if(difference <= 45)
		return POWER_ARMOR_FROM_FRONT
	if(difference >= 135)
		return POWER_ARMOR_FROM_BACK
	return POWER_ARMOR_FROM_SIDE

/// How hard `source` tries to knock the wearer over. Xenos below tier two count as small.
/datum/power_frame/proc/get_strike_strength(atom/source, kind)
	if(!isliving(source))
		return POWER_ARMOR_STRIKE_HUMAN
	var/mob/living/attacker = source
	if(attacker.mob_size >= MOB_SIZE_BIG)
		return POWER_ARMOR_STRIKE_BIG
	if(isxeno(attacker))
		var/mob/living/carbon/xenomorph/xeno = attacker
		return (xeno.tier in list(XENO_TIER_MINION, XENO_TIER_ZERO, XENO_TIER_ONE)) ? POWER_ARMOR_STRIKE_SMALL : POWER_ARMOR_STRIKE_MEDIUM
	if(kind == "melee" && isvehicle(attacker.loc)) // Rammed or struck by what they're driving.
		return POWER_ARMOR_STRIKE_BIG
	return POWER_ARMOR_STRIKE_HUMAN

/// Whether the gyros keep the wearer up against a strike. It costs power, and until they've recovered nothing else is caught.
/datum/power_frame/proc/catch_strike(strength, striker)
	// More of the strike that was just caught.
	if(striker == caught_striker && world.time <= caught_time + POWER_ARMOR_STRIKE_WINDOW)
		return TRUE
	if(strength >= POWER_ARMOR_STRIKE_BIG || !gyros_work() || world.time < recover_until)
		return FALSE
	var/static/list/power_costs = list(20, 100, 500) // A standard cell holds 10000.
	var/static/list/recovery_times = list(0.7 SECONDS, 3 SECONDS, 10 SECONDS)
	var/static/list/shake_pixels = list(1, 2, 4)
	var/static/list/flavor = list(null, "staggers, but holds!", "nearly topples!") // No text for humans.
	if(cell.charge < power_costs[strength])
		to_chat(wearer, span_warning("[suit] doesn't have the charge to keep you upright!"))
		return FALSE
	caught_striker = striker
	caught_time = world.time
	recover_until = world.time + recovery_times[strength]
	use_power(power_costs[strength])
	check_power_state()
	hud_doll?.refresh(FALSE)
	wearer.Shake(shake_pixels[strength], shake_pixels[strength], (0.2 + 0.2 * strength) SECONDS)
	if(flavor[strength])
		wearer.balloon_alert_to_viewers(flavor[strength])
	playsound(wearer, 'sound/mecha/hydraulic.ogg', 10 + 10 * strength, TRUE)
	start_trembling()
	return TRUE

/// Trembles until the gyros recover, a second at a time so other animations can't cut it short.
/datum/power_frame/proc/start_trembling()
	if(!tremble_timer && world.time < recover_until)
		tremble_timer = addtimer(CALLBACK(src, PROC_REF(tremble)), 1 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/datum/power_frame/proc/tremble()
	var/steps = min(10, recover_until - world.time)
	if(!wearer || steps <= 0)
		stop_trembling()
		return
	// pixel_w, as attacks and Shake() animate pixel_x and pixel_y.
	var/rest = wearer.pixel_w
	animate(wearer, pixel_w = rest + 1, time = 1, flags = ANIMATION_PARALLEL)
	for(var/i in 3 to steps)
		animate(pixel_w = rest + rand(-1, 1), time = 1)
	animate(pixel_w = rest, time = 1)

/datum/power_frame/proc/stop_trembling()
	deltimer(tremble_timer)
	tremble_timer = null

/// Scale once, before the original status proc applies its own max, set or add semantics.
/datum/power_frame/proc/status_duration(amount)
	// Nothing to catch once they're on the floor.
	if(!falling && !wearer.lying_angle)
		var/usr_attacking = ismob(usr) && usr != wearer && get_dist(usr, wearer) <= 8
		// Someone else's slash this tick doesn't decide whether this attacker knocks the wearer down.
		if(hit_time == world.time && !(usr_attacking && hit_kind == "melee" && hit_ref != ref(usr)))
			if(catch_strike(hit_strength, hit_ref || hit_kind))
				return 0
		else if(usr_attacking && catch_strike(get_strike_strength(usr, "melee"), ref(usr)))
			return 0
	return amount * getup_multiplier()

// Being held down. The frame is too clumsy to get up in with a xeno hauling on it or standing on it, powered or not.

/// Keeps a downed wearer down for as long as a xeno has hold of them or is on top of them.
/datum/power_frame/proc/update_held_down()
	SIGNAL_HANDLER
	if(!wearer)
		return
	watch_turf(wearer.lying_angle && isturf(wearer.loc) ? wearer.loc : null)
	var/was_dragged = dragged_down
	var/was_stood_on = stood_on
	if(!isxeno(wearer.pulledby))
		held_by_lunge = FALSE
	dragged_down = (wearer.lying_angle && isxeno(wearer.pulledby)) ? TRUE : FALSE
	var/mob/living/carbon/xenomorph/topper = watched_turf && find_xeno_on_top()
	stood_on = topper ? TRUE : FALSE
	if(!is_held())
		stop_struggling()
	if(dragged_down && !was_dragged)
		to_chat(wearer, span_userdanger("[wearer.pulledby] drags you by [suit]! You can't get up until you break free."))
	if(stood_on && !was_stood_on)
		to_chat(wearer, span_userdanger("[topper] is on top of you! You can't get up in [suit] until they move or you crawl out."))
	if(dragged_down || stood_on)
		ADD_TRAIT(wearer, TRAIT_FLOORED, POWER_ARMOR_HELD_TRAIT)
	else if(was_dragged || was_stood_on)
		REMOVE_TRAIT(wearer, TRAIT_FLOORED, POWER_ARMOR_HELD_TRAIT)

/datum/power_frame/proc/watch_turf(turf/new_turf)
	if(watched_turf == new_turf)
		return
	if(watched_turf)
		UnregisterSignal(watched_turf, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXITED))
	watched_turf = new_turf
	if(watched_turf)
		RegisterSignals(watched_turf, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXITED), PROC_REF(update_held_down))

/// A xeno on its feet on the wearer's tile. Larvae and huggers are too small to hold a frame down.
/datum/power_frame/proc/find_xeno_on_top()
	for(var/mob/living/carbon/xenomorph/xeno in watched_turf)
		if(xeno.mob_size > MOB_SIZE_SMALL && !xeno.lying_angle && !xeno.incapacitated(TRUE) && !(xeno.status_flags & INCORPOREAL))
			return xeno

/// Whether a xeno has a hold on the wearer that takes a while to break.
/datum/power_frame/proc/is_held()
	return wearer && isxeno(wearer.pulledby) && (dragged_down || held_by_lunge)

/// Starts struggling against the grip. One press is enough: it goes on until they're free or let go.
/datum/power_frame/proc/struggle_free()
	if(struggle_timer)
		return FALSE
	to_chat(wearer, span_warning("You struggle against [wearer.pulledby]'s grip..."))
	struggle_timer = addtimer(CALLBACK(src, PROC_REF(keep_struggling)), 1 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)
	return FALSE

/datum/power_frame/proc/keep_struggling()
	if(!is_held())
		stop_struggling()
		return
	if(wearer.incapacitated(TRUE))
		return
	drag_struggles++
	playsound(wearer, 'sound/mecha/hydraulic.ogg', 20, TRUE)
	if(drag_struggles < drag_resists_needed())
		return
	var/atom/movable/dragger = wearer.pulledby
	wearer.visible_message(span_danger("[wearer] wrenches free of [dragger]'s grip!"), null, null, 5)
	stop_struggling()
	dragger.stop_pulling()

/datum/power_frame/proc/stop_struggling()
	drag_struggles = 0
	if(struggle_timer)
		deltimer(struggle_timer)
		struggle_timer = null

// EMPs.

/datum/power_frame/proc/emp(severity)
	if(severity <= EMP_NONE)
		return
	use_power(cell ? cell.maxcharge * 0.15 / severity : 0)
	if(!wearer)
		return
	check_power_state()
	var/duration = (5 - severity) * 5 SECONDS
	emp_until = max(emp_until, world.time + duration)
	deltimer(emp_timer)
	emp_timer = addtimer(CALLBACK(src, PROC_REF(end_emp)), emp_until - world.time, TIMER_STOPPABLE)
	wearer.overlay_fullscreen("power_armor_emp", /atom/movable/screen/fullscreen/flash/noise)
	wearer.drop_all_held_items()
	wearer.visible_message(span_danger("[wearer]'s [suit.name] sparks and seizes up!"), span_userdanger("The EMP scrambles [suit]! Your view fills with static and the servos lock up."))
	if(alarm_enabled(WIRE_PA_DIAGNOSTICS))
		playsound(wearer, 'sound/machines/warning-buzzer.ogg', 40, FALSE)
	update_effects()

/datum/power_frame/proc/end_emp()
	emp_timer = null
	if(!wearer)
		return
	wearer.clear_fullscreen("power_armor_emp")
	to_chat(wearer, span_notice("[suit]'s systems recover from the EMP."))
	update_effects()
