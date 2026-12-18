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

/// Notes what hit the wearer this tick, so a knockdown that follows knows where it came from.
/datum/power_frame/proc/record_hit(atom/source, kind, direction)
	// Snapshot the hit, never retain the attacker beyond its lifetime.
	hit_big_xeno = is_large_melee_source(source, kind)
	hit_kind = kind
	hit_dir = direction
	if(!direction && source && wearer)
		hit_dir = get_dir(wearer, source)
	hit_time = world.time

/// Front, side or back, for an attack coming from `direction` (from the wearer towards the attacker).
/datum/power_frame/proc/facing_side(direction)
	if(!direction || !wearer)
		return POWER_ARMOR_FROM_FRONT
	var/difference = abs(dir2angle(wearer.dir) - dir2angle(direction))
	if(difference > 180)
		difference = 360 - difference
	if(difference <= 45)
		return POWER_ARMOR_FROM_FRONT
	if(difference >= 135)
		return POWER_ARMOR_FROM_BACK
	return POWER_ARMOR_FROM_SIDE

/datum/power_frame/proc/is_large_melee_source(atom/source, kind)
	if(kind == "projectile" || !isxeno(source))
		return FALSE
	var/mob/living/carbon/xenomorph/xeno = source
	return xeno.mob_size >= MOB_SIZE_BIG

/datum/power_frame/proc/knockdown_lands(big_xeno, kind, direction)
	if(!is_powered() || is_emped() || big_xeno)
		return TRUE
	if(kind == "explosion" && !direction)
		return prob(side_knockdown_chance())
	switch(facing_side(direction))
		if(POWER_ARMOR_FROM_FRONT)
			return FALSE
		if(POWER_ARMOR_FROM_SIDE)
			return prob(side_knockdown_chance())
		if(POWER_ARMOR_FROM_BACK)
			return prob(back_knockdown_chance())
	return TRUE

/// Scale once, before the original status proc applies its own max, set or add semantics.
/datum/power_frame/proc/status_duration(amount)
	if(!falling)
		var/resisted = FALSE
		if(hit_time == world.time)
			resisted = !knockdown_lands(hit_big_xeno, hit_kind, hit_dir)
		else if(ismob(usr) && usr != wearer && get_dist(usr, wearer) <= 8)
			resisted = !knockdown_lands(is_large_melee_source(usr, "melee"), "melee", get_dir(wearer, usr))
		if(resisted)
			to_chat(wearer, span_notice("[suit]'s gyros catch you and keep you upright."))
			playsound(wearer, 'sound/mecha/hydraulic.ogg', 20, TRUE)
			return 0
	return amount * getup_multiplier()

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
