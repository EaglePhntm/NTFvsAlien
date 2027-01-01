/**
 * Roaches from CEV-Eris, plus the extra breeds Sojourn added.
 * Original: code/modules/mob/living/carbon/superior_animal/roach/ in both (AGPL v3).
 */

/// Breeds a grown roachling or a stirred burrow turns up, by weight. From Eris's rarity values.
GLOBAL_LIST_INIT(roach_breeds, list(
	/mob/living/simple_animal/hostile/eris/roach = 200,
	/mob/living/simple_animal/hostile/eris/roach/roachling = 100,
	/mob/living/simple_animal/hostile/eris/roach/hunter = 90,
	/mob/living/simple_animal/hostile/eris/roach/tank = 90,
	/mob/living/simple_animal/hostile/eris/roach/support = 89,
	/mob/living/simple_animal/hostile/eris/roach/toxic = 44,
	/mob/living/simple_animal/hostile/eris/roach/nanite = 44,
	/mob/living/simple_animal/hostile/eris/roach/glowing = 40,
	/mob/living/simple_animal/hostile/eris/roach/nitro = 40,
	/mob/living/simple_animal/hostile/eris/roach/fat = 30,
	/mob/living/simple_animal/hostile/eris/roach/plasma = 20,
	/mob/living/simple_animal/hostile/eris/roach/emp = 15,
	/mob/living/simple_animal/hostile/eris/roach/bluespace = 15,
	/mob/living/simple_animal/hostile/eris/roach/tazntz = 10,
	/mob/living/simple_animal/hostile/eris/roach/fuhrer = 11,
))

/mob/living/simple_animal/hostile/eris/roach
	name = "Kampfer Roach"
	desc = "A monstrous, dog-sized cockroach. These huge mutants can be everywhere where humans are, on ships, planets and stations."
	icon_state = "roach"
	icon_dead = "roach_dead"
	density = FALSE //Swarming roaches!
	attack_sound = 'ntf_modular/sound/eris/insect_battle_bite.ogg'
	attacktext = "bites"
	emote_see = list("chirps loudly.", "cleans its whiskers with forelegs.")
	turns_per_move = 4
	maxHealth = 10
	health = 10
	faction = "roach"
	meat_type = /obj/item/reagent_containers/food/snacks/meat/roachmeat
	meat_amount = 2
	/// Chance that a bite trips someone up
	var/knockdown_odds = 5
	/// Times healing vapors can bring it back
	var/blattedin_revives_left = 1
	/// Chance to lay an egg once it has eaten
	var/probability_egg_laying = 25
	/// Seconds a meal takes
	var/eating_time = 15 SECONDS
	/// The body it's on its way to
	var/datum/weakref/eat_target
	/// Runs until it gives up on getting there
	COOLDOWN_DECLARE(meal_patience)
	var/eating = FALSE
	/// Blattedin ready to be let out as a cloud, how much it gains every tick and how far it spreads
	var/gas_sac = 0
	var/gas_gain = 0
	var/gas_range = 1

/mob/living/simple_animal/hostile/eris/roach/Initialize(mapload)
	. = ..()
	pixel_x = initial(pixel_x) + rand(-6, 6)
	pixel_y = initial(pixel_y) + rand(-6, 6)
	if(!mapload)
		find_overseer()

/mob/living/simple_animal/hostile/eris/roach/Destroy()
	eat_target = null
	overseer?.remove_member(src)
	return ..()

/mob/living/simple_animal/hostile/eris/roach/on_bite(mob/living/victim)
	. = ..()
	if(prob(knockdown_odds) && !isxeno(victim))
		victim.Knockdown(1 SECONDS)
		victim.visible_message(span_danger("[src] knocks down [victim]!"))

// When roaches die near a leader, the leader may call for reinforcements
/mob/living/simple_animal/hostile/eris/roach/on_death()
	eat_target = null
	overseer?.remove_member(src)
	for(var/mob/living/simple_animal/hostile/eris/roach/fuhrer/leader in range(8, src))
		if(leader != src && leader.stat != DEAD)
			leader.distress_call()
	return ..()

// Hurting one wakes the whole swarm
/mob/living/simple_animal/hostile/eris/roach/on_hurt(amount)
	. = ..()
	overseer?.awaken()

