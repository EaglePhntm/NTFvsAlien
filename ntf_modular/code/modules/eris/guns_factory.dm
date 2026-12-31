/**
 * Factory-made and handmade guns from CEV-Eris. Names, descriptions and sprites are theirs.
 * Original: code/modules/projectiles/guns/ in discordia-space/CEV-Eris (AGPL v3).
 * Each one works like the gun of ours that comes closest and takes its ammo, since we don't have their calibers.
 * Damage follows how strong Eris made it next to its other guns of that kind.
 */
#define ERIS_GUN_SPRITES list(\
	slot_l_hand_str = 'ntf_modular/icons/eris/guns/factory_left.dmi', \
	slot_r_hand_str = 'ntf_modular/icons/eris/guns/factory_right.dmi', \
	slot_back_str = 'ntf_modular/icons/eris/guns/factory_back.dmi', \
	slot_s_store_str = 'ntf_modular/icons/eris/guns/factory_suit.dmi')

/obj/item/weapon/gun/smg/uzi/atreides
	name = "FS SMG .35 Auto \"Atreides\""
	desc = "The Atreides is a replica of an old and popular SMG. Cheap and mass produced generic self-defence weapon. The overall design is so generic that it is neither considered good nor bad in comparison to other firearms. It takes ammo for the SMG-2 submachinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "atreides"
	worn_icon_state = "atreides"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.95

/obj/item/weapon/gun/smg/m25/c20r
	name = "S SMG .35 \"C-20r\""
	desc = "The C-20r is a lightweight and robust bullpup SMG of ancient design, for when you REALLY need someone dead. Famous as most used SMG by criminal organizations of various sorts. Was recently reverse-engineered by Moebius almost completely from the scratch, introducing gun to the broad masses of customers. This one however, is original. Has a '\"Scarborough Arms\" - Per falcis, per pravitas' buttstock stamp. It takes ammo for the SMG-25 submachinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "c20r"
	worn_icon_state = "c20r"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.05

/obj/item/weapon/gun/smg/m25/c20m
	name = "ML SMG .35 \"C-20M\""
	desc = "The C-20M is a Moebius copy of the famous C-20r, a lightweight and robust bullpup SMG of ancient design. Famous as most used SMG by criminal organizations of various sorts. It takes ammo for the SMG-25 submachinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "c20m"
	worn_icon_state = "c20m"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.05

/obj/item/weapon/gun/smg/standard_heavysmg/drozd
	name = "Excelsior SMG .40 Magnum \"Drozd\""
	desc = "An excellent fully automatic Heavy SMG. Rifled to take a larger caliber than a typical submachine gun, but unlike other heavy SMGs makes use of increased caliber to achieve excellent armor penetration capabilities. Suffers a bit less from poor recoil control and has worse than average fire rate. It takes ammo for the SMG-45 heavy submachinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "drozd"
	worn_icon_state = "drozd"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.95

/obj/item/weapon/gun/smg/vsd_pdw/zoric
	name = "SA SMG .40 Magnum \"Zoric\""
	desc = "A Heavy Submachine Gun made by \"Serbian Arms\", for paramilitary and private security use. Rifled to take a larger caliber than a typical submachine gun, it boasts a greater impact, but suffers from poor recoil control and worse than average armor penetration capabilities as a result. Has worse than average fire rate. It takes ammo for the C17 Riot PDW."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "zoric"
	worn_icon_state = "zoric"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.05

/obj/item/weapon/gun/smg/skorpion/molly
	name = "FS MP .35 Auto \"Molly\""
	desc = "An experimental pistol featuring a 3 and 6-round hyperburst, designed as a middle ground between SMGs and Pistols. Primarily employed in CQC scenarios or as a civilian self defence tool. It takes ammo for the CZ-81 submachinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "molly"
	worn_icon_state = "molly"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.84

/obj/item/weapon/gun/smg/uzi/slaught_o_matic
	name = "FS HG .35 Auto \"Slaught-o-Matic\""
	desc = "This disposable plastic handgun is mass-produced by Frozen Star for civilian use. It often is used by street urchin, thugs, or terrorists on a budget. For what it's worth, it's not an awful handgun - but you only get one magazine before the gun locks up and becomes useless."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "slaught_o_matic"
	worn_icon_state = "slaught_o_matic"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.84

/obj/item/weapon/gun/smg/mp7/straylight
	name = "FS SMG .35 Auto \"Straylight\""
	desc = "A compact, lightweight and cheap rapid-firing submachine gun. In past was primarily used for testing ammunition and weapon modifications, nowadays mass produced for IH security forces. Suffers from poor recoil control and underperforming ballistic impact, but makes up for this through sheer firerate. Especially effective with rubber ammunition. It takes ammo for the SMG-27 submachinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "straylight"
	worn_icon_state = "straylight"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.9

/obj/item/weapon/gun/smg/vsd_pdw/nezha
	name = "OS Type 62 PDW .40 \"Nezha\""
	desc = "A compact and powerful prototype PDW typically issued to high ranking officials and spies. Unwieldy, but extremely deadly, this is the perfect gun for self defense and urban warfare. It takes ammo for the C17 Riot PDW."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "nezha"
	worn_icon_state = "nezha"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.16

/obj/item/weapon/gun/rifle/standard_carbine/sol
	name = "FS CAR .25 CS \"Sol\""
	desc = "A standard-issue weapon used by Ironhammer operatives. Compact and reliable. It takes ammo for the AR-18 Kauser carbine."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "sol"
	worn_icon_state = "sol"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.96

/obj/item/weapon/gun/rifle/standard_carbine/zuosui
	name = "OS Type 47 CAR .25 CS \"Zuosui\""
	desc = "A boxy carbine of One Star origin designed for special forces. There is a giant suppressor attached to it. It takes ammo for the AR-18 Kauser carbine."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "zuosui"
	worn_icon_state = "zuosui"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.04

/obj/item/weapon/gun/rifle/m41a/dallas
	name = "PAR .25 CS \"Dallas\""
	desc = "Dallas is a pulse-action air-cooled automatic assault rifle made by unknown manufacturer. This weapon is very rare, but deadly efficient. It's used by elite mercenaries, assassins or bald marines. It takes ammo for the PR-11 pulse rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "dallas"
	worn_icon_state = "dallas"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.13

/obj/item/weapon/gun/rifle/lmg_d/l6_saw
	name = "L6 SAW"
	desc = "A rather traditionally made L6 SAW with a pleasantly lacquered wooden pistol grip. This one is unmarked. It takes ammo for the lMG-D light machinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "l6_saw"
	worn_icon_state = "l6_saw"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.13
	fire_animation = null

