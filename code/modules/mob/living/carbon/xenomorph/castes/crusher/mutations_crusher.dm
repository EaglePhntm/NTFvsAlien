//*********************//
//        Shell        //
//*********************//
/datum/mutation_upgrade/shell/tough_rock
	name = "Tough Rock"
	desc = "After not moving for 1 second, gain 7.5 soft armor in all categories."
	/// The amount of soft armor to increase by.
	var/armor_increase = 7.5
	/// The attached armor that been given, if any.
	var/datum/armor/attached_armor
	/// Timer ID for a proc that grant the armor given when it times out.
	var/timer_id
	/// How long will be the timer be?
	var/timer_length = 1 SECONDS

/datum/mutation_upgrade/shell/tough_rock/on_mutation_enabled()
	RegisterSignal(xenomorph_owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_movement))
	if(xenomorph_owner.last_move_time < (world.time - timer_length)) // Haven't moved for a while.
		toggle()
		return
	timer_id = addtimer(CALLBACK(src, PROC_REF(toggle)), timer_length, TIMER_OVERRIDE|TIMER_UNIQUE)

/datum/mutation_upgrade/shell/tough_rock/on_mutation_disabled()
	UnregisterSignal(xenomorph_owner, list(COMSIG_MOVABLE_MOVED))
	if(attached_armor)
		toggle()
	if(timer_id)
		deltimer(timer_id)
		timer_id = null

/// Removes armor if they had it while moving. Restarts the timer.
/datum/mutation_upgrade/shell/tough_rock/proc/on_movement(datum/source, atom/old_loc, movement_dir, forced, list/old_locs)
	SIGNAL_HANDLER
	if(attached_armor)
		toggle()
	timer_id = addtimer(CALLBACK(src, PROC_REF(toggle)), timer_length, TIMER_OVERRIDE|TIMER_UNIQUE)

/// Grants or removes armor.
/datum/mutation_upgrade/shell/tough_rock/proc/toggle()
	if(attached_armor)
		xenomorph_owner.soft_armor = xenomorph_owner.soft_armor.detachArmor(attached_armor)
		attached_armor = null
		return
	if(timer_id)
		deltimer(timer_id)
		timer_id = null
	attached_armor = getArmor(armor_increase, armor_increase, armor_increase, armor_increase, armor_increase, armor_increase, armor_increase, armor_increase)
	xenomorph_owner.soft_armor = xenomorph_owner.soft_armor.attachArmor(attached_armor)

/datum/mutation_upgrade/shell/heavy_crest
	name = "Heavy Crest"
	desc = "Bullets that hit you from the front have a 50% chance to be deflected, dealing no damage and usually flying back in the shooter's general direction. Bullets with over 50 damage or 18 armor penetration are too powerful to deflect. Charging into living beings deals 20% more damage. You move slightly slower, and have 10 less soft armor against attacks from the sides and back."
	/// The chance (in percent) to deflect a bullet that hits the front.
	var/deflect_chance = 50
	/// Bullets fired with more damage than this can't be deflected. Damage lost over distance doesn't count.
	var/max_damage = 50
	/// Bullets with more armor penetration than this can't be deflected.
	var/max_penetration = 18
	/// How many degrees to either side of where the owner is facing count as the front.
	var/front_arc = 45
	/// The chance (in percent) for a deflected bullet to fly back in the shooter's general direction, rather than in a random one.
	var/return_chance = 75
	/// The most degrees that a bullet flying back can be off by.
	var/return_scatter = 20
	/// How many degrees to either side of where the owner is facing a bullet can randomly go. Over 90 would send it through the owner.
	var/random_scatter = 90
	/// The multiplier of Charge's initial damage against living beings to add to it.
	var/charge_damage_multiplier = 0.2
	/// The amount of slowdown to give.
	var/movement_speed_modifier = 0.1 // Negative = faster. Positive = slower.
	/// The amount of soft armor to lose against attacks from the sides and back.
	var/flank_armor_loss = 10

/datum/mutation_upgrade/shell/heavy_crest/on_mutation_enabled()
	RegisterSignal(xenomorph_owner, COMSIG_XENO_PROJECTILE_IMPACT, PROC_REF(on_projectile_impact))
	xenomorph_owner.flank_armor_penalty += flank_armor_loss
	xenomorph_owner.add_movespeed_modifier(MOVESPEED_ID_CRUSHER_HEAVY_CREST, TRUE, 0, NONE, TRUE, movement_speed_modifier)
	var/datum/action/ability/xeno_action/ready_charge/charge_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/ready_charge]
	if(!charge_ability)
		return
	charge_ability.crush_living_damage += initial(charge_ability.crush_living_damage) * charge_damage_multiplier

/datum/mutation_upgrade/shell/heavy_crest/on_mutation_disabled()
	UnregisterSignal(xenomorph_owner, COMSIG_XENO_PROJECTILE_IMPACT)
	xenomorph_owner.flank_armor_penalty -= flank_armor_loss
	xenomorph_owner.remove_movespeed_modifier(MOVESPEED_ID_CRUSHER_HEAVY_CREST)
	var/datum/action/ability/xeno_action/ready_charge/charge_ability = xenomorph_owner.actions_by_path[/datum/action/ability/xeno_action/ready_charge]
	if(!charge_ability)
		return
	charge_ability.crush_living_damage -= initial(charge_ability.crush_living_damage) * charge_damage_multiplier

