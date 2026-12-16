/*
 * Requisitions supply packs for modular exosuits.
 *
 * On Daedalus these parts were printed at an exosuit fabricator. NTF has no research or exosuit
 * fabricator, so they're bought from requisitions instead, under "Modular Exosuits". Civilian-grade
 * parts are cheap; combat-grade parts and weapons cost more.
 *
 * Chassis arrive without a power cell: fit one by hand (the "Exosuit power cell" pack has one).
 * The premade exosuits arrive complete.
 */

/datum/supply_packs/modular_exosuit
	group = "Modular Exosuits"
	containertype = /obj/structure/closet/crate/supply

/datum/supply_packs/modular_exosuit/combat
	containertype = /obj/structure/closet/crate/weapon

/datum/supply_packs/modular_exosuit/premade
	containertype = null

/// A power cell for a bare exosuit chassis.
/datum/supply_packs/modular_exosuit/power_cell
	name = "Exosuit power cell"
	notes = "A high-capacity cell for a bare exosuit chassis."
	contains = list(/obj/item/cell/high)
	cost = 30

/datum/supply_packs/modular_exosuit/chassis_powerloader
	name = "Open Exosuit Chassis"
	contains = list(/obj/item/mech_part/chassis/powerloader)
	cost = 20

/datum/supply_packs/modular_exosuit/chassis_light
	name = "Light Exosuit Chassis"
	contains = list(/obj/item/mech_part/chassis/light)
	cost = 25

/datum/supply_packs/modular_exosuit/chassis_pod
	name = "Spherical Exosuit Chassis"
	contains = list(/obj/item/mech_part/chassis/pod)
	cost = 25

/datum/supply_packs/modular_exosuit/chassis_combat
	name = "Sealed Exosuit Chassis"
	contains = list(/obj/item/mech_part/chassis/combat)
	cost = 45

/datum/supply_packs/modular_exosuit/chassis_heavy
	name = "Reinforced Exosuit Chassis"
	contains = list(/obj/item/mech_part/chassis/heavy)
	cost = 75

/datum/supply_packs/modular_exosuit/chassis_crawler
	name = "Crawler Chassis"
	contains = list(/obj/item/mech_part/chassis/crawler)
	cost = 75

/datum/supply_packs/modular_exosuit/chassis_cubical
	name = "Cubical Exosuit Chassis"
	contains = list(/obj/item/mech_part/chassis/cubical)
	cost = 50

/datum/supply_packs/modular_exosuit/arms_powerloader
	name = "Exosuit Arm"
	contains = list(/obj/item/mech_part/arms/powerloader)
	cost = 10

/datum/supply_packs/modular_exosuit/arms_light
	name = "Light Exosuit Arm"
	contains = list(/obj/item/mech_part/arms/light)
	cost = 5

/datum/supply_packs/modular_exosuit/arms_combat
	name = "Combat Exosuit Arm"
	contains = list(/obj/item/mech_part/arms/combat)
	cost = 15

/datum/supply_packs/modular_exosuit/arms_heavy
	name = "Heavy Exosuit Arm"
	contains = list(/obj/item/mech_part/arms/heavy)
	cost = 20

/datum/supply_packs/modular_exosuit/legs_powerloader
	name = "Exosuit Leg"
	contains = list(/obj/item/mech_part/legs/powerloader)
	cost = 10

/datum/supply_packs/modular_exosuit/legs_light
	name = "Light Exosuit Leg"
	contains = list(/obj/item/mech_part/legs/light)
	cost = 5

/datum/supply_packs/modular_exosuit/legs_spider
	name = "Exosuit Quadlegs"
	contains = list(/obj/item/mech_part/legs/spider)
	cost = 20

/datum/supply_packs/modular_exosuit/legs_tracks
	name = "Exosuit Tracks"
	contains = list(/obj/item/mech_part/legs/tracks)
	cost = 30

/datum/supply_packs/modular_exosuit/legs_combat
	name = "Combat Exosuit Leg"
	contains = list(/obj/item/mech_part/legs/combat)
	cost = 15

/datum/supply_packs/modular_exosuit/legs_heavy
	name = "Heavy Exosuit Leg"
	contains = list(/obj/item/mech_part/legs/heavy)
	cost = 20

