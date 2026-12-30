// Colonists who signed the strike petition. They stand by the strike organizer.

GLOBAL_DATUM_INIT(strikers, /datum/striker_team, new)

/datum/striker_team
	var/list/datum/mind/members = list()

/// Tells every striker something, and whoever organizes the strike.
/datum/striker_team/proc/tell(message, datum/mind/except)
	for(var/datum/mind/member AS in members | get_antag_minds(/datum/antagonist/colony/strike_organizer))
		if(member != except && member.current)
			to_chat(member.current, span_notice("<b>Strikers:</b> [message]"))

/// Whether signing makes this person a striker. People with a secret of their own only leave a signature.
/proc/can_be_striker(mob/living/carbon/human/person)
	return ishuman(person) && person.mind && istype(person.job, /datum/job/survivor) && !is_police_job(person.job) && !LAZYLEN(person.mind.antag_datums)

/datum/antagonist/colony/striker
	name = "Striker"
	show_in_antagpanel = TRUE
	max_count = 0 // Any number of colonists can sign the petition.
	weight = 0
	wanted = ANTAG_NOT_WANTED
	takes_antag_slot = FALSE

/datum/antagonist/colony/striker/on_gain()
	var/list/names = list()
	for(var/datum/mind/member AS in GLOB.strikers.members)
		names += member.name
	briefing = list(
		"You signed the petition, and now you're one of the strikers. Help the organizer get the other signatures, and stand up for each other once the strike is on.",
		length(names) ? "With you are [english_list(names)]." : "You're the first.",
		"Say no to work, block doors, make noise. You aren't wanted for anything, so think twice before you change that.",
	)
	GLOB.strikers.tell("[owner.name] has signed, and is with us now.", owner)
	GLOB.strikers.members |= owner
	return ..()

/datum/antagonist/colony/striker/on_removal()
	GLOB.strikers.members -= owner
	return ..()

/datum/antagonist/colony/striker/make_objectives()
	add_objective(/datum/objective/colony/join_strike)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/join_strike
	name = "strike"
	explanation_text = "See to it that the strike is called."

/datum/objective/colony/join_strike/check_completion()
	return completed || GLOB.strike_ends_at > 0
