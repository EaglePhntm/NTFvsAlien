// Jobs that only arrivals have. Nobody can pick these in the lobby.

/datum/job/survivor/news
	supervisors = "9T News"
	total_positions = 0
	job_flags = JOB_FLAG_ADDTOMANIFEST

/datum/job/survivor/news/camera_operator
	title = "9T Camera Operator"
	outfit = /datum/outfit/job/survivor/news/camera_operator

/datum/job/survivor/news/reporter
	title = "9T Reporter"
	outfit = /datum/outfit/job/survivor/news/reporter

/datum/job/survivor/news/producer
	title = "9T Producer"
	outfit = /datum/outfit/job/survivor/news/producer

/datum/outfit/job/survivor/news
	name = "9T News"
	jobtype = /datum/job/survivor/news

	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/brown
	wear_suit = null
	glasses = null
	belt = null
	r_pocket = /obj/item/hud_tablet/pocket_tv
	l_pocket = /obj/item/flashlight

/datum/outfit/job/survivor/news/camera_operator
	name = "9T Camera Operator"
	jobtype = /datum/job/survivor/news/camera_operator

	head = /obj/item/clothing/head/soft/blue
	r_hand = /obj/item/broadcast_camera
	backpack_contents = list(
		/obj/item/hud_tablet/pocket_tv = 4,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
	)

/datum/outfit/job/survivor/news/reporter
	name = "9T Reporter"
	jobtype = /datum/job/survivor/news/reporter

	w_uniform = /obj/item/clothing/under/suit_jacket/navy
	shoes = /obj/item/clothing/shoes/laceup
	r_hand = /obj/item/radio/news/microphone/stick
	backpack_contents = list(
		/obj/item/taperecorder = 1,
		/obj/item/clipboard = 1,
		/obj/item/tool/pen = 1,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
	)

/datum/outfit/job/survivor/news/producer
	name = "9T Producer"
	jobtype = /datum/job/survivor/news/producer

	w_uniform = /obj/item/clothing/under/suit_jacket/charcoal
	shoes = /obj/item/clothing/shoes/laceup
	l_hand = /obj/item/storage/briefcase/pocket_tvs
	backpack_contents = list(
		/obj/item/radio/news/microphone/stick = 1,
		/obj/item/megaphone = 1,
		/obj/item/camera = 1,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
	)

/obj/item/storage/briefcase/pocket_tvs
	desc = "It says \"9T News\" on the lid."

/obj/item/storage/briefcase/pocket_tvs/PopulateContents()
	for(var/i in 1 to 5)
		new /obj/item/hud_tablet/pocket_tv(src)

/datum/job/survivor/journalist
	title = "Journalist"
	supervisors = "your editor, who is very far away"
	total_positions = 0
	job_flags = JOB_FLAG_ADDTOMANIFEST
	outfit = /datum/outfit/job/survivor/journalist

/datum/outfit/job/survivor/journalist
	name = "Journalist"
	jobtype = /datum/job/survivor/journalist

	w_uniform = /obj/item/clothing/under/suit_jacket/tan
	wear_suit = FALSE
	head = /obj/item/clothing/head/fedora
	shoes = /obj/item/clothing/shoes/laceup
	glasses = FALSE
	belt = FALSE
	l_hand = /obj/item/camera
	r_pocket = /obj/item/tool/pen
	l_pocket = /obj/item/flashlight
	backpack_contents = list(
		/obj/item/camera_film = 2,
		/obj/item/clipboard = 1,
		/obj/item/paper = 6,
		/obj/item/taperecorder = 1,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
	)

/datum/job/survivor/paroled
	title = "Paroled Prisoner"
	supervisors = "the marshals who brought you here"
	total_positions = 0
	job_flags = JOB_FLAG_ADDTOMANIFEST
	outfit = /datum/outfit/job/survivor/paroled

/datum/outfit/job/survivor/paroled
	name = "Paroled Prisoner"
	jobtype = /datum/job/survivor/paroled

	w_uniform = /obj/item/clothing/under/rank/prisoner
	wear_suit = FALSE
	shoes = /obj/item/clothing/shoes/orange
	glasses = FALSE
	belt = FALSE
	r_pocket = FALSE
	l_pocket = /obj/item/storage/wallet

/// CLF fighters who come to help the cell later on. The cell is beaten without them, as they weren't part of it.
/datum/job/clf/reinforcement
	title = "CLF Insurgent"
	total_positions = 0
	job_flags = JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_ADDTOMANIFEST
	outfit = /datum/outfit/job/clf/reinforcement

/datum/job/clf/reinforcement/after_spawn(mob/living/new_member, mob/player, latejoin = FALSE)
	. = ..()
	GLOB.clf_cell.members -= player.mind
	GLOB.clf_cell.recruits |= player.mind

/datum/outfit/job/clf/reinforcement
	name = "CLF Insurgent"
	jobtype = /datum/job/clf/reinforcement

	w_uniform = /obj/item/clothing/under/marine/camo/woodland
	belt = /obj/item/storage/belt/marine/som/mpi
	r_hand = /obj/item/weapon/gun/rifle/mpi_km
	head = /obj/item/clothing/head/modular/m10x/stolen/clf
	mask = /obj/item/clothing/mask/balaclava
	wear_suit = /obj/item/clothing/suit/modular/xenonauten/bulletresistant/vest
	r_pocket = /obj/item/storage/pouch/firstaid/basic
	l_pocket = /obj/item/storage/pouch/survival/full

	backpack_contents = list(
		/obj/item/clothing/tie/armband/insfor = 1,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
		/obj/item/storage/box/MRE/som = 1,
	)