/obj/item/weapon/gun/rifle/lmg_d/pk
	name = "Pulemyot Kalashnikova"
	desc = "\"Kalashnikov's Machinegun\", a well preserved and maintained antique weapon of war. It takes ammo for the lMG-D light machinegun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "pk"
	worn_icon_state = "pk"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.13
	fire_animation = null

/obj/item/weapon/gun/rifle/standard_lmg/takeshi
	name = "FS LMG .25 CS Takeshi"
	desc = "The \"Takeshi LMG\" is FS's answer to PMC's needs for mass supression and meat grinding, a fine oiled machine of war and death. It takes ammo for the MG-42 Kauser light machine gun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "takeshi"
	worn_icon_state = "takeshi"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.04

/obj/item/weapon/gun/rifle/standard_gpmg/maxim
	name = "Excelsior HMG .30 \"Maxim\""
	desc = "A bulky yet versatile gun, the Maxim has been used in ships, turrets, and by hand. It takes ammo for the MG-60 Raummetall general purpose machine gun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "maxim"
	worn_icon_state = "maxim"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.22
	fire_animation = null

/obj/item/weapon/gun/rifle/mkh/sts35
	name = "OR SDF AR .30 \"STS-35\""
	desc = "The rugged STS-35 is a durable automatic weapon, made by Oberth Republic Self Defence Force. Extremely efficient rifle design that was put in service right before collapse of the Republic, this weapon can be found almost anywhere in the galaxy by now. It takes ammo for the MKH-98 storm rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "sts35"
	worn_icon_state = "sts35"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.96

/obj/item/weapon/gun/rifle/som_carbine/type_17
	name = "OS AR .30 \"Type 17\""
	desc = "An older model One Star assault rifle. A reliable, if unintuitive, design. It takes ammo for the V-34 carbine."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "type_17"
	worn_icon_state = "type_17"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.94

/obj/item/weapon/gun/smg/val/vintorez
	name = "Excelsior .20 \"Vintorez\""
	desc = "This gun is a copy of a design from a country that no longer exists. It is still highly prized for its armor piercing capabilities. The design was made to be able to fit long magazine alongside the standard ones. It takes ammo for the RA-VAL submachine gun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "vintorez"
	worn_icon_state = "vintorez"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/rifle/m16/z8
	name = "OR CAR .20 \"Z8 Bulldog\""
	desc = "The Z8 Bulldog is an older bullpup carbine model, made by \"Oberth Republic\". It includes an underbarrel grenade launcher which is compatible with most modern grenade types. It takes ammo for the FN M16A4 assault rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "z8"
	worn_icon_state = "z8"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.2

/obj/item/weapon/gun/rifle/mpi_km/excelsior
	name = "Excelsior Car .30 \"Kalashnikov\""
	desc = "Weapon of the oppressed, oppressors, and extremists of all flavours. This is a copy of an ancient semi-automatic rifle. If it won't fire, percussive maintenance should get it working again. It is known for its easy maintenance, and low price. It takes ammo for the MPi-KM assault rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "excelsior"
	worn_icon_state = "excelsior"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.87

/obj/item/weapon/gun/rifle/mpi_km/vipr
	name = "FS AR .30 \"Vipr\""
	desc = "Weapon of the oppressed, oppressors, and extremists of all flavours. This is a copy of an ancient semi-automatic rifle. If it won't fire, percussive maintenance should get it working again. It is known for its easy maintenance, and low price. It takes ammo for the MPi-KM assault rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "vipr"
	worn_icon_state = "vipr"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.87

/obj/item/weapon/gun/rifle/mpi_km/venger
	name = "FS AR .30 \"Venger\""
	desc = "Weapon of the oppressed, oppressors, and extremists of all flavours. This is a copy of an ancient semi-automatic rifle. If it won't fire, percussive maintenance should get it working again. It is known for its easy maintenance, and low price. It takes ammo for the MPi-KM assault rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "venger"
	worn_icon_state = "venger"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.87

/obj/item/weapon/gun/rifle/mpi_km/krinkov
	name = "SA AR .30 \"Krinkov\""
	desc = "Weapon of the oppressed, oppressors, and extremists of all flavours. This is a copy of an ancient semi-automatic rifle. If it won't fire, percussive maintenance should get it working again. It is known for its easy maintenance, and low price. It takes ammo for the MPi-KM assault rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "krinkov"
	worn_icon_state = "krinkov"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.87

/obj/item/weapon/gun/rifle/mpi_km/sermak
	name = "MS AR .30 \"Sermak\""
	desc = "Weapon of the oppressed, oppressors, and extremists of all flavours. This is a copy of an ancient semi-automatic rifle. If it won't fire, percussive maintenance should get it working again. It is known for its easy maintenance, and low price. This crude copy shows just how forgiving the design can be. It takes ammo for the MPi-KM assault rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "sermak"
	worn_icon_state = "sermak"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.87

/obj/item/weapon/gun/rifle/khm4/wintermute
	name = "\"Wintermute\""
	desc = "A high end military grade assault rifle, designed as a modern ballistic infantry weapon. Primarily used by and produced for IH troops. The design was made to be able to fit long magazine alongside the standard ones. It takes ammo for the K&H M4 subcarbine."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "wintermute"
	worn_icon_state = "wintermute"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.96

/obj/item/weapon/gun/pistol/rt3/mk58
	name = "\"Mk58\""
	desc = "The NT Mk58 is a cheap, ubiquitous sidearm, that was produced by a NanoTrasen subsidiary. It takes ammo for the RT-3 target pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "mk58"
	worn_icon_state = "mk58"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1

/obj/item/weapon/gun/rifle/standard_dmr/kovacs
	name = "SA BR .30 \"Kovacs\""
	desc = "The \"Kovacs\" is a refined battle rifle fit for taking down tough targets. This extremely efficient rifle design has gone into disuse over the years but still sees use by mercenaries. It takes ammo for the DMR-37 SCA designated marksman rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "kovacs"
	worn_icon_state = "kovacs"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.22

/obj/item/weapon/gun/pistol/m1911/colt
	name = "FS HG .35 Auto \"Colt M1911\""
	desc = "A cheap knock-off of a Colt M1911. It takes ammo for the P-1911 service pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "colt"
	worn_icon_state = "colt"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.33

