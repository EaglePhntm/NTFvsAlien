/obj/item/mecha_parts/mecha_equipment/towing_winch
	name = "exosuit towing winch"
	desc = "A back-mounted drum of steel cable with a heavy hook. Drags wrecks and crates, or pulls the exosuit towards a wall or anything bolted down."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_tow"
	mech_overlay_state = "mech_tow"
	range = MECHA_MELEE | MECHA_RANGED
	equip_cooldown = 1 SECONDS
	energy_drain = POWER_USAGE_MED
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_BACK)
	usable_while_down = TRUE
	/// What the hook is on, a movable or a wall.
	var/atom/hooked
	var/datum/beam/towline
	/// Length of line paid out, in tiles.
	var/line_length = 0
	/// MECH_TOW_MODE_*.
	var/mode = MECH_TOW_MODE_TOW
	/// Tension when the line last went taut, for the HUD.
	var/last_tension = 0
	/// TRUE while the winch is moving one of the ends, so the line doesn't block it.
	var/hauling = FALSE
	/// The exosuit hauled the load this step, so its next one is slower.
	var/hauled_this_step = FALSE
	/// Haul the load once the exosuit has moved out of its way.
	var/haul_after_step = FALSE
	/// Drag the exosuit once the load has moved out of its way.
	var/drag_after_step = FALSE
	/// Lines left, counting the one in use.
	var/lines = MECH_TOW_MAX_LINES
	/// Damage the current line can take before it breaks.
	var/line_health = MECH_TOW_LINE_HEALTH
	/// Damage the hook can take before it tears off.
	var/attachment_health = 0
	/// The hook was attached by hand, not thrown.
	var/hand_fixed = FALSE
	/// Limb the hook is on, if attached to a human by hand.
	var/hooked_limb
	/// The hooked mob is resisting out of it.
	var/unhooking = FALSE
	/// A pilot is trying to winch the toppled exosuit upright.
	var/righting = FALSE
	/// Someone is cutting the line.
	var/cutting = FALSE
	/// Tension built up by the winch's pulses.
	var/winch_tension = 0
	/// Started from outside, so it runs even with the exosuit powered off.
	var/hand_started = FALSE
	/// The hook item and the mob carrying it.
	var/obj/item/mech_towing_hook/carried_hook
	var/mob/living/carrier
	/// Own channel, so each pulse's sound cuts off the last one.
	var/sound_channel = 0
	COOLDOWN_DECLARE(reel_cooldown)
	COOLDOWN_DECLARE(heave_cooldown)
	COOLDOWN_DECLARE(jam_cooldown)
	COOLDOWN_DECLARE(strain_message_cooldown)

/obj/item/mecha_parts/mecha_equipment/towing_winch/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Modular exosuits only.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/towing_winch/Destroy()
	stow_hook()
	release(silent = TRUE)
	SSsounds.free_datum_channels(src)
	return ..()

/obj/item/mecha_parts/mecha_equipment/towing_winch/detach(atom/moveto)
	stow_hook()
	release(silent = TRUE)
	return ..()

/obj/item/mecha_parts/mecha_equipment/towing_winch/examine(mob/user)
	. = ..()
	. += span_notice("It's set to [mode] mode.")
	. += span_notice("It has [lines] of [MECH_TOW_MAX_LINES] towlines left. [MECH_TOW_LINE_METAL] metal sheets make a new one.")
	if(hooked)
		. += span_notice("Its hook is on [hooked], with [line_length] tile\s of line out.")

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
	if(carrier)
		to_chat(source, "[icon2html(mech, source)][span_warning("[carrier] has the hook.")]")
		return FALSE
	var/atom/thing = get_hook_target(target)
	if(hooked)
		if(thing == hooked)
			release()
			return ..()
		to_chat(source, "[icon2html(mech, source)][span_warning("The hook is already on [hooked]. Click it again to let go.")]")
		return FALSE
	if(!lines)
		to_chat(source, "[icon2html(mech, source)][span_warning("The winch is out of line. It takes [MECH_TOW_LINE_METAL] metal sheets to make more.")]")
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

/// Returns the wall or movable that clicking `target` would hook, or null.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/get_hook_target(atom/target)
	if(istype(target, /obj/hitbox))
		var/obj/hitbox/box = target
		target = box.root
	// Clicking its own line counts as clicking what's on the end.
	if(istype(target, /obj/effect/ebeam/towline))
		var/obj/effect/ebeam/towline/piece = target
		return piece.get_winch() == src ? hooked : null
	if(isclosedturf(target))
		return target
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

/// Hooks onto `thing`. `user` is set if it was attached by hand.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/hook(atom/thing, mob/living/user)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	stow_hook()
	hooked = thing
	line_length = max(1, get_dist(mech, thing))
	last_tension = 0
	winch_tension = 0
	attachment_health = MECH_TOW_ATTACH_HEALTH
	hand_fixed = !!user
	hooked_limb = user && ishuman(thing) ? pick_hooked_limb(thing, user) : null
	draw_line(thing)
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
	if(user)
		user.visible_message(span_warning("[user] attaches [mech]'s towing hook to [thing]!"), span_notice("You attach the towing hook to [thing]."))
	else
		mech.visible_message(span_warning("[mech] throws its towing hook onto [thing]!"))
	mech.log_message("Hooked its towline onto [thing][user ? " by [key_name(user)]" : ""].", LOG_MECHA)
	START_PROCESSING(SSfastprocess, src)
	mech.update_hud()

/// Draws the line from the exosuit to `end`.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/draw_line(atom/end, line_layer = ABOVE_ALL_MOB_LAYER)
	towline = chassis.beam(end, icon_state = "chain", max_distance = MECH_TOW_HOOK_RANGE + 2, beam_type = /obj/effect/ebeam/towline, beam_layer = line_layer)
	// So clicks land on the piece of line, not on the image it shows.
	towline.visuals?.vis_flags |= VIS_INHERIT_ID

/// Returns the zone `user` is aiming at, or the chest if that limb is missing.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/pick_hooked_limb(mob/living/carbon/human/victim, mob/living/user)
	var/zone = check_zone(user.zone_selected)
	var/datum/limb/limb = victim.get_limb(zone)
	return limb && !(limb.limb_status & LIMB_DESTROYED) ? zone : BODY_ZONE_CHEST

/// Draws the line on the floor when slack, above everything when taut.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/lay_line(slack)
	var/new_layer = slack ? LOW_ITEM_LAYER : ABOVE_ALL_MOB_LAYER
	if(towline.beam_layer == new_layer)
		return
	towline.beam_layer = new_layer
	for(var/obj/effect/ebeam/piece as anything in towline.elements)
		piece.layer = new_layer

