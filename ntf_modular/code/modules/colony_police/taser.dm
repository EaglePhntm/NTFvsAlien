// Tasers fire a pair of prongs. While they're stuck in someone, holding down fire electrocutes them.
// Alt-click the taser to pull the prongs back. The victim can also click themselves to pull them out.

/// Wires longer than this snap back.
#define TASER_WIRE_LENGTH 8
#define TASER_PULSE_TIME (0.5 SECONDS)
/// Charge used per pulse. A full battery holds 600, and a shot costs 50.
#define TASER_PULSE_CHARGE 12
/// Stamina lost per pulse. Takes about 8 seconds to bring down someone fresh.
#define TASER_PULSE_STAMINA 10
/// How long someone stays down for after the last pulse.
#define TASER_COLLAPSE_TIME (6 SECONDS)
/// Being electrocuted this long without a break sets people on fire.
#define TASER_IGNITE_TIME (14 SECONDS)
#define TASER_MISFIRE_CHANCE 25
#define TASER_REMOVE_TIME (3 SECONDS)
/// Pulling prongs out is harder during a shock.
#define TASER_REMOVE_TIME_SHOCKED (6 SECONDS)

/datum/ammo/energy/taser_prongs
	name = "taser prongs"
	icon = 'ntf_modular/icons/effects/taser.dmi'
	icon_state = "prongs"
	hud_state = "taser"
	hud_state_empty = "battery_empty"
	damage = 5
	penetration = 10
	damage_type = STAMINA
	ammo_behavior_flags = AMMO_ENERGY|AMMO_SKIPS_ALIENS
	max_range = TASER_WIRE_LENGTH - 1
	accurate_range = TASER_WIRE_LENGTH - 1
	shell_speed = 1
	bullet_color = COLOR_VIVID_YELLOW

/datum/ammo/energy/taser_prongs/on_hit_mob(mob/target_mob, atom/movable/projectile/proj)
	var/obj/item/weapon/gun/energy/taser/taser = proj.shot_from
	if(istype(taser) && iscarbon(target_mob))
		taser.attach_prongs(target_mob)

/obj/item/weapon/gun/energy/taser
	/// The prongs stuck in somebody, if there are any.
	var/datum/taser_tether/tether
	/// Whether fire is being held down.
	var/trigger_held = FALSE

/obj/item/weapon/gun/energy/taser/Destroy()
	QDEL_NULL(tether)
	return ..()

/obj/item/weapon/gun/energy/taser/examine(mob/user)
	. = ..()
	if(tether)
		. += span_warning("Its prongs are stuck in [tether.victim]. Hold down fire to electrocute them, or alt-click it to pull the prongs back.")

/obj/item/weapon/gun/energy/taser/set_gun_user(mob/user)
	. = ..()
	if(tether && tether.user != gun_user)
		tether.retract("The prongs snap back into [src].")
	if(!gun_user)
		trigger_held = FALSE

/obj/item/weapon/gun/energy/taser/AltClick(mob/user)
	if(!tether || user != gun_user)
		return ..()
	tether.retract(span_notice("You pull the prongs back into [src]."))
	return TRUE

/obj/item/weapon/gun/energy/taser/start_fire(datum/source, atom/object, turf/location, control, params, bypass_checks = FALSE)
	var/list/modifiers = params2list(params)
	if(modifiers["alt"] || modifiers["ctrl"] || modifiers["shift"] || modifiers["middle"] || modifiers["right"])
		return
	if(gun_user.get_active_held_item() != src)
		return
	if(isitem(object) && object.loc == gun_user)
		return
	if(istype(object, /atom/movable/screen) && !istype(object, /atom/movable/screen/click_catcher))
		return
	trigger_held = TRUE
	if(tether)
		tether.start_tazing()
		return
	// Guns normally leave anyone next to you to melee code, which can't tell that fire is held down.
	if(isliving(object) && object != gun_user && gun_user.Adjacent(object))
		bypass_checks = TRUE
	return ..()

/obj/item/weapon/gun/energy/taser/stop_fire()
	trigger_held = FALSE
	tether?.stop_tazing()
	return ..()

