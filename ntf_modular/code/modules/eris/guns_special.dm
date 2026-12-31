/**
 * What some of the Eris guns shoot and do, and how to make or find them.
 * Original: code/modules/projectiles/ in discordia-space/CEV-Eris (AGPL v3).
 */
// ***************************************
// *********** Shots
// ***************************************
/datum/ammo/energy/eris
	name = "bolt"
	icon_state = "plasma_small"
	hud_state = "plasma"
	hud_state_empty = "battery_empty"
	armor_type = ENERGY
	ammo_behavior_flags = AMMO_ENERGY
	shell_speed = 3
	max_range = 15
	accurate_range = 8

/datum/ammo/energy/eris/disco
	name = "laser"
	icon_state = "laser"
	hud_state = "laser"
	armor_type = LASER
	damage = 11
	penetration = 5
	bullet_color = COLOR_RED

/datum/ammo/energy/eris/toxin_bolt
	icon_state = "neurotoxin"
	damage = 20
	damage_type = TOX
	bullet_color = COLOR_LIME

/datum/ammo/energy/eris/toxin_bolt/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(!iscarbon(target_mob) || isxeno(target_mob))
		return
	var/mob/living/victim = target_mob
	victim.adjustStaminaLoss(30)
	victim.adjust_stagger(2 SECONDS)

/datum/ammo/energy/eris/toxin_bolt/large
	name = "large bolt"
	damage = 25
	damage_type = BURN

/datum/ammo/energy/eris/ion
	name = "ion bolt"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "ion"
	damage = 5
	damage_type = BURN
	bullet_color = COLOR_DISABLER_BLUE

/datum/ammo/energy/eris/ion/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	empulse(target_mob, 0, 0, 1, 0)

/datum/ammo/energy/eris/ion/on_hit_obj(obj/target_obj, atom/movable/projectile/proj)
	empulse(target_obj, 0, 0, 1, 0)

/datum/ammo/energy/eris/ion/on_hit_turf(turf/target_turf, atom/movable/projectile/proj)
	empulse(target_turf, 0, 0, 1, 0)

/datum/ammo/energy/eris/declone
	name = "demolecularisor"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "declone"
	damage = 12
	damage_type = BURN
	bullet_color = COLOR_LIME

/datum/ammo/energy/eris/declone/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(!ishuman(target_mob))
		return
	var/mob/living/victim = target_mob
	victim.adjustCloneLoss(6)

/datum/ammo/energy/eris/cold
	name = "freeze beam"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "ice_2"
	damage = 5
	damage_type = BURN
	bullet_color = COLOR_CYAN

/datum/ammo/energy/eris/cold/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(!isliving(target_mob))
		return
	var/mob/living/victim = target_mob
	victim.adjust_bodytemperature(-60, 200)
	victim.adjust_slowdown(1.5)

/// Eris hurts sanity with these, which nobody has here. It wears people out instead.
/datum/ammo/energy/eris/psychic
	name = "psychic laser"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "xray"
	hud_state = "laser"
	damage = 30
	penetration = 50
	damage_type = STAMINA
	bullet_color = COLOR_PURPLE

/datum/ammo/energy/eris/psychic/heavy
	name = "psychic heavy laser"
	icon_state = "psychic_heavylaser"
	damage = 45

/datum/ammo/eris_bolt
	name = "crossbow bolt"
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "SpearFlight"
	hud_state = "rifle"
	hud_state_empty = "rifle_empty"
	handful_icon = 'ntf_modular/icons/eris/gear_more.dmi'
	handful_icon_state = "CrossbowBolt"
	handful_amount = 5
	ammo_behavior_flags = AMMO_BALLISTIC
	armor_type = BULLET
	damage = 55
	penetration = 25
	sundering = 2
	shell_speed = 2
	accurate_range = 8
	max_range = 15

/obj/item/ammo_magazine/handful/crossbow_bolt
	name = "handful of crossbow bolts"
	desc = "Steel rods worked into the shape of a crossbow bolt."
	icon = 'ntf_modular/icons/eris/gear_more.dmi'
	icon_state = "CrossbowBolt"
	current_rounds = 5
	max_rounds = 5
	default_ammo = /datum/ammo/eris_bolt
	caliber = "crossbow bolt"

/obj/item/ammo_magazine/handful/update_icon_state()
	if(default_ammo != /datum/ammo/eris_bolt)
		return ..()
	icon_state = "CrossbowBolt"

