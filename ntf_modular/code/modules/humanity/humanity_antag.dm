/**
 * What is left of a character who has run out of themselves entirely.
 * Granted automatically by [/datum/humanity] when humanity reaches zero or below.
 */
/datum/antagonist/cyberpsycho
	name = "Cyberpsycho"
	roundend_category = "cyberpsychos"
	antagpanel_category = "Cyberpsycho"
	show_to_ghosts = TRUE
	prevent_roundtype_conversion = FALSE

/datum/antagonist/cyberpsycho/greet()
	. = ..()
	var/mob/living/carbon/human/body = owner?.current
	if(!body)
		return
	to_chat(body, span_boldwarning("There is nothing left of you to argue with."))
	to_chat(body, span_warning("You are a Cyberpsycho. Act on your worst tendencies, whatever they are and \
		whoever they fall on. Violence towards anyone is on the table."))
