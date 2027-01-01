/**
 * Design nodes: what builders put on weeds from a distance. Most are marks of what to build there (building_marks.dm).
 * The helper nodes in this file make it faster or cheaper to build on top of them.
 * Ported from CM-SS13's Designer Hivelord, code/modules/mob/living/carbon/xenomorph/strains/castes/hivelord/designer.dm
 * (AGPL v3). Here every caste that secretes resin has them, and nodes stay when the one who placed them dies.
 */
/// Most nodes one xeno can sustain. The oldest withers when they place another.
#define MAX_DESIGN_NODES 36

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
	/// Plasma it takes to place
	var/plasma_cost = 50
	/// Who placed it
	var/mob/living/carbon/xenomorph/designer

/obj/alien/resin/design/Initialize(mapload, _hivenumber, mob/living/carbon/xenomorph/_designer)
	. = ..()
	hivenumber = _hivenumber || hivenumber
	if(_designer)
		set_designer(_designer)
	prepare_huds()
	var/datum/atom_hud/xeno_tactical/tactical_hud = GLOB.huds[DATA_HUD_XENO_TACTICAL]
	tactical_hud.add_to_hud(src)
	set_hud_mark(hud_list[XENO_TACTICAL_HUD])

/// What our hive sees here
/obj/alien/resin/design/proc/set_hud_mark(image/holder)
	holder.icon = icon
	holder.icon_state = "mark_wall[mark_suffix]"
	holder.pixel_y = 5
	put_hud_mark_in_view(holder)

/// These lie on the floor, and pictures that only the hive sees don't show up there unless they're put above it.
/obj/alien/resin/proc/put_hud_mark_in_view(image/holder)
	SET_PLANE_EXPLICIT(holder, GAME_PLANE, src)
	holder.layer = ABOVE_OBJ_LAYER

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

/mob/living/carbon/xenomorph
	/// Marks and helper nodes we have placed, oldest first
	var/list/obj/alien/resin/design/design_nodes

/// Lets go of the oldest node if we already sustain as many as we can
/mob/living/carbon/xenomorph/proc/make_room_for_node()
	if(length(design_nodes) >= MAX_DESIGN_NODES)
		qdel(design_nodes[1])

/// The helper node on this turf, of any hive or of this one
/proc/get_helper_node(turf/spot, hivenumber)
	for(var/obj/alien/resin/design/node in spot)
		if(!istype(node, /obj/alien/resin/design/construct_node) && (!hivenumber || node.hivenumber == hivenumber))
			return node

/// Takes this hive's nodes off a turf for a moment, so they don't count as something in the way. Returns them.
/proc/hide_design_nodes(turf/spot, hivenumber)
	. = list()
	for(var/obj/alien/resin/design/node in spot)
		if(node.hivenumber != hivenumber)
			continue
		. += node
		node.moveToNullspace()

/proc/show_design_nodes(turf/spot, list/hidden)
	for(var/obj/alien/resin/design/node AS in hidden)
		if(!QDELETED(node))
			node.forceMove(spot)

// ***************************************
// *********** Building on top of nodes
// ***************************************
/datum/action/ability/activable/xeno/secrete_resin
	/// The helper node under what we're building right now
	var/obj/alien/resin/design/node_in_use
	/// The design abilities that came with this one
	var/list/datum/action/ability/design_abilities

/// Marks and helper nodes of our hive are there to be built on, so they aren't in the way
/datum/action/ability/activable/xeno/secrete_resin/can_build_here(turf/T, silent = FALSE)
	var/list/hidden = hide_design_nodes(T, owner.get_xeno_hivenumber())
	. = ..()
	show_design_nodes(T, hidden)

/datum/action/ability/activable/xeno/secrete_resin/build_resin(turf/T, weed_flags = WEED_REQUIRES_LOS | WEED_TAKES_TIME | WEED_USES_PLASMA | WEED_NOTIFY, sound = SFX_ALIEN_RESIN_BUILD, silent = FALSE)
	node_in_use = get_helper_node(T, owner.get_xeno_hivenumber())
	var/was_building = build_type
	build_type = get_build_type() // Picking another structure meanwhile is for the next one.
	. = ..()
	node_in_use = null
	build_type = was_building
	if(!.)
		return
	for(var/obj/alien/resin/design/node in T)
		if(node.hivenumber == xeno_owner.get_xeno_hivenumber())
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
	action_icon_state = "static_speednode"
	desc = "Place nodes up to ten tiles away that make building on them faster or cheaper. Use it on a node to remove it. Click the button again to choose which."
	target_flags = ABILITY_TURF_TARGET
	use_state_flags = ABILITY_USE_LYING|ABILITY_USE_STAGGERED
	var/max_reach = 10
	var/obj/alien/resin/design/selected_design = /obj/alien/resin/design/speed_node

/datum/action/ability/activable/xeno/place_design/action_activate()
	if(xeno_owner.selected_ability != src)
		return ..()
	. = ..()
	var/datum/action/ability/activable/xeno/secrete_resin/resin = xeno_owner.get_resin_ability()
	resin?.open_building_menu()

/datum/action/ability/activable/xeno/place_design/proc/set_design(obj/alien/resin/design/new_design)
	selected_design = new_design
	action_icon_state = selected_design::icon_state
	update_button_icon()

/datum/action/ability/activable/xeno/place_design/use_ability(atom/A)
	var/turf/target_turf = get_turf(A)
	if(!target_turf || get_dist(xeno_owner, target_turf) > max_reach)
		xeno_owner.balloon_alert(xeno_owner, "too far away")
		return fail_activate()
	var/hivenumber = xeno_owner.get_xeno_hivenumber()
	var/obj/alien/resin/design/old_node = get_helper_node(target_turf)
	if(old_node)
		if(old_node.hivenumber != hivenumber)
			target_turf.balloon_alert(xeno_owner, "not our hive's")
			return fail_activate()
		target_turf.balloon_alert(xeno_owner, "removed")
		qdel(old_node)
		return fail_activate()
	if(!(locate(/obj/alien/weeds) in get_turf(xeno_owner)))
		xeno_owner.balloon_alert(xeno_owner, "must stand on weeds")
		return fail_activate()
	var/problem = get_mark_problem(target_turf, /turf/closed/wall/resin, hivenumber)
	if(problem != NO_ERROR || target_turf.density)
		target_turf.balloon_alert(xeno_owner, problem == ERROR_NO_WEED ? "no weeds there" : "can't build there")
		return fail_activate()
	if(xeno_owner.plasma_stored < selected_design::plasma_cost)
		xeno_owner.balloon_alert(xeno_owner, "need [selected_design::plasma_cost - xeno_owner.plasma_stored] more plasma")
		return fail_activate()
	xeno_owner.make_room_for_node()
	new selected_design(target_turf, hivenumber, xeno_owner)
	playsound(target_turf, SFX_ALIEN_RESIN_BUILD, 15)
	return succeed_activate(selected_design::plasma_cost)

#undef MAX_DESIGN_NODES
