// Plants that walk around, and the bees that visit the ones that don't

/mob/living/simple_animal
	/// What a knife gets out of this once it is dead, item = amount
	var/list/plant_drops

/mob/living/simple_animal/attackby(obj/item/I, mob/living/user, params)
	if(stat != DEAD || !length(plant_drops) || !I.sharp || user.a_intent == INTENT_HARM)
		return ..()
	user.visible_message(span_notice("[user] starts cutting up [src]."), span_notice("You start cutting up [src]."))
	if(!do_after(user, 3 SECONDS, TRUE, src, BUSY_ICON_GENERIC) || QDELETED(src))
		return TRUE
	playsound(src, 'sound/weapons/slice.ogg', 25, TRUE)
	for(var/drop in plant_drops)
		for(var/i in 1 to plant_drops[drop])
			new drop(drop_location())
	qdel(src)
	return TRUE

// ---- Killer tomato ----

/mob/living/simple_animal/hostile/killertomato
	name = "killer tomato"
	desc = "It's a horrifyingly enormous beef tomato, and it's packing extra beef!"
	icon = 'ntf_modular/icons/mob/plant_mobs.dmi'
	icon_state = "tomato"
	icon_living = "tomato"
	icon_dead = "tomato_dead"
	gender = NEUTER
	speak_emote = list("growls")
	maxHealth = 30
	health = 30
	response_help = "prods"
	response_disarm = "pushes aside"
	response_harm = "smacks"
	melee_damage = 10
	attacktext = "slams"
	attack_sound = 'sound/weapons/punch1.ogg'
	speed = 0
	move_to_delay = 4
	wall_smash = FALSE
	obj_damage = 10
	plant_drops = list(/obj/item/food/meat/slab/killertomato = 2)

// ---- Walking mushroom ----

/mob/living/simple_animal/hostile/retaliate/mushroom
	name = "walking mushroom"
	desc = "It's a massive mushroom... with legs?"
	icon = 'ntf_modular/icons/mob/plant_mobs.dmi'
	icon_state = "mushroom_color"
	icon_living = "mushroom_color"
	icon_dead = "mushroom_dead"
	gender = NEUTER
	speak_emote = list("squeaks")
	maxHealth = 10
	health = 10
	response_help = "pets"
	response_disarm = "gently pushes aside"
	response_harm = "whacks"
	melee_damage = 1
	attack_same = TRUE
	attacktext = "chomps"
	attack_sound = 'sound/weapons/bite.ogg'
	speed = 1
	move_to_delay = 6
	wall_smash = FALSE
	obj_damage = 0
	plant_drops = list(/obj/item/reagent_containers/food/snacks/hugemushroomslice = 1)
	/// How many other mushrooms it has beaten
	var/powerlevel = 0
	var/recovery_timer
	var/mutable_appearance/cap_living
	var/mutable_appearance/cap_dead

/mob/living/simple_animal/hostile/retaliate/mushroom/Initialize(mapload)
	. = ..()
	melee_damage += rand(3, 5)
	maxHealth += rand(40, 60)
	health = maxHealth
	move_to_delay += rand(-1, 2)
	cap_living = mutable_appearance(icon, "mushroom_cap")
	cap_dead = mutable_appearance(icon, "mushroom_cap_dead")
	cap_living.color = rgb(rand(0, 255), rand(0, 255), rand(0, 255))
	cap_dead.color = cap_living.color
	add_overlay(cap_living)

/mob/living/simple_animal/hostile/retaliate/mushroom/examine(mob/user)
	. = ..()
	if(health >= maxHealth)
		. += span_info("It looks healthy.")
	else
		. += span_info("It looks like it's been roughed up.")

/mob/living/simple_animal/hostile/retaliate/mushroom/on_death()
	. = ..()
	cut_overlay(cap_living)
	add_overlay(cap_dead)
	recovery_timer = addtimer(CALLBACK(src, PROC_REF(recover)), 5 MINUTES, TIMER_STOPPABLE)

