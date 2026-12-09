/**
 * # Exosuit ballistics
 *
 * Bay-style mounted firearms for modular exosuits. They're NTF ballistic mech weapons underneath,
 * so they fire NTF ammunition, keep a loaded belt plus a reserve, reload from the reserve from the
 * HUD (click the selected hardpoint again, or right-click it), and take matching exosuit ammo
 * boxes by hand. Automatic ones keep firing while the mouse button is held.
 *
 * On a shoulder they fire along the hardpoint's set aim instead of at the cursor (modular_aim.dm).
 *
 * Modular exosuits only.
 */
/obj/item/mecha_parts/mecha_equipment
	/// Overlay state to use on hardpoints that `mech_overlay_state` has no sprite for.
	var/mech_overlay_fallback

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit
	name = "mounted firearm"
	desc = "A firearm built to bolt onto an exosuit hardpoint."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_ballistic"
	mech_overlay_state = "mech_ballistic"
	muzzle_iconstate = "muzzle_flash"
	harmful = TRUE
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	mech_flags = NONE
	max_integrity = 75
	slowdown = 0
	weight = 5
	hud_icons = list("smg", "smg_empty")
	fire_mode = GUN_FIREMODE_SEMIAUTO
	rearm_time = 2 SECONDS

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Needs a modular exosuit's hardpoints.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/examine(mob/user)
	. = ..()
	. += span_notice("Loaded: [projectiles]/[initial(projectiles)]. Reserve: [projectiles_cache]/[projectiles_cache_max].")
	if(fire_mode == GUN_FIREMODE_AUTOMATIC)
		. += span_notice("It's fully automatic: hold the trigger down to keep firing.")

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/action_checks(target, ignore_cooldown)
	. = ..()
	if(!. && chassis && projectiles <= 0 && !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
		playsound(chassis, 'sound/weapons/guns/fire/empty.ogg', 40, TRUE)
		TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 1 SECONDS)

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/pdw
	name = "mounted PDW"
	desc = "A compact automatic weapon in a light pistol calibre, scaled up for an exosuit. Light, fast-firing and good against soft targets."
	fire_sound = 'sound/weapons/guns/fire/colt.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	projectile_delay = 0.15 SECONDS
	ammotype = /datum/ammo/bullet/smg
	projectiles = 50
	projectiles_cache = 100
	projectiles_cache_max = 300
	variance = 10
	ammo_type = MECHA_AMMO_57
	cooldown_key = MECH_COOLDOWN_KEY_RAPIDFIRE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/rifle
	name = "mounted assault rifle"
	desc = "An automatic rifle, rebuilt to bolt onto an exosuit."
	fire_sound = 'sound/weapons/guns/fire/m16.ogg'
	fire_mode = GUN_FIREMODE_AUTOMATIC
	projectile_delay = 0.2 SECONDS
	ammotype = /datum/ammo/bullet/rifle
	projectiles = 30
	projectiles_cache = 90
	projectiles_cache_max = 270
	variance = 6
	ammo_type = MECHA_AMMO_556
	cooldown_key = MECH_COOLDOWN_KEY_RAPIDFIRE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/machine_gun
	name = "mounted machine gun"
	desc = "A belt-fed general purpose machine gun. Too heavy to mount anywhere but an arm."
	icon_state = "mech_uac2"
	mech_overlay_state = "mech_ballistic2"
	fire_sound = 'sound/weapons/guns/fire/m16.ogg'
	modular_hardpoints = list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	fire_mode = GUN_FIREMODE_AUTOMATIC
	projectile_delay = 0.2 SECONDS
	ammotype = /datum/ammo/bullet/rifle/machinegun
	projectiles = 100
	projectiles_cache = 100
	projectiles_cache_max = 400
	variance = 12
	rearm_time = 3 SECONDS
	ammo_type = MECHA_AMMO_762
	cooldown_key = MECH_COOLDOWN_KEY_RAPIDFIRE

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/antimateriel
	name = "mounted anti-materiel rifle"
	desc = "A semi-automatic heavy rifle. Each shot punches through armour and wrecks machinery."
	icon_state = "railauto"
	mech_overlay_state = "railauto"
	fire_sound = 'sound/weapons/guns/fire/sniper.ogg'
	projectile_delay = 2.5 SECONDS
	ammotype = /datum/ammo/bullet/sniper
	projectiles = 5
	projectiles_cache = 15
	projectiles_cache_max = 30
	ammo_type = MECHA_AMMO_50BMG

