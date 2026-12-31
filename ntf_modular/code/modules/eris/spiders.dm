/**
 * Giant spiders from Sojourn, built on CEV-Eris's three.
 * Original: code/modules/mob/living/carbon/superior_animal/giant_spider/ in both (AGPL v3).
 * Health already has Sojourn's halving for spiders applied. Not ported: eggs injected into limbs, since our limbs can't hold them.
 */
/// Breeds a spiderling grows into, by weight
GLOBAL_LIST_INIT(spider_breeds, list(
	/mob/living/simple_animal/hostile/eris/spider = 20,
	/mob/living/simple_animal/hostile/eris/spider/hunter = 20,
	/mob/living/simple_animal/hostile/eris/spider/nurse = 12,
	/mob/living/simple_animal/hostile/eris/spider/nurse/orb_weaver = 6,
	/mob/living/simple_animal/hostile/eris/spider/nurse/recluse = 6,
	/mob/living/simple_animal/hostile/eris/spider/nurse/midwife = 3,
	/mob/living/simple_animal/hostile/eris/spider/nurse/carrier = 3,
	/mob/living/simple_animal/hostile/eris/spider/nurse/cave = 3,
	/mob/living/simple_animal/hostile/eris/spider/hunter/viper = 4,
	/mob/living/simple_animal/hostile/eris/spider/hunter/pepper = 4,
	/mob/living/simple_animal/hostile/eris/spider/hunter/shocker = 4,
	/mob/living/simple_animal/hostile/eris/spider/hunter/cloaker = 4,
	/mob/living/simple_animal/hostile/eris/spider/plasma = 3,
	/mob/living/simple_animal/hostile/eris/spider/fortress = 4,
	/mob/living/simple_animal/hostile/eris/spider/fortress/burrowing = 2,
	/mob/living/simple_animal/hostile/eris/spider/fortress/pit = 2,
	/mob/living/simple_animal/hostile/eris/spider/fortress/ogre = 1,
))

/mob/living/simple_animal/hostile/eris/spider
	name = "guardian spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has deep red eyes."
	icon = 'ntf_modular/icons/eris/spiders.dmi'
	icon_state = "guard"
	icon_dead = "guard_dead"
	faction = "spiders"
	attacktext = "bites"
	attack_sound = 'ntf_modular/sound/eris/spiderlunge.ogg'
	speak_emote = list("chitters")
	emote_see = list("chitters.", "rubs its legs.")
	turns_per_move = 5
	maxHealth = 50
	health = 50
	move_to_delay = 4.5
	mob_size = MOB_SIZE_HUMAN
	melee_damage_lower = 12
	melee_damage_upper = 17
	poison_type = /datum/reagent/toxin/pararein
	poison_per_bite = 2
	meat_type = /obj/item/reagent_containers/food/snacks/meat/spidermeat
	meat_amount = 3

/mob/living/simple_animal/hostile/eris/spider/hunter
	name = "hunter spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has sparkling purple eyes."
	icon_state = "hunter"
	icon_dead = "hunter_dead"
	move_to_delay = 3 // Eris's, Sojourn's hunters are too slow to hunt
	maxHealth = 35
	health = 35
	melee_damage_lower = 10
	melee_damage_upper = 20
	poison_per_bite = 4

/mob/living/simple_animal/hostile/eris/spider/hunter/viper
	name = "viper spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has sparkling purple eyes and a large red splotch on its abdomen."
	icon_state = "viper"
	icon_dead = "viper_dead"
	maxHealth = 50
	health = 50
	melee_damage_lower = 20
	melee_damage_upper = 25

/mob/living/simple_animal/hostile/eris/spider/hunter/cloaker
	name = "cloaker spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has a weaker chameleonic chitin that makes it hard to see."
	alpha = 60

/mob/living/simple_animal/hostile/eris/spider/hunter/cloaker/on_death()
	alpha = 255
	return ..()

/mob/living/simple_animal/hostile/eris/spider/hunter/pepper
	name = "pepper spider"
	desc = "Furry and black, it makes you shudder to look at it. This one is blood red and pulsating with sacks of irritant gas."
	icon_state = "pepper"
	icon_dead = "pepper_dead"
	poison_type = /datum/reagent/consumable/capsaicin

/mob/living/simple_animal/hostile/eris/spider/hunter/shocker
	name = "shock rock spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has yellowed metallic chitin that crackles with electricity."
	icon_state = "spark"
	icon_dead = "spark_dead"

