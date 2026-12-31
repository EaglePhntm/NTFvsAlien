/*
 * What the towline's force does to other things (see towing.dm for the winch itself).
 *
 * A load pulled into something loose, or into people, pushes them along ahead of it. What's bolted down may be
 * knocked off its bolts. Being dragged into does no damage, except to people caught between the load and
 * something that stops them getting clear. Otherwise only what's thrown hurts.
 *
 * Hooked onto something that's bolted down, each pull may tear it loose: barricades and gun emplacements off
 * the ground, doors out of their frames, and the plating off ordinary walls if they're damaged or the exosuit
 * pulls hard enough. Locked legs pull hardest. Anything light enough that lets go under tension, or what's left
 * of something that breaks, flies straight at the exosuit.
 */

/// What's stopping `load` from moving `pull_dir`: a wall or a movable, or null.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/get_ram_obstacle(atom/movable/load, pull_dir)
	if(!pull_dir || !isturf(load.loc))
		return null
	var/obj/vehicle/vehicle = load
	var/atom/movable/hull = istype(vehicle) && istype(vehicle.hitbox) ? vehicle.hitbox : load
	// A diagonal step is made of two straight ones.
	var/list/directions = list(pull_dir)
	if(ISDIAGONALDIR(pull_dir))
		directions = list(pull_dir & (NORTH|SOUTH), pull_dir & (EAST|WEST), pull_dir)
	for(var/direction in directions)
		for(var/turf/under as anything in hull.locs)
			for(var/atom/movable/edge as anything in under)
				if(edge != load && edge != hull && edge.density && (edge.atom_flags & ON_BORDER) && (edge.dir & direction))
					return edge
			var/turf/next = get_step(under, direction)
			if(!next || (next in hull.locs))
				continue
			if(next.density)
				return next
			for(var/atom/movable/thing as anything in next)
				if(thing != load && thing != chassis && thing.density && !thing.CanPass(load, under))
					return thing
	return null

/// Pushes loose things ahead of `load` out of its way. What this can't shift stops it.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/clear_the_way(atom/movable/load, pull_dir)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	var/pull = min(mode == MECH_TOW_MODE_WINCH ? mech.get_tow_footing() : mech.get_tow_pull(), MECH_TOW_LINE_STRENGTH)
	var/load_weight = get_tow_load(load)
	var/spare = max(pull - load_weight, load_weight * TOW_PUSH_SHARE)
	if(isliving(load)) // A body gives before it moves anything much heavier.
		spare = min(spare, load.get_physical_weight())
	for(var/i in 1 to 4) // There can be a few things in the way.
		var/atom/movable/obstacle = get_ram_obstacle(load, pull_dir)
		if(!obstacle || !push_along(obstacle, pull_dir, spare))
			return

/// Pushes `thing`, and anything loose behind it, with `force`. Slides it to one side if it can't go straight on.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/push_along(atom/movable/thing, push_dir, force, depth = 1)
	if(!ismovable(thing) || istype(thing, /obj/hitbox) || thing.anchored || !isturf(thing.loc))
		return FALSE
	var/mob/living/victim = thing
	if(istype(victim) && victim.buckled)
		return FALSE
	var/obj/vehicle/sealed/mecha/modular/other_mech = thing
	if(istype(other_mech) && other_mech.legs_locked)
		return FALSE
	var/weight = thing.get_physical_weight()
	if(weight > force)
		return FALSE
	if(step(thing, push_dir))
		return TRUE
	if(depth < 3)
		var/atom/movable/next = get_ram_obstacle(thing, push_dir)
		if(next && push_along(next, push_dir, force - weight, depth + 1) && step(thing, push_dir))
			return TRUE
	return step(thing, turn(push_dir, 45)) || step(thing, turn(push_dir, -45))

/// TRUE if something is keeping `victim` from being pushed `push_dir`: a wall, an object, the exosuit, or
/// whatever they're strapped to.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/is_pinned(mob/living/victim, push_dir)
	if(victim.buckled || get_ram_obstacle(victim, push_dir))
		return TRUE
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return get_step(victim, push_dir) == mech.loc

/// `load` is stuck against `obstacle`. Squeezes people who are pinned, and may knock things off their bolts.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/hit_obstacle(atom/movable/load, atom/movable/obstacle, pull_dir)
	load.visible_message(span_warning("[load] is dragged into [obstacle]!"), visible_message_flags = COMBAT_MESSAGE)
	if(isliving(obstacle))
		var/mob/living/victim = obstacle
		// Just too heavy to push: it stops against them.
		if(!is_pinned(victim, pull_dir) || (victim.status_flags & (INCORPOREAL|GODMODE)))
			return
		var/damage = clamp(load.get_physical_weight() / TOW_SQUEEZE_WEIGHT_PER_DAMAGE, TOW_SQUEEZE_DAMAGE_MIN, TOW_SQUEEZE_DAMAGE_MAX)
		to_chat(victim, span_userdanger("You're crushed by [load] with nowhere to go!"))
		playsound(victim, 'sound/effects/bone_break1.ogg', 40, TRUE)
		victim.take_overall_damage(damage, BRUTE, MELEE, updating_health = TRUE)
		return
	var/obj/struck = obstacle
	if(!istype(struck) || !struck.anchored || !struck.can_tear_loose())
		return
	var/weight_ratio = load.get_physical_weight() / max(struck.get_physical_weight(), 1)
	if(prob(min(TOW_WRENCH_CHANCE * weight_ratio, TOW_WRENCH_CHANCE_MAX)))
		struck.tear_loose()

