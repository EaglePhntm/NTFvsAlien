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
	step_noise()
	check_footing(old_loc)

/datum/power_frame/proc/on_lying_changed(datum/source, new_angle)
	SIGNAL_HANDLER
	if(new_angle)
		INVOKE_ASYNC(src, PROC_REF(check_drowning))
		INVOKE_ASYNC(src, PROC_REF(check_alarms))

/// Servo noise: only damaged legs or a dead frame are loud enough to hear.
/datum/power_frame/proc/step_noise()
	step_count++
	var/datum/power_section/legs = sections[POWER_ARMOR_LEGS]
	var/damaged = legs.is_damaged()
	if(!damaged && is_powered())
		return
	if(!damaged && step_count % 2)
		return
	var/volume = 10 + (1 - legs.integrity_fraction()) * 45 + (is_powered() ? 0 : 15)
	playsound(wearer, damaged ? 'sound/mecha/mechstep.ogg' : 'sound/mecha/powerloader_step.ogg', volume, TRUE, round(volume / 6))

// Knockdowns.

/// Notes what hit the wearer this tick, so a knockdown that follows knows where it came from.
/datum/power_frame/proc/record_hit(atom/source, kind, direction)
	hit_source = source
	hit_kind = kind
	hit_dir = direction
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

/// TRUE if a knockdown from `source` should land. Big xenos always knock a frame over.
/datum/power_frame/proc/knockdown_lands(atom/source, kind, direction)
	if(!is_powered() || is_emped())
		return TRUE
	if(kind != "projectile" && isxeno(source))
		var/mob/living/carbon/xenomorph/xeno = source
		if(xeno.mob_size >= MOB_SIZE_BIG)
			return TRUE
	if(!direction && isatom(source) && get_turf(source) != get_turf(wearer))
		direction = get_dir(wearer, source)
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

/datum/power_frame/proc/on_knockdown(datum/source, amount, ignore_canstun)
	SIGNAL_HANDLER
	return handle_knockdown(amount, ignore_canstun, FALSE)

/datum/power_frame/proc/on_paralyze(datum/source, amount, ignore_canstun)
	SIGNAL_HANDLER
	return handle_knockdown(amount, ignore_canstun, TRUE)

/datum/power_frame/proc/handle_knockdown(amount, ignore_canstun, paralyze)
	if(reapplying_knockdown || amount <= 0 || ignore_canstun || !wearer)
		return NONE
	var/atom/attacker
	var/kind
	var/direction = 0
	if(hit_time == world.time)
		attacker = hit_source
		kind = hit_kind
		direction = hit_dir
	else if(ismob(usr) && usr != wearer && get_dist(usr, wearer) <= 8)
		attacker = usr
	// The frame tripping over its own feet isn't something stability control can catch.
	if(!falling && (attacker || kind || direction))
		if(!knockdown_lands(attacker, kind, direction))
			to_chat(wearer, span_notice("[suit]'s gyros catch you and keep you upright."))
			playsound(wearer, 'sound/mecha/hydraulic.ogg', 20, TRUE)
			return COMPONENT_NO_STUN
	// It lands (or it came from inside, like pain or drugs): getting up in a frame is slow.
	reapplying_knockdown = TRUE
	if(paralyze)
		wearer.Paralyze(amount * getup_multiplier())
	else
		wearer.Knockdown(amount * getup_multiplier())
	reapplying_knockdown = FALSE
	return COMPONENT_NO_STUN

// EMPs.

/datum/power_frame/proc/emp(severity)
	if(severity <= EMP_NONE)
		return
	use_power(cell ? cell.maxcharge * 0.15 / severity : 0)
	if(!wearer)
		return
	var/duration = (5 - severity) * 5 SECONDS
	emp_until = max(emp_until, world.time + duration)
	deltimer(emp_timer)
	emp_timer = addtimer(CALLBACK(src, PROC_REF(end_emp)), emp_until - world.time, TIMER_STOPPABLE)
	wearer.overlay_fullscreen("power_armor_emp", /atom/movable/screen/fullscreen/flash/noise)
	wearer.drop_all_held_items()
	force_light_off()
	wearer.visible_message(span_danger("[wearer]'s [suit.name] sparks and seizes up!"), span_userdanger("The EMP scrambles [suit]! Your view fills with static and the servos lock up."))
	playsound(wearer, 'sound/machines/warning-buzzer.ogg', 40, FALSE)
	update_effects()

/datum/power_frame/proc/end_emp()
	emp_timer = null
	if(!wearer)
		return
	wearer.clear_fullscreen("power_armor_emp")
	to_chat(wearer, span_notice("[suit]'s systems recover from the EMP."))
	update_effects()
