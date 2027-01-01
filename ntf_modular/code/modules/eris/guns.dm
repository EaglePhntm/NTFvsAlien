/**
 * Handmade guns from CEV-Eris, and the parts to put them together.
 * Original: code/modules/projectiles/guns/projectile/ and code/datums/craft/gun_parts.dm (AGPL v3).
 * They take the ammo we already have that comes closest to theirs.
 */
#define HANDMADE_GUN_SPRITES list(\
	slot_l_hand_str = 'ntf_modular/icons/eris/guns/inhand_left.dmi', \
	slot_r_hand_str = 'ntf_modular/icons/eris/guns/inhand_right.dmi', \
	slot_back_str = 'ntf_modular/icons/eris/guns/back.dmi', \
	slot_s_store_str = 'ntf_modular/icons/eris/guns/suit_store.dmi')

/obj/item/weapon/gun/shotgun/double/sawn/bubba
	name = "HM HG \"Bubba\""
	desc = "Looks unreliable. May blow up in your hands. Holds a single .44 magnum round."
	icon = 'ntf_modular/icons/eris/guns/guns.dmi'
	icon_state = "hm_pistol"
	worn_icon_state = "hm_pistol"
	worn_icon_list = HANDMADE_GUN_SPRITES
	item_map_variant_flags = NONE
	gun_skill_category = SKILL_PISTOLS
	w_class = WEIGHT_CLASS_NORMAL
	caliber = CALIBER_44
	max_chamber_items = 1
	default_ammo_type = /datum/ammo/bullet/revolver/tp44
	fire_sound = 'ntf_modular/sound/eris/hpistol_fire.ogg'
	damage_mult = 1.35
	recoil = 2
	recoil_unwielded = 2
	scatter = 4
	scatter_unwielded = 6
	var/jammed = FALSE
	var/jam_chance = 15

/obj/item/weapon/gun/shotgun/double/sawn/bubba/able_to_fire(mob/user)
	. = ..()
	if(!.)
		return
	if(!jammed && rounds && prob(jam_chance)) //you know, when you try to shoot and "aaaaawwwww"
		jammed = TRUE
		playsound(src, 'ntf_modular/sound/eris/hpistol_cock.ogg', 70, TRUE)
	if(jammed)
		balloon_alert(user, "jammed!")
		return FALSE

/obj/item/weapon/gun/shotgun/double/sawn/bubba/unique_action(mob/user, special_treatment = FALSE)
	if(jammed)
		jammed = FALSE
		balloon_alert(user, "cleared the jam")
		playsound(src, 'ntf_modular/sound/eris/hpistol_cock.ogg', 70, TRUE)
		return TRUE
	return ..()

/obj/item/weapon/gun/shotgun/double/sawn/ponyets
	name = "HM SG \"Ponyets\""
	desc = "Made out of trash, but rather special in its design. Holds a single 12 gauge shell."
	icon = 'ntf_modular/icons/eris/guns/guns.dmi'
	icon_state = "slideshotgun"
	worn_icon_state = "slideshotgun"
	worn_icon_list = HANDMADE_GUN_SPRITES
	item_map_variant_flags = NONE
	max_chamber_items = 1
	equip_slot_flags = ITEM_SLOT_BELT|ITEM_SLOT_BACK
	damage_mult = 0.85
	recoil = 3
	recoil_unwielded = 4

/obj/item/weapon/gun/revolver/cartel
	name = "HM REV \"Cartel\""
	desc = "A handmade revolver built with junk, duct tape and dubious engineering skills. Will it even work? Chambered in .44 magnum."
	icon = 'ntf_modular/icons/eris/guns/guns.dmi'
	icon_state = "handmade_revolver"
	worn_icon_state = "handmade_revolver"
	worn_icon_list = HANDMADE_GUN_SPRITES
	item_map_variant_flags = NONE
	caliber = CALIBER_44
	max_chamber_items = 6
	default_ammo_type = /obj/item/ammo_magazine/revolver
	allowed_ammo_types = list(/obj/item/ammo_magazine/revolver)
	attachable_allowed = list()
	fire_delay = 0.4 SECONDS
	damage_mult = 0.9
	accuracy_mult = 0.85
	scatter = 3
	recoil = 1
	recoil_unwielded = 2

