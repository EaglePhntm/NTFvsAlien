/// Hooks the owner up to everything that costs them humanity.
/datum/humanity/proc/register_events()
	if(QDELETED(owner))
		return
	RegisterSignal(owner, COMSIG_MOB_DEATH, PROC_REF(on_own_death))
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_DEATH, PROC_REF(on_any_death))

/// Dying takes a heavy toll.
/datum/humanity/proc/on_own_death(datum/source, gibbing)
	SIGNAL_HANDLER
	adjust(-HUMANITY_LOSS_OWN_DEATH, TRUE)
	store_record() // process() leaves the dead alone.

/// Watching one of your own die wears on you.
/datum/humanity/proc/on_any_death(datum/source, mob/dead_mob)
	SIGNAL_HANDLER
	if(QDELETED(owner) || QDELETED(dead_mob))
		return
	if(dead_mob == owner || owner.stat != CONSCIOUS)
		return
	if(!ishuman(dead_mob) || dead_mob.faction != owner.faction)
		return
	if(get_dist(owner, dead_mob) > HUMANITY_ALLY_DEATH_RANGE)
		return
	if(!(dead_mob in view(HUMANITY_ALLY_DEATH_RANGE, owner)))
		return
	// The horror that killed them has already been paid for.
	if(last_horror_victim?.resolve() == dead_mob && world.time <= last_horror_time + HUMANITY_HORROR_DEATH_GRACE)
		return
	adjust(-HUMANITY_LOSS_ALLY_DEATH)
	to_chat(owner, span_warning("You watch [dead_mob] die."))

/**
 * Losing a limb drops its cybernetics and costs humanity. Gibbing costs nothing: the owner is past
 * caring. Neither does a hand or foot that went with the arm or leg above it.
 */
/datum/limb/droplimb(amputation, delete_limb = FALSE, gibbing = FALSE, silent = FALSE)
	var/mob/living/carbon/human/limb_owner = owner
	if((limb_status & LIMB_DESTROYED) || body_part == CHEST) // The parent proc refuses these.
		return ..()
	var/went_with_parent = parent && (parent.limb_status & LIMB_DESTROYED)
	// The parent proc deletes whatever is embedded in the limb, so take cybernetics out first.
	// This goes over a copy because each one removes itself from the list.
	for(var/obj/item/implant/cybernetic/cyber in implants.Copy())
		cyber.unembed_ourself()
	// Surgery, prosthetics and the limbs shed by a gibbing body don't count as seeing someone maimed.
	if(!amputation && !gibbing && !went_with_parent && !(limb_status & LIMB_ROBOT))
		show_horror(limb_owner, HUMANITY_LOSS_SEE_LIMB, "You watch [limb_owner] lose their [display_name].")
	. = ..()
	if(gibbing || went_with_parent || QDELETED(limb_owner) || !ishuman(limb_owner))
		return
	limb_owner.adjust_humanity(-HUMANITY_LOSS_LIMB)
