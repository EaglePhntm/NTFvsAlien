/**
 * Design nodes: marks that builders place from a distance, for any sister of the hive to build.
 * Ported from CM-SS13's Designer Hivelord, code/modules/mob/living/carbon/xenomorph/strains/castes/hivelord/designer.dm
 * (AGPL v3). Here every caste that secretes resin has them, and nodes stay when the one who placed them dies.
 */
/// Most nodes one xeno can sustain. The oldest withers when they place another.
#define MAX_DESIGN_NODES 36

/// All construct nodes, as "hivenumber" = list(nodes)
GLOBAL_LIST_EMPTY(construct_nodes_by_hive)

/obj/alien/resin/design
	name = "design node"
	desc = "A weird node, it looks mutated."
	icon = 'ntf_modular/icons/cmss13/effects.dmi'
	icon_state = "static_speednode"
	density = FALSE
	opacity = FALSE
	anchored = TRUE
	plane = FLOOR_PLANE
	layer = ABOVE_WEEDS_LAYER
	max_integrity = 36
	hud_possible = list(XENO_TACTICAL_HUD)
	/// Added to the mark's icon state for this kind of node
	var/mark_suffix = ""
	/// Whether this marks a door rather than a wall
	var/marks_door = FALSE
	/// Plasma it takes to place
	var/plasma_cost = 50
	/// Who placed it
	var/mob/living/carbon/xenomorph/designer

/obj/alien/resin/design/Initialize(mapload, _hivenumber, mob/living/carbon/xenomorph/_designer, _marks_door)
	. = ..()
	hivenumber = _hivenumber || hivenumber
	marks_door = _marks_door
	if(_designer)
		set_designer(_designer)
	prepare_huds()
	var/datum/atom_hud/xeno_tactical/tactical_hud = GLOB.huds[DATA_HUD_XENO_TACTICAL]
	tactical_hud.add_to_hud(src)
	var/image/holder = hud_list[XENO_TACTICAL_HUD]
	holder.icon = icon
	holder.icon_state = "[marks_door ? "mark_door" : "mark_wall"][mark_suffix]"
	holder.pixel_y = 5

/obj/alien/resin/design/Destroy()
	var/datum/atom_hud/xeno_tactical/tactical_hud = GLOB.huds[DATA_HUD_XENO_TACTICAL]
	tactical_hud.remove_from_hud(src)
	if(designer)
		LAZYREMOVE(designer.design_nodes, src)
		designer = null
	return ..()

/// Makes this node count towards what this xeno sustains
/obj/alien/resin/design/proc/set_designer(mob/living/carbon/xenomorph/new_designer)
	if(designer)
		UnregisterSignal(designer, COMSIG_QDELETING)
		LAZYREMOVE(designer.design_nodes, src)
	designer = new_designer
	LAZYADD(designer.design_nodes, src)
	RegisterSignal(designer, COMSIG_QDELETING, PROC_REF(on_designer_gone))

/obj/alien/resin/design/proc/on_designer_gone(datum/source)
	SIGNAL_HANDLER
	designer = null

// Weeds may just have been swapped for another kind, so look before decaying
/obj/alien/resin/design/weed_removed()
	addtimer(CALLBACK(src, PROC_REF(check_weeds)), 1)

/obj/alien/resin/design/proc/check_weeds()
	var/obj/alien/weeds/new_weed = locate() in loc
	if(new_weed?.hivenumber == hivenumber)
		return
	visible_message(span_xenowarning("The node shudders and decays."))
	qdel(src)

/obj/alien/resin/design/speed_node
	name = "optimized design node"
	icon_state = "static_speednode"
	mark_suffix = "_speed"
	plasma_cost = 50

/obj/alien/resin/design/speed_node/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("We sense that building on top of this node takes <b>half</b> as long.")

/obj/alien/resin/design/cost_node
	name = "flexible design node"
	icon_state = "static_costnode"
	mark_suffix = "_cost"
	plasma_cost = 60

/obj/alien/resin/design/cost_node/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("We sense that building on top of this node costs <b>half</b> as much plasma.")

/// Any sister can feed this plasma to grow the marked wall or door
/obj/alien/resin/design/construct_node
	name = "construct design node"
	icon_state = "static_constructnode"
	plasma_cost = 70
	/// Plasma it takes to build it
	var/plasma_donation = 70
	var/building = FALSE
	/// The sister on her way here with Follow Marks
	var/mob/living/carbon/xenomorph/claimed_by

/obj/alien/resin/design/construct_node/Initialize(mapload, _hivenumber, mob/living/carbon/xenomorph/_designer, _marks_door)
	. = ..()
	LAZYADD(GLOB.construct_nodes_by_hive["[hivenumber]"], src)

/obj/alien/resin/design/construct_node/Destroy()
	LAZYREMOVE(GLOB.construct_nodes_by_hive["[hivenumber]"], src)
	claimed_by = null
	return ..()

/obj/alien/resin/design/construct_node/examine(mob/user)
	. = ..()
	if(isxeno(user) || isobserver(user))
		. += span_notice("Feeding it <b>[plasma_donation]</b> plasma by hand will grow a resin [marks_door ? "door" : "wall"].")