/**
 * Fires variable-payload grenades: one magazine, three payloads chosen as each round is fired.
 * High explosive, fragmentation (anti-personnel) and HEAT (anti-armour). Pick the payload from
 * the hardpoint's control (right-click its HUD box, or the aim menu on a shoulder).
 */
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher
	name = "mounted grenade launcher"
	desc = "A launcher for variable-payload grenades, for an exosuit's arm or shoulder. The payload is chosen as each round is fired. Don't fire it at anything close."
	icon_state = "mech_grenadelnchr"
	mech_overlay_state = "mech_launcher"
	// The launcher sprite only comes in shoulder versions.
	mech_overlay_fallback = "mech_ballistic"
	fire_sound = 'sound/weapons/guns/fire/grenadelauncher.ogg'
	projectile_delay = 2 SECONDS
	ammotype = /datum/ammo/grenade_container/exosuit
	projectiles = 6
	projectiles_cache = 12
	projectiles_cache_max = 24
	rearm_time = 3 SECONDS
	ammo_type = MECHA_AMMO_40MM
	/// Payload name -> ammo datum.
	var/static/list/payloads = list(
		"HE" = /datum/ammo/grenade_container/exosuit,
		"frag" = /datum/ammo/grenade_container/exosuit/frag,
		"HEAT" = /datum/ammo/rocket/atgun_shell,
	)
	var/payload = "HE"

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher/examine(mob/user)
	. = ..()
	. += span_notice("Payload: [payload].")

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher/get_hud_control_label()
	return "payload"

/// The control picks a payload, or reloads.
/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher/hud_toggle(mob/user)
	if(!chassis)
		return
	var/list/choices = list()
	for(var/name in payloads)
		choices += name
	choices += "reload"
	var/picked = modular_mech_pick(user, chassis, choices)
	if(!picked || !chassis)
		return
	if(picked == "reload")
		return ..()
	set_payload(picked, user)

/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/exosuit/grenade_launcher/proc/set_payload(new_payload, mob/user)
	if(!payloads[new_payload])
		return FALSE
	payload = new_payload
	ammotype = payloads[new_payload]
	if(chassis && user)
		chassis.balloon_alert(user, "payload: [payload]")
	playsound(src, 'sound/weapons/guns/interact/shotgun_pump.ogg', 30, TRUE)
	return TRUE

/// The launcher's high-explosive grenade.
/datum/ammo/grenade_container/exosuit
	name = "exosuit grenade"
	max_range = 14

/// Fragmentation: bursts into a spray of shrapnel. Shreds people, barely scratches armour.
/datum/ammo/grenade_container/exosuit/frag
	name = "exosuit fragmentation grenade"
	nade_type = /obj/item/explosive/grenade/bullet

/*
 * Ammo boxes. Load by hand into an exosuit with a matching weapon.
 */

/obj/item/mecha_ammo/exosuit_57
	name = "PDW exosuit ammo box"
	desc = "A box of linked pistol-calibre rounds for an exosuit PDW."
	icon_state = "lmg"
	rounds = 150
	ammo_type = MECHA_AMMO_57

/obj/item/mecha_ammo/exosuit_556
	name = "rifle exosuit ammo box"
	desc = "A box of linked rifle rounds for an exosuit rifle."
	icon_state = "lmg"
	rounds = 120
	ammo_type = MECHA_AMMO_556

/obj/item/mecha_ammo/exosuit_762
	name = "machine gun exosuit ammo box"
	desc = "A box of linked machine gun rounds for an exosuit machine gun."
	icon_state = "incendiary"
	rounds = 200
	ammo_type = MECHA_AMMO_762

/obj/item/mecha_ammo/exosuit_50bmg
	name = "anti-materiel exosuit ammo box"
	desc = "A box of heavy rifle rounds for an exosuit anti-materiel rifle."
	icon_state = "scattershot"
	rounds = 15
	ammo_type = MECHA_AMMO_50BMG

/obj/item/mecha_ammo/exosuit_40mm
	name = "exosuit grenade crate"
	desc = "A crate of variable-payload grenades for an exosuit grenade launcher. The launcher sets each round to HE, fragmentation or HEAT as it fires."
	icon_state = "missile_he"
	rounds = 12
	ammo_type = MECHA_AMMO_40MM
