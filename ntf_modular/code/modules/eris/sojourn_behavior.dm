/**
 * What the Sojourn creatures do beyond walking up and biting.
 * Original: code/modules/mob/living/carbon/superior_animal/ and simple_animal/hostile/ in sojourn-13/sojourn-station (AGPL v3).
 */
// ***************************************
// *********** What they shoot
// ***************************************
/datum/ammo/sojourn
	name = "projectile"
	ping = null
	damage_falloff = 0
	max_range = 8
	accuracy = 10
	/// Made by creatures that have no sound of their own for it
	var/shot_sound

/datum/ammo/sojourn/goo
	shot_sound = 'sound/voice/alien/spitacid.ogg'
	name = "electrolyzed goo"
	icon = 'ntf_modular/icons/eris/effects.dmi'
	icon_state = "goo_proj"
	damage = 15
	damage_type = BURN
	armor_type = ACID
	shell_speed = 1
	bullet_color = COLOR_LIME

/datum/ammo/sojourn/rock
	shot_sound = 'sound/weapons/thudswoosh.ogg'
	name = "sharp stone"
	icon_state = "bullet"
	damage = 16
	armor_type = MELEE
	shell_speed = 1

/datum/ammo/sojourn/spear
	shot_sound = 'sound/weapons/thudswoosh.ogg'
	name = "rock fragments"
	icon_state = "bullet_large"
	damage = 24
	penetration = 10
	armor_type = MELEE
	shell_speed = 1

/datum/ammo/sojourn/spear/toxic
	name = "coated rock fragments"

/datum/ammo/sojourn/spear/toxic/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	target_mob.reagents?.add_reagent(pick(/datum/reagent/toxin/amatoxin, /datum/reagent/toxin/pararein, /datum/reagent/toxin), 1)
	to_chat(target_mob, span_warning("The tip of the spear was coated in something!"))

/datum/ammo/sojourn/beam
	shot_sound = 'sound/weapons/guns/fire/laser.ogg'
	name = "laser beam"
	icon_state = "laser"
	damage = 30
	damage_type = BURN
	armor_type = LASER
	shell_speed = 4
	bullet_color = COLOR_RED_LIGHT

/datum/ammo/sojourn/beam/drone
	damage = 15

/datum/ammo/sojourn/beam/mid
	damage = 25

/datum/ammo/sojourn/beam/sniper
	shot_sound = 'sound/weapons/guns/fire/Laser Sniper Standard.ogg'
	icon_state = "overchargedlaser"
	damage = 50
	penetration = 30
	max_range = 15

/datum/ammo/sojourn/plasma
	shot_sound = 'sound/weapons/guns/fire/plasma_fire_med.ogg'
	name = "plasma bolt"
	icon_state = "plasma"
	damage = 25
	damage_type = BURN
	armor_type = ENERGY
	shell_speed = 2
	bullet_color = COLOR_DISABLER_BLUE

/datum/ammo/sojourn/plasma/heavy
	shot_sound = 'sound/weapons/guns/fire/plasma_fire_heavy.ogg'
	icon_state = "plasma_big"
	damage = 45

/datum/ammo/sojourn/fire
	shot_sound = 'sound/weapons/guns/fire/flamethrower1.ogg'
	name = "burning oil"
	icon_state = "pulse0"
	damage = 5
	damage_type = BURN
	armor_type = FIRE
	max_range = 4
	ammo_behavior_flags = AMMO_INCENDIARY|AMMO_TARGET_TURF
	incendiary_strength = 3
	bullet_color = LIGHT_COLOR_FIRE

/datum/ammo/sojourn/fire/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	drop_flame(get_turf(target_mob))

/datum/ammo/sojourn/fire/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	drop_flame(target_turf)

/datum/ammo/sojourn/fire/drop_flame(turf/target_turf)
	if(istype(target_turf))
		target_turf.ignite(5, 10)

/datum/ammo/sojourn/shard
	shot_sound = 'sound/weapons/pierce.ogg'
	name = "ameridian shard"
	icon_state = "bullet_green"
	damage = 12
	penetration = 10
	armor_type = BULLET
	bullet_color = COLOR_LIME

/datum/ammo/sojourn/spine
	shot_sound = 'sound/weapons/pierce.ogg'
	name = "render spine"
	icon_state = "bullet_large"
	damage = 25
	penetration = 20
	armor_type = BULLET

/datum/ammo/sojourn/bullet
	shot_sound = 'sound/weapons/guns/fire/gunshot.ogg'
	name = "bullet"
	icon_state = "bullet"
	damage = 14
	penetration = 5
	armor_type = BULLET
	shell_speed = 3

/datum/ammo/sojourn/bullet/scrap
	name = "scrap bullet"
	damage = 12
	penetration = 0

/datum/ammo/sojourn/shell
	shot_sound = 'sound/weapons/guns/fire/grenadelauncher.ogg'
	name = "frag shell"
	icon_state = "grenade"
	damage = 10
	armor_type = BOMB
	shell_speed = 1
	ammo_behavior_flags = AMMO_TARGET_TURF

/datum/ammo/sojourn/shell/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	blow_up(get_turf(target_mob))

/datum/ammo/sojourn/shell/on_hit_obj(obj/target_obj, atom/movable/projectile/proj)
	blow_up(get_turf(target_obj))

/datum/ammo/sojourn/shell/on_hit_turf(turf/target_turf, atom/movable/projectile/proj)
	blow_up(target_turf)

/datum/ammo/sojourn/shell/do_at_max_range(turf/target_turf, atom/movable/projectile/proj)
	blow_up(target_turf)

/datum/ammo/sojourn/shell/proc/blow_up(turf/epicenter)
	explosion(epicenter, 0, 0, 2, 2, adminlog = FALSE)

/datum/ammo/sojourn/kinetic
	shot_sound = 'sound/weapons/guns/fire/pulseenergy.ogg'
	name = "kinetic blast"
	icon_state = "pulse1"
	damage = 20
	armor_type = ENERGY
	bullet_color = COLOR_DISABLER_BLUE

/datum/ammo/sojourn/kinetic/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	if(isliving(target_mob))
		var/mob/living/victim = target_mob
		victim.adjust_stagger(1 SECONDS)

/datum/ammo/sojourn/kinetic/heavy
	damage = 35

/datum/ammo/sojourn/kinetic/pyro
	name = "pyrokinetic blast"
	icon_state = "pulse0"
	damage_type = BURN
	ammo_behavior_flags = AMMO_INCENDIARY
	incendiary_strength = 3
	bullet_color = LIGHT_COLOR_FIRE