/obj/item/weapon/gun/smg/uzi/luty
	name = "HM SMG Auto \"Luty\""
	desc = "A dead simple open-bolt automatic firearm, easily made and easily concealed. A gun that has gone by many names, from the Grease gun to the Carlo to the Swedish K. Some designs are too good to change. Uses SMG-2 magazines."
	icon = 'ntf_modular/icons/eris/guns/guns.dmi'
	icon_state = "luty"
	worn_icon_state = "luty"
	worn_icon_list = HANDMADE_GUN_SPRITES
	item_map_variant_flags = NONE
	equip_slot_flags = ITEM_SLOT_BELT
	attachable_allowed = list()
	fire_delay = 0.2 SECONDS
	damage_mult = 0.8
	accuracy_mult = 0.85
	scatter = 4
	scatter_unwielded = 8

/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/riose
	name = "HM BR \"Riose\""
	desc = "A handmade bolt action rifle, made from junk and some spare parts. Chambered in 7.62x54mmR."
	icon = 'ntf_modular/icons/eris/guns/guns.dmi'
	icon_state = "riose"
	worn_icon_state = "riose"
	worn_icon_list = HANDMADE_GUN_SPRITES
	item_map_variant_flags = NONE
	attachable_allowed = list()
	starting_attachment_types = list()
	damage_mult = 0.75
	accuracy_mult = 0.85
	scatter = 2
	recoil = 2

/obj/item/weapon/gun/smg/uzi/punch_hole
	name = "HM Motherfucker .35 \"Punch Hole\""
	desc = "A 6 barrel, pump action carbine. Shakes like the devil, but will turn anything in front of you into swiss cheese. Uses SMG-2 magazines."
	icon = 'ntf_modular/icons/eris/guns/guns.dmi'
	icon_state = "motherfucker"
	worn_icon_state = "motherfucker"
	worn_icon_list = HANDMADE_GUN_SPRITES
	item_map_variant_flags = NONE
	equip_slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	attachable_allowed = list()
	gun_firemode_list = list(GUN_FIREMODE_BURSTFIRE)
	burst_amount = 6
	burst_delay = 0.03 SECONDS
	extra_delay = 0.5 SECONDS
	fire_delay = 0.4 SECONDS
	accuracy_mult = 0.7
	scatter = 12
	scatter_unwielded = 20
	recoil = 2
	recoil_unwielded = 4
	aim_slowdown = 0.5
	wield_delay = 0.6 SECONDS
	/// Shots left of the burst it was pumped for
	var/pumped = 0

/obj/item/weapon/gun/smg/uzi/punch_hole/unique_action(mob/user, special_treatment = FALSE)
	if(pumped)
		return ..()
	pumped = burst_amount
	playsound(user, 'sound/weapons/guns/interact/shotgun_pump.ogg', 50, TRUE)
	balloon_alert(user, "pumped")
	return TRUE

/obj/item/weapon/gun/smg/uzi/punch_hole/able_to_fire(mob/user)
	. = ..()
	if(!. || pumped)
		return
	balloon_alert(user, "pump it first")
	return FALSE

/obj/item/weapon/gun/smg/uzi/punch_hole/do_fire(obj/object_to_fire)
	. = ..()
	if(.)
		pumped = max(pumped - 1, 0)

#undef HANDMADE_GUN_SPRITES

/obj/effect/spawner/random/makeshift_gun
	name = "random handmade gun"
	loot = list(
		/obj/item/weapon/gun/shotgun/double/sawn/bubba = 10,
		/obj/item/weapon/gun/shotgun/double/sawn/ponyets = 8,
		/obj/item/weapon/gun/revolver/cartel = 6,
		/obj/item/weapon/gun/smg/uzi/luty = 4,
		/obj/item/weapon/gun/shotgun/pump/bolt/unscoped/riose = 4,
		/obj/item/weapon/gun/smg/uzi/punch_hole = 1,
	)