// ***************************************
// *********** Guns that do something of their own
// ***************************************
/obj/item/weapon/gun
	/// Whether the magazines of the gun it's based on are drawn on top of it
	var/draws_magazine = TRUE

/obj/item/weapon/gun/get_magazine_overlay(obj/item/mag)
	if(!draws_magazine || icon == 'ntf_modular/icons/eris/guns/factory.dmi' || icon == 'ntf_modular/icons/eris/guns/guns.dmi')
		return null
	return ..()

// Most of the energy guns only do one thing
/obj/item/weapon/gun/energy/lasgun/lasrifle/unique_action(mob/user)
	if(!length(mode_list))
		return
	return ..()

// The revolver these are built on has a rare skin that they don't
/obj/item/weapon/gun/revolver/standard_revolver/miller/Initialize(mapload, spawn_empty)
	. = ..()
	base_gun_icon = initial(icon_state)
	update_icon()

/obj/item/weapon/gun/revolver/standard_revolver/weird/Initialize(mapload, spawn_empty)
	. = ..()
	base_gun_icon = initial(icon_state)
	update_icon()

/// Disposable. What's in it is all it has.
/obj/item/weapon/gun/smg/uzi/slaught_o_matic/Initialize(mapload, spawn_empty)
	. = ..()
	var/paint = pick("purple", "magenta", "blue", "cyan", "aqua", "green", "yellow", "orange", "red")
	base_gun_icon = "slaught_[paint]"
	update_icon()
	// Only the magazine it comes with ever fits
	allowed_ammo_types = list()

/obj/item/weapon/gun/smg/uzi/slaught_o_matic/unload(mob/living/user, drop = TRUE, after_fire = FALSE)
	if(user && !after_fire)
		balloon_alert(user, "can't be reloaded!")
		return FALSE
	return ..()

/// Every shot comes out in another color
/obj/item/weapon/gun/energy/lasgun/lasrifle/lasblender/do_fire(obj/object_to_fire)
	if(istype(object_to_fire, /atom/movable/projectile))
		object_to_fire.color = pick("#FF0000", "#0000FF", "#00FF00", "#FFFF00", "#FF00FF", "#00FFFF", "#FFFFFF")
	return ..()

/// These charge themselves, slowly
/obj/item/weapon/gun/energy/lasgun/lasrifle
	var/recharges_itself = FALSE

/obj/item/weapon/gun/energy/lasgun/lasrifle/Initialize(mapload, spawn_empty)
	. = ..()
	if(recharges_itself)
		START_PROCESSING(SSobj, src)

/obj/item/weapon/gun/energy/lasgun/lasrifle/Destroy()
	if(recharges_itself)
		STOP_PROCESSING(SSobj, src)
	return ..()

/obj/item/weapon/gun/energy/lasgun/lasrifle/process(seconds_per_tick)
	if(!recharges_itself)
		return ..()
	var/obj/item/cell/battery = length(chamber_items) ? chamber_items[current_chamber_position] : null
	if(!istype(battery) || battery.charge >= battery.maxcharge)
		return
	battery.charge = min(battery.charge + round(battery.maxcharge * 0.02), battery.maxcharge)
	rounds = battery.charge
	if(!in_chamber && rounds >= rounds_per_shot)
		cycle(null, FALSE)
	update_icon()

/obj/item/weapon/gun/energy/lasgun/lasrifle/nuclear
	recharges_itself = TRUE

/obj/item/weapon/gun/energy/lasgun/lasrifle/nemesis
	recharges_itself = TRUE

/obj/item/weapon/gun/energy/lasgun/lasrifle/themis
	recharges_itself = TRUE

/obj/item/weapon/gun/energy/lasgun/lasrifle/destiny
	recharges_itself = TRUE

