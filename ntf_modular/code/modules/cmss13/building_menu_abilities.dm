// Some things used to have a button each on the action bar. They are in the building menu instead.
// The abilities are still there, so their keybinds, costs, cooldowns and mutations work as before.

/// What the building menu makes on the spot, and the ability that does it. A proc, as castes need it before all globals are there.
/proc/get_building_menu_abilities()
	var/static/list/abilities = list(
		/obj/structure/xeno/resin_jelly_pod = /datum/action/ability/xeno_action/place_jelly_pod,
		/obj/item/reagent_containers/food/snacks/nutrient_jelly = /datum/action/ability/xeno_action/create_edible_jelly,
		/obj/structure/xeno/acidwell = /datum/action/ability/xeno_action/place_acidwell,
		/obj/structure/xeno/acidwell/neuro = /datum/action/ability/xeno_action/place_acidwell,
		/obj/structure/xeno/resin_stew_pod = /datum/action/ability/xeno_action/place_stew_pod,
	)
	return abilities

/datum/action/ability/xeno_action/place_jelly_pod
	hidden = TRUE

/datum/action/ability/xeno_action/create_edible_jelly
	hidden = TRUE

/datum/action/ability/xeno_action/place_acidwell
	hidden = TRUE

/datum/action/ability/xeno_action/place_stew_pod
	hidden = TRUE

/// Opens the building menu, for castes that have something in it but can't secrete resin
/datum/action/ability/xeno_action/open_building_menu
	name = "Building Menu"
	action_icon_state = RESIN_WALL
	action_icon = 'icons/Xeno/actions/construction.dmi'
	desc = "Make jelly, or anything else our caste can build."
	use_state_flags = ABILITY_USE_LYING|ABILITY_USE_BUCKLED|ABILITY_USE_STAGGERED

/datum/action/ability/xeno_action/open_building_menu/action_activate()
	xeno_owner.open_building_menu()

/mob/living/carbon/xenomorph/proc/open_building_menu()
	if(!building_menu)
		building_menu = new(src)
	building_menu.ui_interact(src)

/datum/xeno_caste/New()
	. = ..()
	if(!islist(actions))
		return
	var/list/on_the_spot = get_building_menu_abilities()
	var/needs_button = FALSE
	for(var/action_type in actions)
		if(ispath(action_type, /datum/action/ability/activable/xeno/secrete_resin))
			return // That button opens the menu already.
		for(var/structure_type in on_the_spot)
			if(action_type == on_the_spot[structure_type])
				needs_button = TRUE
	if(needs_button)
		actions += /datum/action/ability/xeno_action/open_building_menu
