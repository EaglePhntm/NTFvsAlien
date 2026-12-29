/// How long a victim is safe from being held by another web after one lets go
#define WEB_HOLD_COOLDOWN 5 SECONDS
#define COOLDOWN_WEB_HOLD "web_hold"
#define COOLDOWN_WEB_THORNS "web_thorns"
#define COOLDOWN_WEB_TRIP "web_trip"
#define COOLDOWN_WEB_DOZE "web_doze"
#define COOLDOWN_WEB_EMP "web_emp"
#define COOLDOWN_WEB_EMP_BURN "web_emp_burn"
/// How long a web leaves a machine or exoskeleton alone after tripping or grabbing it
#define WEB_MACHINE_COOLDOWN 15 SECONDS
/// How many resin webs in a row behind a web strengthen it
#define WEB_SUPPORT_REACH 2
/// The most resin webs that can strengthen one web, and what each adds
#define WEB_SUPPORT_MAX 4
#define WEB_SUPPORT_BONUS 0.1

/**
 * Resin webs
 *
 * Laid over weeds by builders. Anyone can walk through them; what happens to them depends on the web.
 * They join up with each other and with any wall next to them.
 *
 * Plain resin webs strengthen the other kinds: each web counts the resin webs in a straight line from
 * each of its four sides, up to two deep, and gets 10% stronger for each, up to 40%.
 */
/obj/alien/resin/sticky/web
	name = RESIN_WEB
	desc = "Strands of hardened resin, strung tight across the floor."
	icon = 'ntf_modular/icons/Xeno/xeno_webs.dmi'
	icon_state = "web1-0"
	base_icon_state = "web"
	max_integrity = 40
	destroy_sound = SFX_ALIEN_RESIN_BREAK
	ignore_weed_destruction = FALSE
	slow_amt = 1.5
	obj_flags = CAN_BE_HIT|PROJ_IGNORE_DENSITY
	allow_pass_flags = PASS_PROJECTILE
	coverage = 5
	smoothing_flags = SMOOTH_BITMASK
	smoothing_groups = list(SMOOTH_GROUP_XENO_WEBS)
	canSmoothWith = list(
		SMOOTH_GROUP_XENO_WEBS,
		SMOOTH_GROUP_XENO_STRUCTURES,
		SMOOTH_GROUP_CLOSED_TURFS,
		SMOOTH_GROUP_WALLS,
		SMOOTH_GROUP_MINERAL_STRUCTURES,
	)
	/// How long it holds a victim that walks in. Zero to never hold.
	var/hold_time = 0
	/// Chance to catch something thrown over it
	var/catch_chance = 0
	/// Bullets that get through keep this much of their speed and damage
	var/bullet_drag = 1
	/// How much stronger the resin webs behind it make this web: 1 with none
	var/support = 1

/obj/alien/resin/sticky/web/Initialize(mapload, _hivenumber)
	. = ..()
	// Xenos already can't build on a tile with resin on it. This stops everything else that could put two webs on one.
	for(var/obj/alien/resin/sticky/web/other in loc)
		if(other != src && !QDELETED(other))
			return INITIALIZE_HINT_QDEL
	if(is_support())
		update_supported()
	else
		update_support()

/obj/alien/resin/sticky/web/Destroy()
	if(is_support())
		update_supported()
	return ..()

/// Plain resin webs lend their strength to the other kinds and get none themselves
/obj/alien/resin/sticky/web/proc/is_support()
	return type == /obj/alien/resin/sticky/web

/// Counts the resin webs behind this one
/obj/alien/resin/sticky/web/proc/update_support()
	var/count = 0
	for(var/direction in GLOB.cardinals)
		var/turf/spot = loc
		for(var/i in 1 to WEB_SUPPORT_REACH)
			spot = get_step(spot, direction)
			var/obj/alien/resin/sticky/web/web = locate() in spot
			if(!web || QDELETED(web) || !web.is_support() || web.hivenumber != hivenumber)
				break
			count++
	support = 1 + min(count, WEB_SUPPORT_MAX) * WEB_SUPPORT_BONUS

