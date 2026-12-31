/// How long a builder waits before checking their plasma again
#define MARK_PLASMA_WAIT (1 SECONDS)
/// How many steps in a row can fail before a mark is skipped
#define MARK_MAX_STUCK_STEPS 6
/// How far away a builder looks for marks
#define MARK_SEARCH_RANGE 30

/**
 * Walks from one building mark to the next and builds what each of them shows. Not in CM-SS13, where nodes are fed by hand.
 */
/datum/action/ability/xeno_action/follow_marks
	name = "Follow Marks"
	action_icon = 'ntf_modular/icons/cmss13/effects.dmi'
	action_icon_state = "mark_wall"
	desc = "Go to the hive's building marks and build them one after another. Moving yourself or using this again stops it."
	action_type = ACTION_TOGGLE
	use_state_flags = ABILITY_USE_BUSY
	/// Whether we are going through the marks
	var/working = FALSE
	/// True while we move the owner ourselves, to tell it apart from them moving
	var/auto_stepping = FALSE
	/// Nodes we couldn't reach or build this time
	var/list/obj/alien/resin/design/construct_node/skipped_nodes

/datum/action/ability/xeno_action/follow_marks/action_activate()
	if(working)
		stop_working("stopped building")
		return
	if(!find_next_node())
		xeno_owner.balloon_alert(xeno_owner, "no marks nearby")
		return fail_activate()
	working = TRUE
	set_toggle(TRUE)
	skipped_nodes = list()
	RegisterSignal(xeno_owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_owner_moved))
	xeno_owner.balloon_alert(xeno_owner, "following marks")
	INVOKE_ASYNC(src, PROC_REF(work_loop))
	return succeed_activate()

/datum/action/ability/xeno_action/follow_marks/remove_action(mob/living/L)
	stop_working()
	return ..()

/datum/action/ability/xeno_action/follow_marks/proc/on_owner_moved(datum/source)
	SIGNAL_HANDLER
	if(!auto_stepping)
		stop_working("stopped building")

/datum/action/ability/xeno_action/follow_marks/proc/stop_working(message)
	if(!working)
		return
	working = FALSE
	set_toggle(FALSE)
	skipped_nodes = null
	if(!xeno_owner)
		return
	UnregisterSignal(xeno_owner, COMSIG_MOVABLE_MOVED)
	for(var/obj/alien/resin/design/construct_node/node AS in GLOB.construct_nodes_by_hive["[xeno_owner.get_xeno_hivenumber()]"])
		if(node.claimed_by == xeno_owner)
			node.claimed_by = null
	if(message)
		xeno_owner.balloon_alert(xeno_owner, message)

/datum/action/ability/xeno_action/follow_marks/proc/can_continue()
	return working && !QDELETED(src) && !QDELETED(xeno_owner) && !xeno_owner.incapacitated() && isturf(xeno_owner.loc)

/// Returns the closest node that isn't being built and that no other living sister is on her way to
/datum/action/ability/xeno_action/follow_marks/proc/find_next_node()
	var/closest_distance = MARK_SEARCH_RANGE + 1
	for(var/obj/alien/resin/design/construct_node/node AS in GLOB.construct_nodes_by_hive["[xeno_owner.get_xeno_hivenumber()]"])
		if(node.building || node.z != xeno_owner.z || (node in skipped_nodes))
			continue
		if(node.claimed_by && node.claimed_by != xeno_owner && !QDELETED(node.claimed_by) && node.claimed_by.stat != DEAD)
			continue
		var/distance = get_dist(xeno_owner, node)
		if(distance >= closest_distance)
			continue
		closest_distance = distance
		. = node

/datum/action/ability/xeno_action/follow_marks/proc/work_loop()
	var/built = 0
	while(can_continue())
		var/obj/alien/resin/design/construct_node/node = find_next_node()
		if(!node)
			break
		node.claimed_by = xeno_owner
		if(walk_to_node(node) && build_node(node))
			built++
			continue
		if(!can_continue())
			break
		if(!QDELETED(node))
			node.claimed_by = null
			skipped_nodes += node
		stoplag(1)
	if(!working || QDELETED(src))
		return
	var/skipped_amount = length(skipped_nodes)
	stop_working(skipped_amount ? "[built] built, [skipped_amount] skipped" : "[built] built")

/// Moves the owner next to the node. Returns TRUE once there.
/datum/action/ability/xeno_action/follow_marks/proc/walk_to_node(obj/alien/resin/design/construct_node/node)
	var/stuck_steps = 0
	while(can_continue() && !QDELETED(node))
		if(get_dist(xeno_owner, node) == 1 && xeno_owner.Adjacent(node))
			return TRUE
		var/turf/old_turf = xeno_owner.loc
		// Standing on it would leave us inside the new wall, so step off first.
		var/turf/next_turf = old_turf == node.loc ? get_step_away(xeno_owner, node) || get_step_rand(xeno_owner) : get_step_to(xeno_owner, node, 1)
		if(next_turf && xeno_owner.canmove && !xeno_owner.pulledby && !xeno_owner.buckled)
			var/step_dir = get_dir(xeno_owner, next_turf)
			var/step_delay = max(xeno_owner.cached_multiplicative_slowdown + xeno_owner.next_move_slowdown, world.tick_lag)
			xeno_owner.next_move_slowdown = 0
			if(ISDIAGONALDIR(step_dir))
				step_delay *= DIAG_MOVEMENT_ADDED_DELAY_MULTIPLIER
			xeno_owner.set_glide_size(DELAY_TO_GLIDE_SIZE(step_delay))
			auto_stepping = TRUE
			xeno_owner.Move(next_turf, step_dir)
			auto_stepping = FALSE
			stoplag(step_delay)
		else
			stoplag(2)
		if(QDELETED(xeno_owner))
			return FALSE
		stuck_steps = xeno_owner.loc == old_turf ? stuck_steps + 1 : 0
		if(stuck_steps >= MARK_MAX_STUCK_STEPS)
			return FALSE
	return FALSE

/// Waits for enough plasma, then builds on the mark. Returns TRUE if it did.
/datum/action/ability/xeno_action/follow_marks/proc/build_node(obj/alien/resin/design/construct_node/node)
	if(node.get_plasma_needed(xeno_owner) > xeno_owner.xeno_caste.plasma_max)
		return FALSE
	while(can_continue() && !QDELETED(node) && !node.building)
		if(xeno_owner.plasma_stored >= node.get_plasma_needed(xeno_owner))
			xeno_owner.face_atom(node)
			return node.build_by(xeno_owner)
		stoplag(MARK_PLASMA_WAIT)
	return FALSE

#undef MARK_PLASMA_WAIT
#undef MARK_MAX_STUCK_STEPS
#undef MARK_SEARCH_RANGE
