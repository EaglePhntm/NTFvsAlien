/obj/item/weapon/gun/pistol/xmdivider/ntc
	name = "\improper NT/105 'Unity' Revolver"
	desc = "NTC's special production replica of Intertech's one of a kind 'Divider' revolver, named Unity after reverse engineering a sample. Fires .357 and .357 Foxfire rounds, This model has no burst fire but it has greater stopping power than it's original. They indeed let it get into enemy hands."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "nt105"
	worn_icon_state = "nt105"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	caliber = CALIBER_357 //codex
	max_shells = 6
	default_ammo_type = /obj/item/ammo_magazine/pistol/ntunity
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/xmdivider, /obj/item/ammo_magazine/pistol/xmdivider/ap, /obj/item/ammo_magazine/pistol/ntunity)
	force = 8
	attachable_allowed = list(
		/obj/item/attachable/bayonet/converted,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/compensator,
		/obj/item/attachable/heavy_barrel,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/lace,
	)
	attachable_offset = list("muzzle_x" = 32, "muzzle_y" = 20, "rail_x" = 17, "rail_y" = 22, "under_x" = 29, "under_y" = 15, "stock_x" = 10, "stock_y" = 18)
	burst_amount = 1
	//gonna adjust for no burst fire.
	windup_delay = 0.2 SECONDS
	fire_delay = 0.2 SECONDS
	scatter_unwielded = 4
	scatter = 1
	damage_mult = 1.3
	gun_firemode_list = list(GUN_FIREMODE_SEMIAUTO)
	recoil = 1
	recoil_unwielded = 5
	//no red dot, holo sight instead.
	accuracy_mult_unwielded = 0.8
	accuracy_mult = 1
	aim_speed_modifier = 0.50
	holstered_underlay_icon = 'ntf_modular/icons/obj/items/storage/holster.dmi'

//XM104 cylinder placed in pistols
/obj/item/ammo_magazine/pistol/ntunity
	name = "\improper NT105 'Unity' Foxfire cylinder (.357)"
	desc = "CC/104 cylinder loaded with custom .357 armor-piercing incendiary rounds."
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi' //same icon as parent so using that mag wont fuck the color illusion
	default_ammo = /datum/ammo/bullet/revolver/heavy/foxfire
	max_rounds = 6
	caliber = CALIBER_357
	icon_state = "nt105"
	icon_state_mini = "nt105"
	bonus_overlay = "nt105_fox"

/datum/ammo/bullet/revolver/heavy/foxfire
	name = "armor-piercing foxfire heavy revolver bullet"
	handful_amount = 6
	damage = 50
	penetration = 15
	sundering = 5
	ammo_behavior_flags = AMMO_INCENDIARY|AMMO_BALLISTIC

//mom i want a mateba, we got a mateba at home, mateba at home:
/datum/ammo/bullet/revolver/heavy/foxfire/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
    if(ishuman(target_mob))
        staggerstun(target_mob, proj, paralyze = 0, stun = 0, stagger = 1 SECONDS, slowdown = 1, knockback = 1)
    else
        staggerstun(target_mob, proj, paralyze = 1 SECONDS, stagger = 1 SECONDS, slowdown = 1, knockback = 1)

/obj/item/ammo_magazine/pistol/g22tranq
	name = "\improper P-22 Custom tranq magazine (9mm)"
	caliber = CALIBER_9X19_TRANQUILIZER
	icon_state = "g22"
	icon_state_mini = "mag_pistol_normal"
	max_rounds = 12
	default_ammo = /datum/ammo/bullet/pistol/tranq
/obj/item/ammo_magazine/pistol/c99t
	name = "\improper PK-9 tranq magazine (.22)"
	default_ammo = /datum/ammo/bullet/pistol/tranq/weak
	caliber = CALIBER_22LR
	icon_state = "pk-9_tranq"
	max_rounds = 8
	icon_state_mini = "mag_pistol_green"