// ***************************************
// *********** Those that leave you alone
// ***************************************
/mob/living/simple_animal/hostile/eris
	/// Only goes for whoever hurt it first
	var/retaliates_only = FALSE
	/// Who that was
	var/list/grudges
	/// Shots it has left, or null for no limit
	var/shots_left

/mob/living/simple_animal/hostile/eris/CanAttack(atom/the_target)
	. = ..()
	if(. && retaliates_only && !LAZYACCESS(grudges, REF(the_target)))
		return FALSE

/// Remembers who did it, and tells its own kind nearby
/mob/living/simple_animal/hostile/eris/proc/hold_grudge(mob/living/attacker)
	if(!retaliates_only || !isliving(attacker) || attacker == src || stat == DEAD)
		return
	for(var/mob/living/simple_animal/hostile/eris/relative in view(7, src))
		if(relative.retaliates_only && relative.faction == faction && relative.stat != DEAD)
			LAZYSET(relative.grudges, REF(attacker), TRUE)
			relative.receive_target(attacker)

/mob/living/simple_animal/hostile/eris/bullet_act(atom/movable/projectile/proj)
	hold_grudge(proj.firer)
	return ..()

/mob/living/simple_animal/hostile/eris/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(xeno_attacker.a_intent != INTENT_HELP)
		hold_grudge(xeno_attacker)
	return ..()

/mob/living/simple_animal/hostile/eris/attack_animal(mob/living/user)
	hold_grudge(user)
	return ..()

/mob/living/simple_animal/hostile/eris/attack_hand(mob/living/user)
	if(user.a_intent != INTENT_HELP)
		hold_grudge(user)
	return ..()

/mob/living/simple_animal/hostile/eris/OpenFire(atom/A)
	if(!isnull(shots_left))
		if(shots_left <= 0)
			ranged = FALSE
			minimum_distance = 1
			return
		shots_left--
	if(rapid <= 1)
		return ..()
	// The parent starts the first shot of a burst on a timer without a delay, which logs an error for every burst
	if(CheckFriendlyFire(A))
		return
	visible_message(span_danger("<b>[src]</b> [ranged_message] at [A]!"))
	ranged_cooldown = world.time + ranged_cooldown_time
	Shoot(A)
	for(var/i in 1 to rapid - 1)
		addtimer(CALLBACK(src, PROC_REF(Shoot), A), i * max(rapid_fire_delay, 1))

// ***************************************
// *********** Ameridian golems
// ***************************************
/mob/living/simple_animal/hostile/eris/ameridian/on_death()
	visible_message(span_danger("[src] shatters in a pile of rubble."))
	playsound(src, 'sound/effects/meteorimpact.ogg', 50, TRUE)
	return ..()

/mob/living/simple_animal/hostile/eris/ameridian/Initialize(mapload)
	. = ..()
	switch(type)
		if(/mob/living/simple_animal/hostile/eris/ameridian/behemoth)
			transform = transform.Scale(1.25)
		if(/mob/living/simple_animal/hostile/eris/ameridian/runtling)
			transform = transform.Scale(0.75)

// Big ones throw whoever they hit
/mob/living/simple_animal/hostile/eris/ameridian/behemoth/on_bite(mob/living/victim)
	. = ..()
	fling_away(victim)

/mob/living/simple_animal/hostile/eris/ameridian/titan/on_bite(mob/living/victim)
	. = ..()
	fling_away(victim)

/mob/living/simple_animal/hostile/eris/proc/fling_away(mob/living/victim)
	if(prob(25) && victim.mob_size <= MOB_SIZE_HUMAN && !victim.anchored)
		victim.throw_at(get_edge_target_turf(victim, get_dir(src, victim)), rand(2, 4), 1, src)

// ***************************************
// *********** Ciriklo, the vox tribe
// ***************************************
/mob/living/simple_animal/hostile/eris/vox
	var/knock_over_odds = 5
	shots_left = 7

/mob/living/simple_animal/hostile/eris/vox/on_bite(mob/living/victim)
	. = ..()
	if(prob(knock_over_odds) && !isxeno(victim))
		victim.Knockdown(1.5 SECONDS)
		victim.visible_message(span_danger("[src] knocks down [victim]!"))

/mob/living/simple_animal/hostile/eris/vox/silver
	shots_left = 4

/mob/living/simple_animal/hostile/eris/vox/coal
	shots_left = 6

/// Hands out rocks to those nearby that ran out
/mob/living/simple_animal/hostile/eris/vox/coal/trained
	var/rocks_carried = 12

/mob/living/simple_animal/hostile/eris/vox/coal/trained/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || !target || rocks_carried <= 0)
		return
	for(var/mob/living/simple_animal/hostile/eris/vox/friend in view(3, src))
		if(friend.stat == DEAD || friend.ranged || !initial(friend.ranged) || rocks_carried <= 0)
			continue
		rocks_carried -= 2
		friend.shots_left = 2
		friend.ranged = TRUE
		friend.minimum_distance = initial(friend.minimum_distance)

// Hard to see until it strikes
/mob/living/simple_animal/hostile/eris/vox/hidden/on_bite(mob/living/victim)
	. = ..()
	alpha = 255

/mob/living/simple_animal/hostile/eris/vox/hidden/LoseTarget()
	. = ..()
	if(stat != DEAD)
		alpha = initial(alpha)

/mob/living/simple_animal/hostile/eris/vox/hidden/on_death()
	alpha = 255
	return ..()

/// Patches itself and others up until its kit is empty
/mob/living/simple_animal/hostile/eris/vox/medic
	var/healing_kit = 50

/mob/living/simple_animal/hostile/eris/vox/medic/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || healing_kit <= 0)
		return
	for(var/mob/living/simple_animal/hostile/eris/vox/patient in view(3, src))
		if(patient.stat == DEAD || patient.health >= patient.maxHealth || healing_kit <= 0)
			continue
		patient.heal_overall_damage(3, 3, updating_health = TRUE)
		healing_kit -= 3

/// Points at people, and the whole tribe goes for them
/mob/living/simple_animal/hostile/eris/vox/scout
	COOLDOWN_DECLARE(point_cooldown)

/mob/living/simple_animal/hostile/eris/vox/scout/GiveTarget(new_target)
	. = ..()
	if(!target || !COOLDOWN_FINISHED(src, point_cooldown))
		return
	COOLDOWN_START(src, point_cooldown, 90 SECONDS)
	visible_message(span_danger("<b>[src]</b> points at [target]!"))
	for(var/mob/living/simple_animal/hostile/eris/vox/friend in view(6, src))
		if(friend != src)
			friend.receive_target(target)