/// Lets go of whatever is hooked.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/release(message, silent = FALSE)
	if(!hooked)
		return
	var/atom/old_hooked = hooked
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	UnregisterSignal(old_hooked, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED, COMSIG_QDELETING, COMSIG_LIVING_DO_RESIST, COMSIG_ATOM_ATTACKBY))
	if(mech)
		UnregisterSignal(mech, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED))
	hooked = null
	line_length = 0
	haul_after_step = FALSE
	hauled_this_step = FALSE
	drag_after_step = FALSE
	last_tension = 0
	winch_tension = 0
	QDEL_NULL(towline)
	STOP_PROCESSING(SSfastprocess, src)
	if(mech && !silent)
		mech.visible_message(span_notice(message || "[mech] lets go of [old_hooked] and reels in its towline."))
		playsound(mech, 'sound/mecha/hydraulic.ogg', 40, TRUE)
	mech?.update_hud()

/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_deleted(datum/source)
	SIGNAL_HANDLER
	var/obj/broken = source
	var/force = last_tension
	var/turf/where = get_turf(source)
	release(silent = TRUE)
	// Pulled apart on a taut line, what's left of it comes along.
	if(istype(broken) && broken.obj_integrity <= 0 && force > 0 && where)
		addtimer(CALLBACK(src, PROC_REF(fling_debris), where, force), 1)

/// Finishes hauling or dragging after a move, and releases the hook if the ends ended up too far apart.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_end_moved(atom/movable/mover, atom/old_loc, movement_dir, forced)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech || !hooked)
		return
	if(!(isturf(hooked) || isturf(hooked.loc)) || !isturf(mech.loc) || hooked.z != mech.z || get_dist(mech, hooked) > MECH_TOW_HOOK_RANGE + 1)
		release("[mech]'s towing hook is torn loose!")
		return
	// Armoured vehicles use forceMove(), so on_load_pre_move() never sees them.
	if(mover == hooked && !hauling && isarmoredvehicle(hooked) && get_dist(mech, hooked) > line_length && !pay_out(get_dist(mech, hooked)))
		last_tension = min(get_tow_effort(hooked), mech.get_tow_footing())
		drag_after_step = !lose_footing(get_dir(mech, hooked))
		if(!hooked)
			return
		line_length = get_dist(mech, hooked)
	if(mover == hooked && drag_after_step)
		drag_after_step = FALSE
		if(drag_mech(get_step_towards(mech, hooked)) && isarmoredvehicle(hooked))
			line_length = max(1, get_dist(mech, hooked))
	if(mover == mech && haul_after_step)
		haul_after_step = FALSE
		move_end(hooked, get_step_towards(hooked, mech))
	if(mover == mech && hauled_this_step)
		// Slower the heavier the load is.
		hauled_this_step = FALSE
		var/pull = mech.get_tow_pull()
		var/load = get_tow_load(hooked)
		if(pull > 0)
			COOLDOWN_START(mech, cooldown_vehicle_move, mech.move_delay * (1 + clamp(load / pull, 0, 1)))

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

/// Lets wirecutters cut the line.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_attacked(atom/source, obj/item/tool, mob/living/user, params)
	SIGNAL_HANDLER
	if(!iswirecutter(tool))
		return
	INVOKE_ASYNC(src, PROC_REF(cut_line), user, tool)
	return COMPONENT_NO_AFTERATTACK

/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/cut_line(mob/living/user, obj/item/tool)
	if(!hooked || cutting)
		return
	var/atom/was_hooked = hooked
	user.visible_message(span_warning("[user] starts cutting through the towline on [was_hooked]!"), span_notice("You start cutting through the steel cable..."))
	cutting = TRUE
	var/cut = tool.use_tool(was_hooked, user, MECH_TOW_CUT_TIME, volume = 50)
	cutting = FALSE
	if(!cut || hooked != was_hooked)
		return
	chassis?.visible_message(span_danger("[user] cuts through [chassis]'s towline!"))
	lose_line()

/// Damages the line. Breaks it at 0 health.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/damage_line(amount, mob/living/attacker)
	if(!towline || amount <= 0)
		return
	line_health -= amount
	if(line_health > 0)
		return
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	mech.visible_message(span_danger("[mech]'s towline breaks!"), blind_message = span_hear("You hear a loud snap!"))
	mech.log_message("Towline broken[attacker ? " by [key_name(attacker)]" : ""].", LOG_MECHA)
	playsound(mech, 'sound/effects/snap.ogg', 60, TRUE)
	lose_line()

/// Lets go of everything and uses up the current line.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/lose_line()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	lines = max(lines - 1, 0)
	line_health = MECH_TOW_LINE_HEALTH
	stow_hook()
	release(silent = TRUE)
	if(!mech)
		return
	if(length(mech.occupants))
		to_chat(mech.occupants, "[icon2html(mech, mech.occupants)][span_warning(lines ? "The winch has [lines] line\s left." : "The winch is out of line!")]")
	mech.update_hud()

/// Makes a new line from metal sheets. Returns TRUE if `sheets` is metal and there's room for a line.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/restock(obj/item/stack/sheet/metal/sheets, mob/living/user)
	if(!istype(sheets) || lines >= MECH_TOW_MAX_LINES)
		return FALSE
	if(sheets.get_amount() < MECH_TOW_LINE_METAL)
		to_chat(user, span_warning("You need [MECH_TOW_LINE_METAL] metal sheets to make a new towline."))
		return TRUE
	to_chat(user, span_notice("You start making a new towline for [src]..."))
	if(!do_after(user, MECH_TOW_RESTOCK_TIME, TRUE, chassis || src, BUSY_ICON_BUILD) || lines >= MECH_TOW_MAX_LINES || !sheets.use(MECH_TOW_LINE_METAL))
		return TRUE
	lines++
	playsound(chassis || src, 'sound/weapons/cablecuff.ogg', 40, TRUE)
	to_chat(user, span_notice("You wind a new towline onto [src]. It has [lines] of [MECH_TOW_MAX_LINES]."))
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	mech?.update_hud()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/towing_winch/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/metal))
		if(!restock(I, user))
			to_chat(user, span_notice("[src] already has [lines] towlines."))
		return TRUE
	return ..()

/// A piece of towline. Damage to any piece goes to the whole line.
/obj/effect/ebeam/towline
	name = "towline"
	desc = "A steel cable from an exosuit's winch. It could be broken with enough force, or cut with wirecutters."
	mouse_opacity = MOUSE_OPACITY_ICON
	obj_flags = CAN_BE_HIT
	resistance_flags = RESIST_ALL | PROJECTILE_IMMUNE | XENO_DAMAGEABLE

