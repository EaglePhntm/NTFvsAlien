/*
 * Bad footing. A frame with damaged leg plating can trip:
 * - going up or down stairs (the decorative /obj/structure/stairs),
 * - stepping over loose items of medium size or bigger,
 * - wading through water.
 * The chance grows as the leg plating wears down, more with no power or during an EMP, and more the
 * heavier the frame. Undamaged (or bare) legs never trip.
 *
 * Anyone lying face down in open water in a frame can't breathe: it's too heavy to roll over in, so
 * the wearer suffocates until they get up or someone pulls them out.
 */

/// Leg integrity below which the frame starts tripping.
#define POWER_ARMOR_TRIP_START 0.75
/// Trip chance per step at wrecked legs, before the trip multiplier, in percent.
#define POWER_ARMOR_TRIP_STAIRS 25
#define POWER_ARMOR_TRIP_CLUTTER 12
#define POWER_ARMOR_TRIP_WATER 10

/// 0 with sound legs, up to 1 (or more without power or during an EMP) with wrecked ones.
/datum/power_frame/proc/footing_risk()
	var/datum/power_section/legs = sections[POWER_ARMOR_LEGS]
	var/fraction = legs.integrity_fraction()
	if(fraction >= POWER_ARMOR_TRIP_START)
		return 0
	. = (POWER_ARMOR_TRIP_START - fraction) / POWER_ARMOR_TRIP_START
	if(!is_powered())
		. *= 1.5
	if(is_emped())
		. *= 2

/// Percent chance to trip on `cause` this step.
/datum/power_frame/proc/trip_chance(cause)
	var/base
	switch(cause)
		if("stairs")
			base = POWER_ARMOR_TRIP_STAIRS
		if("clutter")
			base = POWER_ARMOR_TRIP_CLUTTER
		if("water")
			base = POWER_ARMOR_TRIP_WATER
		else
			return 0
	return min(100, base * footing_risk() * trip_multiplier())

/// The first loose item of medium size or bigger on `place`, if any.
/datum/power_frame/proc/find_clutter(turf/place)
	for(var/obj/item/thing in place)
		if(!thing.anchored && thing.w_class >= WEIGHT_CLASS_NORMAL && !(thing.item_flags & ITEM_ABSTRACT))
			return thing

/datum/power_frame/proc/is_open_water(turf/place)
	if(!istype(place, /turf/open/liquid/water))
		return FALSE
	var/turf/open/liquid/water/water = place
	return !water.is_covered()

/// Called on each step the wearer takes. Rolls for a trip on whatever is underfoot.
/datum/power_frame/proc/check_footing(turf/old_turf)
	if(!wearer || wearer.lying_angle || wearer.buckled || falling)
		return
	var/turf/new_turf = get_turf(wearer)
	if(!new_turf || footing_risk() <= 0)
		return
	var/cause
	var/obj/item/clutter
	if(locate(/obj/structure/stairs) in new_turf)
		cause = "stairs"
	else if(isturf(old_turf) && (locate(/obj/structure/stairs) in old_turf))
		cause = "stairs"
	else if(is_open_water(new_turf))
		cause = "water"
	else
		clutter = find_clutter(new_turf)
		if(clutter)
			cause = "clutter"
	if(cause && prob(trip_chance(cause)))
		INVOKE_ASYNC(src, PROC_REF(fall_over), cause, clutter)

/// Throws the wearer to the floor. Stability control can't help: it's the frame that lost its footing.
/datum/power_frame/proc/fall_over(cause, obj/item/clutter)
	if(!wearer || wearer.lying_angle)
		return
	var/mob/living/carbon/human/victim = wearer
	last_trip_cause = cause
	falling = TRUE
	victim.Knockdown(3 SECONDS)
	falling = FALSE
	if(!victim.IsKnockdown())
		return // Something kept them up (stun immunity).
	var/datum/power_section/legs = sections[POWER_ARMOR_LEGS]
	legs.take_damage(3)
	switch(cause)
		if("stairs")
			victim.visible_message(span_danger("[victim]'s [suit.name] loses its footing and crashes down the stairs!"), span_userdanger("Your damaged legs buckle and you crash down the stairs!"))
			playsound(victim, 'sound/effects/bang.ogg', 50, TRUE)
			victim.apply_damage(rand(8, 14), BRUTE, pick(BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_HEAD), MELEE, updating_health = TRUE)
			var/datum/power_section/torso = sections[POWER_ARMOR_TORSO]
			torso.take_damage(5)
		if("water")
			victim.visible_message(span_danger("[victim]'s [suit.name] stumbles and falls face first into the water!"), span_userdanger("Your legs give out and you go face first into the water!"))
			playsound(victim, 'sound/effects/slosh.ogg', 60, TRUE)
			check_drowning()
		else
			victim.visible_message(span_danger("[victim]'s [suit.name] trips over [clutter || "something"] and topples over!"), span_userdanger("You catch your foot on [clutter || "something"] and topple over!"))
			playsound(victim, 'sound/effects/thud.ogg', 50, TRUE)
			victim.apply_damage(rand(4, 8), BRUTE, pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_CHEST), MELEE, updating_health = TRUE)

/// Face down in open water: no air. Runs every process tick and whenever the wearer goes down.
/datum/power_frame/proc/check_drowning()
	if(!wearer || wearer.stat == DEAD || !wearer.lying_angle || !is_open_water(get_turf(wearer)))
		if(drowning && wearer)
			to_chat(wearer, span_notice("You get your head out of the water."))
		drowning = FALSE
		return
	// Keeps the wearer's breath blocked; the game's own suffocation does the rest.
	wearer.Losebreath(3)
	if(!drowning)
		drowning = TRUE
		to_chat(wearer, span_userdanger("You're face down in the water and the frame is too heavy to roll over! You can't breathe!"))
		playsound(wearer, 'sound/effects/bubbles.ogg', 40, TRUE)
	sound_alarm(WIRE_PA_POSTURE, "ALERT: Wearer face down in water. Airway blocked.")

#undef POWER_ARMOR_TRIP_START
#undef POWER_ARMOR_TRIP_STAIRS
#undef POWER_ARMOR_TRIP_CLUTTER
#undef POWER_ARMOR_TRIP_WATER