/datum/ammo/bullet/pistol/tranq
	name = "tranq bullet"
	hud_state = "pistol_tranq"
	armor_type = "bullet"
	damage = 15
	sundering = 0 //a dart doesn't crack carapace
	shell_speed = 3.3
	shrapnel_chance = 0.2
	///Units of soporific injected per hit, before armor
	var/inject_amount = 1.8

///How much of the sedative survives a xeno's acid blood
#define TRANQ_ACID_BLOOD_MULT 0.25
///A dart that gets this much of itself or less through a xeno's armor bounces off
#define TRANQ_XENO_BOUNCE_THRESHOLD 0.5

///Injects soporific, reduced by the armor on the body part that was hit. It takes about 2.4u to put someone to sleep, or 1.9u if their liver has failed; anything less wears off first, so keep single hits below that.
/datum/ammo/proc/inject_tranquilizer(mob/living/carbon/victim, atom/movable/projectile/proj, dose)
	dose = victim.modify_by_armor(dose, proj.armor_type, proj.penetration, proj.def_zone)
	if(dose < 0.1) //reagents delete amounts this small
		return
	victim.reagents?.add_reagent(/datum/reagent/toxin/sleeptoxin, dose, no_overdose = TRUE)

///Fills a xeno's stun bar if the dart gets through its carapace. Returns whether it did. Sundered armor lets more through.
/datum/ammo/proc/tranquilize_xeno(mob/living/carbon/xenomorph/victim, atom/movable/projectile/proj)
	if(victim.stat == DEAD)
		return FALSE
	var/share_through = victim.modify_by_armor(1, proj.armor_type, proj.penetration, proj.def_zone)
	if(share_through <= TRANQ_XENO_BOUNCE_THRESHOLD)
		if(ismob(proj.firer))
			to_chat(proj.firer, span_warning("The dart bounces off [victim]!"))
		return FALSE
	victim.use_stun_health(proj.damage * (victim.xeno_caste.max_health / 200) * share_through * TRANQ_ACID_BLOOD_MULT)
	return TRUE

#undef TRANQ_ACID_BLOOD_MULT
#undef TRANQ_XENO_BOUNCE_THRESHOLD

/datum/ammo/bullet/pistol/tranq/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(iscarbon(target_mob) && !isxeno(target_mob))
		inject_tranquilizer(target_mob, proj, inject_amount)
	else if(isxeno(target_mob))
		tranquilize_xeno(target_mob, proj)

/datum/ammo/bullet/pistol/tranq/weak
	name = "weak tranq bullet"
	damage = 10
	accuracy = -10 //like usual c99 ammo
	inject_amount = 1

/obj/item/weapon/gun/pistol/g22/tranq
	name = "\improper P-22 custom pistol"
	desc = "A 20th century military firearm customized for special forces use, fires chemical loaded bullets to take down enemies nonlethally. Must be cocked manually therefore has disgusting fire rate, but custom frame allows greater accuracy. This can be attached under a gun."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "g22"
	worn_icon_state = "g22"
	fire_animation = null //it doesnt cycle itself.
	cock_animation = "g22_fire"
	cock_delay = 0.7 SECONDS
	caliber = CALIBER_9X19_TRANQUILIZER //codex
	max_shells = 13
	default_ammo_type = /obj/item/ammo_magazine/pistol/g22tranq
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/g22tranq, /obj/item/ammo_magazine/pistol/g22)
	attachable_offset = list("muzzle_x" = 29, "muzzle_y" = 20,"rail_x" = 10, "rail_y" = 21, "under_x" = 21, "under_y" = 15, "stock_x" = 21, "stock_y" = 17)
	attachable_allowed = list(
		/obj/item/attachable/suppressor,
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/compensator,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/heavy_barrel,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/gyro,
		/obj/item/attachable/lace,
		/obj/item/attachable/motiondetector/advanced/pocket/covert,
	)
	starting_attachment_types = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/suppressor,
	)
	reciever_flags = AMMO_RECIEVER_MAGAZINES|AMMO_RECIEVER_REQUIRES_UNIQUE_ACTION|AMMO_RECIEVER_UNIQUE_ACTION_LOCKS
	cocked_message = "You rack the pistol"
	cock_locked_message = "The pistol is loaded! Fire it first!"
	gun_features_flags = GUN_CAN_POINTBLANK|GUN_AMMO_COUNTER|GUN_IS_ATTACHMENT
	fire_delay = 0.7 SECONDS //manual cock anyway, meant to be able to not get obliterated up close too badly, unlike moonbeam.
	accuracy_mult = 1.8
	accuracy_mult_unwielded = 1.5
	burst_amount = 1
	akimbo_additional_delay = 0.9
	attach_delay = 3 SECONDS
	detach_delay = 3 SECONDS
	slot = ATTACHMENT_SLOT_UNDER