/// Mushrooms are only down for a while, unless somebody finishes the job
/mob/living/simple_animal/hostile/retaliate/mushroom/proc/recover()
	if(stat != DEAD || QDELETED(src))
		return
	revive()
	cut_overlay(cap_dead)
	add_overlay(cap_living)
	visible_message(span_notice("[src] slowly begins to recover."))

/// Eats those it has beaten
/mob/living/simple_animal/hostile/retaliate/mushroom/AttackingTarget()
	. = ..()
	var/mob/living/simple_animal/hostile/retaliate/mushroom/rival = target
	if(!istype(rival) || rival.stat != DEAD || powerlevel >= 5)
		return
	powerlevel++
	maxHealth += 5
	health = maxHealth
	melee_damage += 1
	enemies -= rival
	LoseTarget()

/mob/living/simple_animal/hostile/retaliate/mushroom/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/reagent_containers/food/snacks/grown/mushroom))
		return ..()
	if(stat == DEAD)
		recover()
	else if(health >= maxHealth)
		to_chat(user, span_notice("[src] won't eat [I]!"))
		return TRUE
	health = maxHealth
	visible_message(span_notice("[src] devours [I], and looks a lot better!"))
	qdel(I)
	return TRUE

// ---- Seedling ----

/**
 * Looks after the plants around it. The evil one hunts.
 * Follows whoever grew it when there is nothing to do.
 */
/mob/living/simple_animal/hostile/seedling
	name = "seedling"
	desc = "This oversized, predatory flower conceals what can only be described as an organic energy cannon. This one likes gardening."
	icon = 'ntf_modular/icons/mob/seedling.dmi'
	icon_state = "seedling"
	icon_living = "seedling"
	icon_dead = "seedling_dead"
	pixel_x = -14
	pixel_y = -14
	gender = NEUTER
	faction = FACTION_NEUTRAL
	maxHealth = 100
	health = 100
	melee_damage = 30
	attacktext = "strikes"
	attack_sound = 'sound/weapons/bladeslice.ogg'
	response_harm = "strikes"
	mob_size = MOB_SIZE_BIG
	speed = 1
	move_to_delay = 5
	wall_smash = FALSE
	robust_searching = TRUE
	ranged = TRUE
	ranged_message = "fires a burst of sunlight"
	ranged_cooldown_time = 10 SECONDS
	rapid = 5
	ammotype = /datum/ammo/energy/seedling
	projectilesound = 'sound/weapons/pierce.ogg'
	/// Who we listen to
	var/datum/weakref/master_ref
	/// Only fights back, does not look for a fight
	var/peaceful = TRUE
	/// The watering can we carry
	var/obj/item/reagent_containers/held_can
	var/petal_color
	/// Told to stay where it is?
	var/staying = FALSE

/datum/ammo/energy/seedling
	name = "solar energy"
	icon_state = "plasma_small"
	hud_state = "plasma"
	armor_type = ENERGY
	bullet_color = "#ffcc33"
	ammo_behavior_flags = AMMO_ENERGY
	damage = 10
	penetration = 0
	max_range = 10

/mob/living/simple_animal/hostile/seedling/Initialize(mapload)
	. = ..()
	petal_color = pick("#ff0000", "#ffff00", "#808000", "#00ffff")
	update_petals()

/mob/living/simple_animal/hostile/seedling/Destroy()
	QDEL_NULL(held_can)
	return ..()

/mob/living/simple_animal/hostile/seedling/proc/befriend(mob/living/friend)
	friends |= friend
	master_ref = WEAKREF(friend)
	faction = friend.faction
	to_chat(friend, span_notice("[src] turns its petals towards you. Give it a watering can and it will look after your plants, or pet it to make it stay."))

/mob/living/simple_animal/hostile/seedling/examine(mob/user)
	. = ..()
	. += span_notice(held_can ? "It carries [held_can]." : "It could carry a watering can.")