/// How hard an anchored thing holds on, in tension units. INFINITY if it can't be pulled loose.
/proc/get_tow_hold(atom/thing)
	if(istype(thing, /turf/closed/wall))
		var/turf/closed/wall/wall = thing
		if(isrwallturf(wall) || (wall.resistance_flags & INDESTRUCTIBLE) || !wall.max_integrity)
			return INFINITY
		return TOW_HOLD_WALL * max(wall.wall_integrity / wall.max_integrity, 0.2)
	var/obj/bolted = thing
	if(!istype(bolted) || !bolted.can_tear_loose())
		return INFINITY
	var/condition = bolted.max_integrity ? max(bolted.obj_integrity / bolted.max_integrity, 0.2) : 1
	if(istype(bolted, /obj/machinery/door))
		return TOW_HOLD_DOOR * condition
	if(istype(bolted, /obj/structure/window))
		return TOW_HOLD_WINDOW * condition
	return TOW_HOLD_BOLTED * condition + bolted.get_physical_weight()

/// Percent chance that one pull of `force` tears loose something that holds with `hold`.
/proc/get_wrench_chance(force, hold)
	if(hold >= INFINITY || force <= 0)
		return 0
	var/ratio = force / hold
	if(ratio < 0.6)
		return 0
	return min(TOW_WRENCH_CHANCE * ratio ** 2, TOW_WRENCH_CHANCE_MAX)

/**
 * One pull of `force` on the wall or bolted-down thing on the hook. Doors and windows are damaged by each
 * pull. Returns TRUE if it came loose, or broke.
 */
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/wrench_anchor(force)
	var/atom/anchor = hooked
	var/hold = get_tow_hold(anchor)
	if(hold >= INFINITY)
		return FALSE
	if(istype(anchor, /obj/machinery/door) || istype(anchor, /obj/structure/window))
		var/obj/panel = anchor
		panel.Shake(duration = 0.3 SECONDS)
		playsound(panel, 'sound/effects/metal_creaking.ogg', 40, TRUE)
		panel.take_damage(force * TOW_WRENCH_DAMAGE_MULT, BRUTE)
		if(QDELETED(panel)) // See on_load_deleted().
			return TRUE
	if(!prob(get_wrench_chance(force, hold)))
		return FALSE
	last_tension = force
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	mech.visible_message(span_danger("[mech] tears [isturf(anchor) ? "the plating off [anchor]" : "[anchor] loose"]!"), blind_message = span_hear("You hear metal tearing!"))
	mech.log_message("Tore loose [anchor] with its towline.", LOG_MECHA)
	var/atom/movable/loose
	if(istype(anchor, /turf/closed/wall))
		var/turf/closed/wall/wall = anchor
		release(silent = TRUE)
		loose = wall.tear_off_plating()
	else
		var/obj/bolted = anchor
		loose = bolted.tear_loose()
		if(loose != anchor) // The hook was on what's now gone.
			release(silent = TRUE)
	if(!loose || QDELETED(loose))
		return TRUE
	if(force >= TOW_FLING_TENSION && loose.get_physical_weight() <= TOW_FLING_WEIGHT)
		fling(loose, force)
	return TRUE

/// All that tension goes into `loose`, straight at the exosuit.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/fling(atom/movable/loose, force)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech)
		return
	if(loose == hooked)
		release(silent = TRUE)
	loose.visible_message(span_danger("[loose] flies at [mech]!"))
	playsound(loose, 'sound/effects/snap.ogg', 60, TRUE)
	hurl(loose, mech, get_dist(loose, mech) + 2, clamp(force / 1200, 4, 12), 25)

/// Bits left where something was pulled apart come along too.
/obj/item/mecha_parts/mecha_equipment/towing_winch/proc/fling_debris(turf/where, force)
	var/thrown = 0
	for(var/obj/item/bit in where)
		if(bit.anchored || !(istype(bit, /obj/item/shard) || istype(bit, /obj/item/stack)))
			continue
		fling(bit, force)
		if(++thrown >= 3)
			return

/// TRUE if this is bolted down in a way that brute force can undo.
/obj/proc/can_tear_loose()
	return FALSE

/obj/structure/can_tear_loose()
	return anchored && density && !(resistance_flags & INDESTRUCTIBLE) && bound_width <= ICON_SIZE_X && bound_height <= ICON_SIZE_Y

// Hive buildings grow into the ground.
/obj/structure/xeno/can_tear_loose()
	return FALSE