/obj/item/weapon/gun/pistol/g22/tranq/can_attach(obj/item/attaching_to, mob/attacher)
	if(!attachments_by_slot[ATTACHMENT_SLOT_RAIL])
		return TRUE
	to_chat(attacher, span_warning("You cannot attach [src] to [attaching_to] while [attachments_by_slot[ATTACHMENT_SLOT_RAIL]] occupies [src]'s rail slot."))
	return FALSE

/obj/item/weapon/gun/pistol/g22/tranq/on_attach(obj/item/attached_to, mob/user)
	gun_features_flags |= (GUN_WIELDED_STABLE_FIRING_ONLY|GUN_WIELDED_FIRING_ONLY)
	return ..()

/obj/item/weapon/gun/pistol/g22/tranq/on_detach(obj/item/attached_to, mob/user)
	gun_features_flags &= ~(GUN_WIELDED_STABLE_FIRING_ONLY|GUN_WIELDED_FIRING_ONLY)
	set_gun_user(user)
	return ..()

/obj/item/weapon/gun/pistol/m1911/custom/specops
	name = "\improper P-1911SO custom pistol"
	desc = "A handgun that has received an unholy amount of modifications. Lacks an auto magazine eject feature."
	default_ammo_type = /obj/item/ammo_magazine/pistol/m1911/ap
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/suppressor,
		/obj/item/attachable/quickfire,
		/obj/item/attachable/lace,
		/obj/item/attachable/buildasentry,
		/obj/item/attachable/shoulder_mount,
		/obj/item/attachable/motiondetector/advanced/pocket/covert,
	)
	starting_attachment_types = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/suppressor,
	)
	accuracy_mult = 1.15
	accuracy_mult_unwielded = 0.95
	damage_mult = 1

// APS Smart pistol, based on the APS Stetchkin.
/obj/item/weapon/gun/pistol/apsmart_pistol
	name = "\improper APS smartpistol"
	desc = "The APS-SP is an IFF-capable sidearm used by mercenaries and bodyguards. In addition to having an automatic selector, the sidearm doesn't require a KTLD system nor smartweapon training. A cheaper alternative compared to the TX-13 with 20 rounds less and 9x18 smart rounds."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "aps"
	worn_icon_state = "aps"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	caliber = CALIBER_9X18 //codex
	max_shells = 20 //codex
	fire_sound = 'sound/weapons/guns/fire/aps.ogg'
	dry_fire_sound = 'sound/weapons/guns/fire/beretta_empty.ogg'
	unload_sound = 'sound/weapons/guns/interact/beretta_unload.ogg'
	reload_sound = 'sound/weapons/guns/interact/beretta_reload.ogg'
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/apsmart_pistol
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/standard_pistol/apsmart_pistol)
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/lasersight,
	)

	gun_features_flags = GUN_AMMO_COUNTER|GUN_IFF|GUN_SMOKE_PARTICLES
	actions_types = list() // Inherits aimmode, but has IFF so..
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC, GUN_FIREMODE_SEMIAUTO)

	attachable_offset = list("muzzle_x" = 29, "muzzle_y" = 20,"rail_x" = 13, "rail_y" = 23, "under_x" = 19, "under_y" = 13, "stock_x" = 21, "stock_y" = 17)

	aim_slowdown = 0.3
	wield_delay = 0.4 SECONDS
	fire_delay = 0.15 SECONDS
	accuracy_mult = 1
	accuracy_mult_unwielded = 0.8
	damage_falloff_mult = 1
	scatter = 1
	scatter_unwielded = 8
	recoil_unwielded = 1

