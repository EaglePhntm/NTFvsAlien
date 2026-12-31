/**
 * Building with Secrete Resin puts down a mark of what is to be built, and marks are what gets built:
 * - A builder who stands next to a mark of their own builds it by themself, unless they turned that off.
 * - Any xeno of the hive can click a mark to put in the plasma and build it.
 * - Follow Marks (follow_marks.dm) goes from one mark to the next.
 * Marks are free. Whoever builds pays, and a xeno without enough plasma puts in what they have.
 * They grew out of CM-SS13's construct nodes, see design_nodes.dm.
 */

/// How solid the hive sees what will be built
#define MARK_ALPHA 190
/// How far away marks can be placed
#define MARK_REACH 10
/// How long it takes a xeno who can't secrete resin to build on a mark
#define UNSKILLED_BUILD_TIME (4 SECONDS)
/// How long a builder has to stand still before they start on their marks
#define AUTO_BUILD_DELAY (0.3 SECONDS)
/// How often a builder who stands next to a mark they can't build yet tries again
#define AUTO_BUILD_RETRY (2 SECONDS)

/// All marks, as "hivenumber" = list(marks)
GLOBAL_LIST_EMPTY(construct_nodes_by_hive)

// ***************************************
// *********** The mark
// ***************************************
/obj/alien/resin/design/construct_node
	name = "building mark"
	desc = "A knot of resin that is waiting to grow into something."
	icon_state = "static_constructnode"
	/// What gets built here
	var/build_type = /turf/closed/wall/resin/regenerating
	/// Plasma that was already put in
	var/plasma_fed = 0
	/// Whether somebody is building or feeding it right now
	var/building = FALSE
	/// The sister on her way here with Follow Marks
	var/mob/living/carbon/xenomorph/claimed_by

/obj/alien/resin/design/construct_node/Initialize(mapload, _hivenumber, mob/living/carbon/xenomorph/_designer, _build_type)
	if(_build_type)
		build_type = _build_type
	. = ..()
	LAZYADD(GLOB.construct_nodes_by_hive["[hivenumber]"], src)

/obj/alien/resin/design/construct_node/Destroy()
	LAZYREMOVE(GLOB.construct_nodes_by_hive["[hivenumber]"], src)
	claimed_by = null
	return ..()

/// Sisters see what it will be
/obj/alien/resin/design/construct_node/set_hud_mark(image/holder)
	var/list/look = get_resin_look(build_type)
	holder.icon = look[1]
	holder.icon_state = look[2]
	holder.color = look[3]
	holder.filters = filter(type = "outline", size = 1, color = "#b069e0")
	holder.alpha = MARK_ALPHA
	holder.override = TRUE // In place of the knot that everybody else sees.
	put_hud_mark_in_view(holder)

/obj/alien/resin/design/construct_node/examine(mob/user)
	. = ..()
	if(!isobserver(user) && !(isxeno(user) && issamexenohive(user)))
		return
	var/atom/planned = build_type
	. += span_notice("It will be \a <b>[planned::name]</b>[designer ? ", marked by [designer]" : ""].")
	if(isxeno(user))
		. += span_notice("Click it to build it for <b>[get_plasma_needed(user)]</b> plasma. If we have less, we put in what we have. Disarm it to clear it away.")

/obj/alien/resin/design/construct_node/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(xeno_attacker.get_xeno_hivenumber() != hivenumber)
		return ..()
	if(xeno_attacker.a_intent == INTENT_DISARM)
		if(!building)
			balloon_alert(xeno_attacker, "cleared")
			qdel(src)
		return
	build_by(xeno_attacker)

/// The plasma this xeno would have to add to build it
/obj/alien/resin/design/construct_node/proc/get_plasma_needed(mob/living/carbon/xenomorph/builder)
	var/datum/action/ability/activable/xeno/secrete_resin/resin = builder.get_resin_ability()
	return max(0, get_resin_cost(build_type, loc, hivenumber, resin ? initial(resin.ability_cost) : 0) - plasma_fed)