// Whoever rides or pushes gets off once it goes down
/mob/living/simple_animal/hostile/eris/vox/pigjockey/on_death()
	new /mob/living/simple_animal/hostile/eris/vox/bronze(loc)
	name = "trained hell pig"
	desc = "The venerable evolution of a tengolo charger, morphed into a violent and destructive beast that has been strangely tamed by the Ciriklo as a crude rope harness has been tied over their head."
	return ..()

/mob/living/simple_animal/hostile/eris/vox/gunner
	shots_left = 20
	/// Chance that a shot throws the one pushing off
	var/recoil_odds = 10
	var/has_pusher = TRUE

/mob/living/simple_animal/hostile/eris/vox/gunner/OpenFire(atom/A)
	. = ..()
	if(has_pusher && prob(recoil_odds))
		knock_off_pusher(TRUE)

/mob/living/simple_animal/hostile/eris/vox/gunner/on_death()
	if(has_pusher)
		knock_off_pusher(FALSE)
	return ..()

/// Without someone to push, it stays where it is
/mob/living/simple_animal/hostile/eris/vox/gunner/proc/knock_off_pusher(from_recoil)
	has_pusher = FALSE
	var/mob/living/pusher = new /mob/living/simple_animal/hostile/eris/vox/solar(loc)
	if(!from_recoil)
		return
	visible_message(span_danger("The armored Ciriklo behind the wheelchair goes flying from the recoil!"))
	playsound(src, 'sound/weapons/punch1.ogg', 70, TRUE)
	pusher.throw_at(get_edge_target_turf(src, pick(GLOB.cardinals)), rand(3, 6), 1, src)
	icon_state = "[initial(icon_state)]_nopassenger"
	icon_living = icon_state
	move_to_delay = 100

/datum/reagent/toxin/wasp_toxin
	name = "Wasp Toxin"
	description = "A painful toxin made by oversized wasps."
	taste_description = "stinging"
	color = "#d8b400"
	toxpwr = 0.5
	custom_metabolism = REAGENTS_METABOLISM * 2

/datum/reagent/toxin/wasp_toxin/on_mob_life(mob/living/L, metabolism)
	L.adjustStaminaLoss(3)
	return ..()

/mob/living/simple_animal/hostile/eris/vox/wasp
	shots_left = null

// ***************************************
// *********** Wurms
// ***************************************
/mob/living/simple_animal/hostile/eris/wurm
	var/ore_type

/mob/living/simple_animal/hostile/eris/wurm/on_death()
	visible_message(span_danger("[src] explodes in a shower of acidic ichor and gore that quickly melts into the ground!"))
	if(ore_type)
		for(var/i in 1 to rand(3, 5))
			new ore_type(loc)
	return ..()

// ***************************************
// *********** Robots
// ***************************************
/mob/living/simple_animal/hostile/eris/robot
	/// Cleans up blood and dirt wherever it goes
	var/cleans = TRUE
	/// What it was built with
	var/list/salvage = list(/obj/item/stack/rods = 4, /obj/item/stack/cable_coil/cut = 3, /obj/item/armor_part = 1)

/mob/living/simple_animal/hostile/eris/robot/Move(atom/newloc, direction, glide_size_override)
	. = ..()
	if(!. || !cleans || !isturf(loc))
		return
	for(var/obj/effect/decal/cleanable/mess in loc)
		qdel(mess)

/mob/living/simple_animal/hostile/eris/robot/on_death()
	visible_message(span_danger("[src] blows apart!"))
	do_sparks(3, TRUE, src)
	new /obj/effect/decal/cleanable/blood/gibs/robot(loc)
	if(prob(50))
		var/salvage_type = pickweight(salvage)
		new salvage_type(loc)
	return ..()

/mob/living/simple_animal/hostile/eris/robot/emp_act(severity)
	. = ..()
	if(stat == DEAD)
		return
	rapid = 0
	if(ranged && prob(95))
		ranged = FALSE
		minimum_distance = 1
	take_overall_damage(rand(50, 80) / severity, BURN, updating_health = TRUE)

/mob/living/simple_animal/hostile/eris/robot/custodian
	var/tool_state = "tool_laser_os"
	var/screen_state

/mob/living/simple_animal/hostile/eris/robot/custodian/Initialize(mapload)
	. = ..()
	if(!screen_state)
		screen_state = pick("screen_green", "screen_os_red", "screen_yellow", "screen_cyan", "screen_red", "screen_os")
	add_overlay(list("shell_os", pick("marks_green", "marks_blue", "marks_pink", "marks_orange_1", "marks_cyan", "marks_red", "marks_os"), screen_state, tool_state, "radio_os"))

/// Repairs itself first, then other robots of its make
/mob/living/simple_animal/hostile/eris/robot/custodian/engineer
	COOLDOWN_DECLARE(repair_cooldown)

/mob/living/simple_animal/hostile/eris/robot/custodian/engineer/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || !COOLDOWN_FINISHED(src, repair_cooldown))
		return
	var/mob/living/simple_animal/hostile/eris/robot/patient
	if(health < maxHealth * 0.75)
		patient = src
	else
		for(var/mob/living/simple_animal/hostile/eris/robot/other in view(2, src))
			if(other.stat != DEAD && other.faction == faction && other.health < other.maxHealth * 0.75)
				patient = other
				break
	if(!patient)
		return
	COOLDOWN_START(src, repair_cooldown, 5 SECONDS)
	patient.heal_overall_damage(10, 10, TRUE, TRUE)
	do_sparks(3, TRUE, patient)
	playsound(src, 'sound/items/welder2.ogg', 50, TRUE)
	visible_message(span_notice("[src] does some field repairs on [patient == src ? "itself" : patient]!"))

/mob/living/simple_animal/hostile/eris/robot/roomba/trip/on_bite(mob/living/victim)
	. = ..()
	if(prob(15) && !isxeno(victim))
		victim.Knockdown(1.5 SECONDS)
		victim.visible_message(span_danger("[src] knocks down [victim]!"))

/mob/living/simple_animal/hostile/eris/robot/roomba/boomba/on_bite(mob/living/victim)
	. = ..()
	visible_message(span_danger("[src] makes an odd warbling noise, fizzles, and explodes!"))
	explosion(loc, 0, 0, 2, 3, adminlog = FALSE)
	if(!QDELETED(src))
		death()

/mob/living/simple_animal/hostile/eris/robot/roomba/gun
	shots_left = 16

/mob/living/simple_animal/hostile/eris/robot/roomba/gun/plasma
	shots_left = 10

