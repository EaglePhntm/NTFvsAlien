//Colonist
/datum/job/colonist
	title = "Colonist"
	paygrade = "C"
	outfit = /datum/outfit/job/other/colonist

/datum/outfit/job/other/colonist
	name = "Colonist"
	jobtype = /datum/job/colonist

	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/marine
	l_pocket = /obj/item/storage/pouch/general/large
	r_pocket = /obj/item/radio


//Passenger
/datum/job/passenger
	title = "Passenger"
	paygrade = "C"


//Pizza Deliverer
/datum/job/pizza
	title = "Pizza Deliverer"
	access = ALL_MARINE_ACCESS
	minimal_access = ALL_MARINE_ACCESS
	outfit = /datum/outfit/job/other/pizza


/datum/outfit/job/other/pizza
	name = "Pizza Deliverer"
	jobtype = /datum/job/pizza

	id = /obj/item/card/id/silver
	w_uniform = /obj/item/clothing/under/pizza
	belt = /obj/item/weapon/gun/pistol/holdout
	shoes = /obj/item/clothing/shoes/red
	gloves = /obj/item/clothing/gloves/black
	head = /obj/item/clothing/head/soft/red
	r_pocket = /obj/item/radio
	l_pocket = /obj/item/ammo_magazine/pistol/holdout
	back = /obj/item/storage/backpack/lightpack
	r_hand = /obj/item/pizzabox/random

	backpack_contents = list(
		/obj/item/pizzabox/random = 4,
		/obj/item/reagent_containers/food/drinks/cans/dr_gibb = 1,
		/obj/item/reagent_containers/food/drinks/cans/cola = 1,
		/obj/item/reagent_containers/food/drinks/cans/space_mountain_wind = 1,
	)

//Spatial Agent
/datum/job/spatial_agent
	title = "Spatial Agent"
	access = ALL_ACCESS
	minimal_access = ALL_ACCESS
	skills_type = /datum/skills/spatial_agent
	outfit = /datum/outfit/job/other/spatial_agent
	faction = FACTION_SPATIAL_AGENT

/datum/job/spatial_agent/after_spawn(mob/living/H, mob/M, latejoin = FALSE)
	. = ..()
	H.grant_language(/datum/language/xenocommon)

/datum/outfit/job/other/spatial_agent
	name = "Spatial Agent"
	jobtype = /datum/job/spatial_agent

	id = /obj/item/card/id/silver
	w_uniform = /obj/item/clothing/under/rank/centcom_commander/sa
	belt = /obj/item/storage/belt/utility/full
	shoes = /obj/item/clothing/shoes/marinechief/sa
	gloves = /obj/item/clothing/gloves/marine/officer/chief/sa
	glasses = /obj/item/clothing/glasses/hud/sa/nodrop
	back = /obj/item/storage/backpack/marine/satchel

/datum/job/spatial_agent/galaxy_red
	outfit = /datum/outfit/job/other/spatial_agent/galaxy_red

/datum/outfit/job/other/spatial_agent/galaxy_red
	w_uniform = /obj/item/clothing/under/liaison_suit/galaxy_red
	belt = null
	back = null

/datum/job/spatial_agent/galaxy_blue
	outfit = /datum/outfit/job/other/spatial_agent/galaxy_blue

/datum/outfit/job/other/spatial_agent/galaxy_blue
	w_uniform = /obj/item/clothing/under/liaison_suit/galaxy_blue
	belt = null
	back = null

/datum/job/spatial_agent/xeno_suit
	outfit = /datum/outfit/job/other/spatial_agent/xeno_suit

/datum/outfit/job/other/spatial_agent/xeno_suit
	head = /obj/item/clothing/head/xenos
	wear_suit = /obj/item/clothing/suit/xenos

/datum/job/spatial_agent/marine_officer
	outfit = /datum/outfit/job/other/spatial_agent/marine_officer

/datum/outfit/job/other/spatial_agent/marine_officer
	w_uniform = /obj/item/clothing/under/marine/officer/bridge
	head = /obj/item/clothing/head/beret/marine
	belt = /obj/item/storage/holster/belt/pistol/m4a3/officer
	back = null
	shoes = /obj/item/clothing/shoes/marine/full

/datum/job/zombie
	title = "Zombie"
	faction = FACTION_HOSTILE

/datum/job/other/prisoner
	title = "Prisoner"
	paygrade = "Psnr"
	comm_title = "Psnr"
	outfit = /datum/outfit/job/prisoner
	supervisors = "Corpsec Officers"
	display_order = JOB_DISPLAY_ORDER_PRISONER
	skills_type = /datum/skills/civilian
	total_positions = -1
	selection_color = "#e69704"
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_ADDTOMANIFEST
	job_category = JOB_CAT_CIVILIAN


/datum/outfit/job/prisoner
	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/rank/prisoner
	shoes = /obj/item/clothing/shoes/orange
	ears = /obj/item/radio/headset/mainship

/datum/job/other/prisonersom
	title = "SOM Prisoner"
	paygrade = "Psnr"
	comm_title = "Psnr"
	outfit = /datum/outfit/job/prisonersom
	supervisors = "The SOM"
	skills_type = /datum/skills/civilian
	total_positions = -1
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_ADDTOMANIFEST
	job_category = JOB_CAT_CIVILIAN

