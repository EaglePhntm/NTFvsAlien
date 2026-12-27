/datum/antagonist/colony/arsonist
	name = "Arsonist"
	description = " Pour accelerant around the colony, set it on fire and don't get caught."
	show_in_antagpanel = TRUE
	max_count = 2
	who_can = "Colonists only, except the marshals and prisoners"
	suspect_name = "Unidentified Arsonist"
	crime = "Arson"
	crime_details = "Suspected of a string of fires in the colony. An accelerant was found at every scene."
	gear = list(
		/obj/item/accelerant_can = 2,
		/obj/item/fire_timer = 3,
		/obj/item/explosive/grenade/incendiary/molotov = 5,
		/obj/item/tool/lighter/zippo = 1,
		/obj/item/clothing/gloves/black = 1,
	)
	briefing = list(
		"You are here to burn the place down. The police are looking for an arsonist, but don't know it is you.",
		"Pour accelerant from your cans onto the floor, tile by tile. Anything burning sets it off, and the fire runs along the trail.",
		"A fire timer lights what it lies on after a delay, so you can be somewhere else. Only fires fed by your accelerant count.",
	)

/datum/antagonist/colony/arsonist/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/arsonist/make_objectives()
	add_objective(/datum/objective/colony/burn)
	add_objective(/datum/objective/colony/burn_places)
	add_objective(/datum/objective/colony/survive)

/// A patch of this arsonist's accelerant went up.
/datum/antagonist/colony/arsonist/proc/on_burned(turf/burned)
	var/datum/objective/colony/burn/tiles = locate() in objectives
	if(tiles && tiles.progress < tiles.target_amount)
		tiles.progress++
		if(tiles.progress == tiles.target_amount || !(tiles.progress % 10))
			to_chat(owner.current, span_notice("[tiles.progress] of [tiles.target_amount] tiles burned."))
	var/datum/objective/colony/burn_places/places = locate() in objectives
	var/area/place = get_area(burned)
	if(places && !(place.type in places.burned_areas))
		places.burned_areas += place.type
		places.add_progress()
		add_to_record("Suspicious fire in [get_area_name(place, TRUE)]. Traces of accelerant.")

/datum/objective/colony/burn
	name = "burn tiles"
	target_amount = 40

/datum/objective/colony/burn/New(text)
	explanation_text = "Burn [target_amount] tiles with your accelerant."
	return ..()

/datum/objective/colony/burn_places
	name = "burn places"
	target_amount = 3
	var/list/burned_areas = list()

/datum/objective/colony/burn_places/New(text)
	explanation_text = "Start fires in [target_amount] different places."
	return ..()

/obj/item/accelerant_can
	name = "unmarked can"
	desc = "A dented can with a strong smell of solvent. Use it on the floor to pour."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "accelerant"
	w_class = WEIGHT_CLASS_SMALL
	/// Tiles it can still cover.
	var/uses = 30

/obj/item/accelerant_can/examine(mob/user)
	. = ..()
	. += span_notice("There is enough left for [uses] tile\s.")

/obj/item/accelerant_can/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag)
		return
	var/turf/open/floor = get_turf(target)
	if(!istype(floor) || (target != floor && !istype(target, /obj/effect)))
		return
	if(!uses)
		balloon_alert(user, "empty!")
		return
	if(locate(/obj/effect/accelerant) in floor)
		balloon_alert(user, "already wet!")
		return
	uses--
	playsound(floor, 'sound/effects/slosh.ogg', 20, TRUE)
	new /obj/effect/accelerant(floor, user.mind)

/// Spilled accelerant. Goes up when anything hot touches it, and takes its neighbours with it.
/obj/effect/accelerant
	name = "oily puddle"
	desc = "It smells like solvent. Keep fire away from it."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "puddle"
	anchored = TRUE
	layer = LOW_OBJ_LAYER
	mouse_opacity = MOUSE_OPACITY_ICON
	var/datum/weakref/poured_by
	var/burning = FALSE

/obj/effect/accelerant/Initialize(mapload, datum/mind/pourer)
	. = ..()
	if(pourer)
		poured_by = WEAKREF(pourer)

/obj/effect/accelerant/fire_act(burn_level)
	catch_fire()

/obj/effect/accelerant/attackby(obj/item/I, mob/user, params)
	if(I.heat > 400 || (iswelder(I) && astype(I, /obj/item/tool/weldingtool).isOn()))
		user.visible_message(span_danger("[user] sets fire to \the [src]!"), span_danger("You set fire to \the [src]!"))
		log_combat(user, src, "set fire to")
		catch_fire()
		return TRUE
	return ..()

/obj/effect/accelerant/proc/catch_fire()
	if(burning)
		return
	burning = TRUE
	addtimer(CALLBACK(src, PROC_REF(burn)), 0.3 SECONDS)

/obj/effect/accelerant/proc/burn()
	var/turf/here = get_turf(src)
	here.ignite(rand(20, 30), 15, "red", 5, 10)
	for(var/turf/neighbour AS in RANGE_TURFS(1, here))
		var/obj/effect/accelerant/puddle = locate() in neighbour
		puddle?.catch_fire()
	var/datum/mind/pourer = poured_by?.resolve()
	var/datum/antagonist/colony/arsonist/arsonist = pourer?.has_antag_datum(/datum/antagonist/colony/arsonist)
	arsonist?.on_burned(here)
	qdel(src)

/obj/item/fire_timer
	name = "kitchen timer"
	desc = "A wind-up kitchen timer with a strip of matches taped to it. Use it in your hand to wind it up, then leave it somewhere flammable."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "fire_timer"
	w_class = WEIGHT_CLASS_TINY
	var/armed = FALSE

/obj/item/fire_timer/attack_self(mob/user)
	. = ..()
	if(armed)
		balloon_alert(user, "already ticking!")
		return
	var/seconds = tgui_input_number(user, "Seconds until it strikes", "Kitchen timer", 60, 300, 10)
	if(!seconds || armed || QDELETED(src) || !user.is_holding(src) || user.incapacitated())
		return
	armed = TRUE
	desc = "It is ticking."
	balloon_alert(user, "[seconds] seconds")
	playsound(src, 'sound/machines/click.ogg', 20, TRUE)
	addtimer(CALLBACK(src, PROC_REF(strike)), seconds SECONDS)

/obj/item/fire_timer/proc/strike()
	var/turf/here = get_turf(src)
	if(here)
		here.ignite(10, 10, "red", 2, 5)
		var/obj/effect/accelerant/puddle = locate() in here
		puddle?.catch_fire()
	qdel(src)
