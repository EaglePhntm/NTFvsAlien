/**
 * Tracks how much of a character is still themselves.
 *
 * `maximum` is the ceiling, lowered permanently by installed cybernetics.
 * `current` moves within that ceiling: stress drags it down, rest and therapy bring it back.
 * `current` is deliberately allowed below zero, which is what creates a Cyberpsycho.
 */
/datum/humanity
	/// The human we belong to. Cleared in Destroy so we never hold a stale reference.
	var/mob/living/carbon/human/owner
	/// Current humanity. May be negative.
	var/current = HUMANITY_CAP
	/// Ceiling for current, reduced by cybernetics.
	var/maximum = HUMANITY_CAP
	/// One of the HUMANITY_STATE_* defines.
	var/state = HUMANITY_STATE_STABLE
	/// world.time of the last loss, used to gate idle regeneration.
	var/last_loss_time = 0
	/// Owner's nutrition at the previous tick, used to notice eating and drinking.
	var/last_nutrition = 0
	/// ckey this character's record is filed under. Null for bodies that don't save.
	var/saved_ckey
	/// Character slot the record is filed under, as text.
	var/saved_slot
	/// world.realtime of this character's last course of chemical therapy.
	var/last_therapy = 0
	/// Set on loading a character, until their player is in the body to be told how they are.
	var/briefing_due = FALSE
	/// Set when the value moves, cleared when the record is written out.
	var/dirty = FALSE
	/// Whoever we last saw something horrible happen to, so dying of it isn't charged as well.
	var/datum/weakref/last_horror_victim
	/// world.time we saw it.
	var/last_horror_time = 0
	COOLDOWN_DECLARE(horror_cooldown)
	COOLDOWN_DECLARE(blood_cooldown)
	COOLDOWN_DECLARE(blood_message_cooldown)

/datum/humanity/New(mob/living/carbon/human/new_owner)
	. = ..()
	owner = new_owner
	state = get_state_for(current)
	last_nutrition = owner.nutrition
	register_events()
	START_PROCESSING(SSslowprocess, src)

/datum/humanity/Destroy(force)
	store_record()
	stop_saving()
	save_humanity_records()
	STOP_PROCESSING(SSslowprocess, src)
	UnregisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH)
	if(owner)
		UnregisterSignal(owner, COMSIG_MOB_DEATH)
		owner.humanity = null
		owner = null
	return ..()

/datum/humanity/process()
	if(QDELETED(owner) || owner.stat == DEAD)
		return
	if(briefing_due && owner.client)
		briefing_due = FALSE
		tell_owner_state()
	if(state == HUMANITY_STATE_PSYCHO)
		become_cyberpsycho() // Does nothing if they already are. Catches bodies that had no mind yet.
	handle_symptoms()
	if(owner.client)
		check_for_blood()
	if(dirty)
		store_record()
		save_humanity_records()
	var/eating = owner.nutrition > last_nutrition
	last_nutrition = owner.nutrition
	if(current >= maximum)
		return
	if(eating)
		adjust(HUMANITY_REGEN_FED, TRUE)
	if(owner.IsSleeping() || owner.stat == UNCONSCIOUS)
		adjust(HUMANITY_REGEN_SLEEP, TRUE)
		return
	if(world.time < last_loss_time + HUMANITY_IDLE_DELAY)
		return
	adjust(HUMANITY_IDLE_REGEN, TRUE)

/**
 * Moves humanity by `amount`. Positive restores, negative costs.
 * Gains stop at `maximum`; losses are not floored, so humanity can fall below zero.
 * Returns how much was actually applied.
 */
/datum/humanity/proc/adjust(amount, silent = FALSE)
	if(!amount)
		return 0
	var/old_current = current
	if(amount > 0)
		current = min(current + amount, maximum)
	else
		current += amount
		last_loss_time = world.time
	. = current - old_current
	if(.)
		dirty = TRUE
		update_state(silent)

/**
 * Sets the humanity ceiling and clamps current down to it.
 * Cybernetics call this as they are installed and removed.
 */
/datum/humanity/proc/set_maximum(new_maximum, silent = FALSE)
	maximum = clamp(new_maximum, 0, HUMANITY_CAP)
	if(current > maximum)
		current = maximum
	dirty = TRUE
	update_state(silent)

/// Recalculates which band we are in, firing the transition only when it changes.
/datum/humanity/proc/update_state(silent = FALSE)
	var/new_state = get_state_for(current)
	if(new_state == state)
		return
	var/old_state = state
	state = new_state
	on_state_changed(old_state, new_state, silent)

/// The HUMANITY_STATE_* band a given humanity value falls into.
/datum/humanity/proc/get_state_for(value)
	if(value <= HUMANITY_THRESHOLD_PSYCHO)
		return HUMANITY_STATE_PSYCHO
	if(value < HUMANITY_THRESHOLD_COLD)
		return HUMANITY_STATE_COLD
	if(value < HUMANITY_THRESHOLD_FRAYED)
		return HUMANITY_STATE_FRAYED
	return HUMANITY_STATE_STABLE

/// Applies everything that changes when a character crosses between bands.
/datum/humanity/proc/on_state_changed(old_state, new_state, silent = FALSE)
	if(QDELETED(owner))
		return
	if(new_state == HUMANITY_STATE_PSYCHO)
		owner.add_movespeed_modifier(HUMANITY_PSYCHO_SPEED_ID, TRUE, 0, NONE, TRUE, HUMANITY_PSYCHO_SPEED_MOD)
		become_cyberpsycho()
	else if(old_state == HUMANITY_STATE_PSYCHO)
		owner.remove_movespeed_modifier(HUMANITY_PSYCHO_SPEED_ID)
	if(!silent)
		tell_owner_state()

/// Tells the player what their current band means for them. Cyberpsychos hear it from their antagonist datum.
/datum/humanity/proc/tell_owner_state()
	switch(state)
		if(HUMANITY_STATE_FRAYED)
			to_chat(owner, span_warning("Your hands will not quite keep still."))
		if(HUMANITY_STATE_COLD)
			to_chat(owner, span_boldwarning("People are starting to look like obstacles. Play this character as \
				unempathic and borderline sociopathic."))

/// Hands the owner the Cyberpsycho antagonist datum, once.
/datum/humanity/proc/become_cyberpsycho()
	if(!owner.mind || owner.mind.has_antag_datum(/datum/antagonist/cyberpsycho))
		return
	owner.mind.add_antag_datum(/datum/antagonist/cyberpsycho)

/**
 * Recomputes the ceiling from everything currently installed in the owner.
 * Called whenever a cybernetic goes in or comes out, and after loading a saved character.
 */
/datum/humanity/proc/recalculate_maximum(silent = FALSE)
	if(QDELETED(owner))
		return
	var/spent = 0
	for(var/datum/limb/limb AS in owner.limbs)
		for(var/obj/item/implant/cybernetic/cyber in limb.implants)
			spent += cyber.humanity_cost
	set_maximum(HUMANITY_CAP - spent, silent)