/obj/machinery/can_tear_loose()
	return anchored && density && !(resistance_flags & INDESTRUCTIBLE) && bound_width <= ICON_SIZE_X && bound_height <= ICON_SIZE_Y

// Blast doors and shutters run in rails.
/obj/machinery/door/poddoor/can_tear_loose()
	return FALSE

/// Comes off its bolts, a bit the worse for it. Returns the loose thing, or null if nothing's left.
/obj/proc/tear_loose()
	anchored = FALSE
	take_damage(max_integrity * TOW_UNANCHOR_DAMAGE, BRUTE)
	if(QDELETED(src))
		return null
	playsound(src, 'sound/effects/metal_crash.ogg', 50, TRUE)
	update_appearance()
	return src

/obj/structure/barricade/tear_loose()
	if(barricade_flags & BARRICADE_CAN_MOVE)
		build_state = BARRICADE_LOOSE
	return ..()

// Out of its frame altogether.
/obj/structure/window/tear_loose()
	if(static_frame)
		var/turf/where = get_turf(src)
		deconstruct(FALSE)
		return locate(/obj/item/shard) in where
	return ..()

/obj/machinery/power/tear_loose()
	disconnect_from_network()
	return ..()

/obj/machinery/deployable/mounted/tear_loose()
	operator?.unset_interaction()
	return ..()

/obj/machinery/door/tear_loose()
	var/obj/structure/torn_door/panel = new(get_turf(src))
	panel.take_look_of(src)
	playsound(src, 'sound/effects/metal_crash.ogg', 70, TRUE)
	qdel(src)
	return panel

/// The plating comes off in one piece, leaving the girder. Returns the plating.
/turf/closed/wall/proc/tear_off_plating()
	playsound(src, 'sound/effects/metal_crash.ogg', 70, TRUE)
	var/turf/here = src
	dismantle_wall()
	return new /obj/item/torn_plating(here)

/// A sheet of wall plating, pulled off in one piece.
/obj/item/torn_plating
	name = "torn wall plating"
	desc = "A heavy, buckled slab of plating, torn from a wall. It could be cut into usable sheets with a blowtorch."
	icon = 'ntf_modular/icons/obj/structures/crate_rack.dmi'
	icon_state = "torn_plating"
	w_class = WEIGHT_CLASS_GIGANTIC
	force = 15
	throwforce = 40
	throw_range = 1
	throw_speed = 1

/obj/item/torn_plating/welder_act(mob/living/user, obj/item/tool)
	. = TRUE
	user.visible_message(span_notice("[user] starts cutting up [src]."), span_notice("You start cutting [src] into sheets."))
	if(!tool.use_tool(src, user, 4 SECONDS, 2, 50) || QDELETED(src))
		return
	new /obj/item/stack/sheet/metal(drop_location(), 2)
	qdel(src)

/// A door, pulled out of its frame in one piece. It's in the way, but it can be dragged off or climbed over.
/obj/structure/torn_door
	name = "torn-off door"
	desc = "A door, ripped bodily out of its frame. It could be cut into usable sheets with a blowtorch."
	icon = 'icons/obj/doors/Doorint.dmi'
	icon_state = "door_closed"
	density = TRUE
	anchored = FALSE
	max_integrity = 150
	resistance_flags = XENO_DAMAGEABLE
	move_resist = MOVE_FORCE_DEFAULT * 1.5 // People can't shove it by walking into it.
	allow_pass_flags = PASS_LOW_STRUCTURE|PASSABLE|PASS_WALKOVER
	hit_sound = 'sound/effects/metalhit.ogg'

/obj/structure/torn_door/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(
		COMSIG_OBJ_TRY_ALLOW_THROUGH = PROC_REF(can_climb_over),
		COMSIG_FIND_FOOTSTEP_SOUND = TYPE_PROC_REF(/atom/movable, footstep_override),
		COMSIG_TURF_CHECK_COVERED = TYPE_PROC_REF(/atom/movable, turf_cover_check),
	)
	AddElement(/datum/element/connect_loc, connections)
	AddComponent(/datum/component/climbable, 1.5 SECONDS)

// They can get a grip on it, though.
/obj/structure/torn_door/can_be_pulled(user, force)
	return ..(user, max(force, move_resist))

/// Looks like `door` did, bent out of shape.
/obj/structure/torn_door/proc/take_look_of(obj/machinery/door/door)
	name = "torn-off [door.name]"
	icon = door.icon
	icon_state = door.icon_state
	setDir(door.dir)
	transform = matrix().Turn(rand(-35, 35))

/obj/structure/torn_door/welder_act(mob/living/user, obj/item/tool)
	. = TRUE
	user.visible_message(span_notice("[user] starts cutting up [src]."), span_notice("You start cutting [src] into sheets."))
	if(!tool.use_tool(src, user, 4 SECONDS, 2, 50) || QDELETED(src))
		return
	deconstruct(TRUE)

/obj/structure/torn_door/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	new /obj/item/stack/sheet/metal(drop_location(), disassembled ? 4 : 1)
	return ..()
