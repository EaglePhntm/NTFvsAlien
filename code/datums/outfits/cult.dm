//the base loadout for all Cultists
/datum/outfit/job/cult/standard
	name = "Cultist"
	jobtype = /datum/job/cult/standard

	id = /obj/item/card/id/disguisable/cult
	ears = /obj/item/radio/headset/distress/dutch
	w_uniform = /obj/item/clothing/under/colonist/webbing
	shoes = /obj/item/clothing/shoes/marine/clf/full
	wear_suit = /obj/item/clothing/suit/modular/cult/cultist_robe
	gloves = /obj/item/clothing/gloves/black
	r_pocket = /obj/item/storage/pouch/medical_injectors/firstaid
	back = /obj/item/storage/backpack/satchel

	backpack_contents = list(
		/obj/item/tool/crowbar/red = 1,
		/obj/item/storage/box/MRE = 1,
		/obj/item/explosive/grenade/incendiary/molotov = 2,
		/obj/item/storage/box/m94 = 1,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
	)


/datum/outfit/job/cult/standard/uzi
	back = /obj/item/storage/backpack
	belt = /obj/item/storage/belt/knifepouch
	suit_store = /obj/item/weapon/gun/smg/uzi/mag_harness

/datum/outfit/job/cult/standard/uzi/update_contents()
	backpack_contents += list(
		/obj/item/storage/box/m94 = 1,
		/obj/item/ammo_magazine/smg/uzi/extended = 6,
	)


/datum/outfit/job/cult/standard/skorpion
	back = /obj/item/storage/backpack
	belt = /obj/item/weapon/gun/shotgun/double/sawn
	suit_store = /obj/item/weapon/gun/smg/skorpion/mag_harness

/datum/outfit/job/cult/standard/skorpion/update_contents()
	backpack_contents += list(
		/obj/item/ammo_magazine/handful/buckshot = 2,
		/obj/item/ammo_magazine/smg/skorpion = 7,
	)


/datum/outfit/job/cult/standard/knives
	belt = /obj/item/storage/belt/knifepouch
	suit_store = /obj/item/storage/holster/blade/machete/full
	l_pocket = /obj/item/storage/pouch/pistol
	l_pocket_contents = list(
		/obj/item/weapon/gun/pistol/vsd_pistol = 1,
	)

	backpack_contents = list(
		/obj/item/tool/crowbar/red = 1,
		/obj/item/storage/box/MRE = 1,
		/obj/item/ammo_magazine/pistol/vsd_pistol = 3,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)


/datum/outfit/job/cult/standard/shotgun
	belt = /obj/item/storage/belt/shotgun
	suit_store = /obj/item/weapon/gun/shotgun/pump/standard
	belt_contents = list(
		/obj/item/ammo_magazine/handful/buckshot = 7,
		/obj/item/ammo_magazine/handful/flechette = 7,
	)

/datum/outfit/job/cult/standard/shotgun/update_contents()
	backpack_contents += list(
		/obj/item/storage/box/m94 = 1,
		/obj/item/explosive/plastique = 1,
		/obj/item/stack/sheet/metal/medium_stack = 1,
	)


/datum/outfit/job/cult/standard/fanatic
	back = /obj/item/storage/backpack
	head = /obj/item/clothing/head/headband/rambo
	wear_suit = /obj/item/clothing/suit/storage/marine/boomvest/fast
	l_hand = /obj/item/clothing/suit/modular/cult/cultist_robe
	belt = /obj/item/weapon/gun/shotgun/double/sawn
	suit_store = /obj/item/weapon/gun/smg/skorpion/mag_harness

/datum/outfit/job/cult/standard/fanatic/update_contents()
	backpack_contents += list(
		/obj/item/ammo_magazine/handful/buckshot = 2,
		/obj/item/explosive/grenade/phosphorus/upp = 1,
		/obj/item/ammo_magazine/smg/skorpion = 5,
	)


/datum/outfit/job/cult/standard/som_smg
	belt = /obj/item/storage/belt/marine/som
	suit_store = /obj/item/weapon/gun/smg/som/basic
	belt_contents = list(
		/obj/item/ammo_magazine/smg/som = 6,
	)