/obj/item/weapon/gun/pistol/standard_pocketpistol/giskard
	name = "FS HG .35 Auto \"Giskard\""
	desc = "A popular \"Frozen Star\" brand pocket pistol chambered for the ubiquitous .35 auto round. It takes ammo for the P-17 pocket pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "giskard"
	worn_icon_state = "giskard"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.92
	fire_animation = null

/obj/item/weapon/gun/pistol/vp70/olivaw
	name = "FS MP .35 Auto \"Olivaw\""
	desc = "A popular \"Frozen Star\" machine pistol. This one has a two-round burst-fire mode and is chambered for .35 auto. It can use normal and high capacity magazines. It takes ammo for the MK88 Mod 4 combat pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "olivaw"
	worn_icon_state = "olivaw"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.92

/obj/item/weapon/gun/pistol/standard_pistol/paco
	name = "FS HG .35 Auto \"Paco\""
	desc = "A modern and reliable sidearm for the soldier in the field. Commonly issued as a sidearm to Ironhammer Operatives. It takes ammo for the P-14 pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "paco"
	worn_icon_state = "paco"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1

/obj/item/weapon/gun/pistol/g22/clarissa
	name = "S HG .35 Auto \"Clarissa\""
	desc = "A small, easily concealable, but somewhat underpowered gun. It takes ammo for the P-22 pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "clarissa"
	worn_icon_state = "clarissa"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.77
	fire_animation = null

/obj/item/weapon/gun/pistol/standard_pocketpistol/makarov
	name = "Excelsior .35 Auto \"Makarov\""
	desc = "Old-designed pistol of space communists. Small and easily concealable. It takes ammo for the P-17 pocket pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "makarov"
	worn_icon_state = "makarov"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.15
	fire_animation = null

/obj/item/weapon/gun/pistol/g22/anne
	name = "ML HG .35 Auto \"Anne\""
	desc = "Self-loading pistol of Syndicate design rebranded by Moebius Laboratories. It takes ammo for the P-22 pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "anne"
	worn_icon_state = "anne"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.77
	fire_animation = null

/obj/item/weapon/gun/pistol/heavy/avasarala
	name = "NT HG .40 Magnum \"Avasarala\""
	desc = "An obvious replica of an old Earth \"Desert Eagle\". Robust and straight, this is a gun for a leader, not just an officer. It takes ammo for the Desert Eagle pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "avasarala"
	worn_icon_state = "avasarala"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.15

/obj/item/weapon/gun/pistol/highpower/lamia
	name = "FS HG .40 Magnum \"Lamia\""
	desc = "FS HG .40 Magnum \"Lamia\", a heavy pistol of Ironhammer enforcers. It takes ammo for the Highpower automag."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "lamia"
	worn_icon_state = "lamia"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.1

/obj/item/weapon/gun/pistol/mk100_gyrojet/zeus_gyro
	name = "NT GP \"Zeus\""
	desc = "A bulky pistol designed to fire self-propelled rounds. It takes ammo for the MK100 mod 5 Suppresor gyrojet pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "zeus_gyro"
	worn_icon_state = "zeus_gyro"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.77

/obj/item/weapon/gun/pistol/standard_heavypistol/mandella
	name = "OR HG .25 CS \"Mandella\""
	desc = "A rugged, robust operator handgun with inbuilt silencer. Built to have enhanced armor penetration abilities. It takes ammo for the P-23 service pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "mandella"
	worn_icon_state = "mandella"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.23

/obj/item/weapon/gun/pistol/vsd_pistol/mozhu
	name = "OS Type 90 HG .35 Auto \"Mozhu\""
	desc = "Highly advanced gauss pistol manufactured by One Star right before it's collapse. It takes ammo for the C96 pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "mozhu"
	worn_icon_state = "mozhu"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.92

/obj/item/weapon/gun/pistol/c99/tranq/artemis
	name = "Z-H P \"Artemis\""
	desc = "Zeng-Hu Pharmaceutical's entry into the arms market, the Z-H P Artemis is a gas-powered dart gun capable of delivering chemical cocktails swiftly across short distances. It takes ammo for the Korovin PK-9 pistol."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "artemis"
	worn_icon_state = "artemis"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1

/obj/item/weapon/gun/revolver/standard_revolver/miller
	name = "FS REV .40 Magnum \"Miller\""
	desc = "The \"Frozen Star\" \"Miller\" is a revolver of choice when you absolutely, positively need to make a hole in someone. It takes ammo for the R-44 combat revolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "miller"
	worn_icon_state = "miller"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.1

/obj/item/weapon/gun/revolver/standard_revolver/weird
	name = "Weird Revolver"
	desc = "This is an artistically-made revolver. It takes ammo for the R-44 combat revolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "weird"
	worn_icon_state = "weird"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.97

/obj/item/weapon/gun/revolver/small/capgun
	name = "FS REV .357 \"Miller\""
	desc = "Looks almost like the real thing! Ages 8 and up. The caps make a lot of noise and nothing else."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "capgun"
	worn_icon_state = "capgun"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0

/obj/item/weapon/gun/revolver/cmb/consul
	name = "FS REV .40 Magnum \"Consul\""
	desc = "When you badly need this case to be closed. It takes ammo for the CMB autorevolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "consul"
	worn_icon_state = "consul"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.98

/obj/item/weapon/gun/revolver/standard_magnum/deckard
	name = "FS REV .40 Magnum \"Deckard\""
	desc = "A rare, custom-built revolver. Use when there is no time for Voight-Kampff test. It takes ammo for the R-76 KC magnum."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "deckard"
	worn_icon_state = "deckard"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.93
	fire_animation = null

/obj/item/weapon/gun/revolver/small/havelock
	name = "FS REV .35 Auto \"Havelock\""
	desc = "A cheap Frozen Star knock-off of a Smith & Wesson Model 10. It takes ammo for the FFA Rebota revolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "havelock"
	worn_icon_state = "havelock"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.1

/obj/item/weapon/gun/revolver/upp/hornet
	name = "OR REV .20 \"LBR-8 Hornet\""
	desc = "An attempt by Oberth to replicate lost syndicate tech. In order to achieve satisfactory ballistic performance, it sports an usually long barrel and overpressurized chamber. It takes ammo for the N-Y 7.62mm revolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "hornet"
	worn_icon_state = "hornet"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.01

/obj/item/weapon/gun/revolver/mateba/eris_mateba
	name = "FS REV .40 Magnum \"Mateba\""
	desc = "Very old, reliable hand-cannon with a robust design. This is a gun for a real officer, not just a self-proclaimed \"leader\". Revolver of choice when you want to put someone down. Permanently. It takes ammo for the R-24 Mateba autorevolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "eris_mateba"
	worn_icon_state = "eris_mateba"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.1
	fire_animation = null

