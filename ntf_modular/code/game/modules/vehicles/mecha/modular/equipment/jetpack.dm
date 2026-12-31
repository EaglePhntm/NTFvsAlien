/**
 * # Exosuit jetpack
 *
 * Back-mounted thrusters that lift the whole exosuit over the battlefield, after the xenomorph dragon's
 * flight. It climbs right out of sight, like the Savannah-Ivanov, leaving only its shadow on the ground. Up there
 * it moves fast, over anything but walls, and nothing on the ground can touch it, but it can't use its weapons
 * either. It stays up for as long as there's fuel; the heavier the exosuit, the faster that
 * goes. Nobody can tell quite when it'll run out, and nothing warns of it. The jetpack's button puts it down on
 * the tile it's over; right-clicking it drops it there at full tilt.
 *
 * Takeoff comes in two stages: ignition, then a full burn that heaves it off its feet before it shoots up.
 *
 * A slam, and running dry (or losing power, the pack or the pilot) in the air, is a crash: ruinous for
 * whatever's underneath, and for the exosuit. It usually tears a leg or an arm off, wrecks the cockpit and
 * batters everyone in it, though never quite into a hard crit.
 *
 * Runs on MECH_JETPACK_FUEL units of welding fuel. Tools that burn fuel fill up from it; fuel tanks dragged
 * onto the exosuit, or cans and packs used on it, top it up.
 */

/// Exhaust levels.
#define MECH_EXHAUST_OFF 0
#define MECH_EXHAUST_LOW 1
#define MECH_EXHAUST_FULL 2
/// How often a flying exosuit burns fuel.
#define MECH_FLIGHT_TICK (0.5 SECONDS)
/// Fuel burnt per second by an exosuit of MECH_FLIGHT_MASS, and to get off the ground.
#define MECH_FLIGHT_BURN 9
#define MECH_FLIGHT_TAKEOFF_FUEL 40
#define MECH_FLIGHT_MASS 4000
/// How much sooner than its fuel should last the jetpack sputters out. Different every flight.
#define MECH_FLIGHT_DREGS_MIN (0.5 SECONDS)
#define MECH_FLIGHT_DREGS_MAX (1 SECONDS)
#define MECH_FLIGHT_STEP_DELAY (0.25 SECONDS)
/// The two stages of a takeoff, and how far off its feet the second lifts it, in pixels.
#define MECH_FLIGHT_IGNITION_TIME (2.5 SECONDS)
#define MECH_FLIGHT_BURN_TIME (2 SECONDS)
#define MECH_FLIGHT_BURN_HEIGHT 14
#define MECH_FLIGHT_RISE_TIME (1 SECONDS)
/// Coming down in one piece, and not. The exosuit's shadow warns of it for exactly this long.
#define MECH_FLIGHT_LANDING_TIME (0.5 SECONDS)
#define MECH_FLIGHT_FALL_TIME (0.4 SECONDS)
/// How far up it goes in pixels, which is off the screen.
#define MECH_FLIGHT_HEIGHT 400
/// Damage of a crash to people and objects right under it, before the exosuit's weight, and the share the
/// tiles around it get.
#define MECH_SLAM_DAMAGE 160
#define MECH_SLAM_OBJECT_DAMAGE 500
#define MECH_SLAM_SPLASH 0.4
/// Percent chance for each leg, each arm and the sensors to be torn off. It always loses something.
#define MECH_CRASH_LEG_LOSS 70
#define MECH_CRASH_ARM_LOSS 45
#define MECH_CRASH_HEAD_LOSS 40
/// How far, in tiles, the pieces fly.
#define MECH_CRASH_SCATTER 4
/// Most damage a crash does to each pilot, and how far above their crit threshold it leaves them.
#define MECH_CRASH_PILOT_DAMAGE 90
#define MECH_CRASH_PILOT_MARGIN 10

/obj/vehicle/sealed/mecha/modular
	/// The jetpack holding it up, or null while it's on the ground.
	var/obj/item/mecha_parts/mecha_equipment/mech_jetpack/flying
	/// Its shadow on the ground while it's up.
	var/obj/effect/mech_flight_shadow/flight_shadow

/obj/item/mecha_parts/mecha_equipment/mech_jetpack
	name = "exosuit jetpack"
	desc = "A pair of dropship attitude thrusters on a frame, with a tank of welding fuel between them. Lifts an exosuit clean over the battlefield, for a while. The landing is up to you."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_jet_off"
	mech_overlay_state = "mech_jet_off"
	equipment_slot = MECHA_UTILITY
	max_integrity = 100
	required_software = MECH_SOFTWARE_UTILITY
	modular_hardpoints = list(HARDPOINT_BACK)
	/// Going up, coming down or diving: no other orders until it's done.
	var/busy = FALSE
	var/flight_timer
	/// How much flying time's worth of fuel it won't get out of the tank this flight.
	var/dregs = 0
	/// Fire and smoke coming out of the thrusters.
	var/list/obj/effect/abstract/particle_holder/exhaust

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/fuel_storage, MECH_JETPACK_FUEL)

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/Destroy()
	stop_flying()
	set_exhaust(MECH_EXHAUST_OFF)
	return ..()

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/detach(atom/moveto)
	stop_flying()
	return ..()

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/update_component()
	if(is_component_broken())
		stop_flying()
	return ..()

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/get_mech()
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	return istype(mech) ? mech : null

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/is_flying()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return mech?.flying == src

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/update_mech_hud()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(mech && !QDELING(mech))
		mech.update_hud()

/*
 * Fuel.
 */

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/get_fuel()
	return reagents ? reagents.get_reagent_amount(/datum/reagent/fuel) : 0

/// How much more fuel the exosuit's weight takes.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/get_weight_factor()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	return mech ? clamp(mech.get_tow_mass() / MECH_FLIGHT_MASS, 0.4, 4) : 1

