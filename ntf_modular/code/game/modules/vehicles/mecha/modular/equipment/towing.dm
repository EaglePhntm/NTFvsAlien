/obj/item/mecha_parts/mecha_equipment/towing_winch
	name = "exosuit towing winch"
	desc = "A motorised drum of steel cable with a heavy hook on the end, for dragging wrecks, crates and anything else out of the way. Back-mounted."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_tow"
	mech_overlay_state = "mech_tow"
	range = MECHA_MELEE | MECHA_RANGED
	equip_cooldown = 1 SECONDS
	energy_drain = POWER_USAGE_MED
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_BACK)
	/// What the hook is on, or null.
	var/atom/movable/hooked
	/// The chain drawn between the exosuit and the hook.
	var/datum/beam/towline
	/// Length of line paid out, in tiles.
	var/line_length = 0
	/// MECH_TOW_MODE_*.
	var/mode = MECH_TOW_MODE_TOW
	/// Tension on the line the last time it went taut, for the HUD.
	var/last_tension = 0
	/// TRUE while the winch itself is moving one of the ends, so the line doesn't fight its own pull.
	var/hauling = FALSE
	/// The exosuit just hauled the load along a step: its next step comes slower.
	var/hauled_this_step = FALSE
	/// The load is straight behind the exosuit's step: haul it on once the exosuit has moved.
	var/haul_after_step = FALSE
	/// Someone hooked is working the hook loose.
	var/unhooking = FALSE
	/// Someone is cutting the line.
	var/cutting = FALSE
	COOLDOWN_DECLARE(reel_cooldown)
	COOLDOWN_DECLARE(strain_message_cooldown)

/obj/item/mecha_parts/mecha_equipment/towing_winch/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Modular exosuits only.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/towing_winch/Destroy()
	release(silent = TRUE)
	return ..()

/obj/item/mecha_parts/mecha_equipment/towing_winch/detach(atom/moveto)
	release(silent = TRUE)
	return ..()

/obj/item/mecha_parts/mecha_equipment/towing_winch/examine(mob/user)
	. = ..()
	. += span_notice("It's set to [mode] mode.")
	if(hooked)
		. += span_notice("Its hook is on [hooked], with [line_length] tile\s of line out.")

/// The modular exosuit this is mounted on, or null.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/get_mech()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	return istype(mech) ? mech : null

/*
 * Hooking on and letting go.
 */

