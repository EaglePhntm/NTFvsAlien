/*
 * Hooks into NTF's own mob procs, as overrides (no NTF file is edited). Each one does nothing
 * unless the mob is wearing a powered frame.
 */

/// The powered frame this human is wearing, if any.
/mob/living/carbon/human/proc/get_power_frame()
	var/obj/item/clothing/suit/modular/suit = wear_suit
	if(istype(suit) && suit.power?.wearer == src)
		return suit.power

/*
 * Damage: hits on a plated section go through the limb's armor as usual, then the plating soaks up
 * to its damage threshold and takes the wear.
 */
/mob/living/carbon/human/apply_damage(damage = 0, damagetype = BRUTE, def_zone, blocked = 0, sharp = FALSE, edge = FALSE, updating_health = FALSE, penetration, mob/living/attacker, organ_share = 0)
	var/datum/power_frame/frame = get_power_frame()
	if(!frame || isnull(blocked) || damage <= 0 || (status_flags & GODMODE) || (damagetype != BRUTE && damagetype != BURN))
		return ..()
	// bullet_act already resolved both layers before choosing impact feedback.
	if(frame.pending_projectile && isnum(blocked) && def_zone == frame.pending_projectile.def_zone && damagetype == frame.pending_projectile.ammo.damage_type)
		return ..()
	if(attacker && !frame.pending_projectile)
		frame.record_hit(attacker, "melee")
	// Use the same random target as species.apply_damage, including for the unplated head.
	if(!def_zone)
		def_zone = ran_zone(null)
	var/datum/limb/organ
	if(isorgan(def_zone))
		organ = def_zone
	else
		organ = get_limb(check_zone(def_zone))
	if(!organ)
		return ..()
	var/datum/power_section/section = frame.section_for_limb(organ)
	if(!section?.has_plating())
		return ..(damage, damagetype, organ, blocked, sharp, edge, updating_health, penetration, attacker)

	var/armor_type = blocked
	var/armored
	if(isnum(blocked))
		armored = damage - clamp(damage * (blocked - penetration) * 0.01, 0, damage)
		// Item strikes and throws already went through normal armor.
		armor_type = damagetype == BURN ? FIRE : MELEE
	else
		armored = modify_by_armor(damage, blocked, penetration, organ)
	var/leaked = section.absorb(armored, armor_type, damage, attacker)
	if(leaked <= 0)
		if(armor_type == MELEE && section.is_xeno_attacker(attacker)) // It still knocks the wind out of them.
			..(GLOB.power_armor_blocked_slash_stamina, STAMINA, organ, 0, FALSE, FALSE, updating_health, 0, attacker)
		return 0
	return ..(leaked, damagetype, organ, 0, sharp, edge, updating_health, 0, attacker)

/// Projectiles: remember who fired for knockdowns.
/mob/living/carbon/human/do_projectile_hit(atom/movable/projectile/proj)
	var/datum/power_frame/frame = get_power_frame()
	if(!frame)
		return ..()
	frame.record_hit(proj.firer, "projectile")
	return ..()

/// Also cover rounds delivered directly to bullet_act. Keep secondary ammo effects separate.
/mob/living/carbon/human/bullet_act(atom/movable/projectile/proj)
	var/datum/power_frame/frame = get_power_frame()
	if(!frame)
		return ..()
	var/atom/movable/projectile/previous = frame.pending_projectile
	frame.pending_projectile = proj
	. = ..()
	if(!QDELETED(frame))
		frame.pending_projectile = previous

/// Only the active round's limb armor pass consumes integrity. This lets upstream
/// choose its normal soak sound, shrapnel, combat messages and damage tally from the result.
/mob/living/carbon/human/modify_by_armor(damage_amount, armor_type, penetration, def_zone, attack_dir)
	. = ..()
	if(. <= 0 || !def_zone || (status_flags & GODMODE))
		return
	var/datum/power_frame/frame = get_power_frame()
	var/atom/movable/projectile/shot = frame?.pending_projectile
	if(!shot || shot.def_zone != def_zone || shot.armor_type != armor_type || shot.penetration != penetration)
		return
	if(shot.ammo.damage_type != BRUTE && shot.ammo.damage_type != BURN)
		return
	var/datum/limb/target = isorgan(def_zone) ? def_zone : get_limb(def_zone)
	var/datum/power_section/section = target && frame.section_for_limb(target)
	if(section?.has_plating())
		var/datum/ammo/heat_jet/jet = shot.ammo
		if(istype(jet) && !section.is_broken())
			// The plate breaks up the jet without soaking any of the wearer's hit.
			section.take_damage(jet.plate_wear)
			Knockdown(jet.plated_knockdown, ignore_canstun = TRUE)
			return
		return section.absorb(., armor_type, damage_amount)

