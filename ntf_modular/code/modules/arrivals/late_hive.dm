// The queen who comes late to an insurgency, if the round goes on for long.

/// When a queen may come, how likely it is, and how long to wait if she can't come yet.
#define LATE_HIVE_TIME (90 MINUTES)
#define LATE_HIVE_CHANCE 60
#define LATE_HIVE_RETRY (5 MINUTES)

/datum/game_mode/infestation/secret_of_life/insurgency/post_setup()
	. = ..()
	if(prob(LATE_HIVE_CHANCE))
		addtimer(CALLBACK(src, PROC_REF(send_late_hive)), LATE_HIVE_TIME)

/// Offers her to ghosts, unless the hive has a queen. If it has, this looks again later.
/datum/game_mode/infestation/secret_of_life/insurgency/proc/send_late_hive()
	if(round_finished || (/datum/arrival_group/late_hive in SSarrivals.arrived))
		return
	addtimer(CALLBACK(src, PROC_REF(send_late_hive)), LATE_HIVE_RETRY)
	var/datum/arrival_group/late_hive/group = new
	if(group.can_arrive() && !SSarrivals.is_waiting(group.type))
		group.ask_ghosts()

/datum/arrival_group/late_hive
	name = "Queen and Cultists"
	description = "A lone xenomorph queen and the cultists who smuggle her to the colony. Everyone brings a facehugger."
	briefing = list("The colony is tearing itself apart, and nobody is watching the sky. Bring the <b>queen</b> down somewhere quiet, find hosts, and let the hive grow.")
	weight = 0 // Only insurgencies send it.
	once = TRUE
	needed_faction = FACTION_CULT
	min_players = 3
	roles = list(
		/datum/arrival_role/cultist/leader,
		/datum/arrival_role/late_queen,
		/datum/arrival_role/cultist,
		/datum/arrival_role/cultist/medic,
		/datum/arrival_role/cultist,
		/datum/arrival_role/cultist,
	)

/datum/arrival_group/late_hive/can_arrive()
	for(var/mob/living/carbon/xenomorph/queen/queen in GLOB.alive_xeno_list_hive[XENO_HIVE_NORMAL])
		return FALSE
	return ..()

/// The hive has been living aboard for a while.
/datum/arrival_group/late_hive/prepare_console()
	. = ..()
	var/list/floors = free_spots()
	if(!length(floors))
		return
	var/obj/alien/weeds/node/heart = new(pick(floors), XENO_HIVE_NORMAL)
	for(var/turf/open/floor AS in floors)
		if(!(locate(/obj/alien/weeds) in floor))
			new /obj/alien/weeds(floor, XENO_HIVE_NORMAL, heart)

/datum/arrival_role/late_queen
	name = "Queen"
	mob_type = /mob/living/carbon/xenomorph/queen
	in_records = FALSE
	briefing = list("You're the <b>queen</b>. Your cultists have hands, guns and human faces, so let them do the talking. You carry a facehugger too.")

/datum/arrival_role/late_queen/dress(mob/living/carbon/xenomorph/queen/body, datum/arrival_group/group)
	body.generate_name()
	body.put_in_hands(new /obj/item/clothing/mask/facehugger/stasis(get_turf(body)))

#undef LATE_HIVE_TIME
#undef LATE_HIVE_CHANCE
#undef LATE_HIVE_RETRY
