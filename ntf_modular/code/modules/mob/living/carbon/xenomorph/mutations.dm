//*********************//
//        Shell        //
//*********************//
// hunter - lone lurker
/datum/mutation_upgrade/shell/lone_lurker
	name = "Lone Lurker"
	desc = "You will gain the ability to regenerate health, sunder and plasma off weeds as if on weeds but your benefit from pheromones is reduced to 0.7x."
	/// For the first structure, what will our phero effectiveness reduction be
	var/multiplier_initial = 0.7
	/// For each structure
	var/multiplier_per_structure = -0.2

/datum/mutation_upgrade/shell/lone_lurker/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "You will gain the ability to regenerate health, sunder and plasma off weeds as if on weeds but your benefit from pheromones is reduced to 0.7x"

/datum/mutation_upgrade/shell/lone_lurker/on_mutation_enabled()
	. = ..()
	xenomorph_owner.phero_efficency_mult *= 0.7
	xenomorph_owner.weedless_regen = TRUE

/datum/mutation_upgrade/shell/lone_lurker/on_mutation_disabled()
	. = ..()
	xenomorph_owner.phero_efficency_mult = initial(xenomorph_owner.phero_efficency_mult)
	xenomorph_owner.weedless_regen = initial(xenomorph_owner.weedless_regen)

/datum/mutation_upgrade/shell/lone_lurker/proc/get_multiplier(structure_count, include_initial = TRUE)
	return (include_initial ? multiplier_initial : 0) + (multiplier_per_structure * structure_count)


//*********************//
//         Spur        //
//*********************//

//hunter - execution
/datum/mutation_upgrade/spur/ambush/assassin
	name = "Execution"
	desc = "Phase Out's duration is decreased by 3 seconds. Your next sneak attack has an additional 15/22.5/30 AP."

/datum/mutation_upgrade/spur/ambush/assassin/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return  "Phase Out's duration is decreased by 3 seconds. Your next sneak attack has an additional 22.5 AP."

//hunter - leaper
/datum/mutation_upgrade/spur/maul/assassin
	name = "Leaper"
	desc = "Lunge's cooldown is set to 60/50/40% of its original value."

//*********************//
//         Veil        //
//*********************//
//hunter death trail
/datum/mutation_upgrade/veil/death_trail
	name = "Death Trail"
	desc = "The duration of your Death Mark increases by 1.75x/ and bonus sneak attack damage of it is increased by 1.75x"

/datum/mutation_upgrade/veil/death_trail/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "he duration of your Death Mark increases by 1.75x and bonus sneak attack damage of it is increased by 1.75x"

/datum/mutation_upgrade/veil/death_trail/on_mutation_enabled()
	. = ..()
	var/datum/action/ability/activable/xeno/hunter_mark/assassin/dm_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/hunter_mark/assassin]
	if(!dm_ability)
		return
	dm_ability.death_mark_multiplier *= 1.75
	dm_ability.death_mark_damage_multiplier *= 1.75

/datum/mutation_upgrade/veil/death_trail/on_mutation_disabled()
	. = ..()
	var/datum/action/ability/activable/xeno/hunter_mark/assassin/dm_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/hunter_mark/assassin]
	if(!dm_ability)
		return
	dm_ability.death_mark_multiplier = initial(dm_ability.death_mark_multiplier)
	dm_ability.death_mark_damage_multiplier = initial(dm_ability.death_mark_damage_multiplier)

//hunter - lights out
/datum/mutation_upgrade/veil/lights_out
	name = "Lights Out"
	desc = "Your Death Mark causes lights within 5 tiles of your target to shut down for 1/3 of it's duration."

/datum/mutation_upgrade/veil/lights_out/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "Your Death Mark causes lights within 5 tiles of your target to shut down for 1/3 of it's duration."

/datum/mutation_upgrade/veil/lights_out/on_mutation_enabled()
	. = ..()
	var/datum/action/ability/activable/xeno/hunter_mark/assassin/dm_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/hunter_mark/assassin]
	if(!dm_ability)
		return
	dm_ability.turn_off_lights = TRUE

/datum/mutation_upgrade/veil/lights_out/on_mutation_disabled()
	. = ..()
	var/datum/action/ability/activable/xeno/hunter_mark/assassin/dm_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/hunter_mark/assassin]
	if(!dm_ability)
		return
	dm_ability.turn_off_lights = FALSE


//behemoth - cannonballs
//literally avalanche
/datum/mutation_upgrade/veil/cannonballs
	name = "Cannonballs"
	desc = "Earth Riser can have 2 more pillars active at a time, but its cooldown duration is doubled."

/datum/mutation_upgrade/veil/cannonballs/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "Earth Riser can have 2 more pillars active at a time, but its cooldown duration is doubled."

/datum/mutation_upgrade/veil/cannonballs/on_mutation_enabled()
	. = ..()
	var/datum/action/ability/activable/xeno/earth_riser/siege/earth_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/earth_riser/siege]
	if(!earth_ability)
		return
	var/datum/action/ability/xeno_action/primal_wrath/wrath_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	if(wrath_ability?.ability_active) // When the wrath turns off, all the changes will be applied to the non-wrath version.
		wrath_ability.earth_riser_cooldown_changed -= initial(earth_ability.cooldown_duration)
		return
	earth_ability.cooldown_duration += initial(earth_ability.cooldown_duration)
	earth_ability.maximum_pillars += 2

/datum/mutation_upgrade/veil/cannonballs/on_mutation_disabled()
	. = ..()
	var/datum/action/ability/activable/xeno/earth_riser/siege/earth_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/earth_riser/siege]
	if(!earth_ability)
		return
	var/datum/action/ability/xeno_action/primal_wrath/wrath_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	if(wrath_ability?.ability_active) // When the wrath turns off, all the changes will be applied to the non-wrath version.
		wrath_ability.earth_riser_cooldown_changed += initial(earth_ability.cooldown_duration)
		return
	earth_ability.cooldown_duration -= initial(earth_ability.cooldown_duration)
	earth_ability.maximum_pillars = initial(earth_ability.maximum_pillars)
