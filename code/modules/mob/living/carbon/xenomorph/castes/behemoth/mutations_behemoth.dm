//*********************//
//        Shell        //
//*********************//
/datum/mutation_upgrade/shell/rocky_layers
	name = "Rocky Layers"
	desc = "When your health is 50% or lower, gain 20 hard armor."
	/// The percentage of maximum health to reach in order to activate this.
	var/max_health_percentage_threshold = 0.5
	/// The attached hard armor, if any.
	var/datum/armor/attached_armor

/datum/mutation_upgrade/shell/rocky_layers/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "When your health is 50% or lower, gain 20 hard armor."

/datum/mutation_upgrade/shell/rocky_layers/on_mutation_enabled()
	RegisterSignal(xenomorph_owner, COMSIG_LIVING_UPDATE_HEALTH, PROC_REF(on_update_health))
	if(xenomorph_owner.health <= (xenomorph_owner.maxHealth * max_health_percentage_threshold))
		toggle()
	return ..()

/datum/mutation_upgrade/shell/rocky_layers/on_mutation_disabled()
	UnregisterSignal(xenomorph_owner, COMSIG_LIVING_UPDATE_HEALTH)
	if(attached_armor)
		toggle()
	return ..()

/// Gives or removes the hard armor.
/datum/mutation_upgrade/shell/rocky_layers/proc/toggle()
	if(!attached_armor)
		var/armor_amount = 20
		attached_armor = getArmor(armor_amount, armor_amount, armor_amount, armor_amount, armor_amount, armor_amount, armor_amount, armor_amount)
		xenomorph_owner.hard_armor = xenomorph_owner.hard_armor.attachArmor(attached_armor)
		return
	xenomorph_owner.hard_armor = xenomorph_owner.hard_armor.detachArmor(attached_armor)
	attached_armor = null

/// If their health is negative, activate it if possible. If it is full, let them activate it next time.
/datum/mutation_upgrade/shell/rocky_layers/proc/on_update_health(datum/source)
	SIGNAL_HANDLER
	var/health = (xenomorph_owner.status_flags & GODMODE) ? xenomorph_owner.maxHealth : (xenomorph_owner.maxHealth - xenomorph_owner.getFireLoss() - xenomorph_owner.getBruteLoss())
	if(health <= xenomorph_owner.get_death_threshold())
		return
	var/meets_threshold = (xenomorph_owner.health <= (xenomorph_owner.maxHealth * max_health_percentage_threshold))
	if((meets_threshold && !attached_armor) || (!meets_threshold && attached_armor))
		toggle()


//*********************//
//         Spur        //
//*********************//
/datum/mutation_upgrade/spur/refined_palate
	name = "Refined Palate"
	desc = "Your slashes deal double damage to barricades."

/datum/mutation_upgrade/spur/refined_palate/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "Your slashes deal double damage to barricades."

/datum/mutation_upgrade/spur/refined_palate/on_mutation_enabled()
	RegisterSignal(xenomorph_owner, COMSIG_XENOMORPH_ATTACK_OBJ, PROC_REF(on_attack_obj))
	return ..()

/datum/mutation_upgrade/spur/refined_palate/on_mutation_disabled()
	UnregisterSignal(xenomorph_owner, COMSIG_XENOMORPH_ATTACK_OBJ)
	return ..()

/// Deals a variable amount of damage to barricades.
/datum/mutation_upgrade/spur/refined_palate/proc/on_attack_obj(mob/living/carbon/xenomorph/source, obj/target)
	SIGNAL_HANDLER
	if(!(target.resistance_flags & XENO_DAMAGEABLE) || !isbarricade(target))
		return
	target.take_damage(xenomorph_owner.xeno_caste.melee_damage * xenomorph_owner.xeno_melee_damage_modifier * 2, xenomorph_owner.xeno_caste.melee_damage_type, xenomorph_owner.xeno_caste.melee_damage_armor)
	playsound(xenomorph_owner, 'sound/items/eatfood.ogg', 9, 1) // Nom nom nom!


//*********************//
//         Veil        //
//*********************//
/datum/mutation_upgrade/veil/avalanche
	name = "Avalanche"
	desc = "Earth Riser can have 2 more pillars active at a time, but its cooldown duration is doubled."

/datum/mutation_upgrade/veil/avalanche/get_desc_for_alert(new_amount)
	if(!new_amount)
		return ..()
	return "Earth Riser can have 2 more pillars active at a time, but its cooldown duration is doubled."

/datum/mutation_upgrade/veil/avalanche/on_mutation_enabled()
	. = ..()
	var/datum/action/ability/activable/xeno/earth_riser/earth_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/earth_riser]
	if(!earth_ability)
		return
	earth_ability.maximum_pillars += 2
	var/datum/action/ability/xeno_action/primal_wrath/wrath_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	if(wrath_ability?.ability_active) // When the wrath turns off, all the changes will be applied to the non-wrath version.
		wrath_ability.earth_riser_cooldown_changed -= initial(earth_ability.cooldown_duration)
		return
	earth_ability.cooldown_duration += initial(earth_ability.cooldown_duration)

/datum/mutation_upgrade/veil/avalanche/on_mutation_disabled()
	. = ..()
	var/datum/action/ability/activable/xeno/earth_riser/earth_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/earth_riser]
	if(!earth_ability)
		return
	earth_ability.maximum_pillars = initial(earth_ability.maximum_pillars)
	var/datum/action/ability/xeno_action/primal_wrath/wrath_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/primal_wrath]
	if(wrath_ability?.ability_active) // When the wrath turns off, all the changes will be applied to the non-wrath version.
		wrath_ability.earth_riser_cooldown_changed += initial(earth_ability.cooldown_duration)
		return
	earth_ability.cooldown_duration -= initial(earth_ability.cooldown_duration)
