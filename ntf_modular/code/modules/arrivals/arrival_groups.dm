/datum/arrival_group/news_team
	name = "9T News Team"
	description = "A camera crew that broadcasts live from the colony."
	briefing = list("You work for <b>9T News</b>. Find out what's going on in the colony, talk to people from every side and put it on the air. try to publish only what benefits the corporate or else you'll have more than your job in the line.", "You're not part of any fight. Act like it, and most people will leave you alone.")
	once = TRUE
	weight = 15
	min_players = 2
	roles = list(/datum/arrival_role/news_camera, /datum/arrival_role/reporter, /datum/arrival_role/news_producer)
	radio_message = "A 9T News team is coming to land, expect cameras."

/datum/arrival_group/journalists
	name = "Freelance Journalists"
	description = "A few reporters with a camera, some paper and a pen."
	briefing = list("You write for whoever pays. Take photos, ask awkward questions and write articles about what happens here.")
	roles = list(/datum/arrival_role/journalist, /datum/arrival_role/journalist, /datum/arrival_role/journalist)
	radio_message = "A shuttle with journalists is coming in to land."

/datum/arrival_group/immigrants
	name = "Immigrants"
	description = "Colonists of all trades who escaped from a colony that was overrun by xenomorphs."
	briefing = list("Your old colony was overrun by xenomorphs, and you barely made it out. You've lost everything you couldn't carry.", "Look for a place to live, find work, and warn people about what you saw.")
	weight = 20
	roles = list(
		/datum/arrival_role/immigrant,
		/datum/arrival_role/immigrant,
		/datum/arrival_role/immigrant,
		/datum/arrival_role/immigrant,
		/datum/arrival_role/immigrant,
		/datum/arrival_role/immigrant,
	)
	radio_message = "A shuttle with refugees from another colony is coming in to land. They're looking for a new home."

/datum/arrival_group/parole
	name = "Parole Transport"
	description = "One or two CMB deputies, who drop off three to five prisoners on parole."
	briefing = list("This transport brings prisoners who served their time to their new home.")
	min_players = 2
	roles = list(
		/datum/arrival_role/deputy/parole,
		/datum/arrival_role/parolee,
		/datum/arrival_role/parolee,
		/datum/arrival_role/parolee,
		/datum/arrival_role/deputy/parole,
		/datum/arrival_role/parolee,
		/datum/arrival_role/parolee,
	)
	radio_message = "A parole transport of the Colonial Marshals is coming in to land."

/datum/arrival_group/investigation
	name = "CMB Investigation"
	description = "CMB deputies, a robot dog with its handler, and an observer. They help the local marshals find wanted people and insurgents."
	briefing = list("Headquarters sent you because too many people here are wanted, and there's talk of an insurgency.")
	roles = list(
		/datum/arrival_role/deputy/investigation,
		/datum/arrival_role/k99_handler,
		/datum/arrival_role/ufc_observer,
		/datum/arrival_role/k99,
		/datum/arrival_role/deputy/investigation,
	)
	radio_message = "A shuttle of the Colonial Marshal investigators are coming in to land."

/datum/arrival_group/clf_reinforcements
	name = "CLF Reinforcements"
	description = "Conscripted colonists with classic militia rifles who come to help the Colonial Liberation Force."
	briefing = list("The cell here asked for help, and you're it. Find the others and do what the cell leader says.")
	needed_faction = FACTION_CLF
	min_players = 2
	roles = list(
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
		/datum/arrival_role/clf_reinforcement,
	)

/datum/arrival_group/cult_cell
	name = "Cult Cell"
	description = "Members of the Cult of Evolution, each with a facehugger in their bag."
	briefing = list("The hive is short of hosts. You're here to change that.")
	needed_faction = FACTION_CULT
	weight = 6
	min_players = 2
	roles = list(
		/datum/arrival_role/cultist/leader,
		/datum/arrival_role/cultist,
		/datum/arrival_role/cultist/medic,
		/datum/arrival_role/cultist,
	)
