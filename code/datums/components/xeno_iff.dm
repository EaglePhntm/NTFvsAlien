/**
 * A component that marks a xenomorph as belonging to/being recognized by a faction.
 * Friendly/hostile behavior now follows faction relationships (neutral counts as hostile).
 */


/datum/component/xeno_iff
	///The faction this tag represents.
	var/iff_faction

/datum/component/xeno_iff/Initialize(_iff_faction = FACTION_TERRAGOV)
	. = ..()
	if(!isxeno(parent))
		return COMPONENT_INCOMPATIBLE //Only xenos should have a xeno IFF. Obviously.
	iff_faction = _iff_faction

/datum/component/xeno_iff/RegisterWithParent()
	RegisterSignal(parent, COMSIG_XENO_IFF_CHECK, PROC_REF(iff_check))
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))
	RegisterSignal(parent, COMSIG_XENOMORPH_EVOLVED, PROC_REF(evolve_carry_over))

/datum/component/xeno_iff/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_XENO_IFF_CHECK, COMSIG_ATOM_EXAMINE, COMSIG_XENOMORPH_EVOLVED))

/**
 * Legacy signal hook. Relationship checks are faction-based now.
 */
/datum/component/xeno_iff/proc/iff_check(datum/source, list/iff_list)
	SIGNAL_HANDLER
	return

/**
 * Handles being examined by showing a tag is attached, aswell as if it is friendly relative to the own (if a human examines).
 */
/datum/component/xeno_iff/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += "[parent.p_they(TRUE)] seems to have a small smart-IFF tag clamped onto [parent.p_them()]!"
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(factions_are_allied(H.faction, iff_faction))
			examine_list += "[parent.p_their(TRUE)] tag's IFF recognizes you as friendly."
		else
			examine_list += "Your IFF recognizes [parent.p_their()] tag as hostile."

/**
 * Handles when a xenomorph evolves by attaching a new component to the evolved xeno.
 * How does it remain attached past evolution? I have no clue, bluespace magic. Would be pain to use if it didn't last however.
 */
/datum/component/xeno_iff/proc/evolve_carry_over(datum/source, mob/living/carbon/xenomorph/new_xeno)
	SIGNAL_HANDLER
	new_xeno.AddComponent(/datum/component/xeno_iff, iff_faction)

