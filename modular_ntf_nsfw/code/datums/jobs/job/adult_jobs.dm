// Adult-only jobs, outfits and sex skills moved out of the base job files.
// These are normal job subtypes, so SSjob discovers them automatically.

/datum/job/terragov/squad/slut
	title = SQUAD_SLUT
	paygrade = "E1"
	comm_title = "Slt"
	access = list(ACCESS_MARINE_PREP, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_CARGO, ACCESS_MARINE_LOGISTICS)
	minimal_access = list(ACCESS_MARINE_PREP, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_CARGO, ACCESS_MARINE_LOGISTICS)
	display_order = JOB_DISPLAY_ORDER_SQUAD_SLUT
	outfit = /datum/outfit/job/marine/slut
	skills_type = /datum/skills/slut
	total_positions = -1
	job_flags = JOB_FLAG_LATEJOINABLE|JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_CAN_SEE_ORDERS
	jobworth = list(
		/datum/job/xenomorph = LARVA_POINTS_REGULAR,
		/datum/job/terragov/squad/smartgunner = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/specialist = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/corpsman = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/squad/engineer = SMARTIE_POINTS_REGULAR,
		/datum/job/terragov/silicon/synthetic = SYNTH_POINTS_REGULAR,
		/datum/job/terragov/command/mech_pilot = MECH_POINTS_REGULAR,
	)
	html_description = {"
		<b>Difficulty</b>: Easy<br /><br />
		<b>You answer to the</b> acting Squad Leader<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Crash, Nuclear War, Sovl War<br /><br />
		Corporate Council's standard mercenaries with a little bit more training on the unusual kind, while you are not a morale officer you still have extra duties to upheld.
		<br /><br />
		<b>Duty</b>: Carry out orders made by your acting Squad Leader, deal with any threats that oppose your corporation, increase morale.
	"}
	minimap_icon = "slut"

/datum/job/terragov/squad/slut/after_spawn(mob/living/carbon/new_mob, mob/user, latejoin = FALSE)
	. = ..()
	if(!ishuman(new_mob))
		return
	var/mob/living/carbon/human/new_human = new_mob
	var/playtime_mins = user?.client?.get_exp(title)
	if(!playtime_mins || playtime_mins < 1 )
		return
	switch(playtime_mins)
		if(0 to 600) // starting
			new_human.wear_id.paygrade = "E1"
		if(601 to 6000) // 10hrs
			new_human.wear_id.paygrade = "E2"
		if(6001 to 18000) // 100 hrs
			new_human.wear_id.paygrade = "E3"
		if(18001 to 60000) // 300 hrs
			new_human.wear_id.paygrade = "E3E"
		if(60001 to INFINITY) // 1000 hrs
			new_human.wear_id.paygrade = "E8" //If you play way too much NTC. 1000 hours.

/datum/job/terragov/squad/slut/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"\nYou are a rank-and-file marine of the corpo council with a twist, your job is to be a marine yet also a 'trench-wive' or well, if you are a male 'trench-husband'? Spread those legs! Ooh-rah!"}
/datum/outfit/job/marine/slut
	name = SQUAD_SLUT
	jobtype = /datum/job/terragov/squad/slut

	id = /obj/item/card/id/dogtag
