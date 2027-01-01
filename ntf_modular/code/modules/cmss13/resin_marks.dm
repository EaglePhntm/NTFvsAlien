/**
 * Resin marks: lasting psychic markers with a meaning, that only the hive sees.
 * Ported from CM-SS13, code/modules/cm_aliens/XenoStructures.dm and
 * code/modules/mob/living/carbon/xenomorph/hive_status.dm (AGPL v3).
 */
/// Most marks one xeno can have. The oldest goes when they place another.
#define MAX_RESIN_MARKS 3

/obj/alien/resin/marker
	name = "resin mark"
	desc = "Something has made its mark on the world, and there it is..."
	icon = 'ntf_modular/icons/cmss13/xeno_markers.dmi'
	icon_state = "marker_nub"
	density = FALSE
	opacity = FALSE
	max_integrity = 45
	layer = ABOVE_WEEDS_LAYER
	hud_possible = list(XENO_TACTICAL_HUD)
	var/meaning
	var/creator_name

/obj/alien/resin/marker/Initialize(mapload, _hivenumber, _meaning = "rally", _creator_name)
	. = ..()
	meaning = _meaning
	creator_name = _creator_name
	prepare_huds()
	var/datum/atom_hud/xeno_tactical/tactical_hud = GLOB.huds[DATA_HUD_XENO_TACTICAL]
	tactical_hud.add_to_hud(src)
	var/image/holder = hud_list[XENO_TACTICAL_HUD]
	holder.icon = icon
	holder.icon_state = meaning
	put_hud_mark_in_view(holder)
	SSminimaps.add_marker(src, GLOB.hivenumber_to_minimap_flag[hivenumber], image('ntf_modular/icons/cmss13/map_blips.dmi', null, "marker_node", MINIMAP_BLIPS_LAYER))

/obj/alien/resin/marker/Destroy()
	var/datum/atom_hud/xeno_tactical/tactical_hud = GLOB.huds[DATA_HUD_XENO_TACTICAL]
	tactical_hud.remove_from_hud(src)
	SSminimaps.remove_marker(src)
	return ..()

/obj/alien/resin/marker/examine(mob/user)
	. = ..()
	if((isxeno(user) && issamexenohive(user)) || isobserver(user))
		. += span_xenonotice("[get_mark_meanings()[meaning]][creator_name ? " Left by [creator_name]." : ""]")

/// Whether this is something of a hive that other hives shouldn't see on their tactical HUD
/proc/is_hidden_hive_mark(atom/mark, mob/viewer)
	if(!isxeno(viewer) || !(istype(mark, /obj/alien/resin/marker) || istype(mark, /obj/alien/resin/design)))
		return FALSE
	var/obj/alien/resin/hive_mark = mark
	return hive_mark.hivenumber != viewer.get_xeno_hivenumber()

/datum/atom_hud/xeno_tactical/add_to_single_hud(mob/M, atom/A)
	if(is_hidden_hive_mark(A, M))
		return
	return ..()

/// Somebody who changes hives sees the new hive's marks, and no longer the old one's
/mob/living/carbon/xenomorph/add_to_hive(datum/hive_status/HS, force = FALSE, prevent_ruler = FALSE)
	. = ..()
	if(!client)
		return
	var/datum/atom_hud/xeno_tactical/tactical_hud = GLOB.huds[DATA_HUD_XENO_TACTICAL]
	if(!tactical_hud.hudusers[src])
		return
	for(var/obj/alien/resin/mark in tactical_hud.hudatoms)
		tactical_hud.remove_from_single_hud(src, mark)
		tactical_hud.add_to_single_hud(src, mark)

/// Meanings as icon state = what it says
/proc/get_mark_meanings()
	var/static/list/meanings = list(
		"rally" = "Group up here!",
		"attack" = "Attack the enemy here!",
		"defend" = "Defend the hive here!",
		"hold" = "Hold this area!",
		"ambush" = "Ambush the enemy here!",
		"danger" = "Caution, danger here!",
		"aide" = "Aid here!",
		"hosts" = "Hosts here!",
		"nest" = "Nest enemies here!",
		"fortify" = "Fortify this area!",
		"weed" = "Need weeds here!",
	)
	return meanings

/datum/action/ability/activable/xeno/place_mark
	name = "Mark Resin"
	action_icon = 'ntf_modular/icons/cmss13/xeno_markers.dmi'
	action_icon_state = "rally"
	desc = "Leave a psychic mark on weeds that the whole hive can see. Use it on a mark of the hive to remove it."
	target_flags = ABILITY_TURF_TARGET
	use_state_flags = ABILITY_USE_LYING|ABILITY_USE_STAGGERED
	ability_cost = 25

/mob/living/carbon/xenomorph
	/// Weakrefs to the marks we have left, oldest first
	var/list/datum/weakref/resin_marks

/datum/action/ability/activable/xeno/place_mark/use_ability(atom/A)
	var/turf/target_turf = get_turf(A)
	if(!target_turf || (!xeno_owner.is_on_ovipositor() && (get_dist(xeno_owner, target_turf) > 7 || !line_of_sight(xeno_owner, target_turf))))
		xeno_owner.balloon_alert(xeno_owner, "can't reach")
		return fail_activate()
	var/hivenumber = xeno_owner.get_xeno_hivenumber()
	var/obj/alien/resin/marker/old_mark = locate() in target_turf
	if(old_mark)
		if(old_mark.hivenumber == hivenumber)
			target_turf.balloon_alert(xeno_owner, "removed")
			qdel(old_mark)
		return fail_activate()
	var/obj/alien/weeds/weed = locate() in target_turf
	if(weed?.hivenumber != hivenumber || target_turf.density)
		target_turf.balloon_alert(xeno_owner, "needs our weeds")
		return fail_activate()
	var/list/options = list()
	var/list/meanings_by_text = list()
	for(var/meaning in get_mark_meanings())
		var/text = get_mark_meanings()[meaning]
		options[text] = image('ntf_modular/icons/cmss13/xeno_markers.dmi', meaning)
		meanings_by_text[text] = meaning
	// Around us and not the mark, which can be under the ability buttons
	var/choice = show_radial_menu(xeno_owner, xeno_owner, options, radius = 48, tooltips = TRUE)
	if(!choice || QDELETED(src) || !can_use_ability(A, TRUE, ABILITY_IGNORE_SELECTED_ABILITY) || (locate(/obj/alien/resin/marker) in target_turf))
		return fail_activate()
	place_mark(target_turf, meanings_by_text[choice])
	return succeed_activate()

/datum/action/ability/activable/xeno/place_mark/proc/place_mark(turf/target_turf, meaning)
	for(var/datum/weakref/mark_ref AS in xeno_owner.resin_marks)
		if(!mark_ref.resolve())
			LAZYREMOVE(xeno_owner.resin_marks, mark_ref)
	if(length(xeno_owner.resin_marks) >= MAX_RESIN_MARKS)
		var/datum/weakref/oldest = xeno_owner.resin_marks[1]
		LAZYREMOVE(xeno_owner.resin_marks, oldest)
		qdel(oldest.resolve())
	var/obj/alien/resin/marker/mark = new(target_turf, xeno_owner.get_xeno_hivenumber(), meaning, xeno_owner.real_name)
	LAZYADD(xeno_owner.resin_marks, WEAKREF(mark))
	xeno_message("[xeno_owner] has left a mark in [get_area(target_turf)]: [get_mark_meanings()[meaning]]", "xenonotice", 3, xeno_owner.get_xeno_hivenumber(), FALSE, mark)

#undef MAX_RESIN_MARKS