/obj/item/weapon/gun/pistol/apsmart_pistol/modded
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/lasersight)

/obj/item/weapon/gun/pistol/apsmart_pistol/onehanded
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/gyro)

// Full auto smart pistol, based on the G18
/obj/item/weapon/gun/pistol/smart_fastpistol
	name = "\improper SP-28 smart autopistol"
	desc = "The SP-28 is a IFF-capable sidearm used by various private security companies and militaries, including the NTC. Similar to the SP-13, the SP-28 can be used by anyone even without smartgun training or the necessity of KTLD optics. The primary differences between the SP-13 and SP-28 is that the SP-28 trades stopping power, accuracy and spread for rate of fire."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "sp28"
	worn_icon_state = "sp28"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	holstered_underlay_icon = 'ntf_modular/icons/obj/items/storage/holster.dmi'
	caliber = CALIBER_9X19 //codex
	max_shells = 33 //codex
	fire_sound = 'sound/weapons/guns/fire/smartmachinepistol1.ogg'
	reload_sound = 'sound/weapons/guns/interact/tp14_reload.ogg'
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/smart_fastpistol
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/standard_pistol/smart_fastpistol)
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/gyro,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/motiondetector,
		/obj/item/attachable/motiondetector/advanced/pocket,
	)

	gun_features_flags = GUN_AMMO_COUNTER|GUN_IFF|GUN_SMOKE_PARTICLES
	actions_types = list() // Inherits aimmode, but has IFF so..
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC, GUN_FIREMODE_SEMIAUTO)

	attachable_offset = list("muzzle_x" = 29, "muzzle_y" = 20,"rail_x" = 6, "rail_y" = 28, "under_x" = 20, "under_y" = 20, "stock_x" = 21, "stock_y" = 17)

	aim_slowdown = 0.25
	wield_delay = 0.4 SECONDS
	fire_delay = 0.1 SECONDS
	accuracy_mult = 1
	accuracy_mult_unwielded = 0.75
	damage_falloff_mult = 1
	scatter = 4
	scatter_unwielded = 16
	recoil_unwielded = 1
	damage_mult = 0.75

/obj/item/ammo_magazine/pistol/standard_pistol/smart_fastpistol
	name = "\improper SP-28 magazine (9mm AP)"
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi'
	caliber = CALIBER_9X19
	icon_state = "sp28"
	icon_state_mini = "mag_pistol_orange"
	max_rounds = 33
	w_class = WEIGHT_CLASS_SMALL
	default_ammo = /datum/ammo/bullet/pistol/ap

//SP-45 PISTOL

