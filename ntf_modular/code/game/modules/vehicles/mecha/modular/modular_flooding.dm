/*
 * Flooding. An exosuit lying on its cockpit in water fills up, faster with the hatch open or the chassis
 * badly damaged. It drains once upright or out of the water.
 *
 * - From MECH_FLOOD_ELECTRICS_LEVEL a powered exosuit loses charge and can short out.
 * - From MECH_FLOOD_DROWN_LEVEL the pilots drown.
 *
 * Roof hatches (MECH_HATCH_TOP) flood whichever side the exosuit is on, but never trap the pilots. Open
 * cockpits (power loader, crawler) never flood.
 */

/obj/vehicle/sealed/mecha/modular
	/// Water in the cockpit, 0-100.
	var/water_level = 0
	COOLDOWN_DECLARE(flood_sound_cooldown)

/obj/vehicle/sealed/mecha/modular/process(delta_time)
	. = ..()
	if(!QDELETED(src))
		process_flooding(delta_time)

/// TRUE if the cockpit is pinned, or has a roof hatch and is toppled, in water that isn't covered by a catwalk.
/obj/vehicle/sealed/mecha/modular/proc/is_cockpit_underwater()
	if(!iswater(loc) || !(cockpit_is_pinned() || (flipped && body?.cockpit_side == MECH_HATCH_TOP)))
		return FALSE
	var/turf/open/liquid/water/water = loc
	return !water.is_covered()

/// Water coming in per second.
/obj/vehicle/sealed/mecha/modular/proc/get_flood_rate()
	if(!is_hatch_closed() || body.damage_state >= MECH_PART_DAMAGED_BAD)
		return MECH_FLOOD_RATE_OPEN
	return MECH_FLOOD_RATE_SHUT

/// Fills or drains the cockpit and applies the effects.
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

/// Sloshing, or bubbles while the pilots are drowning.
/obj/vehicle/sealed/mecha/modular/proc/play_flood_sound()
	if(!COOLDOWN_FINISHED(src, flood_sound_cooldown))
		return
	COOLDOWN_START(src, flood_sound_cooldown, MECH_FLOOD_SOUND_DELAY)
	if(water_level >= MECH_FLOOD_DROWN_LEVEL && LAZYLEN(occupants))
		playsound(src, 'sound/effects/bubbles.ogg', 40, TRUE, MECH_FLOOD_SOUND_RANGE)
	else
		playsound(src, 'sound/effects/slosh.ogg', 50, TRUE, MECH_FLOOD_SOUND_RANGE)

/// Sets the water level and warns the pilots when it crosses a threshold.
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
		COOLDOWN_RESET(src, flood_sound_cooldown)
	else if(old_level >= MECH_FLOOD_DROWN_LEVEL && new_level < MECH_FLOOD_DROWN_LEVEL)
		to_chat(occupants, span_notice("The water drops below your head."))

/// Suffocates a pilot, unless they don't need to breathe.
/obj/vehicle/sealed/mecha/modular/proc/drown_pilot(mob/living/pilot, delta_time)
	if(pilot.stat == DEAD || HAS_TRAIT(pilot, TRAIT_IGNORE_SUFFOCATION))
		return
	if(ishuman(pilot))
		var/mob/living/carbon/human/human_pilot = pilot
		if(human_pilot.species.species_flags & NO_BREATHE)
			return
	// Losebreath stops them recovering between ticks, but is too slow on its own.
	pilot.Losebreath(3)
	pilot.adjustOxyLoss(MECH_FLOOD_OXYLOSS * delta_time)

/// Drains charge and may short out the exosuit.
/obj/vehicle/sealed/mecha/modular/proc/flood_electrics(delta_time)
	var/list/cells = get_power_cells()
	if(power != MECH_POWER_ON || !length(cells))
		return
	var/flooded = water_level / 100
	var/obj/item/cell/leaking = cells[1]
	use_power(min(get_charge(), leaking.maxcharge * MECH_FLOOD_CELL_LEAK / 100 * flooded * delta_time))
	if(prob(MECH_FLOOD_SHORT_CHANCE * flooded * delta_time))
		short_out()

/// Shuts the exosuit down. It can be powered up again.
/obj/vehicle/sealed/mecha/modular/proc/short_out()
	spark_system?.start()
	playsound(src, SFX_SPARKS, 50, TRUE)
	power_down("Short circuit! Power failure!")
