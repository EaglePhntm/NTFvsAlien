/*
 * Toppling. A modular exosuit can fall over: stumbling on damaged legs, wading into water,
 * catching a foot on stairs or broken flooring, landing from a fall, or in an explosion.
 *
 * How likely it is depends on stability: the legs' own stability, plus a bonus or penalty for
 * how the legs' footprint compares with the chassis width (wide legs under a narrow chassis are
 * steady, a wide chassis on narrow legs is not).
 *
 * The exosuit falls onto its front, back, or a side. A working arm catches it, so it never lands
 * on a side that has one. Equipment on the back props it up, so it rarely falls backwards. One that's
 * walking tends to go down forwards, and can end up on the tile ahead (see modular_crush.dm).
 *
 * A toppled exosuit can't move or turn, and can only use its weapons. It can't get itself up:
 * someone outside has to lever it upright with a crowbar, or another exosuit pulls it up with a
 * clamp (much faster). It can also winch itself upright (see equipment/towing.dm).
 *
 * Pilots: a locked cockpit keeps them in. Otherwise they might be fine, might fall out, or might
 * fall out and have the exosuit land on them. Getting out of an exosuit lying on its cockpit side
 * takes repeated attempts that can fail. In water the cockpit also floods (see modular_flooding.dm).
 */

/obj/vehicle/sealed/mecha/modular
	/// Side the exosuit is lying on (MECH_FLIP_*), or null when upright.
	var/flipped
	/// Map direction the exosuit fell towards.
	var/flip_dir
	/// The way the exosuit faced when it went over, given back when it's set upright. While it's
	/// down it may be turned to show a sprite that lies flat convincingly (see update_flip_transform()).
	var/facing_before_flip
	/// Percent chance each attempt to squeeze out of a pinned cockpit works.
	var/pinned_escape_chance = MECH_PINNED_ESCAPE_CHANCE
	/// Mobs climbing out while toppled. Set to FALSE when they give up.
	var/list/escaping

/// Percent chance the exosuit stays upright when something tries to topple it.
/obj/vehicle/sealed/mecha/modular/proc/get_stability()
	var/list/leg_parts = get_leg_parts()
	// No legs: it sits flat on the ground and won't go over easily.
	if(!length(leg_parts))
		return MECH_MAX_STABILITY
	// Mismatched legs are only as steady as the less steady one.
	var/stability = INFINITY
	var/footprint = INFINITY
	for(var/obj/item/mech_part/legs/leg as anything in leg_parts)
		stability = min(stability, leg.stability)
		footprint = min(footprint, leg.footprint)
	switch(get_working_leg_sides())
		if(0)
			return 5
		if(1) // Hopping on one leg.
			stability /= 3
			footprint = 1
	var/width = body ? body.width : 1
	return clamp(stability + (footprint - width) * MECH_STABILITY_PER_WIDTH, 0, MECH_MAX_STABILITY)

/**
 * Something tries to topple the exosuit.
 *
 * Arguments:
 * * chance - percent chance to topple before stability.
 * * cause - what did it, for messages and logs ("stumbles", "slips"...).
 * * likely_side - MECH_FLIP_* side it most likely falls to, or null.
 * Returns TRUE if the exosuit fell.
 */
/obj/vehicle/sealed/mecha/modular/proc/try_topple(chance, cause, likely_side)
	if(flipped || chance <= 0 || QDELETED(src))
		return FALSE
	if(!prob(chance * (100 - get_stability()) / 100))
		return FALSE
	fall_over(pick_fall_side(likely_side), cause)
	return TRUE

/// Picks the side the exosuit falls on.
/obj/vehicle/sealed/mecha/modular/proc/pick_fall_side(likely_side)
	var/list/weights = list(MECH_FLIP_FRONT = 40, MECH_FLIP_BACK = 30, MECH_FLIP_LEFT = 15, MECH_FLIP_RIGHT = 15)
	if(likely_side)
		weights[likely_side] *= 3
	// Its own momentum carries it forwards.
	if(is_in_stride())
		weights[MECH_FLIP_FRONT] *= 2
	// A working arm catches the exosuit before it lands on that side.
	if(left_arm?.covers_side(HARDPOINT_LEFT_HAND))
		weights -= MECH_FLIP_LEFT
	if(right_arm?.covers_side(HARDPOINT_RIGHT_HAND))
		weights -= MECH_FLIP_RIGHT
	// Equipment on the back props it up.
	if(hardpoints[HARDPOINT_BACK])
		weights[MECH_FLIP_BACK] = round(weights[MECH_FLIP_BACK] / 4)
	return pick_weight(weights) || MECH_FLIP_FRONT