// ***************************************
// *********** Psi monsters
// ***************************************
/mob/living/simple_animal/hostile/eris/psi
	/// Fades in and out as it goes for someone, down to this
	var/flickers = TRUE
	var/cloaked_alpha = 55
	/// Healed every tick in the dark
	var/regeneration = 1
	/// Bites burn as well
	var/burn_attack = FALSE
	COOLDOWN_DECLARE(screech_cooldown)

/mob/living/simple_animal/hostile/eris/psi/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(!target || had_target)
		return
	if(COOLDOWN_FINISHED(src, screech_cooldown))
		COOLDOWN_START(src, screech_cooldown, 30 SECONDS)
		playsound(src, 'ntf_modular/sound/eris/hell_screech.ogg', 60, TRUE)
	if(!flickers)
		return
	animate(src, alpha = cloaked_alpha, time = 0.3 SECONDS)
	animate(alpha = 155, time = 0.3 SECONDS)
	animate(alpha = 255, time = 0.3 SECONDS)

/mob/living/simple_animal/hostile/eris/psi/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || health >= maxHealth || !isturf(loc))
		return
	var/turf/standing_on = loc
	if(standing_on.get_lumcount() < 0.3)
		heal_overall_damage(regeneration, regeneration, updating_health = TRUE)

/mob/living/simple_animal/hostile/eris/psi/on_bite(mob/living/victim)
	. = ..()
	if(burn_attack && prob(75))
		victim.apply_damage(rand(melee_damage_lower, melee_damage_upper), BURN, blocked = ACID, updating_health = TRUE)
		victim.visible_message(span_danger("[src] vomits acid all over [victim]!"))

/mob/living/simple_animal/hostile/eris/psi/on_death()
	visible_message(span_danger("[src] lets out a guttural snarl as it crumbles to dust!"))
	playsound(src, pick('sound/hallucinations/growl1.ogg', 'sound/hallucinations/growl2.ogg', 'sound/hallucinations/growl3.ogg'), 60, TRUE)
	new /obj/effect/decal/cleanable/ash(loc)
	return ..()

// Steps behind whoever it touches
/mob/living/simple_animal/hostile/eris/psi/memory/on_bite(mob/living/victim)
	. = ..()
	var/turf/behind = get_step(victim, REVERSE_DIR(victim.dir))
	if(isopenturf(behind) && !is_blocked_turf(behind))
		forceMove(behind)
		setDir(victim.dir)

/mob/living/simple_animal/hostile/eris/psi/king/on_bite(mob/living/victim)
	. = ..()
	shake_camera(victim, 3, 1)

/mob/living/simple_animal/hostile/eris/psi/flesh_behemoth/on_death()
	visible_message(span_danger("<b>[src] heaves as its body crumbles, wriggling pus maggots bursting from its failing rotted bulk!</b>"))
	for(var/i in 1 to rand(2, 4))
		new /mob/living/simple_animal/hostile/eris/psi/pus_maggot(loc)
	return ..()

// Weak by itself, but its breath keeps the others going
/mob/living/simple_animal/hostile/eris/psi/debuffer/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD)
		return
	for(var/mob/living/simple_animal/hostile/eris/psi/friend in view(3, src))
		if(friend != src && friend.stat != DEAD && friend.health < friend.maxHealth)
			friend.heal_overall_damage(5, 5, updating_health = TRUE)

/mob/living/simple_animal/hostile/eris/psi/debuffer/on_death()
	for(var/mob/living/simple_animal/hostile/eris/psi/friend in view(5, src))
		if(friend != src && friend.stat != DEAD)
			friend.heal_overall_damage(30, 30, updating_health = TRUE)
	return ..()

/// Changes once it's worn down by a third, and roars everyone to the ground
/mob/living/simple_animal/hostile/eris/psi/ploge
	var/transformed = FALSE
	var/knockdown_odds = 10

/mob/living/simple_animal/hostile/eris/psi/ploge/on_bite(mob/living/victim)
	. = ..()
	if(prob(knockdown_odds) && !isxeno(victim))
		victim.Knockdown(1.5 SECONDS)
		victim.visible_message(span_danger("[src] uses its mass to knock over [victim]!"))

/mob/living/simple_animal/hostile/eris/psi/ploge/on_hurt(amount)
	. = ..()
	if(transformed || health > maxHealth * 0.66)
		return
	transformed = TRUE
	icon_state = "ploge"
	icon_living = "ploge"
	knockdown_odds = 50
	melee_damage_lower = 30
	melee_damage_upper = 35
	playsound(src, 'sound/voice/alien/4_xeno_roars.ogg', 100, TRUE)
	for(var/mob/living/listener in hearers(world.view, src))
		if(listener.faction == faction || listener.stat != CONSCIOUS || isxeno(listener))
			continue
		listener.Knockdown(2 SECONDS)
		to_chat(listener, span_danger("A horrifying roar of primal soul-less terror sears through your mind!"))

// ***************************************
// *********** Beasts
// ***************************************
/mob/living/simple_animal/hostile/eris/beast/render/GiveTarget(new_target)
	var/had_target = target
	. = ..()
	if(!target || had_target)
		return
	visible_message(span_danger("[src] lets out a deafening roar and charges at [target]!"))
	playsound(src, 'sound/voice/alien/xenos_roaring.ogg', 80, TRUE)

// Waits nearly unseen and mimics voices as it closes in
/mob/living/simple_animal/hostile/eris/beast/nightmare
	COOLDOWN_DECLARE(whisper_cooldown)

/mob/living/simple_animal/hostile/eris/beast/nightmare/MoveToTarget(list/possible_targets)
	. = ..()
	if(!target || !COOLDOWN_FINISHED(src, whisper_cooldown))
		return
	COOLDOWN_START(src, whisper_cooldown, 8 SECONDS)
	playsound(src, pick('sound/hallucinations/i_see_you2.ogg', 'sound/hallucinations/im_here1.ogg', 'sound/hallucinations/behind_you1.ogg', 'sound/hallucinations/over_here3.ogg', 'sound/hallucinations/turn_around1.ogg'), 80, TRUE)

/mob/living/simple_animal/hostile/eris/beast/nightmare/on_bite(mob/living/victim)
	. = ..()
	alpha = 255

/mob/living/simple_animal/hostile/eris/beast/nightmare/LoseTarget()
	. = ..()
	if(stat != DEAD)
		alpha = initial(alpha)

/mob/living/simple_animal/hostile/eris/beast/nightmare/on_death()
	alpha = 255
	return ..()

// God help you once its eyes open
/mob/living/simple_animal/hostile/eris/beast/croaker_lord/hold_grudge(mob/living/attacker)
	. = ..()
	if(stat == DEAD || icon_state == "leaper_alert" || !LAZYLEN(grudges))
		return
	icon_state = "leaper_alert"
	visible_message(span_danger("[src] slowly begins to open its many eyes as it looses an angered croak..."))

