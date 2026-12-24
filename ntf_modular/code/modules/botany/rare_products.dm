// What the plants in rare_plants.dm grow into

// ---- Fruit ----

/obj/item/food/grown/banana/bluespace
	plantname = "banana_bluespace"
	name = "bluespace banana"
	desc = "It's an excellent prop for a clown. It's slightly somewhere else."
	icon_state = "bluenana"
	trash = /obj/item/bananapeel/bluespace
	tastes = list("banana" = 1, "antimatter" = 1)

/obj/item/bananapeel/bluespace
	name = "bluespace banana peel"
	desc = "A peel from a bluespace banana."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "bluenana_peel"

/obj/item/bananapeel/bluespace/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(send_off))
	AddElement(/datum/element/connect_loc, connections)

/obj/item/bananapeel/bluespace/proc/send_off(datum/source, atom/movable/crosser)
	SIGNAL_HANDLER
	var/mob/living/victim = crosser
	if(!istype(victim) || victim.throwing || victim.lying_angle)
		return
	INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob/living, bluespace_shuffle), 6)
	QDEL_IN(src, 1)

/obj/item/food/grown/cherry_bomb
	plantname = "cherry_bomb"
	name = "cherry bombs"
	desc = "You think you can hear the hissing of a tiny fuse."
	icon_state = "cherry_bomb"
	alt_icon = "cherry_bomb_lit"
	foodtypes = FRUIT

/obj/item/food/grown/firelemon
	plantname = "firelemon"
	name = "combustible lemon"
	desc = "Made for burning houses down."
	icon_state = "firelemon"
	alt_icon = "firelemon_active"
	foodtypes = FRUIT

/obj/item/food/grown/orange_3d
	plantname = "orange_3d"
	name = "extradimensional orange"
	desc = "You can hardly wrap your head around this thing."
	icon_state = "orang"
	foodtypes = FRUIT
	tastes = list("polygons" = 1, "oranges" = 1)

/obj/item/food/grown/orange_3d/juice_typepath()
	return /datum/reagent/consumable/orangejuice

/// Always looks at you
/obj/item/food/grown/orange_3d/pickup(mob/user)
	. = ..()
	icon_state = "orange"

/obj/item/food/grown/orange_3d/dropped(mob/user)
	. = ..()
	icon_state = "orang"

/obj/item/food/grown/gatfruit
	plantname = "gatfruit"
	name = "gatfruit"
	desc = "It smells like burning gunpowder."
	icon_state = "gatfruit"
	trash = /obj/item/weapon/gun/revolver/peashooter
	foodtypes = FRUIT
	tastes = list("gunpowder" = 1)

/obj/item/food/grown/gatfruit/On_Consume(mob/consumer, mob/feeder)
	if(!reagents.total_volume) // Last bite, the seed comes out loaded
		trash = null
		var/obj/item/weapon/gun/revolver/peashooter/gun = new(drop_location())
		gun.set_potency(get_plant_seed()?.potency)
		feeder.put_in_hands(gun)
	return ..()

/obj/item/food/grown/kronkus
	plantname = "kronkus"
	name = "kronkus vine segment"
	desc = "A piece of mature kronkus vine. It exudes a sharp and noxious odor. It can be fermented to create a crude extract used by space-barge hobos to keep awake when the engine fumes creep into their shacks."
	icon_state = "kronkus"
	filling_color = "#37946e"
	foodtypes = VEGETABLES | TOXIC

/obj/item/food/grown/kronkus/ferment_typepath()
	return /datum/reagent/kronkus_extract

/obj/item/food/grown/cannabis/anti
	plantname = "cannabis_anti"
	name = "anti cannabis leaf"
	desc = "You feel normal looking at it. What the fuck?"
	icon_state = "ocannabis"
	color = list(-1,0,0,0, 0,-1,0,0, 0,0,-1,0, 0,0,0,1, 1,1,1,0)

/obj/item/food/grown/cannabis/anti/Initialize(mapload)
	. = ..()
	transform = turn(transform, 180)

/obj/item/food/grown/cannabis/death
	plantname = "cannabis_death"
	name = "death cannabis leaf"
	desc = "Looks a bit dark. Oh well."
	icon_state = "blackcannabis"