/datum/job/som/squad/slut
	title = SOM_SQUAD_SLUT
	access = list(ACCESS_SOM_DEFAULT, ACCESS_SOM_REQUESITIONS)
	paygrade = "SOM_E1"
	comm_title = "Slt"
	minimap_icon = "slut"
	display_order = JOB_DISPLAY_ORDER_SQUAD_MARINE
	total_positions = -1
	job_flags = JOB_FLAG_LATEJOINABLE|JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_CAN_SEE_ORDERS
	outfit = /datum/outfit/job/som/squad/slut
	skills_type = /datum/skills/slut
	jobworth = list(
		/datum/job/xenomorph = LARVA_POINTS_REGULAR,
		/datum/job/som/squad/veteran = VETERAN_POINTS_REGULAR,
	)
	html_description = {"
		<b>Difficulty</b>: Easy<br /><br />
		<b>You answer to the</b> acting Squad Leader<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Combat patrol and Sensor Capture<br /><br /><br />
		The backbone of the Sons of Mars are their rank and file marines, trained and equipped to fight the conventional military of their former oppressors. They are fitted with the standard arsenal that the SOM offers, equipped with traditional projectile weaponry as well are less common but more deadly volkite weapons as the SOM's industry allows. They’re often high in numbers and divided into squads, but they’re the lowest ranking individuals, with a low degree of skill, not adapt to engineering or medical roles. Still, they are not limited to the arsenal they can take on the field to deal whatever threat that lurks against the Sons of Mars.
		<br /><br />
		<b>Duty</b>: Carry out orders made by your acting Squad Leader, deal with any threats that oppose the Sons of Mars.
	"}

/datum/job/som/squad/slut/after_spawn(mob/living/carbon/new_mob, mob/user, latejoin = FALSE)
	. = ..()
	if(!ishuman(new_mob))
		return
	var/mob/living/carbon/human/new_human = new_mob
	var/playtime_mins = user?.client?.get_exp(title)
	if(!playtime_mins || playtime_mins < 1 )
		return
	switch(playtime_mins)
		if(0 to 600) // starting
			new_human.wear_id.paygrade = "SOM_E1"
		if(601 to 6000) // 10hrs
			new_human.wear_id.paygrade = "SOM_E2"
		if(6001 to 18000) // 100 hrs
			new_human.wear_id.paygrade = "SOM_E3"
		if(18001 to 30000) // 300 hrs
			new_human.wear_id.paygrade = "SOM_E4"
		if(30001 to 60000) // 500 hrs
			new_human.wear_id.paygrade = "SOM_E5"
		if(60001 to INFINITY) // 1000 hrs
			new_human.wear_id.paygrade = "SOM_S1"

/datum/job/som/squad/slut/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"\nYou are a rank-and-file soldier of the Sons of Mars, and that is your strength.
What you lack alone, you gain standing shoulder to shoulder with the men and women of the SOM. For Mars!"}

/datum/outfit/job/som/squad/slut
	name = "SOM Slut"
	jobtype = /datum/job/som/squad/slut

	id = /obj/item/card/id/dogtag/som
/datum/job/cult/breeder
	title = "Cult Offering"
	paygrade = "CLTO"
	comm_title = "CLTO"
	minimap_icon = "CLTO"
	outfit = /datum/outfit/job/cult/breeder
	skills_type = /datum/skills/slut/cult
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	multiple_outfits = FALSE
/datum/outfit/job/cult/breeder
	name = "Cult Offering"
	jobtype = /datum/job/cult/breeder

	id = /obj/item/card/id/disguisable/cult
	ears = /obj/item/radio/headset/distress/dutch
	w_uniform = /obj/item/clothing/under/lewd/gear_harness
	shoes = /obj/item/clothing/shoes/marine/clf/full
	belt = /obj/item/storage/holster/t19/full
	r_pocket = /obj/item/flashlight
	l_pocket = /obj/item/storage/pouch/medkit/firstaid
	back = /obj/item/storage/backpack/marine/satchel

/datum/outfit/job/cult/breeder/post_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	. = ..()
	H.equip_to_slot_or_del(new /obj/item/stack/medical/heal_pack/gauze, SLOT_IN_BACKPACK)
	H.equip_to_slot_or_del(new /obj/item/stack/medical/heal_pack/ointment, SLOT_IN_BACKPACK)
	H.equip_to_slot_or_del(new /obj/item/reagent_containers/hypospray/autoinjector/peridaxon_plus, SLOT_IN_BACKPACK)
	H.equip_to_slot_or_del(new /obj/item/tool/crowbar/red, SLOT_IN_BACKPACK)
	H.equip_to_slot_or_del(new /obj/item/storage/box/MRE, SLOT_IN_BACKPACK)
	H.equip_to_slot_or_del(new /obj/item/reagent_containers/food/snacks/monkeycube/wrapped, SLOT_IN_BELT)
	H.equip_to_slot_or_del(new /obj/item/reagent_containers/food/snacks/monkeycube/wrapped, SLOT_IN_BELT)
/datum/job/survivor/stripper
	title = "Stripper Colonist"
	skills_type = /datum/skills/civilian/survivor
	outfit = /datum/outfit/job/survivor/stripper
/datum/outfit/job/survivor/stripper
	name = "Stripper Colonist"
	jobtype = /datum/job/survivor/stripper

	w_uniform = /obj/item/clothing/under/lewd/stripper
	shoes = /obj/item/clothing/shoes/high_heels/red
	back =  /obj/item/storage/backpack/satchel
	head = /obj/item/clothing/head/bunny_ears
	backpack_contents = list(
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
	)
/datum/skills/slut
	name = SQUAD_SLUT
	sex = SKILL_SEX_EXPERT

/datum/skills/slut/cult
	name = "Cult Offering"

// Adult job spawn landmarks moved with their job datums. These are also the
// landmark types still referenced by the existing maps.
/obj/effect/landmark/start/job/squadslut
	icon_state = "PFC"
	job = /datum/job/terragov/squad/slut

/obj/effect/landmark/start/job/cult/breeder
	icon_state = "Shaft Miner"
	job = /datum/job/cult/breeder