/obj/item/mecha_parts/mecha_equipment/towing_winch/action(mob/source, atom/target, list/modifiers)
	if(!action_checks(target))
		return FALSE
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech)
		return FALSE
	var/atom/movable/thing = get_hook_target(target)
	if(hooked)
		if(thing == hooked)
			release()
			return ..()
		to_chat(source, "[icon2html(mech, source)][span_warning("The hook is already on [hooked]. Click it again to let go.")]")
		return FALSE
	if(!thing)
		to_chat(source, "[icon2html(mech, source)][span_warning("There's nothing there to hook onto.")]")
		return FALSE
	if(get_dist(mech, thing) > MECH_TOW_HOOK_RANGE || mech.z != thing.z)
		to_chat(source, "[icon2html(mech, source)][span_warning("[thing] is out of reach of the hook.")]")
		return FALSE
	if(!(thing in view(MECH_TOW_HOOK_RANGE, mech)))
		to_chat(source, "[icon2html(mech, source)][span_warning("There's no clear throw to [thing].")]")
		return FALSE
	hook(thing)
	return ..()

/// What clicking `target` would hook onto: a movable thing standing on the floor. Null if nothing.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/get_hook_target(atom/target)
	if(istype(target, /obj/hitbox))
		var/obj/hitbox/box = target
		target = box.root
	if(!ismovable(target) || target == chassis)
		return null
	var/atom/movable/thing = target
	if(!isturf(thing.loc) || iseffect(thing) || istype(thing, /atom/movable/projectile))
		return null
	if(isliving(thing))
		var/mob/living/living = thing
		if(living.status_flags & INCORPOREAL)
			return null
	return thing

/// Throws the hook onto `thing`, with as much line out as it took to reach.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/hook(atom/movable/thing)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	hooked = thing
	line_length = max(1, get_dist(mech, thing))
	last_tension = 0
	towline = mech.beam(thing, icon_state = "chain", max_distance = MECH_TOW_HOOK_RANGE + 2)
	RegisterSignal(mech, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_mech_pre_move))
	RegisterSignal(mech, COMSIG_MOVABLE_MOVED, PROC_REF(on_end_moved))
	RegisterSignal(thing, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_load_pre_move))
	RegisterSignal(thing, COMSIG_MOVABLE_MOVED, PROC_REF(on_end_moved))
	RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(on_load_deleted))
	RegisterSignal(thing, COMSIG_ATOM_ATTACKBY, PROC_REF(on_load_attacked))
	if(isliving(thing))
		RegisterSignal(thing, COMSIG_LIVING_DO_RESIST, PROC_REF(on_load_resist))
		to_chat(thing, span_userdanger("A heavy hook from [mech] catches on you! Resist to work it loose."))
	playsound(mech, 'sound/weapons/cablecuff.ogg', 50, TRUE)
	mech.visible_message(span_warning("[mech] throws its towing hook onto [thing]!"))
	mech.log_message("Hooked its towline onto [thing].", LOG_MECHA)
	START_PROCESSING(SSfastprocess, src)
	mech.update_hud()

/// Unhooks. `message` is shown around the exosuit.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/release(message, silent = FALSE)
	if(!hooked)
		return
	var/atom/movable/old_hooked = hooked
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	UnregisterSignal(old_hooked, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED, COMSIG_QDELETING, COMSIG_LIVING_DO_RESIST, COMSIG_ATOM_ATTACKBY))
	if(mech)
		UnregisterSignal(mech, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED))
	hooked = null
	line_length = 0
	haul_after_step = FALSE
	hauled_this_step = FALSE
	last_tension = 0
	QDEL_NULL(towline)
	STOP_PROCESSING(SSfastprocess, src)
	if(mech && !silent)
		mech.visible_message(span_notice(message || "[mech] lets go of [old_hooked] and reels in its towline."))
		playsound(mech, 'sound/mecha/hydraulic.ogg', 40, TRUE)
	mech?.update_hud()

/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_deleted(datum/source)
	SIGNAL_HANDLER
	release(silent = TRUE)

/// Either end moved some way the line didn't allow for (teleported, thrown, carried off, picked up):
/// the hook tears loose.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_end_moved(atom/movable/mover, atom/old_loc, movement_dir, forced)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech || !hooked)
		return
	if(!isturf(hooked.loc) || !isturf(mech.loc) || hooked.z != mech.z || get_dist(mech, hooked) > MECH_TOW_HOOK_RANGE + 1)
		release("[mech]'s towing hook is torn loose!")
		return
	if(mover == mech && haul_after_step)
		haul_after_step = FALSE
		move_end(hooked, get_step_towards(hooked, mech))
	if(mover == mech && hauled_this_step)
		// Hauling a load is slow going: the heavier it is next to the pull, the slower.
		hauled_this_step = FALSE
		var/pull = mech.get_tow_pull()
		var/load = get_tow_load(hooked)
		if(pull > 0)
			COOLDOWN_START(mech, cooldown_vehicle_move, mech.move_delay * (1 + clamp(load / pull, 0, 1)))

/// A hooked person works the hook loose.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_resist(mob/living/source)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(work_hook_loose), source)