/obj/alien/resin/design/construct_node/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(xeno_attacker.a_intent == INTENT_HARM || xeno_attacker.get_xeno_hivenumber() != hivenumber)
		return ..()
	feed(xeno_attacker)

/// Takes plasma from the sister and starts growing. Returns TRUE if it did.
/obj/alien/resin/design/construct_node/proc/feed(mob/living/carbon/xenomorph/feeder)
	if(building)
		balloon_alert(feeder, "already growing")
		return FALSE
	if(feeder.plasma_stored < plasma_donation)
		balloon_alert(feeder, "need [plasma_donation - feeder.plasma_stored] more plasma")
		return FALSE
	feeder.use_plasma(plasma_donation)
	to_chat(feeder, span_notice("The node latches onto us and consumes [plasma_donation] of our plasma."))
	building = TRUE
	// Hivelords, Carriers and the Queen grow thick ones, as in CM.
	var/thick = isxenohivelord(feeder) || isxenocarrier(feeder) || isxenoqueen(feeder)
	icon_state = marks_door ? "DoorConstruct" : (thick ? "ThickConstructSlow" : "WeakConstructSlow")
	layer = ABOVE_OBJ_LAYER
	addtimer(CALLBACK(src, PROC_REF(complete_construction), thick), 4 SECONDS)
	return TRUE

/obj/alien/resin/design/construct_node/proc/complete_construction(thick)
	if(QDELETED(src))
		return
	var/turf/build_turf = get_turf(src)
	for(var/mob/living/blocker in build_turf)
		if(blocker.stat != DEAD && !isxeno(blocker))
			visible_message(span_xenowarning("[src] can't grow around [blocker]."))
			building = FALSE
			icon_state = initial(icon_state)
			layer = initial(layer)
			return
	var/node_hive = hivenumber
	var/is_door = marks_door
	qdel(src)
	if(build_turf.density)
		return
	if(is_door)
		var/door_type = thick ? /obj/structure/mineral_door/resin/weedbound/thick : /obj/structure/mineral_door/resin/weedbound
		new door_type(build_turf, node_hive)
	else
		var/list/new_baseturfs = islist(build_turf.baseturfs) ? build_turf.baseturfs.Copy() : list(build_turf.baseturfs)
		new_baseturfs |= build_turf.type
		var/turf/closed/wall/resin/new_wall = build_turf.ChangeTurf(thick ? /turf/closed/wall/resin/weedbound/thick : /turf/closed/wall/resin/weedbound, new_baseturfs, CHANGETURF_KEEP_WEEDS)
		if(istype(new_wall))
			new_wall.hivenumber = node_hive
	playsound(build_turf, SFX_ALIEN_RESIN_BUILD, 25)

/mob/living/carbon/xenomorph
	/// Design nodes we have placed, oldest first
	var/list/obj/alien/resin/design/design_nodes

// ***************************************
// *********** Building on top of nodes
// ***************************************
/datum/action/ability/activable/xeno/secrete_resin
	/// The node under what we're building right now
	var/obj/alien/resin/design/node_in_use
	/// What we started building on that node
	var/node_build_type
	/// The design abilities that came with this one
	var/list/datum/action/ability/design_abilities

/// Helper nodes are there to be built on, so they aren't in the way
/datum/action/ability/activable/xeno/secrete_resin/can_build_here(turf/T, silent = FALSE)
	// Time and cost were worked out for what we started with, so it can't become something else halfway.
	if(node_in_use && xeno_owner.selected_resin != node_build_type)
		if(!silent)
			owner.balloon_alert(owner, "changed what to build!")
		return FALSE
	var/obj/alien/resin/design/node = locate() in T
	if(!node || istype(node, /obj/alien/resin/design/construct_node) || node.hivenumber != owner.get_xeno_hivenumber())
		return ..()
	node.moveToNullspace()
	. = ..()
	node.forceMove(T)

/datum/action/ability/activable/xeno/secrete_resin/build_resin(turf/T, weed_flags = WEED_REQUIRES_LOS | WEED_TAKES_TIME | WEED_USES_PLASMA | WEED_NOTIFY, sound = SFX_ALIEN_RESIN_BUILD, silent = FALSE)
	var/obj/alien/resin/design/node = locate() in T
	if(!node || istype(node, /obj/alien/resin/design/construct_node) || node.hivenumber != owner.get_xeno_hivenumber())
		return ..()
	node_in_use = node
	node_build_type = xeno_owner.selected_resin
	if(istype(node, /obj/alien/resin/design/cost_node))
		ability_cost *= 0.5
	. = ..()
	node_in_use = null
	node_build_type = null
	// Not the cost from before, as another structure may have been picked meanwhile.
	if(xeno_owner)
		ability_cost = initial(ability_cost) + GLOB.xeno_resin_costs[xeno_owner.selected_resin]
	if(. && !QDELETED(node))
		qdel(node)

/datum/action/ability/activable/xeno/secrete_resin/get_wait()
	. = ..()
	if(istype(node_in_use, /obj/alien/resin/design/speed_node))
		. *= 0.5