/obj/item/weapon/gun/revolver/small/sky_driver
	name = "S REV .35 Auto \"Sky Driver\""
	desc = "Old, Syndicate revolver made on lost tech before the Corporate war. It takes ammo for the FFA Rebota revolver."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "sky_driver"
	worn_icon_state = "sky_driver"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.9

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/kardashev
	name = "Excelsior BR .30 \"Kardashev-Mosin\""
	desc = "Weapon for hunting, or endless trench warfare. If you're on a budget, it's a darn good rifle for just about everything. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "kardashev"
	worn_icon_state = "kardashev"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/novakovic
	name = "SA BR .30 \"Novakovic\""
	desc = "Weapon for hunting, or endless trench warfare. If you're on a budget, it's a darn good rifle for just about everything. This copy, in fact, is a reverse-engineered poor-quality copy of a more perfect copy of an ancient rifle. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "novakovic"
	worn_icon_state = "novakovic"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/bolt/kadmin
	name = "FS BR .20 \"Kadmin\""
	desc = "Weapon for hunting, or endless coastal warfare. A replica of an ancient bolt action known for its easy maintenance and low price. This is mounted with a scope, for ranges longer than a maintenance tunnel. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "kadmin"
	worn_icon_state = "kadmin"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/arasaka
	name = "FS BR .20 \"Arasaka\""
	desc = "Weapon for hunting, or endless coastal warfare. A replica of a replica, this simple, low-cost bolt-action rifle offers superb armor-piercing short of anti-materiel rounds. This is mounted with a short scope, for ranges mildly longer than a maintenance tunnel. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "arasaka"
	worn_icon_state = "arasaka"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/obrez
	name = "sawn-off Excelsior BR .30 \"Kardashev-Mosin\""
	desc = "Weapon for hunting, or endless trench warfare. This one has been sawed down into an \"Obrez\" style. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "obrez"
	worn_icon_state = "obrez"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/obrez_novakovic
	name = "sawn-off SA BR .30 \"Novakovic\""
	desc = "Weapon for hunting, or endless trench warfare. This one has been sawed down into an \"Obrez\" style. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "obrez_novakovic"
	worn_icon_state = "obrez_novakovic"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/obrez_riose
	name = "sawn-off HM BR \"Riose\""
	desc = "Weapon for hunting, or endless trench warfare. This one has been sawed down into an \"Obrez\" style. It takes loose 7.62x54mmR rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "obrez_riose"
	worn_icon_state = "obrez_riose"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/lever/svengali
	name = "FS BR .40 \"Svengali\""
	desc = "A perfect modernization of an old earth classic hailing popular use with gun ho lawmen and bounty hunters. Marketed as the number one choice for crack shots on Oberth colonies and large vessels. It takes loose .44 magnum rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "svengali"
	worn_icon_state = "svengali"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/lever/svengali_sawn
	name = "sawn-off FS BR .40 \"Svengali\""
	desc = "A perfect modernization of an old earth classic hailing popular use with gun ho lawmen and bounty hunters. Marketed as the number one choice for crack shots on Oberth colonies and large vessels. It takes loose .44 magnum rounds."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "svengali_sawn"
	worn_icon_state = "svengali_sawn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3

/obj/item/weapon/gun/shotgun/pump/trenchgun/sogekihei
	name = "FS BR \"Sogekihei\""
	desc = "A refined weapon for the lawmen who wants to get up close and personal. When you need someone to have a closed casket funeral! It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "sogekihei"
	worn_icon_state = "sogekihei"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.15
	cock_animation = null

/obj/item/weapon/gun/shotgun/pump/trenchgun/sogekihei_sawn
	name = "sawn-off FS BR \"Sogekihei\""
	desc = "A refined weapon for the lawmen who wants to get up close and personal. When you need someone to have a closed casket funeral! It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "sogekihei_sawn"
	worn_icon_state = "sogekihei_sawn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.15
	cock_animation = null

/obj/item/weapon/gun/rifle/icc_autoshotgun/bojevic
	name = "SA SG \"Bojevic\""
	desc = "Semi-auto, half polymer, all serbian. It's magazine-fed shotgun designed for close quarters combat, nicknamed 'Striker' by boarding parties. Robust and reliable design allows you to swap magazines on go and dump as many shells at your foes as you want... if you could manage recoil, of course. Compatible only with special M12 8-round drum magazines. It takes ammo for the ML-41A autoshotgun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "bojevic"
	worn_icon_state = "bojevic"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.41

/obj/item/weapon/gun/rifle/icc_autoshotgun/yaoguai
	name = "OS Type 21 SG \"Yaoguai\""
	desc = "An early model shotgun used by One Star. It is compact with a sawn down barrel and no stock, and designed for police use in megacities. Its recoil kicks badly but the stopping power is worth it. Its fed from drum magazines. It takes ammo for the ML-41A autoshotgun."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "yaoguai"
	worn_icon_state = "yaoguai"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.48

/obj/item/weapon/gun/shotgun/combat/bull
	name = "FS SG \"Bull\""
	desc = "A \"Frozen Star\" double-barreled pump-action shotgun. Marvel of engineering, this gun is often used by Ironhammer tactical units. Due to shorter than usual barrels, damage are somewhat lower and recoil kicks slightly harder, but possibility to fire two barrels at once overshadows all bad design flaws. Can hold up to 7+2 shells. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "bull"
	worn_icon_state = "bull"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.57

/obj/item/weapon/gun/shotgun/double/eris_double
	name = "double-barreled shotgun"
	desc = "An immortal classic. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "eris_double"
	worn_icon_state = "eris_double"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.67

/obj/item/weapon/gun/shotgun/double/sawn/eris_sawn
	name = "sawn-off shotgun"
	desc = "Omar's coming! It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "eris_sawn"
	worn_icon_state = "eris_sawn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.67

/obj/item/weapon/gun/shotgun/pump/kammerer
	name = "FS SG \"Kammerer\""
	desc = "When an old Remington design meets modern materials, this is the result. A favourite weapon of militia forces throughout many worlds. Can hold up to 4+1 shells in its tube. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "kammerer"
	worn_icon_state = "kammerer"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.95

/obj/item/weapon/gun/shotgun/pump/kammerer_sawn
	name = "sawn-off FS SG \"Kammerer\""
	desc = "When an old Remington design meets a hacksaw, this is the result. Hacked up, sawn down, and ready to rob a liquor store. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "kammerer_sawn"
	worn_icon_state = "kammerer_sawn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.95