/datum/outfit/job/cult/standard/som_smg/update_contents()
	backpack_contents += list(
		/obj/item/storage/box/m94 = 1,
		/obj/item/explosive/plastique = 1,
		/obj/item/stack/sheet/metal/medium_stack = 1,
	)


/datum/outfit/job/cult/standard/garand
	belt = /obj/item/storage/belt/marine/som
	suit_store = /obj/item/weapon/gun/rifle/garand
	belt_contents = list(
		/obj/item/ammo_magazine/rifle/garand = 6,
	)

/datum/outfit/job/cult/standard/garand/update_contents()
	backpack_contents += list(
		/obj/item/storage/box/m94 = 1,
		/obj/item/explosive/plastique = 1,
		/obj/item/stack/sheet/metal/medium_stack = 1,
	)


//The base loadout for all Cultist Champions
/datum/outfit/job/cult/specialist
	name = "Cultist Champion"
	jobtype = /datum/job/cult/specialist

	id = /obj/item/card/id/disguisable/cult
	belt = /obj/item/storage/belt/marine
	ears = /obj/item/radio/headset/distress/dutch
	w_uniform = /obj/item/clothing/under/colonist/webbing
	shoes = /obj/item/clothing/shoes/marine/clf/full
	wear_suit = /obj/item/clothing/suit/modular/cult/cultist_robe
	gloves = /obj/item/clothing/gloves/black
	head = /obj/item/clothing/head/helmet/marine
	r_pocket = /obj/item/storage/pouch/pistol
	l_pocket = /obj/item/storage/pouch/medical_injectors/firstaid
	back = /obj/item/storage/backpack/cultpack

	backpack_contents = list(
		/obj/item/storage/box/MRE = 1,
		/obj/item/tool/crowbar/red = 1,
		/obj/item/stack/throwing_knife = 1,
		/obj/item/explosive/plastique = 1,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
	)

	r_pocket_contents = list(
		/obj/item/weapon/gun/pistol/highpower = 1,
	)

/datum/outfit/job/cult/specialist/shade
	back = /obj/item/storage/backpack/marine/satchel/scout_cloak/cult
	suit_store = /obj/item/weapon/gun/smg/skorpion/silenced

	belt_contents = list(
		/obj/item/ammo_magazine/smg/skorpion = 6,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/smokebomb/cloak = 3,
	)


/datum/outfit/job/cult/specialist/watcher
	back = /obj/item/storage/backpack/marine/satchel/scout_cloak/sniper/cult
	suit_store = /obj/item/weapon/gun/rifle/chambered/silenced
	glasses = /obj/item/clothing/glasses/night_vision

	belt_contents = list(
		/obj/item/ammo_magazine/rifle/chamberedrifle = 6,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/smokebomb/cloak = 3,
	)


/datum/outfit/job/cult/specialist/flayer
	back = /obj/item/storage/backpack/marine/satchel/scout_cloak/cult
	suit_store = /obj/item/weapon/gun/shotgun/pump/trenchgun
	belt = /obj/item/storage/belt/shotgun

	belt_contents = list(
		/obj/item/ammo_magazine/handful/buckshot = 9,
		/obj/item/ammo_magazine/handful/flechette = 5,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/smokebomb/cloak = 3,
	)


