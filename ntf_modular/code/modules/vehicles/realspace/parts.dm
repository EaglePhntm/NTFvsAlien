/// A machine part. It can be unbolted, dragged off, and bolted into any vehicle with an empty place for one.
/obj/structure/realspace/part
	name = "vehicle part"
	outside = FALSE
	max_integrity = 200
	integrity_failure = 60
	obj_flags = CAN_BE_HIT|PROJ_IGNORE_DENSITY
	allow_pass_flags = PASS_PROJECTILE|PASSABLE
	coverage = 40
	/// Built into the hull, so whatever is done to the wall in front of it can be done to this
	var/built_in = FALSE
	/// Icon state in cabin_icon to use while mounted, for parts which are built into the cabin
	var/cabin_state
	var/cabin_icon = 'ntf_modular/icons/obj/vehicles/realspace_tankette.dmi'
	rebuild_material = /obj/item/stack/sheet/plasteel
	rebuild_amount = 10
	rebuild_time = 10 SECONDS

/obj/structure/realspace/part/Initialize(mapload)
	. = ..()
	if(istype(loc, /obj/structure/closet)) // a spare one, which isn't bolted to anything yet
		anchored = FALSE

/obj/structure/realspace/part/update_icon_state()
	. = ..()
	if(cabin_state)
		icon_state = initial(icon_state)

/obj/structure/realspace/part/update_icon(updates)
	. = ..()
	if(!vehicle || !cabin_state)
		return
	icon = cabin_icon
	icon_state = broken ? "[cabin_state]_broken" : cabin_state

/// The walls of a merged hull can't be clicked on themselves, so this has to pass it on to the one that's drawn over it
/obj/structure/realspace/part/Click(location, control, params)
	if(vehicle?.merged_hull && usr && vehicle.footprint[get_turf(usr)])
		var/list/modifiers = params2list(params)
		var/image/inside = vehicle.interior_images[src]
		var/at_x = text2num(modifiers["icon-x"]) + pixel_x + inside?.pixel_x
		var/at_y = text2num(modifiers["icon-y"]) + pixel_y + pixel_z + inside?.pixel_y
		var/obj/structure/realspace/shown = vehicle.get_inside_piece_at(loc, at_x, at_y, TRUE)
		if(shown && shown != src)
			return shown.Click(location, control, params)
	return ..()

/obj/structure/realspace/part/examine(mob/user)
	. = ..()
	. += span_notice("[vehicle ? "It can be unbolted with a wrench." : "It can be bolted onto a vehicle next to it with a wrench."]")

/obj/structure/realspace/part/projectile_hit(atom/movable/projectile/proj, cardinal_move, uncrossing)
	// It's in front of the walls, but only gets hit by somebody aiming for it
	if(outside && vehicle)
		return proj.original_target == src
	if(shielded_by_realspace_wall(src, proj, cardinal_move, uncrossing) || is_missed_for_crew(proj))
		return FALSE
	return ..()

/// What's mounted outside the hull has no wall in the way
/obj/structure/realspace/part/Adjacent(atom/neighbor, atom/target, atom/movable/mover)
	if(outside && !raised && vehicle && isturf(neighbor?.loc) && neighbor.z == z && get_dist(src, neighbor) <= 1)
		return TRUE
	return ..()

/// A part whose frame collapses drops out if there is anything left of it
/obj/structure/realspace/part/lose_support()
	if(broken)
		return ..()
	unmount()

/obj/structure/realspace/part/proc/unmount(turf/destination)
	vehicle?.detach(src)
	anchored = FALSE
	if(destination)
		forceMove(destination)
	update_appearance()

/obj/structure/realspace/part/wrench_act(mob/living/user, obj/item/I)
	if(user.do_actions)
		balloon_alert(user, "busy!")
		return TRUE
	if(vehicle)
		if(vehicle.speed)
			balloon_alert(user, "it's moving!")
			return TRUE
		balloon_alert_to_viewers("unbolting...")
		if(I.use_tool(src, user, 5 SECONDS, 0, 25, null, BUSY_ICON_BUILD) && vehicle && !vehicle.speed)
			unmount(get_turf(user))
		return TRUE
	var/datum/realspace_slot/found = find_slot(user)
	if(!found)
		balloon_alert(user, "no place for it here")
		return TRUE
	balloon_alert_to_viewers("bolting on...")
	if(I.use_tool(src, user, 5 SECONDS, 0, 25, null, BUSY_ICON_BUILD))
		mount(find_slot(user))
	return TRUE