/obj/item/weapon/gun/shotgun/pump/cmb/gladstone
	name = "FS SG \"Gladstone\""
	desc = "It is a next-generation Frozen Star shotgun intended as a cost-effective competitor to the aging NT \"Regulator 1000\". It has a semi-rifled lightweight full-length barrel which gives it exceptional projectile velocity and armor piercing capabilites with slugs, with a high-capacity magazine tube below it. Can hold up to 9+1 shells in a tube magazine. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "gladstone"
	worn_icon_state = "gladstone"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.57

/obj/item/weapon/gun/shotgun/pump/sh23/ks23
	name = "Excelsior SG KS-23"
	desc = "Karabin Spetsialniy, designed by Excelsior for cheap crowd control for their agents, made with reused anti-aircraft barrels. It takes 6 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "ks23"
	worn_icon_state = "ks23"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.14

/obj/item/weapon/gun/shotgun/pump/t35/regulator
	name = "NT SG \"Regulator 1000\""
	desc = "Designed for close quarters combat, the Regulator is widely regarded as a weapon of choice for repelling boarders. Some may say that it's too old, but it actually proved itself useful. Can hold up to 7+1 shells in tube magazine. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "regulator"
	worn_icon_state = "regulator"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.05
	cock_animation = null

/obj/item/weapon/gun/shotgun/pump/t35/regulator_army
	name = "NT SG \"Regulator M1000\""
	desc = "Designed for close quarters combat, the Regulator is widely regarded as a weapon of choice for repelling boarders. Some may say that it's too old, but it actually proved itself useful. This is a military model with lightweight-yet-durable plastic and rubber parts. Can hold up to 7+1 shells in tube magazine. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "regulator_army"
	worn_icon_state = "regulator_army"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.05
	cock_animation = null

/obj/item/weapon/gun/rifle/chambered/unscoped/hristov
	name = "SA AMR .60 \"Hristov\""
	desc = "A portable anti-armour rifle, fitted with a night-vision scope, it was originally designed for use against armoured exosuits. It is capable of punching through windows and non-reinforced walls with ease, but suffers from overpenetration at close range. Fires armor piercing .60 shells. Can be upgraded using thermal glasses. It takes ammo for the SR-127 Bauer bolt action rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "hristov"
	worn_icon_state = "hristov"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1.3
	cock_animation = null

/obj/item/weapon/gun/launcher/rocket/recoillessrifle/rpg17
	name = "RPG-17"
	desc = "A modified ancient rocket-propelled grenade launcher, this design is centuries old, but well preserved. Modification altered gun mechanism to take much more compact, but sligtly less devastating in close quaters rockets and remove backfire. Their priming and proplusion was altered too for more robust speed, so it has strong recoil. It takes ammo for the RL-160 recoilless rifle."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "rpg17"
	worn_icon_state = "rpg17"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1

/obj/item/weapon/gun/grenade_launcher/multinade_launcher/protector
	name = "NT GL \"Protector\""
	desc = "A bulky pump-action grenade launcher. Holds up to 6 grenades in a revolving magazine. It takes the same grenades as our launchers."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "protector"
	worn_icon_state = "protector"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1
	fire_animation = null

/obj/item/weapon/gun/grenade_launcher/multinade_launcher/lenar
	name = "FS GL \"Lenar\""
	desc = "A more than bulky pump-action grenade launcher. Holds up to 6 grenades in a revolving magazine. It takes the same grenades as our launchers."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "lenar"
	worn_icon_state = "lenar"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1
	fire_animation = null

/obj/item/weapon/gun/grenade_launcher/multinade_launcher/china_lake
	name = "China Lake"
	desc = "This centuries-old design was recently rediscovered and adapted for use in modern battlefields. Working similar to a pump-action combat shotgun, its light weight and robust design quickly made it a popular weapon. It takes the same grenades as our launchers."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "china_lake"
	worn_icon_state = "china_lake"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1
	fire_animation = null
	max_chamber_items = 2

/obj/item/weapon/gun/grenade_launcher/single_shot/civil_disobedience
	name = "HM GL \"Civil Disobedience\""
	desc = "Your own homemade China Lake. Best used to inform the powers that be of your displeasure with the system. It takes the same grenades as our launchers."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "civil_disobedience"
	worn_icon_state = "civil_disobedience"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1

/obj/item/weapon/gun/grenade_launcher/single_shot/flare/flare_gun
	name = "flare gun"
	desc = "Flare gun made of cheap plastic. Now, where did all those gun-toting madmen get to? It takes flares."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "flare_gun"
	worn_icon_state = "flare_gun"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 1

/obj/item/weapon/gun/shotgun/double/sawn/flare_shotgun
	name = "reinforced flare gun"
	desc = "Flare gun made of cheap plastic, repurposed to fire shotgun shells. It takes 12 gauge shells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "flare_shotgun"
	worn_icon_state = "flare_shotgun"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.53
	max_chamber_items = 1

/obj/item/weapon/gun/energy/lasgun/lasrifle/lightfall
	name = "NT LG \"Lightfall\""
	desc = "\"NeoTheology\" brand laser carbine. Deadly and radiant, like the ire of God it represents. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "lightfall"
	worn_icon_state = "lightfall"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "lightfall"
	fire_delay = 0.3 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine
	rounds_per_shot = 15
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/cog
	name = "OS LG \"Cog\""
	desc = "A One Star cheaply produced laser gun. In the distant past - this was the main weapon of low-rank police forces, billions of copies of this gun were made. They are ubiquitous. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "cog"
	worn_icon_state = "cog"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "cog"
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine
	rounds_per_shot = 20
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/cog_sawn
	name = "sawn down OS LG \"Cog\""
	desc = "A modified One Star cheaply produced laser gun. In the distant past - this was the main weapon of low-rank police forces, and thus widely used by criminals. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "cog_sawn"
	worn_icon_state = "cog_sawn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "cog_sawn"
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol
	rounds_per_shot = 24
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/destiny
	name = "NT LG \"Destiny\""
	desc = "This weapon is old, yet still robust and reliable. It's marked with old Nanotrasen brand, a distant reminder of what this corporation was, before the Church took control of everything. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "destiny"
	worn_icon_state = "destiny"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "destiny"
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/overcharge
	rounds_per_shot = 30
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/retina_burn
	name = "HM LG \"Retina Burn\""
	desc = "A somewhat power inefficient makeshift laser carbine, but shockingly reliable. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "retina_burn"
	worn_icon_state = "retina_burn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "retina_burn"
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine
	rounds_per_shot = 25
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/scorcher
	name = "HM LG \"Scorcher\""
	desc = "A heavy makeshift laser pistol, trades off some power and efficiency for ease of storage and use. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "scorcher"
	worn_icon_state = "scorcher"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "scorcher"
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/autolaser/burst
	rounds_per_shot = 20
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8
	burst_amount = 2
	burst_delay = 0.1 SECONDS
	gun_firemode = GUN_FIREMODE_BURSTFIRE
	gun_firemode_list = list(GUN_FIREMODE_BURSTFIRE)

