/**
 * Shared base for the wildlife ported from CEV-Eris and Sojourn (AGPL v3).
 * Original: code/modules/mob/living/carbon/superior_animal/
 * Stats, names, descriptions, sprites and sounds are theirs. The brain is our own hostile simple animal AI.
 */

/// Every one of these creatures that is alive
GLOBAL_LIST_EMPTY(eris_wildlife)

/mob/living/simple_animal/hostile/eris
	icon = 'ntf_modular/icons/eris/roaches.dmi'
	speak_chance = 5
	speed = 0
	obj_damage = 10
	mob_size = MOB_SIZE_SMALL
	casingtype = null
	/// Bite damage is rolled between these two
	var/melee_damage_lower = 4
	var/melee_damage_upper = 8
	/// Reagent injected with each bite, and how much of it
	var/poison_type
	var/poison_per_bite = 0
	/// Whether it can chew through walls
	var/breaks_walls = FALSE
	/// Meat left behind when butchered by a blade, and how much of it
	var/meat_type
	var/meat_amount = 0
	/// Times it laid eggs are paid for with these
	var/fed = 0
	/// Runs while it trusts another's word on where its target is
	COOLDOWN_DECLARE(told_of_target)

/mob/living/simple_animal/hostile/eris/Initialize(mapload)
	. = ..()
	melee_damage = melee_damage_upper
	if(!icon_living)
		icon_living = icon_state
	GLOB.eris_wildlife += src

/mob/living/simple_animal/hostile/eris/Destroy()
	toggle_ai(AI_OFF) // Leaves the list of its level while it still has one
	GLOB.eris_wildlife -= src
	return ..()

/mob/living/simple_animal/hostile/eris/on_death()
	GLOB.eris_wildlife -= src
	layer = BELOW_MOB_LAYER
	return ..()

/mob/living/simple_animal/hostile/eris/revive(admin_revive = FALSE)
	. = ..()
	layer = initial(layer)
	GLOB.eris_wildlife |= src

/mob/living/simple_animal/hostile/eris/updatehealth()
	var/old_health = health
	. = ..()
	if(health < old_health && stat != DEAD)
		on_hurt(old_health - health)

/// Called after losing health to anything, while still alive. Wakes it up and has it look for whoever did that.
/mob/living/simple_animal/hostile/eris/proc/on_hurt(amount)
	if(ckey || AIStatus == AI_OFF)
		return
	if(AIStatus != AI_ON)
		toggle_ai(AI_ON)
		FindTarget()
	else if(target && prob(40)) // Sometimes it goes for someone closer
		FindTarget()

// Animals count any floor as something they can't push off from, and would stand still on it
/mob/living/simple_animal/hostile/eris/Process_Spacemove(check_drift = 0)
	if(isturf(loc) && !isspaceturf(loc))
		return TRUE
	return ..()

/// Takes a target from another of its kind. Told where to go, it keeps going for a while without seeing them itself.
/mob/living/simple_animal/hostile/eris/proc/receive_target(atom/enemy)
	if(target || stat == DEAD || client || AIStatus == AI_OFF || !isturf(loc) || !CanAttack(enemy))
		return FALSE
	COOLDOWN_START(src, told_of_target, 5 SECONDS)
	toggle_ai(AI_ON)
	GiveTarget(enemy)
	return TRUE

/mob/living/simple_animal/hostile/eris/MoveToTarget(list/possible_targets)
	if(target && !COOLDOWN_FINISHED(src, told_of_target))
		possible_targets = possible_targets | target // A list of our own, the one we got is still in use
	if(!ranged || can_shoot_down(target))
		return ..(possible_targets)
	// No use keeping away and spitting at something it does nothing to
	var/old_minimum = minimum_distance
	var/old_retreat = retreat_distance
	ranged = FALSE
	minimum_distance = 1
	retreat_distance = null
	. = ..(possible_targets)
	ranged = TRUE
	minimum_distance = old_minimum
	retreat_distance = old_retreat

/// Whether what we shoot hurts this one. Toxins don't do a thing to xenos.
/mob/living/simple_animal/hostile/eris/proc/can_shoot_down(atom/enemy)
	if(!ammotype || !isxeno(enemy))
		return TRUE
	var/datum/ammo/shot_type = ammotype
	return !(shot_type::damage_type in list(TOX, CLONE, OXY))

/mob/living/simple_animal/hostile/eris/CanSmashTurfs(turf/T)
	return breaks_walls && ..()

