/**
 * Ore golems from CEV-Eris.
 * Original: code/modules/mob/living/carbon/superior_animal/golem/ (AGPL v3).
 * Their armor is a flat number, ours a percentage: LOW 10, MED 20, HIGH 30, ULTRA 45.
 */
/// All kinds, by weight
GLOBAL_LIST_INIT(golem_breeds, list(
	/mob/living/simple_animal/hostile/eris/golem/iron = 20,
	/mob/living/simple_animal/hostile/eris/golem/coal = 20,
	/mob/living/simple_animal/hostile/eris/golem/silver = 8,
	/mob/living/simple_animal/hostile/eris/golem/gold = 8,
	/mob/living/simple_animal/hostile/eris/golem/plasma = 8,
	/mob/living/simple_animal/hostile/eris/golem/uranium = 6,
	/mob/living/simple_animal/hostile/eris/golem/platinum = 6,
	/mob/living/simple_animal/hostile/eris/golem/diamond = 4,
	/mob/living/simple_animal/hostile/eris/golem/ansible = 2,
))

/mob/living/simple_animal/hostile/eris/golem
	name = "golem"
	icon = 'ntf_modular/icons/eris/golems.dmi'
	icon_state = "golem_iron"
	density = TRUE
	faction = "golem"
	attacktext = "bonks"
	attack_sound = 'sound/weapons/smash.ogg'
	speak_emote = list("rattles")
	emote_see = list("makes a deep rattling sound.")
	mob_size = MOB_SIZE_HUMAN
	wander = FALSE
	del_on_death = TRUE
	breaks_walls = TRUE
	obj_damage = 20
	turns_per_move = 5
	/// Ore it's made of
	var/ore_type

/mob/living/simple_animal/hostile/eris/golem/on_death()
	visible_message(span_danger("[src] shatters in a pile of rubble."))
	if(ore_type)
		for(var/i in 1 to rand(3, 6))
			new ore_type(loc)
	return ..()

// They come running when one of them finds someone
/mob/living/simple_animal/hostile/eris/golem/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(!target || had_target)
		return
	for(var/mob/living/simple_animal/hostile/eris/golem/ally in range(5, src))
		if(ally != src && !ally.target && ally.stat != DEAD)
			ally.toggle_ai(AI_ON)
			ally.GiveTarget(target)