/mob/living/carbon/human/ex_act(severity)
	var/datum/power_frame/frame = get_power_frame()
	var/strength = POWER_ARMOR_STRIKE_SMALL
	if(severity <= EXPLODE_HEAVY)
		strength = severity <= EXPLODE_DEVASTATE ? POWER_ARMOR_STRIKE_BIG : POWER_ARMOR_STRIKE_MEDIUM
	if(!frame || (status_flags & GODMODE))
		return ..()
	frame.record_hit(null, "explosion", strength)
	// Resolve the wearer's wounds against the protection they had when the blast arrived.
	var/previous = frame.resolving_blast
	frame.resolving_blast = TRUE
	. = ..()
	if(QDELETED(frame))
		return
	frame.resolving_blast = previous
	var/wear = 0
	switch(severity)
		if(EXPLODE_WEAK)
			wear = 10
		if(EXPLODE_LIGHT)
			wear = 60
		if(EXPLODE_HEAVY, EXPLODE_DEVASTATE)
			wear = POWER_ARMOR_MAX_INTEGRITY
	frame.apply_blast_wear(wear)

/datum/power_frame/proc/apply_blast_wear(wear)
	for(var/key in sections)
		var/datum/power_section/section = sections[key]
		section.take_damage(wear)

/mob/living/carbon/human/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	var/datum/power_frame/frame = get_power_frame()
	frame?.record_hit(xeno_attacker, "melee")
	return ..()

/mob/living/carbon/human/proc/frame_status_duration(amount)
	var/datum/power_frame/frame = get_power_frame()
	return frame ? frame.status_duration(amount) : amount

// The six status operations share two signals. Intercept at their entry points so
// adjustments still stack, setters can shorten a status, and other listeners run once.
// A resisted setter must return early: passing zero would clear an existing status.
/mob/living/carbon/human/Knockdown(amount, ignore_canstun = FALSE)
	if(amount <= 0 || ignore_canstun)
		return ..()
	amount = frame_status_duration(amount)
	if(amount)
		return ..(amount, ignore_canstun)

/mob/living/carbon/human/SetKnockdown(amount, ignore_canstun = FALSE)
	if(amount <= 0 || ignore_canstun)
		return ..()
	amount = frame_status_duration(amount)
	if(amount)
		return ..(amount, ignore_canstun)

/mob/living/carbon/human/AdjustKnockdown(amount, ignore_canstun = FALSE)
	if(amount <= 0 || ignore_canstun)
		return ..()
	amount = frame_status_duration(amount)
	if(amount)
		return ..(amount, ignore_canstun)

/mob/living/carbon/human/Paralyze(amount, ignore_canstun = FALSE)
	if(amount <= 0 || ignore_canstun)
		return ..()
	amount = frame_status_duration(amount)
	if(amount)
		return ..(amount, ignore_canstun)

/mob/living/carbon/human/SetParalyzed(amount, ignore_canstun = FALSE)
	if(amount <= 0 || ignore_canstun)
		return ..()
	amount = frame_status_duration(amount)
	if(amount)
		return ..(amount, ignore_canstun)

/mob/living/carbon/human/AdjustParalyzed(amount, ignore_canstun = FALSE)
	if(amount <= 0 || ignore_canstun)
		return ..()
	amount = frame_status_duration(amount)
	if(amount)
		return ..(amount, ignore_canstun)

/*
 * Grabs: you can pull someone in a powered frame around (and they break a pull instantly, as anyone
 * does), but its servos won't let you get an aggressive grip. Without power, they're fair game, and
 * so they are to big xenos, to Warriors from the side or behind, or to any xeno once they're down.
 */
/mob/living/carbon/xenomorph
	/// Whether it can get a tight grip on someone in a powered frame from the side or behind. Those of MOB_SIZE_BIG can from anywhere.
	var/grips_power_frames = FALSE
	/// Whether it took hold of whoever it's pulling from their front. Being pulled turns them to face it.
	var/pulling_from_front = FALSE

/mob/living/carbon/xenomorph/warrior
	grips_power_frames = TRUE

/mob/living/proc/power_frame_resists_grab(mob/living/victim)
	if(!ishuman(victim))
		return FALSE
	var/mob/living/carbon/human/human_victim = victim
	var/datum/power_frame/frame = human_victim.get_power_frame()
	if(!frame?.gyros_work())
		return FALSE
	if(!isxeno(src))
		return TRUE
	var/mob/living/carbon/xenomorph/xeno = src
	if(xeno.mob_size >= MOB_SIZE_BIG || human_victim.lying_angle)
		return FALSE
	if(!xeno.grips_power_frames)
		return TRUE
	return xeno.pulling == human_victim ? xeno.pulling_from_front : frame.facing_side(get_dir(human_victim, xeno)) == POWER_ARMOR_FROM_FRONT

/mob/living/carbon/xenomorph/start_pulling(atom/movable/AM, force = move_force, suppress_message = TRUE, bypass_crit_delay = FALSE)
	if(ishuman(AM) && AM != pulling)
		var/mob/living/carbon/human/target = AM
		var/datum/power_frame/power = target.get_power_frame()
		pulling_from_front = power?.facing_side(get_dir(target, src)) == POWER_ARMOR_FROM_FRONT
	. = ..()
	if(ishuman(pulling))
		var/mob/living/carbon/human/victim = pulling
		var/datum/power_frame/power = victim.get_power_frame()
		power?.update_held_down()