// ***************************************
// *********** Gun parts
// ***************************************
/obj/item/gun_part
	name = "gun part"
	desc = "Spare part of gun."
	icon = 'ntf_modular/icons/eris/crafts.dmi'
	icon_state = "gun_part_1"
	w_class = WEIGHT_CLASS_SMALL
	/// All look alike but the named ones
	var/generic = TRUE

/obj/item/gun_part/Initialize(mapload)
	. = ..()
	if(generic)
		icon_state = "gun_part_[rand(1, 6)]"

/obj/item/gun_part/grip
	name = "makeshift grip"
	desc = "A makeshift firearm grip from rusted metal and lots of ducttape."
	icon_state = "grip_makeshift"
	generic = FALSE

/obj/item/gun_part/grip/wood
	name = "wood grip"
	desc = "A wood firearm grip, unattached from a firearm."
	icon_state = "grip_wood"

/obj/item/gun_part/grip/black
	name = "plastic grip"
	desc = "A black plastic firearm grip, unattached from a firearm. For sleekness and decorum."
	icon_state = "grip_black"

/obj/item/gun_part/mechanism
	name = "cheap pistol mechanism"
	desc = "All the bits that makes the bullet go bang, all in a small, convenient frame."
	icon_state = "mechanism_pistol"
	generic = FALSE

/obj/item/gun_part/mechanism/revolver
	name = "cheap revolver mechanism"
	desc = "All the bits that makes the bullet go bang, rolling round and round."
	icon_state = "mechanism_revolver"

/obj/item/gun_part/mechanism/shotgun
	name = "cheap shotgun mechanism"
	desc = "All the bits that makes the bullet go bang, perfect for long shells."
	icon_state = "mechanism_shotgun"

/obj/item/gun_part/mechanism/smg
	name = "cheap SMG mechanism"
	desc = "All the bits that makes the bullet go bang, in a speedy package."
	icon_state = "mechanism_smg"

/obj/item/gun_part/mechanism/boltgun
	name = "manual-action mechanism"
	desc = "All the bits that makes the bullet go bang, slow and methodical."
	icon_state = "mechanism_boltaction"

/obj/item/gun_part/barrel
	name = "cheap 9mm barrel"
	desc = "A gun barrel, which keeps the bullet going in the right direction. Chambered for pistol rounds."
	icon_state = "barrel_35"
	generic = FALSE

/obj/item/gun_part/barrel/magnum
	name = "cheap .44 barrel"
	desc = "A gun barrel, which keeps the bullet going in the right direction. Chambered in magnum."
	icon_state = "barrel_40"

/obj/item/gun_part/barrel/rifle
	name = "cheap 7.62 barrel"
	desc = "A gun barrel, which keeps the bullet going in the right direction. Chambered for rifle rounds."
	icon_state = "barrel_30"

/obj/item/gun_part/barrel/shotgun
	name = "cheap shotgun barrel"
	desc = "A gun barrel, which keeps the bullet going in the right direction. Chambered in 12 gauge."
	icon_state = "barrel_50"

/// Takes a grip, a mechanism and a barrel, then turns into a gun. Some already hold a part or two when found.
/obj/item/gun_part/frame
	name = "Handmade pistol frame"
	desc = "A handmade pistol frame. It is, without a doubt, absolute trash."
	icon_state = "frame_pistol_hm"
	generic = FALSE
	w_class = WEIGHT_CLASS_NORMAL
	var/result = /obj/item/weapon/gun/shotgun/double/sawn/bubba
	/// Parts it needs, name = type
	var/list/needed = list("grip" = /obj/item/gun_part/grip/wood, "mechanism" = /obj/item/gun_part/mechanism, "barrel" = /obj/item/gun_part/barrel/magnum)