/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/work_hook_loose(mob/living/victim)
	if(victim != hooked || unhooking)
		return
	victim.visible_message(span_warning("[victim] struggles with the towing hook!"), span_notice("You start working the hook loose..."))
	unhooking = TRUE
	var/worked_loose = do_after(victim, MECH_TOW_UNHOOK_TIME, NONE, victim, BUSY_ICON_GENERIC)
	unhooking = FALSE
	if(!worked_loose || victim != hooked)
		return
	release("[victim] works [get_mech() || "the exosuit"]'s towing hook loose!")

/// Wirecutters on whatever's hooked cut the line.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_attacked(atom/source, obj/item/tool, mob/living/user, params)
	SIGNAL_HANDLER
	if(!iswirecutter(tool))
		return
	INVOKE_ASYNC(src, PROC_REF(cut_line), user, tool)
	return COMPONENT_NO_AFTERATTACK

/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/cut_line(mob/living/user, obj/item/tool)
	if(!hooked || cutting)
		return
	var/atom/movable/was_hooked = hooked
	user.visible_message(span_warning("[user] starts cutting through the towline on [was_hooked]!"), span_notice("You start cutting through the steel cable..."))
	cutting = TRUE
	var/cut = tool.use_tool(was_hooked, user, MECH_TOW_CUT_TIME, volume = 50)
	cutting = FALSE
	if(!cut || hooked != was_hooked)
		return
	release("[user] cuts through [get_mech() || "the exosuit"]'s towline!")

/*
 * Forces. All in move_resist units: an ordinary person or crate is 1000.
 */

/// How hard `thing` is to drag along the floor. INFINITY for anything that won't move at all.
/proc/get_tow_load(atom/movable/thing)
	if(!thing || thing.anchored || thing.get_move_resist() >= INFINITY)
		return INFINITY
	if(istype(thing, /obj/vehicle/sealed/mecha/modular))
		var/obj/vehicle/sealed/mecha/modular/other = thing
		return other.get_tow_footing()
	if(isvehicle(thing))
		return MECH_TOW_VEHICLE_LOAD
	if(istype(thing, /obj/structure/mecha_wreckage))
		// A dead machine dragging on its side: as heavy as what's left in it.
		var/mass = 0
		for(var/obj/item/mech_part/part in thing)
			mass += part.max_damage * MECH_TOW_MASS_PER_HEALTH * 1.5
		return mass || MECH_TOW_WRECK_LOAD
	if(isitem(thing))
		var/obj/item/item = thing
		// A small thing drags easily, a bulky one less so.
		return thing.get_move_resist() * item.w_class / WEIGHT_CLASS_NORMAL
	if(isobj(thing) && thing.density)
		// Crates, lockers, machines: heavy and grinding along the floor.
		return thing.get_move_resist() * 2
	return thing.get_move_resist()

/// The exosuit's mass: its parts (the heavier ones are the tougher ones) and its equipment.
/obj/vehicle/sealed/mecha/modular/proc/get_tow_mass()
	. = 0
	for(var/obj/item/mech_part/part as anything in get_parts())
		. += part.max_damage
	. += MECH_TOW_EQUIPMENT_MASS * length(flat_equipment)
	. *= MECH_TOW_MASS_PER_HEALTH

/// The legs' grip on the ground, per unit of mass: the best pair's traction, much less on one leg,
/// none with no working legs.
/obj/vehicle/sealed/mecha/modular/proc/get_leg_traction()
	var/sides = get_working_leg_sides()
	if(!sides)
		return 0
	. = 0
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		if(leg.is_functional())
			. = max(., leg.tow_traction)
	if(sides < 2)
		. *= 0.4

/// How hard the exosuit can haul a load by walking away from it.
/obj/vehicle/sealed/mecha/modular/proc/get_tow_pull()
	return flipped ? 0 : get_tow_mass() * get_leg_traction()

/// How hard the exosuit is to drag: its mass, dug in by its legs. Without legs, or lying on its
/// side, it sits on the ground and drags reasonably hard.
/obj/vehicle/sealed/mecha/modular/proc/get_tow_footing()
	if(flipped)
		return get_tow_mass() * 1.5
	return get_tow_mass() * max(get_leg_traction(), 0.8)

