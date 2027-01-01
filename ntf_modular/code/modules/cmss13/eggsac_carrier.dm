// A Carrier strain that gives up facehuggers and traps to make and plant eggs.
// Ported from CM-SS13's strains/castes/carrier/eggsac.dm (AGPL v3). There its eggs are fragile away from the hive's own weeds.
// We have one kind of weeds, where any Carrier can already lay lasting eggs, so here they last as well.

/// What an egg costs in total and how long it takes, close to our Carrier's Lay Egg
#define EGGSAC_EGG_COST 200
#define EGGSAC_EGG_TIME 20

/mob/living/carbon/xenomorph/carrier/eggsac
	caste_base_type = /datum/xeno_caste/carrier/eggsac
	eggs_max = 12
	/// How many tiles away we can plant eggs
	var/egg_planting_range = 2
	/// Planted eggs have this many times the normal integrity
	var/planted_egg_toughness = 1

/mob/living/carbon/xenomorph/carrier/eggsac/get_egg_planting_range()
	return egg_planting_range

/mob/living/carbon/xenomorph/carrier/eggsac/on_egg_planted(obj/alien/egg/hugger/new_egg)
	if(planted_egg_toughness != 1)
		new_egg.modify_max_integrity(new_egg.max_integrity * planted_egg_toughness)

/mob/living/carbon/xenomorph/carrier/eggsac/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat != CONSCIOUS || notransform)
		return
	var/datum/action/ability/xeno_action/generate_eggs/egg_ability = actions_by_path[/datum/action/ability/xeno_action/generate_eggs]
	egg_ability?.grow_egg(seconds_per_tick)

/datum/xeno_caste/carrier/eggsac
	caste_type_path = /mob/living/carbon/xenomorph/carrier/eggsac
	upgrade_name = ""
	caste_name = "Eggsac Carrier"
	display_name = "Eggsac Carrier"
	upgrade = XENO_UPGRADE_BASETYPE
	caste_desc = "A carrier of eggs. It makes them out of its plasma."

	// Carries eggs instead of huggers
	huggers_max = 0

	// As strong as a Praetorian's
	aura_strength = 4.5

	actions = list(
		/datum/action/ability/xeno_action/xeno_resting,
		/datum/action/ability/xeno_action/psychic_influence,
		/datum/action/ability/xeno_action/watch_xeno,
		/datum/action/ability/activable/xeno/psydrain,
		/datum/action/ability/activable/xeno/devour,
		/datum/action/ability/activable/xeno/cocoon,
		/datum/action/ability/activable/xeno/plant_weeds,
		/datum/action/ability/activable/xeno/tail_stab,
		/datum/action/ability/activable/xeno/call_younger,
		/datum/action/ability/activable/xeno/larval_growth_sting,
		/datum/action/ability/xeno_action/generate_eggs,
		/datum/action/ability/xeno_action/pheromones,
		/datum/action/ability/xeno_action/pheromones/emit_recovery,
		/datum/action/ability/xeno_action/pheromones/emit_warding,
		/datum/action/ability/xeno_action/pheromones/emit_frenzy,
		/datum/action/ability/xeno_action/create_edible_jelly,
		/datum/action/ability/xeno_action/place_stew_pod,
	)

	mutations = list(
		/datum/mutation_upgrade/shell/thick_eggs,
		/datum/mutation_upgrade/spur/long_ovipositor,
		/datum/mutation_upgrade/veil/fertile_sac,
	)

/datum/xeno_caste/carrier/eggsac/normal
	upgrade = XENO_UPGRADE_NORMAL

/datum/xeno_caste/carrier/eggsac/primordial
	upgrade_name = "Primordial"
	caste_desc = "Its swollen back never stops moving. There are far too many eggs in there."
	upgrade = XENO_UPGRADE_PRIMO
	primordial_message = "An egg is always an adventure. We will fill this world with them."

	actions = list(
		/datum/action/ability/xeno_action/xeno_resting,
		/datum/action/ability/xeno_action/psychic_influence,
		/datum/action/ability/xeno_action/watch_xeno,
		/datum/action/ability/activable/xeno/psydrain,
		/datum/action/ability/activable/xeno/devour,
		/datum/action/ability/activable/xeno/cocoon,
		/datum/action/ability/activable/xeno/plant_weeds,
		/datum/action/ability/activable/xeno/tail_stab,
		/datum/action/ability/activable/xeno/call_younger,
		/datum/action/ability/activable/xeno/larval_growth_sting,
		/datum/action/ability/xeno_action/generate_eggs,
		/datum/action/ability/xeno_action/pheromones,
		/datum/action/ability/xeno_action/pheromones/emit_recovery,
		/datum/action/ability/xeno_action/pheromones/emit_warding,
		/datum/action/ability/xeno_action/pheromones/emit_frenzy,
		/datum/action/ability/xeno_action/build_hugger_turret,
		/datum/action/ability/xeno_action/create_edible_jelly,
		/datum/action/ability/xeno_action/place_stew_pod,
	)

