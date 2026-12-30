/mob/living/carbon/human
	/// This character's humanity tracker. See [/datum/humanity].
	var/datum/humanity/humanity

/mob/living/carbon/human/Initialize(mapload)
	. = ..()
	humanity = new(src)

/mob/living/carbon/human/Destroy()
	QDEL_NULL(humanity)
	return ..()

/// Moves this character's humanity by `amount`. Safe to call on a human without a tracker.
/mob/living/carbon/human/proc/adjust_humanity(amount, silent = FALSE)
	if(!humanity)
		return 0
	return humanity.adjust(amount, silent)