/obj/item/gun_part/frame/examine(mob/user)
	. = ..()
	for(var/part_name in needed)
		var/obj/item/gun_part/part = needed[part_name]
		if(locate(part_name == "grip" ? /obj/item/gun_part/grip : part) in contents)
			. += span_notice("It has a [part_name] installed.")
		else
			. += span_warning("It needs \a [part::name].")
	if(is_complete())
		. += span_notice("Use it in your hand to put the gun together. Alt-click takes a part back out.")

/obj/item/gun_part/frame/proc/is_complete()
	return length(contents) >= length(needed)

/obj/item/gun_part/frame/attackby(obj/item/attacking_item, mob/user, params)
	if(!istype(attacking_item, /obj/item/gun_part) || istype(attacking_item, /obj/item/gun_part/frame))
		return ..()
	for(var/part_name in needed)
		var/part_type = needed[part_name]
		// Any grip fits, it's all duct tape in the end
		if(part_name == "grip")
			part_type = /obj/item/gun_part/grip
		if(!istype(attacking_item, part_type) || (part_name != "grip" && attacking_item.type != part_type))
			continue
		if(locate(part_type) in contents)
			balloon_alert(user, "already has one")
			return
		if(!user.transferItemToLoc(attacking_item, src))
			return
		playsound(src, 'ntf_modular/sound/eris/hpistol_cock.ogg', 50, TRUE)
		balloon_alert(user, "[part_name] installed")
		return
	balloon_alert(user, "doesn't fit")

/obj/item/gun_part/frame/attack_self(mob/user)
	. = ..()
	if(!is_complete())
		balloon_alert(user, "parts missing!")
		return
	balloon_alert(user, "assembling...")
	if(!do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_BUILD) || !is_complete() || !user.is_holding(src))
		return
	var/obj/item/weapon/gun/built = new result(user.drop_location())
	user.temporarilyRemoveItemFromInventory(src)
	user.put_in_hands(built)
	to_chat(user, span_notice("You assemble \the [built]."))
	qdel(src)

/obj/item/gun_part/frame/AltClick(mob/user)
	if(!length(contents) || !user.Adjacent(src) || user.incapacitated())
		return ..()
	var/obj/item/part = contents[length(contents)]
	user.put_in_hands(part)
	balloon_alert(user, "removed")

/obj/item/gun_part/frame/revolver
	name = "Handmade revolver frame"
	desc = "A handmade revolver. The second most ancient gun design, made with scrap and spit."
	icon_state = "frame_revolver_hm"
	result = /obj/item/weapon/gun/revolver/cartel
	needed = list("grip" = /obj/item/gun_part/grip/wood, "mechanism" = /obj/item/gun_part/mechanism/revolver, "barrel" = /obj/item/gun_part/barrel/magnum)

/obj/item/gun_part/frame/ponyets
	name = "Ponyets frame"
	desc = "A Ponyets. One shot, better make it count. And try not to blow your fingers off."
	icon_state = "frame_ponyets"
	result = /obj/item/weapon/gun/shotgun/double/sawn/ponyets
	needed = list("grip" = /obj/item/gun_part/grip/wood, "mechanism" = /obj/item/gun_part/mechanism/shotgun, "barrel" = /obj/item/gun_part/barrel/shotgun)

/obj/item/gun_part/frame/luty
	name = "Luty frame"
	desc = "A Luty SMG. It rattles a bit, but it's okay. Just don't shake it too hard."
	icon_state = "frame_luty"
	result = /obj/item/weapon/gun/smg/uzi/luty
	needed = list("grip" = /obj/item/gun_part/grip/black, "mechanism" = /obj/item/gun_part/mechanism/smg, "barrel" = /obj/item/gun_part/barrel)

/obj/item/gun_part/frame/riose
	name = "Riose frame"
	desc = "A Riose bolt-action rifle frame. For hunting or endless maintenance warfare."
	icon_state = "frame_riose"
	result = /obj/item/weapon/gun/shotgun/pump/bolt/unscoped/riose
	needed = list("grip" = /obj/item/gun_part/grip/wood, "mechanism" = /obj/item/gun_part/mechanism/boltgun, "barrel" = /obj/item/gun_part/barrel/rifle)