/obj/item/weapon/gun/shotgun/double/sawn/powered_crossbow
	name = "powered crossbow"
	desc = "An handmade crossbow linked to an attached power cell, a weapon of desperation and ingenuity. Loads a single steel bolt."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "powered_crossbow"
	worn_icon_state = "powered_crossbow"
	worn_icon_list = list(
		slot_l_hand_str = 'ntf_modular/icons/eris/guns/factory_left.dmi',
		slot_r_hand_str = 'ntf_modular/icons/eris/guns/factory_right.dmi',
		slot_back_str = 'ntf_modular/icons/eris/guns/factory_back.dmi',
		slot_s_store_str = 'ntf_modular/icons/eris/guns/factory_suit.dmi')
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	equip_slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	gun_skill_category = SKILL_RIFLES
	caliber = "crossbow bolt"
	max_chamber_items = 1
	default_ammo_type = null
	allowed_ammo_types = list()
	fire_sound = 'sound/weapons/thudswoosh.ogg'
	muzzle_flash = null
	muzzle_flash_lum = 0
	damage_mult = 1
	recoil = 0
	recoil_unwielded = 1
	scatter = 0
	scatter_unwielded = 6
	fire_delay = 0.6 SECONDS

// ***************************************
// *********** Launchers
// ***************************************
/// Shoots syringes, which empty themselves into whoever they hit
/obj/item/syringe_gun
	name = "syringe gun"
	desc = "A spring-loaded rifle designed to fire syringes to incapacitate unruly patients from a distance."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "syringe_gun"
	worn_icon_state = "syringe_gun"
	worn_icon_list = list(slot_l_hand_str = 'ntf_modular/icons/eris/guns/factory_left.dmi', slot_r_hand_str = 'ntf_modular/icons/eris/guns/factory_right.dmi')
	equip_slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_NORMAL
	force = 7
	/// Syringes it holds
	var/max_darts = 1
	COOLDOWN_DECLARE(shot_cooldown)

/obj/item/syringe_gun/rapid
	name = "syringe gun revolver"
	desc = "A modification of the syringe gun design, using a rotating cylinder to store up to five syringes. The spring still needs to be drawn between shots."
	icon_state = "syringe_revolver"
	worn_icon_state = "syringe_revolver"
	max_darts = 5

/obj/item/syringe_gun/examine(mob/user)
	. = ..()
	. += span_notice("It holds [length(contents)] of [max_darts] syringe\s. Use it in your hand to take one out.")

/obj/item/syringe_gun/attackby(obj/item/attacking_item, mob/user, params)
	if(!istype(attacking_item, /obj/item/reagent_containers/syringe))
		return ..()
	if(length(contents) >= max_darts)
		balloon_alert(user, "full!")
		return
	if(user.transferItemToLoc(attacking_item, src))
		playsound(src, 'sound/weapons/flipblade.ogg', 50, TRUE)
		balloon_alert(user, "loaded")

/obj/item/syringe_gun/attack_self(mob/user)
	. = ..()
	if(!length(contents))
		balloon_alert(user, "empty")
		return
	user.put_in_hands(contents[length(contents)])

/obj/item/syringe_gun/afterattack(atom/target, mob/user, has_proximity, click_parameters)
	. = ..()
	if(target == user || target.loc == user || !isturf(user.loc) || (has_proximity && !isliving(target)))
		return
	if(!length(contents))
		balloon_alert(user, "empty!")
		return
	if(!COOLDOWN_FINISHED(src, shot_cooldown))
		return
	COOLDOWN_START(src, shot_cooldown, 1.5 SECONDS)
	var/obj/item/reagent_containers/syringe/dart = contents[1]
	playsound(src, 'sound/weapons/guns/fire/empty.ogg', 60, TRUE)
	user.visible_message(span_danger("[user] fires [src]!"))
	log_combat(user, target, "shot", src, "with [dart.reagents.log_list()]")
	dart.forceMove(user.loc)
	RegisterSignal(dart, COMSIG_MOVABLE_IMPACT, PROC_REF(on_dart_hit))
	RegisterSignal(dart, COMSIG_MOVABLE_POST_THROW, PROC_REF(on_dart_landed))
	dart.throw_at(target, 10, 4, user, FALSE)

/obj/item/syringe_gun/proc/on_dart_hit(obj/item/reagent_containers/syringe/dart, atom/hit_atom, speed)
	SIGNAL_HANDLER
	on_dart_landed(dart)
	if(!ishuman(hit_atom) || !dart.reagents?.total_volume)
		return
	var/mob/living/carbon/human/victim = hit_atom
	// Won't get through anything thick
	if(prob(victim.get_soft_armor(BIO, BODY_ZONE_CHEST)))
		victim.visible_message(span_warning("[dart] bounces off [victim]'s armor!"))
		return
	dart.reagents.trans_to(victim, 15)
	victim.visible_message(span_danger("[dart] sticks into [victim]!"), span_userdanger("You feel a tiny prick!"))
	QDEL_IN(dart, 1)