/// Healing vapors mend roaches, and sometimes bring them back
/mob/living/simple_animal/hostile/eris/roach/proc/breathe_blattedin()
	if(stat != DEAD)
		heal_overall_damage(5, 5, updating_health = TRUE)
		return
	if(blattedin_revives_left <= 0 || !prob(70))
		return
	blattedin_revives_left--
	revive()
	visible_message("<b>[src]</b> twitches as it comes back to life!")
	toggle_ai(AI_ON)

/mob/living/simple_animal/hostile/eris/roach/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD)
		return
	if(!target && prob(25))
		find_overseer()
	if(!gas_gain)
		return
	gas_sac = min(gas_sac + gas_gain, 40)
	if(target && prob(7))
		gas_attack()

/mob/living/simple_animal/hostile/eris/roach/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(gas_gain && target && !had_target && gas_attack())
		visible_message(span_danger("[src] charges at [target] in clouds of poison!"))

/// Lets out a cloud that poisons people and mends roaches
/mob/living/simple_animal/hostile/eris/roach/proc/gas_attack()
	if(gas_sac < 20 || stat == DEAD || !isturf(loc))
		return FALSE
	visible_message(span_danger("[src] secretes strange vapors!"))
	var/datum/reagents/vapors = new(100)
	vapors.my_atom = WEAKREF(src)
	vapors.add_reagent(/datum/reagent/toxin/blattedin, gas_sac)
	var/datum/effect_system/smoke_spread/chem/cloud = new
	cloud.set_up(vapors, gas_range, loc, 4, TRUE)
	cloud.start()
	gas_sac = 0
	for(var/mob/living/simple_animal/hostile/eris/roach/brother in range(gas_range + 1, src))
		brother.breathe_blattedin()
	return TRUE

// They look for something dead to eat while nobody's around to bite
/mob/living/simple_animal/hostile/eris/roach/handle_automated_movement()
	if(eating)
		return
	if(target || !isturf(loc))
		return ..()
	var/mob/living/body = eat_target?.resolve()
	if(eat_target && (!body || get_dist(src, body) > 8 || (COOLDOWN_FINISHED(src, meal_patience) && !Adjacent(body))))
		eat_target = null
		stop_automated_movement = FALSE
	if(!eat_target)
		if(prob(20))
			body = find_carrion(5)
			eat_target = body && WEAKREF(body)
			COOLDOWN_START(src, meal_patience, 10 SECONDS)
		return ..()
	if(!Adjacent(body))
		stop_automated_movement = TRUE
		Goto(body, move_to_delay, 1)
		return
	INVOKE_ASYNC(src, PROC_REF(eat_body), body)

/mob/living/simple_animal/hostile/eris/roach/proc/eat_body(mob/living/body)
	eating = TRUE
	stop_walking()
	visible_message(span_notice("[src] starts to eat [body]."))
	sleep(eating_time)
	eating = FALSE
	stop_automated_movement = FALSE
	eat_target = null
	if(QDELETED(src) || stat == DEAD || target || QDELETED(body) || !Adjacent(body))
		return
	fed++
	on_eaten(body)
	body.gib()
	if(prob(probability_egg_laying) && can_breed())
		visible_message(span_notice("[src] lays an egg."))
		new /obj/structure/roach_egg(loc)
		fed--

/mob/living/simple_animal/hostile/eris/roach/proc/on_eaten(mob/living/body)
	return

/obj/structure/roach_egg
	name = "roach egg"
	desc = "A cockroach egg. It seems to pulse slightly with an inner life."
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "roach_egg"
	density = FALSE
	anchored = TRUE
	max_integrity = 5

/obj/structure/roach_egg/Initialize(mapload)
	. = ..()
	pixel_x = rand(-8, 8)
	pixel_y = rand(-8, 8)
	addtimer(CALLBACK(src, PROC_REF(hatch)), rand(2 MINUTES, 4 MINUTES))

/obj/structure/roach_egg/proc/hatch()
	new /mob/living/simple_animal/hostile/eris/roach/roachling(loc)
	qdel(src)

/obj/structure/roach_egg/attack_animal(mob/living/simple_animal/M)
	if(M.faction == "roach")
		return
	return ..()

/mob/living/simple_animal/hostile/eris/roach/roachling
	name = "Roachling"
	desc = "A tiny cockroach. It never stays still for long."
	icon_state = "roachling"
	icon_dead = "roachling_dead"
	turns_per_move = 3
	move_to_delay = 3
	melee_damage_lower = 1
	melee_damage_upper = 3
	meat_amount = 1
	probability_egg_laying = 0
	var/amount_grown = 0
	/// Has eaten a leader
	var/big_boss = FALSE