/obj/item/gun_part/frame/punch_hole
	name = "Motherfucker frame"
	desc = "The Motherfucker. You just know someone is about to have a bad day."
	icon_state = "frame_motherfucker"
	result = /obj/item/weapon/gun/smg/uzi/punch_hole
	needed = list("grip" = /obj/item/gun_part/grip/wood, "mechanism" = /obj/item/gun_part/mechanism/shotgun, "barrel" = /obj/item/gun_part/barrel)

/// Frames found in scrap come with one or two parts already in
/obj/effect/spawner/random/gun_frame
	name = "random gun frame"
	loot = list(
		/obj/item/gun_part/frame = 10,
		/obj/item/gun_part/frame/ponyets = 8,
		/obj/item/gun_part/frame/revolver = 8,
		/obj/item/gun_part/frame/luty = 5,
		/obj/item/gun_part/frame/riose = 5,
		/obj/item/gun_part/frame/punch_hole = 2,
	)

/obj/effect/spawner/random/gun_frame/spawn_loot(lootcount_override)
	var/frame_type = pickweight(loot)
	var/obj/item/gun_part/frame/found = new frame_type(loc)
	var/list/options = list()
	for(var/part_name in found.needed)
		options += found.needed[part_name]
	for(var/i in 1 to rand(1, 2))
		var/part_type = pick_n_take(options)
		new part_type(found)

/obj/effect/spawner/random/gun_part
	name = "random gun part"
	loot = list(
		/obj/item/gun_part/grip = 6,
		/obj/item/gun_part/grip/wood = 10,
		/obj/item/gun_part/grip/black = 6,
		/obj/item/gun_part/mechanism = 6,
		/obj/item/gun_part/mechanism/revolver = 6,
		/obj/item/gun_part/mechanism/shotgun = 6,
		/obj/item/gun_part/mechanism/smg = 4,
		/obj/item/gun_part/mechanism/boltgun = 4,
		/obj/item/gun_part/barrel = 6,
		/obj/item/gun_part/barrel/magnum = 6,
		/obj/item/gun_part/barrel/rifle = 4,
		/obj/item/gun_part/barrel/shotgun = 6,
	)

// ***************************************
// *********** Recipes
// ***************************************
/// Eris makes these from sheets alone. A few gun parts are needed here, so that scavenging comes first.
/datum/crafting_recipe/eris/New()
	. = ..()
	// A frame someone is putting parts in isn't a spare part
	if(/obj/item/gun_part in reqs)
		blacklist += typesof(/obj/item/gun_part/frame)

/datum/crafting_recipe/eris/gun
	category = CAT_WEAPON_RANGED
	time = 10 SECONDS

/datum/crafting_recipe/eris/gun/bubba
	result = /obj/item/weapon/gun/shotgun/double/sawn/bubba
	reqs = list(/obj/item/gun_part = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/wood = 5, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/gun/cartel
	result = /obj/item/weapon/gun/revolver/cartel
	reqs = list(/obj/item/gun_part = 2, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/wood = 4, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/ponyets
	result = /obj/item/weapon/gun/shotgun/double/sawn/ponyets
	reqs = list(/obj/item/gun_part = 2, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/wood = 6, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/riose
	result = /obj/item/weapon/gun/shotgun/pump/bolt/unscoped/riose
	reqs = list(/obj/item/gun_part = 3, /obj/item/stack/sheet/metal = 13, /obj/item/stack/sheet/wood = 5, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/gun/luty
	result = /obj/item/weapon/gun/smg/uzi/luty
	reqs = list(/obj/item/gun_part = 3, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 5, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/gun/punch_hole
	result = /obj/item/weapon/gun/smg/uzi/punch_hole
	reqs = list(/obj/item/gun_part = 5, /obj/item/stack/sheet/metal = 20, /obj/item/stack/sheet/plasteel = 10, /obj/item/stack/sheet/wood = 10, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_SCREWDRIVER)