/// Once it's on the ground it's a syringe like any other, even if somebody throws it by hand
/obj/item/syringe_gun/proc/on_dart_landed(obj/item/reagent_containers/syringe/dart)
	SIGNAL_HANDLER
	UnregisterSignal(dart, list(COMSIG_MOVABLE_IMPACT, COMSIG_MOVABLE_POST_THROW))

/// Throws whatever is put into it, harder the more gas it's given
/obj/item/pneumatic_cannon
	name = "pneumatic cannon"
	desc = "A large gas-powered cannon."
	icon = 'ntf_modular/icons/eris/guns/factory.dmi'
	icon_state = "pneumatic_cannon"
	worn_icon_state = "pneumatic_cannon"
	worn_icon_list = list(slot_l_hand_str = 'ntf_modular/icons/eris/guns/factory_left.dmi', slot_r_hand_str = 'ntf_modular/icons/eris/guns/factory_right.dmi', slot_back_str = 'ntf_modular/icons/eris/guns/factory_back.dmi')
	equip_slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_HUGE
	force = 15
	var/max_hopper = 7
	var/obj/item/tank/tank
	var/list/obj/item/hopper = list()
	COOLDOWN_DECLARE(shot_cooldown)

/obj/item/pneumatic_cannon/Destroy()
	QDEL_NULL(tank)
	QDEL_LIST(hopper)
	return ..()

/obj/item/pneumatic_cannon/update_icon_state()
	. = ..()
	icon_state = tank ? "pneumatic_tank" : "pneumatic_cannon"

/obj/item/pneumatic_cannon/examine(mob/user)
	. = ..()
	. += span_notice("There are [length(hopper)] items in the hopper. Alt-click takes one out.")
	if(tank)
		. += span_notice("The tank dial reads [round(tank.pressure)] kPa. Use it in your hand to take the tank off.")
	else
		. += span_warning("Nothing is attached to the tank valve!")

/obj/item/pneumatic_cannon/attackby(obj/item/attacking_item, mob/user, params)
	if(istype(attacking_item, /obj/item/tank) && !tank)
		if(!user.transferItemToLoc(attacking_item, src))
			return
		tank = attacking_item
		user.visible_message(span_notice("[user] jams [attacking_item] into [src]'s valve and twists it closed."))
		update_icon()
		return
	if(attacking_item.w_class > WEIGHT_CLASS_NORMAL || length(hopper) >= max_hopper)
		balloon_alert(user, "doesn't fit")
		return
	if(!user.transferItemToLoc(attacking_item, src))
		return
	hopper += attacking_item
	balloon_alert(user, "loaded")

/obj/item/pneumatic_cannon/attack_self(mob/user)
	. = ..()
	if(!tank)
		return
	user.put_in_hands(tank)
	tank = null
	balloon_alert(user, "tank removed")
	update_icon()

/obj/item/pneumatic_cannon/AltClick(mob/user)
	if(!length(hopper) || !user.Adjacent(src) || user.incapacitated())
		return ..()
	user.put_in_hands(hopper[length(hopper)])

/obj/item/pneumatic_cannon/Exited(atom/movable/gone, direction)
	. = ..()
	hopper -= gone
	if(gone == tank)
		tank = null

/obj/item/pneumatic_cannon/afterattack(atom/target, mob/user, has_proximity, click_parameters)
	. = ..()
	if(has_proximity || target.loc == user || !isturf(user.loc) || !COOLDOWN_FINISHED(src, shot_cooldown))
		return
	if(!length(hopper))
		balloon_alert(user, "empty!")
		return
	var/spent = tank ? tank.pressure * 0.1 : 0
	if(spent < 10)
		balloon_alert(user, "no pressure!")
		return
	COOLDOWN_START(src, shot_cooldown, 5 SECONDS)
	tank.pressure -= spent
	var/obj/item/launched = hopper[1]
	launched.forceMove(user.loc)
	playsound(src, 'sound/weapons/thudswoosh.ogg', 80, TRUE)
	user.visible_message(span_danger("[user] fires [src] with a loud whoosh of moving air!"))
	log_combat(user, target, "launched [launched] at", src)
	// What it hits with grows with the pressure, on top of what it does when thrown by hand
	var/bonus = min(spent * 0.5, 40)
	launched.throwforce += bonus
	launched.throw_at(target, 12, 5, user, TRUE)
	addtimer(CALLBACK(src, PROC_REF(remove_bonus), WEAKREF(launched), bonus), 3 SECONDS)