/mob/living/simple_animal/hostile/eris/spider/hunter/shocker/on_bite(mob/living/victim)
	. = ..()
	if(prob(25))
		do_sparks(3, FALSE, src)
		victim.apply_damage(10, BURN, blocked = ENERGY, updating_health = TRUE)
		victim.visible_message(span_danger("[src] shocks [victim]!"))

/mob/living/simple_animal/hostile/eris/spider/plasma
	name = "plasma spider"
	desc = "Furry and black, it makes you shudder to look at it. This one is infused with phoron and has mutated spikes protruding from its chitin."
	icon_state = "phoron"
	icon_dead = "phoron_dead"
	maxHealth = 15
	health = 15
	move_to_delay = 4
	melee_damage_lower = 5
	melee_damage_upper = 10
	poison_type = /datum/reagent/toxin/phoron

// ***************************************
// *********** Fortress spiders
// ***************************************
/mob/living/simple_animal/hostile/eris/spider/fortress
	name = "fortress spider"
	desc = "Furry and black, it makes you shudder to look at it. This one is an absolute unit of chitin, armor, and chittering horror."
	icon_state = "tarantula"
	icon_dead = "tarantula_dead"
	maxHealth = 55
	health = 55
	melee_damage_lower = 20
	melee_damage_upper = 25
	soft_armor = list(MELEE = 20, BULLET = 20, LASER = 10, ENERGY = 10, BOMB = 25, BIO = 10, FIRE = 0, ACID = 10)

/mob/living/simple_animal/hostile/eris/spider/fortress/burrowing
	name = "trapdoor spider"
	desc = "Furry and brown, it makes you shudder to look at it. Tough, durable, and strong. Unlike the usual strong-bodied spiders, this one carries sleep toxin in its deadly fangs."
	icon_state = "burrowing"
	icon_dead = "burrowing_dead"
	maxHealth = 45
	health = 45
	poison_type = /datum/reagent/toxin/sleeptoxin

/mob/living/simple_animal/hostile/eris/spider/fortress/pit
	name = "pit snapper spider"
	desc = "Furry and orange, it makes you shudder to look at it. Normally it lacks in toxins but makes up for in its immense bone-snapping mandibles."
	icon_state = "pit"
	icon_dead = "pit_dead"
	melee_damage_lower = 35
	melee_damage_upper = 40
	poison_per_bite = 0

/mob/living/simple_animal/hostile/eris/spider/fortress/ogre
	name = "ogre spider"
	desc = "Furry and tan, it makes you shudder to look at it. An absolute unit of a spider with the same strength and durability of a fortress spider combined with the toxins and speed of a hunter."
	icon_state = "ogre"
	icon_dead = "ogre_dead"
	maxHealth = 65
	health = 65
	poison_per_bite = 4

/mob/living/simple_animal/hostile/eris/spider/fortress/emperor
	name = "emperor spider"
	desc = "Furry and black, it makes you shudder to look at it. This one is huge with long legs with hard chitin plates and glowing nightmarish eyes filled with malign hatred."
	icon = 'ntf_modular/icons/eris/bosses.dmi'
	icon_state = "spider_emperor"
	icon_dead = "spider_emperor_dead"
	pixel_x = -16
	density = TRUE
	mob_size = MOB_SIZE_BIG
	maxHealth = 100
	health = 100
	move_to_delay = 2
	melee_damage_lower = 20
	melee_damage_upper = 30
	poison_per_bite = 4
	meat_amount = 6

// ***************************************
// *********** Nurses. These create webs, eggs and cocoons
// ***************************************
/mob/living/simple_animal/hostile/eris/spider/nurse
	name = "nurse spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has brilliant green eyes."
	icon_state = "nurse"
	icon_dead = "nurse_dead"
	maxHealth = 15
	health = 15
	melee_damage_lower = 5
	melee_damage_upper = 10
	poison_type = /datum/reagent/toxin/aranecolmin
	move_to_delay = 4
	emote_see = list("chitters.", "rubs its legs.", "trails webs through its hairs.", "screeches.")
	/// Chance to work on its nest instead of wandering
	var/web_activity = 30
	var/spinning = FALSE

/mob/living/simple_animal/hostile/eris/spider/nurse/handle_automated_movement()
	if(target || spinning || !isturf(loc) || !prob(web_activity))
		return ..()
	INVOKE_ASYNC(src, PROC_REF(tend_nest))

