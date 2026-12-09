/**
 * # Mounted energy guns
 *
 * Bay-style exosuit energy weapons: an energy gun bolted to a hardpoint and run off the exosuit's
 * own cell, a little power per shot. No exosuit power means no shots. They're NTF energy mech
 * weapons underneath, so they fire NTF ammunition.
 *
 * Modular exosuits only.
 */
/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted
	name = "mounted energy gun"
	desc = "An energy gun built to bolt onto an exosuit hardpoint and draw power from it."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_taser"
	mech_overlay_state = "mech_taser"
	mech_flags = NONE
	harmful = TRUE
	max_integrity = 75
	slowdown = 0
	weight = 5
	fire_mode = GUN_FIREMODE_SEMIAUTO
	fire_sound = 'sound/weapons/guns/fire/laser.ogg'
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	projectile_delay = 1 SECONDS
	energy_drain = 20

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Needs a modular exosuit's hardpoints and power management.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/get_hud_status_value()
	if(!chassis?.cell)
		return 0
	return chassis.cell.charge / chassis.cell.maxcharge

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/taser
	name = "mounted taser carbine"
	desc = "A stun carbine rebuilt to draw power from an exosuit. Its bolts tire people out rather than hurting them."
	icon_state = "mech_taser"
	mech_overlay_state = "mech_taser"
	fire_sound = 'sound/weapons/guns/fire/taser.ogg'
	ammotype = /datum/ammo/energy/lasgun/marine/pistol/disabler
	harmful = FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/laser
	name = "mounted laser carbine"
	desc = "A laser carbine rebuilt to draw power from an exosuit."
	icon_state = "mech_lasercarbine"
	mech_overlay_state = "mech_lasercarbine"
	ammotype = /datum/ammo/energy/lasgun/marine/carbine
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	fire_mode = GUN_FIREMODE_AUTOMATIC
	projectile_delay = 0.4 SECONDS
	energy_drain = 12
	muzzle_iconstate = "muzzle_flash_laser"

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/ion
	name = "mounted ion rifle"
	desc = "An ion rifle rebuilt to draw power from an exosuit. Its charged bolts overload nerves and electronics alike."
	icon_state = "mech_ionrifle"
	mech_overlay_state = "mech_ionrifle"
	ammotype = /datum/ammo/energy/lasgun/marine/shocking
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	projectile_delay = 1.5 SECONDS
	energy_drain = 40

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter
	name = "mounted plasma cutter"
	desc = "A plasma torch rebuilt to draw power from an exosuit. Short-ranged, but it cuts through most things."
	icon_state = "mech_plasma"
	mech_overlay_state = "mech_plasma"
	ammotype = /datum/ammo/energy/plasma
	required_software = MECH_SOFTWARE_UTILITY
	projectile_delay = 0.8 SECONDS
	energy_drain = 30

/obj/item/mecha_parts/mecha_equipment/weapon/energy/mounted/plasma_cutter/advanced
	name = "mounted advanced plasma cutter"
	desc = "An advanced plasma torch rebuilt to draw power from an exosuit. Cuts faster."
	projectile_delay = 0.5 SECONDS
	energy_drain = 25
