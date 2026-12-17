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
/mob/living/carbon/human/apply_damage(damage = 0, damagetype = BRUTE, def_zone, blocked = 0, sharp = FALSE, edge = FALSE, updating_health = FALSE, penetration, mob/living/attacker)
	var/datum/power_frame/frame = get_power_frame()
	if(!frame || damage <= 0 || (status_flags & GODMODE) || (damagetype != BRUTE && damagetype != BURN))
		return ..()
	if(attacker && frame.hit_time != world.time)
		frame.record_hit(attacker, "melee", 0)
	var/datum/limb/organ
	if(isorgan(def_zone))
		organ = def_zone
	else if(def_zone)
		organ = get_limb(check_zone(def_zone))
	if(!organ)
		return ..()
	var/datum/power_section/section = frame.section_for_limb(organ)
	if(!section?.has_plating())
		return ..()

	var/armor_type = blocked
	var/armored
	if(isnum(blocked))
		armored = damage - clamp(damage * (blocked - penetration) * 0.01, 0, damage)
		// Already through armor (projectiles, some melee): guess the type if we weren't told it.
		armor_type = frame.pending_armor_type || (damagetype == BURN ? FIRE : MELEE)
	else
		armored = modify_by_armor(damage, blocked, penetration, organ)
	var/leaked = section.absorb(armored, armor_type)
	if(leaked <= 0)
		return 0
	return ..(leaked, damagetype, organ, 0, sharp, edge, updating_health, 0, attacker)

/// Projectiles: remember where the shot came from (for knockdowns) and its armor type.
/mob/living/carbon/human/do_projectile_hit(atom/movable/projectile/proj)
	var/datum/power_frame/frame = get_power_frame()
	if(!frame)
		return ..()
	var/turf/origin = proj.starting_turf || get_turf(proj.firer)
	var/direction = (origin && origin != get_turf(src)) ? get_dir(src, origin) : REVERSE_DIR(proj.dir)
	frame.record_hit(proj.firer, "projectile", direction)
	frame.pending_armor_type = proj.armor_type
	. = ..()
	if(!QDELETED(frame))
		frame.pending_armor_type = null

/mob/living/carbon/human/ex_act(severity)
	var/datum/power_frame/frame = get_power_frame()
	frame?.record_hit(null, "explosion", 0)
	return ..()

/mob/living/carbon/human/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	var/datum/power_frame/frame = get_power_frame()
	frame?.record_hit(xeno_attacker, "melee", 0)
	return ..()

/*
 * Grabs: you can pull someone in a powered frame around (and they break a pull instantly, as anyone
 * does), but its servos won't let you get an aggressive grip. Without power, they're fair game.
 */
/mob/living/proc/power_frame_resists_grab(mob/living/victim)
	if(!ishuman(victim))
		return FALSE
	var/mob/living/carbon/human/human_victim = victim
	var/datum/power_frame/frame = human_victim.get_power_frame()
	return frame?.is_powered() && !frame.is_emped()

/mob/living/advance_grab_state()
	if(isliving(pulling) && power_frame_resists_grab(pulling))
		to_chat(src, span_warning("You can't get a grip on [pulling]'s exoskeleton!"))
		return
	return ..()

/mob/living/setGrabState(newstate)
	if(newstate > GRAB_PASSIVE && isliving(pulling) && power_frame_resists_grab(pulling))
		newstate = GRAB_PASSIVE
	return ..(newstate)
