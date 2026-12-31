/**
 * Makeshift tools, weapons and armor from CEV-Eris, with their recipes. Made in the crafting menu.
 * Original: code/datums/craft/ and code/game/objects/items/weapons/ (AGPL v3).
 */
/obj/item/duct_tape
	name = "duct tape"
	desc = "The technomancer's eternal friend. Fixes just about anything, for a while at least."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "taperoll"
	w_class = WEIGHT_CLASS_SMALL

/obj/item/armor_part
	name = "armor part"
	desc = "Spare part of armor."
	icon = 'ntf_modular/icons/eris/crafts.dmi'
	icon_state = "armor_part"
	w_class = WEIGHT_CLASS_SMALL

#define MAKESHIFT_INHANDS list(slot_l_hand_str = 'ntf_modular/icons/eris/guns/inhand_left.dmi', slot_r_hand_str = 'ntf_modular/icons/eris/guns/inhand_right.dmi')

// ***************************************
// *********** Tools
// ***************************************
/obj/item/tool/screwdriver/improvised
	name = "screwpusher"
	desc = "A little metal rod wrapped in tape, barely qualifies as a tool."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "impro_screwdriver"
	worn_icon_state = "impro_screwdriver"
	worn_icon_list = MAKESHIFT_INHANDS
	random_color = FALSE
	toolspeed = 2

/obj/item/tool/wirecutters/improvised
	name = "wiremanglers"
	desc = "An improvised monstrosity made of bent rods which can sometimes be used to snip things."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "impro_cutter"
	worn_icon_state = "impro_cutter"
	worn_icon_list = MAKESHIFT_INHANDS
	toolspeed = 1.3

/obj/item/tool/wirecutters/improvised/Initialize(mapload)
	. = ..()
	icon_state = "impro_cutter"
	worn_icon_state = "impro_cutter"

/obj/item/tool/crowbar/improvised
	name = "rebar"
	desc = "A pair of metal rods laboriously twisted into a useful shape."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "impro_crowbar"
	worn_icon_state = "impro_crowbar"
	worn_icon_list = MAKESHIFT_INHANDS
	force = 15
	toolspeed = 2.5

/obj/item/tool/wrench/improvised
	name = "sheet spanner"
	desc = "A flat bit of metal with some usefully shaped holes cut into it."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "impro_wrench"
	worn_icon_state = "impro_wrench"
	worn_icon_list = MAKESHIFT_INHANDS
	force = 3
	toolspeed = 1.5

/obj/item/tool/shovel/improvised
	name = "junk shovel"
	desc = "A large but fragile tool for moving dirt and rock, made by hand."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "impro_shovel"
	dirt_overlay = null
	force = 10

/obj/item/tool/weldingtool/improvised
	name = "jury-rigged torch"
	desc = "An assembly of pipes attached to a little gas tank. Serves capably as a welder, though a bit risky."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "ghettowelder"
	base_icon_state = "ghettowelder"
	worn_icon_state = "ghettowelder"
	worn_icon_list = MAKESHIFT_INHANDS
	max_fuel = 15
	toolspeed = 2

/obj/item/tool/weldingtool/improvised/update_icon_state()
	icon_state = "ghettowelder"

/obj/item/tool/weldingtool/improvised/update_overlays()
	SHOULD_CALL_PARENT(FALSE)
	return list()

/obj/item/weapon/makeshift
	icon = 'ntf_modular/icons/eris/gear.dmi'
	worn_icon_list = MAKESHIFT_INHANDS
	atom_flags = CONDUCT
	equip_slot_flags = ITEM_SLOT_BELT
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/weapon/makeshift/choppa
	name = "choppa"
	desc = "A wicked serrated blade made of whatever nasty sharp things you could find."
	icon_state = "impro_saw"
	worn_icon_state = "impro_saw"
	force = 15
	sharp = IS_SHARP_ITEM_ACCURATE
	edge = TRUE
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("chops", "tears", "cuts")

/obj/item/weapon/makeshift/shiv
	name = "shiv"
	desc = "A pointy piece of glass, abraded to an edge and wrapped in tape for a handle."
	icon_state = "impro_shiv"
	worn_icon_state = "impro_screwdriver"
	force = 10
	w_class = WEIGHT_CLASS_SMALL
	sharp = IS_SHARP_ITEM_ACCURATE
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("stabs", "slashes")

// ***************************************
// *********** Weapons
// ***************************************
/obj/item/weapon/makeshift/nailstick
	name = "nailed stick"
	desc = "Stick with some nails in it. Looks sharp enough."
	icon_state = "hm_spikeclub"
	worn_icon_state = "hm_spikeclub"
	force = 15
	throwforce = 15
	attack_verb = list("beats", "slams", "smacks", "strikes", "batters")