/// TRUE if the legs are braced against being dragged: it slides instead of falling over.
/obj/vehicle/sealed/mecha/modular/proc/is_braced_for_towing()
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		if(leg.tow_braced && leg.is_functional())
			return TRUE
	return !length(get_leg_parts())

/*
 * The line going taut.
 */

/// The exosuit tries to step to `new_loc`. If that would stretch the line, it has to haul the load
/// along first; if it can't, it can't take the step.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_mech_pre_move(obj/vehicle/sealed/mecha/modular/mech, atom/new_loc, direction)
	// A step that was blocked after all never got to haul its load.
	haul_after_step = FALSE
	hauled_this_step = FALSE
	if(hauling || !hooked || !isturf(new_loc) || get_dist(new_loc, hooked) <= line_length)
		return
	if(pay_out(get_dist(new_loc, hooked)))
		return
	var/load = get_tow_load(hooked)
	var/pull = mech.get_tow_pull()
	var/tension = min(load, pull)
	last_tension = tension
	if(tension > MECH_TOW_LINE_STRENGTH)
		INVOKE_ASYNC(src, PROC_REF(snap))
		return
	if(load <= pull)
		var/turf/load_step = get_step_towards(hooked, new_loc)
		if(load_step == mech.loc)
			// Straight behind: it takes the exosuit's place once the exosuit's moved off it.
			haul_after_step = TRUE
			hauled_this_step = TRUE
			return
		if(move_end(hooked, load_step) && get_dist(new_loc, hooked) <= line_length)
			hauled_this_step = TRUE
			return
	strain_message("[mech] strains against its towline, but [hooked] won't budge.")
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/// Something hooked tries to move away. Stronger than the exosuit's footing, it drags the exosuit
/// along; otherwise the line holds it back.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_pre_move(atom/movable/load, atom/new_loc, direction)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(hauling || !mech || !isturf(new_loc) || get_dist(new_loc, mech) <= line_length)
		return
	if(pay_out(get_dist(new_loc, mech)))
		return
	var/footing = mech.get_tow_footing()
	var/tension = min(load.move_force, footing)
	last_tension = tension
	if(tension > MECH_TOW_LINE_STRENGTH)
		INVOKE_ASYNC(src, PROC_REF(snap))
		return
	if(load.move_force > footing && drag_mech(get_step_towards(mech, new_loc)) && get_dist(new_loc, mech) <= line_length)
		return
	if(ismob(load) && COOLDOWN_FINISHED(src, strain_message_cooldown))
		to_chat(load, span_warning("The towline pulls taut and holds you back!"))
		COOLDOWN_START(src, strain_message_cooldown, 2 SECONDS)
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/obj/item/mecha_parts/mecha_equipment/towing_winch/process(delta_time)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!hooked || !mech)
		release(silent = TRUE)
		return PROCESS_KILL
	if(QDELETED(towline))
		release("[mech]'s towline comes loose!")
		return PROCESS_KILL
	update_line_look()
	if(mode != MECH_TOW_MODE_WINCH || !COOLDOWN_FINISHED(src, reel_cooldown))
		return
	COOLDOWN_START(src, reel_cooldown, MECH_TOW_REEL_DELAY)
	// The motor needs power; without it the brake just holds the line.
	if(mech.power != MECH_POWER_ON || !mech.use_power(MECH_TOW_REEL_POWER))
		return
	if(line_length > 1)
		line_length--
		playsound(mech, 'sound/mecha/hydraulic.ogg', 25, TRUE)
	if(get_dist(mech, hooked) > line_length)
		winch_pull()
	mech.update_hud()

