#define OVEN_SMOKE_STATE_NONE 0
#define OVEN_SMOKE_STATE_GOOD 1
#define OVEN_SMOKE_STATE_NEUTRAL 2
#define OVEN_SMOKE_STATE_BAD 3

/// Bakes what is on the tray inside of it while the door is closed
/obj/machinery/oven
	parent_type = /obj/machinery/kitchen_machine
	name = "oven"
	desc = "Why do they call it oven when you of in the cold food of out hot eat the food?"
	icon_state = "oven_off"
	base_icon_state = "oven"
	/// The tray inside of this oven, if there is one
	var/obj/item/plate/oven_tray/used_tray
	/// Whether or not the oven is open
	var/open = FALSE
	var/datum/looping_sound/oven/oven_loop
	/// What kind of smoke is coming out of the oven
	var/smoke_state = OVEN_SMOKE_STATE_NONE

/obj/machinery/oven/Initialize(mapload)
	. = ..()
	oven_loop = new(list(src))
	add_tray_to_oven(new /obj/item/plate/oven_tray(src))

/obj/machinery/oven/Destroy()
	QDEL_NULL(oven_loop)
	QDEL_NULL(particles)
	used_tray?.forceMove(drop_location())
	return ..()

/obj/machinery/oven/examine(mob/user)
	. = ..()
	if(open)
		. += span_notice("Put raw food on the tray, then close the door to bake it. <b>Right click</b> with an empty hand to take the tray out.")
	else
		. += span_notice("It is closed. Open it to get to the tray.")
	if(used_tray)
		if(length(used_tray.contents))
			. += span_notice("Inside, you can see [english_list(used_tray.contents)].")
	else
		. += span_warning("It has no tray!")

/// Is this cooking something right now?
/obj/machinery/oven/proc/appears_active()
	return !open && length(used_tray?.contents) && has_power()

/obj/machinery/oven/update_icon_state()
	icon_state = "[base_icon_state]_[appears_active() ? "on" : "off"]"
	return ..()

/obj/machinery/oven/update_overlays()
	. = ..()
	if(open)
		var/mutable_appearance/door_overlay = mutable_appearance(icon, "[base_icon_state]_lid_open")
		door_overlay.pixel_y = -15
		. += door_overlay
		return
	. += mutable_appearance(icon, "[base_icon_state]_lid_closed")
	if(appears_active())
		. += emissive_appearance(icon, "[base_icon_state]_light_mask", src)

/obj/machinery/oven/process()
	if(!appears_active())
		set_smoke_state(OVEN_SMOKE_STATE_NONE)
		update_baking()
		return PROCESS_KILL
	use_power(active_power_usage)
	// We take the worst smoke state, so if something is burning we always know
	var/worst_state = OVEN_SMOKE_STATE_NONE
	for(var/obj/item/baked_item in used_tray.contents)
		var/signal_result = SEND_SIGNAL(baked_item, COMSIG_ITEM_OVEN_PROCESS, src, 2)
		if(signal_result & COMPONENT_HANDLED_BAKING)
			worst_state = max(worst_state, (signal_result & COMPONENT_BAKING_GOOD_RESULT) ? OVEN_SMOKE_STATE_GOOD : OVEN_SMOKE_STATE_NEUTRAL)
			continue
		// Finished food left in the oven burns
		var/obj/item/reagent_containers/food/snacks/finished_food = baked_item
		if(istype(finished_food) && !finished_food.cooking_prepared)
			finished_food.prepare_cooking()
			worst_state = max(worst_state, OVEN_SMOKE_STATE_GOOD)
			continue
		worst_state = OVEN_SMOKE_STATE_BAD
		if(prob(10))
			visible_message(span_danger("You smell a burnt smell coming from [src]!"))
	set_smoke_state(worst_state)

/obj/machinery/oven/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/plate/oven_tray))
		if(!open)
			balloon_alert(user, "it's closed!")
			return TRUE
		if(used_tray)
			balloon_alert(user, "already has a tray!")
			return TRUE
		if(user.transferItemToLoc(I, src))
			add_tray_to_oven(I)
			balloon_alert(user, "tray inserted")
		return TRUE
	if(open && used_tray && (istype(I, /obj/item/reagent_containers/food/snacks) || istype(I, /obj/item/storage/kitchen_tray)))
		return used_tray.attackby(I, user)
	return ..()