/// Burns `amount` of fuel, or whatever's left. Returns FALSE if that wasn't enough.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/burn(amount)
	var/enough = get_fuel() >= amount
	reagents.remove_reagent(/datum/reagent/fuel, amount)
	return enough

/// Pours fuel in out of `source`. Returns how much went in.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/take_fuel_from(atom/source, mob/user)
	if(!source?.reagents || source == src)
		return 0
	var/amount = min(source.reagents.get_reagent_amount(/datum/reagent/fuel), reagents.maximum_volume - reagents.total_volume)
	if(amount <= 0)
		if(user)
			to_chat(user, span_warning((reagents.total_volume >= reagents.maximum_volume ? "[src] is full." : "There's no welding fuel in [source].")))
		return 0
	source.reagents.remove_reagent(/datum/reagent/fuel, amount)
	reagents.add_reagent(/datum/reagent/fuel, amount)
	playsound(chassis || src, 'sound/effects/refill.ogg', 40, TRUE)
	if(user)
		to_chat(user, span_notice("You pour [amount] unit\s of fuel into [src]. It has [get_fuel()] of [MECH_JETPACK_FUEL]."))
	update_mech_hud()
	return amount

/// TRUE for things fuel is poured out of, rather than tools that are filled from the pack.
/proc/is_fuel_source(atom/thing)
	if(!thing.reagents?.has_reagent(/datum/reagent/fuel))
		return FALSE
	return thing.GetComponent(/datum/component/fuel_storage) || istype(thing, /obj/structure/reagent_dispensers) || istype(thing, /obj/item/reagent_containers)

/// Fuel in or out, by hand. Returns TRUE if `thing` has anything to do with fuel.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/handle_fuelling(obj/thing, mob/user)
	if(is_fuel_source(thing))
		take_fuel_from(thing, user)
		return TRUE
	var/obj/item/tool/weldingtool/welder = thing
	if(istype(welder) && welder.isOn())
		return FALSE
	if(istype(welder) || istype(thing, /obj/item/ammo_magazine/flamer_tank) || istype(thing, /obj/item/jetpack_marine))
		thing.try_refuel(src, /datum/reagent/fuel, user)
		update_mech_hud()
		return TRUE
	return FALSE

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/attackby(obj/item/I, mob/user, params)
	if(is_fuel_source(I))
		take_fuel_from(I, user)
		return TRUE
	return ..()

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/MouseDrop_T(atom/dropping, mob/user)
	if(isobj(dropping) && is_fuel_source(dropping) && user.Adjacent(src) && user.Adjacent(dropping) && !user.incapacitated())
		take_fuel_from(dropping, user)
		return
	return ..()

/obj/vehicle/sealed/mecha/modular/proc/get_jetpack()
	return locate(/obj/item/mecha_parts/mecha_equipment/mech_jetpack) in flat_equipment

// An unlit welder fills up, a lit one still repairs.
/obj/vehicle/sealed/mecha/modular/attackby(obj/item/W, mob/user, params)
	if(is_out_of_reach(user))
		return
	var/obj/item/mecha_parts/mecha_equipment/mech_jetpack/jetty = get_jetpack()
	if(user.a_intent != INTENT_HARM && jetty?.handle_fuelling(W, user))
		return
	return ..()

/obj/vehicle/sealed/mecha/modular/MouseDrop_T(atom/movable/dropping, mob/user)
	if(is_out_of_reach(user))
		return
	var/obj/item/mecha_parts/mecha_equipment/mech_jetpack/pack = get_jetpack()
	if(pack && isobj(dropping) && is_fuel_source(dropping) && user.Adjacent(src) && user.Adjacent(dropping) && !user.incapacitated())
		pack.take_fuel_from(dropping, user)
		return
	return ..()

/*
 * Flying.
 */

/// Why it can't take off, or null if it can.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/get_takeoff_problem()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!mech || !isturf(mech.loc))
		return "There's no room to take off."
	if(is_component_broken())
		return "[src] is broken."
	if(mech.flipped)
		return "The exosuit is lying down."
	if(mech.jumping || mech.climbing || mech.flying)
		return "The exosuit isn't standing on the ground."
	if(mech.hitched_trailer)
		return "Unhitch the trailer first."
	var/area/here = get_area(mech)
	if(here.ceiling >= CEILING_UNDERGROUND)
		return "There's solid rock overhead."
	if(get_fuel() < MECH_FLIGHT_TAKEOFF_FUEL * get_weight_factor() * 1.5)
		return "Not enough fuel to take off."
	return null

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/take_off(mob/living/pilot)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	var/problem = busy ? "It's busy." : get_takeoff_problem()
	if(problem)
		to_chat(pilot, "[icon2html(src, pilot)][span_warning(problem)]")
		return FALSE
	busy = TRUE
	if(!ignite(mech, pilot) || !burn_hard(mech, pilot))
		busy = FALSE
		set_lit(FALSE)
		set_exhaust(MECH_EXHAUST_OFF)
		if(!mech.flying)
			animate(mech, pixel_z = 0, time = 0.2 SECONDS, easing = QUAD_EASING|EASE_IN)
		return FALSE
	burn(MECH_FLIGHT_TAKEOFF_FUEL * get_weight_factor())
	busy = TRUE
	dregs = rand(MECH_FLIGHT_DREGS_MIN, MECH_FLIGHT_DREGS_MAX)
	mech.leave_the_ground(src)
	addtimer(CALLBACK(src, PROC_REF(reach_altitude)), MECH_FLIGHT_RISE_TIME)
	flight_timer = addtimer(CALLBACK(src, PROC_REF(fly_on)), MECH_FLIGHT_TICK, TIMER_STOPPABLE|TIMER_LOOP)
	update_mech_hud()
	return TRUE