/// Map direction of `side` for an exosuit facing `facing`.
/proc/mech_flip_side_to_dir(side, facing)
	switch(side)
		if(MECH_FLIP_BACK)
			return turn(facing, 180)
		if(MECH_FLIP_LEFT)
			return turn(facing, 90)
		if(MECH_FLIP_RIGHT)
			return turn(facing, -90)
	return facing

/// Knocks the exosuit over onto `side`.
/obj/vehicle/sealed/mecha/modular/proc/fall_over(side, cause = "topples")
	if(flipped)
		return FALSE
	// Tripping in mid-stride can pitch it onto the tile ahead.
	var/turf/lands_on
	if(side == MECH_FLIP_FRONT && is_in_stride() && prob(MECH_FORWARD_FALL_CHANCE))
		lands_on = get_forward_fall_turf(last_step_dir)
	momentum = 0
	set_legs_locked(FALSE)
	var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars = get_binoculars_in_use()
	binoculars?.stop_zoom()
	flipped = side
	flip_dir = mech_flip_side_to_dir(side, dir)
	facing_before_flip = dir
	visible_message(span_danger("[src] [cause] and crashes down onto its [side]!"), blind_message = span_hear("You hear a tremendous crash of metal."))
	playsound(src, 'sound/effects/bang.ogg', 70, TRUE)
	playsound(src, 'sound/effects/meteorimpact.ogg', 40, TRUE)
	for(var/mob/living/viewer in viewers(3, src))
		if(!(viewer in occupants))
			shake_camera(viewer, 2, 1)
	log_message("Toppled onto its [side] ([cause]).", LOG_MECHA)
	update_flip_transform()
	take_damage(rand(10, 20), BRUTE, 0, FALSE)
	if(QDELETED(src))
		return TRUE
	if(lands_on)
		crash_onto(lands_on)
		if(QDELETED(src))
			return TRUE
	for(var/mob/living/pilot in LAZYCOPY(occupants))
		pilot_falls(pilot, side)
	update_hud()
	return TRUE

/// Sets the exosuit back on its feet.
/obj/vehicle/sealed/mecha/modular/proc/set_upright(mob/user)
	if(!flipped)
		return FALSE
	flipped = null
	flip_dir = null
	if(facing_before_flip)
		setDir(facing_before_flip)
	facing_before_flip = null
	update_flip_transform()
	playsound(src, 'sound/mecha/hydraulic.ogg', 50, TRUE)
	playsound(src, left_leg?.step_sound || right_leg?.step_sound || 'sound/mecha/mechstep.ogg', 50, TRUE)
	if(user)
		log_message("Set upright by [key_name(user)].", LOG_MECHA)
	to_chat(occupants, "[icon2html(src, occupants)][span_notice("The exosuit is upright again.")]")
	update_hud()
	return TRUE

/**
 * Lays the sprite down to match how it fell. A fall across the screen (east or west) turns the
 * sprite it's showing onto that side. A fall up or down the screen can't be shown that way without
 * squashing the sprite, so the exosuit is shown from a side instead and that is turned: falling
 * forward or back, its side view (face down or on its back); falling onto its left or right, its
 * front view, turned onto that side.
 */
/obj/vehicle/sealed/mecha/modular/proc/update_flip_transform()
	var/matrix/lying = matrix()
	var/turn_by = 0
	if(flipped)
		switch(flip_dir)
			if(EAST)
				turn_by = 90
			if(WEST)
				turn_by = -90
			else
				if(flipped == MECH_FLIP_FRONT || flipped == MECH_FLIP_BACK)
					// Side view facing east: turned clockwise it lies face down, the other way on its back.
					setDir(EAST)
					turn_by = flipped == MECH_FLIP_FRONT ? 90 : -90
				else
					// Front view, turned onto the side it fell on. Facing the viewer, its left is on the
					// viewer's right, so it goes clockwise onto its left.
					setDir(SOUTH)
					turn_by = flipped == MECH_FLIP_LEFT ? 90 : -90
		lying.Turn(turn_by)
		lying.Translate(0, -8)
	var/turn_time = flipped ? 0.3 SECONDS : 0.6 SECONDS
	animate(src, transform = lying, time = turn_time, easing = flipped ? (BOUNCE_EASING | EASE_OUT) : SINE_EASING)
	lying_turn = turn_by
	update_submerge_mask(turn_time)

/**
 * What happens to a pilot when the exosuit topples. With a locked cockpit, nothing much.
 * Otherwise: nothing, falling out (minor injuries), or falling out and being landed on.
 */