/// Builds what it marks, or puts in what plasma they have if it isn't enough. Returns TRUE if it was built.
/obj/alien/resin/design/construct_node/proc/build_by(mob/living/carbon/xenomorph/builder)
	if(building)
		balloon_alert(builder, "already being built")
		return FALSE
	if(builder.do_actions || builder.incapacitated() || (builder.status_flags & INCORPOREAL))
		return FALSE
	building = TRUE
	if(builder.plasma_stored < get_plasma_needed(builder))
		feed(builder)
	else
		var/datum/action/ability/activable/xeno/secrete_resin/resin = builder.get_resin_ability()
		show_growing(TRUE)
		. = resin ? resin.build_on_mark(src) : build_unskilled(builder)
	if(!QDELETED(src))
		building = FALSE
		show_growing(FALSE)

/obj/alien/resin/design/construct_node/proc/show_growing(growing)
	icon_state = initial(icon_state)
	layer = initial(layer)
	var/image/holder = hud_list[XENO_TACTICAL_HUD]
	holder.override = !growing
	holder.alpha = growing ? MARK_ALPHA * 0.5 : MARK_ALPHA
	if(!growing)
		return
	if(ispath(build_type, /obj/structure/mineral_door))
		icon_state = "DoorConstruct"
	else if(ispath(build_type, /turf))
		icon_state = ispath(build_type, /turf/closed/wall/resin/regenerating/thick) ? "ThickConstructSlow" : "WeakConstructSlow"
	else
		return
	layer = ABOVE_OBJ_LAYER