/obj/item/weapon/gun/energy/lasgun/lasrifle/lasblender
	name = "HM Disco Vazer \"Lasblender\""
	desc = "This conversion of the \"Atreides\" enables it to shoot lasers. Unlike in other laser weapons, the process of creating a laser is based on a chain reaction of localized micro-explosions.While this method is charge-effective, the chain-reaction makes the gun always fire in bursts. Sometimes jokingly called the \"Disco Vazer\". It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "lasblender"
	worn_icon_state = "lasblender"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "lasblender"
	fire_delay = 0.2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/disco
	rounds_per_shot = 9
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8
	burst_amount = 8
	burst_delay = 0.05 SECONDS
	extra_delay = 0.4 SECONDS
	gun_firemode = GUN_FIREMODE_BURSTFIRE
	gun_firemode_list = list(GUN_FIREMODE_BURSTFIRE, GUN_FIREMODE_AUTOMATIC)

/obj/item/weapon/gun/energy/lasgun/lasrifle/laser_cannon
	name = "Prototype: laser cannon"
	desc = "With the laser cannon, the lasing medium is enclosed in a tube lined with uranium-235 and subjected to high neutron flux in a nuclear reactor core. This incredible technology may help YOU achieve high excitation rates with small laser volumes! It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "laser_cannon"
	worn_icon_state = "laser_cannon"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "laser_cannon"
	fire_delay = 2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/pulsebolt
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/svalinn
	name = "NT LP \"Svalinn\""
	desc = "\"NeoTheology\" brand disposable laser pistol. Small and easily concealable, it's still a reasonable punch for a laser weapon. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "svalinn"
	worn_icon_state = "svalinn"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "svalinn"
	fire_delay = 0.3 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol
	rounds_per_shot = 20
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/spider_rose
	name = "FS PDW E \"Spider Rose\""
	desc = "Spider Rose is a versatile energy based sidearm, capable of switching between low and high capacity projectile settings. In other words: Stun or Kill. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "spider_rose"
	worn_icon_state = "spider_rose"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "spider_rose"
	fire_delay = 0.3 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	mode_list = list(
		"Stun" = /datum/lasrifle/eris/spider_rose/stun,
		"Kill" = /datum/lasrifle/eris/spider_rose/kill,
	)
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/datum/lasrifle/eris/spider_rose/stun
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 50
	fire_delay = 0.3 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "spider_rose"
	message_to_user = "You set it to stun."
	radial_icon_state = "laser_disabler"

/datum/lasrifle/eris/spider_rose/kill
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol
	rounds_per_shot = 24
	fire_delay = 0.3 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "spider_rose_kill"
	message_to_user = "You set it to kill."
	radial_icon_state = "laser"

/obj/item/weapon/gun/energy/lasgun/lasrifle/martin
	name = "FS PDW E \"Martin\""
	desc = "Martin is essentialy downscaled Spider Rose, made for IH employees and civilians to use it as personal self defence weapon. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "martin"
	worn_icon_state = "martin"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "martin"
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	mode_list = list(
		"Stun" = /datum/lasrifle/eris/martin/stun,
		"Kill" = /datum/lasrifle/eris/martin/kill,
	)
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 60
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/datum/lasrifle/eris/martin/stun
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 60
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "martin"
	message_to_user = "You set it to stun."
	radial_icon_state = "laser_disabler"

/datum/lasrifle/eris/martin/kill
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol
	rounds_per_shot = 33
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "martin_kill"
	message_to_user = "You set it to kill."
	radial_icon_state = "laser"

/obj/item/weapon/gun/energy/lasgun/lasrifle/nuclear
	name = "Prototype: advanced energy gun"
	desc = "An energy handgun with an experimental miniaturized reactor. Able to fire in two shot bursts. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "nuclear"
	worn_icon_state = "nuclear"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "nuclear"
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	mode_list = list(
		"Stun" = /datum/lasrifle/eris/nuclear/stun,
		"Kill" = /datum/lasrifle/eris/nuclear/kill,
	)
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 30
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/datum/lasrifle/eris/nuclear/stun
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 30
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "nuclear"
	message_to_user = "You set it to stun."
	radial_icon_state = "laser_disabler"

/datum/lasrifle/eris/nuclear/kill
	ammo_datum_type = /datum/ammo/energy/lasgun/marine
	rounds_per_shot = 20
	fire_delay = 0.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "nuclear_kill"
	message_to_user = "You set it to kill."
	radial_icon_state = "laser"

/obj/item/weapon/gun/energy/lasgun/lasrifle/nemesis
	name = "S EC \"Nemesis\""
	desc = "Mini energy crossbow, produced by old Syndicate, discontinued now. A weapon favored by many mercenary stealth specialists. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "nemesis"
	worn_icon_state = "nemesis"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "nemesis"
	fire_delay = 1.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/toxin_bolt
	rounds_per_shot = 100
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/themis
	name = "NT EC \"Themis\""
	desc = "Energy crossbow, produced by NeoTheology. A weapon favored by inquisitorial infiltration teams. There's an inscription on the stock. 'The guilty will be recognized by their mark; so they will be seized by their forelocks and feet.'. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "themis"
	worn_icon_state = "themis"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "themis"
	fire_delay = 2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/toxin_bolt/large
	rounds_per_shot = 100
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/halicon
	name = "NT IR \"Halicon\""
	desc = "The NT IR Halicon is a man-portable anti-armor weapon designed to disable mechanical threats, produced by NeoTheology. Not the best of its type, but gets the job done. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "halicon"
	worn_icon_state = "halicon"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "halicon"
	fire_delay = 1.2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/ion
	rounds_per_shot = 60
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/decloner
	name = "Prototype: biological demolecularisor"
	desc = "A gun that discharges high amounts of controlled radiation to slowly break a target into component elements. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "decloner"
	worn_icon_state = "decloner"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "decloner"
	fire_delay = 0.8 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/declone
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/dominion
	name = "NT PR \"Dominion\""
	desc = "A \"NeoTheology\" weapon that uses advanced plasma generation technology to emit highly controllable blasts of energized matter. Due to its complexity and cost, it is rarely seen in use, except by specialists. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "dominion"
	worn_icon_state = "dominion"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "dominion"
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	mode_list = list(
		"Melt" = /datum/lasrifle/eris/dominion/melt,
		"Impact" = /datum/lasrifle/eris/dominion/impact,
	)
	ammo_datum_type = /datum/ammo/energy/plasma/rifle_standard
	rounds_per_shot = 20
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/datum/lasrifle/eris/dominion/melt
	ammo_datum_type = /datum/ammo/energy/plasma/rifle_standard
	rounds_per_shot = 20
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "dominion"
	message_to_user = "You set it to melt."
	radial_icon_state = "laser"