/mob/living/simple_animal/hostile/seedling/proc/update_petals()
	cut_overlays()
	var/mutable_appearance/petals = mutable_appearance(icon, stat == DEAD ? "seedling_dead_overlay" : "seedling_overlay")
	petals.color = petal_color
	add_overlay(petals)
	if(held_can && stat != DEAD)
		add_overlay(mutable_appearance(icon, "seedling_can_overlay"))

/mob/living/simple_animal/hostile/seedling/on_death()
	held_can?.forceMove(drop_location())
	held_can = null
	. = ..()
	if(!QDELETED(src))
		update_petals()

/mob/living/simple_animal/hostile/seedling/attackby(obj/item/I, mob/living/user, params)
	if(stat == DEAD || held_can || !istype(I, /obj/item/reagent_containers/glass) || user.a_intent == INTENT_HARM)
		return ..()
	if(!user.transferItemToLoc(I, src))
		return TRUE
	held_can = I
	update_petals()
	balloon_alert(user, "took it")
	return TRUE

/mob/living/simple_animal/hostile/seedling/attack_hand(mob/living/user)
	if(stat == DEAD || user != master_ref?.resolve() || user.a_intent != INTENT_HELP)
		return ..()
	if(held_can)
		user.put_in_hands(held_can)
		held_can = null
		update_petals()
		balloon_alert(user, "gave it back")
		return TRUE
	staying = !staying
	balloon_alert(user, staying ? "stays here" : "follows you")
	return TRUE

/mob/living/simple_animal/hostile/seedling/CanAttack(atom/the_target)
	if(the_target == master_ref?.resolve())
		return FALSE
	if(peaceful && isliving(the_target) && !(the_target in friends) && target != the_target)
		return FALSE
	return ..()

/// Fights back, even when it is peaceful
/mob/living/simple_animal/hostile/seedling/adjustBruteLoss(damage, updating_health = FALSE)
	. = ..()
	if(!peaceful || damage <= 0 || stat == DEAD)
		return
	for(var/mob/living/attacker in view(3, src))
		if(attacker != src && attacker.faction != faction && attacker != master_ref?.resolve() && attacker.stat == CONSCIOUS)
			GiveTarget(attacker)
			return

/mob/living/simple_animal/hostile/seedling/handle_automated_action()
	if(AIStatus == AI_OFF)
		return
	if(target)
		return ..()
	if(!peaceful && ..() && target)
		return
	if(garden())
		return
	var/mob/living/master = master_ref?.resolve()
	if(!staying && master && master.z == z && get_dist(src, master) > 2 && get_dist(src, master) < 12)
		glide_to(master, 2, move_to_delay)
	else
		walk(src, 0)

/// Seedlings are never too bored to work
/mob/living/simple_animal/hostile/seedling/AIShouldSleep(list/possible_targets)
	return FALSE

/// Looks for a plant that needs something, returns TRUE if there was one
/mob/living/simple_animal/hostile/seedling/proc/garden()
	for(var/obj/machinery/hydroponics/tray in view(6, src))
		if(!needs_care(tray))
			continue
		if(!Adjacent(tray))
			glide_to(tray, 1, move_to_delay)
			return TRUE
		walk(src, 0)
		setDir(get_dir(src, tray))
		care_for(tray)
		return TRUE
	return FALSE

/mob/living/simple_animal/hostile/seedling/proc/needs_care(obj/machinery/hydroponics/tray)
	return tray.dead || tray.weedlevel > 1 || (tray.waterlevel < 50 && held_can?.reagents.has_reagent(/datum/reagent/water))