/// An empty place for this on a vehicle within reach of the user
/obj/structure/realspace/part/proc/find_slot(mob/living/user)
	for(var/obj/structure/realspace/frame/frame in range(1, user))
		if(!frame.vehicle || frame.vehicle.speed)
			continue
		var/list/empty = frame.vehicle.get_empty_slots(get_turf(user), type)
		if(length(empty))
			return empty[1]

/obj/structure/realspace/part/proc/mount(datum/realspace_slot/new_slot)
	if(!new_slot || new_slot.piece || vehicle)
		return FALSE
	for(var/obj/structure/realspace/frame/frame in range(2, src))
		if(!(new_slot in frame.vehicle?.slots))
			continue
		pulledby?.stop_pulling()
		frame.vehicle.install(src, new_slot, frame.vehicle.slot_turf(new_slot))
		return TRUE
	return FALSE

/obj/structure/realspace/part/engine
	name = "vehicle engine"
	desc = "A diesel engine."
	icon_state = "carengine_static"
	/// Whether it charges the battery by itself
	var/has_alternator = FALSE
	damaged_icon = null
	max_integrity = 300
	integrity_failure = 100

/obj/structure/realspace/part/engine/update_icon_state()
	. = ..()
	if(broken)
		icon_state = "carengine_broken"
	else
		icon_state = vehicle?.engine_running ? "carengine_on" : "carengine_static"

/obj/structure/realspace/part/gearbox
	name = "vehicle gearbox"
	desc = "A gearbox and drive shaft. Without a working one a vehicle is stuck in first gear."
	icon_state = "axis_powered"
	layer = BELOW_TABLE_LAYER

/obj/structure/realspace/part/gearbox/obj_break(damage_flag)
	var/worked = !broken
	. = ..()
	var/mob/living/driver = vehicle?.get_driver()
	if(worked && driver)
		to_chat(driver, span_warning("The gearbox breaks. The engine is fine, but it's stuck in first gear."))
		driver.balloon_alert(driver, "gearbox breaks, stuck in first!")

/obj/structure/realspace/part/fuel_tank
	name = "vehicle fuel tank"
	desc = "A fuel tank."
	icon_state = "fueltank_small_tank"
	max_integrity = 150
	integrity_failure = 50
	var/capacity = 300

/obj/structure/realspace/part/fuel_tank/Initialize(mapload)
	. = ..()
	create_reagents(capacity)

/obj/structure/realspace/part/fuel_tank/examine(mob/user)
	. = ..()
	. += span_notice("It holds [round(reagents.total_volume)] of [capacity] units of fuel.")

/obj/structure/realspace/part/fuel_tank/obj_break(damage_flag)
	if(!broken)
		visible_message(span_danger("Fuel pours out of [src]!"))
		reagents.clear_reagents()
	return ..()

/obj/structure/realspace/part/fuel_tank/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/reagent_containers/jerrycan) || user.a_intent == INTENT_HARM)
		return ..()
	if(broken)
		balloon_alert(user, "it's leaking!")
		return TRUE
	var/amount = min(I.reagents.get_reagent_amount(/datum/reagent/fuel), capacity - reagents.total_volume)
	if(amount <= 0)
		balloon_alert(user, reagents.total_volume >= capacity ? "already full" : "out of fuel!")
		return TRUE
	I.reagents.remove_reagent(/datum/reagent/fuel, amount)
	reagents.add_reagent(/datum/reagent/fuel, amount)
	playsound(src, 'sound/effects/refill.ogg', 25, TRUE)
	balloon_alert(user, "[round(reagents.total_volume / capacity * 100)]% full")
	return TRUE

/obj/structure/realspace/part/wheel
	name = "vehicle wheel"
	desc = "A heavy duty wheel. It sits on the outside, where it can be reached and shot at."
	icon_state = "wheel_t_dark"
	outside = TRUE
	damaged_icon = null
	layer = ABOVE_MOB_LAYER
	max_integrity = 200
	integrity_failure = 60
	rebuild_amount = 5

/obj/structure/realspace/part/wheel/update_icon_state()
	. = ..()
	icon_state = broken ? "wheel_t_dark_broken" : "wheel_t_dark"

/// The sprite sticks out from under whichever side of the hull this is on
/obj/structure/realspace/part/wheel/setDir(newdir)
	. = ..()
	pixel_x = 0
	pixel_y = 0
	if(!vehicle)
		return
	switch(turn(vehicle.dir, slot.right * 2 < vehicle.width - 1 ? 90 : -90))
		if(NORTH)
			pixel_y = 5
		if(SOUTH)
			pixel_y = -19
		if(EAST)
			pixel_x = 18
		if(WEST)
			pixel_x = -17

/obj/structure/realspace/part/wheel/unmount(turf/destination)
	. = ..()
	setDir(dir)