/**
 * The winch reels against a taut line with MECH_TOW_WINCH_FORCE. Whichever end gives first moves a
 * step towards the other: the load if it's lighter than the exosuit's footing, otherwise the
 * exosuit (likely knocked over, unless braced). If neither can move, the line snaps once the strain
 * is past its strength; below that the winch just stalls.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/winch_pull()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	var/load = get_tow_load(hooked)
	var/footing = mech.get_tow_footing()
	// The lighter end goes first. If it's stuck (a wall in the way), the other end has to give.
	if(load <= footing)
		if(load <= MECH_TOW_WINCH_FORCE && check_strain(min(load, footing)) && move_end(hooked, get_step_towards(hooked, mech)))
			return TRUE
		load = INFINITY
	if(!hooked)
		return FALSE // Snapped.
	if(footing <= MECH_TOW_WINCH_FORCE && check_strain(min(load, footing)) && drag_mech(get_step_towards(mech, hooked)))
		return TRUE
	if(!hooked)
		return FALSE
	// Neither end will give: the winch strains the line with all it has.
	if(!check_strain(min(load, footing, MECH_TOW_WINCH_FORCE)))
		return FALSE
	strain_message("[mech]'s winch whines and stalls against the taut towline.")
	return FALSE

/// Free spool: lets out line to `wanted` tiles if there's that much on the drum. Returns TRUE if it did.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/pay_out(wanted)
	if(mode != MECH_TOW_MODE_SLACK || wanted > MECH_TOW_HOOK_RANGE)
		return FALSE
	line_length = max(line_length, wanted)
	last_tension = 0
	update_line_look()
	return TRUE

/// Colours the line by its strain: grey when slack, warming to red near its breaking point.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/update_line_look()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!towline?.visuals || !mech || !hooked)
		return
	if(get_dist(mech, hooked) < line_length)
		last_tension = 0
	var/strain = clamp(last_tension / MECH_TOW_LINE_STRENGTH, 0, 1)
	towline.visuals.color = strain ? rgb(170 + 85 * strain, 170 - 120 * strain, 170 - 140 * strain) : "#9a9a9a"

/// Records `tension` on the line and snaps it if that's too much. Returns TRUE if it held.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/check_strain(tension)
	last_tension = tension
	if(tension > MECH_TOW_LINE_STRENGTH)
		snap()
		return FALSE
	update_line_look()
	return TRUE

/// Moves `end` (the load) to `destination` on the line's account. Returns TRUE if it got there.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/move_end(atom/movable/end, turf/destination)
	if(!end || !destination || end.anchored)
		return FALSE
	hauling = TRUE
	var/moved = end.Move(destination, get_dir(end, destination)) && end.loc == destination
	hauling = FALSE
	if(moved && isliving(end))
		var/mob/living/dragged = end
		to_chat(dragged, span_warning("You're dragged along by the towline!"))
		// Yanked off your feet and hauled along the floor, unless you're big enough to stay up.
		if(dragged.mob_size < MOB_SIZE_BIG)
			dragged.Knockdown(1 SECONDS)
	return moved

/// The exosuit is dragged a step to `destination` by its own line. Unless its legs are braced for it,
/// it's likely to go over. Returns TRUE if it moved.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/drag_mech(turf/destination)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech || !destination || mech.anchored)
		return FALSE
	var/facing = mech.dir
	hauling = TRUE
	var/moved = mech.Move(destination, get_dir(mech, destination)) && mech.loc == destination
	hauling = FALSE
	if(!moved)
		return FALSE
	mech.setDir(facing)
	mech.visible_message(span_danger("[mech] is dragged along by its towline!"))
	if(!mech.flipped && !mech.is_braced_for_towing() && prob(MECH_TOW_TOPPLE_CHANCE))
		mech.fall_over(mech.pick_fall_side(MECH_FLIP_FRONT), "is yanked off its feet by its towline")
	return TRUE

/// Tells the pilots (and anyone hooked) about the strain, now and then.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/strain_message(text)
	if(!COOLDOWN_FINISHED(src, strain_message_cooldown))
		return
	COOLDOWN_START(src, strain_message_cooldown, 2 SECONDS)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(mech)
		to_chat(mech.occupants, "[icon2html(mech, mech.occupants)][span_warning(text)]")
		playsound(mech, 'sound/effects/metal_creaking.ogg', 30, TRUE)

/// The line parts under too much strain and whips cable fragments out from both ends.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/snap()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!hooked || !mech)
		return
	var/turf/mech_end = get_turf(mech)
	var/turf/hook_end = get_turf(hooked)
	mech.visible_message(span_userdanger("[mech]'s towline snaps with a deafening crack!"), blind_message = span_hear("You hear a cable snap like a gunshot!"))
	mech.log_message("Towline snapped at [last_tension] tension.", LOG_MECHA)
	var/list/line_turfs = get_line(mech_end, hook_end)
	release(silent = TRUE)
	// The freed line whips across everyone standing along it.
	for(var/turf/along as anything in line_turfs)
		for(var/mob/living/victim in along)
			if(victim.loc == mech)
				continue
			victim.apply_damage(MECH_TOW_WHIPLASH_DAMAGE, BRUTE, pick(BODY_ZONE_CHEST, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), updating_health = TRUE)
			victim.Knockdown(2 SECONDS)
			to_chat(victim, span_userdanger("The snapped towline whips across you!"))
	playsound(mech_end, 'sound/effects/snap.ogg', 80, TRUE)
	playsound(hook_end, 'sound/effects/snap.ogg', 80, TRUE)
	for(var/turf/end as anything in list(mech_end, hook_end))
		for(var/i in 1 to 3)
			var/atom/movable/projectile/fragment = new(end)
			fragment.generate_bullet(GLOB.ammo_list[/datum/ammo/bullet/towline_fragment])
			fragment.fire_at(null, null, end, fragment.ammo.max_range, fragment.ammo.shell_speed, rand(0, 359))

/*
 * Controls: the hardpoint button switches mode or lets go.
 */

