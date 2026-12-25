/**
 * Don't leave food on the floor, that's how we get ants.
 *
 * Fresh food that somebody dropped on the bare floor goes bad after a while. Food on tables, in containers, in somebody's
 * hands or still in its packaging is fine, and so is everything that has been lying around since the start of the round.
 */

#define ROT_TIME (10 MINUTES)
#define ROT_TIME_GROSS (7 MINUTES)
#define ROT_TIME_RAW (5 MINUTES)

/obj/item/reagent_containers/food/snacks
	/// Never goes bad
	var/preserved_food = FALSE
	/// What this rots into
	var/decomp_type = /obj/item/food/badrecipe/moldy
	/// How long this lasts on the floor, null to go by the kind of food
	var/rot_time
	/// How much of that is left
	var/rot_left
	var/rot_timer

/// Only things that were cooked, picked or butchered go bad
/obj/item/reagent_containers/food/snacks/proc/can_rot()
	return !preserved_food && !package && (chef_made || istype(src, /obj/item/food) || istype(src, /obj/item/reagent_containers/food/snacks/grown) || istype(src, /obj/item/reagent_containers/food/snacks/meat))

/// Is it lying on the bare floor?
/obj/item/reagent_containers/food/snacks/proc/on_dirty_floor()
	if(!isopenturf(loc))
		return FALSE
	for(var/obj/thing in loc)
		if(thing != src && (istype(thing, /obj/structure) || ismachinery(thing)))
			return FALSE
	return TRUE

/obj/item/reagent_containers/food/snacks/dropped(mob/user)
	. = ..()
	if(QDELETED(src) || !can_rot())
		return
	if(isnull(rot_left))
		if(isnull(rot_time))
			rot_time = (foodtypes & RAW) ? ROT_TIME_RAW : ((foodtypes & GROSS) ? ROT_TIME_GROSS : ROT_TIME)
		rot_left = rot_time
	stop_rotting()
	rot_timer = addtimer(CALLBACK(src, PROC_REF(rot)), rot_left, TIMER_STOPPABLE)

/obj/item/reagent_containers/food/snacks/pickup(mob/user)
	. = ..()
	stop_rotting()

/obj/item/reagent_containers/food/snacks/proc/stop_rotting()
	if(!rot_timer)
		return
	if(on_dirty_floor())
		rot_left = max(timeleft(rot_timer), 1 SECONDS)
	deltimer(rot_timer)
	rot_timer = null

/obj/item/reagent_containers/food/snacks/proc/rot()
	rot_timer = null
	if(!on_dirty_floor())
		return
	visible_message(span_warning("[src] gets overtaken by mold! Gross!"))
	if(decomp_type)
		var/obj/item/reagent_containers/food/snacks/remains = new decomp_type(loc)
		remains.pixel_x = pixel_x
		remains.pixel_y = pixel_y
		reagents?.trans_to(remains, reagents.total_volume)
	qdel(src)

/obj/item/reagent_containers/food/snacks/examine(mob/user)
	. = ..()
	if(isnull(rot_left))
		return
	switch((rot_timer && on_dirty_floor() ? timeleft(rot_timer) : rot_left) / rot_time)
		if(0.5 to 0.75)
			. += span_notice("[src] looks kinda stale.")
		if(0.25 to 0.5)
			. += span_notice("[src] is starting to look pretty gross.")
		if(0 to 0.25)
			. += span_danger("[src] barely looks edible.")

/obj/item/food/badrecipe
	parent_type = /obj/item/reagent_containers/food/snacks/badrecipe

/obj/item/food/badrecipe/moldy
	name = "moldy mess"
	desc = "A rancid, disgusting culture of mold and ants. Somewhere under there, at <i>some point,</i> there was food."
	list_reagents = list(/datum/reagent/consumable/mold = 30)
	foodtypes = GROSS
	decomp_type = null

/obj/item/food/badrecipe/moldy/Initialize(mapload)
	. = ..()
	if(!mapload)
		addtimer(CALLBACK(src, PROC_REF(attract_ants)), 30 SECONDS)

/obj/item/food/badrecipe/moldy/proc/attract_ants()
	if(on_dirty_floor() && !(locate(/obj/effect/decal/cleanable/ants) in loc))
		new /obj/effect/decal/cleanable/ants(loc)

/datum/reagent/consumable/mold
	name = "Mold"
	description = "This condiment will make any food break the mold. Or your stomach."
	color = "#708a88"
	taste_description = "rancid fungus"

/datum/reagent/consumable/mold/on_mob_life(mob/living/L, metabolism)
	if(prob(10))
		L.adjustToxLoss(1)
	if(prob(4) && ishuman(L))
		var/mob/living/carbon/human/eater = L
		eater.vomit()
	return ..()

/datum/reagent/ants
	name = "Ants"
	description = "A genetic crossbreed between ants and termites, their bites land at a 3 on the Schmidt Pain Scale."
	color = "#993333"
	taste_description = "tiny legs scuttling down the back of your throat"

/datum/reagent/ants/on_mob_life(mob/living/L, metabolism)
	L.adjustBruteLoss(clamp(volume * 0.05, 0.1, 2))
	if(prob(5))
		to_chat(L, span_warning(pick("You feel ants crawling around your insides!", "Something is biting you from the inside!")))
	return ..()

/obj/effect/decal/cleanable/ants
	name = "space ants"
	desc = "A small colony of space ants. They're normally used to the vacuum of space, so they can't climb too well. A container would hold them."
	icon = 'ntf_modular/icons/obj/plant_materials.dmi'
	icon_state = "ants"
	gender = PLURAL
	density = FALSE
	anchored = TRUE
	layer = ABOVE_OPEN_TURF_LAYER

/obj/effect/decal/cleanable/ants/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/reagent_containers/glass) || !I.reagents || I.reagents.holder_full())
		return ..()
	I.reagents.add_reagent(/datum/reagent/ants, 5)
	to_chat(user, span_notice("You scoop up the ants with [I]."))
	qdel(src)
	return TRUE

#undef ROT_TIME
#undef ROT_TIME_GROSS
#undef ROT_TIME_RAW