/obj/vehicle/sealed/mecha/modular/proc/pilot_falls(mob/living/pilot, side)
	shake_camera(pilot, 4, 3)
	var/open_cockpit = !body || !body.is_enclosed()
	if(!open_cockpit && hatch_locked)
		to_chat(pilot, span_warning("You're thrown against your harness as [src] goes down!"))
		return
	var/list/outcomes = list("none" = 50, "thrown" = 35, "crushed" = 15)
	// Falling onto the cockpit side, anyone spilling out ends up underneath.
	if(!body?.cockpit_side || side == body.cockpit_side)
		outcomes = list("none" = 50, "thrown" = 15, "crushed" = 35)
	switch(pick_weight(outcomes))
		if("none")
			to_chat(pilot, span_warning("You're thrown about the [body?.hatch_descriptor || "cockpit"] as [src] goes down, but stay put."))
		if("thrown")
			throw_out_pilot(pilot)
			pilot.visible_message(span_danger("[pilot] tumbles out of [src]!"), span_userdanger("You tumble out of [src]!"))
			pilot.apply_damage(rand(5, 10), BRUTE)
			pilot.Knockdown(2 SECONDS)
		if("crushed")
			throw_out_pilot(pilot, under = TRUE)
			crush_pilot(pilot)

/// Drops a pilot out of the cockpit, next to the exosuit, or `under` it.
/obj/vehicle/sealed/mecha/modular/proc/throw_out_pilot(mob/living/pilot, under = FALSE)
	mob_exit(pilot, TRUE, TRUE)
	if(under || !isturf(loc))
		return
	// Away from the way the exosuit fell.
	var/turf/landing = get_step(src, turn(flip_dir, 180))
	if(landing && !is_blocked_turf(landing))
		pilot.forceMove(landing)

/// The exosuit lands on `pilot`: heavy damage to the chest or a limb, never the head.
/obj/vehicle/sealed/mecha/modular/proc/crush_pilot(mob/living/pilot)
	var/zone = pick(BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/zone_name = parse_zone(zone)
	pilot.visible_message(span_danger("[pilot] spills out of [src], and it lands on [pilot.p_their()] [zone_name]!"), span_userdanger("You spill out of [src], and it comes down on your [zone_name]!"))
	playsound(src, 'sound/effects/bone_break1.ogg', 70, TRUE)
	pilot.apply_damage(rand(50, 75), BRUTE, zone)
	if(prob(60))
		var/datum/limb/limb = pilot.get_limb(zone)
		limb?.fracture()
	pilot.Paralyze(3 SECONDS)
	pilot.Knockdown(8 SECONDS)
	log_combat(src, pilot, "toppled onto", addition = "([zone_name])")

/*
 * What a toppled exosuit can't do.
 */

/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(flipped)
		return FALSE
	var/turf/old_loc = loc
	. = ..()
	if(loc != old_loc && isturf(loc))
		check_step_topple(loc)

// Moving cancels climbing out. Passengers never reach vehicle_move(), so it's checked here.
/obj/vehicle/sealed/mecha/modular/relaymove(mob/living/user, direction)
	if(flipped && (user in escaping))
		escaping[user] = FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/can_use_hands(mob/living/user)
	if(flipped)
		if(user && !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(user, "[icon2html(src, user)][span_warning("The arms are pinned while the exosuit is down!")]")
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	return ..()

/// Only a mech actually lying on its cockpit side can have a pinned entrance.
/obj/vehicle/sealed/mecha/modular/proc/cockpit_is_pinned()
	return flipped && body?.cockpit_side == flipped

/obj/vehicle/sealed/mecha/modular/mob_try_enter(mob/entering_mob, mob/user, loc_override = FALSE)
	if(cockpit_is_pinned())
		to_chat(entering_mob, span_warning("You can't climb into [src] while it's lying on its [flipped]."))
		return FALSE
	return ..()

// Loading someone else in needs an open hatch that isn't pinned.
/obj/vehicle/sealed/mecha/modular/MouseDrop_T(mob/living/passenger, mob/user)
	if(ishuman(passenger) && passenger != user && (hatch_closed || cockpit_is_pinned()))
		to_chat(user, span_warning("[src]'s [body?.hatch_descriptor || "hatch"] is [hatch_closed ? "closed" : "pinned against the ground"]."))
		return
	return ..()

/obj/vehicle/sealed/mecha/modular/moved_inside(mob/living/newoccupant, is_passenger = FALSE)
	if(is_passenger && (hatch_closed || cockpit_is_pinned()))
		return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/enter_checks(mob/entering_mob, loc_override = FALSE)
	return !cockpit_is_pinned() && ..()

/obj/vehicle/sealed/mecha/modular/resisted_against(mob/living/user)
	if(!flipped)
		return ..()
	if(hatch_locked)
		to_chat(user, span_warning("The [body?.hatch_descriptor || "hatch"] is locked. Unlock it first."))
		return FALSE
	if(user in escaping)
		return FALSE
	LAZYSET(escaping, user, TRUE)
	// Passengers climbing out don't stop the pilot from using the exosuit.
	var/was_pilot = is_driver(user)
	if(was_pilot)
		is_currently_ejecting = TRUE
	var/got_out
	if(cockpit_is_pinned())
		got_out = struggle_out(user)
	else
		to_chat(user, span_notice("You start clambering out of the toppled exosuit..."))
		got_out = do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_GENERIC)
	LAZYREMOVE(escaping, user)
	if(was_pilot)
		is_currently_ejecting = FALSE
	if(got_out)
		to_chat(user, span_notice("You crawl out of [src]."))
		mob_exit(user, TRUE)
	else if(flipped)
		to_chat(user, span_notice("You stop trying to get out."))
	else
		to_chat(user, span_notice("[src] is upright again. You can get out normally now."))

/**
 * Repeatedly tries to get out of a pinned cockpit until it works, the user moves or something stops them.
 * Returns TRUE if they got out.
 */
/obj/vehicle/sealed/mecha/modular/proc/struggle_out(mob/living/user)
	to_chat(user, span_warning("The [body.hatch_descriptor] is pinned against the ground! You start trying to force it open and squeeze through the gap. Move to give up."))
	while(do_after(user, MECH_PINNED_ESCAPE_TIME, NONE, src, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_struggle_out), user)))
		if(prob(pinned_escape_chance))
			return TRUE
		to_chat(user, span_warning(pick(
			"The [body.hatch_descriptor] opens a little, then slams shut. You keep trying...",
			"You get an arm through the gap, but nothing else fits. You keep trying...",
			"The [body.hatch_descriptor] won't budge under the weight of the exosuit. You keep trying...",
		)))
		playsound(src, 'sound/effects/metal_creaking.ogg', 30, TRUE)
	return FALSE