/// Tells the webs this one could be strengthening that it came or went
/obj/alien/resin/sticky/web/proc/update_supported()
	for(var/direction in GLOB.cardinals)
		var/turf/spot = loc
		for(var/i in 1 to WEB_SUPPORT_REACH)
			spot = get_step(spot, direction)
			var/obj/alien/resin/sticky/web/web = locate() in spot
			if(!web)
				break
			if(!web.is_support())
				web.update_support()
				break

/obj/alien/resin/sticky/web/examine(mob/user)
	. = ..()
	if(isxeno(user) && support > 1)
		. += span_xenonotice("The resin webs behind it make it [round((support - 1) * 100, 1)]% stronger.")

/obj/alien/resin/sticky/web/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	return ..(damage_amount / support, damage_type, armor_type, effects, attack_dir, armour_penetration, blame_mob)

/obj/alien/resin/sticky/web/get_slowdown(atom/movable/crosser)
	return slow_amt * support

/obj/alien/resin/sticky/web/can_affect(atom/movable/crosser)
	. = ..()
	if(!. || !isvehicle(crosser))
		return
	var/obj/vehicle/vehicle = crosser
	for(var/mob/driver as anything in vehicle.return_drivers())
		if(issamexenohive(driver))
			return FALSE
	if(istype(vehicle, /obj/vehicle/sealed/mecha/modular))
		var/obj/vehicle/sealed/mecha/modular/jumper = vehicle
		return !jumper.jumping
	if(ismecha(vehicle))
		var/obj/vehicle/sealed/mecha/mech = vehicle
		return !mech.phasing

/obj/alien/resin/sticky/web/set_smoothed_icon_state(new_junction)
	smoothing_junction = new_junction
	// Two drawings of each shape, picked by place, so a big patch doesn't look like a pattern.
	icon_state = "[base_icon_state][(((x * 13 + y * 7 + x * y) >> 1) & 1) + 1]-[new_junction]"

/obj/alien/resin/sticky/web/update_icon(updates)
	. = ..()
	if(obj_integrity <= max_integrity * 0.5)
		add_filter("web_torn", 1, alpha_mask_filter(icon = icon('ntf_modular/icons/Xeno/xeno_webs.dmi', "torn_mask")))
	else
		remove_filter("web_torn")

/obj/alien/resin/sticky/web/fire_act(burn_level)
	if(QDELETED(src)) // The same fire can burn the weeds from under it first.
		return
	return ..()

/obj/alien/resin/sticky/web/on_loc_entered(datum/source, atom/movable/crosser)
	if(crosser.throwing && isitem(crosser))
		if(catch_chance && !issamexenohive(crosser) && prob(catch_chance))
			crosser.set_throwing(FALSE)
			visible_message(span_warning("\The [crosser] gets caught in [src]!"), null, null, 5)
		return
	. = ..()
	if(!can_affect(crosser))
		return
	if(isliving(crosser))
		snare(crosser)
	else
		snare_vehicle(crosser)

/// What happens to a vehicle that drives into the web, besides being slowed
/obj/alien/resin/sticky/web/proc/snare_vehicle(obj/vehicle/vehicle)
	return

/// What happens to someone who walks into the web, besides being slowed
/obj/alien/resin/sticky/web/proc/snare(mob/living/victim)
	if(!hold_time || victim.lying_angle || TIMER_COOLDOWN_RUNNING(victim, COOLDOWN_WEB_HOLD))
		return
	TIMER_COOLDOWN_START(victim, COOLDOWN_WEB_HOLD, hold_time + WEB_HOLD_COOLDOWN)
	victim.Immobilize(hold_time * support)
	playsound(src, SFX_ALIEN_RESIN_MOVE, 25, TRUE, MEDIUM_SOUND_RANGE)
	to_chat(victim, span_danger("[src] grabs hold of you!"))

/obj/alien/resin/sticky/web/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	if(proj.firer && issamexenohive(proj.firer) && src != proj.original_target)
		return FALSE
	. = ..()
	if(. || uncrossing || bullet_drag >= 1)
		return
	// Never below half of its first speed, so rows of webs don't add up forever.
	if(proj.projectile_speed * bullet_drag < proj.ammo.shell_speed * 0.5)
		return
	proj.projectile_speed *= bullet_drag
	proj.damage *= bullet_drag

