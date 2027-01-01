/*
 * The hull keeps noise out. Whoever is inside hears what comes from outside, and the vehicle's own engine and gun, more
 * quietly. What happens in the cabin itself, like switches, the locker or somebody talking, sounds as usual.
 */

/datum/realspace_vehicle
	/// Set while the vehicle makes a noise which comes from outside the cabin, although it's played on one of its tiles
	var/hull_noise = FALSE
	/// When each kind of impact can be heard again, by sound
	var/list/impact_times = list()

/// Plays a noise the vehicle makes on the outside
/datum/realspace_vehicle/proc/play_hull_noise(atom/source, soundin, vol, vary = TRUE, sound_range = DEFAULT_SOUND_RANGE)
	hull_noise = TRUE
	playsound(source, soundin, vol, vary, sound_range)
	hull_noise = FALSE

/**
 * Something hits this piece or breaks it. A blast does that to every piece of the vehicle at the same moment, and that many
 * copies of a sound on top of each other are deafening. So there's only ever one of each kind for the whole vehicle.
 */
/obj/structure/realspace/proc/play_impact(soundin, vol)
	if(!vehicle)
		playsound(src, soundin, vol, TRUE, MEDIUM_SOUND_RANGE)
		return
	if(world.time < vehicle.impact_times[soundin])
		return
	vehicle.impact_times[soundin] = world.time + REALSPACE_IMPACT_GAP
	if(outside)
		vehicle.play_hull_noise(src, soundin, vol, TRUE, MEDIUM_SOUND_RANGE)
	else
		playsound(src, soundin, vol, TRUE, MEDIUM_SOUND_RANGE)

/obj/structure/realspace/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	play_impact(hit_sound, 15)

/obj/structure/realspace/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	play_impact('sound/effects/meteorimpact.ogg', 20)
	return ..()

/obj/structure/realspace/add_debris_element()
	AddElement(/datum/element/debris/realspace, null, -40, 8, 0.7)

/datum/element/debris/realspace
	bounce_volume = 15

/datum/looping_sound
	/// Vehicle whose engine this is
	var/datum/realspace_vehicle/hull

/datum/looping_sound/play(soundfile, volume_override)
	if(!hull)
		return ..()
	hull.hull_noise = TRUE
	. = ..()
	hull.hull_noise = FALSE

/// Whether the hull is between somebody inside and the place a sound comes from
/datum/realspace_vehicle/proc/is_muffled(mob/living/listener, turf/origin)
	if(get_deck(listener) == REALSPACE_ROOF_DECK)
		return FALSE
	return hull_noise || !footprint[origin]

/mob/living/playsound_local(turf/turf_source, soundin, vol, vary, frequency, falloff, is_global, channel = 0, sound/sound_to_use, distance_multiplier = 1)
	if(client && isturf(turf_source) && HAS_TRAIT(src, TRAIT_REALSPACE_RIDER))
		var/obj/structure/realspace/frame/floor = locate() in get_turf(src)
		if(floor?.vehicle?.is_muffled(src, turf_source))
			vol *= REALSPACE_MUFFLED_VOLUME
	return ..(turf_source, soundin, vol, vary, frequency, falloff, is_global, channel, sound_to_use, distance_multiplier)