/// TRUE while the user can keep trying.
/obj/vehicle/sealed/mecha/modular/proc/can_struggle_out(mob/living/user)
	return LAZYACCESS(escaping, user) && !hatch_locked && cockpit_is_pinned()

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	if(flipped)
		. += span_warning("It has toppled over onto its [flipped]!")
		. += span_notice("It can be levered upright with a crowbar, or pulled up by another exosuit's clamp.")

/// Time for one person with a crowbar to lever the exosuit upright. Heavier exosuits take longer.
/obj/vehicle/sealed/mecha/modular/proc/get_crowbar_right_time()
	return 15 SECONDS * clamp(max_integrity / 300, 0.7, 2)

/obj/vehicle/sealed/mecha/modular/crowbar_act(mob/living/user, obj/item/tool)
	if(!flipped)
		return ..()
	. = TRUE
	if(user in occupants)
		to_chat(user, span_warning("You can't lever [src] up from inside it!"))
		return
	user.visible_message(span_notice("[user] wedges [tool] under [src] and starts levering it upright."), span_notice("You wedge [tool] under [src] and start levering it upright. This is going to take a while..."))
	if(!tool.use_tool(src, user, get_crowbar_right_time(), volume = 50) || !flipped)
		return
	user.visible_message(span_notice("[user] heaves [src] back onto its feet!"), span_notice("You heave [src] back onto its feet!"))
	set_upright(user)

/// An exosuit's clamp pulls a toppled modular exosuit back up. Returns TRUE if it was handled.
/proc/mech_clamp_right_exosuit(obj/item/mecha_parts/mecha_equipment/clamp, mob/user, obj/vehicle/sealed/mecha/modular/toppled)
	if(!istype(toppled) || !toppled.flipped || toppled == clamp.chassis)
		return FALSE
	clamp.chassis.visible_message(span_notice("[clamp.chassis] grips [toppled] with its clamp and starts hauling it upright."))
	playsound(clamp.chassis, 'sound/mecha/hydraulic.ogg', 50, TRUE)
	if(!clamp.do_after_mecha(toppled, user, 3 SECONDS) || !toppled.flipped || !clamp.chassis.Adjacent(toppled))
		return TRUE
	clamp.chassis.visible_message(span_notice("[clamp.chassis] hauls [toppled] back onto its feet."))
	toppled.set_upright(user)
	return TRUE