/mob/living/simple_animal/hostile/eris/AttackingTarget()
	melee_damage = rand(melee_damage_lower, melee_damage_upper)
	var/atom/victim = target
	. = ..()
	if(isliving(victim) && !QDELETED(victim) && !QDELETED(src) && stat != DEAD)
		on_bite(victim)

/// Called after we bit someone
/mob/living/simple_animal/hostile/eris/proc/on_bite(mob/living/victim)
	if(poison_type && poison_per_bite && !isxeno(victim) && victim.reagents?.get_reagent_amount(poison_type) < 20)
		victim.reagents?.add_reagent(poison_type, poison_per_bite)

/mob/living/simple_animal/hostile/eris/Shoot(atom/targeted_atom)
	if(QDELETED(targeted_atom) || targeted_atom == targets_from.loc || targeted_atom == targets_from)
		return
	if(projectilesound)
		playsound(src, projectilesound, 50, TRUE)
	var/atom/movable/projectile/shot = new(get_turf(targets_from))
	shot.generate_bullet(GLOB.ammo_list[ammotype])
	shot.fire_at(targeted_atom, src, src)

/mob/living/simple_animal/hostile/eris/attackby(obj/item/attacking_item, mob/living/user, params)
	if(stat != DEAD || !meat_type || !attacking_item.sharp || user.a_intent != INTENT_HELP)
		return ..()
	balloon_alert(user, "butchering...")
	if(!do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_BUILD) || QDELETED(src) || stat != DEAD)
		return
	for(var/i in 1 to meat_amount)
		new meat_type(loc)
	gib()

/// Whether there's still room for more of them
/mob/living/simple_animal/hostile/eris/proc/can_breed()
	return length(GLOB.eris_wildlife) < WILDLIFE_BREEDING_LIMIT

/// Finds the nearest dead animal to eat. Never a player's body, those can still be revived here.
/mob/living/simple_animal/hostile/eris/proc/find_carrion(range)
	var/mob/living/simple_animal/closest
	for(var/mob/living/simple_animal/body in view(range, src))
		if(body.stat == DEAD && !body.mind && (!closest || get_dist(src, body) < get_dist(src, closest)))
			closest = body
	return closest

/// Makes this one leave any locker it hides in with less of a pause, it wants out
/mob/living/simple_animal/hostile/eris/on_closet_dump(obj/structure/closet/origin)
	if(stat != DEAD)
		visible_message(span_danger("[src] bursts out of [origin]!"))

// ***************************************
// *********** Poisons
// ***************************************
/datum/reagent/toxin/blattedin
	name = "Blattedin"
	description = "A powerful toxin produced by those omnipresent roaches."
	taste_description = "chicken"
	color = "#0F4800"
	toxpwr = 1
	custom_metabolism = REAGENTS_METABOLISM * 0.5

/datum/reagent/toxin/pararein
	name = "Pararein"
	description = "Venom used by spiders. Infamous for its influence on the nervous system."
	taste_description = "sludge"
	color = "#a37d9c"
	toxpwr = 0.7
	custom_metabolism = REAGENTS_METABOLISM * 2

/datum/reagent/toxin/pararein/on_mob_life(mob/living/L, metabolism)
	if(prob(10))
		to_chat(L, span_warning("You feel like your mind is boiling and the blood in your veins is coming alive!"))
	return ..()

/datum/reagent/toxin/aranecolmin
	name = "Aranecolmin"
	description = "Toxin used by nurse spiders. Speeds up metabolism of other spider toxins immensely."
	taste_description = "sludge"
	color = "#acc107"
	toxpwr = 0.3
	custom_metabolism = REAGENTS_METABOLISM * 2

/datum/reagent/toxin/aranecolmin/on_mob_life(mob/living/L, metabolism)
	if(L.reagents.has_reagent(/datum/reagent/toxin/pararein))
		L.reagents.remove_reagent(/datum/reagent/toxin/pararein, 0.4)
		L.adjustToxLoss(1)
	return ..()

// ***************************************
// *********** Meat
// ***************************************
/obj/item/reagent_containers/food/snacks/meat/roachmeat
	name = "roach meat"
	desc = "A slab of sickly-green bubbling meat cut from a roach. You swear you can see it still twitching occasionally. Delicious!"
	icon_state = "xenomeat"
	filling_color = "#E2FFDE"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/toxin/blattedin = 4)

/obj/item/reagent_containers/food/snacks/meat/spidermeat
	name = "spider meat"
	desc = "A bloated slab of sickly-green meat cut from a spider. The venom just gives it more flavor. Delicious!"
	icon_state = "xenomeat"
	filling_color = "#E2FFDE"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/toxin/pararein = 3)
