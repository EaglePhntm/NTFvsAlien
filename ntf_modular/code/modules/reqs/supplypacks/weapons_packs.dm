/datum/supply_packs/weapons/ads
	name = "ACADS01 Air Defense System"
	contains = list(/obj/item/storage/box/crate/sentry/ads)
	cost = 300

/datum/supply_packs/weapons/ads_ammo
	name = "ACADS01 air defense system ammunition"
	contains = list(/obj/item/ammo_magazine/sentry/ads_system)
	cost = 50

/datum/supply_packs/weapons/tx55/ap
	name = "AR-18 AP magazine (10x24mm)"
	contains = list(/obj/item/ammo_magazine/rifle/standard_carbine/ap)
	cost = 50

/datum/supply_packs/weapons/dragoon
	name = "Dragoon Mk1 Rapid Engagement Rifle"
	contains = list(/obj/item/weapon/gun/rifle/dragoon)
	cost = 650

/datum/supply_packs/weapons/dragoon_ammo
	name = "Dragoon Mk1 RER stripper clip"
	contains = list(/obj/item/ammo_magazine/rifle/boltclip/dragoon)
	cost = 20

/datum/supply_packs/weapons/dragoon_ammo_pox
	name = "Dragoon Mk1 RER poxomelanin rounds stripper clip"
	contains = list(/obj/item/ammo_magazine/rifle/boltclip/dragoon/pox)
	cost = 100

/datum/supply_packs/weapons/smart_ap_pistol
	name = "TX57 smart pistol"
	contains = list(/obj/item/weapon/gun/pistol/smart_ap_pistol)
	cost = 100

/datum/supply_packs/weapons/smart_ap_pistol_mag
	name = "TX57 smart pistol ammo"
	contains = list(/obj/item/ammo_magazine/pistol/standard_pistol/smart_ap_pistol)
	cost = 5

/datum/supply_packs/weapons/smart_impact_pistol
	name = "TX45 smart autopistol"
	contains = list(/obj/item/weapon/gun/pistol/smart_impact_pistol)
	cost = 125

/datum/supply_packs/weapons/smart_impact_pistol_ammo
	name = "TX45 smart autopistol ammo"
	contains = list(/obj/item/ammo_magazine/pistol/standard_pistol/smart_impact_pistol)
	cost = 5

/datum/supply_packs/weapons/smart_autopistol
	name = "TX28 smart autopistol"
	contains = list(/obj/item/weapon/gun/pistol/smart_fastpistol)
	cost = 175

/datum/supply_packs/weapons/smart_autopistol_ammo
	name = "TX28 smart autopistol ammo"
	contains = list(/obj/item/ammo_magazine/pistol/standard_pistol/smart_fastpistol)
	cost = 5

/datum/supply_packs/weapons/laserweapons
	name = "Standard laser weapon bundle" // Since we can buy an xray laser rifle but not regular ones?
	contains = list(/obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_carbine, //300x4 = 1200 + backpack and pouch
/obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_rifle,
/obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_sniper,
/obj/item/weapon/gun/energy/lasgun/lasrifle/standard_marine_mlaser,
/obj/item/cell/lasgun/volkite/powerpack/marine,
/obj/item/cell/lasgun/volkite/powerpack/marine/backpack,)
	cost = 2000

//factional things down here
/datum/supply_packs/weapons/unity
	name = "NT105 Unity Revolver"
	contains = list(/obj/item/weapon/gun/pistol/xmdivider/ntc)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 100

/datum/supply_packs/weapons/divider
	name = "CC/104 Divider Revolver"
	contains = list(/obj/item/weapon/gun/pistol/xmdivider)
	faction_lock = list(FACTION_VSD)
	cost = 100

/datum/supply_packs/weapons/divider_ammo_incendiary
	name = "CC/104 Divider Revolver incendiary Ammo"
	contains = list(/obj/item/ammo_magazine/pistol/xmdivider)
	faction_lock = list(FACTION_VSD)
	cost = 3

/datum/supply_packs/weapons/divider_ammo_ap
	name = "CC/104 Divider Revolver Armor Piercing Ammo"
	contains = list(/obj/item/ammo_magazine/pistol/xmdivider/ap)
	faction_lock = list(FACTION_VSD)
	cost = 3

/datum/supply_packs/weapons/g22_tranq
	name = "P-22 Custom Tranq Pistol"
	contains = list(/obj/item/weapon/gun/pistol/g22/tranq)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 200

/datum/supply_packs/weapons/g22_tranq_ammo
	name = "P-22 Custom Pistol Tranq Magazine"
	contains = list(/obj/item/ammo_magazine/pistol/g22tranq)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 3

/datum/supply_packs/weapons/moonbeam
	name = "NTC 'Moonbeam' tranq sniper rifle"
	contains = list(/obj/item/weapon/gun/rifle/chambered/nonlethal/fitted)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 400

/datum/supply_packs/weapons/moonbeam_ammo
	name = "Moonbeam NL sniper rifle tranq magazine (x3)"
	contains = list(/obj/item/ammo_magazine/rifle/chamberedrifle/tranq, /obj/item/ammo_magazine/rifle/chamberedrifle/tranq, /obj/item/ammo_magazine/rifle/chamberedrifle/tranq)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 10 //easily expended

/datum/supply_packs/weapons/moonbeam_ammo_bluescreen
	name = "Moonbeam NL sniper rifle bluescreen magazine"
	contains = list(/obj/item/ammo_magazine/rifle/chamberedrifle/bluescreen, /obj/item/ammo_magazine/rifle/chamberedrifle/bluescreen, /obj/item/ammo_magazine/rifle/chamberedrifle/bluescreen)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 20

/datum/supply_packs/weapons/bikeautocannonammo
	name = "heavy motorbike AC-32 autocannon ammo rack (x2)"
	contains = list(/obj/item/ammo_magazine/bike_autocannon, /obj/item/ammo_magazine/bike_autocannon)
	faction_lock = list(FACTION_TERRAGOV)
	cost = 30

/datum/supply_packs/weapons/bikeminigunammo
	name = "hoverbike MG-100 Vindicator ammo rack"
	contains = list(/obj/item/ammo_magazine/bike_minigun, /obj/item/ammo_magazine/bike_minigun)
	faction_lock = list(FACTION_SOM)
	cost = 30

/datum/supply_packs/weapons/specdemo/rpg_tangle
	name = "RL-152 SADAR tanglefoot rocket"
	contains = list(/obj/item/ammo_magazine/rocket/sadar/plasmaloss)
	cost = 125
	available_against_xeno_only = TRUE