/mob/living/simple_animal/hostile/eris/beast/croaker_lord/LoseTarget()
	. = ..()
	grudges = null
	if(stat != DEAD)
		icon_state = initial(icon_state)

// ***************************************
// *********** Tame ones
// ***************************************
/mob/living/simple_animal/hostile/eris/tame
	/// What it likes to eat, and what it has left behind for that
	var/favorite_food
	var/offspring_left = 0
	var/offspring_type

/mob/living/simple_animal/hostile/eris/tame/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!favorite_food || stat == DEAD || !istype(attacking_item, favorite_food))
		if(user.a_intent != INTENT_HELP)
			hold_grudge(user)
		return ..()
	if(offspring_left)
		balloon_alert(user, "not hungry")
		return
	user.visible_message(span_notice("[user] feeds [attacking_item] to [src]."), span_notice("You feed [attacking_item] to [src]."))
	qdel(attacking_item)
	fed_by(user)

/mob/living/simple_animal/hostile/eris/tame/proc/fed_by(mob/living/user)
	offspring_left++

/mob/living/simple_animal/hostile/eris/tame/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || !offspring_left || !prob(3))
		return
	offspring_left--
	if(!offspring_type || !can_breed())
		return
	visible_message(span_notice("[src] [pick("squats down and grunts", "begins making a huge racket", "begins snuffling raucously")]."))
	new offspring_type(loc)

/mob/living/simple_animal/hostile/eris/tame/cerberus
	favorite_food = /obj/item/reagent_containers/food/snacks/grown/mushroom
	offspring_type = /mob/living/simple_animal/hostile/eris/tame/young/gruntling

/mob/living/simple_animal/hostile/eris/tame/clucker
	favorite_food = /obj/item/reagent_containers/food/snacks/grown/poppy
	offspring_type = /mob/living/simple_animal/hostile/eris/tame/young/chick

/// Feeding one gets a few eggs, one in three of which hatches
/mob/living/simple_animal/hostile/eris/tame/clucker/fed_by(mob/living/user)
	for(var/i in 1 to rand(1, 4))
		if(prob(34))
			offspring_left = 1
		else
			new /obj/item/reagent_containers/food/snacks/egg(loc)

/mob/living/simple_animal/hostile/eris/tame/tatonka
	favorite_food = /obj/item/reagent_containers/food/snacks/grown/wheat
	offspring_type = /mob/living/simple_animal/hostile/eris/tame/young/calf
	/// Milk ready to be taken
	var/milk = 20

/mob/living/simple_animal/hostile/eris/tame/tatonka/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat != DEAD && prob(5))
		milk = min(milk + rand(5, 10), 50)

/mob/living/simple_animal/hostile/eris/tame/tatonka/attackby(obj/item/attacking_item, mob/living/user, params)
	if(stat == DEAD || !istype(attacking_item, /obj/item/reagent_containers/glass))
		return ..()
	var/amount = min(milk, rand(5, 10), attacking_item.reagents.maximum_volume - attacking_item.reagents.total_volume)
	if(amount <= 0)
		balloon_alert(user, milk ? "it's full" : "udder is dry")
		return
	milk -= amount
	attacking_item.reagents.add_reagent(/datum/reagent/consumable/milk, amount)
	user.visible_message(span_notice("[user] milks [src] using [attacking_item]."), span_notice("You milk [src] using [attacking_item]."))

/// Grows into one of these, by weight
/mob/living/simple_animal/hostile/eris/tame/young
	var/amount_grown = 0
	var/list/grown_types

/mob/living/simple_animal/hostile/eris/tame/young/Initialize(mapload)
	. = ..()
	if(type != /mob/living/simple_animal/hostile/eris/tame/young/chick)
		transform = transform.Scale(0.5)

/mob/living/simple_animal/hostile/eris/tame/young/Life(seconds_per_tick, times_fired)
	. = ..()
	if(stat == DEAD || client || !isturf(loc))
		return
	amount_grown += rand(1, 2)
	if(amount_grown < 100)
		return
	var/grown_type = pickweight(grown_types)
	new grown_type(loc)
	qdel(src)

/mob/living/simple_animal/hostile/eris/tame/young/gruntling
	grown_types = list(/mob/living/simple_animal/hostile/eris/tame/cerberus = 9, /mob/living/simple_animal/hostile/eris/tame/cerberus/chimera = 1)

/mob/living/simple_animal/hostile/eris/tame/young/chick
	grown_types = list(/mob/living/simple_animal/hostile/eris/tame/clucker = 1)

/mob/living/simple_animal/hostile/eris/tame/young/calf
	grown_types = list(/mob/living/simple_animal/hostile/eris/tame/tatonka = 9, /mob/living/simple_animal/hostile/eris/tame/tatonka/tangu = 1)

/mob/living/simple_animal/hostile/eris/tame/shroomling
	favorite_food = /obj/item/reagent_containers/food/snacks
	/// Fed enough, it grows a bottle of something useful
	var/static/list/medicines = list(
		/obj/item/reagent_containers/glass/bottle/dexalin = 2,
		/obj/item/reagent_containers/glass/bottle/dylovene = 1,
		/obj/item/reagent_containers/glass/bottle/bicaridine = 3,
		/obj/item/reagent_containers/glass/bottle/dermaline = 3,
		/obj/item/reagent_containers/glass/bottle/oxycodone = 1,
		/obj/item/reagent_containers/glass/bottle/tricordrazine = 3,
		/obj/item/reagent_containers/glass/bottle/meralyne = 1,
	)
	var/meals = 0

/mob/living/simple_animal/hostile/eris/tame/shroomling/Initialize(mapload)
	. = ..()
	name = "Shroomling [pick("Higgs", "Igor", "Hipp", "Galen", "Sina", "Vesa", "Rene", "Edwa", "Ig", "Curie", "Lister", "Sigis", "Koch", "Osler")]"
	color = pick("#ca8289", "#aeccfe", "#72caa6", "#a4a4c3", "#ffd56f", "#ffba66", "#98ffdc", null)

/mob/living/simple_animal/hostile/eris/tame/shroomling/fed_by(mob/living/user)
	meals++
	if(meals < 5)
		return
	meals = 0
	var/medicine_type = pickweight(medicines)
	new medicine_type(loc)
	visible_message(span_notice("[src] shakes a bottle out from under its cap."))

/mob/living/simple_animal/hostile/eris/tame/mold_slime/Initialize(mapload)
	. = ..()
	name = "Mold-Slime [pick("Obsidian", "Rock", "Iron", "Shield", "War", "Thunk", "Brick", "Khan", "Cutter", "Knuck", "Kor", "Art", "Moch", "Krak")]"

