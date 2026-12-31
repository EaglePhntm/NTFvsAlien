/*
 * Everything that leaves a puddle behind: bleeding, bottles and cups that break, liquid that gets splashed,
 * cans that burst and tanks that get torn open.
 */

/// How much blood one spurt adds to a pool. Smaller drips add up by chance, so on average nothing is lost.
#define BLOOD_SPILL_VOLUME 5
/// How much blood is left on the floor when someone is torn apart.
#define BLOOD_GIB_VOLUME 60
/// The most a broken tank leaves on the floor. The rest drains away.
#define TANK_SPILL_VOLUME 400

// ---- Blood ----

/// Leaves blood on the floor under this mob.
/mob/living/carbon/human/proc/spill_blood(amount)
	if(get_blood_id() == null)
		return
	var/turf/floor = get_turf(src)
	floor?.spill(list(/datum/reagent/blood = amount), list(/datum/reagent/blood = get_blood_data()))

/mob/living/carbon/human/drip(amt)
	. = ..()
	if(!. || !isturf(loc))
		return
	// Someone who walks leaves drops. Only blood that keeps falling on the same spot becomes a pool.
	if(!(locate(/obj/effect/decal/cleanable/blood/splatter) in loc))
		return
	if(amt >= BLOOD_SPILL_VOLUME)
		spill_blood(amt)
	else if(prob(amt / BLOOD_SPILL_VOLUME * 100))
		spill_blood(BLOOD_SPILL_VOLUME)

/mob/living/carbon/human/spawn_gibs()
	. = ..()
	spill_blood(BLOOD_GIB_VOLUME)

// ---- Splashing ----

/obj/item/reagent_containers/try_splash(mob/living/user, atom/target)
	var/will_spill = is_open_container() && reagents?.total_volume
	. = ..()
	// The container is only emptied half a second later, so it is all still in here.
	if(will_spill && !QDELETED(src))
		reagents.spill_at(target, ismob(target) ? 0.5 : 1)

// ---- Breaking ----

/// Empties the container over who it hits and leaves the rest on the floor, whether it had a lid on or not.
/obj/item/reagent_containers/proc/spill_on_break(atom/target, mob/user)
	if(QDELETED(src) || !target || !reagents?.total_volume)
		return
	if(isliving(target))
		if(ismob(user))
			log_combat(user, target, "broke a container over", src, "Reagents: [reagents.get_reagents()]")
	reagents.reaction(target, TOUCH)
	if(!isturf(target))
		reagents.reaction(get_turf(target), TOUCH, 0.5)
	reagents.spill_at(target, isliving(target) ? 0.5 : 1)
	reagents.clear_reagents()

/obj/item/reagent_containers/cup/glass/smash(atom/target, ranged = FALSE, break_top = FALSE)
	if(can_shatter)
		spill_on_break(target)
	return ..()

/obj/item/reagent_containers/cup/glass/bottle/smash(mob/living/target, mob/thrower, ranged = FALSE, break_top)
	// Thrown bottles come here with TRUE in the place of the thrower, and used to stop halfway without ever breaking.
	if(!ismob(thrower))
		if(thrower)
			ranged = TRUE
		thrower = null
	spill_on_break(target, thrower)
	return ..(target, thrower, ranged, break_top)

/obj/item/reagent_containers/cup/glass/bottle/juice/smallcarton/smash(atom/target, mob/thrower, ranged = FALSE)
	if(!ismob(thrower))
		thrower = null
	spill_on_break(target, thrower)
	return ..(target, thrower, ranged)

/obj/item/reagent_containers/food/drinks/bottle/smash(mob/living/target, mob/living/user)
	reagents?.spill_at(target, 0.5) // The other half is on the target already.
	return ..()

/obj/item/reagent_containers/food/drinks/bottle/throw_impact(atom/hit_atom, speed, bounce)
	. = ..()
	if(!can_shatter || QDELETED(src) || !isturf(loc)) // Not in someone's hands because they caught it.
		return
	var/turf/landed_on = loc
	spill_on_break(hit_atom)
	visible_message(span_warning("[src] shatters!"))
	playsound(landed_on, SFX_SHATTER, 25, TRUE, MEDIUM_SOUND_RANGE)
	new /obj/item/shard(landed_on)
	qdel(src)

/// Open beakers and buckets lose what is in them when they are thrown. Closed ones keep it.
/obj/item/reagent_containers/glass/throw_impact(atom/hit_atom, speed, bounce)
	. = ..()
	if(QDELETED(src) || !isturf(loc) || !is_open_container()) // Not in someone's hands because they caught it.
		return
	if(!reagents?.total_volume)
		return
	visible_message(span_warning("[src] spills all over!"))
	playsound(src, 'sound/effects/slosh.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)
	spill_on_break(hit_atom)

/obj/item/reagent_containers/cup/soda_cans/burst_soda(atom/target, hide_message = FALSE)
	if(target)
		reagents.spill_at(target)
	return ..()

/// What a torn open tank leaves on the floor, as list(type = volume).
/obj/structure/reagent_dispensers/proc/get_tank_spill()
	. = list()
	if(!reagents?.total_volume)
		return
	var/part = min(1, TANK_SPILL_VOLUME / reagents.total_volume)
	for(var/datum/reagent/liquid AS in reagents.reagent_list)
		.[liquid.type] = liquid.volume * part

/obj/structure/reagent_dispensers/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	var/turf/floor = loc
	var/list/held = disassembled ? null : get_tank_spill()
	. = ..()
	if(length(held) && isturf(floor))
		floor.spill(held)

// Explosions get rid of the tank at once, without breaking it first.
/obj/structure/reagent_dispensers/ex_act(severity)
	var/turf/floor = loc
	var/list/held = get_tank_spill()
	. = ..()
	if(QDELETED(src) && length(held) && isturf(floor))
		floor.spill(held)

#undef BLOOD_SPILL_VOLUME
#undef BLOOD_GIB_VOLUME
#undef TANK_SPILL_VOLUME
