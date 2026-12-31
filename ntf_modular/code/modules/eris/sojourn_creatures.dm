/**
 * Creatures from Sojourn. Their names, descriptions, numbers and sprites, on our hostile simple animal AI.
 * Original: code/modules/mob/living/carbon/superior_animal/ and simple_animal/hostile/ in sojourn-13/sojourn-station (AGPL v3).
 * What they do beyond walking up and biting is in sojourn_behavior.dm. Armor points are taken as 2.5% each.
 */
/mob/living/simple_animal/hostile/eris/ameridian
	faction = "ameridian"
	attack_sound = 'sound/weapons/smash.ogg'
	del_on_death = TRUE
	breaks_walls = TRUE
	obj_damage = 20

/mob/living/simple_animal/hostile/eris/ameridian/golem
	name = "ameridian golem"
	desc = "A weird creature made of ameridian"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "golem_ameridian"
	del_on_death = TRUE
	maxHealth = 42
	health = 42
	melee_damage_lower = 10
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "smashes"
	soft_armor = list(MELEE = 8, BULLET = 0, LASER = 10, ENERGY = 10, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 2
	light_color = "#64FF9C"

/mob/living/simple_animal/hostile/eris/ameridian/behemoth
	name = "ameridian behemoth"
	desc = "A weird creature made of ameridian. It is bigger, stronger and pack a harder punch than its brethen."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "golem_ameridian_purple"
	del_on_death = TRUE
	maxHealth = 140
	health = 140
	melee_damage_lower = 40
	melee_damage_upper = 50
	move_to_delay = 5
	attacktext = "smashes"
	soft_armor = list(MELEE = 18, BULLET = 8, LASER = 18, ENERGY = 18, BOMB = 40, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 2
	light_color = "#64FF9C"

/mob/living/simple_animal/hostile/eris/ameridian/runtling
	name = "ameridian runtling"
	desc = "A weird creature made of ameridian. It is smaller and weaker, but numerous and fast."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "golem_ameridian_blue"
	del_on_death = TRUE
	maxHealth = 21
	health = 21
	melee_damage_lower = 10
	melee_damage_upper = 25
	move_to_delay = 3
	attacktext = "smashes"
	soft_armor = list(MELEE = 2, BULLET = 0, LASER = 5, ENERGY = 5, BOMB = 15, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 2
	light_color = "#64FF9C"

/mob/living/simple_animal/hostile/eris/ameridian/shooter
	name = "ameridian shooter"
	desc = "A weird creature made of ameridian. It is quadruped and seems to shoot ameridian shards."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "golem_ameridian"
	del_on_death = TRUE
	maxHealth = 35
	health = 35
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "smashes"
	soft_armor = list(MELEE = 5, BULLET = 10, LASER = 15, ENERGY = 15, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/shard
	ranged_message = "fires"
	rapid = 3
	light_system = STATIC_LIGHT
	light_range = 2
	light_color = "#64FF9C"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/ameridian/titan
	name = "ameridian titan"
	desc = "An incredible mass of rolling sheet rock and razor sharp amerdiain fragments, it shambles about as red Ameridian crystals glow and crack loudly around it"
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "golem_ameridian_titan"
	del_on_death = TRUE
	pixel_x = -16
	maxHealth = 2500
	health = 2500
	melee_damage_lower = 40
	melee_damage_upper = 50
	move_to_delay = 20
	attacktext = "smashes"
	soft_armor = list(MELEE = 50, BULLET = 8, LASER = 18, ENERGY = 18, BOMB = 40, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/shard
	ranged_message = "fires"
	rapid = 3
	light_system = STATIC_LIGHT
	light_range = 6
	light_color = "#FF5C5C"
	obj_damage = 60

/mob/living/simple_animal/hostile/eris/vox
	faction = "vox_tribe"
	attack_sound = 'sound/weapons/slash.ogg'
	speak_emote = list("grumbles")
	emote_see = list("looks around for a target.")
	turns_per_move = 5

/mob/living/simple_animal/hostile/eris/vox/bronze
	name = "Bronzosko Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_marsmud"
	icon_dead = "vox_marsmud_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/bronze/trained
	name = "Bronzosko Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one has a crudely fitted riot helmet on"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_marsmud_helm"
	icon_dead = "vox_marsmud_helm_dead"
	maxHealth = 125
	health = 125
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 38, BULLET = 8, LASER = 8, ENERGY = 8, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/silver
	name = "Arginto Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one has spears coated in something..."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_silversynth"
	icon_dead = "vox_silversynth_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/spear/toxic
	ranged_message = "flings a makeshift spear"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/silver/trained
	name = "Arginto Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one wares a mask and has a odd shimer on their claws"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_silversynth_masked"
	icon_dead = "vox_silversynth_masked_dead"
	maxHealth = 95
	health = 95
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 15, BULLET = 20, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/spear/toxic
	ranged_message = "flings a makeshift spear"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	poison_type = /datum/reagent/toxin/amatoxin
	poison_per_bite = 2
	ranged_cooldown_time = 2 SECONDS

/mob/living/simple_animal/hostile/eris/vox/coal
	name = "Kovlo Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one throws spears with deadly speed!"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_abyssal"
	icon_dead = "vox_abyssal_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/spear
	ranged_message = "flings a makeshift spear"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/coal/trained
	name = "Kovlo Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one throws spears with deadly speed, holding a bag in hand this one hands out rocks to other Ciriklo's"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_abyssal_backpack"
	icon_dead = "vox_abyssal_backpack_dead"
	maxHealth = 95
	health = 95
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 15, BULLET = 20, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/spear
	ranged_message = "flings a makeshift spear"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	ranged_cooldown_time = 1.5 SECONDS

/mob/living/simple_animal/hostile/eris/vox/solar
	name = "Solarno Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one's chest looks rather tougher than the rest of them."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_solar"
	icon_dead = "vox_solar_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 18
	melee_damage_upper = 20
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 20, BULLET = 12, LASER = 0, ENERGY = 0, BOMB = 50, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/solar/trained
	name = "Solarno Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one's chest looks rather tougher than the rest of them as well as holds a shield."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_solar_shield"
	icon_dead = "vox_solar_shield_dead"
	maxHealth = 135
	health = 135
	melee_damage_lower = 18
	melee_damage_upper = 20
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 30, BULLET = 22, LASER = 22, ENERGY = 22, BOMB = 50, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/hidden
	name = "Garavdo Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one is harder to see as it stalks low to the ground, hiding in bushes or other shadows."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_ultraviolet"
	icon_dead = "vox_ultraviolet_dead"
	maxHealth = 35
	health = 35
	melee_damage_lower = 16
	melee_damage_upper = 22
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	alpha = 50
	knock_over_odds = 15

/mob/living/simple_animal/hostile/eris/vox/hidden/trained
	name = "Garavdo Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one is harder to see as it stalks low to the ground, hiding in bushes or other shadows waiting to pounce with hands covered in muck and dirt."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_ultraviolet_belted"
	icon_dead = "vox_ultraviolet_belted_dead"
	maxHealth = 65
	health = 65
	melee_damage_lower = 20
	melee_damage_upper = 22
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	alpha = 50
	knock_over_odds = 50

/mob/living/simple_animal/hostile/eris/vox/feathery
	name = "Ciriklo Pherdo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. It looks rather strong."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_pitchblack"
	icon_dead = "vox_pitchblack_dead"
	maxHealth = 90
	health = 90
	melee_damage_lower = 24
	melee_damage_upper = 28
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	knock_over_odds = 35

/mob/living/simple_animal/hostile/eris/vox/feathery/trained
	name = "Ciriklo Pherdo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one seems to be using a crude spear rather then its exstreamly sharp claws as well as a blood lust aura radiating off it..."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_pitchblack_spear"
	icon_dead = "vox_pitchblack_spear_dead"
	maxHealth = 120
	health = 120
	melee_damage_lower = 18
	melee_damage_upper = 22
	move_to_delay = 4
	attacktext = "rapidly stabs and jabs"
	soft_armor = list(MELEE = 22, BULLET = 22, LASER = 12, ENERGY = 12, BOMB = 50, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/vox/weak
	name = "Slabo Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one is young but still deadly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_acid"
	icon_dead = "vox_acid_dead"
	maxHealth = 35
	health = 35
	melee_damage_lower = 12
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	knock_over_odds = 15

/mob/living/simple_animal/hostile/eris/vox/weak/trained
	name = "Slabo Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one waring a modifed vest and is young but still deadly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_acid_armored"
	icon_dead = "vox_acid_armored_dead"
	maxHealth = 65
	health = 65
	melee_damage_lower = 17
	melee_damage_upper = 19
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 38, BULLET = 30, LASER = 30, ENERGY = 30, BOMB = 50, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	knock_over_odds = 25

/mob/living/simple_animal/hostile/eris/vox/rage
	name = "Xoli Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. Their long arms pack a stronger than normal punch."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_infrared"
	icon_dead = "vox_infrared_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 32
	melee_damage_upper = 35
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 5, BULLET = 2, LASER = 0, ENERGY = 0, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	knock_over_odds = 25

/mob/living/simple_animal/hostile/eris/vox/medic
	name = "Xoli Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. Their long arms hold a firstaid kit and pack a stronger than normal punch."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vox_infrared_medical"
	icon_dead = "vox_infrared_medical_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 32
	melee_damage_upper = 35
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 20, BULLET = 20, LASER = 12, ENERGY = 12, BOMB = 50, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/rock
	ranged_message = "flings a rock"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	knock_over_odds = 25

/mob/living/simple_animal/hostile/eris/vox/scout
	name = "Dikhindoj Ciriklo"
	desc = "A small predator native to these lands. They are known for their limited craftsmanship and manipulation of objects. This one has pure white feathers and seems untouched by filth and muck."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "grayscale"
	icon_dead = "grayscale_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 20
	melee_damage_upper = 23
	move_to_delay = 4
	attacktext = "slashes"
	soft_armor = list(MELEE = 25, BULLET = 20, LASER = 5, ENERGY = 5, BOMB = 60, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	knock_over_odds = 30

/mob/living/simple_animal/hostile/eris/vox/pigjockey
	name = "Rider Ciriklo"
	desc = "The venerable evolution of a tengolo charger, morphed into a violent and destructive beast that is being ridden by a Ciriklo. Tight ropes bound around the the hell pig maw as the Ciriklo twists the beast's violent charge."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "vox_pigjockey"
	icon_dead = "vox_pigjockey_dead"
	pixel_x = -16
	maxHealth = 750
	health = 750
	melee_damage_lower = 30
	melee_damage_upper = 33
	move_to_delay = 4
	attacktext = "rams"
	soft_armor = list(MELEE = 20, BULLET = 15, LASER = 25, ENERGY = 25, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8
	knock_over_odds = 40

/mob/living/simple_animal/hostile/eris/vox/gunner
	name = "Gunner Ciriklo"
	desc = "A cheaply mass-printed wheelchair, crudely modified with a 'Bastard' SMG bolted to the frame on a swivel mount, brutally traps the Ciriklo gunner in a cage of twisted metal. An armored Ciriklo awkwardly shoves it from behind, barely managing to grip the handles."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "vox_wheelchairgunner"
	icon_dead = "vox_wheelchairgunner_dead"
	pixel_x = -16
	maxHealth = 50
	health = 50
	melee_damage_lower = 6
	melee_damage_upper = 8
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 38, BULLET = 60, LASER = 0, ENERGY = 0, BOMB = 30, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/bullet
	ranged_message = "fires from the wheelchair-mounted 'Bastard' SMG"
	rapid = 3
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	rapid = 5
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/vox/cannon
	name = "Cannon Ciriklo"
	desc = "A cheaply mass-printed wheelchair, crudely modified with a makeshift 'China Lake' grenade launcher bolted to the frame on a swivel mount, brutally traps the Ciriklo gunner in a cage of twisted metal. An armored Ciriklo awkwardly shoves it from behind, barely managing to grip the handles."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "vox_wheelchaircannon"
	icon_dead = "vox_wheelchaircannon_dead"
	pixel_x = -16
	maxHealth = 50
	health = 50
	melee_damage_lower = 6
	melee_damage_upper = 8
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 38, BULLET = 60, LASER = 0, ENERGY = 0, BOMB = 30, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/shell
	ranged_message = "lobs an explosive shell from the wheelchair-mounted grenade launcher"
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	minimum_distance = 5
	ranged_cooldown_time = 6 SECONDS

/mob/living/simple_animal/hostile/eris/vox/wasp
	name = "Amethyn Wasp"
	desc = "A mostly normal wasp save for its extensive growth due to alteration by the anomalous planet itself. Its stinger is sharp and filled with painful toxins."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "masterbee"
	icon_dead = "masterbee_dead"
	maxHealth = 75
	health = 75
	melee_damage_lower = 12
	melee_damage_upper = 16
	move_to_delay = 2
	attacktext = "stings"
	soft_armor = list(MELEE = 5, BULLET = 8, LASER = 2, ENERGY = 2, BOMB = 20, BIO = 20, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	poison_type = /datum/reagent/toxin/wasp_toxin
	poison_per_bite = 3

/mob/living/simple_animal/hostile/eris/wurm
	faction = "wurm"
	attack_sound = 'sound/weapons/bite.ogg'
	speak_emote = list("clicks")
	wander = FALSE
	breaks_walls = TRUE
	obj_damage = 20
	del_on_death = TRUE

/mob/living/simple_animal/hostile/eris/wurm/youngling
	name = "wurm youngling"
	desc = "A plasma eating wurm capable of firing volatile globs of electric acid if they spot prey. Hated by lonestar miners as many do not know it is there until they are hit by acid. This one is merely a youngling and not nearly as dangerous as an adult."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "worm_hiding"
	del_on_death = TRUE
	maxHealth = 15
	health = 15
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "chomps"
	mob_size = MOB_SIZE_SMALL

/mob/living/simple_animal/hostile/eris/wurm/worker
	name = "worker wurm"
	desc = "A wurm that does odd-jobs around its colony. Jeez.. even wurms have assistants."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "worm"
	del_on_death = TRUE
	maxHealth = 18
	health = 18
	melee_damage_lower = 25
	melee_damage_upper = 25
	move_to_delay = 5
	attacktext = "chomps"
	soft_armor = list(MELEE = 12, BULLET = 20, LASER = 20, ENERGY = 20, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/goo
	ranged_message = "spits"
	ore_type = /obj/item/ore/iron

/mob/living/simple_animal/hostile/eris/wurm/miner
	name = "miner wurm"
	desc = "A wurm that has been hardened by the very surface beneath your feet."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "worm"
	del_on_death = TRUE
	maxHealth = 52
	health = 52
	melee_damage_lower = 15
	melee_damage_upper = 15
	move_to_delay = 9
	attacktext = "chomps"
	soft_armor = list(MELEE = 30, BULLET = 20, LASER = 12, ENERGY = 12, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ore_type = /obj/item/ore/silver

/mob/living/simple_animal/hostile/eris/wurm/warrior
	name = "warrior wurm"
	desc = "A larger, scarier wurm for when trouble abrews."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "worm"
	del_on_death = TRUE
	maxHealth = 35
	health = 35
	melee_damage_lower = 25
	melee_damage_upper = 25
	move_to_delay = 3
	attacktext = "chomps"
	soft_armor = list(MELEE = 20, BULLET = 35, LASER = 12, ENERGY = 12, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ore_type = /obj/item/ore/osmium

/mob/living/simple_animal/hostile/eris/wurm/crusher
	name = "wurm crusher"
	desc = "A huge wurm that specializes in crushing rocks. And heads."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "worm"
	del_on_death = TRUE
	pixel_x = -16
	maxHealth = 52
	health = 52
	melee_damage_lower = 25
	melee_damage_upper = 25
	move_to_delay = 9
	attacktext = "chomps"
	soft_armor = list(MELEE = 12, BULLET = 20, LASER = 30, ENERGY = 30, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ore_type = /obj/item/ore/osmium

/mob/living/simple_animal/hostile/eris/robot
	faction = "greyson"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	speak_emote = list("states")
	del_on_death = TRUE
	turns_per_move = 5

/mob/living/simple_animal/hostile/eris/robot/custodian
	name = "Greyson Positronic Custodial Drone"
	desc = "Old and weathered Greyson Positronic drone. It seems to be malfunctioning and hostile."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "drone_os"
	del_on_death = TRUE
	maxHealth = 32
	health = 32
	melee_damage_lower = 5
	melee_damage_upper = 13
	move_to_delay = 9
	attacktext = "zaps"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/custodian/chef
	name = "Greyson Positronic Service Drone"
	desc = "Old and weathered Greyson Positronic drone. This one looks like it used to cook. It seems to be malfunctioning and hostile."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "drone_os"
	del_on_death = TRUE
	maxHealth = 32
	health = 32
	melee_damage_lower = 5
	melee_damage_upper = 13
	move_to_delay = 9
	attacktext = "zaps"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/fire
	ranged_message = "lobs flame"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	tool_state = "tool_flamer_os"
	screen_state = "screen_os_red"
	minimum_distance = 3
	cleans = FALSE

/mob/living/simple_animal/hostile/eris/robot/custodian/engineer
	name = "Greyson Positronic Engineering Drone"
	desc = "Old and weathered Greyson Positronic drone. This one has a laser welder. It seems to be malfunctioning and hostile."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "drone_os"
	del_on_death = TRUE
	maxHealth = 32
	health = 32
	melee_damage_lower = 7
	melee_damage_upper = 15
	move_to_delay = 9
	attacktext = "zaps"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/drone
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	tool_state = "tool_laser_os_red"
	screen_state = "screen_yellow"
	minimum_distance = 4
	cleans = FALSE

/mob/living/simple_animal/hostile/eris/robot/roomba
	name = "Greyson Positronic RMB-A Unit"
	desc = "A small round drone, usually tasked with carrying out menial tasks. This one seems pretty harmless."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba"
	del_on_death = TRUE
	maxHealth = 25
	health = 25
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/slayer
	name = "Greyson Positronic RMB-A Unit"
	desc = "A small round drone, usually tasked with carrying out menial tasks. This one seems to have a knife taped to it..?"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_knife"
	del_on_death = TRUE
	maxHealth = 24
	health = 24
	melee_damage_lower = 12
	melee_damage_upper = 17
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/trip
	name = "Greyson Positronic RMB-A Unit"
	desc = "A small round drone, usually tasked with carrying out menial tasks. This one has a baton attached to it..."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_batton"
	del_on_death = TRUE
	maxHealth = 24
	health = 24
	melee_damage_lower = 7
	melee_damage_upper = 12
	move_to_delay = 2
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/trip/armored
	name = "Greyson Positronic RMB-SEC Unit"
	desc = "A small blue round drone, usually tasked with carrying out menial tasks. This one has a baton attached to it and seems to have added armor..."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_IH_batton"
	del_on_death = TRUE
	maxHealth = 64
	health = 64
	melee_damage_lower = 7
	melee_damage_upper = 12
	move_to_delay = 2
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/boomba
	name = "Greyson Positronic RMB-A Unit"
	desc = "A small round drone, usually tasked with carrying out menial tasks. Is that a fucking anti-personel mine?!"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "boomba"
	del_on_death = TRUE
	maxHealth = 12
	health = 12
	melee_damage_lower = 10
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/gun
	name = "Greyson Positronic RMB-A Unit"
	desc = "A small round drone, usually tasked with carrying out menial tasks. And this one has a gun."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_lmg"
	del_on_death = TRUE
	maxHealth = 24
	health = 24
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/mid
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/robot/roomba/gun/plasma
	name = "Greyson Positronic RMB-SEC Unit"
	desc = "A small blue round drone, usually tasked with carrying out menial tasks. And this one has a overclocked gun."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_lmg"
	del_on_death = TRUE
	maxHealth = 40
	health = 40
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/plasma
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/gun/armored
	name = "Greyson Positronic RMB-SEC Unit"
	desc = "A small blue round drone, usually tasked with carrying out menial tasks, this one has a gun and seems to have added armor."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_IH_lmg"
	del_on_death = TRUE
	maxHealth = 56
	health = 56
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/mid
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/roomba/chemical
	name = "Greyson Positronic RMB-MED Unit"
	desc = "A small round drone, usually tasked with carrying out menial tasks. This one has a hypo on the top of it..."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_drugs"
	del_on_death = TRUE
	maxHealth = 16
	health = 16
	melee_damage_lower = 7
	melee_damage_upper = 12
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	poison_type = /datum/reagent/toxin
	poison_per_bite = 2

/mob/living/simple_animal/hostile/eris/robot/roomba/chemical/med
	name = "Greyson Positronic RMB-MED Unit"
	desc = "A small white round drone, usually tasked with carrying out menial tasks. This one has a hypo on the top of it..."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_medical_drugs"
	del_on_death = TRUE
	maxHealth = 16
	health = 16
	melee_damage_lower = 2
	melee_damage_upper = 3
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	poison_type = /datum/reagent/toxin/sleeptoxin
	poison_per_bite = 1

/mob/living/simple_animal/hostile/eris/robot/synth
	name = "Greyson Positronic FBP Frame Unit"
	desc = "A full body positronic, tasked with carrying out a variety of duties. This unit is a frame not equiped with any gear."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanotrasen"
	del_on_death = TRUE
	maxHealth = 70
	health = 70
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	cleans = FALSE

/mob/living/simple_animal/hostile/eris/robot/synth/combative
	name = "Greyson Positronic FBP-SEC Heavy Unit"
	desc = "A full body positronic, tasked with carrying out a variety of duties. This unit has a set of heavy armor and agumentation-shield as well as a set of arm blades."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanotrasen_combative"
	del_on_death = TRUE
	maxHealth = 126
	health = 126
	melee_damage_lower = 33
	melee_damage_upper = 33
	move_to_delay = 2
	attacktext = "slashes"
	soft_armor = list(MELEE = 22, BULLET = 18, LASER = 28, ENERGY = 28, BOMB = 80, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/synth/pistol
	name = "Greyson Positronic FBP-SEC Mark I Unit"
	desc = "A full body positronic, tasked with carrying out security duty without emotion, remorse, or questions. This one has an old style energy pistol built into its arm."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanotrasenranged"
	del_on_death = TRUE
	maxHealth = 70
	health = 70
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/drone
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	minimum_distance = 3

/mob/living/simple_animal/hostile/eris/robot/synth/pistol/smg
	name = "Greyson Positronic FBP-SEC Mark II Unit"
	desc = "A full body positronic, tasked with carrying out security duty without emotion, remorse, or questions. This one has a modified burst fire cog laser rifle built into its arm."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanotrasenrangedsmg"
	del_on_death = TRUE
	maxHealth = 70
	health = 70
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/drone
	ranged_message = "fires"
	rapid = 3
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/synth/pistol/rifle
	name = "Greyson Positronic FBP-SEC Mark III Unit"
	desc = "A full body positronic, tasked with carrying out security duty without emotion, remorse, or questions. This one has a modified heavy duty cog carbine built into its arm."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanotrasenrangedassault"
	del_on_death = TRUE
	maxHealth = 70
	health = 70
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/mid
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/synth/pistol/heavy
	name = "Greyson Positronic FBP-SEC Heavy Unit"
	desc = "A full body positronic, tasked with carrying out security duty without emotion, remorse, or questions. This one has an overclocked super cog laser rifle built in its arm, as well as extra plates of armor designed against laser beams or other energy based weapons."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanotrasen_ert"
	del_on_death = TRUE
	maxHealth = 105
	health = 105
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 20, BULLET = 15, LASER = 25, ENERGY = 25, BOMB = 60, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/synth/pistol/sniper
	name = "Greyson Positronic FBP-SEC Sniper Unit"
	desc = "A full body positronic, tasked with carrying out security duty without emotion, remorse, or questions. This one has an overclocked and overcharged hyper cog laser rifle built into its arm, and a scope in its visor."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nano_alt"
	del_on_death = TRUE
	maxHealth = 70
	health = 70
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/sniper
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	minimum_distance = 8
	ranged_cooldown_time = 6 SECONDS

/mob/living/simple_animal/hostile/eris/robot/synth/ripley
	name = "Greyson Positronic Ripley Unit"
	desc = "An AI controlled autonomous power loading unit equipped with a diamond tipped drill."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "greyson_ripley"
	del_on_death = TRUE
	maxHealth = 175
	health = 175
	melee_damage_lower = 40
	melee_damage_upper = 45
	move_to_delay = 2
	attacktext = "drills"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	obj_damage = 60
	breaks_walls = TRUE

/mob/living/simple_animal/hostile/eris/robot/synth/ripley/phazon
	name = "Greyson Positronic Phazon Unit"
	desc = "An AI controlled phazon mecha equipped with reinforced armor, a power fist the size of a giant spider, and a modified phazing drive that lets it move far faster than its bulk should allow."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "greyson_phazon"
	del_on_death = TRUE
	maxHealth = 280
	health = 280
	melee_damage_lower = 50
	melee_damage_upper = 55
	move_to_delay = 2
	attacktext = "titan-punches"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/stalker
	name = "'Iron Lock Security' Stalker Mk1"
	desc = "A ruthless patrol borg that defends Greyson facilities. This one has a single \"Scaffold\" caseless rifle, still enough to kill pesky intruders."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "stalker_mk1"
	icon_dead = "stalker_mk1_dead"
	maxHealth = 60
	health = 60
	melee_damage_lower = 12
	melee_damage_upper = 17
	move_to_delay = 6
	attacktext = "bonks"
	soft_armor = list(MELEE = 20, BULLET = 15, LASER = 25, ENERGY = 25, BOMB = 60, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/bullet
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/robot/stalker/dual
	name = "'Iron Lock Security' Stalker Mk2"
	desc = "A ruthless patrol borg that defends Greyson facilities. This one is an upgraded version with dual \"Scaffold\" caseless rifles, don\'t stand in front of it for too long."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "stalker_mk2"
	icon_dead = "stalker_mk2_dead"
	maxHealth = 88
	health = 88
	melee_damage_lower = 12
	melee_damage_upper = 17
	move_to_delay = 6
	attacktext = "bonks"
	soft_armor = list(MELEE = 20, BULLET = 15, LASER = 25, ENERGY = 25, BOMB = 60, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/bullet
	ranged_message = "fires"
	rapid = 3
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/stalker/dual/plasma_cannon
	name = "'Iron Lock Security' Assault Stalker Mk2"
	desc = "A ruthless patrol borg that defends Greyson facilities. This one has a pair of massively oversized plasma cannons, and has been fitted with thick layers of ablative plating, as well as bomb shielding, although at the cost of it's mobility. This will destroy you."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "stalker_mk2"
	icon_dead = "stalker_mk2_dead"
	maxHealth = 280
	health = 280
	melee_damage_lower = 12
	melee_damage_upper = 17
	move_to_delay = 11
	attacktext = "bonks"
	soft_armor = list(MELEE = 20, BULLET = 30, LASER = 50, ENERGY = 50, BOMB = 80, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/plasma/heavy
	ranged_message = "fires"
	rapid = 3
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/data_star
	name = "Data Star"
	desc = "A clearly well built drone by Greyson, it sports a hologram eye that scans everything around. The unending feeling of dread builds up around this with its pure calculating killing gaze."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "data_fighter"
	del_on_death = TRUE
	maxHealth = 3000
	health = 3000
	melee_damage_lower = 20
	melee_damage_upper = 20
	move_to_delay = 2
	attacktext = "topples"
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/drone
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 6
	light_color = "#5C9DFF"
	minimum_distance = 4
	cleans = FALSE

/mob/living/simple_animal/hostile/eris/robot/mining
	name = "Generic Mining Drone"
	desc = "A small, unbranded drone, it has a drill and a deep thirst for shiny rocks."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "mining_drone"
	del_on_death = TRUE
	maxHealth = 75
	health = 75
	melee_damage_lower = 20
	melee_damage_upper = 30
	move_to_delay = 3
	attacktext = "bonks"
	soft_armor = list(MELEE = 18, BULLET = 12, LASER = 20, ENERGY = 20, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 5
	light_color = "#FFFFFF"
	breaks_walls = TRUE

/mob/living/simple_animal/hostile/eris/robot/forgotten
	faction = "forgotten"
	cleans = FALSE

/mob/living/simple_animal/hostile/eris/robot/forgotten/server
	name = "Forgotten Server"
	desc = "The creators of the malfunctioning autonomous drones, having long since gone haywire themselves they destroy anything they find."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "republicon_tiny"
	icon_dead = "republicon_tiny_dead"
	maxHealth = 75
	health = 75
	melee_damage_lower = 15
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 10, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 60, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 1
	light_color = "#FF5C5C"

/mob/living/simple_animal/hostile/eris/robot/forgotten/engineer
	name = "Forgotten Engineer"
	desc = "The creators of the malfunctioning autonomous drones, having long since gone haywire themselves they destroy anything they find. This drone has been rigged with a laser cannon and still have limited repairing functions."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "republicon"
	icon_dead = "republicon_dead"
	maxHealth = 100
	health = 100
	melee_damage_lower = 15
	melee_damage_upper = 25
	move_to_delay = 5
	attacktext = "claws"
	soft_armor = list(MELEE = 20, BULLET = 20, LASER = 15, ENERGY = 15, BOMB = 60, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 2
	light_color = "#FF5C5C"

/mob/living/simple_animal/hostile/eris/robot/forgotten/sentinel
	name = "Forgotten Sentinel"
	desc = "The creators of the malfunctioning autonomous drones, having long since gone haywire themselves they destroy anything they find. This one is equipped with a heavy laser cannon."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "republicon-armed"
	icon_dead = "republicon-armed_dead"
	maxHealth = 75
	health = 75
	melee_damage_lower = 15
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "claws"
	soft_armor = list(MELEE = 10, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 60, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 1
	light_color = "#FF5C5C"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/robot/forgotten/seeker
	name = "Forgotten Seeker"
	desc = "An ancient and dangerous machine from a long forgotten time with a heavily armored body can shrug off bullets and melee strikes with ease. At some point, it had a purpose, now it has gone mad and seeks only death, yours and its own."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "seeker"
	icon_dead = "seeker_dead"
	pixel_x = -16
	maxHealth = 450
	health = 450
	melee_damage_lower = 30
	melee_damage_upper = 35
	move_to_delay = 2
	attacktext = "slices"
	soft_armor = list(MELEE = 8, BULLET = 5, LASER = 12, ENERGY = 12, BOMB = 25, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	light_system = STATIC_LIGHT
	light_range = 6
	light_color = "#FF5C5C"

/mob/living/simple_animal/hostile/eris/robot/forgotten/drone
	name = "Malfunctioning Autonomous Drone"
	desc = "An old machine of a long fallen alien empire. Looks like it just attacks everything on sight."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "melee"
	icon_dead = "melee_broken"
	maxHealth = 50
	health = 50
	melee_damage_lower = 5
	melee_damage_upper = 13
	move_to_delay = 5
	attacktext = "saws"
	soft_armor = list(MELEE = 8, BULLET = 2, LASER = 12, ENERGY = 12, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"

/mob/living/simple_animal/hostile/eris/robot/forgotten/drone/sentinel
	name = "Malfunctioning Autonomous Sentinel"
	desc = "An old machine of a long fallen alien empire. Looks like it just attacks everything on sight."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "range"
	icon_dead = "range_broken"
	maxHealth = 50
	health = 50
	melee_damage_lower = 5
	melee_damage_upper = 13
	move_to_delay = 5
	attacktext = "saws"
	soft_armor = list(MELEE = 8, BULLET = 2, LASER = 12, ENERGY = 12, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam/drone
	ranged_message = "fires"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/robot/church
	faction = "church"
	cleans = FALSE

/mob/living/simple_animal/hostile/eris/robot/church/pawn
	name = "Pawn Golem"
	desc = "The Pawn, a golem made by the church and fashioned after the time honored game of chess by Brynn. Those who underestimate pawns always lose, being the weakest of church golems, their twin blades and light armor make them an extremely fast and heavy striker."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "pawn_golem"
	icon_dead = "pawn_golem_dead"
	maxHealth = 250
	health = 250
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "strikes twice at"
	soft_armor = list(MELEE = 8, BULLET = 8, LASER = 5, ENERGY = 5, BOMB = 5, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FFFFFF"

/mob/living/simple_animal/hostile/eris/robot/church/knight
	name = "Knight Golem"
	desc = "The Knight, a golem made by the church and fashioned after the time honored game of chess by Brynn. Reliable, strong, and quite sturdy compared to pawns and bishops, though not nearly as much of a power house as the Rook. One of the more common sights among church golems."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "knight_golem"
	icon_dead = "knight_golem_dead"
	maxHealth = 400
	health = 400
	melee_damage_lower = 45
	melee_damage_upper = 55
	move_to_delay = 3
	attacktext = "strikes"
	soft_armor = list(MELEE = 30, BULLET = 30, LASER = 5, ENERGY = 5, BOMB = 15, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FFFFFF"

/mob/living/simple_animal/hostile/eris/robot/church/bishop
	name = "Bishop Golem"
	desc = "The Bishop, a golem made by the church and fashioned after the time honored game of chess by Brynn. Frail compared to other church golems, but his plasma infused staff can send out a devastating and dangerous explosive, making him dangerous for his potential collateral. Use with caution."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "bishop_golem"
	icon_dead = "bishop_golem_dead"
	maxHealth = 150
	health = 150
	melee_damage_lower = 5
	melee_damage_upper = 8
	move_to_delay = 4
	attacktext = "glares"
	soft_armor = list(MELEE = 8, BULLET = 8, LASER = 5, ENERGY = 5, BOMB = 5, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/plasma/heavy
	ranged_message = "casts a flarming ball of plasma"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FFFFFF"
	minimum_distance = 5

/mob/living/simple_animal/hostile/eris/robot/church/rook
	name = "Rook Golem"
	desc = "The Rook, a golem made by the church and fashioned after the time honored game of chess by Brynn. The strongest of church golems, slow, lumbering, and packing the strength to go toe to toe with a primal render and win with ease. When the skill of pawns, the strength of knights, and the devastation of bishops fails, the Rook thunders forth."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "rook_golem_new"
	icon_dead = "rook_golem_new_dead"
	maxHealth = 550
	health = 550
	melee_damage_lower = 60
	melee_damage_upper = 75
	move_to_delay = 5
	attacktext = "pummels"
	soft_armor = list(MELEE = 45, BULLET = 15, LASER = 12, ENERGY = 12, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FFFFFF"
	obj_damage = 60

/mob/living/simple_animal/hostile/eris/psi
	faction = "psi_monster"
	attack_sound = 'sound/weapons/alien_claw_flesh1.ogg'
	speak_emote = list("murmurs", "howls", "whispers")
	emote_see = list("groans in pain.", "moans in agony.", "chitters madly!")
	del_on_death = TRUE
	turns_per_move = 6

/mob/living/simple_animal/hostile/eris/psi/devourer
	name = "corrupted devourer"
	desc = "In the realm of other the other worldly deep maintenance, there are things which should not be. This creature is the result of what a mindless thought can create, familiar and yet entirely alien."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "corruptroach"
	del_on_death = TRUE
	maxHealth = 100
	health = 100
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN

/mob/living/simple_animal/hostile/eris/psi/cerebral_crusher
	name = "cerebral crusher"
	desc = "A hulking creature of bone, powerful and ponderous in its strength, its claws are coated in toxins that weaken the mind, its touch draining and its ability to rend flesh, murderous."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "farartbot"
	del_on_death = TRUE
	maxHealth = 400
	health = 400
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "slams"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/cerebral_crusher/marshal
	name = "Marshal Benedictus"
	desc = "He shall pry your secrets from your flesh and slice your mind to colorful bloodied ribbons."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "farartbot"
	del_on_death = TRUE
	maxHealth = 400
	health = 400
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "slams"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/debuffer
	name = "shallow breather"
	desc = "An alien creature even inside the depts of deepmaints. Its flesh and suit are one in the same as it slowly moves around out of breath consently inhailing a strange gas."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "debuffer"
	del_on_death = TRUE
	maxHealth = 25
	health = 25
	melee_damage_lower = 5
	melee_damage_upper = 8
	move_to_delay = 6
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	flickers = FALSE

/mob/living/simple_animal/hostile/eris/psi/king
	name = "Dreaming King"
	desc = "The Dreaming King, named by the first psion who saw it through a drug induced haze. Thought first to be merely the creation of a fever dream until sojourns into deep maintenance revealed him to be a nightmare come to life. Only one may live at any one time, the king of the other world roams deep maintenance and woe to anyone that would try to take his crown."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "crab3"
	del_on_death = TRUE
	pixel_x = -16
	maxHealth = 1400
	health = 1400
	melee_damage_lower = 50
	melee_damage_upper = 60
	move_to_delay = 2
	attacktext = "delivers a devastating blow to"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/king/hound
	name = "Hound of the Crown"
	desc = "The faithful hound of the dreaming king, a terrible and nightmarish outsider that pursues intruders into the king's realm. At the behest of the king's decree, it has adapted to render psions into powerless nulls. After all, they are the most common thieves in this other wordly realm."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "bigred"
	del_on_death = TRUE
	pixel_x = -16
	maxHealth = 1400
	health = 1400
	melee_damage_lower = 50
	melee_damage_upper = 60
	move_to_delay = 2
	attacktext = "delivers a devastating blow to"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/flesh_behemoth
	name = "flesh behemoth"
	desc = "Hunger, hunger for meat. Meat meat meat. It comes, impossibly strong and looking to devour everything in its path, a wicked blade of bone ready to slice you apart. Its ability to regenerate from even the most disgusting wounds requires you to bring light to stall its power."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vargo"
	del_on_death = TRUE
	maxHealth = 400
	health = 400
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "carves"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	regeneration = 5

/mob/living/simple_animal/hostile/eris/psi/flesh_behemoth/baron
	name = "Baron Wormwood"
	desc = "He sings for meat, for piles and piles of flesh heaped onto a rotting table for his greedy maw to consume all manner of ripened offal."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "vargo"
	del_on_death = TRUE
	maxHealth = 400
	health = 400
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "carves"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/flesh_tower
	name = "flesh tower"
	desc = "A billowing tower of flesh, oozing pus and acid. Thought to locate its targets psionically, though it seems incapable of seeing its own kind, often hitting and even killing them in its bid to end the lives of intruders in this realm. Something about this creature strikes you as familiar."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "floaterx"
	del_on_death = TRUE
	maxHealth = 50
	health = 50
	melee_damage_lower = 5
	melee_damage_upper = 10
	move_to_delay = 2
	attacktext = "slaps"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/goo
	ranged_message = "fires"
	rapid = 3
	minimum_distance = 5

/mob/living/simple_animal/hostile/eris/psi/hovering_nightmare
	name = "hovering nightmare"
	desc = "The hovering nightmare is a flying creature resembling a misshapen skull. It is fast, remaining low to the ground and moving quickly through the use of psionics and will. Its bite is far worse than its bark."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "regugriator22"
	del_on_death = TRUE
	maxHealth = 50
	health = 50
	melee_damage_lower = 20
	melee_damage_upper = 25
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL

/mob/living/simple_animal/hostile/eris/psi/licker
	name = "licker"
	desc = "The licker, named for its long venom laced tongue. Some speculate that it was once an insect of some form, given its choice of venom, what is known is that while fast, it isn't that strong. Watch out for the fleshy pink thing it is to eager to touch you with."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "runner"
	del_on_death = TRUE
	maxHealth = 38
	health = 38
	melee_damage_lower = 14
	melee_damage_upper = 18
	move_to_delay = 2
	attacktext = "licks"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	poison_type = /datum/reagent/toxin
	poison_per_bite = 3

/mob/living/simple_animal/hostile/eris/psi/pack_runner
	name = "pack runners"
	desc = "The hound of the crown's pack, loyal and deadly, they've learned to meld into each other, weaving themselves like smoke between the hound and you. Even the Hound has his servants."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "runner"
	del_on_death = TRUE
	maxHealth = 38
	health = 38
	melee_damage_lower = 14
	melee_damage_upper = 18
	move_to_delay = 2
	attacktext = "licks"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	density = FALSE

/mob/living/simple_animal/hostile/eris/psi/memory
	name = "memory"
	desc = "We leave more than simply our mark where we die."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "M3"
	del_on_death = TRUE
	maxHealth = 70
	health = 70
	melee_damage_lower = 12
	melee_damage_upper = 31
	move_to_delay = 2
	attacktext = "strokes"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL

/mob/living/simple_animal/hostile/eris/psi/memory_eater
	name = "memory eater"
	desc = "A memory eater, named for the fact that it can devour your perception of it until its close enough to strike. Not that strong, compared to other monsters in this realm, but the most discrete."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "chameleon"
	del_on_death = TRUE
	maxHealth = 100
	health = 100
	melee_damage_lower = 14
	melee_damage_upper = 19
	move_to_delay = 2
	attacktext = "claws"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	cloaked_alpha = 10

/mob/living/simple_animal/hostile/eris/psi/mind_gazer
	name = "mind gazer"
	desc = "One of the most twisted creatures in this other world, its origin unknown, but its nightmarish speed and strength are to be greatly feared."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "eelo"
	del_on_death = TRUE
	maxHealth = 200
	health = 200
	melee_damage_lower = 25
	melee_damage_upper = 30
	move_to_delay = 2
	attacktext = "rams"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN

/mob/living/simple_animal/hostile/eris/psi/mind_gazer/viscount
	name = "Viscount Mannimarcus"
	desc = "His all seeing eye has let its gaze fall upon you."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "eelo"
	del_on_death = TRUE
	maxHealth = 200
	health = 200
	melee_damage_lower = 25
	melee_damage_upper = 30
	move_to_delay = 2
	attacktext = "rams"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN

/mob/living/simple_animal/hostile/eris/psi/ploge
	name = "Ploge"
	desc = "Hideous mass of flesh and dreams, this monstrosity was once just another body lost to the deep, but now has been bent and molded for a new purpose."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "loge"
	del_on_death = TRUE
	maxHealth = 500
	health = 500
	melee_damage_lower = 15
	melee_damage_upper = 25
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 38, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 20, BIO = 50, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/goo
	ranged_message = "fires"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/psi/ponderous
	name = "ponderous"
	desc = "The ponderous, believed to be a mutation of local wild life, it stalks towards its prey slowly, its touch quite malignant, more so to psions than anyone else. Due to its thick carapace, it can absorb absurd amounts of punishment."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "strygh"
	del_on_death = TRUE
	maxHealth = 75
	health = 75
	melee_damage_lower = 14
	melee_damage_upper = 19
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	poison_type = /datum/reagent/toxin/mindbreaker
	poison_per_bite = 2

/mob/living/simple_animal/hostile/eris/psi/pus_maggot
	name = "pus maggot"
	desc = "Of all the things down here, the pus maggot is one of the most reviled, its tumorous squirming rear filled with a toxic and vile acid it tries to engorge onto its victims."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "parasite"
	del_on_death = TRUE
	maxHealth = 55
	health = 55
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "gnaws"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	burn_attack = TRUE

/mob/living/simple_animal/hostile/eris/psi/ash_wendigo
	name = "ash wendigo"
	desc = "Rage given form, agonized and seeking to punish others for its fate. With skull wreathed in fire, it comes for you."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "guardA"
	del_on_death = TRUE
	maxHealth = 300
	health = 300
	melee_damage_lower = 25
	melee_damage_upper = 30
	move_to_delay = 2
	attacktext = "claws"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/ash_wendigo/duke
	name = "Duke Ravencroft"
	desc = "He comes to protect his king. Is it out of loyalty or simply the chance to kill?"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "guardA"
	del_on_death = TRUE
	maxHealth = 300
	health = 300
	melee_damage_lower = 25
	melee_damage_upper = 30
	move_to_delay = 2
	attacktext = "claws"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/thought_melter
	name = "thought melter"
	desc = "The thought melter, a quite weak creature, but one that carries a plague in its touch for psions, weakening the mind with every strike. They are quite talkitive, oddly enough."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "arl"
	del_on_death = TRUE
	maxHealth = 38
	health = 38
	melee_damage_lower = 12
	melee_damage_upper = 14
	move_to_delay = 2
	attacktext = "caresses"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL

/mob/living/simple_animal/hostile/eris/psi/crimson_jelly
	name = "crimson jelly"
	desc = "A genetic abomination left to rot, midway through the transformation into something far worse. The end result of horrible creatures left to gestate instead of being properly purged. It hungers for form and its body may spread its genetic instability, but at least through it, has weakened over time."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "oormat"
	del_on_death = TRUE
	maxHealth = 400
	health = 400
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/crimson_jelly/jester
	name = "Red Jester Thomas"
	desc = "He laughed, even at the end."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "oormat"
	del_on_death = TRUE
	maxHealth = 400
	health = 400
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/crimson_jelly/pitch_horror
	name = "pitch horror"
	desc = "Left to fester, to grow, to mutate into a terrible thing of eyes and teeth. What never should have been, twisted into something unbearable to the minds of men. It comes and brings mutating horror in its wake. Only the light may halt its unnatural regeneration."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "hyper"
	del_on_death = TRUE
	maxHealth = 625
	health = 625
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/psi/crimson_jelly/pitch_horror/steward
	name = "Steward Kerevork"
	desc = "Enslavement."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "hyper"
	del_on_death = TRUE
	maxHealth = 625
	health = 625
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 12, BULLET = 5, LASER = 2, ENERGY = 2, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG

/mob/living/simple_animal/hostile/eris/daskvey
	faction = "daskvey"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	del_on_death = TRUE

/mob/living/simple_animal/hostile/eris/daskvey/swordsman
	name = "Daskveyian Swordsman"
	desc = "A basic footsoldier of the Hand of Daskvey. Donning the mask of the warrior, the lowest rank of souls receive their sword and begin training for the safey of their brothers and sisters."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psisolder_hm_sword"
	del_on_death = TRUE
	maxHealth = 150
	health = 150
	melee_damage_lower = 26
	melee_damage_upper = 26
	move_to_delay = 3
	attacktext = "cuts into"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	color = "#49D6F2"

/mob/living/simple_animal/hostile/eris/daskvey/cleaver
	name = "Daskveyian Wall Breaker"
	desc = "A basic footsoldier of the Hand of Daskvey. Donning the mask of the warrior, the agressive souls of former criminals find themselves too enraged to naught but strike their enemies down with furious rage. Flesh or steel, the axe will smash its way through."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psisolder_hm_axe"
	del_on_death = TRUE
	maxHealth = 150
	health = 150
	melee_damage_lower = 33
	melee_damage_upper = 33
	move_to_delay = 4
	attacktext = "hacks"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	color = "#49D6F2"

/mob/living/simple_animal/hostile/eris/daskvey/daskvey
	name = "Daskvey"
	desc = "A lumbering dragon as dark as the void of space itself, large sheets of leathery wings furl behind its back, while its head looks on with its eyeless gaze, only sockets in place of normal eyes. It remains deep in thought in its squating position at all times, positivly streaming psionic energy to the entire area around it."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "phoron_dragon_squat_complete"
	del_on_death = TRUE
	pixel_x = -16
	maxHealth = 7500
	health = 7500
	melee_damage_lower = 40
	melee_damage_upper = 60
	move_to_delay = 2
	attacktext = "rends apart"
	soft_armor = list(MELEE = 25, BULLET = 42, LASER = 58, ENERGY = 58, BOMB = 40, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/kinetic/heavy
	ranged_message = "fires"

/mob/living/simple_animal/hostile/eris/daskvey/halberd
	name = "Daskveyian Halberdier"
	desc = "A soul of strength and integrity, recovered from the ravages laid upon it. Outfitted in heavy armor, it protects those in its shadow with unwavering confidence, for they know what failure means."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psi_juggernaut_glass_halberd"
	del_on_death = TRUE
	maxHealth = 168
	health = 168
	melee_damage_lower = 33
	melee_damage_upper = 33
	move_to_delay = 5
	attacktext = "hacks"
	soft_armor = list(MELEE = 38, BULLET = 38, LASER = 8, ENERGY = 8, BOMB = 80, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	color = "#49D6F2"

/mob/living/simple_animal/hostile/eris/daskvey/laser
	name = "Daskveyian Las-Gunner"
	desc = "Trained Gunner of the Hand of Daskvey, their hands blessed with a fine laser rifle to burn away that which would threaten them or their fellow followers."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psisolder_hm_laser"
	del_on_death = TRUE
	maxHealth = 150
	health = 150
	melee_damage_lower = 8
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/beam
	ranged_message = "fires"
	color = "#49D6F2"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/daskvey/orb_master
	name = "Daskveyian Hand"
	desc = "A master of the mind, reformed and guided true by the Hand of Daskvey. The members of the Hands form the parties of preach leaders, and assistants to the acolytes. Their knowledge of psionics is of a scholarly level."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psion_v_master"
	del_on_death = TRUE
	maxHealth = 90
	health = 90
	melee_damage_lower = 15
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/kinetic/pyro
	ranged_message = "fires"
	color = "#49D6F2"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/daskvey/orb_shooter
	name = "Daskveyian Cultist"
	desc = "A soul reformed by the Hand of Daskvey, they spend their time occupied with daily routine, trying to fend off the insanity of their own predicament, while better learning their new powers."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psion_v"
	del_on_death = TRUE
	maxHealth = 90
	health = 90
	melee_damage_lower = 15
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/kinetic
	ranged_message = "fires"
	color = "#49D6F2"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/daskvey/plasma
	name = "Daskveyian Plasma Caster"
	desc = "Trained warrior of the Hand of Daskvey. Carrying a laser gun enhanced by the wielder's mind, they inflict deadly pain on any that obstruct the freedom of their cult's members. For freedom is never free."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psisolder_hm_plasma"
	del_on_death = TRUE
	maxHealth = 150
	health = 150
	melee_damage_lower = 8
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/plasma
	ranged_message = "fires"
	color = "#49D6F2"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/daskvey/rifle
	name = "Daskveyian Rifleperson"
	desc = "A basic rifleperson of the Hand of Daskvey. Shadowed behind the mask of the warrior, they find peace with weapon in hand, for no duty is more important to freedom than to take up arms for it."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psisolder_hm_rifle"
	del_on_death = TRUE
	maxHealth = 150
	health = 150
	melee_damage_lower = 8
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/bullet/scrap
	ranged_message = "fires"
	rapid = 3
	color = "#49D6F2"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/daskvey/shield
	name = "Daskveyian Juggernaut"
	desc = "A soul of strength and integrity, recovered from the ravages laid upon it. Outfitted in heavy armor, it protects those in its shadow with unbending steel, for they are the wall that holds back any that seek to harm their kin."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psi_juggernaut_glass_Shield"
	del_on_death = TRUE
	maxHealth = 180
	health = 180
	melee_damage_lower = 20
	melee_damage_upper = 25
	move_to_delay = 5
	attacktext = "destablizes"
	soft_armor = list(MELEE = 38, BULLET = 38, LASER = 8, ENERGY = 8, BOMB = 80, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	color = "#49D6F2"

/mob/living/simple_animal/hostile/eris/daskvey/smg
	name = "Daskveyian Assaulter"
	desc = "A basic Gunner of the Hand of Daskvey, fervent and ready to fight, their weapon sprays waves of lead to any that would harm those that they hold dear."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psisolder_hm_smg"
	del_on_death = TRUE
	maxHealth = 150
	health = 150
	melee_damage_lower = 8
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 30, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	ranged = TRUE
	ammotype = /datum/ammo/sojourn/bullet/scrap
	ranged_message = "fires"
	rapid = 3
	color = "#49D6F2"
	minimum_distance = 4

/mob/living/simple_animal/hostile/eris/daskvey/weakling
	name = "Daskveyian Uplifted"
	desc = "A soul recently uplifted by the Hand of Daskvey, still lost and recovering from its pains, they find themselves lost in a trance of forgotten memories."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "psion_h"
	del_on_death = TRUE
	maxHealth = 90
	health = 90
	melee_damage_lower = 15
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "punches"
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	color = "#49D6F2"

/mob/living/simple_animal/hostile/eris/daskvey/shell_hound
	name = "Shell hound"
	desc = "A heavy plated hound, coated in bone armor, its exposed underbelly shows fleshy muscle, with no skin to cover it. Along its bone shell back are spines of mineral by the looks of it."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "q-hound"
	icon_dead = "q-hound_dead"
	maxHealth = 120
	health = 120
	melee_damage_lower = 20
	melee_damage_upper = 30
	move_to_delay = 4
	attacktext = "carves"
	soft_armor = list(MELEE = 28, BULLET = 8, LASER = 28, ENERGY = 28, BOMB = 10, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN

/mob/living/simple_animal/hostile/eris/beast
	attack_sound = 'sound/weapons/bite.ogg'
	turns_per_move = 5

/mob/living/simple_animal/hostile/eris/beast/bear
	name = "black bear"
	desc = "A bear of the common black bear variety."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "bear"
	icon_dead = "bear_dead"
	maxHealth = 60
	health = 60
	melee_damage_lower = 20
	melee_damage_upper = 30
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "russian"

/mob/living/simple_animal/hostile/eris/beast/bear/brown
	name = "brown bear"
	desc = "A bear of the common brown bear variety."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "brownbear"
	icon_dead = "brownbear_dead"
	maxHealth = 60
	health = 60
	melee_damage_lower = 20
	melee_damage_upper = 30
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/bear/polar
	name = "polar bear"
	desc = "A bear of the uncommon polar bear variety."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "polarbear"
	icon_dead = "polarbear_dead"
	maxHealth = 60
	health = 60
	melee_damage_lower = 20
	melee_damage_upper = 30
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/bear/hudson
	name = "Hudson"
	desc = "A legendary black space bear. It's quite sparkly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "space_bear"
	icon_dead = "space_bear_dead"
	maxHealth = 120
	health = 120
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/bear/combat
	name = "excelsior armored bear"
	desc = "A huge bear outfitted with armor and trained by the excelsior judging from the markings on his armor. Who comes up with this shit?"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "combatbear"
	icon_dead = "combatbear_dead"
	maxHealth = 210
	health = 210
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 4
	attacktext = "attacks"
	soft_armor = list(MELEE = 12, BULLET = 8, LASER = 2, ENERGY = 2, BOMB = 10, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/bear/mukwah
	name = "mukwah"
	desc = "A bear that escaped from the abandoned zoo labs before mutating into a creature known as a mukwah. Unlike a standard bear, a mukwah is much more powerful, a heavy hitter that is slow but with a strength that exceeds even other powerful fauna."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "yaoguai"
	icon_dead = "yaoguai_dead"
	pixel_x = -16
	maxHealth = 300
	health = 300
	melee_damage_lower = 40
	melee_damage_upper = 50
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/bats
	name = "bats"
	desc = "A swarm of cute little blood sucking bats that looks pretty upset."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "bat"
	icon_dead = "bat_dead"
	maxHealth = 20
	health = 20
	melee_damage_lower = 10
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "scarybat"

/mob/living/simple_animal/hostile/eris/beast/giant_snake
	name = "giant snake"
	desc = "An absolutely gigantic snake."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "snake"
	icon_dead = "snake-dead"
	pixel_x = -16
	maxHealth = 100
	health = 100
	melee_damage_lower = 10
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8
	faction = "pond"

/mob/living/simple_animal/hostile/eris/beast/render
	name = "primal render"
	desc = "A hulking monster out of a living nightmare. Its powerful hide can shrug off advanced lasers with ease and its heavily armored skin requires powerful ballistics to pierce."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "deathclaw"
	icon_dead = "deathclaw_dead"
	pixel_x = -16
	maxHealth = 550
	health = 550
	melee_damage_lower = 35
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "mauls"
	soft_armor = list(MELEE = 25, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6
	faction = "deathclaw"
	obj_damage = 60
	breaks_walls = TRUE

/mob/living/simple_animal/hostile/eris/beast/render/malformed
	name = "Malformed Render"
	desc = "A hulking monster out of a living nightmare. Its powerful hide can shrug off advanced lasers with ease and its heavily armored skin requires powerful ballistics to pierce."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "deathclaw"
	icon_dead = "deathclaw_dead"
	pixel_x = -16
	maxHealth = 800
	health = 800
	melee_damage_lower = 40
	melee_damage_upper = 45
	move_to_delay = 2
	attacktext = "mauls"
	soft_armor = list(MELEE = 25, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6
	color = "#8B0000"

/mob/living/simple_animal/hostile/eris/beast/render/wasp_queen
	name = "Wasp Queen"
	desc = "A testament to the mutating properties of Amethyn, this wasp-render hybrid is truly the queen of the hive."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "beeclaw"
	icon_dead = "beeclaw_dead"
	pixel_x = -16
	maxHealth = 800
	health = 800
	melee_damage_lower = 40
	melee_damage_upper = 45
	move_to_delay = 2
	attacktext = "mauls"
	soft_armor = list(MELEE = 25, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6
	faction = "vox_tribe"
	poison_type = /datum/reagent/toxin/wasp_toxin
	poison_per_bite = 6

/mob/living/simple_animal/hostile/eris/beast/render/chunks
	name = "Chunks"
	desc = "An absolute unit of a primal render. Somehow maintains his speed despite being severely malformed and ugly as sin."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "chunks"
	icon_dead = "deathclaw_dead_64x64"
	pixel_x = -16
	maxHealth = 500
	health = 500
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "mauls"
	soft_armor = list(MELEE = 25, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8

/mob/living/simple_animal/hostile/eris/beast/panther
	name = "panther"
	desc = "Runtime's larger, less cuddly cousin."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "panther"
	icon_dead = "panther_dead"
	pixel_x = -16
	maxHealth = 100
	health = 100
	melee_damage_lower = 10
	melee_damage_upper = 30
	move_to_delay = 4
	attacktext = "attacks"
	soft_armor = list(MELEE = 15, BULLET = 5, LASER = 0, ENERGY = 0, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4
	faction = "panther"

/mob/living/simple_animal/hostile/eris/beast/gaslamp
	name = "gaslamp"
	desc = "Some sort of floaty alien with a warm glow."
	icon = 'ntf_modular/icons/eris/sojourn_32x64.dmi'
	icon_state = "gaslamp"
	icon_dead = "gaslamp_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 5
	melee_damage_upper = 5
	move_to_delay = 4
	attacktext = "thrashes"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	retaliates_only = TRUE
	faction = "virgo3b"

/mob/living/simple_animal/hostile/eris/beast/hippo
	name = "hippo"
	desc = "Mostly know for the spectacular hit of the live action movie Hungry Hungry Hippos."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "hippo"
	icon_dead = "hippo_dead"
	pixel_x = -16
	maxHealth = 125
	health = 125
	melee_damage_lower = 15
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8
	retaliates_only = TRUE
	faction = "hippo"

/mob/living/simple_animal/hostile/eris/beast/nightmare
	name = "nightmare stalker"
	desc = "Though physically imposing, it prefers to ambush its prey who draw close using its chameleonic chitin and sound mimicry."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "arachnid"
	icon_dead = "arachnid_dead"
	pixel_x = -16
	maxHealth = 300
	health = 300
	melee_damage_lower = 30
	melee_damage_upper = 35
	move_to_delay = 2
	attacktext = "attacks"
	soft_armor = list(MELEE = 12, BULLET = 18, LASER = 2, ENERGY = 2, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	alpha = 30
	faction = "stalker"
	vision_range = 5

/mob/living/simple_animal/hostile/eris/beast/nightmare/dream_daemon
	name = "dream daemon"
	desc = "A creature of primal nightmares, bred in pitchest black... a rare sight of an evolved nightmare stalker, much deadlier, ruthless and agile than the average."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "arachnid_daemon"
	icon_dead = "arachnid_daemon_dead"
	pixel_x = -16
	maxHealth = 450
	health = 450
	melee_damage_lower = 40
	melee_damage_upper = 60
	move_to_delay = 4
	attacktext = "attacks"
	soft_armor = list(MELEE = 12, BULLET = 35, LASER = 30, ENERGY = 30, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	vision_range = 8

/mob/living/simple_animal/hostile/eris/beast/croaker_lord
	name = "croaker lord"
	desc = "The thing the 'frogs' eventually grow into, proving beyond doubt their alien nature. While one of the strongest monsters on the planet it isn't normally hostile unless it has a reason and god help you if it finds one, their berserk rages kill nearly everyone when its eyes open."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "leaper"
	icon_dead = "leaper_dead"
	pixel_x = -16
	maxHealth = 600
	health = 600
	melee_damage_lower = 50
	melee_damage_upper = 60
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8
	retaliates_only = TRUE
	faction = "pond"

/mob/living/simple_animal/hostile/eris/beast/hell_pig
	name = "hell pig"
	desc = "The venerable evolution of a tengolo charger, morphing into a violent and destructive beast hostile to all but its own berserk kind. Hell pigs represent the end of a charger's life as upon reaching a certain age they undergo a metamorphosis that turns them into bloodthirsty monsters who rampage until slain."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "hellpig"
	icon_dead = "hellpig_dead"
	pixel_x = -16
	maxHealth = 750
	health = 750
	melee_damage_lower = 30
	melee_damage_upper = 45
	move_to_delay = 4
	attacktext = "attacks"
	soft_armor = list(MELEE = 20, BULLET = 15, LASER = 25, ENERGY = 25, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8
	faction = "tengolo_berserker"
	obj_damage = 60

/mob/living/simple_animal/hostile/eris/beast/hell_pig/wendigo
	name = "wendigo"
	desc = "The venerable evolution of a tengolo stalker, morphing into a violent and destructive beast hostile to all but its own berserk kind. The wendigo is a violent transformation that involves much of the flesh and bone of a tengolo painfully and rapidly mutating, driving the creature insane and violent."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "wendigo"
	icon_dead = "wendigo_dead"
	pixel_x = -16
	maxHealth = 600
	health = 600
	melee_damage_lower = 25
	melee_damage_upper = 35
	move_to_delay = 2
	attacktext = "attacks"
	soft_armor = list(MELEE = 20, BULLET = 25, LASER = 8, ENERGY = 8, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8

/mob/living/simple_animal/hostile/eris/beast/hell_pig/slepnir
	name = "slepnir"
	desc = "The venerable evolution of a tengolo charger, morphing into a violent and destructive beast hostile to all but its own berserk kind. The slepnir, unlike its other berserk kin, only attacks those who draw close, but once its ire is drawn it becomes a relentless pursuer. More disturbingly, upon closer examination one would note its new coloration is the result of his normally blue-ish hide having sloughed off to expose the reddish-brown muscle beneath."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "slepnir"
	icon_dead = "slepnir_dead"
	pixel_x = -16
	maxHealth = 350
	health = 350
	melee_damage_lower = 30
	melee_damage_upper = 35
	move_to_delay = 2
	attacktext = "attacks"
	soft_armor = list(MELEE = 20, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8
	vision_range = 4

/mob/living/simple_animal/hostile/eris/beast/samak
	name = "samak"
	desc = "A tough, armoured predator accustomed to hiding and ambushing in cold terrain."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "samak"
	icon_dead = "samak_dead"
	maxHealth = 130
	health = 130
	melee_damage_lower = 8
	melee_damage_upper = 15
	move_to_delay = 5
	attacktext = "mauls"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3
	faction = "samak"

/mob/living/simple_animal/hostile/eris/beast/diyaab
	name = "diyaab"
	desc = "A small pack animal. Although omnivorous, it will hunt meat on occasion."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "diyaab"
	icon_dead = "diyaab_dead"
	maxHealth = 25
	health = 25
	melee_damage_lower = 1
	melee_damage_upper = 5
	move_to_delay = 2
	attacktext = "gouges"
	mob_size = MOB_SIZE_SMALL
	density = FALSE
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "diyaab"

/mob/living/simple_animal/hostile/eris/beast/shantak
	name = "shantak"
	desc = "A piglike creature with a bright iridiscent mane that sparkles as though lit by an inner light. Don't be fooled by its beauty though."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "shantak"
	icon_dead = "shantak_dead"
	maxHealth = 55
	health = 55
	melee_damage_lower = 6
	melee_damage_upper = 14
	move_to_delay = 2.5
	attacktext = "gouges"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6
	faction = "shantak"

/mob/living/simple_animal/hostile/eris/beast/viper
	name = "viper"
	desc = "A ferocious, fang-bearing creature that resembles a snake. Rather calm, unless you get close."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "snake"
	icon_dead = "snake_dead"
	maxHealth = 25
	health = 25
	melee_damage_lower = 4
	melee_damage_upper = 7
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_SMALL
	density = FALSE
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "pond"
	poison_type = /datum/reagent/toxin
	poison_per_bite = 3

/mob/living/simple_animal/hostile/eris/beast/tengolo_brute
	name = "tengolo brute"
	desc = "One of the local fauna native to the planet, peaceful except around insects and insectile creatures. This is one of the males, it looks like a four-eyed monkey mixed with a warthog."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "fatshouter"
	icon_dead = "fatshouter_dead"
	maxHealth = 130
	health = 130
	melee_damage_lower = 15
	melee_damage_upper = 19
	move_to_delay = 5
	attacktext = "mauls"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3
	faction = "tengo"

/mob/living/simple_animal/hostile/eris/beast/tengolo_stalker
	name = "tengolo stalker"
	desc = "One of the local fauna native to the planet, peaceful except around insects and insectile creatures. This is one of the males, it looks like a large cat-like creature."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "bigcat"
	icon_dead = "bigcat_dead"
	pixel_x = -16
	maxHealth = 180
	health = 180
	melee_damage_lower = 18
	melee_damage_upper = 24
	move_to_delay = 5
	attacktext = "bites"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3
	faction = "tengo"

/mob/living/simple_animal/hostile/eris/beast/tengolo_charger
	name = "tengolo charger"
	desc = "One of the local fauna native to the planet, peaceful except around insects and insectile creatures. This is one of the females, it looks like an elk mixed with a warthog."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "rafama"
	icon_dead = "rafama_dead"
	maxHealth = 90
	health = 90
	melee_damage_lower = 12
	melee_damage_upper = 15
	move_to_delay = 5
	attacktext = "gores"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3
	faction = "tengo"

/mob/living/simple_animal/hostile/eris/beast/hell_diver
	name = "hell diver"
	desc = "One of the local fauna native to the planet, nicknamed hell diver by lonestar miners. They're usually friendly and highly valued by miners as potential companions as they don't mind being led around, love food, and tend to rush after hostile life before a miner can see it. They have peerless eyesight in the dark and are quite skilled at killing hostile fauna, more than their small size suggests."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "tunneler"
	icon_dead = "tunneler_dead"
	maxHealth = 150
	health = 150
	melee_damage_lower = 20
	melee_damage_upper = 25
	move_to_delay = 2
	attacktext = "gnaws"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 2
	faction = "hell_diver"

/mob/living/simple_animal/hostile/eris/beast/hakhma
	name = "hakhma beetle"
	desc = "One of the local fauna native to the planet, a large ornery beetle who doesn't get along with anything but roaches. Mostly peaceful, unless you give it a reason to be hostile."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "hakhma"
	icon_dead = "hakhma_dead"
	maxHealth = 250
	health = 250
	melee_damage_lower = 15
	melee_damage_upper = 20
	move_to_delay = 5
	attacktext = "gores"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3
	faction = "hakhma"

/mob/living/simple_animal/hostile/eris/beast/tahca
	name = "tahca"
	desc = "A cervine creature, surprisingly native to this planet, that resembles a two-headed deer. Despite what one would expect, while docile in nature, it is more than willing to fight if attacked. Hunters value these beasts for their antlers, both as trophies of value and for medicine."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "radstag"
	icon_dead = "radstag_dead"
	maxHealth = 120
	health = 120
	melee_damage_lower = 15
	melee_damage_upper = 20
	move_to_delay = 3
	attacktext = "gores"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3
	faction = "tahca"
	retaliates_only = TRUE

/mob/living/simple_animal/hostile/eris/beast/render_yearling
	name = "primal render yearling"
	desc = "A younger primal render, one that has yet to harden its scales, shed the baby fat, and grow its usual horns and claws. Unlike older ones it has yet to become as fantastically violent to everything, a trait that often gets it hunted by older renders to kill potential developing rivals."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "biglizard"
	icon_dead = "biglizard_dead"
	pixel_x = -16
	maxHealth = 400
	health = 400
	melee_damage_lower = 20
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "deathclaw"

/mob/living/simple_animal/hostile/eris/beast/frog
	name = "giant frog"
	desc = "An oversized carnivorous frog."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "frog"
	icon_dead = "frog_dead"
	maxHealth = 20
	health = 20
	melee_damage_lower = 10
	melee_damage_upper = 25
	move_to_delay = 4
	attacktext = "attacks"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "pond"

/mob/living/simple_animal/hostile/eris/beast/jelly
	name = "jelly blob"
	desc = "Some sort of undulating blob of slime."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "jelly"
	icon_dead = "jelly_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 5
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "attacks"
	soft_armor = list(MELEE = 20, BULLET = 50, LASER = 5, ENERGY = 5, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "jelly"

/mob/living/simple_animal/hostile/eris/beast/jelly/bloat
	name = "jelly bloat"
	desc = "Some sort of undulating blob of slime. This one has feasted recently."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "jellybig"
	icon_dead = "jelly_dead"
	maxHealth = 80
	health = 80
	melee_damage_lower = 5
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "attacks"
	soft_armor = list(MELEE = 20, BULLET = 50, LASER = 5, ENERGY = 5, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/mycus
	name = "Mycus"
	desc = "Is that a mushroom person? It's wearing a loin cloth and a hide mantle. Weird."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "shroom_1"
	del_on_death = TRUE
	maxHealth = 200
	health = 200
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "slams"
	mob_size = MOB_SIZE_HUMAN
	faction = "plants"

/mob/living/simple_animal/hostile/eris/beast/mycus/alt
	name = "Mycus"
	desc = "Is that a mushroom person? It's wearing a loin cloth and a black cloak. Weird."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "shroom_2"
	del_on_death = TRUE
	maxHealth = 200
	health = 200
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "slams"
	mob_size = MOB_SIZE_HUMAN

/mob/living/simple_animal/hostile/eris/beast/folken
	name = "Folken"
	desc = "Is that a plant person? It's wearing a scavenged poncho and a flat cap."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "plant_1"
	del_on_death = TRUE
	maxHealth = 200
	health = 200
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "slams"
	mob_size = MOB_SIZE_HUMAN
	faction = "plants"

/mob/living/simple_animal/hostile/eris/beast/folken/alt
	name = "Folken"
	desc = "Is that a plant person? It's wearing a scavenged pair of jeans and shirt with a dusty cowboy hat."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "plant_2"
	del_on_death = TRUE
	maxHealth = 200
	health = 200
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "slams"
	mob_size = MOB_SIZE_HUMAN

/mob/living/simple_animal/hostile/eris/beast/tomato
	name = "tomato"
	desc = "It's a horrifyingly enormous beef tomato, and it's packing extra beef!"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "tomato"
	icon_dead = "tomato_dead"
	maxHealth = 15
	health = 15
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "mauls"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "plants"

/mob/living/simple_animal/hostile/eris/beast/pine
	name = "pine tree"
	desc = "A pissed off tree-like alien. It seems annoyed with the festivities..."
	icon = 'ntf_modular/icons/eris/sojourn_64x96.dmi'
	icon_state = "pine_1"
	del_on_death = TRUE
	pixel_x = -16
	maxHealth = 125
	health = 125
	melee_damage_lower = 8
	melee_damage_upper = 12
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "plants"
	wander = FALSE

/mob/living/simple_animal/hostile/eris/beast/sargoyle
	name = "sargoyle"
	desc = "A large flying creature native to the planet, with leathery wings and a toothy maw. Though blind, this creature uses sonar, making it highly skilled at fighting in the dark ."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "devil"
	icon_dead = "devil_dead"
	maxHealth = 84
	health = 84
	melee_damage_lower = 15
	melee_damage_upper = 20
	move_to_delay = 4
	attacktext = "chomps"
	soft_armor = list(MELEE = 2, BULLET = 5, LASER = 0, ENERGY = 0, BOMB = 25, BIO = 0, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "sargoyle"

/mob/living/simple_animal/hostile/eris/beast/creature
	name = "creature"
	desc = "A sanity-destroying otherthing."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "otherthing"
	icon_dead = "otherthing_dead"
	maxHealth = 80
	health = 80
	melee_damage_lower = 25
	melee_damage_upper = 50
	move_to_delay = 4
	attacktext = "chomps"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "creature"

/mob/living/simple_animal/hostile/eris/beast/mimic
	name = "suspicious object"
	desc = "It seems rather.. gooey. Is that thing organic?"
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "mimic_crate"
	icon_dead = "mimic_dead"
	maxHealth = 100
	health = 100
	melee_damage_lower = 15
	melee_damage_upper = 20
	move_to_delay = 2
	attacktext = "attacks"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "mimic"
	wander = FALSE
	vision_range = 3

/mob/living/simple_animal/hostile/eris/beast/carp
	name = "space carp"
	desc = "A ferocious, fang-bearing creature that resembles a fish."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "carp"
	icon_dead = "carp_dead"
	maxHealth = 25
	health = 25
	melee_damage_lower = 8
	melee_damage_upper = 12
	move_to_delay = 4
	attacktext = "bites"
	soft_armor = list(MELEE = 2, BULLET = 5, LASER = 30, ENERGY = 30, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1
	faction = "carp"

/mob/living/simple_animal/hostile/eris/beast/carp/spawn
	name = "space carp spawn"
	desc = "A ferocious, fang-bearing creature that resembles a fish. This one is quite young."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "babycarp"
	icon_dead = "babycarp_dead"
	maxHealth = 10
	health = 10
	melee_damage_lower = 4
	melee_damage_upper = 6
	move_to_delay = 4
	attacktext = "bites"
	soft_armor = list(MELEE = 2, BULLET = 5, LASER = 30, ENERGY = 30, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/beast/carp/pike
	name = "space carp pike"
	desc = "A bigger, angrier cousin of the space carp."
	icon = 'ntf_modular/icons/eris/sojourn_64x32.dmi'
	icon_state = "shark"
	icon_dead = "shark_dead"
	pixel_x = -16
	maxHealth = 75
	health = 75
	melee_damage_lower = 20
	melee_damage_upper = 25
	move_to_delay = 3
	attacktext = "bites"
	soft_armor = list(MELEE = 2, BULLET = 5, LASER = 30, ENERGY = 30, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6

/mob/living/simple_animal/hostile/eris/beast/carp/shark
	name = "space shark"
	desc = "A large carp with sets of sharp teeth and armored scales to be even more deadly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "neocarp"
	icon_dead = "neocarp_dead"
	maxHealth = 150
	health = 150
	melee_damage_lower = 25
	melee_damage_upper = 30
	move_to_delay = 3
	attacktext = "bites"
	soft_armor = list(MELEE = 2, BULLET = 5, LASER = 30, ENERGY = 30, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8

/mob/living/simple_animal/hostile/eris/beast/carp/great_white
	name = "great white carp"
	desc = "A very rare breed of carp and a very aggressive one."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "megacarp"
	icon_dead = "megacarp_dead"
	pixel_x = -16
	maxHealth = 245
	health = 245
	melee_damage_lower = 55
	melee_damage_upper = 65
	move_to_delay = 4
	attacktext = "bites"
	soft_armor = list(MELEE = 15, BULLET = 5, LASER = 40, ENERGY = 40, BOMB = 25, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 8

/mob/living/simple_animal/hostile/eris/tame
	faction = "neutral"
	retaliates_only = TRUE
	attack_sound = 'sound/weapons/bite.ogg'
	turns_per_move = 5

/mob/living/simple_animal/hostile/eris/tame/shroomling
	name = "Shroomling"
	desc = "A shroomling, a companion produced by the mycus. It isn't that strong and requires alot of food, but feeding it produces various powerful chemical resins."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "mushroom"
	icon_dead = "mushroom_dead"
	maxHealth = 150
	health = 150
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 2
	attacktext = "slams"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 2

/mob/living/simple_animal/hostile/eris/tame/mold_slime
	name = "Mold-Slime"
	desc = "A mold-slime, produced by the mycus, these creatures are known for being immensely strong and incredibly durable, but short sighted and rather dimwitted. The bottom half is a slime-like core but the cap is a hardened plate equal to a steel shield in density."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "slimemold"
	icon_dead = "slimemold_dead"
	maxHealth = 400
	health = 400
	melee_damage_lower = 40
	melee_damage_upper = 45
	move_to_delay = 2
	attacktext = "slams"
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 2

/mob/living/simple_animal/hostile/eris/tame/cerberus
	name = "cerberus"
	desc = "A domesticated hell diver kept fat, happy, and loyal by the local hunting lodge that breed them as hunting allies and guard animals. Favored especially for their asexual reproduction after being plump helmet mushrooms, a fact that baffles some soteria scientists. Unlike a standard hell diver the cerberus isn't as obsessed with food but gladly lets itself get pulled along. Special training allows for them to follow anyone who states 'Cerberus Follow', while 'Cerberus Stop' will make them halt."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "pigrat"
	icon_dead = "pigrat_dead"
	maxHealth = 100
	health = 100
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3

/mob/living/simple_animal/hostile/eris/tame/cerberus/chimera
	name = "chimera"
	desc = "A mutated strain of a domesticated cerberus, rarely appearing and much sleeker than their lesser cousins. Chimera are faster, better armored, and much more lethal than a cerberus thanks to its maw containing a huge singular fang, making them prized companions by all hunters. Special training allows for them to follow anyone who states 'Chimera Follow', while 'Chimera Stop' will make them halt."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "nightstalker"
	icon_dead = "nightstalker_dead"
	pixel_x = -16
	maxHealth = 300
	health = 300
	melee_damage_lower = 30
	melee_damage_upper = 35
	move_to_delay = 3
	attacktext = "bites"
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3

/mob/living/simple_animal/hostile/eris/tame/cerberus/chimera/luna
	name = "Luna"
	desc = "A special chimera that evolved even further, Luna is one of two twins that act as companions to the Lodge Master and the Matriach."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "nightstalker"
	icon_dead = "nightstalker_dead"
	pixel_x = -16
	maxHealth = 400
	health = 400
	melee_damage_lower = 40
	melee_damage_upper = 45
	move_to_delay = 2
	attacktext = "bites"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 12, ENERGY = 12, BOMB = 5, BIO = 10, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3

/mob/living/simple_animal/hostile/eris/tame/cerberus/chimera/solis
	name = "Solis"
	desc = "A special chimera that evolved even further, Solis is one of two twins that act as companions to the Lodge Master and the Matriach."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "nightstalker"
	icon_dead = "nightstalker_dead"
	pixel_x = -16
	maxHealth = 500
	health = 500
	melee_damage_lower = 50
	melee_damage_upper = 55
	move_to_delay = 3
	attacktext = "bites"
	soft_armor = list(MELEE = 25, BULLET = 25, LASER = 18, ENERGY = 18, BOMB = 10, BIO = 15, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 3

/mob/living/simple_animal/hostile/eris/tame/young/gruntling
	name = "cerberus gruntling"
	desc = "Adorable! A chubby little pig rat thing, largely defenseless until it finally grows up."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "pigrat"
	icon_dead = "pigrat_dead"
	maxHealth = 30
	health = 30
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/tame/clucker
	name = "clucker"
	desc = "A clucker, the affectionately nick named chickens that escaped the colony and somehow survived in the wild before mutating. While mostly without feathers, a single blood engorged one hangs from the birds tail that produces a decent painkiller if treated properly. Prefers to eat poppies over the usual wheat regular chickens favor."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "clucker"
	icon_dead = "clucker_dead"
	maxHealth = 10
	health = 10
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 4

/mob/living/simple_animal/hostile/eris/tame/young/chick
	name = "clucker chick"
	desc = "Adorable! They make such a racket though."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "chick_clucker"
	icon_dead = "chick_clucker_dead"
	maxHealth = 1
	health = 1
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/tame/tatonka
	name = "tatonka"
	desc = "When cows brought by the colony escape into the wilds they tend to mutate rapidly, the most stable strain growing a second head and losing much of its coloration. Useful for the absurdly regenerative vitality contained in its body, if you know how to utilize it. Despite its dimorphic ancestry tatonkas are capable of asexual reproduction when fed on a proper diet, usually with raw wheat."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "brahmin"
	icon_dead = "brahmin_dead"
	pixel_x = -16
	maxHealth = 100
	health = 100
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6

/mob/living/simple_animal/hostile/eris/tame/tatonka/tangu
	name = "tangu"
	desc = "Tangu are a mutant strand of tatonka who have grown larger with thick shaggy coats. While rarer than tatonka they are highly prized for their more robust milk and for their horns, which can be ground into powder and mixed with bone marrow to create powerful universal healing medicine."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "brahmiluff"
	icon_dead = "brahmiluff_dead"
	pixel_x = -16
	maxHealth = 150
	health = 150
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 6

/mob/living/simple_animal/hostile/eris/tame/young/calf
	name = "tatonka calf"
	desc = "Adorable! Four sets of big brown eyes and cute little horns."
	icon = 'ntf_modular/icons/eris/sojourn_64x64.dmi'
	icon_state = "brahmin"
	icon_dead = "brahmin_dead"
	pixel_x = -16
	maxHealth = 10
	health = 10
	melee_damage_lower = 0
	melee_damage_upper = 10
	move_to_delay = 4
	attacktext = "bites"
	mob_size = MOB_SIZE_SMALL
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 1

/mob/living/simple_animal/hostile/eris/tame/farwa
	name = "farwa"
	desc = "A small exotic creature. Often described as somewhere between a cat and a monkey, these playful little beasts are loved by the wealthy as exotic pets and detested by wildlife and conservation specialists the galaxy over for their propensity to escape, breed - and muck up any ecostystem they're involved in. Despite their seemingly clumsy and cute behavior they share in common with house-cats a predatory drive and surprisingly high effective kill-rate when on the hunt."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "farwa"
	icon_dead = "farwa_dead"
	maxHealth = 100
	health = 100
	melee_damage_lower = 5
	melee_damage_upper = 25
	move_to_delay = 2
	attacktext = "claws"
	mob_size = MOB_SIZE_HUMAN
	meat_type = /obj/item/reagent_containers/food/snacks/meat
	meat_amount = 2
	retaliates_only = FALSE
	faction = "farwa"

/mob/living/simple_animal/hostile/eris/tame/nanobot
	name = "Nanobot"
	desc = "A robot built from nanites to serve as a personal servant and guard. A product originally designed by the opifex before being mimiced by the Artificer Guild. They come in several variants and are known for being highly versatile."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "nanobot"
	icon_dead = "nanobot_dead"
	maxHealth = 150
	health = 150
	melee_damage_lower = 10
	melee_damage_upper = 20
	move_to_delay = 4
	attacktext = "slashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#5C9DFF"
	attack_sound = 'sound/weapons/bladeslice.ogg'

/mob/living/simple_animal/hostile/eris/tame/drone/hammer
	name = "Custom-made Hammer Drone"
	desc = "Built from the Soteria robotics division's craftsmanship, and gathered designs of Greyson positronics, each of these fully robotic automatons is a unique, handmade, heavily armored assembly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "soteria_rockethammer_handmade"
	icon_dead = "soteria_rockethammer_handmade_dead"
	maxHealth = 800
	health = 800
	melee_damage_lower = 70
	melee_damage_upper = 80
	move_to_delay = 4
	attacktext = "slashes"
	soft_armor = list(MELEE = 42, BULLET = 42, LASER = 42, ENERGY = 42, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FF5C5C"

/mob/living/simple_animal/hostile/eris/tame/drone/mantis
	name = "Custom-made Mantis Drone"
	desc = "Built from the Soteria robotics division's craftsmanship, and gathered designs of Greyson positronics, each of these fully robotic automatons is a unique, handmade, heavily armored assembly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "soteria_mantis_handmade"
	icon_dead = "soteria_mantis_handmade_dead"
	maxHealth = 450
	health = 450
	melee_damage_lower = 30
	melee_damage_upper = 40
	move_to_delay = 2
	attacktext = "slashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FF5C5C"

/mob/living/simple_animal/hostile/eris/tame/drone/sword
	name = "Custom-made Sword Drone"
	desc = "Built from the Soteria robotics division's craftsmanship, and gathered designs of Greyson positronics, each of these fully robotic automatons is a unique, handmade, heavily armored assembly."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "soteria_sword_handmade"
	icon_dead = "soteria_sword_handmade_dead"
	maxHealth = 500
	health = 500
	melee_damage_lower = 40
	melee_damage_upper = 50
	move_to_delay = 4
	attacktext = "slashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_BIG
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FF5C5C"

/mob/living/simple_animal/hostile/eris/tame/drone/roomba
	name = "Custom-Made Roomba Drone"
	desc = "Built from the Soteria robotics division's craftsmanship, and gathered designs of Greyson positronics, each of these fully robotic automatons is a unique, handmade, heavily armored assembly. Capable of IFF."
	icon = 'ntf_modular/icons/eris/sojourn_32x32.dmi'
	icon_state = "roomba_knife"
	del_on_death = TRUE
	maxHealth = 100
	health = 100
	melee_damage_lower = 10
	melee_damage_upper = 15
	move_to_delay = 4
	attacktext = "slashes"
	soft_armor = list(MELEE = 18, BULLET = 18, LASER = 18, ENERGY = 18, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	mob_size = MOB_SIZE_HUMAN
	density = FALSE
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#FF5C5C"