/*
 * What knocks it over.
 */

/// Chance to topple while stepping onto `T`: damaged legs stumbling, and treacherous floors.
/obj/vehicle/sealed/mecha/modular/proc/check_step_topple(turf/T)
	var/list/leg_parts = get_leg_parts()
	if(!length(leg_parts))
		return
	var/stumble_chance = 0
	for(var/obj/item/mech_part/legs/leg as anything in leg_parts)
		if(!leg.trips_when_damaged)
			continue
		switch(leg.damage_state)
			if(MECH_PART_DAMAGED)
				stumble_chance = max(stumble_chance, 2)
			if(MECH_PART_DAMAGED_BAD)
				stumble_chance = max(stumble_chance, 8)
	// Hopping on one leg is always a little risky.
	if(get_working_leg_sides() == 1)
		stumble_chance += 4
	if(try_topple(stumble_chance, "stumbles on its damaged legs", MECH_FLIP_FRONT))
		return
	var/slip_chance = get_terrain_topple_chance(T)
	if(slip_chance)
		try_topple(slip_chance, "loses its footing", MECH_FLIP_BACK)

/// Percent chance (before stability) that stepping onto `T` topples an exosuit.
/proc/get_terrain_topple_chance(turf/T)
	. = 0
	// Wading into water.
	if(iswater(T))
		. = max(., 15)
	if(locate(/obj/structure/stairs) in T)
		. = max(., 15)
	if(istype(T, /turf/open/floor))
		var/turf/open/floor/floor = T
		if(floor.broken || floor.burnt)
			. = max(., 5)

/obj/vehicle/sealed/mecha/modular/part_state_changed(obj/item/mech_part/part, previous_state)
	. = ..()
	var/obj/item/mech_part/legs/leg = part
	if(!istype(leg) || leg.owner != src || part.damage_state <= previous_state || !leg.trips_when_damaged)
		return
	// Legs giving way under it.
	if(part.is_wrecked())
		try_topple(60, "collapses as its legs give way", MECH_FLIP_FRONT)
	else if(part.damage_state == MECH_PART_DAMAGED_BAD)
		try_topple(15, "staggers as its legs buckle", MECH_FLIP_FRONT)

/obj/vehicle/sealed/mecha/modular/onZImpact(turf/impacted_turf, levels, impact_flags = NONE)
	. = ..()
	if(!QDELETED(src))
		visible_message(span_danger("[src] slams into [impacted_turf]!"), blind_message = span_hear("You hear something heavy slam into the deck."))
	playsound(src, 'sound/effects/bang.ogg', 70, TRUE)
	// Legs built for it land on their feet more often than not.
	var/fall_damage = 0
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		fall_damage = max(fall_damage, leg.max_fall_damage)
	if(!length(get_leg_parts()))
		fall_damage = 90
	if(fall_damage)
		var/impact = rand(fall_damage / 2, fall_damage) * levels
		// The legs share the landing; with none, the chassis takes it.
		var/list/landing_legs = get_leg_parts()
		if(length(landing_legs))
			for(var/obj/item/mech_part/legs/leg as anything in landing_legs)
				apply_part_damage(leg, impact / length(landing_legs))
		else
			apply_part_damage(body, impact)
	if(!QDELETED(src))
		try_topple(fall_damage ? 50 * levels : 10, "lands badly")

/obj/vehicle/sealed/mecha/modular/ex_act(severity, epicenter_dist, impact_range)
	blast_open_cockpit(severity, epicenter_dist, impact_range)
	. = ..()
	if(QDELETED(src))
		return
	switch(severity)
		if(EXPLODE_DEVASTATE)
			try_topple(80, "is blown off its feet")
		if(EXPLODE_HEAVY)
			try_topple(40, "is blown off its feet")
		if(EXPLODE_LIGHT)
			try_topple(10, "is rocked by the blast")

/**
 * Pilots in an open cockpit (a cage, an open seat, or any cockpit with its hatch open) are caught by
 * an explosion as if they stood in it. The chassis's cover (pilot_coverage) is the chance it takes
 * the worst of it, a step lighter for them.
 */
/obj/vehicle/sealed/mecha/modular/proc/blast_open_cockpit(severity, epicenter_dist, impact_range)
	if(body?.is_enclosed() && is_hatch_closed())
		return
	var/cover = body ? body.pilot_coverage : 0
	for(var/mob/living/pilot in occupants)
		var/pilot_severity = prob(cover) ? severity + 1 : severity
		if(pilot_severity <= EXPLODE_WEAK)
			pilot.ex_act(pilot_severity, epicenter_dist, impact_range)