/obj/item/weapon/gun/energy/taser/Fire()
	if(tether)
		return NONE
	return ..()

/obj/item/weapon/gun/energy/taser/attack(mob/living/M, mob/living/user, def_zone)
	if(tether)
		return TRUE
	if(M == user || user.a_intent == INTENT_HARM && !rounds)
		return ..()
	// Pressing the button already fired at them. This is only for clicks that didn't.
	if(world.time < last_fired + fire_delay || !able_to_fire(user))
		return TRUE
	set_target(M)
	Fire()
	reset_fire()
	return TRUE

/// Sticks the prongs into someone who was hit by them.
/obj/item/weapon/gun/energy/taser/proc/attach_prongs(mob/living/carbon/victim)
	if(tether || !gun_user || victim == gun_user || victim.stat == DEAD || (victim.status_flags & (GODMODE|INCORPOREAL)))
		return
	if(!victim.check_shields(COMBAT_PROJ_ATTACK, 5, ENERGY, TRUE))
		victim.visible_message(span_warning("The taser prongs bounce off [victim]'s shield!"))
		return
	tether = new(src, victim, gun_user)
	if(trigger_held)
		tether.start_tazing()

/// Takes charge out of the battery. Returns FALSE if there wasn't enough.
/obj/item/weapon/gun/energy/taser/proc/use_pulse_charge()
	var/obj/item/cell/lasgun/battery = length(chamber_items) ? chamber_items[current_chamber_position] : null
	if(!istype(battery) || battery.charge < TASER_PULSE_CHARGE)
		return FALSE
	adjust_current_rounds(battery, -TASER_PULSE_CHARGE)
	update_ammo_count()
	gun_user?.hud_used?.update_ammo_hud(src, get_ammo_list(), get_display_ammo_count())
	update_icon()
	return TRUE

/// The wires between a taser and whoever its prongs are stuck in.
/datum/taser_tether
	var/obj/item/weapon/gun/energy/taser/gun
	var/mob/living/carbon/victim
	var/mob/living/user
	var/datum/beam/wires
	var/mutable_appearance/prongs
	var/tazing = FALSE
	/// How long they've been electrocuted without a break.
	var/tazed_for = 0
	var/pulse_timer

/datum/taser_tether/New(obj/item/weapon/gun/energy/taser/gun, mob/living/carbon/victim, mob/living/user)
	src.gun = gun
	src.victim = victim
	src.user = user
	prongs = mutable_appearance('ntf_modular/icons/effects/taser.dmi', "prongs_stuck", ABOVE_MOB_LAYER)
	victim.add_overlay(prongs)
	draw_wires("wire")
	RegisterSignals(victim, list(COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_Z_CHANGED), PROC_REF(check_wires))
	RegisterSignals(user, list(COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_Z_CHANGED), PROC_REF(check_wires))
	RegisterSignals(victim, list(COMSIG_QDELETING, COMSIG_MOB_DEATH), PROC_REF(on_victim_gone))
	RegisterSignal(user, COMSIG_QDELETING, PROC_REF(on_victim_gone))
	RegisterSignal(user, COMSIG_MOB_LOGOUT, PROC_REF(stop_tazing))
	RegisterSignal(victim, COMSIG_MOB_CLICKON, PROC_REF(on_victim_click))
	log_combat(user, victim, "stuck taser prongs in", gun)
	victim.visible_message(span_danger("[user]'s taser prongs stick into [victim]!"), span_userdanger("Taser prongs stick into you! Click yourself to pull them out."))
	to_chat(user, span_notice("The prongs are stuck in [victim]. Hold down fire to electrocute them. Alt-click [gun] to pull the prongs back."))

/datum/taser_tether/Destroy()
	stop_tazing()
	QDEL_NULL(wires)
	victim?.cut_overlay(prongs)
	if(gun?.tether == src)
		gun.tether = null
	gun = null
	victim = null
	user = null
	return ..()

/datum/taser_tether/proc/draw_wires(icon_state)
	QDEL_NULL(wires)
	wires = user.beam(victim, 'ntf_modular/icons/effects/taser.dmi', icon_state, animate = FALSE, beam_layer = ABOVE_MOB_LAYER)