/// Puts in all the plasma they have
/obj/alien/resin/design/construct_node/proc/feed(mob/living/carbon/xenomorph/feeder)
	if(feeder.plasma_stored < 1)
		balloon_alert(feeder, "no plasma")
		return
	if(!do_after(feeder, 1 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	var/given = min(round(feeder.plasma_stored), get_plasma_needed(feeder))
	feeder.use_plasma(given)
	plasma_fed += given
	playsound(src, SFX_ALIEN_RESIN_BUILD, 15)
	balloon_alert(feeder, "[get_plasma_needed(feeder)] more plasma")

/// For xenos without Secrete Resin. What they build counts towards the limits of whoever placed the mark.
/obj/alien/resin/design/construct_node/proc/build_unskilled(mob/living/carbon/xenomorph/builder)
	var/turf/spot = loc
	var/mob/living/carbon/xenomorph/responsible = designer || builder
	if(!check_spot(builder, responsible) || !do_after(builder, UNSKILLED_BUILD_TIME, NONE, src, BUSY_ICON_BUILD) || !check_spot(builder, responsible))
		return FALSE
	var/needed = get_plasma_needed(builder)
	if(builder.plasma_stored < needed)
		balloon_alert(builder, "[needed - round(builder.plasma_stored)] more plasma")
		return FALSE
	builder.use_plasma(needed)
	if(ispath(build_type, /turf))
		var/list/new_baseturfs = islist(spot.baseturfs) ? spot.baseturfs.Copy() : list(spot.baseturfs)
		if(!istype(spot, /turf/closed/wall/resin))
			new_baseturfs |= spot.type
		spot.ChangeTurf(build_type, new_baseturfs, CHANGETURF_KEEP_WEEDS)
	else
		new build_type(spot, hivenumber)
	responsible.remember_structure(spot, build_type)
	builder.visible_message(span_xenowarning("\The [builder] feeds the resin until it takes shape."), span_xenonotice("The resin takes our plasma and takes shape."), null, 5)
	playsound(spot, SFX_ALIEN_RESIN_BUILD, 25, FALSE, MEDIUM_SOUND_RANGE)
	builder.record_structures_built()
	for(var/obj/alien/resin/design/node in spot)
		if(node.hivenumber == hivenumber)
			qdel(node)
	return TRUE

/// Whether it can be built here right now. Tells the builder why not.
/obj/alien/resin/design/construct_node/proc/check_spot(mob/living/carbon/xenomorph/builder, mob/living/carbon/xenomorph/responsible)
	if(QDELETED(src))
		return FALSE
	if(!responsible.can_sustain_structure(build_type))
		balloon_alert(builder, "can't sustain more of those")
		return FALSE
	if(is_occupied())
		balloon_alert(builder, "somebody is in the way")
		return FALSE
	var/problem = get_mark_problem(loc, build_type, hivenumber, build_type == /obj/structure/mineral_door/resin)
	if(problem == NO_ERROR)
		return TRUE
	switch(problem)
		if(ERROR_BLOCKER)
			balloon_alert(builder, "a xeno is blocking this spot!")
		if(ERROR_NO_SUPPORT)
			balloon_alert(builder, "no adjacent structure for support!")
		else
			balloon_alert(builder, "can't be built here")
	return FALSE

/// Whether somebody who isn't a xeno stands where this would grow
/obj/alien/resin/design/construct_node/proc/is_occupied()
	for(var/mob/living/blocker in loc)
		if(blocker.stat != DEAD && !isxeno(blocker))
			return TRUE
	return FALSE

// ***************************************
// *********** Helpers
// ***************************************
/// Why this can't be built here, not counting our own nodes. NO_ERROR if it can.
/proc/get_mark_problem(turf/spot, structure_type, hivenumber, needs_support = FALSE)
	var/list/hidden = hide_design_nodes(spot, hivenumber)
	. = is_valid_for_resin_structure(spot, needs_support, structure_type, hivenumber)
	show_design_nodes(spot, hidden)

/// What building this here costs
/proc/get_resin_cost(structure_type, turf/spot, hivenumber, base_cost = 0)
	. = base_cost + GLOB.xeno_resin_costs[structure_type]
	if(istype(get_helper_node(spot, hivenumber), /obj/alien/resin/design/cost_node))
		. *= 0.5
	if(SSmonitor.gamestate == SHUTTERS_CLOSED)
		. *= 0.5

/// The icon, icon state and colour a structure has when it stands alone
/proc/get_resin_look(atom/structure_type)
	var/static/list/looks = list()
	if(looks[structure_type])
		return looks[structure_type]
	var/icon = structure_type::icon
	var/list/states = icon_states(icon)
	var/state = structure_type::icon_state
	var/colour = structure_type::color
	if(ispath(structure_type, /turf/closed/wall/resin/regenerating/special))
		var/turf/closed/wall/resin/regenerating/special/tinted = structure_type
		colour = initial(tinted.filtercolor)
	else if(ispath(structure_type, /obj/alien/weeds/node))
		var/obj/alien/weeds/node/node = structure_type
		state = "[initial(node.node_icon)]0"
	for(var/candidate in list(state, "[structure_type::base_icon_state]-0", "[state]-0", ""))
		if(candidate in states)
			state = candidate
			break
	looks[structure_type] = list(icon, state, colour)
	return looks[structure_type]

/// The ability this xeno builds with, if they have one
/mob/living/carbon/xenomorph/proc/get_resin_ability()
	return locate(/datum/action/ability/activable/xeno/secrete_resin) in actions

/mob/living/carbon/xenomorph
	/// Whether we start on our own marks when we stand next to them
	var/builds_marks_nearby = TRUE

// ***************************************
// *********** Secrete Resin
// ***************************************
/datum/action/ability/activable/xeno/secrete_resin
	desc = "Mark where to build what you picked. We build our own marks when we stand next to them. Click the button again to pick something else."
	/// What we're building right now, if it isn't just what's picked
	var/build_type
	/// The mark we're building on right now
	var/obj/alien/resin/design/construct_node/mark_in_use
	/// Whether we're going through the marks around us
	var/working = FALSE
	var/work_timer

/// What this builds now
/datum/action/ability/activable/xeno/secrete_resin/proc/get_build_type()
	return build_type || xeno_owner.selected_resin

/datum/action/ability/activable/xeno/secrete_resin/proc/get_build_cost()
	. = initial(ability_cost) + GLOB.xeno_resin_costs[get_build_type()]
	if(istype(node_in_use, /obj/alien/resin/design/cost_node))
		. *= 0.5
	if(SSmonitor.gamestate == SHUTTERS_CLOSED)
		. *= 0.5
	if(mark_in_use)
		. = max(0.1, . - mark_in_use.plasma_fed) // 0 would mean the full price.

/// Whether we're still building for free, before the marines land
/datum/action/ability/activable/xeno/secrete_resin/proc/is_quickbuilding()
	return SSmonitor.gamestate == SHUTTERS_CLOSED && CHECK_BITFIELD(SSticker.mode?.round_type_flags, MODE_ALLOW_XENO_QUICKBUILD) && SSresinshaping.active

/datum/action/ability/activable/xeno/secrete_resin/use_ability(atom/A)
	if(is_quickbuilding() || !is_cm_hive_allowed())
		return ..()
	var/turf/spot = get_turf(A)
	if(!spot || spot.z != xeno_owner.z || get_dist(xeno_owner, spot) > MARK_REACH)
		xeno_owner.balloon_alert(xeno_owner, "too far away")
		return fail_activate()
	var/hivenumber = xeno_owner.get_xeno_hivenumber()
	for(var/obj/alien/resin/design/construct_node/old_mark in spot)
		if(old_mark.hivenumber != hivenumber)
			spot.balloon_alert(xeno_owner, "not our hive's")
			return fail_activate()
		if(old_mark.building)
			return fail_activate()
		var/same = old_mark.build_type == xeno_owner.selected_resin
		if(same)
			spot.balloon_alert(xeno_owner, "mark removed")
		qdel(old_mark)
		if(same)
			return fail_activate()
	switch(get_mark_problem(spot, xeno_owner.selected_resin, hivenumber))
		if(NO_ERROR, ERROR_BLOCKER) // Whoever is in the way can still leave.
			xeno_owner.make_room_for_node()
			new /obj/alien/resin/design/construct_node(spot, hivenumber, xeno_owner, xeno_owner.selected_resin)
			playsound(spot, SFX_ALIEN_RESIN_BUILD, 10)
			queue_work(1)
			return TRUE
		if(ERROR_NO_WEED)
			spot.balloon_alert(xeno_owner, "needs weeds")
		if(ERROR_ENEMY_WEED)
			spot.balloon_alert(xeno_owner, "another hive's weeds")
		if(ERROR_FOG)
			spot.balloon_alert(xeno_owner, "the fog is in the way")
		if(ERROR_NOT_ALLOWED)
			spot.balloon_alert(xeno_owner, "not allowed here")
		else
			spot.balloon_alert(xeno_owner, "can't build there")
	return fail_activate()

/// Builds what this mark shows. Returns TRUE if it did.
/datum/action/ability/activable/xeno/secrete_resin/proc/build_on_mark(obj/alien/resin/design/construct_node/mark)
	if(mark_in_use)
		return FALSE
	build_type = mark.build_type
	mark_in_use = mark
	. = build_resin(get_turf(mark), WEED_TAKES_TIME|WEED_USES_PLASMA|WEED_NOTIFY)
	build_type = null
	mark_in_use = null
	if(. && heal_percentage && xeno_owner)
		var/health_healed = xeno_owner.maxHealth * heal_percentage
		HEAL_XENO_DAMAGE(xeno_owner, health_healed, FALSE)

/// Plasma may have gone somewhere else while we were building, or somebody may have stepped in the way
/datum/action/ability/activable/xeno/secrete_resin/can_build_here(turf/T, silent = FALSE)
	if(mark_in_use?.is_occupied())
		if(!silent)
			owner.balloon_alert(owner, "somebody is in the way")
		return FALSE
	if(mark_in_use && xeno_owner.plasma_stored < get_build_cost())
		if(!silent)
			owner.balloon_alert(owner, "not enough plasma")
		return FALSE
	return ..()

// ---- Building the marks around us ----

/datum/action/ability/activable/xeno/secrete_resin/give_action(mob/living/L)
	. = ..()
	if(isxeno(L))
		RegisterSignal(L, COMSIG_MOVABLE_MOVED, PROC_REF(on_builder_moved))

/datum/action/ability/activable/xeno/secrete_resin/remove_action(mob/living/carbon/xenomorph/old_owner)
	deltimer(work_timer)
	work_timer = null
	if(old_owner)
		UnregisterSignal(old_owner, COMSIG_MOVABLE_MOVED)
	return ..()

/datum/action/ability/activable/xeno/secrete_resin/proc/on_builder_moved(datum/source)
	SIGNAL_HANDLER
	if(length(xeno_owner?.design_nodes))
		queue_work(AUTO_BUILD_DELAY)

/// Starts on the marks around us after this long. Moving again puts it off.
/datum/action/ability/activable/xeno/secrete_resin/proc/queue_work(delay)
	if(working || !xeno_owner?.builds_marks_nearby)
		return
	deltimer(work_timer)
	work_timer = addtimer(CALLBACK(src, PROC_REF(work_on_marks)), delay, TIMER_STOPPABLE)

/// Our marks that we can reach from here, closest first
/datum/action/ability/activable/xeno/secrete_resin/proc/get_marks_in_reach()
	. = list()
	var/reach = max(1, xeno_owner.xeno_caste.resin_max_range)
	for(var/obj/alien/resin/design/construct_node/mark in xeno_owner.design_nodes)
		var/distance = get_dist(xeno_owner, mark)
		if(mark.z != xeno_owner.z || distance > reach)
			continue
		if(distance && check_path(xeno_owner, mark.loc, PASS_XENO) != mark.loc)
			continue
		.[mark] = distance
	sortTim(., GLOBAL_PROC_REF(cmp_numeric_asc), associative = TRUE)

/// Whether we could finish this mark right now
/datum/action/ability/activable/xeno/secrete_resin/proc/can_finish(obj/alien/resin/design/construct_node/mark)
	if(mark.building || mark.is_occupied() || xeno_owner.plasma_stored < mark.get_plasma_needed(xeno_owner))
		return FALSE
	build_type = mark.build_type
	. = can_build_here(mark.loc, TRUE)
	build_type = null

/datum/action/ability/activable/xeno/secrete_resin/proc/work_on_marks()
	work_timer = null
	if(working || QDELETED(src) || !xeno_owner || is_quickbuilding())
		return
	var/datum/action/ability/xeno_action/follow_marks/follow = xeno_owner.actions_by_path[/datum/action/ability/xeno_action/follow_marks]
	if(follow?.working) // That builds too.
		return
	working = TRUE
	var/any_left = FALSE
	var/stopped = FALSE
	var/turf/standing_on = xeno_owner.loc
	while(!stopped)
		any_left = FALSE
		var/obj/alien/resin/design/construct_node/next_mark
		if(!xeno_owner?.builds_marks_nearby || xeno_owner.loc != standing_on || !isturf(standing_on))
			break
		var/list/reachable = get_marks_in_reach()
		any_left = length(reachable)
		if(!any_left || !can_use_action(TRUE, ABILITY_IGNORE_PLASMA))
			break
		for(var/obj/alien/resin/design/construct_node/mark AS in reachable)
			if(can_finish(mark))
				next_mark = mark
				break
		if(!next_mark)
			break
		stopped = !next_mark.build_by(xeno_owner)
	working = FALSE
	if(QDELETED(src) || !xeno_owner)
		return
	if(xeno_owner.loc != standing_on) // They moved while they were building, so look again where they are now.
		queue_work(AUTO_BUILD_DELAY)
	else if(any_left)
		queue_work(AUTO_BUILD_RETRY)

#undef MARK_ALPHA
#undef MARK_REACH
#undef UNSKILLED_BUILD_TIME
#undef AUTO_BUILD_DELAY
#undef AUTO_BUILD_RETRY