/// Gives bullets that hit the front a chance to be deflected.
/datum/mutation_upgrade/shell/heavy_crest/proc/on_projectile_impact(datum/source, atom/movable/projectile/proj)
	SIGNAL_HANDLER
	if(!istype(proj.ammo, /datum/ammo/bullet))
		return
	if(proj.damage > max_damage || proj.penetration > max_penetration)
		return
	if(xenomorph_owner.stat != CONSCIOUS || xenomorph_owner.lying_angle)
		return
	var/angle_to_origin = SIMPLIFY_DEGREES(proj.dir_angle + 180)
	if(abs(closer_angle_difference(dir2angle(xenomorph_owner.dir), angle_to_origin)) > front_arc)
		return
	if(!prob(deflect_chance))
		return
	INVOKE_ASYNC(src, PROC_REF(deflect), proj, angle_to_origin)
	proj.ammo = GLOB.ammo_list[/datum/ammo/bullet] // The original bullet ends here, even if it was one that pierces through mobs.
	return COMPONENT_PROJECTILE_DEFLECTED

/// Fires a copy of the bullet away from the owner, usually roughly back to where it came from.
/datum/mutation_upgrade/shell/heavy_crest/proc/deflect(atom/movable/projectile/proj, angle_to_origin)
	var/deflect_angle = angle_to_origin
	if(prob(return_chance))
		deflect_angle += rand(-return_scatter, return_scatter)
	else
		deflect_angle = dir2angle(xenomorph_owner.dir) + rand(-random_scatter, random_scatter)

	if(proj.ammo.sound_bounce)
		playsound(xenomorph_owner, proj.ammo.sound_bounce, 50, TRUE, 7, 5)
	if(!xenomorph_owner.client?.prefs.mute_self_combat_messages)
		to_chat(xenomorph_owner, span_xenonotice("Our crest deflects [proj]!"))

	// The owner becomes the firer, as a projectile can never hit its own firer. It has no IFF, so it can hit the shooter and their allies.
	var/atom/movable/projectile/deflected_projectile = new(get_turf(xenomorph_owner))
	deflected_projectile.generate_bullet(proj.ammo)
	deflected_projectile.damage = max(0, proj.damage - round(proj.distance_travelled * proj.damage_falloff))
	deflected_projectile.damage_falloff = proj.damage_falloff
	deflected_projectile.penetration = proj.penetration
	deflected_projectile.sundering = proj.sundering
	deflected_projectile.accuracy = proj.accuracy
	deflected_projectile.def_zone = proj.def_zone
	deflected_projectile.fire_at(null, xenomorph_owner, xenomorph_owner, proj.proj_max_range, proj.projectile_speed, SIMPLIFY_DEGREES(deflect_angle), TRUE)

//*********************//
//         Spur        //
//*********************//
/datum/mutation_upgrade/spur/earthquake
	name = "Earthquake"
	desc = "Stomp's range is increased by 1 and loses damage 1 tile further. However, it deals 60% of its original damage and no longer has extra stun duration for stomping ontop of targets."
	/// The multiplier to add as Stomp's damage.
	var/multiplier = -0.4
	/// The amount to increase Stomp's range by.
	var/range_initial = 1
	/// The amount of increase Stomp's falloff distance by.
	var/falloff_initial = -1

/datum/mutation_upgrade/spur/earthquake/on_mutation_enabled()
	var/datum/action/ability/activable/xeno/stomp/stomp_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/stomp]
	if(!stomp_ability)
		return
	stomp_ability.stomp_damage += initial(stomp_ability.stomp_damage) * multiplier
	stomp_ability.stomp_range += range_initial
	stomp_ability.stomp_falloff += falloff_initial
	stomp_ability.distance_bonus_allowed = FALSE

/datum/mutation_upgrade/spur/earthquake/on_mutation_disabled()
	var/datum/action/ability/activable/xeno/stomp/stomp_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/stomp]
	if(!stomp_ability)
		return
	stomp_ability.stomp_damage -= initial(stomp_ability.stomp_damage) * multiplier
	stomp_ability.stomp_range -= range_initial
	stomp_ability.stomp_falloff -= falloff_initial
	stomp_ability.distance_bonus_allowed = initial(stomp_ability.distance_bonus_allowed)

//*********************//
//         Veil        //
//*********************//
/datum/mutation_upgrade/veil/friendly_chest
	name = "Friendly Crest"
	desc = "Crest Toss's cooldown is set to 50% of its original cooldown if it was used on allies."
	/// The multiplier that'll increase Crest Toss's cooldown if it was used on an allied xenomorph.
	var/multiplier = -0.5

/datum/mutation_upgrade/veil/friendly_chest/on_mutation_enabled()
	var/datum/action/ability/activable/xeno/cresttoss/toss_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/cresttoss]
	if(!toss_ability)
		return
	toss_ability.ally_cooldown_multiplier += multiplier

/datum/mutation_upgrade/veil/friendly_chest/on_mutation_disabled()
	var/datum/action/ability/activable/xeno/cresttoss/toss_ability = xenomorph_owner.actions_by_path[/datum/action/ability/activable/xeno/cresttoss]
	if(!toss_ability)
		return
	toss_ability.ally_cooldown_multiplier -= multiplier