/// Cocoons a body, or else spins a web, lays eggs or wraps up loose things, in that order
/mob/living/simple_animal/hostile/eris/spider/nurse/proc/tend_nest()
	var/mob/living/body = find_carrion(5)
	if(body && !(locate(/obj/structure/spider_cocoon) in body.loc))
		wrap_up(body)
		return
	if(!(locate(/obj/structure/spider_web) in loc))
		if(work(4 SECONDS, "begins to secrete a sticky substance."))
			new /obj/structure/spider_web(loc)
		return
	if(fed > 0 && can_breed() && !(locate(/obj/structure/spider_eggs) in loc))
		if(work(5 SECONDS, "begins to lay a cluster of eggs."))
			new /obj/structure/spider_eggs(loc)
			fed--
		return
	for(var/obj/item/loose in view(3, src))
		if(!loose.anchored && isturf(loose.loc) && !(loose.resistance_flags & INDESTRUCTIBLE) && !istype(loose, /obj/item/disk))
			wrap_up(loose)
			return

/// Stands still for a while. Returns whether nothing came up
/mob/living/simple_animal/hostile/eris/spider/nurse/proc/work(duration, message)
	var/turf/start = loc
	spinning = TRUE
	stop_automated_movement = TRUE
	stop_walking()
	visible_message(span_notice("[src] [message]"))
	sleep(duration)
	spinning = FALSE
	stop_automated_movement = FALSE
	return !QDELETED(src) && stat != DEAD && !target && loc == start

/mob/living/simple_animal/hostile/eris/spider/nurse/proc/wrap_up(atom/movable/thing)
	if(!Adjacent(thing))
		Goto(thing, move_to_delay, 1)
		return
	if(!work(5 SECONDS, "begins to secrete a sticky substance around \the [thing].") || QDELETED(thing) || !Adjacent(thing))
		return
	var/obj/structure/spider_cocoon/cocoon = new(get_turf(thing))
	if(isliving(thing))
		cocoon.icon_state = pick("cocoon_large1", "cocoon_large2", "cocoon_large3")
		visible_message(span_danger("[src] sticks a proboscis into \the [thing] and sucks a viscous substance out."))
		fed++
	thing.forceMove(cocoon)

/mob/living/simple_animal/hostile/eris/spider/nurse/midwife
	name = "midwife spider"
	desc = "Furry and black, it makes you shudder to look at it. This one has brilliant green eyes and purple stripes on the back."
	icon_state = "midwife"
	icon_dead = "midwife_dead"
	maxHealth = 25
	health = 25
	melee_damage_lower = 10
	melee_damage_upper = 15
	poison_per_bite = 4
	fed = 1

/mob/living/simple_animal/hostile/eris/spider/nurse/cave
	name = "cave spider"
	desc = "Furry and white, it makes you shudder to look at it. This one has brilliant blue eyes and a pale cold body."
	icon_state = "nurse_E"
	icon_dead = "nurse_E_dead"
	maxHealth = 50
	health = 50
	move_to_delay = 5
	melee_damage_lower = 10
	melee_damage_upper = 15
	poison_type = /datum/reagent/consumable/frostoil
	poison_per_bite = 4

/mob/living/simple_animal/hostile/eris/spider/nurse/carrier
	name = "carrier spider"
	desc = "Furry and tan, it makes you shudder to look at it. This one has brilliant green eyes, its body swollen with pulsating eggs."
	icon_state = "carrier"
	icon_dead = "carrier_dead"
	move_to_delay = 5
	var/has_made_spiderlings = FALSE

/mob/living/simple_animal/hostile/eris/spider/nurse/carrier/on_death()
	if(!has_made_spiderlings)
		has_made_spiderlings = TRUE
		visible_message(span_danger("[src] splits open! Several wriggling spiders crawl from its gore!"))
		for(var/i in 1 to 3)
			var/mob/living/simple_animal/hostile/eris/spiderling/baby = new(loc)
			baby.amount_grown = 80
	return ..()

/mob/living/simple_animal/hostile/eris/spider/nurse/orb_weaver
	name = "orb weaver spider"
	desc = "Furry and green, it makes you shudder to look at it. This one has lots of energy and even more webs covering its body."
	icon_state = "webslinger"
	icon_dead = "webslinger_dead"
	web_activity = 70