/mob/living/simple_animal/hostile/eris/roach/roachling/on_eaten(mob/living/body)
	if(istype(body, /mob/living/simple_animal/hostile/eris/roach/fuhrer))
		big_boss = TRUE

/mob/living/simple_animal/hostile/eris/roach/roachling/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || client || !isturf(loc))
		return
	amount_grown += rand(0, 2)
	if(amount_grown < 100)
		return
	var/adult_type = pickweight(GLOB.roach_breeds - type)
	if(fed > 0)
		adult_type = (big_boss && prob(fed)) ? /mob/living/simple_animal/hostile/eris/roach/kaiser : /mob/living/simple_animal/hostile/eris/roach/fuhrer
	new adult_type(loc)
	qdel(src)

/mob/living/simple_animal/hostile/eris/roach/hunter
	name = "Jager Roach"
	desc = "A monstrous, dog-sized cockroach. This one has bigger claws."
	icon_state = "jager"
	icon_dead = "jager_dead"
	maxHealth = 25
	health = 25
	move_to_delay = 2.5
	meat_amount = 3

/mob/living/simple_animal/hostile/eris/roach/tank
	name = "Panzer Roach"
	desc = "A monstrous, dog-sized cockroach. This one looks more robust than others."
	icon_state = "panzer"
	icon_dead = "panzer_dead"
	maxHealth = 45
	health = 45
	move_to_delay = 6
	melee_damage_lower = 7
	melee_damage_upper = 16
	meat_amount = 3
	soft_armor = list(MELEE = 10, BULLET = 10, LASER = 5, ENERGY = 5, BOMB = 25, BIO = 25, FIRE = 0, ACID = 25)

/mob/living/simple_animal/hostile/eris/roach/fat
	name = "Obese Kampfer Roach"
	desc = "A monstrous, dog-sized cockroach. Seems to have realized snacks are edible too."
	maxHealth = 15
	health = 15
	eating_time = 2 MINUTES
	probability_egg_laying = 80

// ***************************************
// *********** Seuche, the healer
// ***************************************
/mob/living/simple_animal/hostile/eris/roach/support
	name = "Seuche Roach"
	desc = "A monstrous, dog-sized cockroach. This one smells like hell and secretes strange vapors."
	icon_state = "seuche"
	icon_dead = "seuche_dead"
	turns_per_move = 6
	maxHealth = 20
	health = 20
	melee_damage_lower = 2
	melee_damage_upper = 4
	meat_amount = 3
	gas_gain = 1

// ***************************************
// *********** Gestrahlte and its bile
// ***************************************
/datum/ammo/roach_spit
	name = "glowing bile"
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "goo_proj"
	ping = null
	damage = 15
	damage_type = TOX
	damage_falloff = 0
	armor_type = BIO
	shell_speed = 1
	max_range = 8
	accuracy = 10
	bullet_color = COLOR_LIME

/datum/ammo/roach_spit/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(isliving(target_mob))
		var/mob/living/victim = target_mob
		victim.apply_damage(rand(3, 7), TOX, blocked = BIO, updating_health = TRUE)

/mob/living/simple_animal/hostile/eris/roach/toxic
	name = "Gestrahlte Roach"
	desc = "A hulking beast of green, congealed waste. It has an enlarged salivatory gland for lobbing projectiles."
	icon_state = "radioactiveroach"
	icon_dead = "radioactiveroach_dead"
	turns_per_move = 1
	maxHealth = 40
	health = 40
	melee_damage_lower = 5
	melee_damage_upper = 9
	meat_amount = 3
	ranged = TRUE
	ranged_message = "spits glowing bile"
	ammotype = /datum/ammo/roach_spit
	projectilesound = 'sound/voice/alien/spitacid.ogg'
	check_friendly_fire = TRUE
	retreat_distance = 2
	minimum_distance = 3

/mob/living/simple_animal/hostile/eris/roach/toxic/on_bite(mob/living/victim)
	. = ..()
	if(prob(25))
		glob_bile(victim)

/// Smears bile over someone
/mob/living/simple_animal/hostile/eris/roach/proc/glob_bile(mob/living/victim)
	victim.apply_damage(rand(melee_damage_lower, melee_damage_upper), TOX, blocked = BIO, updating_health = TRUE)
	playsound(src, 'ntf_modular/sound/eris/insect_battle_screeching.ogg', 30, TRUE, -3)
	victim.visible_message(span_danger("[src] globs up some glowing bile all over [victim]!"))