/// Heals its hive a little while they are on it, even if they were just hurt.
/obj/alien/resin/sticky/web/healing
	name = HEALING_WEB
	desc = "Soft, glistening strands dotted with glowing pods. They stir when you look away."
	icon_state = "web_healing1-0"
	base_icon_state = "web_healing"
	slow_amt = 1
	light_range = 1.5
	light_power = 0.4
	light_color = "#59c18c"
	/// Share of a xeno's maximum health healed each second
	var/heal_per_second = 0.01

/obj/alien/resin/sticky/web/healing/Initialize(mapload, _hivenumber)
	. = ..()
	if(locate(/mob/living/carbon/xenomorph) in loc)
		START_PROCESSING(SSobj, src)

/obj/alien/resin/sticky/web/healing/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/obj/alien/resin/sticky/web/healing/on_loc_entered(datum/source, atom/movable/crosser)
	. = ..()
	if(isxeno(crosser))
		START_PROCESSING(SSobj, src)

/obj/alien/resin/sticky/web/healing/process(seconds_per_tick)
	var/occupied = FALSE
	for(var/mob/living/carbon/xenomorph/patient in loc)
		occupied = TRUE
		if(patient.stat == DEAD || patient.is_on_fire() || !issamexenohive(patient) || HAS_TRAIT(patient, TRAIT_NOHEALTHREGEN))
			continue
		var/amount = patient.maxHealth * heal_per_second * support * seconds_per_tick
		HEAL_XENO_DAMAGE(patient, amount, TRUE)
		patient.updatehealth()
	if(!occupied)
		return PROCESS_KILL

/// Stops some bullets and slows the rest, smothers fire on it, and doesn't let a flamer's stream past.
/// Its heavy cords are at their worst for mechs: they slow them, trip them and grab their legs.
/obj/alien/resin/sticky/web/armored
	name = ARMORED_WEB
	desc = "Thick cords plated with bone, the gaps between them filled with overlapping scales."
	icon_state = "web_armored1-0"
	base_icon_state = "web_armored"
	max_integrity = 200
	ignore_weed_destruction = TRUE // Or it would go with the weeds that burn under it.
	slow_amt = 1
	coverage = 50
	bullet_drag = 0.7
	soft_armor = list(MELEE = 20, BULLET = 50, LASER = 45, ENERGY = 45, BOMB = 20, BIO = 100, FIRE = 90, ACID = 20)

	/// How much it slows a mech
	var/mech_slowdown = 4
	/// Chance to trip a modular mech on legs, before the mech's own stability
	var/mech_trip_chance = 12
	/// Chance to grab a mech
	var/mech_grab_chance = 15
	/// Chance for a held mech to tear free with each pull, a second apart. The last pull always works.
	var/mech_escape_chance = 35
	var/mech_max_pulls = 4
	/// The mech it's holding on to
	var/obj/vehicle/sealed/mecha/held_mech
	/// Pulls the held mech has made
	var/pulls = 0
	COOLDOWN_DECLARE(pull_cooldown)

/obj/alien/resin/sticky/web/armored/Destroy()
	release_mech()
	return ..()

/obj/alien/resin/sticky/web/armored/get_slowdown(atom/movable/crosser)
	return ismecha(crosser) ? mech_slowdown * support : ..()

/obj/alien/resin/sticky/web/armored/snare_vehicle(obj/vehicle/vehicle)
	if(!ismecha(vehicle))
		return
	if(istype(vehicle, /obj/vehicle/sealed/mecha/modular))
		var/obj/vehicle/sealed/mecha/modular/walker = vehicle
		if(walker.flipped)
			return
		// Wheels and tracks have nothing to trip over.
		for(var/obj/item/mech_part/legs/leg as anything in walker.get_leg_parts())
			if(!leg.trips_when_damaged)
				continue
			if(!TIMER_COOLDOWN_RUNNING(walker, COOLDOWN_WEB_TRIP))
				INVOKE_ASYNC(src, PROC_REF(trip_mech), walker)
			break
		if(walker.flipped)
			return
	if(!held_mech && !TIMER_COOLDOWN_RUNNING(vehicle, COOLDOWN_WEB_HOLD) && prob(mech_grab_chance * support))
		grab_mech(vehicle)