/obj/item/weapon/makeshift/junkblade
	name = "junkblade"
	desc = "Hack and slash!"
	icon_state = "msword"
	worn_icon_state = "msword"
	force = 26
	penetration = 10
	sharp = IS_SHARP_ITEM_BIG
	edge = TRUE
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("attacks", "slashes", "stabs", "slices", "tears", "rips", "dices", "cuts")

/obj/item/weapon/makeshift/mace
	name = "makeshift mace"
	desc = "Some metal attached to the end of a stick, for applying blunt force trauma to a roach."
	icon_state = "ghetto_mace"
	worn_icon_state = "ghetto_mace"
	force = 20
	attack_verb = list("smashes", "beats", "slams", "smacks", "strikes", "batters", "bonks")

/obj/item/weapon/twohanded/makeshift_axe
	name = "makeshift axe"
	desc = "A heavy plasteel blade affixed to a welded metal shaft, for close up carnage."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "makeshift_axe"
	worn_icon_state = "makeshift_axe"
	worn_icon_list = MAKESHIFT_INHANDS
	force = 20
	force_activated = 45
	penetration = 10
	sharp = IS_SHARP_ITEM_BIG
	edge = TRUE
	w_class = WEIGHT_CLASS_BULKY
	equip_slot_flags = ITEM_SLOT_BACK
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb = list("chops", "tears", "cuts", "cleaves", "slashes")

/obj/item/weapon/twohanded/makeshift_axe/homewrecker
	name = "homewrecker"
	desc = "A large steel chunk welded to a long handle which resembles a sledgehammer. Extremely heavy."
	icon_state = "homewrecker0"
	worn_icon_state = "homewrecker0"
	force = 15
	force_activated = 50
	sharp = FALSE
	edge = FALSE
	attack_speed = 15
	hitsound = 'sound/weapons/smash.ogg'
	attack_verb = list("smashes", "slams", "batters", "crushes")

/obj/item/weapon/twohanded/makeshift_axe/halberd
	name = "makeshift halberd"
	desc = "Slap a heavy blade on some rods duct-taped together and call it a day."
	icon_state = "makeshift_halberd"
	worn_icon_state = "makeshift_halberd"
	force = 26
	force_activated = 45
	reach = 2

/obj/item/weapon/shield/riot/buckler
	name = "round handmade shield"
	desc = "A handmade stout shield, that protects the wielder while not weighting them down."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "buckler"
	worn_icon_state = "buckler"
	worn_icon_list = MAKESHIFT_INHANDS
	max_integrity = 170
	equip_slot_flags = NONE
	soft_armor = list(MELEE = 30, BULLET = 10, LASER = 0, ENERGY = 20, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	hard_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)

// ***************************************
// *********** Armor
// ***************************************
/obj/item/clothing/head/helmet/handmade
	name = "handmade combat helmet"
	desc = "It looks like it was made from a bucket and some steel. Uncomfortable and heavy but better than nothing."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "helmet_handmade"
	worn_icon_state = "helmet_handmade"
	worn_icon_list = list(slot_head_str = 'ntf_modular/icons/eris/worn_head.dmi')
	item_map_variant_flags = NONE
	soft_armor = list(MELEE = 25, BULLET = 25, LASER = 25, ENERGY = 10, BOMB = 35, BIO = 0, FIRE = 5, ACID = 5)

/obj/item/clothing/suit/armor/vest/handmade
	name = "handmade armor vest"
	desc = "An armored vest of dubious quality. Provides decent protection against physical damage, for a piece of crap."
	icon = 'ntf_modular/icons/eris/gear.dmi'
	icon_state = "armor_handmade"
	worn_icon_state = "armor_handmade"
	worn_icon_list = list(slot_wear_suit_str = 'ntf_modular/icons/eris/worn_suit.dmi')
	soft_armor = list(MELEE = 25, BULLET = 25, LASER = 25, ENERGY = 10, BOMB = 20, BIO = 0, FIRE = 5, ACID = 5)

/obj/item/clothing/suit/armor/vest/handmade/full
	name = "full handmade armor vest"
	desc = "An armored vest of dubious quality. This one has had metal sheets attached to the shoulders and knees to be used as makeshift shoulderpads and kneepads."
	icon_state = "armor_handmade_fullbody"
	worn_icon_state = "armor_handmade_fullbody"
	armor_protection_flags = CHEST|GROIN|ARMS|LEGS
	slowdown = 0.3

#undef MAKESHIFT_INHANDS