/obj/item/food/grown/cannabis/ultimate
	plantname = "cannabis_ultimate"
	name = "omega cannabis leaf"
	desc = "You feel dizzy looking at it. What the fuck?"
	icon_state = "ocannabis"

/obj/item/food/grown/galaxythistle
	plantname = "galaxythistle"
	name = "galaxythistle flower head"
	desc = "This spiny cluster of florets reminds you of the highlands."
	icon_state = "galaxythistle"
	foodtypes = VEGETABLES
	tastes = list("thistle" = 2, "artichoke" = 1)

/obj/item/food/grown/plum/plumb
	plantname = "plumb"
	name = "plumb"
	desc = "It feels very heavy."
	icon_state = "plumb"
	throwforce = 8

// ---- Grass ----

/obj/item/food/grown/grass
	plantname = "grass"
	name = "grass"
	desc = "Green and lush."
	icon_state = "grassclump"
	foodtypes = VEGETABLES | GROSS
	/// The floor this turns into
	var/stacktype = /obj/item/stack/tile/grass

/obj/item/food/grown/grass/attack_self(mob/user)
	var/turf/spot = user.drop_location()
	var/amount = 0
	for(var/obj/item/food/grown/grass/clump in list(src) + spot.contents)
		if(clump.type != type)
			continue
		amount += 1 + round(clump.get_plant_seed()?.potency / 50)
		if(clump != src)
			qdel(clump)
	to_chat(user, span_notice("You prepare the astroturf."))
	user.temporarilyRemoveItemFromInventory(src)
	var/obj/item/stack/tiles = new stacktype(spot, amount)
	user.put_in_hands(tiles)
	qdel(src)

/datum/seed/grass
	products = list(/obj/item/food/grown/grass)

/obj/item/food/grown/grass/fairy
	plantname = "grass_fairy"
	name = "fairygrass"
	desc = "Blue, glowing, and smells faintly of mushrooms."
	icon_state = "fairygrassclump"
	stacktype = /obj/item/stack/tile/fairygrass

/obj/item/food/grown/grass/carpet
	plantname = "grass_carpet"
	name = "carpet"
	desc = "The textile industry's dark secret."
	icon_state = "carpetclump"
	stacktype = /obj/item/stack/tile/carpet

/obj/item/stack/tile/fairygrass
	name = "fairygrass tile"
	singular_name = "fairygrass floor tile"
	desc = "A patch of odd, glowing blue grass."
	icon = 'ntf_modular/icons/obj/plant_materials.dmi'
	icon_state = "tile_fairygrass"
	turf_type = /turf/open/floor/grass/fairy

/turf/open/floor/grass/fairy
	name = "fairygrass patch"
	desc = "Something about this grass makes you want to frolic. Or get high."
	floor_tile = /obj/item/stack/tile/fairygrass
	color = "#33ccff"
	light_system = STATIC_LIGHT
	light_range = 2
	light_power = 0.8
	light_color = "#33ccff"

// ---- Things that are not food ----

/obj/item/grown/snapcorn
	plantname = "snapcorn"
	name = "snap corn"
	desc = "A cob with snap pops."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "snapcorn"
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	throw_range = 7
	/// How many snap pops are still on it, set the first time you pick one
	var/snap_pops

/obj/item/grown/snapcorn/attack_self(mob/user)
	. = ..()
	if(isnull(snap_pops))
		snap_pops = max(round(get_plant_seed()?.potency / 8), 1)
	to_chat(user, span_notice("You pick a snap pop from the cob."))
	var/obj/item/toy/snappop/pop = new(user.drop_location())
	snap_pops--
	if(snap_pops <= 0)
		user.temporarilyRemoveItemFromInventory(src)
		new /obj/item/corncob/snap(user.drop_location())
		qdel(src)
	user.put_in_hands(pop)

/obj/item/corncob/snap
	name = "snap corn cob"
	desc = "A reminder of pranks gone by."

/obj/item/grown/carbon_rose
	plantname = "carbon_rose"
	name = "carbon rose"
	desc = "The all new fleur d'amour gris - the flower of love, modernized, with no harsh thorns."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "carbonrose"
	worn_icon_state = "carbonrose"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3

