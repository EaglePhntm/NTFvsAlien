/**
 * Ore golems from CEV-Eris.
 * Original: code/modules/mob/living/carbon/superior_animal/golem/ (AGPL v3).
 * Their armor is a flat number, ours a percentage: LOW 10, MED 20, HIGH 30, ULTRA 45.
 */
/// All kinds, by weight
GLOBAL_LIST_INIT(golem_breeds, list(
	/mob/living/simple_animal/hostile/eris/golem/iron = 20,
	/mob/living/simple_animal/hostile/eris/golem/coal = 20,
	/mob/living/simple_animal/hostile/eris/golem/coal/enhanced = 4,
	/mob/living/simple_animal/hostile/eris/golem/silver = 8,
	/mob/living/simple_animal/hostile/eris/golem/silver/enhanced = 3,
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
	vision_range = 8
	aggro_vision_range = 8
	/// Ore it's made of, and how much of it give or take three
	var/ore_type
	var/ore_amount = 10
	/// Part of its bite damage it does to whatever stands between it and its target
	var/surrounds_mult = 0.5

/mob/living/simple_animal/hostile/eris/golem/on_death()
	visible_message(span_danger("[src] shatters in a pile of rubble."))
	playsound(src, 'sound/effects/meteorimpact.ogg', 40, TRUE)
	if(ore_type)
		for(var/i in 1 to ore_amount + rand(-3, 3))
			new ore_type(loc)
		if(prob(20))
			new /obj/item/golem_core(loc)
	return ..()

// They hunt as a pack. Whoever finds someone calls every golem nearby, and those come whether they can see them or not.
/mob/living/simple_animal/hostile/eris/golem/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(!target || had_target)
		return
	for(var/mob/living/simple_animal/hostile/eris/golem/ally in range(5, src))
		if(ally != src)
			ally.receive_target(target)

// Nothing in the way stops them, but breaking it takes them a while
/mob/living/simple_animal/hostile/eris/golem/DestroyObjectsInDirection(direction)
	obj_damage = round(rand(melee_damage_lower, melee_damage_upper) * surrounds_mult)
	var/turf/closed/wall/obstacle = get_step(src, direction)
	if(!istype(obstacle))
		return ..()
	if(!obstacle.Adjacent(src) || (obstacle.resistance_flags & INDESTRUCTIBLE) || isrwallturf(obstacle))
		return
	do_attack_animation(obstacle)
	playsound(obstacle, attack_sound, 50, TRUE)
	obstacle.take_damage(obj_damage, BRUTE, MELEE)

/obj/item/golem_core
	name = "golem core"
	desc = "A mysterious stone that dimly glows in the dark. Its light seems to be slowly fading."
	icon = 'ntf_modular/icons/eris/golems.dmi'
	icon_state = "golem_core"
	w_class = WEIGHT_CLASS_SMALL
	throw_speed = 4
	throw_range = 20

/obj/item/golem_core/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(crumble)), 3 MINUTES)

/obj/item/golem_core/attack(mob/living/M, mob/living/user)
	if(!isliving(M) || M.stat == DEAD)
		return ..()
	user.visible_message(span_notice("[user] starts applying [src] on [M]."), span_notice("You start applying [src] on [M]."))
	if(!do_after(user, 2 SECONDS, NONE, M, BUSY_ICON_FRIENDLY) || QDELETED(src) || !user.is_holding(src))
		return
	M.heal_overall_damage(25, 25, updating_health = TRUE)
	user.visible_message(span_notice("[user] applied [src] on [M]."), span_notice("You applied [src] on [M], which quickly crumbles into dry dust."))
	qdel(src)

/obj/item/golem_core/proc/crumble()
	visible_message(span_notice("[src] dims down and crumbles into dry dust."))
	qdel(src)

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

// They hold people still for heavier golems
/mob/living/simple_animal/hostile/eris/golem/coal/enhanced
	name = "graphite golem"
	desc = "A moving pile of rocks with unusually large hands and graphite chunks in it."