// Machines people build. They go for wildlife by themselves, and never for whoever they were built for.
/mob/living/simple_animal/hostile/eris/tame/drone
	retaliates_only = FALSE
	speak_emote = list("states")

/mob/living/simple_animal/hostile/eris/tame/nanobot
	retaliates_only = FALSE
	speak_emote = list("states")

/mob/living/simple_animal/hostile/eris/tame/drone/CanAttack(atom/the_target)
	return is_vermin(the_target) && ..()

/mob/living/simple_animal/hostile/eris/tame/nanobot/CanAttack(atom/the_target)
	return is_vermin(the_target) && ..()

/mob/living/simple_animal/hostile/eris/proc/is_vermin(atom/the_target)
	var/mob/living/simple_animal/hostile/eris/creature = the_target
	return istype(creature) && !creature.retaliates_only

/mob/living/simple_animal/hostile/eris/tame/drone/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!try_weld(attacking_item, user))
		return ..()

/mob/living/simple_animal/hostile/eris/tame/nanobot/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!try_weld(attacking_item, user))
		return ..()

/// Mends dents with a welder. Returns whether that's what was tried.
/mob/living/simple_animal/hostile/eris/tame/proc/try_weld(obj/item/tool, mob/living/user)
	if(!iswelder(tool) || user.a_intent != INTENT_HELP)
		return FALSE
	if(stat == DEAD || health >= maxHealth)
		balloon_alert(user, "nothing to repair")
		return TRUE
	if(tool.use_tool(src, user, 3 SECONDS, 1, 25))
		heal_overall_damage(40, 40, TRUE, TRUE)
		balloon_alert(user, "repaired")
	return TRUE

// ***************************************
// *********** Who lives together
// ***************************************
GLOBAL_LIST_INIT(ameridian_breeds, list(
	/mob/living/simple_animal/hostile/eris/ameridian/golem = 10,
	/mob/living/simple_animal/hostile/eris/ameridian/runtling = 10,
	/mob/living/simple_animal/hostile/eris/ameridian/shooter = 6,
	/mob/living/simple_animal/hostile/eris/ameridian/behemoth = 2,
))

GLOBAL_LIST_INIT(vox_breeds, list(
	/mob/living/simple_animal/hostile/eris/vox/bronze = 20,
	/mob/living/simple_animal/hostile/eris/vox/weak = 15,
	/mob/living/simple_animal/hostile/eris/vox/weak/trained = 5,
	/mob/living/simple_animal/hostile/eris/vox/bronze/trained = 5,
	/mob/living/simple_animal/hostile/eris/vox/silver = 10,
	/mob/living/simple_animal/hostile/eris/vox/silver/trained = 3,
	/mob/living/simple_animal/hostile/eris/vox/coal = 10,
	/mob/living/simple_animal/hostile/eris/vox/coal/trained = 3,
	/mob/living/simple_animal/hostile/eris/vox/solar = 10,
	/mob/living/simple_animal/hostile/eris/vox/solar/trained = 3,
	/mob/living/simple_animal/hostile/eris/vox/hidden = 6,
	/mob/living/simple_animal/hostile/eris/vox/hidden/trained = 2,
	/mob/living/simple_animal/hostile/eris/vox/feathery = 5,
	/mob/living/simple_animal/hostile/eris/vox/feathery/trained = 2,
	/mob/living/simple_animal/hostile/eris/vox/rage = 4,
	/mob/living/simple_animal/hostile/eris/vox/medic = 3,
	/mob/living/simple_animal/hostile/eris/vox/scout = 2,
	/mob/living/simple_animal/hostile/eris/vox/wasp = 6,
	/mob/living/simple_animal/hostile/eris/vox/gunner = 1,
	/mob/living/simple_animal/hostile/eris/vox/cannon = 1,
))

GLOBAL_LIST_INIT(wurm_breeds, list(
	/mob/living/simple_animal/hostile/eris/wurm/youngling = 10,
	/mob/living/simple_animal/hostile/eris/wurm/worker = 10,
	/mob/living/simple_animal/hostile/eris/wurm/miner = 6,
	/mob/living/simple_animal/hostile/eris/wurm/warrior = 4,
	/mob/living/simple_animal/hostile/eris/wurm/crusher = 1,
))

GLOBAL_LIST_INIT(greyson_breeds, list(
	/mob/living/simple_animal/hostile/eris/robot/roomba = 10,
	/mob/living/simple_animal/hostile/eris/robot/roomba/slayer = 10,
	/mob/living/simple_animal/hostile/eris/robot/roomba/trip = 8,
	/mob/living/simple_animal/hostile/eris/robot/roomba/trip/armored = 4,
	/mob/living/simple_animal/hostile/eris/robot/roomba/boomba = 5,
	/mob/living/simple_animal/hostile/eris/robot/roomba/gun = 6,
	/mob/living/simple_animal/hostile/eris/robot/roomba/gun/armored = 3,
	/mob/living/simple_animal/hostile/eris/robot/roomba/gun/plasma = 2,
	/mob/living/simple_animal/hostile/eris/robot/roomba/chemical = 4,
	/mob/living/simple_animal/hostile/eris/robot/roomba/chemical/med = 3,
	/mob/living/simple_animal/hostile/eris/robot/custodian = 10,
	/mob/living/simple_animal/hostile/eris/robot/custodian/chef = 5,
	/mob/living/simple_animal/hostile/eris/robot/custodian/engineer = 5,
	/mob/living/simple_animal/hostile/eris/robot/synth = 4,
	/mob/living/simple_animal/hostile/eris/robot/synth/pistol = 3,
	/mob/living/simple_animal/hostile/eris/robot/synth/pistol/smg = 1,
	/mob/living/simple_animal/hostile/eris/robot/synth/pistol/rifle = 1,
	/mob/living/simple_animal/hostile/eris/robot/stalker = 2,
	/mob/living/simple_animal/hostile/eris/robot/mining = 3,
	/mob/living/simple_animal/hostile/eris/robot/synth/combative = 2,
	/mob/living/simple_animal/hostile/eris/robot/synth/pistol/heavy = 2,
	/mob/living/simple_animal/hostile/eris/robot/synth/pistol/sniper = 1,
	/mob/living/simple_animal/hostile/eris/robot/stalker/dual = 2,
	/mob/living/simple_animal/hostile/eris/robot/stalker/dual/plasma_cannon = 1,
))