/mob/living/simple_animal/hostile/eris/spider/nurse/recluse
	name = "recluse spider"
	desc = "Furry and brown, it makes you shudder to look at it. This one has brilliant green eyes and light brown skin."
	icon_state = "recluse"
	icon_dead = "recluse_dead"
	maxHealth = 8
	health = 8
	move_to_delay = 5
	melee_damage_lower = 3
	melee_damage_upper = 5
	poison_type = /datum/reagent/toxin/sleeptoxin
	poison_per_bite = 1

/mob/living/simple_animal/hostile/eris/spider/nurse/queen
	name = "empress spider"
	desc = "Furry and black, it makes you shudder to look at it. This one is a huge chittering brood queen with large fangs of dripping venom."
	icon = 'ntf_modular/icons/eris/bosses.dmi'
	icon_state = "spider_queen"
	icon_dead = "spider_queen_dead"
	pixel_x = -16
	density = TRUE
	mob_size = MOB_SIZE_BIG
	maxHealth = 100
	health = 100
	melee_damage_lower = 20
	melee_damage_upper = 30
	poison_type = /datum/reagent/toxin/pararein
	poison_per_bite = 4
	meat_amount = 6
	fed = 3

// ***************************************
// *********** Webs, eggs and young
// ***************************************
/obj/structure/spider_web
	name = "web"
	desc = "It's stringy and sticky."
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "stickyweb1"
	density = FALSE
	anchored = TRUE
	max_integrity = 5
	layer = LOW_OBJ_LAYER

/obj/structure/spider_web/Initialize(mapload)
	. = ..()
	icon_state = pick("stickyweb1", "stickyweb2")

/obj/structure/spider_web/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(!. || !isliving(mover))
		return
	var/mob/living/stuck = mover
	if(stuck.faction == "spiders" || isxeno(stuck) || !prob(50))
		return
	to_chat(stuck, span_warning("You get stuck in \the [src] for a moment."))
	return FALSE

/obj/structure/spider_web/fire_act(burn_level)
	qdel(src)

/obj/structure/spider_web/attack_animal(mob/living/simple_animal/M)
	if(M.faction == "spiders")
		return
	return ..()

/obj/structure/spider_cocoon
	name = "cocoon"
	desc = "Something wrapped in silky spider web."
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "cocoon1"
	density = FALSE
	anchored = TRUE
	max_integrity = 60

/obj/structure/spider_cocoon/Initialize(mapload)
	. = ..()
	icon_state = pick("cocoon1", "cocoon2", "cocoon3")

/obj/structure/spider_cocoon/Destroy()
	visible_message(span_warning("[src] splits open."))
	for(var/atom/movable/wrapped AS in contents)
		wrapped.forceMove(drop_location())
	return ..()

/obj/structure/spider_eggs
	name = "egg cluster"
	desc = "They seem to pulse slightly with an inner life."
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "eggs"
	density = FALSE
	anchored = TRUE
	max_integrity = 15

/obj/structure/spider_eggs/Initialize(mapload)
	. = ..()
	pixel_x = rand(-3, 3)
	pixel_y = rand(-3, 3)
	addtimer(CALLBACK(src, PROC_REF(hatch)), rand(3 MINUTES, 5 MINUTES))

/// Eris hatches 6 to 24 at once. That's far more than our animal AI should run, so a cluster holds fewer here.
/obj/structure/spider_eggs/proc/hatch()
	for(var/i in 1 to rand(3, 6))
		new /mob/living/simple_animal/hostile/eris/spiderling(loc)
	qdel(src)

/mob/living/simple_animal/hostile/eris/spiderling
	name = "spiderling"
	desc = "It never stays still for long."
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "spiderling"
	icon_living = "spiderling"
	density = FALSE
	faction = "spiders"
	maxHealth = 3
	health = 3
	melee_damage_lower = 0
	melee_damage_upper = 0
	turns_per_move = 2
	del_on_death = TRUE
	/// Half of them never grow up
	var/amount_grown = -1

/mob/living/simple_animal/hostile/eris/spiderling/Initialize(mapload)
	. = ..()
	pixel_x = rand(-6, 6)
	pixel_y = rand(-6, 6)
	if(prob(50))
		amount_grown = 1

/mob/living/simple_animal/hostile/eris/spiderling/CanAttack(atom/the_target)
	return FALSE

/mob/living/simple_animal/hostile/eris/spiderling/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || client || amount_grown < 0 || !isturf(loc))
		return
	amount_grown += rand(0, 2)
	if(amount_grown < 100)
		return
	var/adult_type = pickweight(GLOB.spider_breeds)
	new adult_type(loc)
	qdel(src)