/mob/living/simple_animal/hostile/eris/golem/coal
	name = "coal golem"
	desc = "A moving pile of rocks with coal clumps in it."
	icon_state = "golem_coal"
	maxHealth = 40
	health = 40
	move_to_delay = 5
	melee_damage_lower = 15
	melee_damage_upper = 25
	soft_armor = list(MELEE = 0, BULLET = 20, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/coal

/mob/living/simple_animal/hostile/eris/golem/iron
	name = "iron golem"
	desc = "A moving pile of rocks with iron specks in it."
	icon_state = "golem_iron"
	maxHealth = 60
	health = 60
	move_to_delay = 9
	melee_damage_lower = 5
	melee_damage_upper = 15
	soft_armor = list(MELEE = 0, BULLET = 30, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/iron

/mob/living/simple_animal/hostile/eris/golem/gold
	name = "gold golem"
	desc = "A moving pile of rocks with hyper-malleable gold flowing through its cracks."
	icon_state = "golem_gold"
	maxHealth = 60
	health = 60
	move_to_delay = 9
	melee_damage_lower = 5
	melee_damage_upper = 15
	soft_armor = list(MELEE = 0, BULLET = 30, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/gold

/mob/living/simple_animal/hostile/eris/golem/diamond
	name = "diamond golem"
	desc = "A moving pile of rocks covered in glistening diamonds."
	icon_state = "golem_diamond"
	maxHealth = 80
	health = 80
	move_to_delay = 9
	melee_damage_lower = 15
	melee_damage_upper = 25
	soft_armor = list(MELEE = 10, BULLET = 30, LASER = 20, ENERGY = 20, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/diamond

/datum/ammo/golem_silver
	name = "silver bolt"
	icon_state = "pulse1"
	ping = null
	damage = 10
	damage_type = BURN
	damage_falloff = 0
	armor_type = ENERGY
	max_range = 8

/datum/ammo/golem_silver/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(isliving(target_mob))
		var/mob/living/victim = target_mob
		victim.adjust_stagger(2 SECONDS)

/mob/living/simple_animal/hostile/eris/golem/silver
	name = "silver golem"
	desc = "A moving pile of rocks lined with menacing silver spikes."
	icon_state = "golem_silver"
	maxHealth = 20
	health = 20
	move_to_delay = 3
	melee_damage_lower = 25
	melee_damage_upper = 40
	soft_armor = list(MELEE = 0, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/silver
	ranged = TRUE
	ammotype = /datum/ammo/golem_silver
	projectilesound = 'sound/weapons/guns/fire/laser.ogg'

/mob/living/simple_animal/hostile/eris/golem/uranium
	name = "uranium golem"
	desc = "A moving pile of rocks with uranium branches growing of it."
	icon_state = "golem_uranium_idle"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#8AD55D"
	maxHealth = 40
	health = 40
	move_to_delay = 7
	melee_damage_lower = 5
	melee_damage_upper = 5
	retreat_distance = 3
	minimum_distance = 3
	soft_armor = list(MELEE = 0, BULLET = 20, LASER = 45, ENERGY = 45, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/uranium

// Heals every other golem nearby while there's a fight
/mob/living/simple_animal/hostile/eris/golem/uranium/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || !target)
		return
	for(var/mob/living/simple_animal/hostile/eris/golem/ally in range(7, src))
		if(ally != src && ally.health < ally.maxHealth)
			ally.heal_overall_damage(10, 10, updating_health = TRUE)

/mob/living/simple_animal/hostile/eris/golem/plasma
	name = "plasma golem"
	desc = "A moving pile of rocks with spikes of highly volatile phoron jutting out."
	icon_state = "golem_plasma"
	maxHealth = 20
	health = 20
	move_to_delay = 5
	melee_damage_lower = 5
	melee_damage_upper = 15
	soft_armor = list(MELEE = 0, BULLET = 10, LASER = 30, ENERGY = 30, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/phoron
	var/detonating = FALSE

// They detonate instead of hitting, or once they're worn down
/mob/living/simple_animal/hostile/eris/golem/plasma/AttackingTarget()
	detonate()

/mob/living/simple_animal/hostile/eris/golem/plasma/death(gibbing, deathmessage, silent)
	if(gibbing || detonating == 2)
		return ..()
	detonate()

/mob/living/simple_animal/hostile/eris/golem/plasma/proc/detonate()
	if(detonating)
		return
	detonating = TRUE
	toggle_ai(AI_OFF)
	walk(src, 0)
	anchored = TRUE
	icon_state = "golem_plasma_explosion"
	visible_message(span_danger("[src] starts glowing!"))
	addtimer(CALLBACK(src, PROC_REF(burst)), 2.5 SECONDS)

/mob/living/simple_animal/hostile/eris/golem/plasma/proc/burst()
	visible_message(span_danger("[src] explodes into a ball of burning phoron!"))
	flame_radius(2, loc)
	detonating = 2
	death()

/mob/living/simple_animal/hostile/eris/golem/platinum
	name = "platinum golem"
	desc = "A sleek-looking pile of rocks with platinum rings running through it."
	icon_state = "golem_platinum"
	maxHealth = 60
	health = 60
	move_to_delay = 9
	melee_damage_lower = 15
	melee_damage_upper = 25
	soft_armor = list(MELEE = 0, BULLET = 30, LASER = 20, ENERGY = 20, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/osmium // The nearest ore we have
	COOLDOWN_DECLARE(charge_cooldown)

/mob/living/simple_animal/hostile/eris/golem/platinum/handle_automated_action()
	. = ..()
	if(stat == DEAD || !target || !isturf(loc) || !COOLDOWN_FINISHED(src, charge_cooldown) || get_dist(src, target) > 5 || Adjacent(target))
		return
	COOLDOWN_START(src, charge_cooldown, 30 SECONDS)
	visible_message(span_danger("<b>[src]</b> stops and prepares to charge at [target]!"))
	addtimer(CALLBACK(src, PROC_REF(charge), get_turf(target)), 1.5 SECONDS)

/// Rams everything on the way to where the target stood
/mob/living/simple_animal/hostile/eris/golem/platinum/proc/charge(turf/goal)
	if(stat == DEAD || !isturf(loc) || !goal)
		return
	walk(src, 0)
	visible_message(span_danger("[src] [pick("launches itself", "charges", "rams")] forward!"))
	playsound(src, 'sound/effects/meteorimpact.ogg', 40, TRUE)
	for(var/turf/next AS in get_traversal_line(src, goal) - loc)
		if(next.density)
			return
		for(var/mob/living/victim in next)
			if(victim.faction == faction || victim.stat == DEAD)
				continue
			victim.apply_damage(50, BRUTE, blocked = MELEE, updating_health = TRUE)
			victim.Knockdown(1 SECONDS)
			victim.visible_message(span_danger("[src] [pick("crashes into", "smashes", "slams into")] [victim]!"))
		for(var/obj/obstacle in next)
			if(obstacle.density)
				obstacle.take_damage(50, BRUTE, MELEE)
				if(!QDELETED(obstacle) && obstacle.density)
					return
		forceMove(next)

/datum/ammo/golem_ansible
	name = "psychic beam"
	icon_state = "bluespace"
	ping = null
	damage = 15
	damage_type = BURN
	damage_falloff = 0
	armor_type = ENERGY
	max_range = 8

/mob/living/simple_animal/hostile/eris/golem/ansible
	name = "ansible golem"
	desc = "A moving pile of rocks dotted with ansible crystals, each bursting with energy."
	icon_state = "golem_ansible_idle"
	light_system = STATIC_LIGHT
	light_range = 3
	light_color = "#82C2D8"
	maxHealth = 20
	health = 20
	move_to_delay = 5
	melee_damage_lower = 5
	melee_damage_upper = 5
	soft_armor = list(MELEE = 0, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ranged = TRUE
	ammotype = /datum/ammo/golem_ansible
	projectilesound = 'sound/weapons/guns/fire/laser.ogg'
	retreat_distance = 4
	minimum_distance = 5
	COOLDOWN_DECLARE(teleport_cooldown)

// Focuses someone and drops them next to another golem
/mob/living/simple_animal/hostile/eris/golem/ansible/handle_automated_action()
	. = ..()
	if(stat == DEAD || !isliving(target) || !COOLDOWN_FINISHED(src, teleport_cooldown))
		return
	var/list/allies = list()
	for(var/mob/living/simple_animal/hostile/eris/golem/ally in range(7, src))
		if(ally != src && ally.stat != DEAD)
			allies += ally
	if(!length(allies))
		return
	COOLDOWN_START(src, teleport_cooldown, 1 MINUTES)
	var/mob/living/victim = target
	flick_overlay_view(image('ntf_modular/icons/eris/golems.dmi', victim, "ansible_focus", ABOVE_MOB_LAYER), victim, 5.4 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(teleport_victim), victim, pick(allies)), 5.4 SECONDS)

/mob/living/simple_animal/hostile/eris/golem/ansible/proc/teleport_victim(mob/living/victim, mob/living/ally)
	if(stat == DEAD || QDELETED(victim) || QDELETED(ally) || victim.z != z || get_dist(src, victim) > 10 || !isturf(victim.loc) || victim.anchored)
		return
	do_sparks(3, FALSE, victim)
	victim.forceMove(get_turf(ally))
	do_sparks(3, FALSE, victim)