GLOBAL_LIST_INIT(forgotten_breeds, list(
	/mob/living/simple_animal/hostile/eris/robot/forgotten/server = 8,
	/mob/living/simple_animal/hostile/eris/robot/forgotten/engineer = 6,
	/mob/living/simple_animal/hostile/eris/robot/forgotten/sentinel = 5,
	/mob/living/simple_animal/hostile/eris/robot/forgotten/drone = 10,
	/mob/living/simple_animal/hostile/eris/robot/forgotten/drone/sentinel = 6,
	/mob/living/simple_animal/hostile/eris/robot/forgotten/seeker = 1,
))

GLOBAL_LIST_INIT(daskvey_breeds, list(
	/mob/living/simple_animal/hostile/eris/daskvey/weakling = 10,
	/mob/living/simple_animal/hostile/eris/daskvey/swordsman = 10,
	/mob/living/simple_animal/hostile/eris/daskvey/cleaver = 6,
	/mob/living/simple_animal/hostile/eris/daskvey/laser = 4,
	/mob/living/simple_animal/hostile/eris/daskvey/shield = 4,
	/mob/living/simple_animal/hostile/eris/daskvey/halberd = 4,
	/mob/living/simple_animal/hostile/eris/daskvey/smg = 4,
	/mob/living/simple_animal/hostile/eris/daskvey/plasma = 3,
	/mob/living/simple_animal/hostile/eris/daskvey/orb_shooter = 4,
	/mob/living/simple_animal/hostile/eris/daskvey/orb_master = 2,
	/mob/living/simple_animal/hostile/eris/daskvey/rifle = 2,
	/mob/living/simple_animal/hostile/eris/daskvey/shell_hound = 5,
))

GLOBAL_LIST_INIT(psi_breeds, list(
	/mob/living/simple_animal/hostile/eris/psi/devourer = 10,
	/mob/living/simple_animal/hostile/eris/psi/ponderous = 8,
	/mob/living/simple_animal/hostile/eris/psi/licker = 8,
	/mob/living/simple_animal/hostile/eris/psi/memory = 6,
	/mob/living/simple_animal/hostile/eris/psi/memory_eater = 6,
	/mob/living/simple_animal/hostile/eris/psi/thought_melter = 8,
	/mob/living/simple_animal/hostile/eris/psi/pus_maggot = 8,
	/mob/living/simple_animal/hostile/eris/psi/hovering_nightmare = 5,
	/mob/living/simple_animal/hostile/eris/psi/flesh_tower = 4,
	/mob/living/simple_animal/hostile/eris/psi/debuffer = 4,
	/mob/living/simple_animal/hostile/eris/psi/mind_gazer = 1,
	/mob/living/simple_animal/hostile/eris/psi/ash_wendigo = 1,
	/mob/living/simple_animal/hostile/eris/psi/cerebral_crusher = 2,
	/mob/living/simple_animal/hostile/eris/psi/pack_runner = 8,
	/mob/living/simple_animal/hostile/eris/psi/crimson_jelly = 2,
	/mob/living/simple_animal/hostile/eris/psi/crimson_jelly/pitch_horror = 1,
))

/// Beasts roam alone or with their own kind
GLOBAL_LIST_INIT(beast_breeds, list(
	/mob/living/simple_animal/hostile/eris/beast/bear = 5,
	/mob/living/simple_animal/hostile/eris/beast/bear/brown = 5,
	/mob/living/simple_animal/hostile/eris/beast/bats = 6,
	/mob/living/simple_animal/hostile/eris/beast/giant_snake = 3,
	/mob/living/simple_animal/hostile/eris/beast/panther = 4,
	/mob/living/simple_animal/hostile/eris/beast/samak = 4,
	/mob/living/simple_animal/hostile/eris/beast/diyaab = 6,
	/mob/living/simple_animal/hostile/eris/beast/shantak = 6,
	/mob/living/simple_animal/hostile/eris/beast/viper = 6,
	/mob/living/simple_animal/hostile/eris/beast/tengolo_brute = 6,
	/mob/living/simple_animal/hostile/eris/beast/tengolo_stalker = 4,
	/mob/living/simple_animal/hostile/eris/beast/tengolo_charger = 6,
	/mob/living/simple_animal/hostile/eris/beast/hell_diver = 4,
	/mob/living/simple_animal/hostile/eris/beast/frog = 5,
	/mob/living/simple_animal/hostile/eris/beast/jelly = 5,
	/mob/living/simple_animal/hostile/eris/beast/jelly/bloat = 3,
	/mob/living/simple_animal/hostile/eris/beast/mycus = 4,
	/mob/living/simple_animal/hostile/eris/beast/folken = 4,
	/mob/living/simple_animal/hostile/eris/beast/mimic = 3,
	/mob/living/simple_animal/hostile/eris/beast/sargoyle = 2,
	/mob/living/simple_animal/hostile/eris/tame/farwa = 2,
	/mob/living/simple_animal/hostile/eris/beast/bear/polar = 4,
	/mob/living/simple_animal/hostile/eris/beast/bear/combat = 1,
	/mob/living/simple_animal/hostile/eris/beast/render_yearling = 2,
	/mob/living/simple_animal/hostile/eris/beast/mycus/alt = 2,
	/mob/living/simple_animal/hostile/eris/beast/folken/alt = 2,
	/mob/living/simple_animal/hostile/eris/beast/tomato = 4,
	/mob/living/simple_animal/hostile/eris/beast/pine = 3,
	/mob/living/simple_animal/hostile/eris/beast/creature = 2,
))

GLOBAL_LIST_INIT(carp_breeds, list(
	/mob/living/simple_animal/hostile/eris/beast/carp/spawn = 8,
	/mob/living/simple_animal/hostile/eris/beast/carp = 10,
	/mob/living/simple_animal/hostile/eris/beast/carp/pike = 3,
	/mob/living/simple_animal/hostile/eris/beast/carp/shark = 1,
))

GLOBAL_LIST_INIT(church_golem_breeds, list(
	/mob/living/simple_animal/hostile/eris/robot/church/pawn = 10,
	/mob/living/simple_animal/hostile/eris/robot/church/knight = 4,
	/mob/living/simple_animal/hostile/eris/robot/church/bishop = 4,
	/mob/living/simple_animal/hostile/eris/robot/church/rook = 2,
))

GLOBAL_LIST_INIT(herd_breeds, list(
	/mob/living/simple_animal/hostile/eris/tame/tatonka = 6,
	/mob/living/simple_animal/hostile/eris/tame/clucker = 8,
	/mob/living/simple_animal/hostile/eris/tame/cerberus = 4,
	/mob/living/simple_animal/hostile/eris/beast/tahca = 6,
	/mob/living/simple_animal/hostile/eris/beast/hakhma = 5,
	/mob/living/simple_animal/hostile/eris/beast/gaslamp = 3,
	/mob/living/simple_animal/hostile/eris/beast/hippo = 2,
	/mob/living/simple_animal/hostile/eris/tame/shroomling = 3,
	/mob/living/simple_animal/hostile/eris/tame/mold_slime = 2,
	/mob/living/simple_animal/hostile/eris/tame/nanobot = 1,
))