/mob/living/simple_animal/hostile/seedling/proc/care_for(obj/machinery/hydroponics/tray)
	if(tray.dead)
		tray.clear_plant()
		tray.balloon_alert_to_viewers("dead plant removed")
		return
	if(tray.weedlevel > 1)
		tray.weedlevel = 0
		tray.balloon_alert_to_viewers("weeds uprooted")
		tray.update_icon()
		return
	var/amount = min(100 - tray.waterlevel, 20, held_can.reagents.get_reagent_amount(/datum/reagent/water))
	held_can.reagents.remove_reagent(/datum/reagent/water, amount)
	tray.waterlevel += amount
	tray.balloon_alert_to_viewers("watered")
	playsound(tray, 'sound/effects/slosh.ogg', 25, TRUE)
	tray.update_icon()

/mob/living/simple_animal/hostile/seedling/meanie
	name = "vicious seedling"
	desc = "This oversized, predatory flower conceals what can only be described as an organic energy cannon, and it will not die until its hidden vital organs are sliced out."
	maxHealth = 400
	health = 400
	peaceful = FALSE
	rapid = 10

// ---- Bees ----

#define BEE_DEFAULT_COLOR "#e5e500"

/// Bees leave these people alone
/mob/living/proc/bee_friendly()
	return FALSE

/mob/living/simple_animal/hostile/bee/bee_friendly()
	return TRUE

/mob/living/carbon/human/bee_friendly()
	return bee_proof() || species?.name == "Podperson"

/obj/machinery/hydroponics
	/// Bees only come back after a while
	var/recent_bee_visit = FALSE

/mob/living/simple_animal/hostile/bee
	name = "bee"
	desc = "Buzzy buzzy bee, stingy sti- Ouch!"
	icon = 'ntf_modular/icons/mob/bees.dmi'
	icon_state = "bee_base"
	icon_living = "bee_base"
	gender = FEMALE
	speak_emote = list("buzzes")
	maxHealth = 10
	health = 10
	melee_damage = 1
	attacktext = "stings"
	response_help = "shoos"
	response_disarm = "swats away"
	response_harm = "squashes"
	harm_intent_damage = 10
	faction = FACTION_NEUTRAL
	allow_pass_flags = PASS_LOW_STRUCTURE|PASS_GRILLE|PASS_MOB
	pass_flags = PASS_LOW_STRUCTURE|PASS_GRILLE|PASS_MOB
	mob_size = MOB_SIZE_SMALL
	density = FALSE
	speed = 1
	move_to_delay = 4
	wall_smash = FALSE
	obj_damage = 0
	del_on_death = TRUE
	robust_searching = TRUE
	attack_same = TRUE
	vision_range = 7
	aggro_vision_range = 7
	layer = FLY_LAYER
	/// What is in her sting and her honey, besides the usual
	var/beegent
	/// Where we live
	var/obj/structure/beebox/beehome
	var/icon_base = "bee"
	/// Whoever annoyed us, and until when we care
	var/datum/weakref/grudge
	var/grudge_until = 0

/mob/living/simple_animal/hostile/bee/Initialize(mapload)
	. = ..()
	pixel_x = rand(-8, 8)
	pixel_y = rand(-8, 8)
	update_bee()

/mob/living/simple_animal/hostile/bee/Destroy()
	beehome?.bees -= src
	beehome = null
	return ..()

/mob/living/simple_animal/hostile/bee/examine(mob/user)
	. = ..()
	if(!beehome)
		. += span_warning("This bee is homeless!")

/mob/living/simple_animal/hostile/bee/proc/update_bee()
	cut_overlays()
	var/datum/reagent/chemical = beegent
	var/mutable_appearance/stripes = mutable_appearance(icon, "[icon_base]_grey")
	stripes.color = chemical ? initial(chemical.color) : BEE_DEFAULT_COLOR
	add_overlay(stripes)
	add_overlay(mutable_appearance(icon, "[icon_base]_wings"))
	name = chemical ? "[initial(name)] ([lowertext(initial(chemical.name))])" : initial(name)

/mob/living/simple_animal/hostile/bee/on_death()
	var/obj/item/food/dead_bee/corpse = new(drop_location())
	corpse.set_reagent(beegent)
	return ..()

