// Restore the adult job entries removed from the base game-mode valid-job lists.
/datum/game_mode/set_valid_job_types()
	switch(src.type)
		if(/datum/game_mode/infestation/colony_fall)
			valid_job_types[/datum/job/survivor/stripper] = 4
		if(/datum/game_mode/infestation/colony_fall/prison_fall)
			valid_job_types[/datum/job/survivor/stripper] = 1
		if(/datum/game_mode/infestation/nuclear_war)
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/nuclear_war/plus)
			valid_job_types[/datum/job/clf/breeder] = -1
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life)
			valid_job_types[/datum/job/clf/breeder] = 2
			valid_job_types[/datum/job/som/squad/slut] = 3
			valid_job_types[/datum/job/survivor/stripper] = -1
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/alienonly)
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/alienonly/whiskey_outpost)
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/bloat)
			valid_job_types[/datum/job/clf/breeder] = 2
			valid_job_types[/datum/job/som/squad/slut] = 3
			valid_job_types[/datum/job/survivor/stripper] = -1
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/classic)
			valid_job_types[/datum/job/clf/breeder] = 2
			valid_job_types[/datum/job/som/squad/slut] = 3
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/extended_plus)
			valid_job_types[/datum/job/clf/breeder] = -1
			valid_job_types[/datum/job/survivor/stripper] = -1
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/extended_plus/extended_mini)
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/extended_plus/extended_surv)
			valid_job_types[/datum/job/survivor/stripper] = -1
		if(/datum/game_mode/infestation/secret_of_life/nosub)
			valid_job_types[/datum/job/clf/breeder] = 2
			valid_job_types[/datum/job/som/squad/slut] = 3
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/secret_of_life/ntf_vs_clf)
			valid_job_types[/datum/job/clf/breeder] = -1
			valid_job_types[/datum/job/survivor/stripper] = -1
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/sovl_war)
			valid_job_types[/datum/job/terragov/squad/slut] = -1
		if(/datum/game_mode/infestation/sovl_war/plus)
			valid_job_types[/datum/job/clf/breeder] = -1
			valid_job_types[/datum/job/terragov/squad/slut] = -1
	return ..()

// Restore the adult job titles that belong to the base faction/job experience lists.
/datum/controller/subsystem/job/Initialize()
	if(!(SQUAD_SLUT in GLOB.jobs_marines))
		GLOB.jobs_marines += SQUAD_SLUT
	if(!(SOM_SQUAD_SLUT in GLOB.jobs_som))
		GLOB.jobs_som += SOM_SQUAD_SLUT
	for(var/adult_title in list(SQUAD_SLUT, SOM_SQUAD_SLUT, "Cult Offering"))
		if(!(adult_title in GLOB.jobs_regular_all))
			GLOB.jobs_regular_all += adult_title
	initialize_nsfw_data()
	return ..()