/// First stage: the thrusters catch. Returns FALSE if it's called off.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/ignite(obj/vehicle/sealed/mecha/modular/mech, mob/living/pilot)
	mech.visible_message(span_danger("[mech]'s jetpack coughs smoke and catches fire!"))
	playsound(mech, 'sound/mecha/skyfall_power_up.ogg', 60, TRUE)
	playsound(mech, 'sound/items/jetpack_sound.ogg', 40, TRUE)
	set_lit(TRUE)
	set_exhaust(MECH_EXHAUST_LOW)
	mech.Shake(1, 1, MECH_FLIGHT_IGNITION_TIME - 1)
	return wait_for_stage(mech, pilot, MECH_FLIGHT_IGNITION_TIME)

/// Second stage: full thrust. It comes up off its feet over a storm of dust and fire.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/burn_hard(obj/vehicle/sealed/mecha/modular/mech, mob/living/pilot)
	var/turf/here = mech.loc
	mech.visible_message(span_userdanger("[mech]'s jetpack roars and heaves it off its feet!"))
	playsound(mech, 'sound/items/jetpack_sound.ogg', 90, TRUE)
	playsound(mech, 'sound/effects/escape_pod_launch.ogg', 50, TRUE)
	set_exhaust(MECH_EXHAUST_FULL)
	here.burn_tile()
	new /obj/effect/temp_visual/mech_jet_wash(here, MECH_FLIGHT_BURN_TIME)
	new /obj/effect/temp_visual/mech_scorch(here)
	mech.Shake(2, 1, MECH_FLIGHT_BURN_TIME - 1)
	animate(mech, pixel_z = MECH_FLIGHT_BURN_HEIGHT, time = MECH_FLIGHT_BURN_TIME, easing = SINE_EASING, flags = ANIMATION_PARALLEL)
	for(var/mob/living/witness in viewers(5, here))
		shake_camera(witness, MECH_FLIGHT_BURN_TIME, 0.5)
	return wait_for_stage(mech, pilot, MECH_FLIGHT_BURN_TIME)

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/wait_for_stage(obj/vehicle/sealed/mecha/modular/mech, mob/living/pilot, time)
	return do_after(pilot, time, IGNORE_HELD_ITEM, mech, BUSY_ICON_GENERIC) && chassis == mech && !get_takeoff_problem() && mech.can_use_equipment(pilot, src)

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/set_lit(lit)
	mech_overlay_state = lit ? "mech_jet_on" : "mech_jet_off"
	icon_state = mech_overlay_state
	chassis?.update_appearance()

/// All the way up and out of sight.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/reach_altitude()
	set_exhaust(MECH_EXHAUST_OFF)
	if(!is_flying())
		return
	busy = FALSE
	// It can't be seen any more. Things drawn over it for its pilots (alerts, speech) belong over its shadow.
	animate(get_mech(), pixel_z = 0, time = 0)
	update_mech_hud()

/// Fire and smoke out of the thrusters: MECH_EXHAUST_OFF, _LOW or _FULL. What's already in the air thins out by itself.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/set_exhaust(level)
	for(var/obj/effect/abstract/particle_holder/plume as anything in exhaust)
		if(QDELETED(plume))
			continue
		plume.particles.spawning = 0
		QDEL_IN(plume, 2 SECONDS)
	exhaust = null
	if(!level || !chassis)
		return
	var/obj/effect/abstract/particle_holder/smoke = new(chassis, level == MECH_EXHAUST_LOW ? /particles/mech_jet_smoke/low : /particles/mech_jet_smoke)
	var/obj/effect/abstract/particle_holder/flame = new(chassis, level == MECH_EXHAUST_LOW ? /particles/mech_jet_flame/low : /particles/mech_jet_flame)
	// Behind the exosuit, unless it's seen from the back, with the fire over the smoke.
	flame.layer = chassis.layer + (chassis.dir == NORTH ? 0.02 : -0.01)
	smoke.layer = flame.layer - 0.01
	exhaust = list(smoke, flame)
	for(var/obj/effect/abstract/particle_holder/plume as anything in exhaust)
		plume.pixel_x = -chassis.pixel_x
		if(chassis.dir & (EAST|WEST))
			plume.pixel_x += chassis.dir == EAST ? -13 : 13

/// Another moment in the air.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/fly_on()
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(!is_flying())
		stop_flying()
		return
	if(busy) // Already on its way down.
		return
	var/burn_rate = MECH_FLIGHT_BURN * get_weight_factor() / (1 SECONDS)
	var/ran_dry = !burn(burn_rate * MECH_FLIGHT_TICK)
	var/time_left = get_fuel() / burn_rate - dregs
	if(ran_dry || time_left <= 0)
		sputter_out()
		return
	var/mob/living/pilot = length(mech.return_drivers()) ? mech.return_drivers()[1] : null
	if(!pilot || pilot.stat != CONSCIOUS || mech.power != MECH_POWER_ON)
		plummet()
		return
	if(prob(40))
		playsound(mech, 'sound/items/jetpack_sound.ogg', 40, TRUE)
	if(time_left < MECH_FLIGHT_TICK) // Before the next look at it.
		addtimer(CALLBACK(src, PROC_REF(sputter_out)), time_left)
	update_mech_hud()

/// Out of fuel, bar the dregs.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/sputter_out()
	if(busy || !is_flying())
		return
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	burn(get_fuel())
	to_chat(mech.occupants, "[icon2html(src, mech.occupants)][span_userdanger("The jetpack sputters out!")]")
	plummet()
	update_mech_hud()

/// Nothing's holding it up any more, or `slammer` has cut the thrusters on purpose: it drops out of the sky.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/plummet(mob/living/slammer)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	busy = TRUE
	mech.drop_into_view(MECH_FLIGHT_FALL_TIME, TRUE)
	addtimer(CALLBACK(mech, TYPE_PROC_REF(/obj/vehicle/sealed/mecha/modular, crash_down), slammer), MECH_FLIGHT_FALL_TIME)

