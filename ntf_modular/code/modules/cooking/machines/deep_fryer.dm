/obj/machinery/deepfryer
	parent_type = /obj/machinery/kitchen_machine
	name = "deep fryer"
	desc = "Deep fried <i>everything</i>. Everything edible, at least."
	icon_state = "fryer_off"
	/// What's being fried right now
	var/obj/item/reagent_containers/food/snacks/frying
	/// How long it has been in the oil
	var/cook_time = 0
	/// How much oil is used every two seconds
	var/oil_use = 0.05
	var/datum/looping_sound/deep_fryer/fry_loop

/obj/machinery/deepfryer/Initialize(mapload)
	. = ..()
	create_reagents(50, OPENCONTAINER)
	reagents.add_reagent(/datum/reagent/consumable/nutriment/fat/oil, 25)
	fry_loop = new(list(src))

/obj/machinery/deepfryer/Destroy()
	QDEL_NULL(fry_loop)
	frying?.forceMove(drop_location())
	return ..()

/obj/machinery/deepfryer/examine(mob/user)
	. = ..()
	if(frying)
		. += span_notice("You can make out \a [frying] in the oil. Click the fryer with an empty hand to take it out.")
	. += span_notice("It has [round(get_oil(), 0.1)] units of oil left.")

/obj/machinery/deepfryer/update_icon_state()
	icon_state = frying ? "fryer_on" : "fryer_off"
	return ..()

/// How much of what is in here you can fry with
/obj/machinery/deepfryer/proc/get_oil()
	. = 0
	for(var/datum/reagent/thing AS in reagents.reagent_list)
		if(istype(thing, /datum/reagent/consumable/nutriment/fat) || istype(thing, /datum/reagent/consumable/cornoil))
			. += thing.volume

/obj/machinery/deepfryer/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM || !istype(I, /obj/item/reagent_containers/food/snacks))
		return ..()
	if(frying)
		balloon_alert(user, "already frying something!")
		return TRUE
	if(get_oil() < 1)
		balloon_alert(user, "no oil!")
		return TRUE
	if(!has_power())
		balloon_alert(user, "no power!")
		return TRUE
	if(HAS_TRAIT(I, TRAIT_FOOD_FRIED))
		to_chat(user, span_warning("Your cooking skills are not up to the legendary Doublefry technique."))
		return TRUE
	if(!user.transferItemToLoc(I, src))
		return TRUE
	frying = I
	cook_time = 0
	to_chat(user, span_notice("You put [I] into [src]."))
	flick("fryer_start", src)
	fry_loop.start()
	start_processing()
	update_appearance(UPDATE_ICON)
	return TRUE

/obj/machinery/deepfryer/process()
	if(!frying || !has_power())
		fry_loop.stop()
		return PROCESS_KILL
	use_power(active_power_usage)
	var/old_time = cook_time
	cook_time += 2 SECONDS
	if(get_oil() >= oil_use)
		var/to_use = oil_use
		for(var/datum/reagent/thing AS in reagents.reagent_list)
			if(!istype(thing, /datum/reagent/consumable/nutriment/fat) && !istype(thing, /datum/reagent/consumable/cornoil))
				continue
			var/taken = min(thing.volume, to_use)
			to_use -= taken
			frying.reagents.maximum_volume = max(frying.reagents.maximum_volume, frying.reagents.total_volume + taken)
			frying.reagents.add_reagent(thing.type, taken, no_react = TRUE)
			reagents.remove_reagent(thing.type, taken)
			break
	if(old_time < FRYING_TIME_PERFECT && cook_time >= FRYING_TIME_PERFECT)
		playsound(src, 'sound/machines/ding.ogg', 50, TRUE)
		visible_message(span_notice("[src] dings!"))
	else if(old_time < FRYING_TIME_BURNT && cook_time >= FRYING_TIME_BURNT)
		visible_message(span_warning("[src] emits an acrid smell!"))

/obj/machinery/deepfryer/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != frying)
		return
	if(!QDELETED(frying))
		frying.apply_frying(cook_time)
	frying = null
	cook_time = 0
	fry_loop?.stop()
	stop_processing()
	if(!QDELETED(src))
		update_appearance(UPDATE_ICON)

/obj/machinery/deepfryer/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!frying)
		return
	var/obj/item/fried = frying
	to_chat(user, span_notice("You eject [fried] from [src]."))
	flick("fryer_stop", src)
	fried.forceMove(drop_location())
	user.put_in_hands(fried)
	return TRUE
