/**
 * The building menu: everything a xeno can build, grow or plant, in one window instead of a wheel.
 * The pictures are the real icons of what gets built.
 */
/datum/building_menu
	var/mob/living/carbon/xenomorph/builder

/datum/building_menu/New(mob/living/carbon/xenomorph/new_builder)
	builder = new_builder

/datum/building_menu/Destroy(force)
	builder = null
	return ..()

/mob/living/carbon/xenomorph
	var/datum/building_menu/building_menu

/mob/living/carbon/xenomorph/Destroy()
	QDEL_NULL(building_menu)
	return ..()

/datum/action/ability/activable/xeno/secrete_resin/proc/open_building_menu()
	xeno_owner.open_building_menu()

/datum/building_menu/ui_state(mob/user)
	return GLOB.always_state

/datum/building_menu/ui_status(mob/user, datum/ui_state/state)
	if(user != builder || builder.stat == DEAD)
		return UI_CLOSE
	return builder.stat == CONSCIOUS ? UI_INTERACTIVE : UI_UPDATE

/datum/building_menu/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "BuildingMenu", "Building")
		ui.open()

/datum/building_menu/proc/get_plant_ability()
	return locate(/datum/action/ability/activable/xeno/plant_weeds) in builder.actions

/datum/building_menu/proc/get_sow_ability()
	return locate(/datum/action/ability/xeno_action/sow) in builder.actions

/// The ability that places this on the spot, if they have it
/datum/building_menu/proc/get_placing_ability(structure_type)
	var/ability_type = get_building_menu_abilities()[structure_type]
	return ability_type && builder.actions_by_path[ability_type]

/datum/building_menu/proc/get_design_ability()
	return builder.actions_by_path[/datum/action/ability/activable/xeno/place_design]

/// Which heading a structure is under
/datum/building_menu/proc/get_group(structure_type)
	if(ispath(structure_type, /turf) || ispath(structure_type, /obj/structure/xeno/movable_wall))
		return "Walls"
	if(ispath(structure_type, /obj/alien/resin/spike) || ispath(structure_type, /obj/structure/xeno/acid_pillar) || ispath(structure_type, /obj/structure/xeno/shield_pillar) || ispath(structure_type, /obj/item/explosive))
		return "Defences"
	return "Doors, floors and more"

/// One tile of the menu
/datum/building_menu/proc/make_entry(action, atom/entry_type, group, cost, selected, name = entry_type::name)
	return list(
		"action" = action,
		"type" = "[entry_type]",
		"group" = group,
		"name" = capitalize(name),
		"desc" = entry_type::desc,
		"icon" = get_building_icon(entry_type),
		"cost" = cost,
		"selected" = selected,
	)

/// What something looks like, ready for the window
/proc/get_building_icon(atom/entry_type)
	var/static/list/icons = list()
	if(!icons[entry_type])
		var/list/look = get_resin_look(entry_type)
		var/icon/picture = icon(look[1], look[2], SOUTH, 1)
		if(look[3])
			picture.Blend(look[3], ICON_MULTIPLY)
		icons[entry_type] = icon2base64(picture)
	return icons[entry_type]

/datum/building_menu/ui_static_data(mob/user)
	var/list/entries = list()
	var/datum/action/ability/activable/xeno/secrete_resin/resin = builder.get_resin_ability()
	if(resin)
		for(var/structure_type in resin.buildable_structures)
			entries += list(make_entry("structure", structure_type, get_group(structure_type), initial(resin.ability_cost) + GLOB.xeno_resin_costs[structure_type], FALSE))
	for(var/structure_type in get_building_menu_abilities())
		var/datum/action/ability/placing = get_placing_ability(structure_type)
		if(placing)
			entries += list(make_entry("place", structure_type, "On the spot", placing.ability_cost, FALSE))
	var/datum/action/ability/xeno_action/sow/sowing = get_sow_ability()
	if(sowing)
		for(var/plant_type in GLOB.plant_type_list)
			entries += list(make_entry("plant", plant_type, "Plants", sowing.ability_cost, FALSE))
	if(get_design_ability())
		for(var/obj/alien/resin/design/node_type AS in list(/obj/alien/resin/design/speed_node, /obj/alien/resin/design/cost_node))
			entries += list(make_entry("node", node_type, "Helper nodes", node_type::plasma_cost, FALSE))
	return list("entries" = entries)

/datum/building_menu/ui_data(mob/user)
	. = list()
	var/datum/action/ability/activable/xeno/plant_weeds/planting = get_plant_ability()
	var/datum/action/ability/activable/xeno/place_design/designing = get_design_ability()
	.["picked"] = list(
		"structure" = builder.get_resin_ability() ? "[builder.selected_resin]" : null,
		"plant" = "[builder.selected_plant]",
		"node" = designing ? "[designing.selected_design]" : null,
	)
	.["plasma"] = round(builder.plasma_stored)
	.["plasma_max"] = builder.xeno_caste.plasma_max
	.["marks"] = length(builder.design_nodes)
	.["uses_marks"] = is_cm_hive_allowed()
	.["builds_marks_nearby"] = builder.builds_marks_nearby
	.["auto_weeding"] = planting ? planting.auto_weeding : null

/datum/building_menu/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(. || ui.user != builder)
		return
	var/picked = text2path(params["type"])
	switch(action)
		if("structure")
			var/datum/action/ability/activable/xeno/secrete_resin/resin = builder.get_resin_ability()
			if(!resin || !(picked in resin.buildable_structures))
				return
			resin.set_resin_type(picked)
			ready_ability(resin)
			return TRUE
		if("place")
			var/datum/action/ability/placing = get_placing_ability(picked)
			if(!placing)
				return
			if(istype(placing, /datum/action/ability/xeno_action/place_acidwell))
				var/datum/action/ability/xeno_action/place_acidwell/well_ability = placing
				well_ability.well_type = picked
			if(placing.can_use_action())
				INVOKE_ASYNC(placing, TYPE_PROC_REF(/datum/action, action_activate))
			return TRUE
		if("plant")
			var/datum/action/ability/xeno_action/sow/sowing = get_sow_ability()
			if(!sowing || !(picked in GLOB.plant_type_list))
				return
			builder.selected_plant = picked
			sowing.update_button_icon()
			var/atom/plant = picked
			builder.balloon_alert(builder, lowertext(plant::name))
			return TRUE
		if("node")
			var/datum/action/ability/activable/xeno/place_design/designing = get_design_ability()
			if(!designing || !(picked in list(/obj/alien/resin/design/speed_node, /obj/alien/resin/design/cost_node)))
				return
			designing.set_design(picked)
			ready_ability(designing)
			return TRUE
		if("toggle_nearby")
			builder.builds_marks_nearby = !builder.builds_marks_nearby
			if(builder.builds_marks_nearby)
				var/datum/action/ability/activable/xeno/secrete_resin/resin = builder.get_resin_ability()
				resin?.queue_work(1)
			return TRUE
		if("toggle_weeding")
			var/datum/action/ability/activable/xeno/plant_weeds/planting = get_plant_ability()
			if(!planting)
				return
			planting.toggle_auto_weeding()
			planting.update_button_icon()
			return TRUE

/// Selects the ability that places what was just picked, so the next click uses it
/datum/building_menu/proc/ready_ability(datum/action/ability/activable/ability)
	if(builder.selected_ability == ability || !ability.can_use_action(TRUE, NONE, TRUE))
		return
	builder.selected_ability?.deselect()
	ability.select()