/// The winch this line belongs to, or null if the line is gone.
/obj/effect/ebeam/towline/proc/get_winch()
	var/obj/vehicle/sealed/mecha/modular/mech = owner?.origin
	if(!istype(mech))
		return null
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = mech.get_winch()
	return winch?.towline == owner ? winch : null

/obj/effect/ebeam/towline/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	if(effects)
		play_attack_sound(damage_amount, damage_type, armor_type)
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_winch()
	winch?.damage_line(damage_amount, blame_mob)
	return damage_amount

/obj/effect/ebeam/towline/attackby(obj/item/attacking_item, mob/user, params)
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_winch()
	if(!winch || !iswirecutter(attacking_item))
		return ..()
	INVOKE_ASYNC(winch, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment/towing_winch, cut_line), user, attacking_item)
	return TRUE

// Bare hands work, slowly.
/obj/effect/ebeam/towline/attack_hand(mob/living/user)
	. = ..()
	if(. || user.a_intent != INTENT_HARM || !user.melee_damage)
		return
	user.changeNext_move(CLICK_CD_MELEE)
	user.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
	user.visible_message(span_warning("[user] hits [src]!"), span_warning("You hit [src]!"), visible_message_flags = COMBAT_MESSAGE)
	take_damage(user.melee_damage, BRUTE, MELEE, blame_mob = user)
	return TRUE

/*
 * Forces, in move_resist units. A person or crate is 1000.
 */

/// TRUE for walls and anchored things, which an exosuit can winch itself to.
/proc/is_tow_anchor(atom/movable/thing)
	return isturf(thing) || (ismovable(thing) && thing.anchored)

/// How hard `thing` is to drag. INFINITY if it can't be moved.
/proc/get_tow_load(atom/movable/thing)
	if(is_tow_anchor(thing))
		return INFINITY
	// Vehicles go by mass, as their move_resist is often INFINITY.
	if(isvehicle(thing))
		var/obj/vehicle/vehicle = thing
		return vehicle.get_towed_drag()
	if(!thing || thing.get_move_resist() >= INFINITY)
		return INFINITY
	if(istype(thing, /obj/structure/mecha_wreckage))
		// Goes by the parts left in it.
		var/mass = 0
		for(var/obj/item/mech_part/part in thing)
			mass += part.max_damage * MECH_TOW_MASS_PER_HEALTH * 1.5
		return mass || MECH_TOW_WRECK_LOAD
	if(isitem(thing))
		var/obj/item/item = thing
		return thing.get_move_resist() * item.w_class / WEIGHT_CLASS_NORMAL
	if(istype(thing, /obj/structure/crate_rack)) // On castors.
		return thing.get_physical_weight() * TRAILER_ROLLING_DRAG
	if(isobj(thing) && thing.density)
		// Crates, lockers and machines.
		return thing.get_move_resist() * 2
	return thing.get_move_resist()

/// How hard `thing` pulls when it moves by itself.
/proc/get_tow_effort(atom/movable/thing)
	if(istype(thing, /obj/vehicle/sealed/mecha/modular))
		var/obj/vehicle/sealed/mecha/modular/other = thing
		return other.get_tow_pull()
	if(isvehicle(thing))
		var/obj/vehicle/vehicle = thing
		return vehicle.get_tow_mass()
	return thing.move_force

/// Vehicle mass in move_resist units, based on its health and size.
/obj/vehicle/proc/get_tow_mass()
	return max_integrity * MECH_TOW_VEHICLE_MASS_PER_HEALTH

/obj/vehicle/ridden/powerloader/get_tow_mass()
	return ..() + MECH_TOW_CARGO_LOADER_COUNTERWEIGHT

/obj/vehicle/sealed/mecha/get_tow_mass()
	return max_integrity * MECH_TOW_MECHA_MASS_PER_HEALTH

/obj/vehicle/sealed/armored/get_tow_mass()
	. = max_integrity * MECH_TOW_ARMORED_MASS_PER_HEALTH
	if(istype(hitbox))
		. *= (hitbox.vehicle_length / ICON_SIZE_ALL) * (hitbox.vehicle_width / ICON_SIZE_ALL)

/// How hard a vehicle is to tow.
/obj/vehicle/proc/get_towed_drag()
	return get_tow_mass() * MECH_TOW_ROLLING_DRAG

/obj/vehicle/sealed/mecha/get_towed_drag()
	return get_tow_mass()

/**
 * Pulls an armoured vehicle one step towards `destination`. They use forceMove(), so this checks for
 * obstacles first. Returns TRUE if it moved.
 */
/obj/vehicle/sealed/armored/proc/tow_to(turf/destination)
	var/direction = get_dir(src, destination)
	if(ISDIAGONALDIR(direction))
		direction &= pick(NORTH|SOUTH, EAST|WEST)
	if(!direction)
		return FALSE
	var/atom/movable/body = hitbox || src
	var/list/covered = body.locs.Copy()
	for(var/turf/under as anything in covered)
		var/turf/next = get_step(under, direction)
		if(next in covered)
			continue
		if(!next || next.density)
			return FALSE
		for(var/atom/movable/thing as anything in next)
			if(thing.density && !thing.CanPass(src, direction))
				return FALSE
	forceMove(get_step(src, direction))
	last_move = direction
	last_move_time = world.time
	return TRUE

/// Mass of the exosuit's parts and equipment.
/obj/vehicle/sealed/mecha/modular/get_tow_mass()
	. = 0
	for(var/obj/item/mech_part/part as anything in get_parts())
		. += part.max_damage
	. += MECH_TOW_EQUIPMENT_MASS * length(flat_equipment)
	. *= MECH_TOW_MASS_PER_HEALTH

/// The best working leg's traction. Reduced on one leg, 0 with none.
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

/// How hard the exosuit pulls when walking.
/obj/vehicle/sealed/mecha/modular/proc/get_tow_pull()
	return flipped ? 0 : get_tow_mass() * get_leg_traction()

/// How much force it takes to drag the exosuit.
/obj/vehicle/sealed/mecha/modular/proc/get_tow_footing()
	if(flipped)
		return get_tow_mass() * MECH_TOW_FLIPPED_DRAG
	return get_tow_mass() * max(get_leg_traction(), 0.8) * (legs_locked ? MECH_LEG_LOCK_FOOTING : 1)

// Unlocked tracks, wheels and quadlegs roll. Anything else has to be dragged against its footing.
/obj/vehicle/sealed/mecha/modular/get_towed_drag()
	if(can_lock_legs() && !legs_locked)
		return min(get_tow_mass() * MECH_TOW_ROLLING_DRAG, get_tow_footing())
	return get_tow_footing()

