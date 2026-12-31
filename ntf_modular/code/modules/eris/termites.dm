/**
 * Termites from Sojourn.
 * Original: code/modules/mob/living/carbon/superior_animal/termite/termite.dm (AGPL v3). Sprites by Polyushko.
 * Health already has Sojourn's halving for termites applied.
 */
/// All kinds, by weight
GLOBAL_LIST_INIT(termite_breeds, list(
	/mob/living/simple_animal/hostile/eris/termite/iron = 20,
	/mob/living/simple_animal/hostile/eris/termite/silver = 12,
	/mob/living/simple_animal/hostile/eris/termite/uranium = 12,
	/mob/living/simple_animal/hostile/eris/termite/plasma = 8,
	/mob/living/simple_animal/hostile/eris/termite/diamond = 2,
	/mob/living/simple_animal/hostile/eris/termite/osmium = 2,
))

/datum/ammo/termite_rock
	name = "rock"
	icon_state = "bullet"
	damage = 15
	damage_falloff = 0
	max_range = 8

/datum/ammo/termite_rock/spear
	name = "chitin spear"
	icon_state = "flechette"
	damage = 25
	penetration = 10

/mob/living/simple_animal/hostile/eris/termite
	name = "Pekhota termite"
	desc = "A termite, the earth and wood eaters of the colony. Hide your hard-wood kitchen floors and nick-nacks!"
	icon = 'ntf_modular/icons/eris/termites.dmi'
	icon_state = "rabochiy_termite"
	icon_dead = "rabochiy_gore"
	pixel_x = -4
	density = TRUE
	faction = "wurm"
	attacktext = "chomps"
	attack_sound = 'sound/weapons/bite.ogg'
	speak_emote = list("clicks")
	emote_see = list("rubs its legs.")
	mob_size = MOB_SIZE_HUMAN
	turns_per_move = 5
	maxHealth = 10
	health = 10
	melee_damage_lower = 15
	melee_damage_upper = 25
	obj_damage = 20
	soft_armor = list(MELEE = 10, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 50, BIO = 100, FIRE = 0, ACID = 0)
	ammotype = /datum/ammo/termite_rock
	projectilesound = 'sound/voice/alien/spitacid.ogg'
	ranged_message = "spits"
	/// Ore it ate
	var/ore_type

/mob/living/simple_animal/hostile/eris/termite/on_death()
	visible_message(span_danger("[src] splatters into gore."))
	if(ore_type)
		new ore_type(loc)
		ore_type = null
	return ..()

/mob/living/simple_animal/hostile/eris/termite/iron
	name = "Pomoshchnik termite"
	desc = "A termite that does the hard labor and odd-jobs around its colony. Jeez.. even termites have assistants."
	move_to_delay = 5
	ore_type = /obj/item/ore/iron

/mob/living/simple_animal/hostile/eris/termite/silver
	name = "Pushka termite"
	desc = "A larger, scarier termite for when trouble abrews."
	icon_state = "pekhota_termite"
	icon_dead = "pekhota_gore"
	maxHealth = 23
	health = 23
	move_to_delay = 9
	melee_damage_lower = 25
	melee_damage_upper = 35
	ore_type = /obj/item/ore/silver

/mob/living/simple_animal/hostile/eris/termite/uranium
	name = "Smertnik termite"
	desc = "A miner termite that has been hardened by the very surface beneath your feet."
	icon_state = "smertnik_termite"
	icon_dead = "smertnik_gore_exploded"
	maxHealth = 23
	health = 23
	move_to_delay = 9
	melee_damage_upper = 15
	ranged = TRUE
	retreat_distance = 3
	minimum_distance = 6
	ore_type = /obj/item/ore/uranium

/mob/living/simple_animal/hostile/eris/termite/plasma
	name = "Kop'ye termite"
	desc = "A larger, scarier termite for when trouble abrews."
	icon_state = "pushka_termite"
	icon_dead = "pushka_gore"
	move_to_delay = 3
	ore_type = /obj/item/ore/phoron

/mob/living/simple_animal/hostile/eris/termite/diamond
	name = "Koroleva termite"
	desc = "A huge termite, the queen of a local brood ready to crush anything it perceives as a threat to its hive."
	icon = 'ntf_modular/icons/eris/termites_big.dmi'
	icon_state = "koroleva_termite"
	icon_dead = "koroleva_gore"
	pixel_x = -7
	mob_size = MOB_SIZE_BIG
	maxHealth = 35
	health = 35
	move_to_delay = 9
	melee_damage_lower = 25
	melee_damage_upper = 35
	ore_type = /obj/item/ore/diamond

/mob/living/simple_animal/hostile/eris/termite/osmium
	name = "Korol termite"
	desc = "A king termite ready to defend and slay for his queen."
	icon = 'ntf_modular/icons/eris/termites_big.dmi'
	icon_state = "koroleva_termite"
	icon_dead = "koroleva_gore"
	pixel_x = -7
	mob_size = MOB_SIZE_BIG
	maxHealth = 35
	health = 35
	move_to_delay = 9
	melee_damage_upper = 15
	ranged = TRUE
	ammotype = /datum/ammo/termite_rock/spear
	retreat_distance = 3
	minimum_distance = 6
	ore_type = /obj/item/ore/osmium