/obj/item/weapon/gun/pistol/smart_impact_pistol
	name = "\improper SP-45 handgun"
	desc = "The SP-45 was produced by FN. The goal was a highly customizable semi-automatic smartpistol that could quickly put rounds on target in close quarters environment. This reliable smartpistol loads .45 ACP smart rounds in a 15-round magazine."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "sp45"
	worn_icon_state = "sp45"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	holstered_underlay_icon = 'ntf_modular/icons/obj/items/storage/holster.dmi'
	caliber = CALIBER_45ACP //codex
	max_shells = 15 //codex
	fire_sound = 'sound/weapons/guns/fire/sp45.ogg'
	reload_sound = 'sound/weapons/guns/interact/tp14_reload.ogg'
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/smart_impact_pistol
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/standard_pistol/smart_impact_pistol)
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/gyro,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/compensator,
		/obj/item/attachable/suppressor,
		/obj/item/attachable/lace,
		/obj/item/attachable/shoulder_mount,
		/obj/item/attachable/motiondetector/advanced/pocket/covert,
	)

	attachable_offset = list("muzzle_x" = 30, "muzzle_y" = 22,"rail_x" = 10, "rail_y" = 24, "under_x" = 25, "under_y" = 16, "stock_x" = 21, "stock_y" = 17)

	gun_features_flags = GUN_AMMO_COUNTER|GUN_IFF|GUN_SMOKE_PARTICLES
	actions_types = list() // Inherits aimmode, but has IFF so..
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC, GUN_FIREMODE_SEMIAUTO)

	fire_delay = 0.20 SECONDS
	accuracy_mult = 1.05
	accuracy_mult_unwielded = 0.85
	scatter_unwielded = 4
	recoil = -1
	recoil_unwielded = -1
	akimbo_scatter_mod = 12

/obj/item/weapon/gun/pistol/smart_fmj_pistol/modded
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/lasersight)

/obj/item/ammo_magazine/pistol/standard_pistol/smart_impact_pistol
	name = "\improper SP-45 magazine (.45 ACP)"
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi'
	caliber = CALIBER_45ACP
	icon_state = "sp45"
	icon_state_mini = "mag_pistol_normal"
	max_rounds = 15
	w_class = WEIGHT_CLASS_SMALL
	default_ammo = /datum/ammo/bullet/pistol/spfmj

/datum/ammo/bullet/pistol/spfmj
	name = "smart pistol bullet"
	hud_state = "pistol_ap"
	damage = 30
	penetration = 2.5
	shrapnel_chance = 10
	sundering = 2.5

/datum/ammo/bullet/pistol/spfmj/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	staggerstun(target_mob, proj, stagger = 1.5 SECONDS, slowdown = 0.5)

//SP-57 PISTOL

/obj/item/weapon/gun/pistol/smart_ap_pistol
	name = "\improper SP-57 handgun"
	desc = "The SP-57, was produced by FN as a response to requests for a semi-automatic smartpistol that could reliably pierce enemy armor in close quarters. This reliable smartpistol loads 5.7x28mm munitions. Capable of mounting a limited amount of attachments, and firing as fast as you can pull the trigger. Takes 20-round 5.7mm smart magazines."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "sp57"
	worn_icon_state = "sp57"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	holstered_underlay_icon = 'ntf_modular/icons/obj/items/storage/holster.dmi'
	caliber = CALIBER_57X28 //codex
	max_shells = 20 //codex
	fire_sound = 'sound/weapons/guns/fire/57.ogg'
	reload_sound = 'sound/weapons/guns/interact/tp14_reload.ogg'
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/smart_ap_pistol
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/standard_pistol/smart_ap_pistol)
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/gyro,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/motiondetector/advanced/pocket,
	)

	attachable_offset = list("muzzle_x" = 30, "muzzle_y" = 20,"rail_x" = 10, "rail_y" = 24, "under_x" = 25, "under_y" = 16, "stock_x" = 21, "stock_y" = 17)

	gun_features_flags = GUN_AMMO_COUNTER|GUN_IFF|GUN_SMOKE_PARTICLES
	actions_types = list() // Inherits aimmode, but has IFF so..
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC, GUN_FIREMODE_SEMIAUTO)

	fire_delay = 0.25 SECONDS
	accuracy_mult = 1.1
	accuracy_mult_unwielded = 0.9
	scatter_unwielded = 4
	recoil = -1
	recoil_unwielded = -1
	akimbo_scatter_mod = 12

/obj/item/weapon/gun/pistol/smart_ap_pistol/modded
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/lasersight)