/// TRUE if it has tracks, wheels, quadlegs or no legs, which rarely trip while towed.
/obj/vehicle/sealed/mecha/modular/proc/is_braced_for_towing()
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		if(leg.tow_braced && leg.is_functional())
			return TRUE
	return !length(get_leg_parts())

/// Percent chance, before stability, that winching itself a step `pull_dir` topples it.
/obj/vehicle/sealed/mecha/modular/proc/get_self_winch_topple_chance(pull_dir)
	. = is_braced_for_towing() ? MECH_SELF_WINCH_TOPPLE_CHANCE_BRACED : MECH_SELF_WINCH_TOPPLE_CHANCE
	if(!(pull_dir & dir))
		. *= MECH_SELF_WINCH_TOPPLE_ASKEW

/// TRUE if `towed` is being winched in and is already adjacent, so it can't trip.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/is_holding_up(obj/vehicle/sealed/mecha/modular/towed)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return mech && towed == hooked && mode == MECH_TOW_MODE_WINCH && is_motor_running() && get_dist(mech, towed) <= 1

/// Percent chance to topple instead of slide when pulled harder than its footing. Goes up with footing.
/obj/vehicle/sealed/mecha/modular/proc/get_tow_tip_chance()
	return MECH_TOW_TIP_CHANCE * clamp((get_tow_footing() - MECH_TOW_SLIDE_FOOTING) / (MECH_TOW_TIP_FOOTING - MECH_TOW_SLIDE_FOOTING), 0, 1)

/// Being towed uses as much power per tile as walking.
/obj/vehicle/sealed/mecha/modular/proc/walk_on_towline()
	if(power != MECH_POWER_ON || flipped || !step_energy_drain)
		return
	if(!use_power(step_energy_drain))
		power_down("Power failure!")

/// Percent chance per tile that being towed topples it.
/obj/vehicle/sealed/mecha/modular/proc/get_towed_topple_chance()
	var/terrain = get_terrain_topple_chance(loc)
	if(legs_locked)
		return MECH_TOWED_TOPPLE_CHANCE + terrain
	if(is_braced_for_towing())
		return (MECH_TOWED_TOPPLE_CHANCE_BRACED + terrain) * (100 - get_stability()) / 100
	. = (MECH_TOWED_TOPPLE_CHANCE + terrain * MECH_TOWED_TERRAIN_MULT) * (100 - get_stability()) / 100
	if(has_stiff_legs())
		. = max(., MECH_TOWED_STIFF_TOPPLE_CHANCE)

/// TRUE if it's on ordinary legs with the power off.
/obj/vehicle/sealed/mecha/modular/proc/has_stiff_legs()
	return power != MECH_POWER_ON && !is_braced_for_towing()

/// The side of the exosuit (MECH_FLIP_*) towards `direction`.
/obj/vehicle/sealed/mecha/modular/proc/get_side_facing(direction)
	if(direction & dir)
		return MECH_FLIP_FRONT
	if(direction & REVERSE_DIR(dir))
		return MECH_FLIP_BACK
	return (direction & turn(dir, 90)) ? MECH_FLIP_LEFT : MECH_FLIP_RIGHT

/*
 * Leg lock, for tracks, wheels and quadlegs. Set from the settings menu. The exosuit can't move or turn but is
 * much harder to drag.
 */

/obj/vehicle/sealed/mecha/modular
	var/legs_locked = FALSE

/// TRUE if all its legs work and can be locked.
/obj/vehicle/sealed/mecha/modular/proc/can_lock_legs()
	var/list/leg_parts = get_leg_parts()
	if(!length(leg_parts) || flipped)
		return FALSE
	for(var/obj/item/mech_part/legs/leg as anything in leg_parts)
		if(!leg.can_lock || !leg.is_functional())
			return FALSE
	return TRUE

/// Locks or frees the legs. Returns TRUE if that changed.
/obj/vehicle/sealed/mecha/modular/proc/set_legs_locked(locked, mob/user)
	if(legs_locked == locked)
		return FALSE
	if(locked && (!can_lock_legs() || jumping || climbing))
		if(user)
			balloon_alert(user, "can't lock the legs!")
		return FALSE
	legs_locked = locked
	if(user)
		balloon_alert(user, "legs [locked ? "locked" : "free"]")
	visible_message(span_notice("[src]'s [get_leg_name()] [locked ? "lock in place" : "unlock"]."))
	playsound(src, 'sound/mecha/hydraulic.ogg', 50, TRUE)
	log_message("Legs [locked ? "locked" : "unlocked"][user ? " by [key_name(user)]" : ""].", LOG_MECHA)
	return TRUE

/// Name of its legs, for messages.
/obj/vehicle/sealed/mecha/modular/proc/get_leg_name()
	var/obj/item/mech_part/legs/leg = left_leg || right_leg
	return leg?.name || "legs"

