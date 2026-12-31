/**
 * Scrap piles from CEV-Eris.
 * Original: code/modules/scrap/scrap.dm (AGPL v3).
 * Search them by hand (gloves help) and dig deeper with a shovel. Their loot categories are matched to our own loot spawners.
 */
#define SCRAP_JUNK list(\
	/obj/effect/spawner/random/misc/trash = 30, \
	/obj/effect/spawner/random/misc/shard = 8, \
	/obj/item/stack/rods = 10, \
	/obj/item/stack/cable_coil/cut = 6, \
	/obj/effect/spawner/random/engineering/metal = 8, \
	/obj/effect/spawner/random/engineering/wood = 6, \
	/obj/item/duct_tape = 6, \
	/obj/effect/spawner/random/misc/table_parts = 3, \
	/obj/effect/spawner/random/engineering/glass = 4, \
	/obj/item/stack/sheet/mineral/plastic = 4)

/obj/structure/scrap_pile
	name = "scrap pile"
	desc = "Pile of industrial debris. It could use a shovel and pair of hands in gloves."
	icon = 'ntf_modular/icons/eris/scrap/base.dmi'
	icon_state = "small"
	density = FALSE
	anchored = TRUE
	layer = BELOW_OBJ_LAYER
	max_integrity = 150
	coverage = 20
	/// Amount of things in it
	var/loot_min = 6
	var/loot_max = 12
	/// What sets this pile apart, by weight. Half the finds come from here, the rest is junk.
	var/list/special_loot = list(
		/obj/effect/spawner/random/engineering/tool = 6,
		/obj/effect/spawner/random/engineering/tech_supply = 4,
		/obj/effect/spawner/random/clothing/general = 3,
		/obj/item/gun_part = 2,
		/obj/item/armor_part = 2,
	)
	/// Turns up about once in every other pile
	var/list/rare_loot = list(
		/obj/item/gun_part = 6,
		/obj/effect/spawner/random/gun_frame = 4,
		/obj/effect/spawner/random/weaponry/shiv = 4,
		/obj/effect/spawner/random/engineering/insulatedgloves = 2,
		/obj/effect/spawner/random/engineering/plasteel = 4,
		/obj/effect/spawner/random/makeshift_tool = 6,
	)
	var/rare_item_chance = 50
	/// Shovelfuls until it's cleared
	var/dig_amount = 4
	var/dig_total = 4
	/// Icon file its pieces come from, how many and how far apart
	var/parts_icon = 'ntf_modular/icons/eris/scrap/trash.dmi'
	var/base_min = 5
	var/base_max = 8
	var/base_spread = 12
	/// Chance that something large is buried at the bottom, and what it can be
	var/big_item_chance = 40
	var/list/big_items = list(
		/obj/structure/closet = 6,
		/obj/structure/closet/crate = 6,
		/obj/effect/spawner/random/misc/structure/chair_or_metal = 5,
		/obj/effect/spawner/random/machinery/machine_frame = 4,
		/obj/effect/spawner/random/engineering/structure/tank = 3,
		/obj/effect/spawner/random/misc/structure/barrel = 5,
		/obj/effect/spawner/random/machinery/random_broken_computer/small = 3,
	)
	var/big_item_type
	/// What's still buried, as paths
	var/list/buried
	COOLDOWN_DECLARE(step_cooldown)

/obj/structure/scrap_pile/Initialize(mapload)
	. = ..()
	dig_total = dig_amount
	create_storage(/datum/storage/scrap)
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_stepped_on))
	AddElement(/datum/element/connect_loc, connections)
	update_appearance(UPDATE_OVERLAYS)

/datum/storage/scrap
	max_w_class = WEIGHT_CLASS_GIGANTIC
	storage_slots = null
	max_storage_space = 50 //was 200 but it makes item backgrounds too tiny and items render too stacked together.
	use_sound = null

// You take things out of a pile, you don't store them in there
/datum/storage/scrap/can_be_inserted(obj/item/item_to_insert, mob/user, warning = TRUE)
	return FALSE

/obj/structure/scrap_pile/Destroy()
	for(var/obj/item/thing in contents)
		qdel(thing)
	return ..()

/obj/structure/scrap_pile/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	for(var/obj/item/thing in contents)
		thing.forceMove(drop_location())
	return ..()

/// Random bits of trash in a heap, like Eris draws them
/obj/structure/scrap_pile/update_overlays()
	. = ..()
	var/static/list/part_states = list()
	if(!part_states["[parts_icon]"])
		part_states["[parts_icon]"] = icon_states(parts_icon) - ""
	for(var/i in 1 to rand(base_min, base_max))
		var/mutable_appearance/piece = mutable_appearance(parts_icon, pick(part_states["[parts_icon]"]))
		piece.color = pick("#996633", "#663300", "#666666", null)
		piece.pixel_w = rand(-base_spread, base_spread)
		piece.pixel_z = rand(-base_spread, base_spread)
		piece.transform = matrix().Turn(pick(0, 90, 180, 270))
		. += piece