/datum/lasrifle/eris/dominion/impact
	ammo_datum_type = /datum/ammo/energy/plasma/rifle_marksman
	rounds_per_shot = 40
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	icon_state = "dominion"
	message_to_user = "You set it to impact."
	radial_icon_state = "laser"

/obj/item/weapon/gun/energy/lasgun/lasrifle/purger
	name = "NT PR \"Purger\""
	desc = "A more recent \"NeoTheology\" brand plasma cannon, focused on the superior firepower at the cost of high energy usage. There's an inscription on the stock. 'For those whom the Angels hath cursed: thou wilt find, have no one to help.'. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "purger"
	worn_icon_state = "purger"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "purger"
	fire_delay = 1.2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/plasma/blast/melting
	rounds_per_shot = 60
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/cassad
	name = "FS PR \"Cassad\""
	desc = "\"Frozen Star\" brand energy assault rifle, capable of prolonged combat. When surrender is not an option. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "cassad"
	worn_icon_state = "cassad"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "cassad"
	fire_delay = 0.6 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/plasma/rifle_marksman
	rounds_per_shot = 33
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/brigador
	name = "ML PP \"Brigador\""
	desc = "\"Moebius\" brand energy pistol, for personal overprotection. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "brigador"
	worn_icon_state = "brigador"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "brigador"
	fire_delay = 0.3 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/plasma/smg_standard
	rounds_per_shot = 20
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/shellshock
	name = "OR ESG \"Shellshock\" energy shotgun"
	desc = "An Oberth Republic Self Defence Force design, this mat-fab shotgun tends to burn through cells with use. The matter contained in empty cells can be converted directly into ammunition as well, if the safety bolts are loosened. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "shellshock"
	worn_icon_state = "shellshock"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "shellshock"
	fire_delay = 1.2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/blast
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/valkyrie
	name = "NT MER \"Valkyrie\""
	desc = "\"Valkyrie\" is an older design of Nanotrasen, \"Lightfall\" was based on it. A designated marksman rifle capable of shooting powerful ionized beams, this is a weapon for killing from a distance. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "valkyrie"
	worn_icon_state = "valkyrie"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "valkyrie"
	fire_delay = 1.4 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/sniper
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/zeus
	name = "NT SP \"Zeus\""
	desc = "Also know as stunrevolver. Older and less precise Nanotrasen solution for non-lethal takedowns. This gun has smaller capacity in exchange for S-cells use. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "zeus"
	worn_icon_state = "zeus"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "zeus"
	fire_delay = 0.8 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/taser
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/suez
	name = "ML SP \"Suez\""
	desc = "Also know as stunrevolver. A Moebius copy of the older and less precise Nanotrasen solution for non-lethal takedowns. This gun has smaller capacity in exchange for S-cells use. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "suez"
	worn_icon_state = "suez"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "suez"
	fire_delay = 0.8 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/taser
	rounds_per_shot = 50
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/counselor
	name = "NT SP \"Counselor\""
	desc = "The NT SP \"Counselor\" is a taser gun used for non-lethal takedowns. Used by Nanotrasen security forces before Corporation Wars. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "counselor"
	worn_icon_state = "counselor"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "counselor"
	fire_delay = 0.6 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/pistol/disabler
	rounds_per_shot = 60
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/temperature
	name = "temperature gun"
	desc = "A gun that changes temperatures. It has a small label on the side, \"More extreme temperatures will cost more charge!\" It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "temperature"
	worn_icon_state = "temperature"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "temperature"
	fire_delay = 0.8 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/cold
	rounds_per_shot = 30
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/plasma_pistol_eris
	name = "Prototype: plasma pistol"
	desc = "A specialized firearm designed to fire lethal bolts of plasma. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "plasma_pistol_eris"
	worn_icon_state = "plasma_pistol_eris"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "plasma_pistol_eris"
	fire_delay = 0.5 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/plasma/rifle_standard
	rounds_per_shot = 30
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/eris_xray
	name = "xray laser gun"
	desc = "A high-power laser gun capable of expelling concentrated xray blasts. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "eris_xray"
	worn_icon_state = "eris_xray"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "eris_xray"
	fire_delay = 0.6 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/lasgun/marine/xray
	rounds_per_shot = 37
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/mind_flayer
	name = "Prototype: mind flayer"
	desc = "A cruel weapon designed to break the minds of those it targets, causing sanity loss and mental breakdowns. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "mind_flayer"
	worn_icon_state = "mind_flayer"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "mind_flayer"
	fire_delay = 0.8 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/psychic
	rounds_per_shot = 42
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/psychic_cannon
	name = "Prototype: psychic laser cannon"
	desc = "A laser cannon that attacks the minds of people, causing sanity loss and inducing mental breakdowns. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "psychic_cannon"
	worn_icon_state = "psychic_cannon"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "psychic_cannon"
	fire_delay = 2 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/energy/eris/psychic/heavy
	rounds_per_shot = 60
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

/obj/item/weapon/gun/energy/lasgun/lasrifle/rapid_crossbow
	name = "Rapid Crossbow Device"
	desc = "A hacked and heavily modified RCD. In exchange for losing versitility, it can flash forge its own ammunition using cell charges. It runs on lasrifle cells."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "rapid_crossbow"
	worn_icon_state = "rapid_crossbow"
	worn_icon_list = ERIS_GUN_SPRITES
	inhand_x_dimension = 32
	inhand_y_dimension = 32
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	ammo_level_icon = "rapid_crossbow"
	fire_delay = 0.6 SECONDS
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	ammo_datum_type = /datum/ammo/eris_bolt
	rounds_per_shot = 60
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 8

#undef ERIS_GUN_SPRITES