/datum/supply_packs/modular_exosuit/sensors_powerloader
	name = "Exosuit Sensors"
	contains = list(/obj/item/mech_part/sensors/powerloader)
	cost = 10

/datum/supply_packs/modular_exosuit/sensors_light
	name = "Light Exosuit Sensors"
	contains = list(/obj/item/mech_part/sensors/light)
	cost = 10

/datum/supply_packs/modular_exosuit/sensors_combat
	name = "Combat Exosuit Sensors"
	contains = list(/obj/item/mech_part/sensors/combat)
	cost = 15

/datum/supply_packs/modular_exosuit/sensors_heavy
	name = "Heavy Exosuit Sensors"
	contains = list(/obj/item/mech_part/sensors/heavy)
	cost = 20

/datum/supply_packs/modular_exosuit/software_module
	name = "Exosuit Control Module"
	contains = list(/obj/item/mech_software_module)
	cost = 5

/datum/supply_packs/modular_exosuit/software_utility
	name = "Exosuit Software (Utility)"
	contains = list(/obj/item/mech_software_board/utility)
	cost = 5

/datum/supply_packs/modular_exosuit/software_engineering
	name = "Exosuit Software (Engineering)"
	contains = list(/obj/item/mech_software_board/engineering)
	cost = 5

/datum/supply_packs/modular_exosuit/software_medical
	name = "Exosuit Software (Medical)"
	contains = list(/obj/item/mech_software_board/medical)
	cost = 5

/datum/supply_packs/modular_exosuit/combat/software_weapons
	name = "Exosuit Software (Weapons)"
	contains = list(/obj/item/mech_software_board/weapons)
	cost = 10

/datum/supply_packs/modular_exosuit/clamp
	name = "Exosuit Clamp"
	contains = list(/obj/item/mecha_parts/mecha_equipment/modular_clamp)
	cost = 10

/datum/supply_packs/modular_exosuit/towing_winch
	name = "Exosuit Towing Winch"
	contains = list(/obj/item/mecha_parts/mecha_equipment/towing_winch)
	cost = 15

/datum/supply_packs/modular_exosuit/gravity_catapult
	name = "Exosuit Gravitational Catapult"
	contains = list(/obj/item/mecha_parts/mecha_equipment/gravity_catapult)
	cost = 30

/datum/supply_packs/modular_exosuit/rotary_plasma_cutter
	name = "Exosuit Rotary Plasma Cutter"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter/rotary)
	cost = 25

/datum/supply_packs/modular_exosuit/combat/machete
	name = "Exosuit Machete"
	contains = list(/obj/item/mecha_parts/mecha_equipment/mech_machete)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/bulwark_shield
	name = "Exosuit Bulwark Shield"
	contains = list(/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark)
	cost = 45

/datum/supply_packs/modular_exosuit/spotlight
	name = "Exosuit Spotlight"
	contains = list(/obj/item/mecha_parts/mecha_equipment/spotlight)
	cost = 5

/datum/supply_packs/modular_exosuit/drill
	name = "Exosuit Drill (Replaceable Head)"
	contains = list(/obj/item/mecha_parts/mecha_equipment/drill/modular)
	cost = 10

/datum/supply_packs/modular_exosuit/drill_head_steel
	name = "Steel Drill Head"
	contains = list(/obj/item/mech_drill_head)
	cost = 5

/datum/supply_packs/modular_exosuit/drill_head_plasteel
	name = "Plasteel Drill Head"
	contains = list(/obj/item/mech_drill_head/plasteel)
	cost = 5

/datum/supply_packs/modular_exosuit/drill_head_titanium
	name = "Titanium Drill Head"
	contains = list(/obj/item/mech_drill_head/titanium)
	cost = 10

/datum/supply_packs/modular_exosuit/drill_head_diamond
	name = "Diamond Drill Head"
	contains = list(/obj/item/mech_drill_head/diamond)
	cost = 10

/datum/supply_packs/modular_exosuit/sleeper
	name = "Mounted Exosuit Sleeper"
	notes = "Back hardpoint. Needs medical software."
	contains = list(/obj/item/mecha_parts/mecha_equipment/medical/sleeper)
	cost = 20