/obj/alien/resin/sticky/web/armored/proc/trip_mech(obj/vehicle/sealed/mecha/modular/walker)
	if(walker.try_topple(mech_trip_chance * support, "catches its feet in [src]", MECH_FLIP_FRONT))
		TIMER_COOLDOWN_START(walker, COOLDOWN_WEB_TRIP, WEB_MACHINE_COOLDOWN)

/// Holds a mech in place until it pulls itself free
/obj/alien/resin/sticky/web/armored/proc/grab_mech(obj/vehicle/sealed/mecha/mech)
	TIMER_COOLDOWN_START(mech, COOLDOWN_WEB_HOLD, WEB_MACHINE_COOLDOWN)
	held_mech = mech
	pulls = 0
	COOLDOWN_START(src, pull_cooldown, 1 SECONDS)
	RegisterSignal(mech, COMSIG_VEHICLE_MOVE, PROC_REF(on_mech_pull))
	RegisterSignal(mech, COMSIG_MOVABLE_MOVED, PROC_REF(on_mech_moved))
	RegisterSignal(mech, COMSIG_QDELETING, PROC_REF(release_mech))
	playsound(src, SFX_ALIEN_RESIN_MOVE, 40, TRUE, MEDIUM_SOUND_RANGE)
	to_chat(mech.occupants, span_danger("[src] wraps around [mech] and holds it! Keep moving to tear free."))

/// The driver tries to move: each try, a second apart, may tear it free for the next step
/obj/alien/resin/sticky/web/armored/proc/on_mech_pull(datum/source, mob/user, direction)
	SIGNAL_HANDLER
	. = COMPONENT_DRIVER_BLOCK_MOVE
	if(!COOLDOWN_FINISHED(src, pull_cooldown))
		return
	COOLDOWN_START(src, pull_cooldown, 1 SECONDS)
	pulls++
	playsound(src, SFX_ALIEN_RESIN_MOVE, 30, TRUE, MEDIUM_SOUND_RANGE)
	if(pulls < mech_max_pulls && !prob(mech_escape_chance / support))
		return
	to_chat(held_mech.occupants, span_notice("[held_mech] tears free of [src]."))
	release_mech()

/// Something else moved it off the web
/obj/alien/resin/sticky/web/armored/proc/on_mech_moved(datum/source)
	SIGNAL_HANDLER
	if(held_mech.loc != loc)
		release_mech()

