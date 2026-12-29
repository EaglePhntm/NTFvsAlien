/datum/arrival_group/nuclear_war/forecon
	name = "CC Forecon Squad"
	description = "A group of forward corpo-council recon specialists sent to scavenge and fortify the area."
	briefing = list("You are sent down ahead of time with a faster shuttle to assess the situation down in the AO and set up a hold while the shipside prepares to deploy.")
	min_players = 3
	shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	roles = list(/datum/arrival_role/nuclear_war_forecon, /datum/arrival_role/nuclear_war_forecon, /datum/arrival_role/nuclear_war_forecon_engi, /datum/arrival_role/nuclear_war_forecon_smart, /datum/arrival_role/nuclear_war_forecon_med, /datum/arrival_role/nuclear_war_forecon_leader)
	radio_message = "Forward recon squad is sent down to the AO."

/// They get a squad of their own, with its own radio channel.
/datum/arrival_group/nuclear_war/forecon/after_boarding()
	var/squad_name = "Forecon"
	for(var/number in 2 to 9)
		if(!SSjob.squads["[lowertext(squad_name)]_squad"])
			break
		squad_name = "Forecon [number]"
	var/datum/squad/squad = create_squad(squad_name, pick(GLOB.custom_squad_colors), members[1])
	if(!squad)
		return
	squad.desc = "Sent ahead to look at the area and dig in."
	// Whoever leads it goes in first, so the others' trackers find them.
	for(var/leaders in list(TRUE, FALSE))
		for(var/mob/living/carbon/human/member in members)
			if(!!ismarineleaderjob(member.job) != leaders)
				continue
			member.assigned_squad?.remove_from_squad(member) // Making the squad put one of them in it already.
			squad.insert_into_squad(member, TRUE, TRUE)

/datum/arrival_group/nuclear_war/civilian
	name = "Colonist Survivors"
	description = "A group of civilian survivors."
	briefing = list("You've survived the initial onslaught but the shuttle you found is not working correctly, it is forced to land... But you see a magnificent ship approaching in the sky, that must be the rescue... Survive at all costs.")
	min_players = 3
	shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	roles = list(/datum/arrival_role/nuclear_war_civilian, /datum/arrival_role/nuclear_war_civilian, /datum/arrival_role/nuclear_war_civilian, /datum/arrival_role/nuclear_war_civilian_tech, /datum/arrival_role/nuclear_war_civilian_doc)

/datum/arrival_group/nuclear_war/clf
	name = "CLF Cell Survivors"
	description = "A group of CLF cell members."
	briefing = list("You've almost escaped the colony after losing it to the hive but the shuttle you found is failing somehow and is forced to land...")
	min_players = 3
	shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	roles = list(/datum/arrival_role/nuclear_war_clf, /datum/arrival_role/nuclear_war_clf, /datum/arrival_role/nuclear_war_clf, /datum/arrival_role/nuclear_war_clf_tech, /datum/arrival_role/nuclear_war_clf_leader, /datum/arrival_role/nuclear_war_clf_med)

/datum/arrival_group/nuclear_war/som
	name = "SOM Squad"
	description = "A squad of SOM survivors."
	briefing = list("The SOM command has lost contact with your squad and your shuttle controls is hijacked somehow and is forced to land. You are to hold position and fortify your surroundings until extraction or reinforcements arrive.")
	min_players = 3
	shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	roles = list(/datum/arrival_role/nuclear_war_som, /datum/arrival_role/nuclear_war_som_medic, /datum/arrival_role/nuclear_war_som_breacher, /datum/arrival_role/nuclear_war_som_leader)

/datum/arrival_group/nuclear_war/kn
	name = "KN Squad"
	description = "A squad of KN (VSD) survivors."
	briefing = list("Kurogane Neuro-Kinetics assets are currently in jeopardy, your shuttle is forced down by an unknown force. Protect the liaison at all costs, You are needed to construct defensive works to maintain the area until distress is responded.")
	min_players = 3
	shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	roles = list(/datum/arrival_role/nuclear_war_kn, /datum/arrival_role/nuclear_war_kn_liaison, /datum/arrival_role/nuclear_war_kn_jug, /datum/arrival_role/nuclear_war_kn_medic, /datum/arrival_role/nuclear_war_kn_engi, /datum/arrival_role/nuclear_war_kn_leader)

/datum/arrival_group/nuclear_war/cmb
	name = "CMB Survivors"
	description = "A group of riot-armored CMB survivors."
	briefing = list("Your escape shuttle is mysteriously turning back... Survive. The colony is infested, your job is to build a perimeter and hold it until cavalry arrives.")
	min_players = 3
	shuttle_design = /datum/map_template/shuttle/minidropship/temporary/passenger
	roles = list(/datum/arrival_role/nuclear_war_cmb, /datum/arrival_role/nuclear_war_cmb, /datum/arrival_role/nuclear_war_cmb_marshal, /datum/arrival_role/nuclear_war_cmb_paramed, /datum/arrival_role/nuclear_war_civilian_tech)