// ***************************************
// *********** Kraftwerk and its swarm
// ***************************************
/mob/living/simple_animal/hostile/eris/roach/nanite
	name = "Kraftwerk Roach"
	desc = "A deformed mess of a roach that is covered in metallic outcrops and formations. It seems to have a production center on its thorax."
	icon_state = "naniteroach"
	icon_dead = "naniteroach_dead"
	turns_per_move = 1
	maxHealth = 30
	health = 30
	melee_damage_lower = 2
	melee_damage_upper = 4
	meat_amount = 3
	soft_armor = list(MELEE = 5, BULLET = 5, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 25, FIRE = 0, ACID = 0)
	var/list/nanite_swarms = list()
	var/max_swarms = 5

/mob/living/simple_animal/hostile/eris/roach/nanite/on_bite(mob/living/victim)
	. = ..()
	if(!prob(25) || length(nanite_swarms) >= max_swarms)
		return
	playsound(src, 'sound/machines/twobeep.ogg', 30, TRUE, -3)
	say("10101010011100010101")
	new /mob/living/simple_animal/hostile/eris/naniteswarm(loc, src)

/mob/living/simple_animal/hostile/eris/roach/nanite/on_death()
	kill_swarms()
	return ..()

/mob/living/simple_animal/hostile/eris/roach/nanite/Destroy()
	kill_swarms()
	return ..()

/mob/living/simple_animal/hostile/eris/roach/nanite/proc/kill_swarms()
	for(var/mob/living/simple_animal/hostile/eris/naniteswarm/swarm AS in nanite_swarms.Copy())
		if(!QDELETED(swarm))
			swarm.death()
	nanite_swarms.Cut()

/mob/living/simple_animal/hostile/eris/naniteswarm
	name = "nanite infested miniroach cluster"
	desc = "A swarm of disgusting locusts infested with nanomachines."
	icon_state = "naniteswarm"
	density = FALSE
	maxHealth = 10
	health = 10
	melee_damage_lower = 2
	melee_damage_upper = 4
	attacktext = "cuts"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	faction = "roach"
	del_on_death = TRUE
	var/mob/living/simple_animal/hostile/eris/roach/nanite/parent

/mob/living/simple_animal/hostile/eris/naniteswarm/Initialize(mapload, new_parent)
	. = ..()
	parent = new_parent
	parent?.nanite_swarms += src

/mob/living/simple_animal/hostile/eris/naniteswarm/Destroy()
	parent?.nanite_swarms -= src
	parent = null
	return ..()

/mob/living/simple_animal/hostile/eris/naniteswarm/on_death()
	new /obj/effect/decal/cleanable/blood/oil(loc)
	return ..()

// ***************************************
// *********** Unbekannt
// ***************************************
/mob/living/simple_animal/hostile/eris/roach/bluespace
	name = "Unbekannt Roach"
	desc = "This shimmering insectoid-like creature greatly resembles a giant cockroach. It flickers in and out of reality, as if it didn't really belong here."
	icon_state = "bluespaceroach"
	icon_dead = "bluespaceroach_dead"
	maxHealth = 25
	health = 25
	melee_damage_lower = 4
	melee_damage_upper = 11
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 15, ENERGY = 15, BOMB = 0, BIO = 25, FIRE = 0, ACID = 0)
	/// Chance to blink onto its target, or out of the way of an attack
	var/chance_teleport = 25

/mob/living/simple_animal/hostile/eris/roach/bluespace/handle_automated_action()
	. = ..()
	if(stat == DEAD || AIStatus != AI_ON || !isturf(loc))
		return
	if(target && !Adjacent(target) && prob(chance_teleport))
		blink_near(get_turf(target), 1)
	else if(!target && prob(10))
		blink_near(loc, 7)

/// Jumps to a free floor tile near the given one
/mob/living/simple_animal/hostile/eris/roach/bluespace/proc/blink_near(turf/centre, distance)
	var/list/options = list()
	for(var/turf/open/option in orange(distance, centre))
		if(!isspaceturf(option) && !is_blocked_turf(option))
			options += option
	if(!length(options))
		return FALSE
	playsound(src, 'ntf_modular/sound/eris/insect_battle_screeching.ogg', 30, TRUE, -3)
	do_sparks(3, FALSE, src)
	forceMove(pick(options))
	do_sparks(3, FALSE, src)
	return TRUE