/mob/living/carbon/xenomorph/stop_pulling()
	var/mob/living/carbon/human/victim = pulling
	. = ..()
	if(ishuman(victim))
		var/datum/power_frame/power = victim.get_power_frame()
		power?.update_held_down()

/mob/living/carbon/human/resist_grab()
	var/datum/power_frame/frame = get_power_frame()
	return frame?.is_held() ? frame.struggle_free() : ..()

/// Trying to stand up counts as struggling, instead of ending with the wearer still on the floor.
/mob/living/carbon/human/get_up()
	var/datum/power_frame/frame = get_power_frame()
	if(frame?.dragged_down)
		if(!incapacitated(TRUE))
			do_resist_grab()
		return
	if(frame?.stood_on)
		balloon_alert(src, "pinned under a xeno!")
		return
	return ..()

/mob/living/advance_grab_state()
	if(isliving(pulling) && power_frame_resists_grab(pulling))
		to_chat(src, span_warning("You can't get a grip on [pulling]'s exoskeleton!"))
		return
	return ..()

/mob/living/setGrabState(newstate)
	if(newstate > GRAB_PASSIVE && isliving(pulling) && power_frame_resists_grab(pulling))
		newstate = GRAB_PASSIVE
	return ..(newstate)

/// A dead or scrambled frame is a heavy statue: easy to topple.
/mob/living/carbon/human/shove_knockdown_chance()
	. = ..()
	var/datum/power_frame/frame = get_power_frame()
	if(frame && !frame.gyros_work())
		. += POWER_ARMOR_DEAD_SHOVE_BONUS

/// Working servos keep the wearer's wrists apart while they're on their feet.
/mob/living/carbon/human/proc/power_frame_resists_cuffs()
	var/datum/power_frame/frame = get_power_frame()
	return frame?.gyros_work() && !lying_angle

/obj/item/restraints/handcuffs/place_handcuffs(mob/living/carbon/target, mob/user)
	var/mob/living/carbon/human/victim = target
	if(ishuman(victim) && victim.power_frame_resists_cuffs())
		to_chat(user, span_warning("You can't force [victim]'s powered arms together! Get them on the ground first."))
		return FALSE
	. = ..()
	if(. && ishuman(victim) && victim.handcuffed != src)
		return FALSE // They stood up halfway through.

/// Checked again as the cuffs go on.
/obj/item/restraints/handcuffs/mob_can_equip(mob/user, slot, warning = TRUE, override_nodrop = FALSE, bitslot = FALSE)
	if(slot == SLOT_HANDCUFFED && ishuman(user))
		var/mob/living/carbon/human/victim = user
		if(victim.power_frame_resists_cuffs())
			return FALSE
	return ..()

/// A lunge knocks them down from range, so it's quicker to break than being dragged off once down.
/// From the front they can't grip it, so stop before the lunge disarms and trips the wearer.
/datum/action/ability/activable/xeno/warrior/lunge/lunge_grab(atom/A)
	if(xeno_owner.power_frame_resists_grab(A))
		clean_lunge_target()
		to_chat(xeno_owner, span_warning("We can't get a grip on [A]'s exoskeleton from the front!"))
		return
	. = ..()
	if(!ishuman(A) || xeno_owner.pulling != A)
		return
	var/mob/living/carbon/human/victim = A
	var/datum/power_frame/frame = victim.get_power_frame()
	if(frame)
		frame.held_by_lunge = TRUE

/// Say who's pouncing before the knockdown, as AI xenos have no usr.
/datum/action/ability/activable/xeno/pounce/trigger_pounce_effect(mob/living/living_target)
	if(ishuman(living_target))
		var/mob/living/carbon/human/victim = living_target
		var/datum/power_frame/frame = victim.get_power_frame()
		frame?.record_hit(xeno_owner, "melee")
	return ..()

/// Toxic clouds normally apply intoxication even when contact damage was fully blocked.
/// Require both complete skin coverage and breathing protection. Acid mist is separate.
/mob/living/carbon/human/smoke_contact(obj/effect/particle_effect/smoke/cloud)
	// Acid clouds burn the whole body without going through apply_damage(), so wear the plating here.
	if(cloud.smoke_traits & SMOKE_XENO_ACID)
		var/datum/power_frame/frame = get_power_frame()
		for(var/name in frame?.sections)
			var/datum/power_section/section = frame.sections[name]
			section.take_damage(cloud.strength * 20 * POWER_ARMOR_WEAR_RATE / length(frame.sections))
	if(istype(cloud, /obj/effect/particle_effect/smoke/xeno/toxic) && get_power_frame() && (internal || has_smoke_protection()) && get_permeability_protection() * cloud.bio_protection >= 1)
		if(cloud.smoke_traits & SMOKE_EXTINGUISH)
			extinguish_mob()
		return 0
	return ..()