/obj/item/mecha_parts/mecha_equipment/towing_winch/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/towing_winch/get_hud_control_label()
	return "mode"

/obj/item/mecha_parts/mecha_equipment/towing_winch/hud_toggle(mob/user)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech)
		return
	var/list/choices = list()
	choices[mode == MECH_TOW_MODE_TOW ? "tow (set)" : "tow"] = MECH_TOW_MODE_TOW
	choices[mode == MECH_TOW_MODE_WINCH ? "winch (set)" : "winch"] = MECH_TOW_MODE_WINCH
	choices[mode == MECH_TOW_MODE_SLACK ? "slack (set)" : "slack"] = MECH_TOW_MODE_SLACK
	if(hooked)
		choices["let go"] = "release"
	var/picked = modular_mech_pick(user, mech, choices)
	if(!picked || !chassis || !(user in chassis.occupants))
		return
	if(picked == "release")
		release()
		return
	set_mode(picked, user)

/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/set_mode(new_mode, mob/user)
	if(mode == new_mode)
		return FALSE
	mode = new_mode
	COOLDOWN_RESET(src, reel_cooldown)
	if(user)
		chassis?.balloon_alert(user, "[mode] mode")
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(mech)
		mech.update_hud()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/towing_winch/get_hud_state_text()
	return hooked ? "[uppertext(mode)] [line_length]" : uppertext(mode)

/// With the hook on, how near the line is to its breaking strain.
/obj/item/mecha_parts/mecha_equipment/towing_winch/get_hud_status_value()
	if(!hooked)
		return null
	return 1 - clamp(last_tension / MECH_TOW_LINE_STRENGTH, 0, 1)

/// Fragments of a snapped towline.
/datum/ammo/bullet/towline_fragment
	name = "snapped cable"
	icon_state = "flechette"
	ammo_behavior_flags = AMMO_BALLISTIC
	max_range = 5
	damage = 20
	penetration = 10
	accuracy_variation = 10
	shrapnel_chance = 0