/datum/outfit/job/prisonersom
	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/rank/prisoner
	shoes = /obj/item/clothing/shoes/orange
	ears = /obj/item/radio/headset

/datum/job/other/prisonercult
	title = "Cult Prisoner"
	paygrade = "Psnr"
	comm_title = "Psnr"
	outfit = /datum/outfit/job/prisonercult
	supervisors = "The Cult of Evolution"
	skills_type = /datum/skills/civilian
	total_positions = -1
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_OVERRIDELATEJOINSPAWN|JOB_FLAG_ADDTOMANIFEST
	job_category = JOB_CAT_CIVILIAN

/datum/outfit/job/prisonercult
	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/rank/prisoner
	shoes = /obj/item/clothing/shoes/orange
	ears = /obj/item/radio/headset

/datum/job/worker
	title = "Worker"
	paygrade = "Wrkr"
	comm_title = "Wrkr"
	outfit = /datum/outfit/job/worker
	supervisors = "Ninetails Corp"
	access = list(ACCESS_MARINE_ENGINEERING, ACCESS_MARINE_PREP, ACCESS_MARINE_MEDBAY, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_LOGISTICS, ACCESS_MARINE_CARGO,  ACCESS_CIVILIAN_ENGINEERING)
	minimal_access = list(ACCESS_MARINE_ENGINEERING, ACCESS_MARINE_PREP, ACCESS_MARINE_MEDBAY, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_LOGISTICS, ACCESS_MARINE_CARGO,  ACCESS_CIVILIAN_ENGINEERING)
	skills_type = /datum/skills/civilian/worker
	total_positions = -1
	selection_color = "#f3f70c"
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST
	faction = FACTION_TERRAGOV
	job_category = JOB_CAT_CIVILIAN


/datum/outfit/job/worker
	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/marine
	l_pocket = /obj/item/storage/pouch/tools/full
	r_pocket = /obj/item/storage/pouch/general/large
	ears = /obj/item/radio/headset/mainship

/datum/job/worker/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"\nYou are a versatile worker with wide access among the ship/base,
	you can use a worker locker to get equipped and use your access to pick and do a job within the ship,
	you could be anything from a janitor to a mess technician, positions are limitless."}

//Morale officer
/datum/job/moraleofficer
	title = "Morale Officer"
	paygrade = "MO"
	comm_title = "MO"
	outfit = /datum/outfit/job/mo
	supervisors = "Ninetails Corp"
	access = list(ACCESS_MARINE_PREP)
	minimal_access = list(ACCESS_MARINE_PREP, ACCESS_MARINE_DROPSHIP)
	skills_type = /datum/skills/civilian/mo
	total_positions = -1
	selection_color = "#ef0cf7"
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST
	faction = FACTION_TERRAGOV
	job_category = JOB_CAT_CIVILIAN


/datum/outfit/job/mo
	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/marine/officer/logistics
	shoes = /obj/item/clothing/shoes/marine
	l_pocket = /obj/item/storage/pouch/general/large
	ears = /obj/item/radio/headset/mainship

/datum/job/moraleofficer/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"\nYou are a 'Morale Officer', tasked with keeping the crew in good spirits and providing psychological support. While you are not meant to fight, you can deploy for more effective morale support."}
/datum/job/terragov/offduty
	title = "Off Duty"
	paygrade = "C"
	comm_title = "C"
	outfit = /datum/outfit/job/offduty
	supervisors = "Ninetails Corp"
	access = list(ACCESS_MARINE_ENGINEERING, ACCESS_MARINE_PREP, ACCESS_MARINE_MEDBAY, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_LOGISTICS, ACCESS_MARINE_CARGO,  ACCESS_CIVILIAN_ENGINEERING)
	minimal_access = list(ACCESS_MARINE_ENGINEERING, ACCESS_MARINE_PREP, ACCESS_MARINE_MEDBAY, ACCESS_MARINE_DROPSHIP, ACCESS_MARINE_LOGISTICS, ACCESS_MARINE_CARGO,  ACCESS_CIVILIAN_ENGINEERING)
	skills_type = /datum/skills
	total_positions = -1
	job_flags = JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_LATEJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST
	faction = FACTION_TERRAGOV
	job_category = JOB_CAT_CIVILIAN


/datum/outfit/job/offduty
	id = /obj/item/card/id
	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/marine/full
	l_hand = /obj/item/paper/jobnamer
	belt = /obj/item/storage/holster/belt/pistol/g22
	ears = /obj/item/radio/headset/mainship

/datum/job/terragov/offduty/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>[title] Information</b>")]")
	. += {"\nYou are an off-duty employee of Ninetails, you have access to most of the station but you are not expected to do much with it."}

/obj/item/paper/jobnamer
	name = "Job papers"
	icon_state = "paper_words"

/obj/item/paper/jobnamer/attack_self(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	var/jobtitle = tgui_input_text(H, "Pick a job title", "Job Title", null, 14, FALSE, FALSE)
	if(jobtitle == "" || jobtitle == null)
		return
	var/obj/item/card/id/id_data = H.wear_id
	if(!istype(id_data, /obj/item/card/id))
		return
	id_data.assignment = "[jobtitle]"
	id_data.update_label()
	qdel(src)