/obj/item/grown/novaflower
	plantname = "novaflower"
	name = "novaflower"
	desc = "These beautiful flowers have a crisp smokey scent, like a summer bonfire."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "novaflower"
	worn_icon_state = "novaflower"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD
	damtype = BURN
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3
	attack_verb = list("roasts", "scorches", "burns")

/obj/item/grown/log
	/// What it is cut into
	var/plank_type = /obj/item/stack/sheet/wood
	var/plank_name = "planks"

/obj/item/grown/log/steel
	plantname = "steelcap"
	name = "steel-cap log"
	desc = "It's made of metal."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "steellogs"
	plank_type = /obj/item/stack/rods
	plank_name = "rods"

/obj/item/grown/log/bamboo
	plantname = "bamboo"
	name = "bamboo log"
	desc = "A long and resistant bamboo log."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "bamboo"
	plank_type = /obj/item/stack/sheet/bamboo
	plank_name = "bamboo sticks"

/obj/item/grown/log/attackby(obj/item/I, mob/user, params)
	if(plank_type == initial(/obj/item/grown/log::plank_type) || I.sharp != IS_SHARP_ITEM_BIG)
		return ..()
	var/amount = 1 + round(get_plant_seed()?.potency / 25)
	to_chat(user, span_notice("You make [amount] [plank_name] out of [src]."))
	var/obj/item/stack/planks = new plank_type(user.drop_location(), amount)
	planks.add_to_stacks(user)
	qdel(src)
	return TRUE

// ---- Hedges ----

/obj/item/grown/shrub
	plantname = "shrub"
	name = "shrub"
	desc = "A shrubbery, it looks nice and it was only a few credits too. Plant it on the ground to grow a hedge, shrubbing skills not required."
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "shrub"
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_SMALL

/obj/item/grown/shrub/attack_self(mob/user)
	. = ..()
	var/turf/spot = get_turf(user)
	if(!isopenturf(spot) || (locate(/obj/structure/hedge) in spot))
		balloon_alert(user, "no room!")
		return
	user.visible_message(span_notice("[user] begins to plant [src]..."), span_notice("You begin to plant [src]..."))
	if(!do_after(user, 8 SECONDS, NONE, src, BUSY_ICON_BUILD) || (locate(/obj/structure/hedge) in spot))
		return
	new /obj/structure/hedge(spot)
	qdel(src)

/obj/structure/hedge
	name = "hedge"
	desc = "A large bushy hedge."
	icon = 'ntf_modular/icons/obj/hedge.dmi'
	icon_state = "hedge-0"
	base_icon_state = "hedge"
	smoothing_flags = SMOOTH_BITMASK
	smoothing_groups = list(SMOOTH_GROUP_HEDGE_FLUFF)
	canSmoothWith = list(SMOOTH_GROUP_HEDGE_FLUFF)
	density = TRUE
	anchored = TRUE
	opacity = TRUE
	max_integrity = 80
	resistance_flags = XENO_DAMAGEABLE

/obj/structure/hedge/attackby(obj/item/I, mob/user, params)
	if(!opacity || user.a_intent == INTENT_HARM || !I.sharp)
		return ..()
	balloon_alert(user, "trimming...")
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return TRUE
	set_opacity(FALSE)
	balloon_alert(user, "you can see over it now")
	return TRUE

// ---- Bamboo ----

GLOBAL_LIST_INIT(bamboo_recipes, list(
	new/datum/stack_recipe("punji sticks trap", /obj/structure/punji_sticks, 5, time = 3 SECONDS, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND),
	new/datum/stack_recipe("bamboo spear", /obj/item/weapon/twohanded/spear/bamboo, 25, time = 9 SECONDS, crafting_flags = NONE),
	new/datum/stack_recipe("bamboo stool", /obj/structure/bed/stool, 2, time = 1 SECONDS, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND),
	new/datum/stack_recipe("skewer", /obj/item/stack/rods, 1, 2, 20, crafting_flags = NONE),
))

/obj/item/stack/sheet/bamboo
	name = "bamboo cuttings"
	desc = "Finely cut bamboo sticks."
	singular_name = "cut bamboo stick"
	icon = 'ntf_modular/icons/obj/plant_materials.dmi'
	icon_state = "sheet-bamboo"
	throwforce = 15
	merge_type = /obj/item/stack/sheet/bamboo