/mob/living/simple_animal/hostile/eris/roach/bluespace/proc/try_dodge()
	return stat != DEAD && isturf(loc) && prob(chance_teleport) && blink_near(get_turf(target || src), 2)

/mob/living/simple_animal/hostile/eris/roach/bluespace/attackby(obj/item/attacking_item, mob/living/user, params)
	if(try_dodge())
		return TRUE
	return ..()

/mob/living/simple_animal/hostile/eris/roach/bluespace/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(try_dodge())
		return FALSE
	return ..()

/mob/living/simple_animal/hostile/eris/roach/bluespace/bullet_act(atom/movable/projectile/proj)
	if(try_dodge())
		return FALSE
	return ..()

// ***************************************
// *********** Breeds that go off
// ***************************************
/mob/living/simple_animal/hostile/eris/roach/nitro
	name = "Benzin Roach"
	desc = "A monstrous, dog-sized cockroach. This one smells like welding fuel. Likely to explode when shot!"
	icon_state = "boomroach"
	icon_dead = "boomroach_dead"
	maxHealth = 25
	health = 25
	melee_damage_lower = 1
	melee_damage_upper = 3
	var/exploding = FALSE

/mob/living/simple_animal/hostile/eris/roach/nitro/bullet_act(atom/movable/projectile/proj)
	. = ..()
	if(!exploding && prob(80))
		blow_up()

/mob/living/simple_animal/hostile/eris/roach/nitro/fire_act(burn_level)
	. = ..()
	if(!exploding)
		blow_up()

/mob/living/simple_animal/hostile/eris/roach/nitro/proc/blow_up()
	exploding = TRUE
	visible_message(span_danger("[src] blows up!"))
	explosion(loc, 0, 0, 1, 2, flame_range = 1, adminlog = FALSE)
	if(!QDELETED(src))
		gib()

/mob/living/simple_animal/hostile/eris/roach/plasma
	name = "Brennbar Roach"
	desc = "An abomination of an insect, made by infusing Plasma Spider genes with a Gluhend Roach. It likes to explode when hit."
	icon_state = "plasmaroach"
	icon_dead = "plasmaroach_dead"
	turns_per_move = 10
	maxHealth = 15
	health = 15
	melee_damage_lower = 3
	melee_damage_upper = 5
	move_to_delay = 4

/mob/living/simple_animal/hostile/eris/roach/plasma/on_bite(mob/living/victim)
	. = ..()
	explosion(loc, 0, 0, 1, 2, adminlog = FALSE)
	if(!QDELETED(src))
		gib()

/mob/living/simple_animal/hostile/eris/roach/emp
	name = "Elektromagnetisch Roach"
	desc = "A monstrous, dog-sized cockroach. This blue glowing one looks like it's pulsing with energy."
	icon_state = "elektromagnetisch"
	icon_dead = "elektromagnetisch_dead"
	turns_per_move = 2
	maxHealth = 75
	health = 75
	move_to_delay = 7
	melee_damage_lower = 12
	melee_damage_upper = 15
	knockdown_odds = 1

/mob/living/simple_animal/hostile/eris/roach/emp/on_bite(mob/living/victim)
	. = ..()
	if(prob(5))
		empulse(loc, 0, 0, 1, 3)

/mob/living/simple_animal/hostile/eris/roach/emp/on_death()
	visible_message(span_danger("[src] pulses violently as it dies!"))
	empulse(loc, 0, 0, 1, 3)
	return ..()

/mob/living/simple_animal/hostile/eris/roach/glowing
	name = "Gluhend Roach"
	desc = "A huge dog-sized roach that has evolved to produce small amounts of uranium in its gland, becoming stronger and glowing sickly green."
	icon_state = "glowingroach"
	icon_dead = "glowingroach_dead"
	light_system = STATIC_LIGHT
	light_range = 2
	light_color = COLOR_GREEN
	turns_per_move = 1
	maxHealth = 40
	health = 40
	melee_damage_lower = 5
	melee_damage_upper = 7
	knockdown_odds = 3