/// Makes a bee go after somebody for a while
/mob/living/simple_animal/hostile/bee/proc/hold_grudge(mob/living/victim)
	if(stat == DEAD || !istype(victim) || victim.bee_friendly())
		return
	grudge = WEAKREF(victim)
	grudge_until = world.time + 20 SECONDS
	if(AIStatus == AI_IDLE)
		toggle_ai(AI_ON)
	GiveTarget(victim)

/mob/living/simple_animal/hostile/bee/attack_hand(mob/living/user)
	. = ..()
	if(user.a_intent != INTENT_HELP)
		hold_grudge(user)

/mob/living/simple_animal/hostile/bee/attackby(obj/item/I, mob/living/user, params)
	. = ..()
	hold_grudge(user)

/mob/living/simple_animal/hostile/bee/CanAttack(atom/the_target)
	if(isliving(the_target))
		var/mob/living/victim = the_target
		return victim == grudge?.resolve() && world.time < grudge_until && !victim.bee_friendly() && victim.stat != DEAD
	var/obj/machinery/hydroponics/tray = the_target
	return istype(tray) && tray.bees_can_visit()

/mob/living/simple_animal/hostile/bee/ListTargets()
	return oview(vision_range, src)

/obj/machinery/hydroponics/proc/bees_can_visit()
	return seed && !dead && !closed_system && !recent_bee_visit

/mob/living/simple_animal/hostile/bee/AttackingTarget()
	var/obj/machinery/hydroponics/tray = target
	if(istype(tray))
		pollinate(tray)
		LoseTarget()
		return TRUE
	. = ..()
	var/mob/living/victim = target
	if(!istype(victim))
		return
	if(beegent)
		victim.reagents?.add_reagent(beegent, rand(1, 5))
	else
		victim.reagents?.add_reagent(/datum/reagent/toxin, 0.5)

/mob/living/simple_animal/hostile/bee/proc/pollinate(obj/machinery/hydroponics/tray)
	if(!tray.bees_can_visit())
		return
	tray.recent_bee_visit = TRUE
	addtimer(VARSET_CALLBACK(tray, recent_bee_visit, FALSE), 20 SECONDS)
	tray.health = min(tray.health + health * 0.5, tray.seed.endurance)
	if(prob(33))
		tray.pestlevel = max(tray.pestlevel - 5, 0)
	if(prob(33) && !tray.seed.get_gene_datum(/datum/plant_gene/trait/complex_harvest))
		tray.yield_mod = max(tray.yield_mod, 2)
	if(prob(20))
		var/datum/seed/unique_seed = tray.get_unique_seed()
		unique_seed?.adjust_stat(prob(50) ? PLANT_STAT_POTENCY : PLANT_STAT_YIELD, 1)
	if(beehome)
		beehome.bee_resources = min(beehome.bee_resources + health, 100)

/mob/living/simple_animal/hostile/bee/handle_automated_action()
	if(stat == DEAD || AIStatus == AI_OFF)
		return
	if(loc == beehome) // Resting
		if(prob(30))
			forceMove(get_turf(beehome))
		return
	if(!isturf(loc))
		return
	..()
	if(target)
		return
	if(!beehome)
		for(var/obj/structure/beebox/hive in view(vision_range, src))
			if(hive.has_room_for(src))
				move_in(hive)
				break
		return
	if(z != beehome.z || get_dist(src, beehome) > 7)
		glide_to(beehome, 0, move_to_delay)
	else if(prob(10) && Adjacent(beehome))
		walk(src, 0)
		forceMove(beehome)

/// Never goes idle, there is always a plant to look for
/mob/living/simple_animal/hostile/bee/AIShouldSleep(list/possible_targets)
	FindTarget(possible_targets, 1)
	return FALSE

/mob/living/simple_animal/hostile/bee/proc/move_in(obj/structure/beebox/hive)
	beehome = hive
	hive.bees += src

/// Let out of the bottle
/mob/living/simple_animal/hostile/bee/queen
	name = "queen bee"
	desc = "She's the queen of bees, BZZ BZZ!"
	icon_state = "queen_base"
	icon_living = "queen_base"
	icon_base = "queen"