/mob/living/simple_animal/hostile/eris/golem/coal/enhanced/AttackingTarget()
	var/mob/living/victim = target
	if(!isliving(victim) || victim.mob_size > MOB_SIZE_HUMAN) // Too big to hold on to
		return ..()
	do_attack_animation(victim)
	playsound(src, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	victim.visible_message(span_danger("<b>[src]</b> grabs [victim]!"))
	victim.Immobilize(SSnpcpool.wait + 0.5 SECONDS)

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
	ore_amount = 8
	retreat_distance = 4
	minimum_distance = 5
	COOLDOWN_DECLARE(spike_cooldown)

// Keeps away and has spikes burst out of the floor around whoever it's after
/mob/living/simple_animal/hostile/eris/golem/gold/handle_automated_action()
	. = ..()
	if(stat == DEAD || !isliving(target) || !isturf(target.loc) || !COOLDOWN_FINISHED(src, spike_cooldown) || get_dist(src, target) > 8)
		return
	COOLDOWN_START(src, spike_cooldown, 5 SECONDS)
	new /obj/effect/golem_spike(target.loc)
	for(var/turf/open/spot in orange(1, target))
		if(prob(50) && !(locate(/obj/effect/golem_spike) in spot))
			new /obj/effect/golem_spike(spot)

/obj/effect/golem_spike
	name = "gold spike"
	icon = 'ntf_modular/icons/eris/golems.dmi'
	icon_state = "goldspike_tip"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE

/obj/effect/golem_spike/Initialize(mapload)
	. = ..()
	playsound(src, 'sound/effects/meteorimpact.ogg', 20, TRUE)
	addtimer(CALLBACK(src, PROC_REF(burst)), 2 SECONDS)

/obj/effect/golem_spike/proc/burst()
	icon_state = "goldspike_full"
	for(var/mob/living/victim in loc)
		if(victim.faction == "golem" || victim.stat == DEAD)
			continue
		victim.apply_damage(40, BRUTE, blocked = MELEE, sharp = TRUE, updating_health = TRUE)
		victim.visible_message(span_danger("[victim] is [pick("skewered", "impaled", "punctured")] by [src]!"))
		playsound(src, 'sound/weapons/slice.ogg', 30, TRUE)
	animate(src, alpha = 0, time = 2 SECONDS, easing = BACK_EASING|EASE_IN)
	QDEL_IN(src, 2 SECONDS)

/mob/living/simple_animal/hostile/eris/golem/diamond
	name = "diamond golem"
	desc = "A moving pile of rocks covered in glistening diamonds."
	icon_state = "golem_diamond"
	maxHealth = 80
	health = 80
	move_to_delay = 9
	melee_damage_lower = 15
	melee_damage_upper = 25
	surrounds_mult = 5
	soft_armor = list(MELEE = 10, BULLET = 30, LASER = 20, ENERGY = 20, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	ore_type = /obj/item/ore/diamond
	ore_amount = 5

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
	ore_amount = 8
	ranged = TRUE
	ranged_message = "hurls a spike"
	ammotype = /datum/ammo/golem_silver
	projectilesound = 'sound/weapons/guns/fire/laser.ogg'
	minimum_distance = 5

/mob/living/simple_animal/hostile/eris/golem/silver/enhanced
	name = "ancient silver golem"
	desc = "A moving pile of rocks lined with menacing silver spikes and keen self preservation instincts."
	retreat_distance = 4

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
	ore_amount = 8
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
	stop_walking()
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
	ore_amount = 5
	COOLDOWN_DECLARE(charge_cooldown)

/mob/living/simple_animal/hostile/eris/golem/platinum/handle_automated_action()
	. = ..()
	if(stat == DEAD || !target || !isturf(loc) || !COOLDOWN_FINISHED(src, charge_cooldown) || get_dist(src, target) > 5 || Adjacent(target))
		return
	COOLDOWN_START(src, charge_cooldown, 30 SECONDS)
	COOLDOWN_START(src, standing_still, 1.5 SECONDS)
	visible_message(span_danger("<b>[src]</b> stops and prepares to charge at [target]!"))
	addtimer(CALLBACK(src, PROC_REF(charge), get_turf(target)), 1.5 SECONDS)

/// Rams everything on the way to where the target stood
/mob/living/simple_animal/hostile/eris/golem/platinum/proc/charge(turf/goal)
	if(stat == DEAD || !isturf(loc) || !goal)
		return
	stop_walking()
	visible_message(span_danger("[src] [pick("launches itself", "charges", "rams")] forward!"))
	playsound(src, 'sound/effects/meteorimpact.ogg', 40, TRUE)
	for(var/turf/next AS in get_traversal_line(src, goal) - loc)
		if(next.density)
			return
		for(var/mob/living/victim in next)
			if(victim.faction == faction || victim.stat == DEAD)
				continue
			victim.apply_damage(50, BRUTE, blocked = MELEE, updating_health = TRUE)
			if(!isxeno(victim))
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
	victim.buckled?.unbuckle_mob(victim, TRUE)
	victim.forceMove(get_turf(ally))
	do_sparks(3, FALSE, victim)

// ***************************************
// *********** Burrows and waves
// ***************************************
/**
 * Golems used to come out of the ground in waves like roaches do, until Eris took the drills that woke them out.
 * Original: golem_burrow.dm, golem_controller.dm and golem_wave.dm in CEV-Eris before its pull request 8546 (AGPL v3).
 * Without a drill, these wake up when somebody walks past and settle down once nobody's left.
 */
/datum/golem_wave
	/// Burrows it opens in total, and the time between two of them
	var/burrow_count = 2
	var/burrow_interval = 30 SECONDS
	/// Golems out of every burrow each time, and the time between two times
	var/golem_spawn = 2
	var/spawn_interval = 24 SECONDS
	/// Chance that one of them is a special one
	var/special_probability = 0

/datum/golem_wave/negligible
	burrow_interval = 24 SECONDS
	spawn_interval = 20 SECONDS

/datum/golem_wave/typical
	burrow_count = 3
	burrow_interval = 24 SECONDS
	golem_spawn = 3
	spawn_interval = 18 SECONDS
	special_probability = 10

/datum/golem_wave/substantial
	burrow_count = 3
	burrow_interval = 24 SECONDS
	golem_spawn = 3
	spawn_interval = 18 SECONDS
	special_probability = 20

/obj/structure/golem_burrow
	name = "golem burrow"
	desc = "A pile of rocks that regularly pulses as if it was alive."
	icon = 'ntf_modular/icons/eris/burrows.dmi'
	icon_state = "maint_hole"
	density = TRUE
	anchored = TRUE
	max_integrity = 50
	soft_armor = list(MELEE = 0, BULLET = 75, LASER = 75, ENERGY = 75, BOMB = 0, BIO = 100, FIRE = 100, ACID = 100)

/obj/structure/golem_burrow/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	visible_message(span_danger("[src] crumbles!"))
	return ..()

/obj/structure/golem_burrow/attack_animal(mob/living/simple_animal/M)
	if(M.faction == "golem")
		return
	return ..()

/// Lets golems out next to it, as far as there's room
/obj/structure/golem_burrow/proc/send_out(datum/golem_wave/wave)
	var/odds = wave.special_probability
	var/list/directions = GLOB.cardinals.Copy()
	for(var/i in 1 to wave.golem_spawn)
		if(!SSscavenging.has_room_for_more())
			return
		var/golem_type = pick(/mob/living/simple_animal/hostile/eris/golem/coal, /mob/living/simple_animal/hostile/eris/golem/iron)
		if(prob(odds))
			golem_type = pickweight(GLOB.golem_breeds - list(/mob/living/simple_animal/hostile/eris/golem/coal, /mob/living/simple_animal/hostile/eris/golem/iron))
			odds = max(0, odds - 10) // Few special ones at a time
		var/turf/spot = loc
		while(length(directions))
			var/turf/option = get_step(src, pick_n_take(directions))
			if(isopenturf(option) && !is_blocked_turf(option))
				spot = option
				break
		new golem_type(spot)

/// The first burrow, which opens the others
/obj/structure/golem_burrow/heart
	/// People this close wake it up
	var/wake_range = 7
	/// How long it goes on for once awake
	var/time_left = 2 MINUTES
	var/datum/golem_wave/wave
	var/list/obj/structure/golem_burrow/burrows = list()
	var/burrows_opened = 1
	COOLDOWN_DECLARE(next_burrow)
	COOLDOWN_DECLARE(next_spawn)

/obj/structure/golem_burrow/heart/Initialize(mapload)
	. = ..()
	var/wave_type = pickweight(list(/datum/golem_wave = 4, /datum/golem_wave/negligible = 3, /datum/golem_wave/typical = 2, /datum/golem_wave/substantial = 1))
	wave = new wave_type
	burrows += src
	START_PROCESSING(SSobj, src)

/obj/structure/golem_burrow/heart/Destroy()
	STOP_PROCESSING(SSobj, src)
	burrows -= src
	for(var/obj/structure/golem_burrow/other AS in burrows)
		if(!QDELETED(other))
			other.deconstruct(FALSE)
	burrows = null
	QDEL_NULL(wave)
	return ..()

/obj/structure/golem_burrow/heart/process(seconds_per_tick)
	for(var/obj/structure/golem_burrow/burrow AS in burrows)
		if(QDELETED(burrow))
			burrows -= burrow
	if(!is_disturbed())
		return
	time_left -= SSobj.wait
	if(time_left <= 0)
		visible_message(span_notice("The ground settles down."))
		deconstruct(FALSE)
		return
	if(burrows_opened < wave.burrow_count && COOLDOWN_FINISHED(src, next_burrow))
		COOLDOWN_START(src, next_burrow, wave.burrow_interval)
		open_burrow()
	if(!COOLDOWN_FINISHED(src, next_spawn))
		return
	COOLDOWN_START(src, next_spawn, wave.spawn_interval)
	for(var/obj/structure/golem_burrow/burrow AS in burrows)
		burrow.send_out(wave)

/// Whether anyone alive is close enough
/obj/structure/golem_burrow/heart/proc/is_disturbed()
	for(var/mob/living/visitor in GLOB.player_list)
		if(visitor.stat != DEAD && visitor.z == z && get_dist(src, visitor) <= wake_range)
			return TRUE
	return FALSE

/obj/structure/golem_burrow/heart/proc/open_burrow()
	var/list/options = list()
	for(var/turf/open/spot in orange(6, src))
		if(get_dist(src, spot) >= 3 && !isspaceturf(spot) && !is_blocked_turf(spot))
			options += spot
	if(!length(options))
		return
	burrows_opened++
	var/obj/structure/golem_burrow/fresh = new(pick(options))
	burrows += fresh
	fresh.visible_message(span_danger("[fresh] bursts out of the ground!"))
	playsound(fresh, 'sound/effects/meteorimpact.ogg', 50, TRUE)