/datum/supply_packs/modular_exosuit/mender
	name = "Exosuit Mender"
	contains = list(/obj/item/mecha_parts/mecha_equipment/mender)
	cost = 15

/datum/supply_packs/modular_exosuit/plasma_cutter
	name = "Mounted Plasma Cutter"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/taser
	name = "Mounted Taser Carbine"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/laser
	name = "Mounted Laser Carbine"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser)
	cost = 20

/datum/supply_packs/modular_exosuit/combat/ion
	name = "Mounted Ion Rifle"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/ion)
	cost = 20

/datum/supply_packs/modular_exosuit/combat/flash
	name = "Exosuit Flash"
	contains = list(/obj/item/mecha_parts/mecha_equipment/mech_flash)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/ballistic_shield
	name = "Exosuit Ballistic Shield"
	contains = list(/obj/item/mecha_parts/mecha_equipment/ballistic_shield)
	cost = 40

/datum/supply_packs/modular_exosuit/combat/energy_shield
	name = "Exosuit Energy Shield"
	contains = list(/obj/item/mecha_parts/mecha_equipment/shield_generator)
	cost = 30

/datum/supply_packs/modular_exosuit/combat/pdw
	name = "Mounted PDW"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/rifle
	name = "Mounted Assault Rifle"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle)
	cost = 20

/datum/supply_packs/modular_exosuit/combat/machine_gun
	name = "Mounted Machine Gun"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/machine_gun)
	cost = 30

/datum/supply_packs/modular_exosuit/combat/antimateriel
	name = "Mounted Anti-Materiel Rifle"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/antimateriel)
	cost = 40

/datum/supply_packs/modular_exosuit/combat/grenade_launcher
	name = "Mounted Grenade Launcher"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher)
	cost = 30

/datum/supply_packs/modular_exosuit/combat/ammo_57
	name = "Exosuit Ammo Box"
	contains = list(/obj/item/mecha_ammo/exosuit_57)
	cost = 10

/datum/supply_packs/modular_exosuit/combat/ammo_556
	name = "Exosuit Ammo Box"
	contains = list(/obj/item/mecha_ammo/exosuit_556)
	cost = 10

/datum/supply_packs/modular_exosuit/combat/ammo_762
	name = "Exosuit Ammo Box"
	contains = list(/obj/item/mecha_ammo/exosuit_762)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/ammo_50bmg
	name = "Exosuit Ammo Box"
	contains = list(/obj/item/mecha_ammo/exosuit_50bmg)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/ammo_40mm
	name = "Exosuit Grenade Crate"
	contains = list(/obj/item/mecha_ammo/exosuit_40mm)
	cost = 15

/datum/supply_packs/modular_exosuit/decal_kit
	name = "Exosuit Decal Kit"
	contains = list(/obj/item/mech_decal_kit)
	cost = 5

/datum/supply_packs/modular_exosuit/combat/crossbow
	name = "Exosuit Crossbow"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/stun_baton
	name = "Exosuit Stun Baton"
	contains = list(/obj/item/mecha_parts/mecha_equipment/stun_baton)
	cost = 15

// Complete exosuits, delivered on the pad.
/datum/supply_packs/modular_exosuit/premade/powerloader
	name = "Power Loader Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/powerloader)
	cost = 150

/datum/supply_packs/modular_exosuit/premade/pod
	name = "Pod Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/pod)
	cost = 150

/datum/supply_packs/modular_exosuit/premade/light
	name = "Light Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/light)
	cost = 250

/datum/supply_packs/modular_exosuit/premade/recovery
	name = "Recovery Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/recovery)
	cost = 250

/datum/supply_packs/modular_exosuit/premade/scout
	name = "Scout Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/scout)
	cost = 350

/datum/supply_packs/modular_exosuit/premade/crawler
	name = "Crawler Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/crawler)
	cost = 350

/datum/supply_packs/modular_exosuit/premade/combat
	name = "Combat Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/combat)
	cost = 400

/datum/supply_packs/modular_exosuit/premade/security
	name = "Security Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/security)
	cost = 500

/datum/supply_packs/modular_exosuit/premade/heavy
	name = "Heavy Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/heavy)
	cost = 550

/datum/supply_packs/modular_exosuit/premade/heavy_weapons
	name = "Heavy Weapons Exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/heavy_weapons)
	cost = 650
