/// CM-SS13's resin structures, as type = list(menu name, icon, icon state, plasma cost). Costs are CM's, scaled to what our own walls cost.
GLOBAL_LIST_INIT(cm_resin_structures, list(
	/obj/alien/resin/sticky/fast = list("fast resin", 'ntf_modular/icons/cmss13/effects.dmi', "buildnode_fast", 10),
	/obj/alien/resin/spike = list("resin spike", 'ntf_modular/icons/cmss13/effects.dmi', "buildnode_spike", 75),
	/turf/closed/wall/resin/reflective = list("reflective wall", 'ntf_modular/icons/cmss13/effects.dmi', "buildnode_wall_reflective", 110),
	/obj/structure/xeno/movable_wall = list("shifting wall", 'ntf_modular/icons/cmss13/joined_resin.dmi', "resin-0", 110),
	/obj/structure/xeno/movable_wall/membrane = list("shifting membrane", 'ntf_modular/icons/cmss13/joined_membrane.dmi', "membrane-0", 110),
	/obj/structure/xeno/acid_pillar = list("acid pillar", 'ntf_modular/icons/cmss13/pillars.dmi', "acid_pillar_idle", 200),
	/obj/structure/xeno/shield_pillar = list("shield pillar", 'ntf_modular/icons/cmss13/effects.dmi', "buildnode_pillar", 200),
	/obj/item/explosive/grenade/sticky/xeno/acid/alien = list("acid grenade", 'ntf_modular/icons/cmss13/grenade.dmi', "neuro_nade", 400),
))

/// Puts CM-SS13's resin structures in the Secrete Resin menu, after our own
/datum/action/ability/activable/xeno/secrete_resin/New(Target)
	. = ..()
	if(!is_cm_hive_allowed())
		return
	var/static/listed = FALSE
	if(!listed)
		listed = TRUE
		for(var/path in GLOB.cm_resin_structures)
			var/list/info = GLOB.cm_resin_structures[path]
			GLOB.resin_images_list[info[1]] = image(info[2], icon_state = info[3])
			GLOB.xeno_resin_keys[path] = info[1]
			GLOB.xeno_resin_costs[path] = info[4]
	buildable_structures = buildable_structures.Copy()
	for(var/path in GLOB.cm_resin_structures)
		buildable_structures += path

/// The menu goes by position, so our list has to be in the same order as the menu's
/datum/action/ability/activable/xeno/secrete_resin/proc/sort_buildable_structures()
	var/list/sorted = list()
	for(var/menu_name in GLOB.resin_images_list)
		for(var/path in buildable_structures)
			if(GLOB.xeno_resin_keys[path] == menu_name)
				sorted += path
				break
	buildable_structures = sorted | buildable_structures
	if(!is_cm_hive_allowed())
		buildable_structures -= GLOB.cm_resin_structures

// Not in New(), as other modules add theirs there after us
/datum/action/ability/activable/xeno/secrete_resin/give_action(mob/living/L)
	sort_buildable_structures()
	return ..()

/// Again, for xenos who were there before the mode was picked
/datum/action/ability/activable/xeno/secrete_resin/action_activate()
	sort_buildable_structures()
	return ..()

/datum/action/ability/activable/xeno/secrete_resin/can_build_here(turf/T, silent = FALSE)
	. = ..()
	if(!.)
		return
	if(!is_cm_hive_allowed() && (get_build_type() in GLOB.cm_resin_structures))
		return FALSE
	if(xeno_owner.can_sustain_structure(get_build_type()))
		return
	if(!silent)
		owner.balloon_alert(owner, "can't sustain more of those")
	return FALSE

/// Whether we may have one more of this resin structure
/mob/living/carbon/xenomorph/proc/can_sustain_structure(structure_type)
	// As in CM, one xeno keeps only so many of these.
	var/static/list/limits = list(
		/obj/alien/resin/spike = 15,
		/turf/closed/wall/resin/reflective = 5,
		/obj/structure/xeno/movable_wall = 7,
		/obj/structure/xeno/movable_wall/membrane = 7,
		/obj/structure/xeno/acid_pillar = 1,
		/obj/structure/xeno/shield_pillar = 1,
		/obj/item/explosive/grenade/sticky/xeno/acid/alien = 1,
	)
	var/limit = limits[structure_type]
	if(!limit)
		return TRUE
	var/amount = 0
	for(var/datum/weakref/built_ref AS in limited_structures)
		var/atom/built = built_ref.resolve()
		if(!built || QDELETED(built))
			LAZYREMOVE(limited_structures, built_ref)
			continue
		if(built.type == structure_type)
			amount++
	return amount < limit

/// Makes what we just built here count towards our limit
/mob/living/carbon/xenomorph/proc/remember_structure(turf/built_on, structure_type)
	var/atom/built = ispath(structure_type, /turf) ? built_on : locate(structure_type) in built_on
	if(built?.type == structure_type)
		LAZYADD(limited_structures, WEAKREF(built))

/mob/living/carbon/xenomorph
	/// Weakrefs to what we built that has a limit
	var/list/datum/weakref/limited_structures

/// What we sustain comes along to the new body, or evolving would allow another full set
/mob/living/carbon/xenomorph/finish_evolve(new_mob_type)
	var/list/old_structures = limited_structures?.Copy()
	var/list/old_marks = resin_marks?.Copy()
	var/list/old_nodes = design_nodes?.Copy()
	. = ..()
	var/mob/living/carbon/xenomorph/new_xeno = .
	if(!istype(new_xeno) || QDELETED(new_xeno))
		return
	new_xeno.limited_structures = old_structures
	new_xeno.resin_marks = old_marks
	for(var/obj/alien/resin/design/node AS in old_nodes)
		if(!QDELETED(node))
			node.set_designer(new_xeno)

/datum/action/ability/activable/xeno/secrete_resin/get_wait()
	. = ..()
	switch(get_build_type())
		if(/obj/structure/xeno/acid_pillar, /obj/structure/xeno/shield_pillar)
			return . * 6
		if(/obj/item/explosive/grenade/sticky/xeno/acid/alien)
			return . * 3
		if(/obj/alien/resin/sticky/fast)
			return . * 0.5

/datum/action/ability/activable/xeno/secrete_resin/build_resin(turf/T, weed_flags = WEED_REQUIRES_LOS | WEED_TAKES_TIME | WEED_USES_PLASMA | WEED_NOTIFY, sound = SFX_ALIEN_RESIN_BUILD, silent = FALSE)
	var/built_type = get_build_type()
	. = ..()
	if(.)
		xeno_owner?.remember_structure(T, built_type)