/// Returns TRUE and tells `user` if the legs are locked.
/obj/vehicle/sealed/mecha/modular/proc/check_legs_locked(mob/user)
	if(!legs_locked)
		return FALSE
	if(user && !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
		balloon_alert(user, "legs are locked!")
		TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
	return TRUE

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	if(legs_locked)
		. += span_notice("Its [get_leg_name()] are locked in place.")
	if(get_winch() && !(user in occupants))
		. += span_notice("Alt-click it while adjacent to use its towing winch.")

/*
 * Taut line.
 */

/// Blocks the exosuit's step if it would stretch the line and the load can't be hauled along.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_mech_pre_move(obj/vehicle/sealed/mecha/modular/mech, atom/new_loc, direction)
	// Left over if the last step was blocked.
	haul_after_step = FALSE
	hauled_this_step = FALSE
	if(hauling || !hooked || !isturf(new_loc) || get_dist(new_loc, hooked) <= line_length)
		return
	if(pay_out(get_dist(new_loc, hooked)))
		return
	var/load = get_tow_load(hooked)
	var/pull = mech.get_tow_pull()
	last_tension = min(load, pull)
	if(last_tension <= MECH_TOW_LINE_STRENGTH && load <= pull)
		if(haul_along(mech, new_loc))
			return
	else if(heave(mech, new_loc, load, pull) || !hooked)
		return
	strain_message("[mech] strains against its towline, but [hooked] won't budge.")
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/// Moves the load along with the exosuit's step to `new_loc`. Returns TRUE if the step can go ahead.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/haul_along(obj/vehicle/sealed/mecha/modular/mech, turf/new_loc)
	var/turf/load_step = get_step_towards(hooked, new_loc)
	if(load_step == mech.loc)
		// The exosuit is in the way until it has moved.
		haul_after_step = TRUE
		hauled_this_step = TRUE
		return TRUE
	var/moved = move_end(hooked, load_step)
	if(!hooked) // It came off.
		return TRUE
	if(moved && get_dist(new_loc, hooked) <= line_length)
		hauled_this_step = TRUE
		return TRUE
	return FALSE

/// Walking against a load that's too heavy. It may shift, the line may snap, or the exosuit may topple.
/// Returns TRUE if the step can go ahead.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/heave(obj/vehicle/sealed/mecha/modular/mech, turf/new_loc, load, pull)
	if(!COOLDOWN_FINISHED(src, heave_cooldown))
		return FALSE
	COOLDOWN_START(src, heave_cooldown, MECH_TOW_HEAVE_DELAY)
	if(prob(get_luck_chance(min(pull, MECH_TOW_LINE_STRENGTH), load)))
		return haul_along(mech, new_loc)
	if(min(load, pull) > MECH_TOW_LINE_STRENGTH && prob(MECH_TOW_GIVE_CHANCE))
		INVOKE_ASYNC(src, PROC_REF(snap))
		return TRUE
	if(is_tow_anchor(hooked))
		// Once it's loose the exosuit walks on: the line has gone slack or is light enough to pull.
		if(wrench_anchor(min(pull, MECH_TOW_LINE_STRENGTH)))
			return TRUE
	else
		mech.try_topple(MECH_TOW_HEAVE_TOPPLE_CHANCE, "loses its footing hauling on its towline", MECH_FLIP_FRONT)
	return FALSE

/// Percent chance that `pull` shifts a `load` that's too heavy for it.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/get_luck_chance(pull, load)
	if(load >= INFINITY || load <= 0)
		return 0
	return MECH_TOW_LUCK_CHANCE * min(pull / load, 1) ** MECH_TOW_LUCK_POWER

/// The load moving by itself. It drags or topples the exosuit if it's strong enough, and is blocked if not.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_load_pre_move(atom/movable/load, atom/new_loc, direction)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	drag_after_step = FALSE
	if(hauling || !mech || !isturf(new_loc) || get_dist(new_loc, mech) <= line_length)
		return
	if(pay_out(get_dist(new_loc, mech)))
		return
	var/effort = get_tow_effort(load)
	var/footing = mech.get_tow_footing()
	last_tension = min(effort, footing)
	if(effort > footing)
		if(!lose_footing(get_dir(mech, new_loc)))
			drag_after_step = TRUE
			return
	else if(last_tension > MECH_TOW_LINE_STRENGTH)
		INVOKE_ASYNC(src, PROC_REF(snap))
	if(!hooked)
		return // The line snapped.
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
	if(isturf(hooked) && !isclosedturf(hooked)) // The wall was destroyed.
		release("[mech]'s towing hook comes loose from the rubble!")
		return PROCESS_KILL
	update_line_look()
	if(mode != MECH_TOW_MODE_WINCH || !COOLDOWN_FINISHED(src, reel_cooldown))
		return
	COOLDOWN_START(src, reel_cooldown, MECH_TOW_REEL_DELAY)
	if(is_reeled_in())
		winch_tension = 0
		line_length = max(1, get_dist(mech, hooked))
		if(can_winch_upright())
			INVOKE_ASYNC(src, PROC_REF(winch_upright))
		return
	// Without power it only holds the line.
	if(!is_motor_running() || !mech.use_power(MECH_TOW_REEL_POWER))
		return
	if(!sound_channel)
		sound_channel = SSsounds.reserve_sound_channel(src) || 0
	playsound(mech, 'sound/mecha/hydraulic.ogg', 30, TRUE, channel = sound_channel)
	winch_pulse()
	mech.update_hud()

/// TRUE if the exosuit is on, or the winch was started from outside and there's charge.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/is_motor_running()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return mech && (mech.power == MECH_POWER_ON || (hand_started && mech.get_charge() > 0))

/// TRUE if the two ends are adjacent. Checks the whole hitbox of big vehicles.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/is_reeled_in()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(get_dist(mech, hooked) <= 1)
		return TRUE
	var/obj/vehicle/vehicle = hooked
	if(!istype(vehicle) || !istype(vehicle.hitbox))
		return FALSE
	for(var/turf/edge as anything in vehicle.hitbox.locs)
		if(get_dist(mech, edge) <= 1)
			return TRUE
	return FALSE

/**
 * One pulse of the winch. Takes in slack, then builds up tension. Once there's enough to move the weaker end,
 * or as much as the line can take, it pulls.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/winch_pulse()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(get_dist(mech, hooked) < line_length)
		line_length--
		winch_tension = 0
		return
	var/needed = min(get_tow_load(hooked), mech.get_tow_footing(), MECH_TOW_LINE_STRENGTH)
	if(is_tow_anchor(hooked)) // Winching itself along never snaps the line.
		needed = min(needed, MECH_TOW_LINE_STRENGTH * 0.8)
	var/first_pulse = !winch_tension
	winch_tension = min(winch_tension + MECH_TOW_PULSE_TENSION, needed)
	last_tension = winch_tension
	update_line_look()
	if(first_pulse || winch_tension < needed)
		return
	if(winch_pull() && hooked)
		winch_tension *= MECH_TOW_TENSION_KEPT
		line_length = max(1, get_dist(mech, hooked))

/**
 * Pulls the two ends a step closer. Loads heavier than the exosuit's footing rarely move, and can topple it,
 * drag it or snap the line instead. Returns TRUE if either end moved.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/winch_pull()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(is_tow_anchor(hooked))
		// Whichever holds on worse gives. Something sound pulls the exosuit along; a damaged wall, or one
		// holding too heavy an exosuit, may come apart instead.
		if(!mech.legs_locked && get_tow_hold(hooked) > last_tension && self_winch())
			return TRUE
		if(wrench_anchor(last_tension))
			return FALSE
		if(!hooked)
			return FALSE
		if(mech.legs_locked)
			strain_message("[mech]'s winch stalls. Its legs are locked and [hooked] won't budge.")
			return FALSE
		if(self_winch())
			return TRUE
		strain_message("[mech]'s winch stalls. Something is in the way.")
		return FALSE
	var/load = get_tow_load(hooked)
	var/footing = mech.get_tow_footing()
	var/limit = min(footing, MECH_TOW_LINE_STRENGTH)
	if(load <= limit)
		if(move_end(hooked, get_step_towards(hooked, mech)))
			return TRUE
		// Stuck on something. move_end() already damaged the load and hook.
		if(hooked)
			strain_message("[mech]'s winch whines, but [hooked] is stuck!")
		return FALSE
	if(prob(get_luck_chance(limit, load)) && move_end(hooked, get_step_towards(hooked, mech)))
		mech.visible_message(span_warning("[hooked] lurches towards [mech]!"))
		return TRUE
	// A toppled exosuit can't hold its ground.
	if(!mech.flipped && !prob(MECH_TOW_GIVE_CHANCE))
		strain_message("[mech]'s winch whines against the taut towline, but [hooked] won't budge.")
		return FALSE
	last_tension = min(load, footing)
	if(lose_footing(get_dir(mech, hooked)))
		return FALSE
	return drag_mech(get_step_towards(mech, hooked))

/// Pulled harder than its footing, the exosuit may topple or the line may snap. Returns FALSE if it only slides.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/lose_footing(pull_dir)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech.flipped && prob(mech.get_tow_tip_chance()))
		mech.fall_over(mech.pick_fall_side(mech.get_side_facing(pull_dir)), "is yanked off its feet by its towline")
		return TRUE
	if(last_tension > MECH_TOW_LINE_STRENGTH)
		INVOKE_ASYNC(src, PROC_REF(snap))
		return TRUE
	return FALSE

/// Damages the load and the hook while the load is stuck on something, and anyone it's crushing.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/strain_attachment(atom/movable/load, pull_dir)
	if(load != hooked || !COOLDOWN_FINISHED(src, jam_cooldown))
		return
	COOLDOWN_START(src, jam_cooldown, 1 SECONDS)
	load.Shake(duration = 0.3 SECONDS)
	playsound(load, 'sound/effects/metal_creaking.ogg', 40, TRUE)
	if(isliving(load))
		wrench_mob(load, MECH_TOW_JAM_DAMAGE, TRUE)
		return
	if(isobj(load))
		var/atom/obstacle = get_ram_obstacle(load, pull_dir)
		if(obstacle)
			hit_obstacle(load, obstacle, pull_dir)
		if(QDELETED(src) || QDELETED(load))
			return
		var/obj/thing = load
		thing.take_damage(MECH_TOW_JAM_DAMAGE, BRUTE)
	attachment_health -= MECH_TOW_JAM_DAMAGE
	if(hooked && attachment_health <= 0)
		release("[get_mech()]'s towing hook tears loose from [load]!")

/**
 * Effects of the hook pulling on a mob.
 * - Thrown hooks do no damage and slip off quickly.
 * - On arms and legs, a hook attached by hand only does damage while the mob is `stuck`, until the limb tears off.
 * - Anywhere else, every pull does damage and makes the hook more likely to slip off.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/wrench_mob(mob/living/victim, damage, stuck)
	if(!hand_fixed)
		loosen_hook(victim, damage * MECH_TOW_THROWN_SLIP)
		return
	var/datum/limb/limb
	if(ishuman(victim))
		var/mob/living/carbon/human/person = victim
		limb = person.get_limb(hooked_limb)
		// Slips off before it does enough damage to sever the head or gib the body.
		if(!limb || (limb.limb_status & LIMB_DESTROYED) || (limb.vital && limb.brute_dam + damage * 2 >= limb.max_damage * LIMB_MAX_DAMAGE_SEVER_RATIO))
			release("[get_mech()]'s towing hook slips off [victim]!")
			return
	var/locked_in = limb && !limb.vital
	if(locked_in && !stuck)
		return
	victim.apply_damage(damage, BRUTE, hooked_limb, updating_health = TRUE)
	to_chat(victim, span_userdanger("The towing hook wrenches at your [limb?.display_name || "body"]!"))
	if(hooked != victim)
		return
	if(locked_in)
		if(limb.brute_dam + limb.burn_dam >= MECH_TOW_LIMB_TEAR)
			limb.droplimb()
		if(limb.limb_status & LIMB_DESTROYED)
			release("The towing hook tears [victim]'s [limb.display_name] clean off!")
		return
	loosen_hook(victim, damage)

/// Loosens the hook by `amount`. It's more likely to slip off each time.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/loosen_hook(mob/living/victim, amount)
	attachment_health -= amount
	if(prob(100 * (1 - attachment_health / MECH_TOW_ATTACH_HEALTH)))
		release("[get_mech()]'s towing hook slips off [victim]!")

/**
 * Winches the exosuit a step towards the anchor it's hooked to. Works while toppled. Returns TRUE if it moved.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/self_winch()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	var/turf/straight = get_step_towards(mech, hooked)
	var/pull_dir = get_dir(mech, straight)
	var/list/steps = list(straight)
	if(ISDIAGONALDIR(pull_dir)) // To get round corners.
		steps += get_step(mech, pull_dir & (NORTH|SOUTH))
		steps += get_step(mech, pull_dir & (EAST|WEST))
	var/strain = min(mech.get_tow_footing(), MECH_TOW_LINE_STRENGTH * 0.8)
	for(var/turf/destination as anything in steps)
		if(drag_mech(destination, TRUE))
			last_tension = strain
			update_line_look()
			return TRUE
	return FALSE

/// TRUE if the toppled exosuit is adjacent to its anchor and can winch itself upright.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/can_winch_upright()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return mech?.flipped && hooked && is_tow_anchor(hooked) && get_dist(mech, hooked) <= 1 && mode == MECH_TOW_MODE_WINCH && is_motor_running() && !mech.is_currently_ejecting

/**
 * Repeatedly tries to winch the toppled exosuit upright until it works or is interrupted. Doesn't need a
 * pilot if the winch was started from outside.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/winch_upright()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	var/mob/living/pilot
	for(var/mob/living/driver in mech.return_drivers())
		if(!driver.incapacitated(TRUE))
			pilot = driver
			break
	if(righting || (!pilot && !hand_started))
		return
	righting = TRUE
	to_chat(mech.occupants, "[icon2html(mech, mech.occupants)][span_notice("The winch starts hauling the exosuit upright...")]")
	while(wait_righting_try(pilot))
		if(prob(mech.get_winch_right_chance()))
			mech.visible_message(span_warning("[mech] hauls itself upright by its towline!"))
			mech.set_upright(pilot)
			// So it isn't pulled straight back over.
			set_mode(MECH_TOW_MODE_TOW, pilot)
			break
		to_chat(mech.occupants, "[icon2html(mech, mech.occupants)][span_warning("The exosuit lifts, then drops back down. The winch keeps pulling...")]")
		playsound(mech, 'sound/effects/metal_creaking.ogg', 40, TRUE)
	righting = FALSE

/// One attempt at winching upright. Returns FALSE if it was interrupted.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/wait_righting_try(mob/living/pilot)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(pilot)
		return do_after(pilot, MECH_WINCH_RIGHT_TIME, NONE, mech, BUSY_ICON_GENERIC, extra_checks = CALLBACK(src, PROC_REF(can_winch_upright)))
	var/turf/started_at = mech.loc
	var/done_at = world.time + MECH_WINCH_RIGHT_TIME
	while(world.time < done_at)
		sleep(0.2 SECONDS)
		if(QDELETED(src) || !can_winch_upright() || mech.loc != started_at)
			return FALSE
	return TRUE

/// Percent chance for each attempt to winch upright. Lower for heavier exosuits.
/obj/vehicle/sealed/mecha/modular/proc/get_winch_right_chance()
	return clamp(MECH_WINCH_RIGHT_CHANCE * MECH_WINCH_RIGHT_MASS / max(get_tow_mass(), 1), MECH_WINCH_RIGHT_CHANCE_MIN, MECH_WINCH_RIGHT_CHANCE_MAX)

/// In slack mode, lets out line up to `wanted` tiles. Returns TRUE if it did.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/pay_out(wanted)
	if(mode != MECH_TOW_MODE_SLACK || wanted > MECH_TOW_HOOK_RANGE)
		return FALSE
	line_length = max(line_length, wanted)
	last_tension = 0
	update_line_look()
	return TRUE

/// Colours the line from grey to red by its tension.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/update_line_look()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!towline?.visuals || !mech || !hooked)
		return
	var/slack = line_length - get_dist(mech, hooked)
	if(slack > 0)
		last_tension = 0
	lay_line(slack > 0)
	var/strain = clamp(last_tension / MECH_TOW_LINE_STRENGTH, 0, 1)
	towline.visuals.color = strain ? rgb(170 + 85 * strain, 170 - 120 * strain, 170 - 140 * strain) : "#9a9a9a"

/// Pulls `end` to `destination`. Returns TRUE if it moved at all, as diagonal steps may only get halfway.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/move_end(atom/movable/end, turf/destination)
	if(!end || !destination || end.anchored)
		return FALSE
	var/pull_dir = get_dir(end, destination)
	hauling = TRUE
	if(end == hooked)
		clear_the_way(end, pull_dir)
	if(QDELETED(end))
		hauling = FALSE
		return FALSE
	var/moved
	if(isarmoredvehicle(end))
		var/obj/vehicle/sealed/armored/vehicle = end
		moved = vehicle.tow_to(destination)
	else
		if(isvehicle(end))
			end.setDir(pull_dir) // Some use up a step to turn.
		var/turf/start = end.loc
		end.Move(destination, pull_dir)
		moved = end.loc != start
	hauling = FALSE
	if(!moved)
		strain_attachment(end, pull_dir)
	if(moved && istype(end, /obj/vehicle/sealed/mecha/modular))
		var/obj/vehicle/sealed/mecha/modular/towed = end
		towed.walk_on_towline()
		if(!towed.flipped && !is_holding_up(towed) && prob(towed.get_towed_topple_chance()))
			towed.fall_over(towed.pick_fall_side(towed.get_side_facing(pull_dir)), "is pulled off its [towed.has_stiff_legs() ? "stiff legs" : "feet"] by a towline")
	if(moved && isliving(end))
		var/mob/living/dragged = end
		to_chat(dragged, span_warning("You're dragged along by the towline!"))
		if(dragged.mob_size < MOB_SIZE_BIG)
			dragged.Knockdown(1 SECONDS)
		if(dragged == hooked && COOLDOWN_FINISHED(src, jam_cooldown))
			COOLDOWN_START(src, jam_cooldown, 1 SECONDS)
			wrench_mob(dragged, MECH_TOW_DRAG_DAMAGE, FALSE)
	return moved

/// Drags the exosuit a step to `destination`. May topple it if it's `self_winched`. Returns TRUE if it moved.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/drag_mech(turf/destination, self_winched = FALSE)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech || !destination || mech.anchored)
		return FALSE
	var/facing = mech.dir
	var/pull_dir = get_dir(mech, destination)
	hauling = TRUE
	var/moved = mech.Move(destination, get_dir(mech, destination)) && mech.loc == destination
	hauling = FALSE
	if(!moved)
		return FALSE
	mech.setDir(facing)
	if(self_winched)
		if(COOLDOWN_FINISHED(src, strain_message_cooldown))
			COOLDOWN_START(src, strain_message_cooldown, 5 SECONDS)
			mech.visible_message(span_warning("[mech] [mech.flipped ? "drags itself along the ground" : "hauls itself along"] by its towline!"))
		mech.try_topple(mech.get_self_winch_topple_chance(pull_dir), "is pulled off balance by its own winch", mech.get_side_facing(pull_dir))
		return TRUE
	mech.visible_message(span_danger("[mech] is dragged along by its towline!"))
	return TRUE

/// Tells the pilots about the strain, on a cooldown.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/strain_message(text)
	if(!COOLDOWN_FINISHED(src, strain_message_cooldown))
		return
	COOLDOWN_START(src, strain_message_cooldown, 2 SECONDS)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(mech)
		to_chat(mech.occupants, "[icon2html(mech, mech.occupants)][span_warning(text)]")
		playsound(mech, 'sound/effects/metal_creaking.ogg', 30, TRUE)

/// Snaps the line, hurting anyone along it and throwing fragments from both ends.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/snap()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!hooked || !mech)
		return
	var/turf/mech_end = get_turf(mech)
	var/turf/hook_end = get_turf(hooked)
	mech.visible_message(span_userdanger("[mech]'s towline snaps!"), blind_message = span_hear("You hear a loud snap!"))
	mech.log_message("Towline snapped at [last_tension] tension.", LOG_MECHA)
	var/list/line_turfs = get_line(mech_end, hook_end)
	lose_line()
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
 * Controls, on the hardpoint button.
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
	hand_started = FALSE
	winch_tension = 0
	COOLDOWN_RESET(src, reel_cooldown)
	if(user)
		chassis?.balloon_alert(user, "[mode] mode")
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(mech)
		mech.update_hud()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/towing_winch/get_hud_state_text()
	if(!lines)
		return "NO LINE"
	return hooked ? "[uppertext(mode)] [line_length]" : uppertext(mode)

/// Strength left in the line at its current tension.
/obj/item/mecha_parts/mecha_equipment/towing_winch/get_hud_status_value()
	if(!hooked)
		return null
	return 1 - clamp(last_tension / MECH_TOW_LINE_STRENGTH, 0, 1)

/*
 * Using the winch from outside, by alt-clicking the exosuit. The hook can be taken off and carried to a target.
 */

/obj/vehicle/sealed/mecha/modular/proc/get_winch()
	return locate(/obj/item/mecha_parts/mecha_equipment/towing_winch) in flat_equipment

/obj/vehicle/sealed/mecha/modular/AltClick(mob/living/user)
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_winch()
	if(!winch?.can_work_by_hand(user))
		return ..()
	INVOKE_ASYNC(winch, TYPE_PROC_REF(/obj/item/mecha_parts/mecha_equipment/towing_winch, work_by_hand), user)

/// TRUE if `user` can use the winch from outside.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/can_work_by_hand(mob/living/user)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return mech && ishuman(user) && !(user in mech.occupants) && !user.restrained() && user.modular_mech_can_reach(mech)

/// Winch menu for someone outside.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/work_by_hand(mob/living/user)
	var/list/choices = list()
	if(hooked)
		choices["let go"] = "release"
	else if(!carrier)
		choices["take hook"] = "take"
	else if(carrier == user)
		choices["put hook back"] = "stow"
	choices[mode == MECH_TOW_MODE_TOW ? "tow (set)" : "tow"] = MECH_TOW_MODE_TOW
	choices[mode == MECH_TOW_MODE_WINCH ? "winch (set)" : "winch"] = MECH_TOW_MODE_WINCH
	choices[mode == MECH_TOW_MODE_SLACK ? "slack (set)" : "slack"] = MECH_TOW_MODE_SLACK
	var/picked = modular_mech_pick(user, chassis, choices)
	if(picked && can_work_by_hand(user))
		do_by_hand(picked, user)

/// Does what someone outside picked: "take", "stow", "release" or a MECH_TOW_MODE_*.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/do_by_hand(picked, mob/living/user)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	switch(picked)
		if("take")
			take_hook(user)
			return
		if("stow")
			stow_hook()
			return
		if("release")
			release("[user] releases [mech]'s towing hook.")
			return
	set_mode(picked, user)
	if(picked != MECH_TOW_MODE_WINCH)
		return
	hand_started = TRUE
	if(!is_motor_running())
		mech.balloon_alert(user, "no power!")
		return
	user.visible_message(span_notice("[user] starts [mech]'s winch."), span_notice("You start the winch."))
	mech.log_message("Winch started from outside by [key_name(user)].", LOG_MECHA)

/// Puts the hook in `user`'s hands.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/take_hook(mob/living/user)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(hooked || carrier || !mech)
		return FALSE
	if(!lines)
		mech.balloon_alert(user, "out of line!")
		return FALSE
	var/obj/item/mech_towing_hook/hook_item = new(user.loc)
	if(!user.put_in_active_hand(hook_item) && !user.put_in_inactive_hand(hook_item))
		qdel(hook_item)
		mech.balloon_alert(user, "hands full!")
		return FALSE
	hook_item.winch = src
	carried_hook = hook_item
	carrier = user
	draw_line(user, LOW_ITEM_LAYER)
	RegisterSignal(user, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_carrier_pre_move))
	RegisterSignals(user, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), PROC_REF(check_carrier))
	RegisterSignal(mech, COMSIG_MOVABLE_MOVED, PROC_REF(check_carrier))
	playsound(mech, 'sound/weapons/cablecuff.ogg', 40, TRUE)
	user.visible_message(span_notice("[user] unhooks the towing cable from [mech]."), span_notice("You take the towing hook. Click something adjacent to attach it, or [mech] to put it back."))
	return TRUE

