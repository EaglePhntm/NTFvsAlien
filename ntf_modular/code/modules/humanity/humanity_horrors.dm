/**
 * Something horrible is happening to `victim`: everyone who can see it loses humanity.
 * Call this before the event itself, while the victim is still there to be seen.
 */
/proc/show_horror(mob/living/carbon/human/victim, loss, message)
	if(QDELETED(victim) || !ishuman(victim) || ismonkey(victim) || iszombie(victim))
		return
	var/turf/scene = get_turf(victim)
	if(!scene)
		return
	for(var/mob/living/carbon/human/witness in viewers(HUMANITY_HORROR_RANGE, scene))
		witness.humanity?.witness_horror(victim, loss, message)

/// Takes the toll of one horror, unless the last one is still sinking in.
/datum/humanity/proc/witness_horror(mob/living/carbon/human/victim, loss, message)
	if(QDELETED(owner) || owner == victim || owner.stat != CONSCIOUS || is_blind(owner))
		return FALSE
	if(state == HUMANITY_STATE_PSYCHO) // Nothing left in them to be shocked.
		return FALSE
	if(!COOLDOWN_FINISHED(src, horror_cooldown))
		return FALSE
	COOLDOWN_START(src, horror_cooldown, HUMANITY_HORROR_COOLDOWN)
	last_horror_victim = WEAKREF(victim)
	last_horror_time = world.time
	to_chat(owner, span_warning(message))
	adjust(-loss)
	return TRUE

/mob/living/carbon/human/gib()
	show_horror(src, HUMANITY_LOSS_SEE_GIB, "You watch [src] get blown apart.")
	return ..()

/mob/living/carbon/xenomorph/larva/burst(mob/living/victim, obj/item/alien_embryo/embryo)
	show_horror(victim, HUMANITY_LOSS_SEE_BURST, "You watch something tear its way out of [victim].")
	return ..()

/obj/effect/decal/cleanable/blood
	/// world.time this stops being fresh enough to bother anyone. Zero for blood that was mapped in.
	var/fresh_until = 0

/obj/effect/decal/cleanable/blood/Initialize(mapload)
	. = ..()
	if(mapload || !is_gore())
		return
	fresh_until = world.time + HUMANITY_BLOOD_FRESH_TIME
	if(. != INITIALIZE_HINT_QDEL)
		return
	// There was blood here already, so this one is going away. Freshen what it landed on.
	for(var/obj/effect/decal/cleanable/blood/pool in loc)
		if(pool != src && pool.is_gore())
			pool.fresh_until = fresh_until

/// Whether this is a person's blood or remains, rather than drips, tracks, oil, xeno blood or anything else that shares the type.
/obj/effect/decal/cleanable/blood/proc/is_gore()
	var/static/list/gore_types = list(
		/obj/effect/decal/cleanable/blood,
		/obj/effect/decal/cleanable/blood/six,
		/obj/effect/decal/cleanable/blood/splatter,
		/obj/effect/decal/cleanable/blood/splatter/animated,
		/obj/effect/decal/cleanable/blood/gibs,
		/obj/effect/decal/cleanable/blood/gibs/up,
		/obj/effect/decal/cleanable/blood/gibs/down,
		/obj/effect/decal/cleanable/blood/gibs/body,
		/obj/effect/decal/cleanable/blood/gibs/limb,
		/obj/effect/decal/cleanable/blood/gibs/core,
	)
	return type in gore_types

/// Standing around fresh blood wears on you, slowly.
/datum/humanity/proc/check_for_blood()
	if(!COOLDOWN_FINISHED(src, blood_cooldown))
		return FALSE
	if(state == HUMANITY_STATE_PSYCHO)
		return FALSE
	if(owner.stat != CONSCIOUS || !isturf(owner.loc) || is_blind(owner))
		return FALSE
	// Xenos, combat robots, synthetics and zombies can leave the same splatters as people. Only the colour tells them apart.
	var/static/list/inhuman_colors = list("#dffc00", "#2d2055", "#eeeeee", "#110a0a")
	for(var/obj/effect/decal/cleanable/blood/pool in view(HUMANITY_BLOOD_RANGE, owner))
		if(pool.fresh_until <= world.time || (LOWER_TEXT(pool.basecolor) in inhuman_colors))
			continue
		COOLDOWN_START(src, blood_cooldown, HUMANITY_BLOOD_COOLDOWN)
		if(COOLDOWN_FINISHED(src, blood_message_cooldown))
			COOLDOWN_START(src, blood_message_cooldown, HUMANITY_BLOOD_MESSAGE_COOLDOWN)
			to_chat(owner, span_warning("The smell of fresh blood turns your stomach."))
		adjust(-HUMANITY_LOSS_BLOOD)
		return TRUE
	return FALSE