/// What can turn up, by weight. Sidearms are common, the heavy things are not.
GLOBAL_LIST_INIT(factory_gun_loot, list(
	/obj/item/weapon/gun/smg/uzi/atreides = 3,
	/obj/item/weapon/gun/smg/m25/c20r = 3,
	/obj/item/weapon/gun/smg/m25/c20m = 3,
	/obj/item/weapon/gun/smg/standard_heavysmg/drozd = 3,
	/obj/item/weapon/gun/smg/vsd_pdw/zoric = 3,
	/obj/item/weapon/gun/smg/skorpion/molly = 3,
	/obj/item/weapon/gun/smg/uzi/slaught_o_matic = 3,
	/obj/item/weapon/gun/smg/mp7/straylight = 3,
	/obj/item/weapon/gun/smg/vsd_pdw/nezha = 3,
	/obj/item/weapon/gun/rifle/standard_carbine/sol = 3,
	/obj/item/weapon/gun/rifle/standard_carbine/zuosui = 3,
	/obj/item/weapon/gun/rifle/m41a/dallas = 3,
	/obj/item/weapon/gun/rifle/lmg_d/l6_saw = 1,
	/obj/item/weapon/gun/rifle/lmg_d/pk = 1,
	/obj/item/weapon/gun/rifle/standard_lmg/takeshi = 3,
	/obj/item/weapon/gun/rifle/standard_gpmg/maxim = 1,
	/obj/item/weapon/gun/rifle/mkh/sts35 = 3,
	/obj/item/weapon/gun/rifle/som_carbine/type_17 = 3,
	/obj/item/weapon/gun/smg/val/vintorez = 3,
	/obj/item/weapon/gun/rifle/m16/z8 = 3,
	/obj/item/weapon/gun/rifle/mpi_km/excelsior = 3,
	/obj/item/weapon/gun/rifle/mpi_km/vipr = 3,
	/obj/item/weapon/gun/rifle/mpi_km/venger = 3,
	/obj/item/weapon/gun/rifle/mpi_km/krinkov = 3,
	/obj/item/weapon/gun/rifle/khm4/wintermute = 3,
	/obj/item/weapon/gun/pistol/rt3/mk58 = 6,
	/obj/item/weapon/gun/rifle/standard_dmr/kovacs = 3,
	/obj/item/weapon/gun/pistol/m1911/colt = 6,
	/obj/item/weapon/gun/pistol/standard_pocketpistol/giskard = 6,
	/obj/item/weapon/gun/pistol/vp70/olivaw = 6,
	/obj/item/weapon/gun/pistol/standard_pistol/paco = 6,
	/obj/item/weapon/gun/pistol/g22/clarissa = 6,
	/obj/item/weapon/gun/pistol/standard_pocketpistol/makarov = 6,
	/obj/item/weapon/gun/pistol/g22/anne = 6,
	/obj/item/weapon/gun/pistol/heavy/avasarala = 6,
	/obj/item/weapon/gun/pistol/highpower/lamia = 6,
	/obj/item/weapon/gun/pistol/mk100_gyrojet/zeus_gyro = 6,
	/obj/item/weapon/gun/pistol/standard_heavypistol/mandella = 6,
	/obj/item/weapon/gun/pistol/vsd_pistol/mozhu = 6,
	/obj/item/weapon/gun/pistol/c99/tranq/artemis = 6,
	/obj/item/weapon/gun/revolver/standard_revolver/miller = 6,
	/obj/item/weapon/gun/revolver/standard_revolver/weird = 6,
	/obj/item/weapon/gun/revolver/cmb/consul = 6,
	/obj/item/weapon/gun/revolver/standard_magnum/deckard = 6,
	/obj/item/weapon/gun/revolver/small/havelock = 6,
	/obj/item/weapon/gun/revolver/upp/hornet = 6,
	/obj/item/weapon/gun/revolver/mateba/eris_mateba = 6,
	/obj/item/weapon/gun/revolver/small/sky_driver = 6,
	/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/kardashev = 5,
	/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/novakovic = 5,
	/obj/item/weapon/gun/shotgun/pump/bolt/kadmin = 5,
	/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/arasaka = 5,
	/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/obrez = 5,
	/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/obrez_novakovic = 5,
	/obj/item/weapon/gun/shotgun/pump/lever/svengali = 5,
	/obj/item/weapon/gun/shotgun/pump/lever/svengali_sawn = 5,
	/obj/item/weapon/gun/shotgun/pump/trenchgun/sogekihei = 5,
	/obj/item/weapon/gun/shotgun/pump/trenchgun/sogekihei_sawn = 5,
	/obj/item/weapon/gun/rifle/icc_autoshotgun/bojevic = 3,
	/obj/item/weapon/gun/rifle/icc_autoshotgun/yaoguai = 3,
	/obj/item/weapon/gun/shotgun/combat/bull = 5,
	/obj/item/weapon/gun/shotgun/double/eris_double = 5,
	/obj/item/weapon/gun/shotgun/double/sawn/eris_sawn = 5,
	/obj/item/weapon/gun/shotgun/pump/kammerer = 5,
	/obj/item/weapon/gun/shotgun/pump/kammerer_sawn = 5,
	/obj/item/weapon/gun/shotgun/pump/cmb/gladstone = 5,
	/obj/item/weapon/gun/shotgun/pump/sh23/ks23 = 5,
	/obj/item/weapon/gun/shotgun/pump/t35/regulator = 5,
	/obj/item/weapon/gun/shotgun/pump/t35/regulator_army = 5,
	/obj/item/weapon/gun/rifle/chambered/unscoped/hristov = 1,
	/obj/item/weapon/gun/launcher/rocket/recoillessrifle/rpg17 = 1,
	/obj/item/weapon/gun/grenade_launcher/multinade_launcher/protector = 1,
	/obj/item/weapon/gun/grenade_launcher/multinade_launcher/lenar = 1,
	/obj/item/weapon/gun/grenade_launcher/multinade_launcher/china_lake = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/lightfall = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/cog = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/cog_sawn = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/destiny = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/laser_cannon = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/svalinn = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/spider_rose = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/martin = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/nuclear = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/nemesis = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/themis = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/halicon = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/decloner = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/dominion = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/purger = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/cassad = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/brigador = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/shellshock = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/valkyrie = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/zeus = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/suez = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/counselor = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/temperature = 3,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/plasma_pistol_eris = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/eris_xray = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/mind_flayer = 1,
	/obj/item/weapon/gun/energy/lasgun/lasrifle/psychic_cannon = 1,
))