/obj/item/stack/sheet/bamboo/get_main_recipes()
	. = ..()
	. += GLOB.bamboo_recipes

/obj/item/weapon/twohanded/spear/bamboo
	name = "bamboo spear"
	desc = "A haphazardly-constructed bamboo stick with a sharpened tip, ready to poke holes into unsuspecting people."

/obj/structure/punji_sticks
	name = "punji sticks"
	desc = "Don't step on this."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "punji"
	max_integrity = 30
	density = FALSE
	anchored = TRUE
	resistance_flags = XENO_DAMAGEABLE

/obj/structure/punji_sticks/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(stab))
	AddElement(/datum/element/connect_loc, connections)

/obj/structure/punji_sticks/proc/stab(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/victim = arrived
	if(!istype(victim) || victim.throwing || victim.buckled || TIMER_COOLDOWN_RUNNING(victim, "punji"))
		return
	TIMER_COOLDOWN_START(victim, "punji", 2 SECONDS)
	victim.apply_damage(rand(20, 30), BRUTE, pick(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT), sharp = TRUE, updating_health = TRUE)
	victim.Paralyze(2 SECONDS)
	victim.visible_message(span_danger("[victim] steps on [src]!"), span_userdanger("You step on [src]!"))
	playsound(src, 'sound/weapons/bladeslice.ogg', 40, TRUE)

// ---- Durathread ----

GLOBAL_LIST_INIT(durathread_recipes, list(
	new/datum/stack_recipe("durathread vest", /obj/item/clothing/suit/armor/vest/durathread, 5, time = 5 SECONDS, crafting_flags = NONE),
	new/datum/stack_recipe("durathread helmet", /obj/item/clothing/head/helmet/durathread, 4, time = 4 SECONDS, crafting_flags = NONE),
))

/obj/item/stack/sheet/durathread
	name = "durathread"
	desc = "A fabric sown from incredibly durable threads, known for its usefulness in armor production."
	singular_name = "durathread roll"
	icon = 'ntf_modular/icons/obj/plant_materials.dmi'
	icon_state = "sheet-durathread"
	force = 0
	throwforce = 0
	merge_type = /obj/item/stack/sheet/durathread

/obj/item/stack/sheet/durathread/get_main_recipes()
	. = ..()
	. += GLOB.durathread_recipes

/obj/item/clothing/suit/armor/vest/durathread
	name = "durathread vest"
	desc = "A vest made of durathread with strips of leather acting as trauma plates."
	soft_armor = list(MELEE = 20, BULLET = 10, LASER = 30, ENERGY = 40, BOMB = 15, BIO = 0, FIRE = 40, ACID = 50)

/obj/item/clothing/head/helmet/durathread
	name = "durathread helmet"
	desc = "A helmet made from durathread and leather."
	soft_armor = list(MELEE = 20, BULLET = 10, LASER = 30, ENERGY = 40, BOMB = 15, BIO = 0, FIRE = 40, ACID = 50)

// ---- Sap ----

/obj/item/food/drug
	name = "generic drug"
	desc = "Something addictive."
	icon = 'ntf_modular/icons/obj/plant_materials.dmi'
	icon_state = "opium1"
	foodtypes = GROSS | TOXIC

/obj/item/food/drug/opium
	name = "opium"
	desc = "A little of it, taken as much as a grain of ervum is a pain-easer, and a sleep-causer, and a digester... but being drank too much it hurts, making spacemen lethargical, and it kills."
	tastes = list("amber" = 1, "a bitter vanilla" = 1)
	list_reagents = list(/datum/reagent/medicine/oxycodone = 10, /datum/reagent/consumable/sugar = 1)

/obj/item/food/drug/opium/Initialize(mapload)
	. = ..()
	icon_state = "opium[rand(1, 5)]"

/obj/item/food/drug/opium/examine(mob/user)
	. = ..()
	if(reagents.get_reagent_amount(/datum/reagent/medicine/oxycodone) >= 10)
		. += span_notice("The opium is large and rich in fragrance; it needs no further refinement.")
	else
		. += span_notice("The opium is still small, and can be pressed together with more to increase its potency and richness.")

/obj/item/food/drug/opium/raw

/obj/item/food/drug/opium/raw/Initialize(mapload, potency = 0)
	. = ..()
	reagents.clear_reagents()
	reagents.add_reagent(/datum/reagent/medicine/oxycodone, rand(4, 25) / 10 * max(potency / 20, 1))
	reagents.add_reagent(/datum/reagent/consumable/sugar, 0.5)

/obj/item/food/drug/opium/raw/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/food/drug/opium/raw))
		return ..()
	var/room = 10 - reagents.get_reagent_amount(/datum/reagent/medicine/oxycodone)
	if(room <= 0)
		to_chat(user, span_notice("This chunk can't hold any more."))
		return TRUE
	I.reagents.trans_to(src, room)
	to_chat(user, span_notice("You press the opium together."))
	if(I.reagents.total_volume <= 0.1)
		user.temporarilyRemoveItemFromInventory(I)
		qdel(I)
	return TRUE

