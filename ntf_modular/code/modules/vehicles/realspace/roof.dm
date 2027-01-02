/*
 * The third deck: catwalks on top of a vehicle around its cockpit, in the open.
 *
 * Anybody can get up there by the ladders on the outside. They're carried along like everybody else aboard, but nothing
 * protects them, everybody can see them, and there are no railings.
 */

/datum/realspace_vehicle
	/// Somebody who is using the ladder, which doesn't count as falling
	var/mob/living/stepping_off

/// Goes up the ladder from the ground
/datum/realspace_vehicle/proc/climb_on_roof(mob/living/user, turf/spot)
	if(!footprint[spot] || footprint[user.loc] || user.buckled)
		return FALSE
	user.pulledby?.stop_pulling()
	user.stop_pulling()
	// Before going there, or they'd be in the cabin for a moment
	upstairs[user] = REALSPACE_ROOF_DECK
	user.set_fake_z(1, REALSPACE_ROOF_HEIGHT)
	user.forceMove(spot)
	refresh_interior(user)
	refresh_sight(user)
	return TRUE

/// Goes back down the ladder to the ground
/datum/realspace_vehicle/proc/climb_off_roof(mob/living/user, turf/spot)
	if(get_deck(user) != REALSPACE_ROOF_DECK || !spot || get_obstruction(spot))
		return FALSE
	stepping_off = user
	user.forceMove(spot)
	stepping_off = null
	return TRUE

/// The roof lurched. Everybody up there might go over the edge.
/datum/realspace_vehicle/proc/shake_off_roof(chance)
	if(decks < REALSPACE_ROOF_DECK)
		return
	for(var/mob/living/person AS in riders.Copy())
		if(get_deck(person) != REALSPACE_ROOF_DECK || !prob(chance))
			continue
		for(var/direction in shuffle(GLOB.cardinals))
			if(!footprint[get_step(person, direction)] && person.Move(get_step(person, direction), direction))
				break

// ---- Pieces ----

/obj/structure/realspace/part/roof_catwalk
	name = "catwalk"
	desc = "Somebody welded this on top. There's no railing."
	icon = 'icons/obj/smooth_objects/catwalk.dmi'
	icon_state = "catwalk-0"
	damaged_icon = null
	outside = TRUE
	layer = REALSPACE_WALL_LAYER + 0.04
	raised = TRUE
	pixel_z = REALSPACE_ROOF_HEIGHT
	has_interior_look = TRUE
	rebuild_material = /obj/item/stack/sheet/metal
	rebuild_amount = 2

/obj/structure/realspace/part/roof_catwalk/style_interior_image(image/inside)
	. = ..()
	inside.layer = REALSPACE_FLOOR_LAYER + 0.008

/obj/structure/realspace/part/roof_catwalk/setDir(newdir)
	. = ..()
	update_appearance(UPDATE_ICON_STATE)

/obj/structure/realspace/part/roof_catwalk/unmount(turf/destination)
	. = ..()
	pixel_z = 0

/// Joins up with the ones next to it. Which those are only depends on the way the vehicle faces.
/obj/structure/realspace/part/roof_catwalk/update_icon_state()
	. = ..()
	if(!vehicle || !slot)
		icon_state = "catwalk-0"
		return
	var/joined = NONE
	for(var/datum/realspace_slot/other AS in vehicle.slots)
		if(!ispath(other.path, type) || other == slot || !other.piece)
			continue
		var/x_off = vehicle.offset_x(other) - vehicle.offset_x(slot)
		var/y_off = vehicle.offset_y(other) - vehicle.offset_y(slot)
		if(max(abs(x_off), abs(y_off)) > 1)
			continue
		if(!x_off)
			joined |= y_off > 0 ? (1<<0) : (1<<1)
		else if(!y_off)
			joined |= x_off > 0 ? (1<<2) : (1<<3)
		else if(x_off > 0)
			joined |= y_off > 0 ? (1<<4) : (1<<5)
		else
			joined |= y_off > 0 ? (1<<7) : (1<<6)
	// A corner only counts with both of the sides next to it
	if((joined & 5) != 5)
		joined &= ~(1<<4)
	if((joined & 6) != 6)
		joined &= ~(1<<5)
	if((joined & 10) != 10)
		joined &= ~(1<<6)
	if((joined & 9) != 9)
		joined &= ~(1<<7)
	icon_state = "catwalk-[joined]"