/// Takes the hook back from its carrier.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/stow_hook()
	if(!carrier)
		return
	UnregisterSignal(carrier, list(COMSIG_MOVABLE_PRE_MOVE, COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(mech)
		UnregisterSignal(mech, COMSIG_MOVABLE_MOVED)
	carrier = null
	QDEL_NULL(towline)
	var/obj/item/mech_towing_hook/hook_item = carried_hook
	carried_hook = null
	if(!hook_item)
		return
	hook_item.winch = null
	if(!QDELETED(hook_item))
		qdel(hook_item)

/// Stops the carrier walking past the end of the cable.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/on_carrier_pre_move(mob/living/source, atom/new_loc, direction)
	SIGNAL_HANDLER
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!isturf(new_loc) || get_dist(new_loc, mech) <= MECH_TOW_HOOK_RANGE || get_dist(new_loc, mech) < get_dist(source, mech))
		return
	if(COOLDOWN_FINISHED(src, strain_message_cooldown))
		COOLDOWN_START(src, strain_message_cooldown, 2 SECONDS)
		source.balloon_alert(source, "end of the cable!")
	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/// Takes the hook back if the carrier ended up too far away.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/check_carrier(datum/source)
	SIGNAL_HANDLER
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(carrier && !QDELETED(carrier) && isturf(carrier.loc) && isturf(mech?.loc) && carrier.z == mech.z && get_dist(carrier, mech) <= MECH_TOW_HOOK_RANGE)
		return
	var/mob/living/was_carrying = carrier
	stow_hook()
	if(was_carrying)
		to_chat(was_carrying, span_warning("The towing cable pulls the hook out of your hands!"))

/// The hook while carried. Goes back to the winch when dropped.
/obj/item/mech_towing_hook
	name = "towing hook"
	desc = "The hook of an exosuit's towing cable. Click something adjacent to attach it, or the exosuit to put it back."
	icon = 'icons/obj/items/fishing.dmi'
	icon_state = "rescue_hook"
	w_class = WEIGHT_CLASS_GIGANTIC
	item_flags = DELONDROP|NOBLUDGEON
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch
	var/attaching = FALSE

/obj/item/mech_towing_hook/Destroy()
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/old_winch = winch
	winch = null
	old_winch?.stow_hook()
	return ..()

/obj/item/mech_towing_hook/preattack(atom/target, mob/user, params)
	INVOKE_ASYNC(src, PROC_REF(attach_to), target, user)
	return TRUE

/obj/item/mech_towing_hook/attack_self(mob/user)
	. = ..()
	qdel(src)

/// Attaches the hook to `target`, or puts it back if that's its own exosuit.
/obj/item/mech_towing_hook/proc/attach_to(atom/target, mob/living/user)
	var/obj/vehicle/sealed/mecha/modular/mech = winch?.get_mech()
	if(attaching || !mech)
		return FALSE
	if(target == mech)
		qdel(src)
		return TRUE
	var/atom/thing = winch.get_hook_target(target)
	if(!thing || thing == user)
		user.balloon_alert(user, "can't hook that!")
		return FALSE
	if(get_dist(mech, thing) > MECH_TOW_HOOK_RANGE)
		user.balloon_alert(user, "cable won't reach!")
		return FALSE
	attaching = TRUE
	var/fixed_on = do_after(user, MECH_TOW_ATTACH_TIME, NONE, thing, BUSY_ICON_GENERIC)
	attaching = FALSE
	if(!fixed_on || QDELETED(src) || !winch || QDELETED(thing) || get_dist(winch.get_mech(), thing) > MECH_TOW_HOOK_RANGE)
		return FALSE
	winch.hook(thing, user)
	return TRUE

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