/obj/machinery/hydroponics
	/// Age of the plant when its sap was taken
	var/sap_taken = FALSE

/// Cuts open a poppy that isn't quite ripe
/obj/machinery/hydroponics/proc/extract_sap(obj/item/knife, mob/user)
	if(dead || age < 4)
		to_chat(user, span_warning("[seed.display_name] are too young to extract sap from!"))
		return
	if(age > 19)
		to_chat(user, span_warning("[seed.display_name] are too old to extract sap from!"))
		return
	if(sap_taken)
		to_chat(user, span_warning("[seed.display_name] have already been harvested for sap!"))
		return
	sap_taken = TRUE
	new /obj/item/food/drug/opium/raw(drop_location(), seed.potency)
	playsound(src, 'sound/weapons/bladeslice.ogg', 30, TRUE)
	user.visible_message(span_notice("[user] carefully slices open a pod, extracting a sap."), span_notice("You carefully slice open a pod, collecting the fragrant, alluring sap."))

// ---- The gun in the gatfruit ----

/datum/ammo/bullet/pea
	name = "pea bullet"
	hud_state = "revolver"
	hud_state_empty = "revolver_empty"
	handful_amount = 6
	ammo_behavior_flags = AMMO_BALLISTIC
	bonus_projectiles_type = null
	damage = 15
	penetration = -20

/datum/ammo/bullet/pea/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(iszombie(target_mob))
		var/mob/living/carbon/human/zombie = target_mob
		zombie.apply_damage(15, BRUTE, updating_health = TRUE)

/obj/item/ammo_magazine/revolver/pea
	name = "handful of peas"
	desc = "Hardened peas. Yes, they go into a gun."
	default_ammo = /datum/ammo/bullet/pea
	caliber = CALIBER_PEA
	max_rounds = 6

/obj/item/weapon/gun/revolver/peashooter
	name = "peashooter"
	desc = "A wild plantlife mutation that shoots hardened peas. Incredible."
	icon = 'ntf_modular/icons/obj/weapons/peashooter.dmi'
	icon_state = "peashooter"
	worn_icon_state = "sw357"
	caliber = CALIBER_PEA
	max_chamber_items = 6
	default_ammo_type = /obj/item/ammo_magazine/revolver/pea
	allowed_ammo_types = list(/obj/item/ammo_magazine/revolver/pea)
	fire_sound = 'sound/weapons/guns/fire/revolver.ogg'
	force = 6
	attachable_allowed = list()

/// Better plants shoot harder
/obj/item/weapon/gun/revolver/peashooter/proc/set_potency(potency)
	damage_mult = clamp(LERP(5, 15, clamp(potency / 100, 0, 1)) / 15, 0.33, 1)

// ---- Flowers go in your hair ----

/obj/item/grown/sunflower
	worn_icon_state = "sunflower"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/reagent_containers/food/snacks/grown/poppy
	worn_icon_state = "poppy"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/food/grown/poppy/lily
	worn_icon_state = "lily"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/food/grown/poppy/geranium
	worn_icon_state = "geranium"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/food/grown/poppy/geranium/fraxinella
	worn_icon_state = "fraxinella"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/food/grown/moonflower
	worn_icon_state = "moonflower"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/food/grown/rose
	worn_icon_state = "rose"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD

/obj/item/reagent_containers/food/snacks/grown/harebell
	worn_icon_state = "harebell"
	worn_icon_list = FLOWER_WORN_ICONS
	equip_slot_flags = ITEM_SLOT_HEAD
