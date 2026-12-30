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
	name = "powerloader arm"
	contains = list(/obj/item/mech_part/arms/powerloader)
	cost = 10

/datum/supply_packs/modular_exosuit/arms_light
	name = "light arm"
	contains = list(/obj/item/mech_part/arms/light)
	cost = 5

/datum/supply_packs/modular_exosuit/arms_combat
	name = "combat arm"
	contains = list(/obj/item/mech_part/arms/combat)
	cost = 15

/datum/supply_packs/modular_exosuit/arms_heavy
	name = "heavy arm"
	contains = list(/obj/item/mech_part/arms/heavy)
	cost = 20

/datum/supply_packs/modular_exosuit/legs_powerloader
	name = "powerloader leg"
	contains = list(/obj/item/mech_part/legs/powerloader)
	cost = 10

/datum/supply_packs/modular_exosuit/legs_light
	name = "light leg"
	contains = list(/obj/item/mech_part/legs/light)
	cost = 5

/datum/supply_packs/modular_exosuit/legs_spider
	name = "quadlegs"
	contains = list(/obj/item/mech_part/legs/spider)
	cost = 20

/datum/supply_packs/modular_exosuit/legs_tracks
	name = "tracks"
	contains = list(/obj/item/mech_part/legs/tracks)
	cost = 30

/datum/supply_packs/modular_exosuit/legs_wheels
	name = "wheels"
	contains = list(/obj/item/mech_part/legs/wheels)
	cost = 25

/datum/supply_packs/modular_exosuit/legs_combat
	name = "combat leg"
	contains = list(/obj/item/mech_part/legs/combat)
	cost = 15

/datum/supply_packs/modular_exosuit/legs_heavy
	name = "heavy leg"
	contains = list(/obj/item/mech_part/legs/heavy)
	cost = 20

/datum/supply_packs/modular_exosuit/sensors_powerloader
	name = "powerloader sensors"
	contains = list(/obj/item/mech_part/sensors/powerloader)
	cost = 10

/datum/supply_packs/modular_exosuit/sensors_light
	name = "night-vision sensors"
	contains = list(/obj/item/mech_part/sensors/light)
	cost = 10

/datum/supply_packs/modular_exosuit/sensors_combat
	name = "infrared sensors"
	contains = list(/obj/item/mech_part/sensors/combat)
	cost = 15

/datum/supply_packs/modular_exosuit/sensors_heavy
	name = "armored sensors"
	contains = list(/obj/item/mech_part/sensors/heavy)
	cost = 20

/datum/supply_packs/modular_exosuit/software_module
	name = "exosuit control module"
	contains = list(/obj/item/mech_software_module)
	cost = 5

/datum/supply_packs/modular_exosuit/wiring_harness
	name = "exosuit wiring harness"
	contains = list(/obj/item/mech_wiring_harness)
	cost = 5

/datum/supply_packs/modular_exosuit/software_utility
	name = "Exosuit Software (Utility) (Insert into control module)"
	contains = list(/obj/item/mech_software_board/utility)
	cost = 5

/datum/supply_packs/modular_exosuit/software_medical
	name = "Exosuit Software (Medical) (Insert into control module)"
	contains = list(/obj/item/mech_software_board/medical)
	cost = 5

/datum/supply_packs/modular_exosuit/combat/software_weapons
	name = "Exosuit Software (Weapons) (Insert into control module)"
	contains = list(/obj/item/mech_software_board/weapons)
	cost = 10

/datum/supply_packs/modular_exosuit/clamp
	name = "exosuit hydraulic clamp"
	contains = list(/obj/item/mecha_parts/mecha_equipment/modular_clamp)
	cost = 10

/datum/supply_packs/modular_exosuit/towing_winch
	name = "towing winch"
	contains = list(/obj/item/mecha_parts/mecha_equipment/towing_winch)
	cost = 15

///datum/supply_packs/modular_exosuit/combat/machete
//	name = "Exosuit Machete"
//	contains = list(/obj/item/mecha_parts/mecha_equipment/mech_machete)
//	cost = 15

/datum/supply_packs/modular_exosuit/combat/bulwark_shield
	name = "energy shield"
	contains = list(/obj/item/mecha_parts/mecha_equipment/ballistic_shield/bulwark)
	cost = 45

/datum/supply_packs/modular_exosuit/resin_builder
	name = "Exosuit Metal Resin Builder"
	notes = "Sprays quick-setting barricades and walls out of metal and plasteel sheets, and upgrades barricades from a distance."
	contains = list(/obj/item/mecha_parts/mecha_equipment/resin_builder)
	cost = 35

/datum/supply_packs/modular_exosuit/mech_shovel
	name = "Exosuit Shovel"
	notes = "Fills 25 sandbags a scoop, and digs trenches."
	contains = list(/obj/item/mecha_parts/mecha_equipment/mech_shovel)
	cost = 10

/datum/supply_packs/modular_exosuit/jetpack
	name = "Exosuit Jetpack"
	notes = "DANGER! Comes fuelled. Running dry in the air wrecks the exosuit."
	contains = list(/obj/item/mecha_parts/mecha_equipment/mech_jetpack)
	cost = 60