/obj/structure/realspace/part/roof_catwalk/obj_break(damage_flag)
	. = ..()
	color = "#8a7a6a"

/obj/structure/realspace/part/roof_catwalk/on_fixed()
	color = null

/obj/structure/realspace/part/roof_ladder
	name = "outside ladder"
	desc = "It goes all the way to the top. Click it to climb up or down."
	icon_state = "none"
	damaged_icon = null
	outside = TRUE
	has_interior_look = TRUE
	interior_state = "none"
	layer = REALSPACE_WALL_LAYER + 0.03
	max_integrity = 200
	integrity_failure = 0

/obj/structure/realspace/part/roof_ladder/setDir(newdir)
	. = ..()
	place_on_edge(vehicle ? 20 : 0)
	if(dir == SOUTH)
		pixel_y = 0 // its feet are on the ground

/obj/structure/realspace/part/roof_ladder/update_overlays()
	. = ..()
	for(var/i in 0 to (vehicle ? 3 : 0))
		var/mutable_appearance/rungs = mutable_appearance('icons/obj/structures/structures.dmi', "ladder11", layer)
		rungs.pixel_y = i * 32
		. += rungs

// It hangs on the outside of the armour, which would count as being in the way of anybody trying to reach it
/obj/structure/realspace/part/roof_ladder/Click(location, control, params)
	var/mob/living/user = usr
	var/list/modifiers = params2list(params)
	if(!isliving(user) || !vehicle || modifiers[SHIFT_CLICK] || modifiers[CTRL_CLICK] || modifiers[ALT_CLICK] || modifiers[RIGHT_CLICK] || user.a_intent == INTENT_HARM || user.get_active_held_item())
		return ..()
	if(can_climb(user))
		INVOKE_ASYNC(src, PROC_REF(climb), user)
		return
	return ..()

/obj/structure/realspace/part/roof_ladder/proc/can_climb(mob/living/user)
	if(!vehicle || user.incapacitated() || user.buckled || user.do_actions || !isturf(user.loc) || !isnull(vehicle.underneath[user]))
		return FALSE
	if(vehicle.footprint[user.loc])
		return vehicle.get_deck(user) == REALSPACE_ROOF_DECK && user.loc == loc
	return user.z == z && get_dist(user, src) <= 1

/obj/structure/realspace/part/roof_ladder/proc/climb(mob/living/user)
	user.face_atom(src)
	balloon_alert(user, "climbing [vehicle.footprint[user.loc] ? "down" : "up"]...")
	// Whoever is still on the ground has to keep up with it
	if(!do_after(user, 2 SECONDS, FALSE, user, BUSY_ICON_GENERIC, ignore_turf_checks = TRUE, extra_checks = CALLBACK(src, PROC_REF(in_reach), user)))
		return
	finish_climb(user)

/obj/structure/realspace/part/roof_ladder/proc/in_reach(mob/living/user)
	return vehicle && (vehicle.footprint[user.loc] ? user.loc == loc : get_dist(user, src) <= 1)

/obj/structure/realspace/part/roof_ladder/proc/finish_climb(mob/living/user)
	if(!in_reach(user))
		return FALSE
	playsound(src, 'sound/effects/metalhit.ogg', 15, TRUE)
	if(!vehicle.footprint[user.loc])
		return vehicle.climb_on_roof(user, loc)
	if(vehicle.climb_off_roof(user, get_step(src, dir)))
		return TRUE
	balloon_alert(user, "something's in the way!")
	return FALSE