//the base loadout for all Cultist Sect Leaders
/datum/outfit/job/cult/leader
	name = "Cultist Sect Leader"
	jobtype = /datum/job/cult/leader

	id = /obj/item/card/id/disguisable/cult
	belt = /obj/item/storage/belt/marine
	ears = /obj/item/radio/headset/distress/dutch
	w_uniform = /obj/item/clothing/under/colonist/webbing
	shoes = /obj/item/clothing/shoes/marine/clf/full
	wear_suit = /obj/item/clothing/suit/modular/cult/cultist_robe
	gloves = /obj/item/clothing/gloves/black
	head = /obj/item/clothing/head/militia
	glasses = /obj/item/clothing/glasses/hud/health
	r_pocket = /obj/item/storage/pouch/pistol
	l_pocket = /obj/item/storage/pouch/medical_injectors/firstaid
	back = /obj/item/storage/backpack/lightpack

	backpack_contents = list(
		/obj/item/radio = 1,
		/obj/item/stack/sheet/metal/medium_stack = 1,
		/obj/item/storage/box/MRE = 1,
		/obj/item/tool/crowbar/red = 1,
		/obj/item/storage/box/m94 = 2,
		/obj/item/explosive/grenade/incendiary/molotov = 2,
		/obj/item/ammo_magazine/pistol/highpower = 2,
		/obj/item/explosive/plastique = 2,
		/obj/item/binoculars = 1,
		/obj/item/radio = 1,
	)

	r_pocket_contents = list(
		/obj/item/weapon/gun/pistol/highpower = 1,
	)


/datum/outfit/job/cult/leader/assault_carbine
	suit_store = /obj/item/weapon/gun/rifle/icc_assaultcarbine

	belt_contents = list(
		/obj/item/ammo_magazine/rifle/icc_assaultcarbine = 6,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)


/datum/outfit/job/cult/leader/carbine
	suit_store = /obj/item/weapon/gun/rifle/som_carbine/black/silenced
	belt = /obj/item/storage/belt/marine/som

	belt_contents = list(
		/obj/item/ammo_magazine/rifle/mpi_km/carbine/black = 6,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)


/datum/outfit/job/cult/leader/pdw
	suit_store = /obj/item/weapon/gun/smg/icc_pdw

	belt_contents = list(
		/obj/item/ammo_magazine/smg/icc_pdw = 6,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)


/datum/outfit/job/cult/leader/uzi
	suit_store = /obj/item/weapon/gun/smg/uzi/silenced

	belt_contents = list(
		/obj/item/ammo_magazine/smg/uzi/extended = 6,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)


/datum/outfit/job/cult/leader/trenchgun
	suit_store = /obj/item/weapon/gun/shotgun/pump/trenchgun
	belt = /obj/item/storage/belt/shotgun

	belt_contents = list(
		/obj/item/ammo_magazine/handful/buckshot = 9,
		/obj/item/ammo_magazine/handful/flechette = 5,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 2,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)

/datum/outfit/job/civilian/synthetic/cult
	name = SYNTHETIC
	jobtype = /datum/job/cult/silicon/synthetic

	id = /obj/item/card/id/disguisable/cult
	belt = /obj/item/storage/belt/utility/full
	ears = /obj/item/radio/headset/distress/dutch
	w_uniform = /obj/item/clothing/under/rank/synthetic
	shoes = /obj/item/clothing/shoes/white
	gloves = /obj/item/clothing/gloves/insulated
	r_pocket = /obj/item/storage/pouch/general/medium
	l_pocket = /obj/item/storage/pouch/general/medium

/datum/outfit/job/cult/mo
	name = "Cultist Archmender"
	jobtype = /datum/job/cult/mo

	id = /obj/item/card/id/disguisable/cult
	w_uniform = /obj/item/clothing/under/rank/medical/blue
	wear_suit = /obj/item/clothing/suit/modular/cult/cultist_robe
	shoes = /obj/item/clothing/shoes/marine/clf/full
	back = /obj/item/storage/backpack/lightpack
	gloves = /obj/item/clothing/gloves/latex
	glasses = /obj/item/clothing/glasses/hud/health
	r_pocket = /obj/item/storage/pouch/surgery
	l_pocket = /obj/item/storage/pouch/medical_injectors/icc/medic
	belt = /obj/item/storage/belt/lifesaver/icc/full
	mask = /obj/item/clothing/mask/surgical
	ears = /obj/item/radio/headset/distress/dutch

	backpack_contents = list(
		/obj/item/defibrillator = 1,
		/obj/item/roller = 1,
		/obj/item/storage/box/MRE = 1,
		/obj/item/tool/crowbar/red = 1,
		/obj/item/tweezers = 1,
	)