/// Adds a tray to the oven, making sure the stuff can get baked
/obj/machinery/oven/proc/add_tray_to_oven(obj/item/plate/oven_tray/tray)
	used_tray = tray
	tray.pixel_x = -2
	tray.pixel_y = -16
	tray.vis_flags |= VIS_INHERIT_PLANE
	if(!open)
		tray.vis_flags |= VIS_HIDE
	vis_contents += tray
	update_baking()

/obj/machinery/oven/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != used_tray)
		return
	used_tray.vis_flags &= ~(VIS_INHERIT_PLANE|VIS_HIDE)
	used_tray.pixel_x = 0
	used_tray.pixel_y = 0
	vis_contents -= used_tray
	used_tray = null
	if(!QDELETED(src))
		update_baking()

/obj/machinery/oven/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	open = !open
	balloon_alert(user, open ? "opened" : "closed")
	if(open)
		playsound(src, 'ntf_modular/sound/machines/oven/oven_open.ogg', 50, TRUE)
		set_smoke_state(OVEN_SMOKE_STATE_NONE)
		if(used_tray)
			used_tray.vis_flags &= ~VIS_HIDE
	else
		playsound(src, 'ntf_modular/sound/machines/oven/oven_close.ogg', 50, TRUE)
		if(used_tray)
			used_tray.vis_flags |= VIS_HIDE
			for(var/obj/item/reagent_containers/food/snacks/baked_item in used_tray.contents)
				baked_item.prepare_cooking()
				SEND_SIGNAL(baked_item, COMSIG_ITEM_OVEN_PLACED_IN, src, user)
	update_baking()
	return TRUE

/// Takes the tray out of an open oven. Returns TRUE if there was one.
/obj/machinery/oven/proc/take_tray(mob/living/user)
	if(!open || !used_tray)
		return FALSE
	var/obj/item/plate/oven_tray/tray = used_tray
	tray.forceMove(drop_location())
	user.put_in_hands(tray)
	return TRUE

/obj/machinery/oven/attack_hand_alternate(mob/living/user)
	. = ..()
	if(.)
		return
	return take_tray(user)

/obj/machinery/oven/power_change()
	. = ..()
	if(oven_loop)
		update_baking()

/// Starts or stops baking, depending on what is in here
/obj/machinery/oven/proc/update_baking()
	if(appears_active())
		start_processing()
		oven_loop?.start()
	else
		stop_processing()
		oven_loop?.stop()
		set_smoke_state(OVEN_SMOKE_STATE_NONE)
	update_appearance(UPDATE_ICON)

/obj/machinery/oven/proc/set_smoke_state(new_state)
	if(new_state == smoke_state)
		return
	smoke_state = new_state
	QDEL_NULL(particles)
	switch(smoke_state)
		if(OVEN_SMOKE_STATE_BAD)
			particles = new /particles/kitchen_smoke/burnt
		if(OVEN_SMOKE_STATE_NEUTRAL)
			particles = new /particles/kitchen_smoke/bad
		if(OVEN_SMOKE_STATE_GOOD)
			particles = new /particles/kitchen_smoke

/// An oven and a stove in one
/obj/machinery/oven/range
	name = "range"
	desc = "An oven AND a stove? I guess that's why it's got range!"
	icon_state = "range_off"
	base_icon_state = "range"
	active_power_usage = 700

/obj/machinery/oven/range/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/stove, -6, 14)
	if(mapload)
		var/datum/component/stove/stove = GetComponent(/datum/component/stove)
		stove.add_container(new /obj/item/reagent_containers/cup/soup_pot(src))

/obj/machinery/oven/range/examine(mob/user)
	. = ..()
	. += span_notice("With the door open, <b>right click</b> takes the tray out instead of switching the burners.")

/particles/kitchen_smoke
	icon = 'icons/effects/particles/smoke.dmi'
	icon_state = list("smoke_1" = 1, "smoke_2" = 1, "smoke_3" = 2)
	width = 100
	height = 100
	count = 50
	spawning = 0.3
	lifespan = 1.5 SECONDS
	fade = 1 SECONDS
	velocity = list(0, 0.3, 0)
	position = list(0, 14, 0)
	drift = generator(GEN_SPHERE, 0, 1, NORMAL_RAND)
	friction = 0.2
	gravity = list(0, 0.35)
	grow = 0.05
	scale = 0.4
	color = "#ffffff70"

/particles/kitchen_smoke/bad
	color = "#b0a89080"

/particles/kitchen_smoke/burnt
	color = "#303030c0"
	spawning = 0.6

#undef OVEN_SMOKE_STATE_NONE
#undef OVEN_SMOKE_STATE_GOOD
#undef OVEN_SMOKE_STATE_NEUTRAL
#undef OVEN_SMOKE_STATE_BAD