/obj/structure/scrap_pile/examine(mob/user)
	. = ..()
	if(dig_amount > 0)
		. += span_notice("You could sift through it with a shovel to uncover more contents.")
	if(isliving(user) && get_dist(user, src) <= 2)
		make_loot()
	if(big_item_type)
		. += span_danger("You can make out the corners of something large buried in here. Keep digging and removing things to uncover it!")

/// Fills the pile, the first time anyone looks into it
/obj/structure/scrap_pile/proc/make_loot()
	if(buried)
		return
	buried = list()
	var/amount = rand(loot_min, loot_max)
	var/list/junk = SCRAP_JUNK
	for(var/i in 1 to amount)
		buried += pickweight(prob(50) ? special_loot : junk)
	if(prob(rare_item_chance))
		buried += pickweight(rare_loot)
	if(prob(big_item_chance))
		big_item_type = pickweight(big_items)
	shuffle_inplace(buried)
	uncover(max(2, round(amount / 3)))
	while(!length(contents) && length(buried)) // Some random loot turns out to be nothing
		uncover(1)

/// Brings buried things to the surface
/obj/structure/scrap_pile/proc/uncover(amount)
	for(var/i in 1 to min(amount, length(buried)))
		var/loot_type = buried[length(buried)]
		buried.len--
		new loot_type(src)
	for(var/atom/movable/thing AS in contents)
		if(!isitem(thing))
			thing.forceMove(drop_location())
			continue
		var/obj/item/found = thing
		found.pixel_x = 0
		found.pixel_y = 0
		if(prob(80))
			found.make_old()

/// Cuts from sharp debris. Gloves keep most of them away
/obj/structure/scrap_pile/proc/hurt_hand(mob/living/carbon/human/user)
	if(!prob(15) || !ishuman(user) || (user.gloves && prob(90)) || (user.species.species_flags & ROBOTIC_LIMBS))
		return FALSE
	to_chat(user, span_danger("Ouch! You cut yourself while picking through \the [src]."))
	user.apply_damage(5, BRUTE, user.hand ? BODY_ZONE_PRECISE_L_HAND : BODY_ZONE_PRECISE_R_HAND, updating_health = TRUE)
	if(prob(20))
		user.reagents.add_reagent(/datum/reagent/toxin, 3)
	return TRUE

/obj/structure/scrap_pile/attack_hand(mob/living/user)
	if(!isliving(user) || user.incapacitated())
		return ..()
	if(hurt_hand(user))
		return
	make_loot()
	playsound(src, "ntf_modular/sound/eris/rummage[rand(1, 6)].ogg", 50, TRUE)
	user.visible_message(span_notice("[user] [pick("pokes around in", "searches", "scours", "digs through", "rummages through", "goes through", "picks through")] \the [src]."))
	storage_datum.open(user)

/obj/structure/scrap_pile/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!istype(attacking_item, /obj/item/tool/shovel))
		return attacking_item.force ? ..() : attack_hand(user)
	if(LAZYACCESS(user.do_actions, src))
		return
	make_loot()
	playsound(src, 'sound/weapons/shovel.ogg', 40, TRUE)
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	dig(user)

/// One shovelful. The last one clears the pile and frees whatever large thing lies under it
/obj/structure/scrap_pile/proc/dig(mob/living/user)
	dig_amount--
	user?.visible_message(span_notice("[user] digs through \the [src]."))
	if(dig_amount > 0)
		uncover(CEILING(length(buried) / dig_amount, 1))
		balloon_alert(user, "uncovered more")
		return
	uncover(length(buried))
	visible_message(span_notice("\The [src] is cleared out!"))
	if(big_item_type)
		visible_message(span_notice("Something large is uncovered from beneath \the [src]!"))
		new big_item_type(drop_location())
	deconstruct(TRUE)

/obj/structure/scrap_pile/ex_act(severity)
	for(var/i in 1 to 4)
		var/scrap_type = pick(/obj/item/stack/rods, /obj/item/shard)
		var/obj/item/scrap = new scrap_type(loc)
		scrap.throw_at(locate(x + rand(-5, 5), y + rand(-5, 5), z), 4, 1)
	return ..()