/obj/item/ammo_magazine/pistol/standard_pistol/smart_ap_pistol
	name = "\improper SP-57 magazine (5.7mm AP)"
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi'
	caliber = CALIBER_57X28
	icon_state = "sp57"
	icon_state_mini = "mag_pistol_normal"
	max_rounds = 20
	w_class = WEIGHT_CLASS_SMALL
	default_ammo = /datum/ammo/bullet/pistol/altap

/datum/ammo/bullet/pistol/altap
	name = "armor-piercing pistol bullet"
	hud_state = "pistol_ap"
	damage = 25
	penetration = 15
	shrapnel_chance = 10
	sundering = 1.5

//MF-45 PISTOL

/obj/item/weapon/gun/pistol/huf_pp98
	name = "\improper PP-98 handgun"
	desc = "The PP-98, was produced by Navy Sun armaments as a reliable sidearm. The PP-98 fires nine millimeter hollow point bullets and fires almost as fast as you can pull the trigger. Takes its own magazines with 15 9mm hollow point bullets per magazine."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "pp98"
	worn_icon_state = "pp98"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	holstered_underlay_icon = 'ntf_modular/icons/obj/items/storage/holster.dmi'
	caliber = CALIBER_9X19 //codex
	max_shells = 15 //codex
	fire_sound = 'sound/weapons/guns/fire/pp98.ogg'
	reload_sound = 'sound/weapons/guns/interact/tp14_reload.ogg'
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/huf_pp98
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/standard_pistol/huf_pp98,/obj/item/ammo_magazine/pistol/standard_pistol/huf_pp98/extended)
	attachable_allowed = list(
		/obj/item/attachable/suppressor,
		/obj/item/attachable/reddot,
		/obj/item/attachable/flashlight,
		/obj/item/attachable/compensator,
		/obj/item/attachable/lasersight,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/heavy_barrel,
		/obj/item/attachable/flashlight/under,
		/obj/item/attachable/burstfire_assembly,
		/obj/item/attachable/lace,
		/obj/item/attachable/gyro,
		/obj/item/attachable/quickfire,
		/obj/item/attachable/motiondetector/advanced/pocket,
	)

	attachable_offset = list("muzzle_x" = 32, "muzzle_y" = 23,"rail_x" = 10, "rail_y" = 25, "under_x" = 25, "under_y" = 16, "stock_x" = 21, "stock_y" = 17)

	gun_features_flags = GUN_AMMO_COUNTER|GUN_SMOKE_PARTICLES
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC, GUN_FIREMODE_SEMIAUTO)

	fire_delay = 0.2 SECONDS
	accuracy_mult = 1.1
	accuracy_mult_unwielded = 0.95
	scatter_unwielded = 5
	recoil = -1
	recoil_unwielded = -1
	akimbo_scatter_mod = 12

/obj/item/weapon/gun/pistol/huf_pp98/modded
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/compensator,/obj/item/attachable/lasersight)

/obj/item/weapon/gun/pistol/huf_pp98/hostilityuf
	starting_attachment_types = list(/obj/item/attachable/suppressor,/obj/item/attachable/lasersight)

/obj/item/weapon/gun/pistol/huf_pp98/pp99r
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/huf_pp98/extended
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/compensator,/obj/item/attachable/burstfire_assembly)

/obj/item/ammo_magazine/pistol/standard_pistol/huf_pp98
	name = "\improper PP-98 magazine (9mm HP)"
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi'
	caliber = CALIBER_9X19
	icon_state = "pp98"
	icon_state_mini = "mag_pistol_normal"
	bonus_overlay = "pp98_mag"
	max_rounds = 15
	w_class = WEIGHT_CLASS_SMALL
	default_ammo = /datum/ammo/bullet/pistol/pp98