/datum/outfit/job/cult/messiah
	id = /obj/item/card/id/disguisable/cult
	belt = /obj/item/storage/belt/marine
	ears = /obj/item/radio/headset/distress/dutch
	w_uniform = /obj/item/clothing/under/colonist/webbing
	shoes = /obj/item/clothing/shoes/marine/clf/full
	wear_suit = /obj/item/clothing/suit/modular/cult/cultist_robe
	gloves = /obj/item/clothing/gloves/black
	head = /obj/item/clothing/head/collectable/xenom
	glasses = /obj/item/clothing/glasses/hud/health
	r_pocket = /obj/item/storage/pouch/pistol
	l_pocket = /obj/item/storage/pouch/medical_injectors/firstaid
	back = /obj/item/storage/backpack/lightpack

	backpack_contents = list(
		/obj/item/radio = 1,
		/obj/item/stack/sheet/metal/medium_stack = 1,
		/obj/item/storage/box/MRE = 1,
		/obj/item/tool/crowbar/red = 1,
		/obj/item/storage/box/m94 = 2,
		/obj/item/ammo_magazine/pistol/highpower = 2,
		/obj/item/binoculars = 1,
	)

	r_pocket_contents = list(
		/obj/item/weapon/gun/pistol/highpower = 1,
	)

	webbing_contents = list(
		/obj/item/explosive/grenade/stick = 4,
		/obj/item/explosive/grenade/smokebomb = 1,
	)

/obj/item/clothing/suit/modular/cult
	name = "cult robes"
	icon = 'icons/obj/clothing/suits/suits.dmi'
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/clothing/suits_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/clothing/suits_right.dmi',
	)
	attachments_allowed = list(
// Armor Modules
		/obj/item/armor_module/module/better_shoulder_lamp,
		/obj/item/armor_module/module/valkyrie_autodoc,
		/obj/item/armor_module/module/fire_proof,
		/obj/item/armor_module/module/tyr_extra_armor,
		/obj/item/armor_module/module/tyr_extra_armor/mark1,
		/obj/item/armor_module/module/mimir_environment_protection,
		/obj/item/armor_module/module/mimir_environment_protection/mark1,
		/obj/item/armor_module/module/hlin_explosive_armor,
		/obj/item/armor_module/module/ballistic_armor,
		/obj/item/armor_module/module/chemsystem,
		/obj/item/armor_module/module/knight,
		/obj/item/armor_module/module/eshield,
		/obj/item/armor_module/module/eshield/som,
		/obj/item/armor_module/module/eshield/som/overclocked,
		/obj/item/armor_module/module/mimir_environment_protection/som,
		/obj/item/armor_module/module/knight/som,
		/obj/item/armor_module/module/tyr_extra_armor/som,
		/obj/item/armor_module/module/fire_proof/som,
		/obj/item/armor_module/module/valkyrie_autodoc/som,
		/obj/item/armor_module/module/mirage,
		/obj/item/armor_module/module/armorlock,
// Storage Modules
		/obj/item/armor_module/storage/general,
		/obj/item/armor_module/storage/ammo_mag,
		/obj/item/armor_module/storage/engineering,
		/obj/item/armor_module/storage/medical,
		/obj/item/armor_module/storage/general/som,
		/obj/item/armor_module/storage/engineering/som,
		/obj/item/armor_module/storage/medical/som,
		/obj/item/armor_module/storage/injector,
		/obj/item/armor_module/storage/grenade,
		/obj/item/armor_module/storage/integrated,
		/obj/item/armor_module/armor/badge,
	)
	soft_armor = MARINE_ARMOR_LIGHT
	slowdown = SLOWDOWN_ARMOR_LIGHT

/obj/item/clothing/suit/modular/cult/cultist_robe
	name = "cultist robes"
	desc = "Heavy, royal purple robes threaded with psychic amplifiers and weird, bulbous lenses. Do not machine wash."
	icon_state = "psyamp"
	worn_icon_state = "psyamp"

/obj/item/clothing/suit/modular/cult/techpriest_robe
	name = "Techpriest Robes"
	desc = "Praise the omnissiah!"
	icon_state = "tp_bodyrobes"
	worn_icon_state = "tp_bodyrobes"