// ---- Seats ----

/// A seat which goes along with its vehicle
/obj/structure/realspace/seat
	name = "vehicle seat"
	desc = "A seat with a harness. Better to be in it when the vehicle hits something."
	icon_state = "commanders_seat"
	outside = FALSE
	layer = BELOW_OBJ_LAYER
	max_integrity = 600
	buckle_flags = CAN_BUCKLE
	buckle_lying = -1
	allow_pass_flags = PASSABLE
	/// Icon state drawn over whoever sits in it
	var/occupied_state

/// Seats are what the vehicle is controlled with, so they're the last thing to go: nothing happens to them while anything else on their tile still works
/obj/structure/realspace/seat/take_damage(damage_amount, damage_type = BRUTE, armor_type = null, effects = TRUE, attack_dir, armour_penetration = 0, mob/living/blame_mob)
	for(var/obj/structure/realspace/piece in (vehicle ? loc : null))
		if(piece.vehicle != vehicle || piece.broken || istype(piece, /obj/structure/realspace/seat) || istype(piece, /obj/structure/realspace/frame))
			continue
		if(effects)
			play_attack_sound(damage_amount, damage_type, armor_type)
		return
	return ..()

/obj/structure/realspace/seat/update_overlays()
	. = ..()
	if(occupied_state && LAZYLEN(buckled_mobs))
		. += mutable_appearance(initial(icon), occupied_state, ABOVE_MOB_LAYER)

/// An empty seat is on top of the machinery. Whoever stands over it has a button to sit down with.
/obj/structure/realspace/seat/proc/update_layer()
	layer = (vehicle?.hide_interior && !LAZYLEN(buckled_mobs)) ? REALSPACE_SEAT_LAYER : initial(layer)

/obj/structure/realspace/seat/on_mounted()
	. = ..()
	update_layer()

/// Clicking it with an empty hand is enough to sit down
/obj/structure/realspace/seat/attack_hand(mob/living/user)
	. = ..()
	if(. || !vehicle?.has_seat_buttons || LAZYLEN(buckled_mobs) || user.buckled || !vehicle.footprint[user.loc] || !vehicle.same_deck(user, src))
		return
	return take_seat(user)

/obj/structure/realspace/seat/proc/take_seat(mob/living/user)
	if(user.loc != loc && !user.Move(loc, get_dir(user, src)))
		return FALSE
	return user_buckle_mob(user, user)

/obj/structure/realspace/seat/post_buckle_mob(mob/living/buckled_mob)
	. = ..()
	vehicle?.climb_down(buckled_mob)
	update_layer()
	update_appearance(UPDATE_OVERLAYS)
	vehicle?.update_seat_button(buckled_mob)
	if(vehicle && station)
		give_controls(buckled_mob)
		if(station.sees_outside())
			vehicle.refresh_interior(buckled_mob)
	vehicle?.refresh_sight(buckled_mob)
	vehicle?.check_heat()

/obj/structure/realspace/seat/post_unbuckle_mob(mob/living/buckled_mob)
	. = ..()
	QDEL_LIST(controls)
	station?.user_left(buckled_mob)
	vehicle?.close_menu(buckled_mob)
	update_layer()
	update_appearance(UPDATE_OVERLAYS)
	vehicle?.update_seat_button(buckled_mob)
	vehicle?.refresh_sight(buckled_mob)
	vehicle?.check_heat()

/obj/structure/realspace/seat/setDir(newdir)
	. = ..()
	for(var/mob/living/sitter AS in buckled_mobs)
		sitter.setDir(newdir)

/obj/structure/realspace/seat/user_buckle_mob(mob/living/buckling_mob, mob/living/user, check_loc = TRUE, silent)
	if(!vehicle)
		return FALSE
	return ..()

/obj/structure/realspace/seat/driver
	name = "driver's seat"
	desc = "A seat with a harness, a steering wheel and pedals. Push towards the front to accelerate, away from it to brake and reverse, and to a side to turn."
	icon_state = "driver_car"

/obj/structure/realspace/seat/driver/relaymove(mob/user, direction)
	if(!vehicle || user.incapacitated() || !(user in buckled_mobs))
		return FALSE
	if(!direction)
		return FALSE
	if(!vehicle.speed && (!vehicle.get_top_speed() || !vehicle.start_engine()) && TIMER_COOLDOWN_FINISHED(src, "realspace_dead"))
		TIMER_COOLDOWN_START(src, "realspace_dead", 3 SECONDS)
		balloon_alert(user, vehicle.engine_running ? "it won't move!" : vehicle.get_start_problem())
	vehicle.handle_input(direction)
	return TRUE