// Don't walk over it barefoot
/obj/structure/scrap_pile/proc/on_stepped_on(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(!isliving(arrived) || arrived == src || arrived.throwing || !COOLDOWN_FINISHED(src, step_cooldown))
		return
	COOLDOWN_START(src, step_cooldown, 1 SECONDS)
	playsound(loc, 'sound/effects/glass_step.ogg', 25, TRUE)
	if(!ishuman(arrived))
		return
	var/mob/living/carbon/human/stepper = arrived
	if(stepper.shoes || stepper.buckled || stepper.lying_angle || (stepper.species.species_flags & (ROBOTIC_LIMBS|NO_PAIN)))
		return
	to_chat(stepper, span_danger("You step on \the [src]!"))
	ASYNC
		stepper.apply_damage(5, BRUTE, pick(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT), updating_health = TRUE)
		stepper.Knockdown(3 SECONDS)

/// Makes found things look their age. Eris also wears down their stats, ours only look it
/obj/item/proc/make_old()
	if(findtext(name, "old ") == 1 || (item_flags & ITEM_ABSTRACT))
		return
	name = "[pick("old", "worn", "rusted", "weathered", "expired", "dirty", "frayed", "beaten", "ancient", "tarnished")] [name]"
	desc += " [pick("Its warranty has expired.", "The inscriptions on this thing have been erased by time.", "Looks completely ruined.", "It is difficult to make out what this thing once was.", "A relic from a bygone age.")]"
	if(!color && prob(80))
		color = pick("#AA7744", "#774411", "#777777")

/obj/item/stack/make_old()
	return

// ***************************************
// *********** Kinds of piles
// ***************************************
/obj/structure/scrap_pile/large
	name = "large scrap pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 9
	loot_max = 18
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16

/obj/structure/scrap_pile/medical
	name = "medical refuse pile"
	desc = "Pile of medical refuse. They sure don't cut expenses on these."
	parts_icon = 'ntf_modular/icons/eris/scrap/medical_trash.dmi'
	special_loot = list(
		/obj/effect/spawner/random/medical/pillbottle = 6,
		/obj/effect/spawner/random/medical/heal_pack = 8,
		/obj/effect/spawner/random/medical/syringe = 8,
		/obj/effect/spawner/random/medical/surgical = 5,
		/obj/effect/spawner/random/medical/medbottle = 4,
		/obj/effect/spawner/random/medical/firstaid = 1,
		/obj/effect/spawner/random/medical/health_analyzer = 2,
	)

/obj/structure/scrap_pile/medical/large
	name = "large medical refuse pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 7
	loot_max = 18
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16
	big_item_chance = 60

/obj/structure/scrap_pile/vehicle
	name = "industrial debris pile"
	desc = "Pile of used machinery. You could use tools from this to build something."
	parts_icon = 'ntf_modular/icons/eris/scrap/vehicle.dmi'
	special_loot = list(
		/obj/effect/spawner/random/engineering/tool = 8,
		/obj/effect/spawner/random/engineering/powercell = 4,
		/obj/effect/spawner/random/engineering/assemblies = 4,
		/obj/effect/spawner/random/engineering/tech_supply = 5,
		/obj/effect/spawner/random/engineering/toolbox = 1,
		/obj/effect/spawner/random/engineering/metal = 6,
		/obj/effect/spawner/random/engineering/fuelcell = 1,
		/obj/effect/spawner/random/makeshift_tool = 4,
		/obj/item/armor_part = 5,
	)

/obj/structure/scrap_pile/vehicle/large
	name = "large industrial debris pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 11
	loot_max = 18
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16
	big_item_chance = 100

/obj/structure/scrap_pile/food
	name = "food trash pile"
	desc = "Pile of thrown away food. Someone sure have lots of spare food while children on Mars are starving."
	parts_icon = 'ntf_modular/icons/eris/scrap/food_trash.dmi'
	special_loot = list(
		/obj/effect/spawner/random/food_or_drink/packagedbar = 6,
		/obj/effect/spawner/random/food_or_drink/sugary_snack = 6,
		/obj/effect/spawner/random/food_or_drink/drink_cans = 6,
		/obj/effect/spawner/random/food_or_drink/drink_alcohol_bottle = 4,
		/obj/effect/spawner/random/misc/cigarettes = 3,
		/obj/effect/spawner/random/food_or_drink/kitchenknife = 1,
	)

/obj/structure/scrap_pile/food/large
	name = "large food trash pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 13
	loot_max = 20
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16
	big_item_chance = 50

/obj/structure/scrap_pile/guns
	name = "gun refuse pile"
	desc = "Pile of military supply refuse. Who thought it was a clever idea to throw that out?"
	parts_icon = 'ntf_modular/icons/eris/scrap/guns_trash.dmi'
	loot_min = 7
	loot_max = 10
	special_loot = list(
		/obj/item/gun_part = 20,
		/obj/effect/spawner/random/gun_part = 15,
		/obj/effect/spawner/random/gun_frame = 6,
		/obj/effect/spawner/random/weaponry/ammo = 12,
		/obj/effect/spawner/random/weaponry/shiv = 5,
		/obj/effect/spawner/random/engineering/powercell = 4,
		/obj/effect/spawner/random/makeshift_gun = 3,
		/obj/effect/spawner/random/weaponry/gun/sidearms = 1,
	)
	rare_loot = list(
		/obj/effect/spawner/random/makeshift_gun = 6,
		/obj/effect/spawner/random/factory_gun = 3,
		/obj/effect/spawner/random/weaponry/gun/sidearms = 3,
		/obj/effect/spawner/random/weaponry/gun/shotgun = 1,
		/obj/effect/spawner/random/weaponry/gun/rifles = 1,
	)

/obj/structure/scrap_pile/guns/large
	name = "large gun refuse pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 10
	loot_max = 18
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16
	big_item_chance = 50

/obj/structure/scrap_pile/science
	name = "scientific trash pile"
	desc = "Pile of refuse from research department."
	parts_icon = 'ntf_modular/icons/eris/scrap/science.dmi'
	special_loot = list(
		/obj/effect/spawner/random/engineering/tech_supply = 6,
		/obj/effect/spawner/random/engineering/technology_scanner = 4,
		/obj/effect/spawner/random/engineering/computercircuit = 4,
		/obj/effect/spawner/random/engineering/powercell = 5,
		/obj/effect/spawner/random/engineering/assemblies = 4,
		/obj/effect/spawner/random/engineering/mineral = 3,
		/obj/effect/spawner/random/medical/beaker = 4,
		/obj/item/armor_part = 3,
	)

/obj/structure/scrap_pile/science/large
	name = "large scientific trash pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 11
	loot_max = 18
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16
	big_item_chance = 80

/obj/structure/scrap_pile/cloth
	name = "cloth pile"
	desc = "Pile of second hand clothing for charity."
	parts_icon = 'ntf_modular/icons/eris/scrap/cloth.dmi'
	special_loot = list(
		/obj/effect/spawner/random/clothing/general = 10,
		/obj/effect/spawner/random/clothing/hats = 5,
		/obj/effect/spawner/random/clothing/coloredgloves = 4,
		/obj/effect/spawner/random/clothing/sunglasses = 1,
		/obj/effect/spawner/random/misc/bedsheet = 3,
		/obj/item/armor_part = 2,
	)

/obj/structure/scrap_pile/cloth/large
	name = "large cloth pile"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 7
	loot_max = 16
	dig_amount = 6
	base_min = 9
	base_max = 14
	base_spread = 16
	big_item_chance = 65

/obj/structure/scrap_pile/poor
	name = "mixed rubbish"
	desc = "Pile of mixed rubbish. Useless and rotten, mostly."
	parts_icon = 'ntf_modular/icons/eris/scrap/all_mixed.dmi'
	special_loot = list(
		/obj/effect/spawner/random/misc/trash = 10,
		/obj/effect/spawner/random/misc/soap = 2,
		/obj/effect/spawner/random/misc/plushie = 1,
		/obj/effect/spawner/random/misc/book = 2,
		/obj/effect/spawner/random/engineering/tool = 2,
		/obj/item/ore/iron = 3,
		/obj/item/ore/coal = 3,
	)

/obj/structure/scrap_pile/poor/large
	name = "large mixed rubbish"
	icon_state = "big"
	density = TRUE
	opacity = TRUE
	loot_min = 11
	loot_max = 18
	base_min = 9
	base_max = 14
	big_item_chance = 75

/// Eris's odds, one over their rarity value
/obj/effect/spawner/random/scrap
	name = "random scrap pile"
	loot = list(
		/obj/structure/scrap_pile/poor = 40,
		/obj/structure/scrap_pile/food = 17,
		/obj/structure/scrap_pile = 13,
		/obj/structure/scrap_pile/cloth = 10,
		/obj/structure/scrap_pile/vehicle = 6,
		/obj/structure/scrap_pile/medical = 4,
		/obj/structure/scrap_pile/science = 4,
		/obj/structure/scrap_pile/guns = 1,
	)

/obj/effect/spawner/random/scrap/large
	name = "random large scrap pile"
	loot = list(
		/obj/structure/scrap_pile/poor/large = 37,
		/obj/structure/scrap_pile/large = 13,
		/obj/structure/scrap_pile/food/large = 13,
		/obj/structure/scrap_pile/cloth/large = 9,
		/obj/structure/scrap_pile/vehicle/large = 7,
		/obj/structure/scrap_pile/medical/large = 5,
		/obj/structure/scrap_pile/science/large = 5,
		/obj/structure/scrap_pile/guns/large = 2,
	)

#undef SCRAP_JUNK