/obj/alien/resin/sticky/web/armored/proc/release_mech()
	SIGNAL_HANDLER
	if(!held_mech)
		return
	UnregisterSignal(held_mech, list(COMSIG_VEHICLE_MOVE, COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	held_mech = null

/obj/alien/resin/sticky/web/armored/fire_act(burn_level)
	. = ..()
	for(var/obj/fire/flame in loc)
		flame.burn_ticks = min(flame.burn_ticks, 1) // It goes out by itself the next time it burns.

/// Tears at anyone who walks in, and snags them for a moment.
/obj/alien/resin/sticky/web/thorny
	name = THORNY_WEB
	desc = "Dark strands bristling with hooked barbs. Something's blood is still on them."
	icon_state = "web_thorny1-0"
	base_icon_state = "web_thorny"
	max_integrity = 60
	slow_amt = 1.5
	hold_time = 0.6 SECONDS
	catch_chance = 40
	/// Damage to whoever walks in
	var/thorn_damage = 15

/obj/alien/resin/sticky/web/thorny/snare(mob/living/victim)
	. = ..()
	if(TIMER_COOLDOWN_RUNNING(victim, COOLDOWN_WEB_THORNS))
		return
	TIMER_COOLDOWN_START(victim, COOLDOWN_WEB_THORNS, 1 SECONDS)
	var/zone = pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	victim.apply_damage(thorn_damage * support, BRUTE, zone, MELEE, TRUE, updating_health = TRUE)
	prick(victim, zone)
	playsound(src, 'sound/effects/barbed_wire_movement.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)

/// What's on the thorns, for the kinds that have something
/obj/alien/resin/sticky/web/thorny/proc/prick(mob/living/victim, zone)
	return

/// Scratches up light vehicles. Good armor shrugs it off, and so do TGMC's mechs.
/obj/alien/resin/sticky/web/thorny/snare_vehicle(obj/vehicle/vehicle)
	if(istype(vehicle, /obj/vehicle/sealed/mecha/combat/greyscale) || vehicle.soft_armor.getRating(MELEE) > 50)
		return
	if(TIMER_COOLDOWN_RUNNING(vehicle, COOLDOWN_WEB_THORNS))
		return
	TIMER_COOLDOWN_START(vehicle, COOLDOWN_WEB_THORNS, 1 SECONDS)
	if(istype(vehicle, /obj/vehicle/sealed/mecha/modular)) // The thorns are on the ground, so they get the legs.
		var/obj/vehicle/sealed/mecha/modular/walker = vehicle
		var/list/legs = walker.get_leg_parts()
		if(!length(legs))
			return
		var/obj/item/mech_part/legs/leg = pick(legs)
		walker.pending_hit_zone = leg == walker.left_leg ? BODY_ZONE_L_LEG : BODY_ZONE_R_LEG
	vehicle.take_damage(thorn_damage * support, BRUTE, MELEE)
	playsound(src, 'sound/effects/barbed_wire_movement.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)

/// Small scratches, but the venom keeps working afterwards. Biological protection weakens it, and anti-toxins treat it.
/obj/alien/resin/sticky/web/thorny/poison
	name = POISON_WEB
	desc = "Dark strands bristling with hooked barbs, each with a bead of yellow-green venom at its tip."
	icon_state = "web_thorny_poison1-0"
	base_icon_state = "web_thorny_poison"
	thorn_damage = 5
	/// Toxin damage the venom does every 2 seconds
	var/venom_damage = 2.5

/obj/alien/resin/sticky/web/thorny/poison/prick(mob/living/victim, zone)
	if(!ishuman(victim) || isrobot(victim) || issynth(victim))
		return
	var/damage = venom_damage * support * (100 - victim.get_soft_armor(BIO, zone)) / 100
	if(damage > 0)
		victim.apply_status_effect(/datum/status_effect/web_venom, damage)

/// Toxin damage over time. More pricks make it last longer, not hurt more at once.
/datum/status_effect/web_venom
	id = "web_venom"
	duration = 10 SECONDS
	tick_interval = 2 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null
	/// Damage each tick
	var/damage = 0
	/// The longest that pricks can stretch it to
	var/max_duration = 30 SECONDS

/datum/status_effect/web_venom/on_creation(mob/living/new_owner, new_damage)
	damage = new_damage
	return ..()

/datum/status_effect/web_venom/on_apply()
	if(owner.stat == DEAD)
		return FALSE
	to_chat(owner, span_warning("Your leg burns where the thorns pricked it. They were venomous!"))
	return TRUE

/datum/status_effect/web_venom/refresh()
	duration = min(duration + initial(duration), world.time + max_duration)

/datum/status_effect/web_venom/tick(delta_time)
	if(owner.stat == DEAD)
		qdel(src)
		return
	owner.adjustToxLoss(damage)

/**
 * Small scratches that make you drowsy: slower, blurry-eyed and short of breath for a few seconds.
 *
 * It wears people down but never wins the fight by itself. Neither the drowsiness nor the stamina loss
 * adds up past a low cap, and only several pricks in a short time make someone doze off, briefly, after
 * which they're safe from that for a good while.
 */
/obj/alien/resin/sticky/web/thorny/sleepy
	name = SLEEPY_WEB
	desc = "Dark strands bristling with hooked barbs, tufted with soft white down. It smells sweet, and it gets everywhere."
	icon_state = "web_thorny_sleepy1-0"
	base_icon_state = "web_thorny_sleepy"
	thorn_damage = 5
	/// How drowsy a prick makes someone. Pricks don't add up. Each point slows them and wears off in 2 seconds.
	var/drowsiness = 3
	/// Stamina lost with each prick, and the most stamina loss these thorns can bring someone to
	var/stamina_loss = 15
	var/stamina_loss_cap = 60

/obj/alien/resin/sticky/web/thorny/sleepy/prick(mob/living/victim, zone)
	if(!iscarbon(victim) || isrobot(victim) || issynth(victim))
		return
	if(!prob(100 - victim.get_soft_armor(BIO, zone)))
		return
	victim.drowzy(drowsiness)
	victim.adjustStaminaLoss(clamp(stamina_loss * support, 0, max(stamina_loss_cap - victim.getStaminaLoss(), 0)))
	if(ishuman(victim) && !TIMER_COOLDOWN_RUNNING(victim, COOLDOWN_WEB_DOZE) && !victim.IsSleeping())
		victim.apply_status_effect(/datum/status_effect/web_drowse)

/// Counts sleepy pricks. The last one makes the owner doze off for a moment.
/datum/status_effect/web_drowse
	id = "web_drowse"
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null
	/// Pricks so far
	var/pricks = 1
	/// Pricks it takes, each within the duration of the one before
	var/pricks_to_doze = 4
	var/doze_time = 2 SECONDS
	/// How long the owner is safe from dozing off again
	var/immunity_time = 45 SECONDS

/datum/status_effect/web_drowse/on_apply()
	to_chat(owner, span_warning("The thorns leave your legs feeling numb and heavy."))
	return TRUE

/datum/status_effect/web_drowse/refresh()
	. = ..()
	pricks++
	if(pricks < pricks_to_doze)
		if(pricks == pricks_to_doze - 1)
			to_chat(owner, span_userdanger("You can barely keep your eyes open! Get away from those thorns!"))
		return
	TIMER_COOLDOWN_START(owner, COOLDOWN_WEB_DOZE, immunity_time)
	to_chat(owner, span_userdanger("You doze off for a moment..."))
	owner.Sleeping(doze_time)
	qdel(src)

/// Small scratches, and a light EMP for whoever or whatever passes over: guns, cells, radios, robots, mechs and tanks.
/obj/alien/resin/sticky/web/thorny/emp
	name = EMP_WEB
	desc = "Dark strands bristling with bright blue barbs. Sparks crawl from tip to tip."
	icon_state = "web_thorny_emp1-0"
	base_icon_state = "web_thorny_emp"
	thorn_damage = 5
	/// How long a robot's body is safe from burning again. Its gear gets no such break.
	var/robot_burn_cooldown = 10 SECONDS

/// Pulses each time something passes into it, however soon after the last one, but not while something stays put on it.
/// Armor that stops the thorns doesn't stop the pulse.
/obj/alien/resin/sticky/web/thorny/emp/on_loc_entered(datum/source, atom/movable/crosser)
	. = ..()
	if(!QDELETED(crosser) && can_affect(crosser))
		pulse(crosser)

/obj/alien/resin/sticky/web/thorny/emp/proc/pulse(atom/movable/target)
	if(TIMER_COOLDOWN_RUNNING(target, COOLDOWN_WEB_EMP)) // Something large drove into several webs with one step.
		return
	TIMER_COOLDOWN_START(target, COOLDOWN_WEB_EMP, 1)
	playsound(src, SFX_SPARKS, 35, TRUE, MEDIUM_SOUND_RANGE)
	if(!isrobot(target))
		target.emp_act(EMP_LIGHT)
		return
	// Every robotic limb burns separately, so a few steps in a row would kill a robot outright.
	if(!TIMER_COOLDOWN_RUNNING(target, COOLDOWN_WEB_EMP_BURN))
		TIMER_COOLDOWN_START(target, COOLDOWN_WEB_EMP_BURN, robot_burn_cooldown)
		target.emp_act(EMP_WEAK)
		return
	for(var/obj/gear in target.GetAllContents())
		gear.emp_act(EMP_WEAK)

/// Holds on to whoever walks in, and may drag them back when they try to leave. Hard to burn.
/// Worst for exoskeletons, whose weight does the rest: they are slowed more, held longer, and may trip.
/obj/alien/resin/sticky/web/sticky
	name = STICKY_WEB
	desc = "Glossy strands that twist in on themselves. Glue hangs off them in strings."
	icon_state = "web_sticky1-0"
	base_icon_state = "web_sticky"
	max_integrity = 60
	ignore_weed_destruction = TRUE
	slow_amt = 4
	hold_time = 1.5 SECONDS
	catch_chance = 100
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 100, FIRE = 75, ACID = 0)
	/// Chance to drag back someone who tries to leave
	var/pull_chance = 50
	/// How much it slows someone in an exoskeleton
	var/exoskeleton_slowdown = 7
	/// How much it slows vehicles: they're too heavy for it to do more
	var/vehicle_slowdown = 2
	/// How long it holds someone in an exoskeleton
	var/exoskeleton_hold_time = 2.5 SECONDS
	/// Chance to trip someone in an exoskeleton, before its weight
	var/exoskeleton_trip_chance = 15

/obj/alien/resin/sticky/web/sticky/Initialize(mapload, _hivenumber)
	. = ..()
	var/static/list/connections = list(
		COMSIG_ATOM_EXIT = PROC_REF(on_try_exit),
	)
	AddElement(/datum/element/connect_loc, connections)

/obj/alien/resin/sticky/web/sticky/get_slowdown(atom/movable/crosser)
	if(isvehicle(crosser))
		return vehicle_slowdown * support
	return get_exoskeleton(crosser) ? exoskeleton_slowdown * support : ..()

/// The exoskeleton `victim` is wearing, if any
/obj/alien/resin/sticky/web/sticky/proc/get_exoskeleton(mob/living/victim)
	if(!ishuman(victim))
		return
	var/mob/living/carbon/human/wearer = victim
	return wearer.get_power_frame()

/obj/alien/resin/sticky/web/sticky/snare(mob/living/victim)
	var/datum/power_frame/frame = get_exoskeleton(victim)
	if(!frame)
		return ..()
	if(!victim.lying_angle && !TIMER_COOLDOWN_RUNNING(victim, COOLDOWN_WEB_TRIP) && prob(exoskeleton_trip_chance * support * frame.trip_multiplier()))
		TIMER_COOLDOWN_START(victim, COOLDOWN_WEB_TRIP, WEB_MACHINE_COOLDOWN)
		INVOKE_ASYNC(frame, TYPE_PROC_REF(/datum/power_frame, fall_over), "web", src)
		return
	hold_time = exoskeleton_hold_time
	. = ..()
	hold_time = initial(hold_time)

/// Drags back someone leaving. Shares the hold's cooldown, so nobody is stuck for good.
/obj/alien/resin/sticky/web/sticky/on_try_exit(datum/source, atom/movable/leaving, direction, list/knownblockers)
	. = ..()
	if(. || !isliving(leaving) || leaving.pulledby || !can_affect(leaving))
		return
	var/mob/living/victim = leaving
	if(victim.lying_angle || TIMER_COOLDOWN_RUNNING(victim, "[COOLDOWN_WEB_HOLD]_pull"))
		return
	TIMER_COOLDOWN_START(victim, "[COOLDOWN_WEB_HOLD]_pull", WEB_HOLD_COOLDOWN)
	if(!prob(pull_chance * support))
		return
	victim.balloon_alert(victim, "pulled back!")
	playsound(src, SFX_ALIEN_RESIN_MOVE, 25, TRUE, MEDIUM_SOUND_RANGE)
	knownblockers += src
	return COMPONENT_ATOM_BLOCK_EXIT

/// Whether a web shields `target` from a wide stream coming from `source`. The web's own tile still burns.
/proc/fire_web_between(turf/source, turf/target)
	for(var/turf/step as anything in get_line(source, target) - list(source, target))
		if(step.has_fire_web())
			return TRUE
	return FALSE

/// Whether a flamer's stream ends at this turf because of a web
/turf/proc/has_fire_web()
	return !!(locate(/obj/alien/resin/sticky/web/armored) in src)

#undef WEB_HOLD_COOLDOWN
#undef COOLDOWN_WEB_HOLD
#undef COOLDOWN_WEB_THORNS
#undef COOLDOWN_WEB_TRIP
#undef COOLDOWN_WEB_DOZE
#undef COOLDOWN_WEB_EMP
#undef COOLDOWN_WEB_EMP_BURN
#undef WEB_MACHINE_COOLDOWN
#undef WEB_SUPPORT_REACH
#undef WEB_SUPPORT_MAX
#undef WEB_SUPPORT_BONUS