/// What can turn up as the one big thing of a round, by weight
GLOBAL_LIST_INIT(wildlife_bosses, list(
	/mob/living/simple_animal/hostile/eris/roach/kaiser = 10,
	/mob/living/simple_animal/hostile/eris/spider/nurse/queen = 10,
	/mob/living/simple_animal/hostile/eris/spider/fortress/emperor = 10,
	/mob/living/simple_animal/hostile/eris/ameridian/titan = 6,
	/mob/living/simple_animal/hostile/eris/beast/render = 8,
	/mob/living/simple_animal/hostile/eris/beast/render/chunks = 3,
	/mob/living/simple_animal/hostile/eris/beast/nightmare = 6,
	/mob/living/simple_animal/hostile/eris/beast/hell_pig = 6,
	/mob/living/simple_animal/hostile/eris/beast/hell_pig/wendigo = 4,
	/mob/living/simple_animal/hostile/eris/beast/croaker_lord = 5,
	/mob/living/simple_animal/hostile/eris/beast/bear/mukwah = 5,
	/mob/living/simple_animal/hostile/eris/vox/pigjockey = 4,
	/mob/living/simple_animal/hostile/eris/robot/synth/ripley = 4,
	/mob/living/simple_animal/hostile/eris/psi/flesh_behemoth = 3,
	/mob/living/simple_animal/hostile/eris/psi/ploge = 2,
	/mob/living/simple_animal/hostile/eris/robot/synth/ripley/phazon = 3,
	/mob/living/simple_animal/hostile/eris/robot/data_star = 1,
	/mob/living/simple_animal/hostile/eris/psi/king = 2,
	/mob/living/simple_animal/hostile/eris/psi/king/hound = 2,
	/mob/living/simple_animal/hostile/eris/psi/flesh_behemoth/baron = 1,
	/mob/living/simple_animal/hostile/eris/psi/mind_gazer/viscount = 1,
	/mob/living/simple_animal/hostile/eris/psi/ash_wendigo/duke = 1,
	/mob/living/simple_animal/hostile/eris/psi/cerebral_crusher/marshal = 1,
	/mob/living/simple_animal/hostile/eris/psi/crimson_jelly/jester = 1,
	/mob/living/simple_animal/hostile/eris/psi/crimson_jelly/pitch_horror/steward = 1,
	/mob/living/simple_animal/hostile/eris/daskvey/daskvey = 1,
	/mob/living/simple_animal/hostile/eris/beast/bear/hudson = 3,
	/mob/living/simple_animal/hostile/eris/beast/render/malformed = 4,
	/mob/living/simple_animal/hostile/eris/beast/render/wasp_queen = 4,
	/mob/living/simple_animal/hostile/eris/beast/nightmare/dream_daemon = 4,
	/mob/living/simple_animal/hostile/eris/beast/hell_pig/slepnir = 4,
	/mob/living/simple_animal/hostile/eris/beast/carp/great_white = 3,
	/mob/living/simple_animal/hostile/eris/tame/cerberus/chimera/luna = 1,
	/mob/living/simple_animal/hostile/eris/tame/cerberus/chimera/solis = 1,
))

// ***************************************
// *********** Building drones
// ***************************************
/datum/crafting_recipe/eris/drone
	category = CAT_ROBOT
	time = 20 SECONDS

/datum/crafting_recipe/eris/drone/roomba
	result = /mob/living/simple_animal/hostile/eris/tame/drone/roomba
	reqs = list(/obj/item/circuitboard = 1, /obj/item/cell = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 5, /obj/item/stack/sheet/mineral/silver = 2, /obj/item/stack/sheet/mineral/gold = 1, /obj/item/stack/cable_coil = 5)
	tool_behaviors = list(TOOL_WELDER, TOOL_WRENCH, TOOL_SCREWDRIVER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/drone/sword
	result = /mob/living/simple_animal/hostile/eris/tame/drone/sword
	reqs = list(/obj/item/circuitboard = 1, /obj/item/cell = 1, /obj/item/robot_parts/l_arm = 1, /obj/item/robot_parts/r_arm = 1, /obj/item/robot_parts/l_leg = 1, /obj/item/robot_parts/r_leg = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 3, /obj/item/stack/sheet/mineral/silver = 2, /obj/item/stack/sheet/mineral/gold = 1, /obj/item/stack/cable_coil = 10, /obj/item/stack/sheet/plasteel = 4, /obj/item/weapon/makeshift/junkblade = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_WRENCH, TOOL_SCREWDRIVER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/drone/mantis
	result = /mob/living/simple_animal/hostile/eris/tame/drone/mantis
	reqs = list(/obj/item/circuitboard = 1, /obj/item/cell = 1, /obj/item/robot_parts/l_arm = 1, /obj/item/robot_parts/r_arm = 1, /obj/item/robot_parts/l_leg = 1, /obj/item/robot_parts/r_leg = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 3, /obj/item/stack/sheet/mineral/silver = 2, /obj/item/stack/sheet/mineral/gold = 1, /obj/item/stack/cable_coil = 10, /obj/item/stack/sheet/plasteel = 7, /obj/item/weapon/makeshift/junkblade = 2)
	tool_behaviors = list(TOOL_WELDER, TOOL_WRENCH, TOOL_SCREWDRIVER, TOOL_MULTITOOL)

/datum/crafting_recipe/eris/drone/hammer
	result = /mob/living/simple_animal/hostile/eris/tame/drone/hammer
	reqs = list(/obj/item/circuitboard = 1, /obj/item/cell = 1, /obj/item/robot_parts/l_arm = 1, /obj/item/robot_parts/r_arm = 1, /obj/item/robot_parts/l_leg = 1, /obj/item/robot_parts/r_leg = 1, /obj/item/stack/sheet/metal = 10, /obj/item/stack/sheet/mineral/plastic = 3, /obj/item/stack/sheet/mineral/silver = 2, /obj/item/stack/sheet/mineral/gold = 1, /obj/item/stack/cable_coil = 10, /obj/item/stack/sheet/plasteel = 7, /obj/item/weapon/twohanded/makeshift_axe/homewrecker = 1)
	tool_behaviors = list(TOOL_WELDER, TOOL_WRENCH, TOOL_SCREWDRIVER, TOOL_MULTITOOL)