/datum/action/ability/activable/xeno/secrete_resin/give_action(mob/living/L)
	. = ..()
	if(design_abilities || !isxeno(L) || !is_cm_hive_allowed())
		return
	design_abilities = list()
	var/list/to_give = list(/datum/action/ability/activable/xeno/place_design, /datum/action/ability/activable/xeno/place_mark)
	if(!(L.status_flags & INCORPOREAL)) // The hivemind can design, but it has no body to walk over and build with.
		to_give += /datum/action/ability/xeno_action/follow_marks
	for(var/ability_type in to_give)
		var/datum/action/ability/design_ability = new ability_type(L)
		design_abilities += design_ability
		design_ability.give_action(L)

/// Maturing takes away every ability the caste doesn't list, and these came with us instead
/datum/action/ability/activable/xeno/secrete_resin/on_xeno_upgrade()
	. = ..()
	for(var/datum/action/ability/design_ability AS in design_abilities)
		if(!design_ability.owner)
			design_ability.give_action(owner)

/datum/action/ability/activable/xeno/secrete_resin/remove_action(mob/living/carbon/xenomorph/old_owner)
	QDEL_LIST(design_abilities)
	return ..()

// ***************************************
// *********** Place design
// ***************************************
/datum/action/ability/activable/xeno/place_design
	name = "Place Design"
	action_icon = 'ntf_modular/icons/cmss13/effects.dmi'
	action_icon_state = "static_constructnode"
	desc = "Mark weeds up to ten tiles away. Sisters can feed construct nodes to grow a wall or door. Use it on a node to remove it. Click the button again to choose what to place."
	target_flags = ABILITY_TURF_TARGET
	use_state_flags = ABILITY_USE_LYING|ABILITY_USE_STAGGERED
	var/max_reach = 10
	var/obj/alien/resin/design/selected_design = /obj/alien/resin/design/construct_node
	var/placing_doors = FALSE

/datum/action/ability/activable/xeno/place_design/action_activate()
	if(xeno_owner.selected_ability != src)
		return ..()
	. = ..()
	var/static/list/options = list(
		"Construct node: wall" = image('ntf_modular/icons/cmss13/effects.dmi', "mark_wall"),
		"Construct node: door" = image('ntf_modular/icons/cmss13/effects.dmi', "mark_door"),
		"Optimized node" = image('ntf_modular/icons/cmss13/effects.dmi', "static_speednode"),
		"Flexible node" = image('ntf_modular/icons/cmss13/effects.dmi', "static_costnode"),
	)
	var/choice = show_radial_menu(owner, owner, options, radius = 40)
	if(!choice || !xeno_owner)
		return
	placing_doors = (choice == "Construct node: door")
	switch(choice)
		if("Optimized node")
			selected_design = /obj/alien/resin/design/speed_node
		if("Flexible node")
			selected_design = /obj/alien/resin/design/cost_node
		else
			selected_design = /obj/alien/resin/design/construct_node
	action_icon_state = selected_design::icon_state
	update_button_icon()

/datum/action/ability/activable/xeno/place_design/use_ability(atom/A)
	var/turf/target_turf = get_turf(A)
	if(!target_turf || get_dist(xeno_owner, target_turf) > max_reach)
		xeno_owner.balloon_alert(xeno_owner, "too far away")
		return fail_activate()
	var/hivenumber = xeno_owner.get_xeno_hivenumber()
	var/obj/alien/resin/design/old_node = locate() in target_turf
	if(old_node)
		if(old_node.hivenumber != hivenumber)
			target_turf.balloon_alert(xeno_owner, "not our hive's")
			return fail_activate()
		if(istype(old_node, /obj/alien/resin/design/construct_node))
			var/obj/alien/resin/design/construct_node/growing = old_node
			if(growing.building)
				return fail_activate()
		target_turf.balloon_alert(xeno_owner, "removed")
		qdel(old_node)
		return succeed_activate()
	if(!(locate(/obj/alien/weeds) in get_turf(xeno_owner)))
		xeno_owner.balloon_alert(xeno_owner, "must stand on weeds")
		return fail_activate()
	var/problem = is_valid_for_resin_structure(target_turf, FALSE, placing_doors ? /obj/structure/mineral_door/resin : /turf/closed/wall/resin, hivenumber)
	if(problem != NO_ERROR || target_turf.density)
		target_turf.balloon_alert(xeno_owner, problem == ERROR_NO_WEED ? "no weeds there" : "can't build there")
		return fail_activate()
	if(xeno_owner.plasma_stored < selected_design::plasma_cost)
		xeno_owner.balloon_alert(xeno_owner, "need [selected_design::plasma_cost - xeno_owner.plasma_stored] more plasma")
		return fail_activate()
	if(length(xeno_owner.design_nodes) >= MAX_DESIGN_NODES)
		qdel(xeno_owner.design_nodes[1])
	new selected_design(target_turf, hivenumber, xeno_owner, placing_doors)
	playsound(target_turf, SFX_ALIEN_RESIN_BUILD, 15)
	return succeed_activate(selected_design::plasma_cost)

#undef MAX_DESIGN_NODES