/// Ends it and pulls the prongs back.
/datum/taser_tether/proc/retract(message)
	if(QDELETED(src))
		return
	if(message)
		to_chat(user, span_warning(message))
	if(!QDELETED(victim))
		victim.visible_message(span_notice("The taser prongs come out of [victim]."), span_notice("The taser prongs come out of you."))
	playsound(gun, 'sound/weapons/guns/interact/rifle_reload.ogg', 25, TRUE)
	gun.last_fired = max(gun.last_fired, world.time - gun.fire_delay + 0.5 SECONDS) // So the same click doesn't fire again.
	qdel(src)

/datum/taser_tether/proc/on_victim_gone(datum/source)
	SIGNAL_HANDLER
	retract("The prongs come loose and snap back into [gun].")

/// Pulls the prongs back if the wires can't reach any more. Returns TRUE if they can.
/datum/taser_tether/proc/check_wires(datum/source)
	SIGNAL_HANDLER
	var/turf/start = get_turf(user)
	var/turf/end = get_turf(victim)
	if(start && end && start.z == end.z && get_dist(start, end) <= TASER_WIRE_LENGTH)
		return TRUE
	retract("[victim] is too far away, and the prongs snap back into [gun].")
	return FALSE

/datum/taser_tether/proc/start_tazing()
	if(tazing || QDELETED(src))
		return
	if(user.incapacitated() || HAS_TRAIT(gun, TRAIT_GUN_SAFETY))
		return
	if(!line_of_sight(user, victim, TASER_WIRE_LENGTH))
		retract("The wires snag on something, and the prongs come loose.")
		return
	tazing = TRUE
	tazed_for = 0
	ADD_TRAIT(victim, TRAIT_TASED, REF(src))
	victim.adjust_mob_accuracy(-50)
	victim.adjust_mob_scatter(40)
	log_combat(user, victim, "started tazing", gun)
	victim.visible_message(span_danger("[victim] convulses as [user]'s taser shocks them!"), span_userdanger("Electricity courses through you! Your muscles lock up!"))
	draw_wires("wire_live")
	pulse_timer = addtimer(CALLBACK(src, PROC_REF(pulse)), TASER_PULSE_TIME, TIMER_LOOP|TIMER_STOPPABLE)
	pulse()

/datum/taser_tether/proc/stop_tazing(datum/source)
	SIGNAL_HANDLER
	if(!tazing)
		return
	tazing = FALSE
	deltimer(pulse_timer)
	pulse_timer = null
	REMOVE_TRAIT(victim, TRAIT_TASED, REF(src))
	victim.adjust_mob_accuracy(50)
	victim.adjust_mob_scatter(-40)
	log_combat(user, victim, "stopped tazing", gun, "after [tazed_for / 10] seconds")
	if(!QDELING(src))
		draw_wires("wire")

/datum/taser_tether/proc/pulse()
	if(user.incapacitated())
		stop_tazing()
		return
	if(!line_of_sight(user, victim, TASER_WIRE_LENGTH))
		retract("The wires snag on something, and the prongs come loose.")
		return
	if(!gun.use_pulse_charge())
		playsound(gun, 'sound/weapons/guns/misc/error.ogg', 40, TRUE, SHORT_SOUND_RANGE)
		gun.balloon_alert(user, "out of charge")
		stop_tazing()
		return
	tazed_for += TASER_PULSE_TIME
	if(!(tazed_for % (1 SECONDS)))
		playsound(victim, 'ntf_modular/sound/items/taser.ogg', 40, TRUE)
	victim.jitter(5)
	victim.slowdown(2)

	// Stops short of the most stamina damage somebody can take, which has a far longer stun of its own.
	var/most = victim.maxHealth * STAMINA_LOSS_LIMIT_MULTIPLIER - victim.getStaminaLoss() - 1
	victim.adjustStaminaLoss(clamp(victim.modify_by_armor(TASER_PULSE_STAMINA, ENERGY, 50), 0, max(most, 0)))
	if(victim.getStaminaLoss() >= victim.maxHealth)
		if(!victim.IsParalyzed())
			victim.visible_message(span_danger("[victim] collapses, twitching!"), span_userdanger("Your body gives out and you collapse!"))
		victim.Paralyze(TASER_COLLAPSE_TIME)

	if(tazed_for >= TASER_IGNITE_TIME && !victim.is_on_fire())
		victim.visible_message(span_danger("Sparks from the prongs set [victim] on fire!"), span_userdanger("The sparks set you on fire!"))
		log_combat(user, victim, "set on fire by holding down", gun)
		victim.adjust_fire_stacks(3)
		victim.IgniteMob()

	if(prob(TASER_MISFIRE_CHANCE))
		misfire()