/obj/effect/spawner/random/makeshift_tool
	name = "random makeshift tool"
	loot = list(
		/obj/item/tool/screwdriver/improvised = 10,
		/obj/item/tool/wirecutters/improvised = 6,
		/obj/item/tool/crowbar/improvised = 14,
		/obj/item/tool/wrench/improvised = 10,
		/obj/item/tool/shovel/improvised = 7,
		/obj/item/tool/weldingtool/improvised = 8,
		/obj/item/weapon/makeshift/choppa = 10,
		/obj/item/weapon/makeshift/nailstick = 4,
		/obj/item/weapon/makeshift/mace = 2,
		/obj/item/weapon/makeshift/junkblade = 1,
	)

// ***************************************
// *********** Recipes
// ***************************************
/datum/crafting_recipe/eris
	time = 5 SECONDS
	category = CAT_TOOLS

/datum/crafting_recipe/eris/shiv
	result = /obj/item/weapon/makeshift/shiv
	reqs = list(/obj/item/shard = 1, /obj/item/duct_tape = 1)
	category = CAT_WEAPON_MELEE

/datum/crafting_recipe/eris/screwpusher
	result = /obj/item/tool/screwdriver/improvised
	reqs = list(/obj/item/stack/rods = 1, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/wiremanglers
	result = /obj/item/tool/wirecutters/improvised
	reqs = list(/obj/item/stack/rods = 2)
	tool_behaviors = list(TOOL_CROWBAR, TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/rebar
	result = /obj/item/tool/crowbar/improvised
	reqs = list(/obj/item/stack/rods = 2)
	time = 30 SECONDS

/datum/crafting_recipe/eris/sheetspanner
	result = /obj/item/tool/wrench/improvised
	reqs = list(/obj/item/stack/sheet/metal = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/junkshovel
	result = /obj/item/tool/shovel/improvised
	reqs = list(/obj/item/stack/sheet/metal = 1, /obj/item/stack/rods = 1, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/choppa
	result = /obj/item/weapon/makeshift/choppa
	reqs = list(/obj/item/stack/rods = 1, /obj/item/shard = 1)
	tool_behaviors = list(TOOL_WIRECUTTER)

/datum/crafting_recipe/eris/jurytorch
	result = /obj/item/tool/weldingtool/improvised
	reqs = list(/obj/item/stack/sheet/metal = 5, /obj/item/tank/emergency_oxygen = 1, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_SCREWDRIVER)

/datum/crafting_recipe/eris/weapon
	category = CAT_WEAPON_MELEE

/datum/crafting_recipe/eris/weapon/nailed_bat
	result = /obj/item/weapon/makeshift/nailstick
	reqs = list(/obj/item/stack/sheet/wood = 6, /obj/item/stack/rods = 3)

/datum/crafting_recipe/eris/weapon/junkblade
	result = /obj/item/weapon/makeshift/junkblade
	reqs = list(/obj/item/stack/rods = 2, /obj/item/stack/sheet/plasteel = 5, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/weapon/mace
	result = /obj/item/weapon/makeshift/mace
	reqs = list(/obj/item/stack/rods = 5, /obj/item/stack/sheet/metal = 5)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/weapon/axe
	result = /obj/item/weapon/twohanded/makeshift_axe
	reqs = list(/obj/item/stack/rods = 3, /obj/item/stack/sheet/plasteel = 3)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/weapon/homewrecker
	result = /obj/item/weapon/twohanded/makeshift_axe/homewrecker
	reqs = list(/obj/item/stack/rods = 5, /obj/item/stack/sheet/metal = 10, /obj/item/duct_tape = 1)
	tool_behaviors = list(TOOL_WELDER)

/datum/crafting_recipe/eris/weapon/halberd
	result = /obj/item/weapon/twohanded/makeshift_axe/halberd
	reqs = list(/obj/item/stack/rods = 3, /obj/item/stack/sheet/metal = 5, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/weapon/buckler
	result = /obj/item/weapon/shield/riot/buckler
	reqs = list(/obj/item/stack/sheet/wood = 12, /obj/item/stack/rods = 4, /obj/item/stack/sheet/metal = 2)

/datum/crafting_recipe/eris/armor
	category = CAT_CLOTHING

/datum/crafting_recipe/eris/armor/vest
	result = /obj/item/clothing/suit/armor/vest/handmade
	reqs = list(/obj/item/clothing/under = 1, /obj/item/armor_part = 1, /obj/item/stack/sheet/metal = 5, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/armor/vest_full
	result = /obj/item/clothing/suit/armor/vest/handmade/full
	reqs = list(/obj/item/clothing/suit/armor/vest/handmade = 1, /obj/item/armor_part = 2, /obj/item/stack/sheet/metal = 10, /obj/item/duct_tape = 1)

/datum/crafting_recipe/eris/armor/helmet
	result = /obj/item/clothing/head/helmet/handmade
	reqs = list(/obj/item/reagent_containers/glass/bucket = 1, /obj/item/stack/sheet/metal = 4, /obj/item/stack/cable_coil = 2)