/// Takes off what we added, whatever else happened to its force since
/obj/item/pneumatic_cannon/proc/remove_bonus(datum/weakref/launched_ref, bonus)
	var/obj/item/launched = launched_ref.resolve()
	if(launched)
		launched.throwforce -= bonus

// ***************************************
// *********** Finding and making them
// ***************************************
/obj/effect/spawner/random/makeshift_gun/Initialize(mapload)
	loot += list(
		/obj/item/weapon/gun/energy/lasgun/lasrifle/scorcher = 3,
		/obj/item/weapon/gun/energy/lasgun/lasrifle/retina_burn = 2,
		/obj/item/weapon/gun/energy/lasgun/lasrifle/lasblender = 1,
		/obj/item/weapon/gun/shotgun/double/sawn/powered_crossbow = 4,
		/obj/item/weapon/gun/grenade_launcher/single_shot/civil_disobedience = 1,
		/obj/item/weapon/gun/rifle/mpi_km/sermak = 2,
		/obj/item/weapon/gun/grenade_launcher/single_shot/flare/flare_gun = 4,
		/obj/item/weapon/gun/shotgun/double/sawn/flare_shotgun = 3,
	)
	return ..()

/datum/crafting_recipe/eris/gun/retina_burn
	result = /obj/item/weapon/gun/energy/lasgun/lasrifle/retina_burn
	reqs = list(/obj/item/gun_part = 4, /obj/item/stack/sheet/metal = 20, /obj/item/stack/sheet/mineral/plastic = 15, /obj/item/stack/sheet/mineral/silver = 5, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/scorcher
	result = /obj/item/weapon/gun/energy/lasgun/lasrifle/scorcher
	reqs = list(/obj/item/gun_part = 2, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 7, /obj/item/stack/sheet/mineral/silver = 2, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/lasblender
	result = /obj/item/weapon/gun/energy/lasgun/lasrifle/lasblender
	reqs = list(/obj/item/weapon/gun/smg/uzi/atreides = 1, /obj/item/gun_part = 2, /obj/item/stack/sheet/plasteel = 6, /obj/item/stack/cable_coil = 5, /obj/item/stack/sheet/glass/glass = 2, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/civil_disobedience
	result = /obj/item/weapon/gun/grenade_launcher/single_shot/civil_disobedience
	reqs = list(/obj/item/gun_part = 4, /obj/item/stack/sheet/metal = 20, /obj/item/stack/sheet/wood = 10, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/sermak
	result = /obj/item/weapon/gun/rifle/mpi_km/sermak
	reqs = list(/obj/item/gun_part = 5, /obj/item/stack/sheet/metal = 20, /obj/item/stack/sheet/mineral/plastic = 10, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/powered_crossbow
	result = /obj/item/weapon/gun/shotgun/double/sawn/powered_crossbow
	reqs = list(/obj/item/stack/sheet/wood = 5, /obj/item/stack/rods = 3, /obj/item/stack/cable_coil = 10, /obj/item/stack/sheet/mineral/plastic = 3, /obj/item/stack/sheet/glass/glass = 2)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/crossbow_bolts
	category = CAT_WEAPON_AMMO
	result = /obj/item/ammo_magazine/handful/crossbow_bolt
	reqs = list(/obj/item/stack/rods = 5)
	time = 2 SECONDS

/datum/crafting_recipe/eris/gun/flare_shotgun
	result = /obj/item/weapon/gun/shotgun/double/sawn/flare_shotgun
	reqs = list(/obj/item/weapon/gun/grenade_launcher/single_shot/flare/flare_gun = 1, /obj/item/stack/sheet/metal = 10)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/gun/pneumatic_cannon
	result = /obj/item/pneumatic_cannon
	reqs = list(/obj/item/stack/sheet/metal = 15, /obj/item/stack/rods = 4)
	tool_behaviors = list(TOOL_WELDER)

/// Whole guns from a factory, a rare thing to find in a heap of junk
/obj/effect/spawner/random/factory_gun
	name = "random factory-made gun"

/obj/effect/spawner/random/factory_gun/Initialize(mapload)
	loot = GLOB.factory_gun_loot
	return ..()
