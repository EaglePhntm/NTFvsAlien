/*
 * Flooding. An exosuit lying on its cockpit in open water takes water in: slowly past a shut hatch,
 * fast through an open one or a badly damaged chassis. The water drains again once the exosuit is
 * set upright or out of the water.
 *
 * One with a roof hatch (MECH_HATCH_TOP) floods whichever way it's lying, but its pilots can always
 * climb out.
 *
 * - From MECH_FLOOD_ELECTRICS_LEVEL the electrics suffer: while the exosuit is on, its cell leaks
 *   charge and it can short out and shut down, worse the higher the water. It can be powered up
 *   again, or left off to save the cell.
 * - From MECH_FLOOD_DROWN_LEVEL the water is over the pilots' heads and they drown until they get
 *   out (see struggle_out() in modular_flip.dm) or someone gets the exosuit off its cockpit.
 *
 * Cockpits open all round (the power loader, the crawler) can't be pinned, so they never flood.
 */

/obj/vehicle/sealed/mecha/modular
	/// How full of water the cockpit is, 0-100.
	var/water_level = 0
	COOLDOWN_DECLARE(flood_sound_cooldown)

/obj/vehicle/sealed/mecha/modular/process(delta_time)
	. = ..()
	if(!QDELETED(src))
		process_flooding(delta_time)

/**
 * TRUE if the way into the cockpit is under open water: a cockpit pinned by the fall, or a roof hatch
 * whichever way it fell. Water under a catwalk doesn't count.
 */
/obj/vehicle/sealed/mecha/modular/proc/is_cockpit_underwater()
	if(!iswater(loc) || !(cockpit_is_pinned() || (flipped && body?.cockpit_side == MECH_HATCH_TOP)))
		return FALSE
	var/turf/open/liquid/water/water = loc
	return !water.is_covered()

/// How much water gets into a cockpit pinned underwater, in percent per second.
/obj/vehicle/sealed/mecha/modular/proc/get_flood_rate()
	if(!is_hatch_closed() || body.damage_state >= MECH_PART_DAMAGED_BAD)
		return MECH_FLOOD_RATE_OPEN
	return MECH_FLOOD_RATE_SHUT

/// Fills or drains the cockpit, and lets the water do its work on the pilots and the electrics.
/obj/vehicle/sealed/mecha/modular/proc/process_flooding(delta_time)
	if(is_cockpit_underwater())
		set_water_level(water_level + get_flood_rate() * delta_time)
		play_flood_sound()
	else if(water_level)
		set_water_level(water_level - MECH_FLOOD_DRAIN_RATE * delta_time)
	if(water_level >= MECH_FLOOD_ELECTRICS_LEVEL)
		flood_electrics(delta_time)
	if(water_level >= MECH_FLOOD_DROWN_LEVEL)
		for(var/mob/living/pilot in occupants)
			drown_pilot(pilot, delta_time)

/// Water sloshing in, or bubbles once it's over the pilots' heads, for as long as the cockpit is underwater.
/// Only heard inside the exosuit or right by it.
/obj/vehicle/sealed/mecha/modular/proc/play_flood_sound()
	if(!COOLDOWN_FINISHED(src, flood_sound_cooldown))
		return
	COOLDOWN_START(src, flood_sound_cooldown, MECH_FLOOD_SOUND_DELAY)
	if(water_level >= MECH_FLOOD_DROWN_LEVEL && LAZYLEN(occupants))
		playsound(src, 'sound/effects/bubbles.ogg', 40, TRUE, MECH_FLOOD_SOUND_RANGE)
	else
		playsound(src, 'sound/effects/slosh.ogg', 50, TRUE, MECH_FLOOD_SOUND_RANGE)

/// Sets the water level, telling the pilots when it passes a point that matters.
/obj/vehicle/sealed/mecha/modular/proc/set_water_level(new_level)
	new_level = clamp(new_level, 0, 100)
	var/old_level = water_level
	water_level = new_level
	if(!old_level && new_level)
		to_chat(occupants, span_danger("Water starts [get_flood_rate() == MECH_FLOOD_RATE_OPEN ? "pouring" : "seeping"] into the [body?.hatch_descriptor || "cockpit"]!"))
	else if(old_level && !new_level)
		to_chat(occupants, span_notice("The last of the water drains out of the [body?.hatch_descriptor || "cockpit"]."))
	if(old_level < MECH_FLOOD_ELECTRICS_LEVEL && new_level >= MECH_FLOOD_ELECTRICS_LEVEL)
		to_chat(occupants, "[icon2html(src, occupants)][span_danger("Warning: water in the electrical systems!")]")
		SEND_SOUND(occupants, sound('sound/machines/warning-buzzer.ogg', volume = 50))
	if(old_level < MECH_FLOOD_DROWN_LEVEL && new_level >= MECH_FLOOD_DROWN_LEVEL)
		to_chat(occupants, span_userdanger("The water closes over your head!"))
		COOLDOWN_RESET(src, flood_sound_cooldown) // Bubbles at once.
	else if(old_level >= MECH_FLOOD_DROWN_LEVEL && new_level < MECH_FLOOD_DROWN_LEVEL)
		to_chat(occupants, span_notice("The water drops below your head."))

/// A pilot with their head underwater. Those who don't breathe don't mind.
/obj/vehicle/sealed/mecha/modular/proc/drown_pilot(mob/living/pilot, delta_time)
	if(pilot.stat == DEAD || HAS_TRAIT(pilot, TRAIT_IGNORE_SUFFOCATION))
		return
	if(ishuman(pilot))
		var/mob/living/carbon/human/human_pilot = pilot
		if(human_pilot.species.species_flags & NO_BREATHE)
			return
	// Stops them recovering between ticks; the damage itself is mostly ours, as the game's own
	// suffocation takes minutes.
	pilot.Losebreath(3)
	pilot.adjustOxyLoss(MECH_FLOOD_OXYLOSS * delta_time)

/// Water in a running exosuit: the cell leaks charge, and now and then everything shorts out.
/obj/vehicle/sealed/mecha/modular/proc/flood_electrics(delta_time)
	var/list/cells = get_power_cells()
	if(power != MECH_POWER_ON || !length(cells))
		return
	var/flooded = water_level / 100
	var/obj/item/cell/leaking = cells[1]
	use_power(min(get_charge(), leaking.maxcharge * MECH_FLOOD_CELL_LEAK / 100 * flooded * delta_time))
	if(prob(MECH_FLOOD_SHORT_CHANCE * flooded * delta_time))
		short_out()

/// Water shorts the electrics: sparks, and the exosuit shuts down. It can be powered up again.
/obj/vehicle/sealed/mecha/modular/proc/short_out()
	spark_system?.start()
	playsound(src, SFX_SPARKS, 50, TRUE)
	power_down("Short circuit! Power failure!")