/mob/living/simple_animal/hostile/eris/roach/glowing/on_bite(mob/living/victim)
	. = ..()
	if(prob(25))
		victim.apply_damage(rand(melee_damage_lower, melee_damage_upper) + 5, BURN, blocked = BIO, updating_health = TRUE)
		playsound(src, 'ntf_modular/sound/eris/insect_battle_screeching.ogg', 30, TRUE, -3)
		victim.visible_message(span_danger("[src] pinches hard, chemically burning [victim]!"))
	if(prob(5) && victim.flash_act())
		victim.visible_message(span_danger("[src] flashes a bright green, blinding [victim]!"))

/mob/living/simple_animal/hostile/eris/roach/tazntz
	name = "Tazntz Roach"
	desc = "A mass of twitching and squirming limbs, the seemingly apparent abomination of a frog and roach melded together. It seems to despise all life, even its own."
	icon_state = "tzantz"
	icon_dead = "tzantz_dead"
	density = TRUE
	maxHealth = 100
	health = 100
	move_to_delay = 4
	melee_damage_lower = 8
	melee_damage_upper = 12
	knockdown_odds = 1

// ***************************************
// *********** Leaders
// ***************************************
/mob/living/simple_animal/hostile/eris/roach/fuhrer
	name = "Fuhrer Roach"
	desc = "A glorious leader of cockroaches."
	icon_state = "fuhrer"
	icon_dead = "fuhrer_dead"
	maxHealth = 150
	health = 150
	melee_damage_lower = 8
	melee_damage_upper = 16
	move_to_delay = 7
	meat_amount = 6
	mob_size = MOB_SIZE_HUMAN
	blattedin_revives_left = 0 //He only lives once, cuz he's huge
	soft_armor = list(MELEE = 10, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 0, BIO = 25, FIRE = 0, ACID = 0)
	var/distress_level = 0
	/// Each one can only call for help once in its life, and for a retreat once too
	var/distress_calls = 1
	var/retreat_calls = 1

/mob/living/simple_animal/hostile/eris/roach/fuhrer/on_hurt(amount)
	. = ..()
	check_casualty()
	distress_call()

/// Every hurt taken and every roach lost nearby makes a call more likely
/mob/living/simple_animal/hostile/eris/roach/fuhrer/proc/distress_call()
	if(!distress_calls && !retreat_calls)
		return
	distress_level++
	for(var/mob/living/watcher in viewers(world.view, src))
		if(watcher.stat != DEAD && watcher.client)
			distress_level += 2
			break
	if(distress_level <= 0 || !prob(distress_level))
		return
	distress_level = -30
	if(distress_calls)
		distress_calls--
		stir_burrows()
		return
	retreat_calls--
	playsound(loc, 'ntf_modular/sound/eris/hiss6.ogg', 100, TRUE)
	visible_message(span_danger("[src] emits a haunting scream as it turns to flee, taking the nearby horde with it..."))
	for(var/obj/structure/roach_burrow/burrow in range(20, src))
		burrow.evacuate()

/// Wakes every burrow in a wide area. Makes one if there are none, the horde has to come from somewhere.
/mob/living/simple_animal/hostile/eris/roach/proc/stir_burrows()
	playsound(loc, 'ntf_modular/sound/eris/shriek1.ogg', 100, TRUE)
	visible_message(span_danger("[src] emits a horrifying wail as nearby burrows stir to life!"))
	var/found = FALSE
	for(var/obj/structure/roach_burrow/burrow in range(20, src))
		found = TRUE
		burrow.distress(src)
	if(found || !isfloorturf(loc))
		return
	var/obj/structure/roach_burrow/fresh = new(loc)
	fresh.distress(src)

/mob/living/simple_animal/hostile/eris/roach/kaiser
	name = "Kaiser Roach"
	desc = "A glorious emperor of roaches."
	icon = 'ntf_modular/icons/eris/bosses.dmi'
	icon_state = "kaiser_roach"
	icon_dead = "kaiser_roach_dead"
	pixel_x = -16
	pixel_y = -16
	density = TRUE
	turns_per_move = 6
	maxHealth = 1500
	health = 1500
	melee_damage_lower = 13
	melee_damage_upper = 23
	obj_damage = 60
	move_to_delay = 8
	mob_size = MOB_SIZE_BIG
	status_flags = NONE
	meat_amount = 15
	blattedin_revives_left = 0
	ranged = TRUE // RUN, COWARD!
	ranged_message = "spits glowing bile"
	ammotype = /datum/ammo/roach_spit
	projectilesound = 'sound/voice/alien/spitacid.ogg'
	soft_armor = list(MELEE = 10, BULLET = 10, LASER = 15, ENERGY = 15, BOMB = 0, BIO = 25, FIRE = 0, ACID = 0)
	/// Share of its health left at which it calls for the horde next
	var/list/call_markers = list(1, 2 / 3, 1 / 3)
	gas_gain = 2
	gas_range = 2