/mob/living/simple_animal/hostile/bee/queen/move_in(obj/structure/beebox/hive)
	if(!Adjacent(hive))
		glide_to(hive, 1, move_to_delay)
		return
	var/obj/item/queen_bee/queen = new(hive)
	queen.set_reagent(beegent)
	hive.queen = queen
	hive.visible_message(span_notice("[src] flies into [hive], making it her new home."))
	qdel(src)

/mob/living/simple_animal/hostile/bee/queen/attack_hand(mob/living/user)
	if(user.a_intent != INTENT_HELP)
		return ..()
	var/obj/item/queen_bee/queen = new(drop_location())
	queen.set_reagent(beegent)
	user.put_in_hands(queen)
	user.visible_message(span_notice("[user] scoops up [src]!"))
	qdel(src)
	return TRUE

/obj/item/food/dead_bee
	name = "bee"
	desc = "No wonder the bees are dying out, you monster."
	icon = 'ntf_modular/icons/mob/bees.dmi'
	icon_state = "bee_item"
	w_class = WEIGHT_CLASS_TINY
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 5)
	foodtypes = RAW | MEAT | GORE | BUGS
	tastes = list("bee" = 1)
	package = FALSE

/obj/item/food/dead_bee/Initialize(mapload)
	. = ..()
	set_reagent()

/obj/item/food/dead_bee/proc/set_reagent(chemical_type)
	cut_overlays()
	var/datum/reagent/chemical = chemical_type
	if(chemical)
		reagents.add_reagent(chemical_type, 5, no_react = TRUE)
	var/mutable_appearance/stripes = mutable_appearance(icon, "bee_item_overlay")
	stripes.color = chemical ? initial(chemical.color) : BEE_DEFAULT_COLOR
	add_overlay(stripes)

/obj/item/weapon/flyswatter
	name = "flyswatter"
	desc = "Useful for killing pests of all sizes."
	icon = 'ntf_modular/icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "flyswatter"
	force = 1
	throwforce = 1
	w_class = WEIGHT_CLASS_SMALL
	attack_verb = list("swats", "smacks")

/obj/item/weapon/flyswatter/attack(mob/living/M, mob/living/user)
	if(istype(M, /mob/living/simple_animal/hostile/bee) || istype(M, /mob/living/simple_animal/mouse) || istype(M, /mob/living/simple_animal/mothroach))
		user.do_attack_animation(M)
		user.visible_message(span_warning("[user] swats [M]!"), span_warning("You easily splat [M]."))
		playsound(M, 'sound/effects/snap.ogg', 40, TRUE)
		M.death()
		return TRUE
	return ..()

#undef BEE_DEFAULT_COLOR

// ---- The suit ----

/obj/item/clothing/head/beekeeper_head
	name = "beekeeper hat"
	desc = "Keeps the lil buzzing buggers out of your eyes."
	icon = 'ntf_modular/icons/obj/beekeeper.dmi'
	icon_state = "hat"
	worn_icon_state = "beekeeper"
	worn_icon_list = list(slot_head_str = 'ntf_modular/icons/mob/clothing/beekeeper_hat.dmi')
	inv_hide_flags = HIDEALLHAIR

/obj/item/clothing/suit/beekeeper_suit
	name = "beekeeper suit"
	desc = "Keeps the lil buzzing buggers out of your squishy bits."
	icon = 'ntf_modular/icons/obj/beekeeper.dmi'
	icon_state = "suit"
	worn_icon_state = "beekeeper"
	worn_icon_list = list(slot_wear_suit_str = 'ntf_modular/icons/mob/clothing/beekeeper_suit.dmi')
	armor_protection_flags = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	w_class = WEIGHT_CLASS_NORMAL
	allowed = list(/obj/item/bee_smoker, /obj/item/honey_frame, /obj/item/queen_bee, /obj/item/tool)