/// The pack has gone, one way or another. Whatever it was holding up comes down.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/stop_flying()
	deltimer(flight_timer)
	flight_timer = null
	busy = FALSE
	if(is_flying())
		var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
		mech.crash_down()
	else if(mech_overlay_state == "mech_jet_on")
		set_lit(FALSE)

/// The engines stop with the exosuit on the ground.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/shut_down()
	deltimer(flight_timer)
	flight_timer = null
	busy = FALSE
	set_lit(FALSE)
	set_exhaust(MECH_EXHAUST_OFF)
	update_mech_hud()

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/land(mob/living/pilot)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(busy || !is_flying())
		return FALSE
	if(!mech.can_land_on(mech.loc))
		to_chat(pilot, "[icon2html(src, pilot)][span_warning("There's no room to land here.")]")
		return FALSE
	busy = TRUE
	playsound(mech, 'sound/items/jetpack_sound.ogg', 70, TRUE)
	set_exhaust(MECH_EXHAUST_FULL)
	mech.drop_into_view(MECH_FLIGHT_LANDING_TIME)
	addtimer(CALLBACK(src, PROC_REF(finish_landing)), MECH_FLIGHT_LANDING_TIME)
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/finish_landing()
	if(!is_flying())
		return
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	var/turf/here = mech.loc
	mech.crush_turf(here, 0.4)
	mech.return_to_ground()
	// Straight on its way.
	COOLDOWN_RESET(mech, cooldown_vehicle_move)
	playsound(here, 'sound/effects/droppod_impact.ogg', 60, TRUE)
	new /obj/effect/temp_visual/mech_ground_blast(here)
	for(var/mob/living/witness in viewers(5, here))
		shake_camera(witness, 3, 2)

/// Drops onto the tile below, on purpose.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/proc/slam(mob/living/pilot)
	var/obj/vehicle/sealed/mecha/modular/mech = get_mech()
	if(busy || !is_flying())
		return FALSE
	log_combat(pilot, mech.loc, "dived at", mech)
	playsound(mech, 'sound/weapons/guns/misc/rocket_whistle.ogg', 60, TRUE)
	set_exhaust(MECH_EXHAUST_FULL)
	plummet(pilot)
	return TRUE

/*
 * The exosuit's side.
 */

/obj/vehicle/sealed/mecha/modular/proc/leave_the_ground(obj/item/mecha_parts/mecha_equipment/mech_jetpack/pack)
	flying = pack
	var/turf/here = loc
	momentum = 0
	pulledby?.stop_pulling()
	var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars = get_binoculars_in_use()
	binoculars?.stop_zoom()
	// Anything on the end of a line stays behind.
	var/obj/item/mecha_parts/mecha_equipment/towing_winch/winch = get_winch()
	winch?.release()
	power_link?.unplug("The power cable came unplugged.")
	set_submerge_level(null, here)
	ADD_TRAIT(src, TRAIT_NOSUBMERGE, MECHA_FLIGHT_TRAIT)
	ADD_TRAIT(src, TRAIT_SILENT_FOOTSTEPS, MECHA_FLIGHT_TRAIT)
	status_flags |= INCORPOREAL
	resistance_flags |= RESIST_ALL
	density = FALSE
	layer = FLY_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	flight_shadow = new(here)
	new /obj/effect/temp_visual/mech_ground_blast(here)
	playsound(here, 'sound/effects/droppod_launch.ogg', 80, TRUE)
	animate(src, pixel_z = MECH_FLIGHT_HEIGHT, time = MECH_FLIGHT_RISE_TIME, easing = QUAD_EASING|EASE_IN)
	animate(src, alpha = 0, time = MECH_FLIGHT_RISE_TIME * 0.8, easing = QUAD_EASING|EASE_IN, flags = ANIMATION_PARALLEL)
	update_lights_in_air()
	for(var/mob/living/witness in viewers(5, here))
		shake_camera(witness, 5, 2)
	visible_message(span_danger("[src] shoots up into the air!"))
	log_message("Took off.", LOG_MECHA)

/// Comes back into view on its way down to its tile, getting faster till it hits. Its shadow is the warning
/// to anyone below: it darkens, and spreads over every tile that's about to be hit if it's `crashing`.
/obj/vehicle/sealed/mecha/modular/proc/drop_into_view(time, crashing = FALSE)
	animate(src, pixel_z = MECH_FLIGHT_HEIGHT, alpha = 0, time = 0)
	animate(pixel_z = 0, time = time, easing = QUAD_EASING|EASE_IN)
	animate(src, alpha = 255, time = time * 0.6, flags = ANIMATION_PARALLEL)
	flight_shadow?.loom(time, crashing)

/// Goes to `next` without touching anything there, shadow and all.
/obj/vehicle/sealed/mecha/modular/proc/move_in_air(turf/next)
	abstract_move(next)
	if(flight_shadow)
		flight_shadow.set_glide_size(glide_size)
		flight_shadow.abstract_move(next)

/// Its lamps, and its pilots', don't light the ground from up there.
/obj/vehicle/sealed/mecha/modular/proc/update_lights_in_air()
	update_spotlights()
	update_pilot_lights()

/obj/vehicle/sealed/mecha/modular/update_spotlights()
	. = ..()
	if(flying)
		set_light_on(FALSE)

/obj/vehicle/sealed/mecha/modular/shows_light_of(mob/inside)
	return !flying && ..()

/obj/item/mecha_parts/mecha_equipment/spotlight/update_beam(facing)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(!istype(mech) || !mech.flying)
		return ..()
	if(beam)
		beam.set_light_on(FALSE)
		beam.moveToNullspace()

/// Back to being a thing on the ground, on the tile it's over.
/obj/vehicle/sealed/mecha/modular/proc/return_to_ground()
	var/obj/item/mecha_parts/mecha_equipment/mech_jetpack/pack = flying
	flying = null
	REMOVE_TRAIT(src, TRAIT_NOSUBMERGE, MECHA_FLIGHT_TRAIT)
	REMOVE_TRAIT(src, TRAIT_SILENT_FOOTSTEPS, MECHA_FLIGHT_TRAIT)
	status_flags = initial(status_flags)
	resistance_flags = initial(resistance_flags)
	density = initial(density)
	layer = initial(layer)
	mouse_opacity = initial(mouse_opacity)
	QDEL_NULL(flight_shadow)
	animate(src, pixel_z = 0, alpha = 255, time = 0)
	pack?.shut_down()
	update_lights_in_air()
	// It never stepped onto this tile, so whatever happens to things that do (water, mines, a trench) is still to come.
	var/turf/here = loc
	if(istype(here))
		here.Entered(src, null)
	log_message("Landed.", LOG_MECHA)
	update_hud()

/// TRUE if it can pass over `where`.
/obj/vehicle/sealed/mecha/modular/proc/can_fly_over(turf/where)
	if(!isopenturf(where) || isspaceturf(where))
		return FALSE
	var/area/over = get_area(where)
	if(over.ceiling >= CEILING_UNDERGROUND)
		return FALSE
	for(var/obj/thing in where)
		// Keeps it out of places nothing's meant to get into, like the dragon.
		if(thing.density && !thing.CanPass(src, where) && CHECK_MULTIPLE_BITFIELDS(thing.resistance_flags, RESIST_ALL))
			return FALSE
		if(istype(thing, /obj/machinery/door/poddoor/timed_late))
			return FALSE
	return TRUE

/// TRUE if it can set itself down on `where` without wrecking anything.
/obj/vehicle/sealed/mecha/modular/proc/can_land_on(turf/where)
	if(!can_fly_over(where))
		return FALSE
	for(var/atom/movable/thing as anything in where)
		if(thing != src && isobj(thing) && thing.density && !(thing.atom_flags & ON_BORDER))
			return FALSE
	return TRUE

/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(!flying)
		return ..()
	if(flying.busy || !COOLDOWN_FINISHED(src, cooldown_vehicle_move) || !direction)
		return FALSE
	COOLDOWN_START(src, cooldown_vehicle_move, MECH_FLIGHT_STEP_DELAY)
	set_glide_size(DELAY_TO_GLIDE_SIZE(MECH_FLIGHT_STEP_DELAY))
	setDir(ISDIAGONALDIR(direction) ? (direction & (EAST|WEST)) : direction)
	var/turf/next = get_step(src, direction)
	if(!can_fly_over(next))
		return FALSE
	move_in_air(next)
	return TRUE

// Nothing but the jetpack works in the air.
/obj/vehicle/sealed/mecha/modular/on_mouseclick(mob/user, atom/target, turf/location, control, list/modifiers)
	if(!flying)
		return ..()
	if(!islist(modifiers))
		modifiers = params2list(modifiers)
	if(LAZYACCESS(modifiers, SHIFT_CLICK) || istype(target, /atom/movable/screen) && !istype(target, /atom/movable/screen/click_catcher))
		return ..()
	return COMSIG_MOB_CLICK_CANCELED

/obj/vehicle/sealed/mecha/modular/can_use_equipment(mob/living/user, obj/item/mecha_parts/mecha_equipment/equip)
	return (!flying || equip == flying) && ..()

/obj/vehicle/sealed/mecha/modular/can_use_hands(mob/living/user)
	return !flying && ..()

/obj/vehicle/sealed/mecha/modular/try_jump(mob/living/pilot)
	return !flying && ..()

/obj/vehicle/sealed/mecha/modular/try_topple(chance, cause, likely_side)
	return !flying && ..()

/obj/vehicle/sealed/mecha/modular/resisted_against(mob/living/user)
	if(flying)
		to_chat(user, span_warning("Not while it's in the air!"))
		return FALSE
	return ..()

// Up there, nothing on the ground can shoot it, hit it, pull it or get in.

/// TRUE, telling `user` why, if it's in the air.
/obj/vehicle/sealed/mecha/modular/proc/is_out_of_reach(mob/user)
	if(!flying)
		return FALSE
	if(user && !(user in occupants))
		to_chat(user, span_warning("[src] is out of reach."))
	return TRUE

/obj/vehicle/sealed/mecha/modular/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	return !flying && ..()

/obj/vehicle/sealed/mecha/modular/attackby_alternate(obj/item/weapon, mob/user, params)
	return !is_out_of_reach(user) && ..()

/obj/vehicle/sealed/mecha/modular/attack_hand(mob/living/user, list/modifiers)
	return is_out_of_reach(user) || ..()

/obj/vehicle/sealed/mecha/modular/attack_hand_alternate(mob/living/user)
	return is_out_of_reach(user) || ..()

/obj/vehicle/sealed/mecha/modular/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	return !is_out_of_reach(xeno_attacker) && ..()

/obj/vehicle/sealed/mecha/modular/AltClick(mob/living/user)
	if(!is_out_of_reach(user))
		return ..()

/obj/vehicle/sealed/mecha/modular/can_be_pulled(user, force)
	return !flying && ..()

/obj/vehicle/sealed/mecha/modular/enter_checks(mob/entering_mob, loc_override = FALSE)
	return !flying && ..()

/obj/vehicle/sealed/mecha/modular/mob_try_exit(mob/M, mob/user, silent = FALSE, randomstep = FALSE)
	return !flying && ..()

/**
 * Hits the ground at speed: a slam, or falling out of the sky. Flattens what's underneath, batters what's
 * next to it, and wrecks the exosuit.
 */
/obj/vehicle/sealed/mecha/modular/proc/crash_down(mob/living/slammer)
	if(!flying)
		return FALSE
	var/turf/here = loc
	// Not pieces of the exosuit.
	var/list/lying_here = istype(here) ? here.contents.Copy() : list()
	return_to_ground()
	if(!istype(here) || QDELETED(src))
		return FALSE
	new /obj/effect/temp_visual/explosion(here, 3, LIGHT_COLOR_FIRE, TRUE)
	new /obj/effect/temp_visual/shockwave(here, 4)
	new /obj/effect/temp_visual/behemoth/crack(here)
	visible_message(span_userdanger("[src] smashes into the ground!"), blind_message = span_hear("You hear a thunderous crash!"))
	playsound(here, 'sound/effects/metal_crash.ogg', 100, TRUE)
	playsound(here, 'sound/effects/alien/behemoth/seismic_fracture_explosion.ogg', 70, TRUE)
	for(var/mob/living/witness in viewers(7, here))
		shake_camera(witness, 5, 2)
	var/force = clamp(get_tow_mass() / MECH_FALL_CRUSH_MASS, 0.6, 1.75)
	for(var/turf/hit in RANGE_TURFS(1, here))
		slam_turf(hit, hit == here ? force : force * MECH_SLAM_SPLASH, slammer, here)
		var/turf/open/floor/floor = hit
		if(istype(floor))
			floor.break_tile()
	take_crash_damage()
	scatter_pieces(here, lying_here)
	return TRUE

/// Throws everything that came off onto `here` in all directions, apart from what was `lying_here` already.
/obj/vehicle/sealed/mecha/modular/proc/scatter_pieces(turf/here, list/lying_here)
	for(var/i in 1 to 3)
		new /obj/item/stack/rods(here)
	var/list/ways_out = list()
	for(var/direction in GLOB.alldirs)
		if(isopenturf(get_step(here, direction)))
			ways_out += direction
	if(!length(ways_out))
		return
	var/list/unused = list()
	for(var/obj/item/piece in here)
		if(piece.anchored || (piece in lying_here))
			continue
		// All over the place, rather than in one heap.
		if(!length(unused))
			unused = ways_out.Copy()
		var/distance = rand(2, MECH_CRASH_SCATTER)
		hurl(piece, get_ranged_target_turf(here, pick_n_take(unused), distance), distance, 3, 15)

/// What a crash does to one tile.
/obj/vehicle/sealed/mecha/modular/proc/slam_turf(turf/hit, force, mob/living/slammer, turf/centre)
	hit.Shake(duration = 0.2 SECONDS)
	if(iswallturf(hit) && hit != centre)
		var/turf/closed/wall/wall = hit
		wall.take_damage(MECH_SLAM_OBJECT_DAMAGE * force * 0.5, BRUTE, MELEE)
		return
	var/list/hit_vehicles = list()
	for(var/atom/movable/thing as anything in hit.contents.Copy())
		if(thing == src || QDELETED(thing))
			continue
		if(isliving(thing))
			var/mob/living/victim = thing
			if((victim.status_flags & (INCORPOREAL|GODMODE)) || (victim in occupants))
				continue
			victim.visible_message(span_danger("[src] slams down on [victim]!"), span_userdanger("[src] slams down on you!"))
			log_combat(slammer || src, victim, "slammed onto", src)
			victim.take_overall_damage(MECH_SLAM_DAMAGE * force, BRUTE, MELEE, FALSE, FALSE, TRUE, 20, 5)
			if(QDELETED(victim))
				continue
			victim.Paralyze(victim.mob_size >= MOB_SIZE_BIG ? 1 SECONDS : 4 SECONDS)
			if(hit != centre)
				victim.knockback(src, 2, 3)
			continue
		if(!isobj(thing))
			continue
		var/obj/struck = thing
		if(istype(struck, /obj/hitbox))
			var/obj/hitbox/part = struck
			struck = part.root
		if(!struck || (struck in hit_vehicles) || (struck.resistance_flags & INDESTRUCTIBLE) || (!struck.density && !isvehicle(struck)))
			continue
		if(isvehicle(struck))
			hit_vehicles += struck
		struck.take_damage(MECH_SLAM_OBJECT_DAMAGE * force, BRUTE, MELEE, blame_mob = slammer)

/// What a crash does to the exosuit and its pilots.
/obj/vehicle/sealed/mecha/modular/proc/take_crash_damage()
	if(resistance_flags & INDESTRUCTIBLE)
		return
	// Taken now, as the fall can throw them out.
	var/list/health_before = list()
	for(var/mob/living/pilot in occupants)
		if(pilot.stat != DEAD)
			health_before[pilot] = pilot.health
	var/list/limbs = list()
	for(var/obj/item/mech_part/limb as anything in get_leg_parts())
		limbs[limb] = prob(MECH_CRASH_LEG_LOSS)
	for(var/obj/item/mech_part/limb as anything in get_arm_parts())
		limbs[limb] = prob(MECH_CRASH_ARM_LOSS)
	if(head)
		limbs[head] = prob(MECH_CRASH_HEAD_LOSS)
	var/list/loose = list()
	for(var/obj/item/mech_part/limb as anything in limbs)
		if(!limb.integrated)
			loose += limb
	if(length(loose))
		limbs[pick(loose)] = TRUE
	for(var/obj/item/mech_part/limb as anything in limbs)
		if(QDELETED(limb) || limb.owner != src)
			continue
		if(!limbs[limb])
			hit_limb(limb, limb.max_damage * 0.5, BRUTE)
			continue
		// Wrecks it, then takes the wreck off.
		hit_limb(limb, limb.max_damage * 2, BRUTE)
		if(!QDELETED(limb) && limb.owner == src && !limb.integrated)
			blow_off_part(limb)
	if(!QDELETED(src) && body)
		// The cockpit and the frame both take this. Never the end of it on its own.
		pending_hit_zone = BODY_ZONE_CHEST
		take_damage(clamp(body.max_damage * 0.7, 0, max(obj_integrity - max_integrity * 0.05, 0)), BRUTE, 0, FALSE)
	if(!QDELETED(src) && !flipped)
		fall_over(pick(MECH_FLIP_FRONT, MECH_FLIP_LEFT, MECH_FLIP_RIGHT), "crumples")
	// Last, so what the rest of the crash did to them counts too.
	for(var/mob/living/pilot as anything in health_before)
		if(!QDELETED(pilot))
			batter_pilot(pilot, health_before[pilot])
	if(!QDELETED(src))
		update_hud()

/**
 * Throws a pilot around the cockpit. All told the crash does up to MECH_CRASH_PILOT_DAMAGE to someone who had
 * `health_before`, but never puts them in crit.
 */
/obj/vehicle/sealed/mecha/modular/proc/batter_pilot(mob/living/pilot, health_before)
	pilot.updatehealth()
	var/lowest = min(pilot.health_threshold_crit + MECH_CRASH_PILOT_MARGIN, health_before)
	var/damage = pilot.health - max(health_before - MECH_CRASH_PILOT_DAMAGE, lowest)
	to_chat(pilot, span_userdanger("The cockpit slams shut around you as the exosuit hits the ground!"))
	shake_camera(pilot, 10, 3)
	if(damage > 0)
		pilot.take_overall_damage(damage, BRUTE, null, FALSE, FALSE, TRUE, 0, 4)
	else if(pilot.health < lowest)
		pilot.heal_overall_damage(lowest - pilot.health, 0, updating_health = TRUE)
	pilot.Stagger(4 SECONDS)
	pilot.adjust_slowdown(4)

// Fuel burns.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	var/turf/here = get_turf(chassis) || get_turf(src)
	if(here && get_fuel() > MECH_JETPACK_FUEL * 0.1)
		flame_radius(1, here)
	return ..()

/*
 * How it looks.
 */

/// The shadow of an exosuit too high up to see.
/obj/effect/mech_flight_shadow
	name = "shadow"
	desc = "Something big, high up."
	icon = 'ntf_modular/icons/effects/mech_flight.dmi'
	icon_state = "shadow"
	pixel_x = -16
	pixel_y = -16
	anchored = TRUE
	layer = BELOW_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	resistance_flags = RESIST_ALL
	alpha = 0

/obj/effect/mech_flight_shadow/Initialize(mapload)
	. = ..()
	animate(src, alpha = 160, time = MECH_FLIGHT_RISE_TIME)

/// Darkens as the exosuit comes down. If it's `crashing`, it also spreads over the tiles around, most of the way
/// at once so there's time to see it.
/obj/effect/mech_flight_shadow/proc/loom(time, crashing = FALSE)
	if(!crashing)
		animate(src, alpha = 255, time = time)
		return
	icon = 'ntf_modular/icons/effects/mech_crash_shadow.dmi'
	icon_state = "crash"
	pixel_x = -32
	pixel_y = -32
	// About as big as it was, to start with.
	transform = matrix().Scale(0.55, 0.3)
	animate(src, alpha = 255, transform = matrix(), time = time * 0.6, easing = CUBIC_EASING|EASE_OUT)

/// Dust, smoke and firelight thrown out along the ground under the thrusters.
/obj/effect/temp_visual/mech_jet_wash
	layer = BELOW_MOB_LAYER // Under the exosuit and its flame, so the fire shows.
	duration = 3 SECONDS
	randomdir = FALSE
	light_range = 3
	light_power = 1.5
	light_color = LIGHT_COLOR_FIRE

/obj/effect/temp_visual/mech_jet_wash/Initialize(mapload, blow_time = 2 SECONDS)
	duration = blow_time + 1 SECONDS
	. = ..()
	particles = new /particles/mech_jet_wash
	addtimer(CALLBACK(src, PROC_REF(die_down)), blow_time)

/obj/effect/temp_visual/mech_jet_wash/proc/die_down()
	particles.spawning = 0
	set_light(0)

/// Burnt ground where an exosuit took off.
/obj/effect/temp_visual/mech_scorch
	icon = 'ntf_modular/icons/effects/mech_flight.dmi'
	icon_state = "scorch"
	pixel_x = -16
	pixel_y = -16
	layer = BELOW_OBJ_LAYER
	duration = 1 MINUTES
	alpha = 0

/obj/effect/temp_visual/mech_scorch/Initialize(mapload)
	if(iswater(loc))
		return INITIALIZE_HINT_QDEL
	. = ..()
	animate(src, alpha = 230, time = MECH_FLIGHT_BURN_TIME)
	animate(alpha = 230, time = duration - MECH_FLIGHT_BURN_TIME - 10 SECONDS)
	animate(alpha = 0, time = 10 SECONDS)

/// The kick of the thrusters, or of a landing: a ring of smoke, dirt and sparks.
/obj/effect/temp_visual/mech_ground_blast
	duration = 3 SECONDS
	randomdir = FALSE
	light_range = 4
	light_power = 2
	light_color = LIGHT_COLOR_FIRE
	var/list/obj/effect/abstract/particle_holder/bursts

/obj/effect/temp_visual/mech_ground_blast/Initialize(mapload)
	. = ..()
	if(iswater(loc))
		bursts = list(new /obj/effect/abstract/particle_holder(src, /particles/wave_water), new /obj/effect/abstract/particle_holder(src, /particles/water_outwards))
	else
		bursts = list(new /obj/effect/abstract/particle_holder(src, /particles/smoke_wave/small), new /obj/effect/abstract/particle_holder(src, /particles/falling_debris/small), new /obj/effect/abstract/particle_holder(src, /particles/sparks_outwards))
	var/obj/effect/abstract/particle_holder/ring = bursts[1]
	ring.particles.velocity = generator(GEN_CIRCLE, 12, 12)
	addtimer(CALLBACK(src, PROC_REF(die_down)), 0.4 SECONDS)

/obj/effect/temp_visual/mech_ground_blast/proc/die_down()
	set_light(0)
	for(var/obj/effect/abstract/particle_holder/burst as anything in bursts)
		burst.particles.count = 0

/obj/effect/temp_visual/mech_ground_blast/Destroy()
	QDEL_LIST(bursts)
	return ..()

/particles/mech_jet_wash
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke3"
	width = 400
	height = 300
	count = 150
	spawning = 5
	lifespan = 1 SECONDS
	fade = 1 SECONDS
	fadein = 2
	color = "#7d6648"
	position = generator(GEN_BOX, list(-10, -16), list(10, -10), NORMAL_RAND)
	velocity = generator(GEN_BOX, list(-14, -3), list(14, 3)) // BYOND draws nothing at all for a box with SQUARE_RAND.
	rotation = generator(GEN_NUM, -45, 45)
	friction = 0.15
	gravity = list(0, 0.25)
	scale = 0.14
	grow = 0.025

/particles/mech_jet_smoke
	icon = 'icons/effects/96x96.dmi'
	icon_state = "smoke3"
	width = 300
	height = 900
	count = 90
	spawning = 3
	lifespan = 0.8 SECONDS
	fade = 0.8 SECONDS
	fadein = 2
	color = "#8f8f8f"
	position = generator(GEN_BOX, list(-9, -14), list(9, -8), NORMAL_RAND)
	velocity = generator(GEN_BOX, list(-3, -7), list(3, -3))
	rotation = generator(GEN_NUM, -45, 45)
	friction = 0.1
	scale = 0.1
	grow = 0.03

/particles/mech_jet_smoke/low
	spawning = 1.5
	color = "#5c5c5c"
	velocity = generator(GEN_BOX, list(-2, -3), list(2, 0))

/particles/mech_jet_flame
	icon = 'ntf_modular/icons/effects/mech_flight.dmi'
	icon_state = "flame"
	width = 200
	height = 500
	count = 150
	spawning = 9
	lifespan = 0.6 SECONDS
	fade = 0.3 SECONDS
	gradient = list("#fff6c8", "#ffc23c", "#ff6a14", "#8a2408")
	color = 0
	color_change = 0.15
	position = generator(GEN_BOX, list(-9, -6), list(9, -2))
	velocity = generator(GEN_BOX, list(-1.5, -7), list(1.5, -4))
	scale = generator(GEN_NUM, 1.1, 1.8)
	grow = -0.05

/particles/mech_jet_flame/low
	spawning = 4
	lifespan = 0.4 SECONDS
	fade = 0.2 SECONDS
	velocity = generator(GEN_BOX, list(-0.5, -5), list(0.5, -3))
	scale = generator(GEN_NUM, 0.7, 1.1)

/*
 * HUD.
 */

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/examine(mob/user)
	. = ..()
	var/seconds = round(get_fuel() / (MECH_FLIGHT_BURN * get_weight_factor()))
	. += span_notice("It has [get_fuel()] of [MECH_JETPACK_FUEL] units of fuel[chassis ? ", enough to keep this exosuit up for [seconds] seconds" : ""]. Welding tools can be filled from it, and fuel tanks and cans can top it up.")

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/get_hud_status_value()
	return get_fuel() / MECH_JETPACK_FUEL

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/get_hud_state_text()
	if(!is_flying())
		return "READY"
	return "[round(get_fuel() / (MECH_FLIGHT_BURN * get_weight_factor()))]S"

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/get_hud_control_label()
	return is_flying() ? "land" : "fly"

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/hud_toggle(mob/user)
	if(is_flying())
		land(user)
	else if(take_off(user))
		to_chat(user, "[icon2html(src, user)][span_notice("Click the jetpack to land on the tile you're over, or right-click it to crash down on it.")]")

// Right-click, in the air: crash down.
/obj/item/mecha_parts/mecha_equipment/mech_jetpack/has_hud_alt_control()
	return is_flying()

/obj/item/mecha_parts/mecha_equipment/mech_jetpack/hud_alt_toggle(mob/user)
	slam(user)

#undef MECH_FLIGHT_TICK
#undef MECH_FLIGHT_BURN
#undef MECH_FLIGHT_TAKEOFF_FUEL
#undef MECH_FLIGHT_MASS
#undef MECH_FLIGHT_DREGS_MIN
#undef MECH_FLIGHT_DREGS_MAX
#undef MECH_FLIGHT_STEP_DELAY
#undef MECH_FLIGHT_IGNITION_TIME
#undef MECH_FLIGHT_BURN_TIME
#undef MECH_FLIGHT_BURN_HEIGHT
#undef MECH_FLIGHT_RISE_TIME
#undef MECH_FLIGHT_LANDING_TIME
#undef MECH_FLIGHT_FALL_TIME
#undef MECH_FLIGHT_HEIGHT
#undef MECH_SLAM_DAMAGE
#undef MECH_SLAM_OBJECT_DAMAGE
#undef MECH_SLAM_SPLASH
#undef MECH_CRASH_LEG_LOSS
#undef MECH_CRASH_ARM_LOSS
#undef MECH_CRASH_HEAD_LOSS
#undef MECH_CRASH_SCATTER
#undef MECH_CRASH_PILOT_DAMAGE
#undef MECH_CRASH_PILOT_MARGIN
#undef MECH_EXHAUST_OFF
#undef MECH_EXHAUST_LOW
#undef MECH_EXHAUST_FULL