/datum/supply_packs/modular_exosuit/trolley
	name = "Cargo Trolley"
	notes = "Carries one crate or machine behind a tug or an exosuit."
	contains = list(/obj/vehicle/train/cargo/trolley)
	cost = 10
	containertype = null

/datum/supply_packs/modular_exosuit/crate_rack
	name = "Crate Rack"
	notes = "Holds four crates. Mind how you roll it."
	contains = list(/obj/structure/crate_rack)
	cost = 5
	containertype = null

/datum/supply_packs/modular_exosuit/spotlight
	name = "spotlights"
	contains = list(/obj/item/mecha_parts/mecha_equipment/spotlight)
	cost = 5

/datum/supply_packs/modular_exosuit/binoculars
	name = "exosuit binoculars"
	notes = "Shoulder-mounted. Weapons and sensor vision work through them. The exosuit can't walk while they're in use."
	contains = list(/obj/item/mecha_parts/mecha_equipment/binoculars)
	cost = 10

/datum/supply_packs/modular_exosuit/backup_battery
	name = "Exosuit Backup Battery"
	notes = "Shoulder-mounted. Comes with a high-capacity power cell."
	contains = list(/obj/item/mecha_parts/mecha_equipment/backup_battery)
	cost = 40

/datum/supply_packs/modular_exosuit/drill
	name = "exosuit drill"
	contains = list(/obj/item/mecha_parts/mecha_equipment/drill/modular)
	cost = 10

/datum/supply_packs/modular_exosuit/sleeper
	name = "Mounted Exosuit Sleeper"
	notes = "Requires: Medical Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/medical/sleeper)
	cost = 20

/datum/supply_packs/modular_exosuit/mender
	name = "Exosuit Mender"
	notes = "Requires: Medical Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/mender)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/plasma_gun
	name = "Mounted Plasma Gun"
	notes = "Rapid fire, a blast, or a wind-up shot. Don't hold the last one too long."
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_gun)
	cost = 40

/datum/supply_packs/modular_exosuit/plasma_cutter
	name = "Mounted Plasma Cutter"
	notes = "Requires: Utility Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/taser
	name = "Mounted Taser Carbine"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/laser
	name = "Mounted Laser Carbine"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser)
	cost = 20

/datum/supply_packs/modular_exosuit/combat/ion
	name = "Mounted Ion Rifle"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/ion)
	cost = 20

/datum/supply_packs/modular_exosuit/combat/flash
	name = "Exosuit Flash"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/mech_flash)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/ballistic_shield
	name = "Exosuit Ballistic Shield"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/ballistic_shield)
	cost = 40

/datum/supply_packs/modular_exosuit/combat/energy_shield
	name = "Exosuit Energy Shield"
	contains = list(/obj/item/mecha_parts/mecha_equipment/shield_generator)
	cost = 30

/datum/supply_packs/modular_exosuit/combat/pdw
	name = "Mounted PDW"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/rifle
	name = "Mounted Assault Rifle"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle)
	cost = 20

/datum/supply_packs/modular_exosuit/combat/machine_gun
	name = "Mounted Machine Gun"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/machine_gun)
	cost = 30

/datum/supply_packs/modular_exosuit/combat/antimateriel
	name = "Mounted Anti-Materiel Rifle"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/antimateriel)
	cost = 40

/datum/supply_packs/modular_exosuit/combat/grenade_launcher
	name = "Mounted Grenade Launcher"
	notes = "Requires: Weapons Software"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher)
	cost = 30

/datum/supply_packs/modular_exosuit/combat/ammo_57
	name = "exosuit 5.7x28mm ammo"
	contains = list(/obj/item/mecha_ammo/exosuit_57)
	cost = 10

/datum/supply_packs/modular_exosuit/combat/ammo_556
	name = "exosuit 5.56x45mm NATO ammo"
	contains = list(/obj/item/mecha_ammo/exosuit_556)
	cost = 10

/datum/supply_packs/modular_exosuit/combat/ammo_762
	name = "exosuit 7.62x51mm NATO ammo"
	contains = list(/obj/item/mecha_ammo/exosuit_762)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/ammo_50bmg
	name = "exosuit 12.7x99mm NATO ammo"
	contains = list(/obj/item/mecha_ammo/exosuit_50bmg)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/ammo_40mm
	name = "exosuit grenades pack"
	contains = list(/obj/item/mecha_ammo/exosuit_40mm)
	cost = 15

/datum/supply_packs/modular_exosuit/decal_kit
	name = "Exosuit Decal Kit"
	contains = list(/obj/item/mech_decal_kit)
	cost = 5

/datum/supply_packs/modular_exosuit/combat/crossbow
	name = "exosuit bow (arrows not included)"
	contains = list(/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/crossbow)
	cost = 15

/datum/supply_packs/modular_exosuit/combat/stun_baton
	name = "exosuit shock baton"
	contains = list(/obj/item/mecha_parts/mecha_equipment/stun_baton)
	cost = 15

// Complete exosuits, delivered on the pad.
/datum/supply_packs/modular_exosuit/premade/mismatched/boring
	name = "boring mismatched exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/random/boring)
	cost = 200

/datum/supply_packs/modular_exosuit/premade/mismatched/extra
	name = "extra mismatched exosuit (complete)"
	contains = list(/obj/vehicle/sealed/mecha/modular/premade/random/extra)
	cost = 200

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