/// Makes the victim's finger twitch on the trigger of a gun they're holding.
/datum/taser_tether/proc/misfire()
	var/list/guns = list()
	for(var/obj/item/weapon/gun/held in list(victim.l_hand, victim.r_hand))
		if(held.gun_user == victim)
			guns += held
	if(!length(guns) || victim.incapacitated())
		return
	var/obj/item/weapon/gun/firearm = pick(guns)
	var/turf/aim = get_ranged_target_turf(victim, pick(GLOB.alldirs), 5)
	if(!aim || firearm.target) // Already shooting at something.
		return
	firearm.set_target(aim)
	INVOKE_ASYNC(src, PROC_REF(pull_trigger), firearm)

/datum/taser_tether/proc/pull_trigger(obj/item/weapon/gun/firearm)
	var/mob/living/shooter = victim
	var/fired_before = firearm.last_fired
	firearm.Fire()
	if(QDELETED(firearm))
		return
	firearm.reset_fire()
	if(firearm.last_fired != fired_before)
		shooter.visible_message(span_danger("[shooter]'s hand jerks and [firearm] goes off!"), span_userdanger("Your hand jerks and [firearm] goes off!"))
		log_combat(shooter, null, "misfired [firearm] while being tazed")

/datum/taser_tether/proc/on_victim_click(datum/source, atom/clicked, params)
	SIGNAL_HANDLER
	if(clicked != victim)
		return NONE
	var/list/modifiers = params2list(params)
	if(modifiers["shift"] || modifiers["ctrl"] || modifiers["alt"] || modifiers["middle"] || modifiers["right"])
		return NONE
	if(victim.incapacitated() || victim.restrained())
		return NONE
	INVOKE_ASYNC(src, PROC_REF(pull_out))
	return COMSIG_MOB_CLICK_CANCELED

/// The victim pulls the prongs out themselves.
/datum/taser_tether/proc/pull_out()
	if(LAZYACCESS(victim.do_actions, victim))
		return
	victim.visible_message(span_warning("[victim] tries to pull the taser prongs out!"), span_notice("You start pulling the prongs out..."))
	if(!do_after(victim, tazing ? TASER_REMOVE_TIME_SHOCKED : TASER_REMOVE_TIME, FALSE, victim, BUSY_ICON_GENERIC))
		return
	retract("[victim] pulls the prongs out!")

// Nobody can pick anything up while they're being electrocuted.

/obj/item/attack_hand(mob/living/user)
	if(HAS_TRAIT(user, TRAIT_TASED))
		user.balloon_alert(user, "your hands won't close!")
		return TRUE
	return ..()

/mob/living/carbon/human/put_in_l_hand(obj/item/W)
	if(HAS_TRAIT(src, TRAIT_TASED))
		return FALSE
	return ..()

/mob/living/carbon/human/put_in_r_hand(obj/item/W)
	if(HAS_TRAIT(src, TRAIT_TASED))
		return FALSE
	return ..()

#undef TASER_WIRE_LENGTH
#undef TASER_PULSE_TIME
#undef TASER_PULSE_CHARGE
#undef TASER_PULSE_STAMINA
#undef TASER_COLLAPSE_TIME
#undef TASER_IGNITE_TIME
#undef TASER_MISFIRE_CHANCE
#undef TASER_REMOVE_TIME
#undef TASER_REMOVE_TIME_SHOCKED