/mob/living/simple_animal/hostile/eris/roach/kaiser/Initialize(mapload)
	. = ..()
	pixel_x = initial(pixel_x)
	pixel_y = initial(pixel_y)

/mob/living/simple_animal/hostile/eris/roach/kaiser/on_bite(mob/living/victim)
	. = ..()
	if(prob(10))
		glob_bile(victim)

/mob/living/simple_animal/hostile/eris/roach/kaiser/on_hurt(amount)
	. = ..()
	check_casualty()
	if(!length(call_markers) || health > maxHealth * call_markers[1])
		return
	call_markers.Cut(1, 2)
	stir_burrows()

// ***************************************
// *********** Burrows
// ***************************************
/**
 * Where the horde comes from. Looks like cracks in the floor until something stirs it.
 * Original: code/game/objects/structures/burrows.dm in CEV-Eris (AGPL v3). Theirs link up into a tunnel network,
 * ours just send out roaches, since we have no maintenance tunnels to link.
 */
/obj/structure/roach_burrow
	name = "cracks"
	desc = "Cracks on the tile."
	icon = 'ntf_modular/icons/eris/burrows.dmi'
	icon_state = "cracks"
	density = FALSE
	anchored = TRUE
	layer = LOW_OBJ_LAYER
	resistance_flags = UNACIDABLE
	max_integrity = 200
	/// Roaches still inside
	var/population = 0
	/// Time between two calls it answers
	COOLDOWN_DECLARE(distress_cooldown)

/obj/structure/roach_burrow/Initialize(mapload)
	. = ..()
	population = rand(4, 9)

/obj/structure/roach_burrow/examine(mob/user)
	. = ..()
	if(icon_state == "hole")
		. += span_notice("It could be collapsed with a shovel.")

/// Turns the cracks into an open hole
/obj/structure/roach_burrow/proc/break_open()
	if(icon_state == "hole")
		return
	icon_state = "hole"
	name = "burrow"
	desc = "Some sort of hole that leads inside a wall. It's full of hardened resin and secretions. Collapsing this would require some heavy digging tools."
	visible_message(span_danger("The ground cracks open!"))
	playsound(src, 'sound/effects/meteorimpact.ogg', 50, TRUE)

/// Sends out reinforcements a moment after a leader calls
/obj/structure/roach_burrow/proc/distress(mob/living/caller)
	if(!COOLDOWN_FINISHED(src, distress_cooldown))
		return
	COOLDOWN_START(src, distress_cooldown, 1 MINUTES)
	addtimer(CALLBACK(src, PROC_REF(send_out), rand(2, 4)), rand(2, 5) SECONDS)

/obj/structure/roach_burrow/proc/send_out(amount)
	break_open()
	for(var/i in 1 to amount)
		if(population <= 0 || length(GLOB.eris_wildlife) >= WILDLIFE_BREEDING_LIMIT)
			return
		population--
		var/roach_type = pickweight(GLOB.roach_breeds - /mob/living/simple_animal/hostile/eris/roach/fuhrer)
		var/mob/living/newcomer = new roach_type(loc)
		step_rand(newcomer)

/// Nearby roaches flee into it
/obj/structure/roach_burrow/proc/evacuate()
	break_open()
	for(var/mob/living/simple_animal/hostile/eris/roach/brother in range(4, src))
		if(brother.stat == DEAD || brother.client || istype(brother, /mob/living/simple_animal/hostile/eris/roach/kaiser))
			continue
		population++
		visible_message(span_notice("[brother] scuttles into [src]."))
		qdel(brother)

/obj/structure/roach_burrow/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!istype(attacking_item, /obj/item/tool/shovel))
		return ..()
	balloon_alert(user, "collapsing...")
	playsound(src, 'sound/weapons/shovel.ogg', 40, TRUE)
	if(!do_after(user, 6 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	balloon_alert(user, "collapsed")
	qdel(src)

/obj/structure/roach_burrow/attack_animal(mob/living/simple_animal/M)
	if(M.faction == "roach")
		return
	return ..()