/obj/item/ammo_magazine/pistol/standard_pistol/huf_pp98/extended
	name = "\improper PP-98 extended magazine (9mm HP)"
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi'
	caliber = CALIBER_9X19
	icon_state = "pp98_ext"
	icon_state_mini = "mag_pistol_normal"
	bonus_overlay = "pp98_magext"
	max_rounds = 32
	w_class = WEIGHT_CLASS_SMALL
	default_ammo = /datum/ammo/bullet/pistol/pp98

/datum/ammo/bullet/pistol/pp98
	name = "hollow point pistol bullet"
	hud_state = "pistol_squash"
	damage = 22.5
	penetration = 0.5
	shrapnel_chance = 20
	sundering = 2

//MF-45 PISTOL

/obj/item/weapon/gun/pistol/huf_mf45
	name = "\improper MF-45 handgun"
	desc = "The MF-45, was produced by Navy Sun armaments as a high capacity handgun with a decent pistol caliber. This reliable blowblack fires specialized high power .45 ACP. The MF-45 fires almost as fast as you can pull the trigger. Takes 17-rounds per magazine that are inserted into the sliding internal magazine well from behind after the empty magazine is released through the front."
	icon = 'ntf_modular/icons/obj/items/guns/pistols.dmi'
	icon_state = "mf45"
	worn_icon_state = "mf45"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_left_1.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/guns/pistols_right_1.dmi',
	)
	holstered_underlay_icon = 'ntf_modular/icons/obj/items/storage/holster.dmi'
	caliber = CALIBER_45ACP //codex
	max_shells = 17 //codex
	fire_sound = 'sound/weapons/guns/fire/mf45.ogg'
	reload_sound = 'sound/weapons/guns/interact/tp14_reload.ogg'
	default_ammo_type = /obj/item/ammo_magazine/pistol/standard_pistol/huf_mf45
	allowed_ammo_types = list(/obj/item/ammo_magazine/pistol/standard_pistol/huf_mf45)
	attachable_allowed = list(
		/obj/item/attachable/reddot,
		/obj/item/attachable/compensator,
		/obj/item/attachable/extended_barrel,
		/obj/item/attachable/suppressor,
		/obj/item/attachable/quickfire,
		/obj/item/attachable/motiondetector/advanced/pocket,
	)

	attachable_offset = list("muzzle_x" = 32, "muzzle_y" = 30,"rail_x" = 10, "rail_y" = 32, "under_x" = 25, "under_y" = 16, "stock_x" = 21, "stock_y" = 17)

	gun_features_flags = GUN_AMMO_COUNTER|GUN_SMOKE_PARTICLES
	gun_firemode_list = list(GUN_FIREMODE_AUTOMATIC, GUN_FIREMODE_SEMIAUTO)

	fire_delay = 0.25 SECONDS
	accuracy_mult = 1.1
	accuracy_mult_unwielded = 0.95
	scatter_unwielded = 5
	recoil = -1
	recoil_unwielded = -1
	akimbo_scatter_mod = 12

/obj/item/weapon/gun/pistol/huf_mf45/modded
	starting_attachment_types = list(/obj/item/attachable/reddot,/obj/item/attachable/compensator)

/obj/item/weapon/gun/pistol/huf_mf45/stealth
	starting_attachment_types = list(/obj/item/attachable/motiondetector/advanced/pocket,/obj/item/attachable/suppressor)

/obj/item/ammo_magazine/pistol/standard_pistol/huf_mf45
	name = "\improper MF-45 magazine (.45 ACP)"
	icon = 'ntf_modular/icons/obj/items/ammo/pistol.dmi'
	caliber = CALIBER_45ACP
	icon_state = "mf45"
	icon_state_mini = "mag_pistol_normal"
	max_rounds = 17
	w_class = WEIGHT_CLASS_SMALL
	default_ammo = /datum/ammo/bullet/pistol/mf45

/datum/ammo/bullet/pistol/mf45
	name = "armor-piercing pistol bullet"
	hud_state = "pistol_ap"
	damage = 31.5
	penetration = 10
	shrapnel_chance = 5
	sundering = 1
