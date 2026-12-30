/datum/outfit/job/clf
	name = "CLF Fighter"
	jobtype = /datum/job/clf/standard

	id = /obj/item/card/id/disguisable/clf
	ears = /obj/item/radio/headset/survivor/clf
	w_uniform = /obj/item/clothing/under/colonist
	shoes = /obj/item/clothing/shoes/marine/clf
	back = /obj/item/storage/backpack/satchel
	l_pocket = /obj/item/flashlight
	/// Work clothes to pick from, so a cell doesn't dress alike.
	var/list/uniforms = list(
		/obj/item/clothing/under/colonist,
		/obj/item/clothing/under/color/grey,
		/obj/item/clothing/under/color/black,
	)
	backpack_contents = list(
		/obj/item/clf_map = 1,
		/obj/item/clothing/mask/bandanna/green = 1,
		/obj/item/clothing/tie/armband/insfor = 1,
		/obj/item/stack/medical/heal_pack/gauze = 1,
		/obj/item/reagent_containers/food/drinks/cans/waterbottle = 1,
	)

/datum/outfit/job/clf/pre_equip(mob/living/carbon/human/H, visualsOnly = FALSE)
	. = ..()
	w_uniform = pick(uniforms)

/// The ID is a forgery that says they do something harmless.
/datum/outfit/job/clf/handle_id(mob/living/carbon/human/H)
	. = ..()
	var/datum/job/clf/job = H.job
	if(!istype(job))
		return
	H.cover_title = pick(job.cover_titles)
	var/obj/item/card/id/id = H.wear_id
	if(!istype(id))
		return
	id.assignment = H.cover_title
	id.rank = H.cover_title
	id.update_label()

/datum/outfit/job/clf/fighter/sawn_off
	back = /obj/item/storage/backpack
	belt = /obj/item/weapon/gun/shotgun/double/sawn

/datum/outfit/job/clf/fighter/sawn_off/New()
	. = ..()
	backpack_contents[/obj/item/ammo_magazine/handful/buckshot] = 3

/datum/outfit/job/clf/fighter/hunting_rifle
	back = /obj/item/storage/backpack
	r_hand = /obj/item/weapon/gun/shotgun/pump/bolt

/datum/outfit/job/clf/fighter/hunting_rifle/New()
	. = ..()
	backpack_contents[/obj/item/ammo_magazine/rifle/boltclip] = 4

/datum/outfit/job/clf/fighter/revolver
	back = /obj/item/storage/backpack
	belt = /obj/item/weapon/gun/revolver/small

/datum/outfit/job/clf/fighter/revolver/New()
	. = ..()
	backpack_contents[/obj/item/ammo_magazine/revolver/small] = 3

/datum/outfit/job/clf/fighter/holdout
	back = /obj/item/storage/backpack

/datum/outfit/job/clf/fighter/holdout/New()
	. = ..()
	backpack_contents[/obj/item/weapon/gun/pistol/holdout] = 1
	backpack_contents[/obj/item/ammo_magazine/pistol/holdout] = 4
	backpack_contents[/obj/item/explosive/grenade/incendiary/molotov] = 1

/datum/outfit/job/clf/fighter/machete
	belt = /obj/item/weapon/sword/machete

/datum/outfit/job/clf/fighter/machete/New()
	. = ..()
	backpack_contents[/obj/item/explosive/grenade/incendiary/molotov] = 2

/datum/outfit/job/clf/medic
	name = "CLF Medic"
	jobtype = /datum/job/clf/medic
	belt = /obj/item/storage/belt/medical_small
	r_pocket = /obj/item/storage/pouch/firstaid/basic
	l_hand = /obj/item/storage/firstaid/adv
	uniforms = list(/obj/item/clothing/under/rank/medical/blue, /obj/item/clothing/under/rank/medical/green, /obj/item/clothing/under/rank/chemist)

/datum/outfit/job/clf/medic/New()
	. = ..()
	backpack_contents[/obj/item/weapon/gun/pistol/holdout] = 1
	backpack_contents[/obj/item/ammo_magazine/pistol/holdout] = 2

/datum/outfit/job/clf/tech
	name = "CLF Technician"
	jobtype = /datum/job/clf/tech
	belt = /obj/item/storage/belt/utility/full
	back = /obj/item/storage/backpack
	wear_suit = /obj/item/clothing/suit/storage/hazardvest
	uniforms = list(/obj/item/clothing/under/rank/engineer, /obj/item/clothing/under/rank/atmospheric_technician, /obj/item/clothing/under/rank/miner)

/datum/outfit/job/clf/tech/New()
	. = ..()
	backpack_contents[/obj/item/sabotage_charge] = 3
	backpack_contents[/obj/item/explosive/grenade/pipe_bomb] = 2
	backpack_contents[/obj/item/explosive/plastique] = 1
	backpack_contents[/obj/item/explosive/grenade/incendiary/molotov] = 1

/datum/outfit/job/clf/leader
	name = "CLF Cell Leader"
	jobtype = /datum/job/clf/leader
	belt = /obj/item/weapon/gun/smg/icc_pdw
	back = /obj/item/storage/backpack
	wear_suit = /obj/item/clothing/suit/storage/bomber

/datum/outfit/job/clf/leader/New()
	. = ..()
	backpack_contents[/obj/item/ammo_magazine/smg/icc_pdw] = 3
	backpack_contents[/obj/item/binoculars] = 1
	backpack_contents[/obj/item/encryptionkey/clf] = 2

/obj/item/clothing/tie/armband/insfor
	name = "INSFOR armband"
	desc = "An armband, worn by CLF Insurgent Forces to show who is with them. They are literally hydroponics armbands in appearance..."
	icon_state = "hydro"