/// The castes are shared by every mode and may have been filled before this one was picked
/datum/game_mode/infestation/nuclear_war/pre_setup()
	GLOB.strain_list[/datum/xeno_caste/carrier] -= /datum/xeno_caste/carrier/eggsac
	for(var/caste_type in list(/datum/xeno_caste/carrier, /datum/xeno_caste/carrier/eggsac))
		for(var/upgrade in GLOB.xeno_caste_datums[caste_type])
			var/datum/xeno_caste/caste = GLOB.xeno_caste_datums[caste_type][upgrade]
			caste?.actions -= /datum/action/ability/activable/xeno/use_egg
	return ..()

// ***************************************
// *********** Generate eggs
// ***************************************
/datum/action/ability/xeno_action/generate_eggs
	name = "Generate Eggs"
	action_icon = 'ntf_modular/icons/cmss13/eggs.dmi'
	action_icon_state = "lay_egg"
	desc = "Start or stop turning plasma into eggs on our back. An egg takes 20 seconds and 200 plasma. It waits while we're full or out of plasma."
	action_type = ACTION_TOGGLE
	use_state_flags = ABILITY_USE_LYING|ABILITY_USE_BUSY
	keybinding_signals = list(
		KEYBINDING_NORMAL = COMSIG_XENOABILITY_GENERATE_EGGS,
	)
	var/generating = FALSE
	/// How much of the next egg is done, from 0 to 1
	var/egg_progress = 0
	/// Eggs grow this many times as fast, for the same plasma each
	var/speed_multiplier = 1

/datum/action/ability/xeno_action/generate_eggs/action_activate()
	generating = !generating
	set_toggle(generating)
	xeno_owner.balloon_alert(xeno_owner, generating ? "forming eggs" : "stopped forming eggs")
	return succeed_activate()

/datum/action/ability/xeno_action/generate_eggs/proc/grow_egg(seconds_per_tick)
	var/mob/living/carbon/xenomorph/carrier/carrier = owner
	if(!generating || !istype(carrier) || carrier.eggs >= carrier.eggs_max)
		return
	var/growth = min(seconds_per_tick * speed_multiplier / EGGSAC_EGG_TIME, 1 - egg_progress)
	if(carrier.plasma_stored < growth * EGGSAC_EGG_COST)
		return
	carrier.use_plasma(growth * EGGSAC_EGG_COST)
	egg_progress += growth
	if(egg_progress < 0.999)
		return
	egg_progress = 0
	carrier.set_eggs(carrier.eggs + 1)
	to_chat(carrier, span_xenonotice("We generate an egg. Now sheltering: [carrier.eggs] / [carrier.eggs_max]."))

// ***************************************
// *********** Mutations
// ***************************************
/datum/mutation_upgrade/shell/thick_eggs
	name = "Thick Eggs"
	desc = "Eggs you plant have twice the health."

/datum/mutation_upgrade/shell/thick_eggs/on_mutation_enabled()
	var/mob/living/carbon/xenomorph/carrier/eggsac/carrier = xenomorph_owner
	carrier.planted_egg_toughness += 1
	return ..()

/datum/mutation_upgrade/shell/thick_eggs/on_mutation_disabled()
	var/mob/living/carbon/xenomorph/carrier/eggsac/carrier = xenomorph_owner
	carrier.planted_egg_toughness -= 1
	return ..()

/datum/mutation_upgrade/spur/long_ovipositor
	name = "Long Ovipositor"
	desc = "You can plant eggs up to 4 tiles away."
	/// Added to how far the owner can plant
	var/extra_range = 2

/datum/mutation_upgrade/spur/long_ovipositor/on_mutation_enabled()
	var/mob/living/carbon/xenomorph/carrier/eggsac/carrier = xenomorph_owner
	carrier.egg_planting_range += extra_range
	return ..()

/datum/mutation_upgrade/spur/long_ovipositor/on_mutation_disabled()
	var/mob/living/carbon/xenomorph/carrier/eggsac/carrier = xenomorph_owner
	carrier.egg_planting_range -= extra_range
	return ..()

/datum/mutation_upgrade/veil/fertile_sac
	name = "Fertile Sac"
	desc = "Generate Eggs takes 30% less time for the same plasma."
	/// Added to how fast eggs grow
	var/extra_speed = 0.43

/datum/mutation_upgrade/veil/fertile_sac/on_mutation_enabled()
	var/datum/action/ability/xeno_action/generate_eggs/egg_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/generate_eggs]
	egg_ability?.speed_multiplier += extra_speed
	return ..()

/datum/mutation_upgrade/veil/fertile_sac/on_mutation_disabled()
	var/datum/action/ability/xeno_action/generate_eggs/egg_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/generate_eggs]
	egg_ability?.speed_multiplier -= extra_speed
	return ..()

#undef EGGSAC_EGG_COST
#undef EGGSAC_EGG_TIME
