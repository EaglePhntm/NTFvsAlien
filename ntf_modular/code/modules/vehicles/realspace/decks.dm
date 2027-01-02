/*
 * Vehicles with two levels, one above the other.
 *
 * Hardly any map has a second level to put the upper one on, so both stand on the same tiles. Everybody only sees and
 * touches what's on their own level, and gets from one to the other by the ladder. The upper one is a cockpit with
 * catwalks around it, which count as decks of their own: people in the cockpit are hidden, and look at everything from
 * where they really are, while the catwalks are drawn high up. A door in the cockpit's wall goes from one to the other.
 *
 * Keeping the levels apart is done by the fake z levels in modules/fake_z, this is about who is on which.
 */

/datum/realspace_vehicle
	var/decks = 1
	/// People and things which aren't on the lower deck = the one they're on
	var/list/upstairs = list()
	/// Things which only one deck can see = the blank which the other one gets instead
	var/list/deck_blanks = list()
	var/deck_refresh
	/// Places of the tiles the cockpit is on, for vehicles which only have one on some of them
	var/list/cockpit_tiles = list()
	/// Things on the catwalks = how people in the cockpit see them, level with themselves
	var/list/lookout_images = list()
	var/lookout_timer

/// 1 for the lower deck, 2 for the cockpit, 3 for the catwalks around it, 0 for what's part of all of them
/datum/realspace_vehicle/proc/get_deck(atom/movable/thing)
	if(decks < 2)
		return 0
	if(pieces[thing])
		return astype(pieces[thing], /datum/realspace_slot).deck
	return upstairs[thing] || 1

/// The fake z level which pieces on a deck are on
/datum/realspace_vehicle/proc/get_level(deck)
	return deck ? (deck > 1) : FAKE_Z_ANY

/datum/realspace_vehicle/proc/same_deck(atom/movable/one, atom/movable/other)
	var/first = get_deck(one)
	var/second = get_deck(other)
	return !first || !second || first == second

/// Whether something is up where the cockpit and the catwalks are
/datum/realspace_vehicle/proc/is_upstairs(atom/movable/thing)
	return thing && get_deck(thing) > 1

/// Which level a shot goes through. That's the lower one, unless it comes from the upper one or is aimed at it.
/datum/realspace_vehicle/proc/is_shot_upstairs(atom/movable/projectile/proj)
	return is_upstairs(proj.original_target) || is_upstairs(proj.firer)

/datum/realspace_vehicle/proc/is_cockpit(turf/spot)
	var/obj/structure/realspace/frame/frame = footprint[spot]
	return frame?.slot && cockpit_tiles["[frame.slot.forward],[frame.slot.right]"]

/// Something upstairs went through the door between the cockpit and the catwalks
/datum/realspace_vehicle/proc/settle_deck(atom/movable/thing, turf/spot)
	if(upstairs[thing] && length(cockpit_tiles))
		set_deck(thing, is_cockpit(spot) ? 2 : REALSPACE_ROOF_DECK)

/// Moves something from one deck to the other
/datum/realspace_vehicle/proc/set_deck(atom/movable/thing, new_deck)
	if(decks < 2 || new_deck == get_deck(thing))
		return
	forget_deck(thing)
	if(new_deck > 1)
		upstairs[thing] = new_deck
		thing.set_fake_z(1, new_deck == REALSPACE_ROOF_DECK ? REALSPACE_ROOF_HEIGHT : 0)
		if(!(thing in riders)) // when those leave it's taken care of already
			RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(forget_deck))
	if(hide_interior)
		update_concealment(thing, is_sealed(thing.loc))
	refresh_decks()
	if(isliving(thing))
		refresh_interior(thing)
		refresh_sight(thing)

/datum/realspace_vehicle/proc/forget_deck(atom/movable/thing)
	SIGNAL_HANDLER
	if(!upstairs[thing])
		return
	thing.set_fake_z(FAKE_Z_GROUND)
	upstairs -= thing
	if(!(thing in riders))
		UnregisterSignal(thing, COMSIG_QDELETING)

/// Things end up on the deck they came from: that of whoever dropped them, or of the machine they fell out of
/datum/realspace_vehicle/proc/sort_onto_deck(atom/movable/arrived, atom/old_loc)
	if(decks < 2)
		return
	if(!upstairs[arrived] && ismovable(old_loc) && (upstairs[old_loc] || (pieces[old_loc] && get_deck(old_loc) > 1)))
		set_deck(arrived, get_deck(old_loc))
	else if(isnull(deck_blanks[arrived]))
		refresh_decks()

/// Shows everybody aboard their own deck only. A lot can change at once, so this waits for a moment.
/datum/realspace_vehicle/proc/refresh_decks()
	if(decks < 2 || deck_refresh || !built)
		return
	deck_refresh = addtimer(CALLBACK(src, PROC_REF(refresh_decks_now)), 1, TIMER_STOPPABLE)

/datum/realspace_vehicle/proc/refresh_decks_now()
	deltimer(deck_refresh)
	deck_refresh = null
	for(var/mob/living/rider AS in riders)
		hide_decks_from(rider)
	for(var/obj/structure/realspace/part/roof_catwalk/catwalk in pieces) // one may have been added or lost
		catwalk.update_appearance(UPDATE_ICON_STATE)
	deck_blanks.Cut()
	for(var/turf/spot AS in footprint)
		for(var/atom/movable/thing AS in spot)
			if((!is_piece(thing) && !is_aboard(thing)) || !get_deck(thing))
				continue
			var/image/blank = image(null, thing)
			blank.override = TRUE
			blank.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
			deck_blanks[thing] = blank
	for(var/mob/living/rider AS in riders)
		if(!rider.client || sees_outside(rider))
			continue
		var/list/hidden = list()
		for(var/atom/movable/thing AS in deck_blanks)
			var/image/inside = interior_images[thing]
			if(!hides_from(rider, thing))
				if(inside)
					rider.client.images |= inside
				continue
			if(inside) // or it'd be drawn as well
				rider.client.images -= inside
			hidden += deck_blanks[thing]
		rider.client.images += hidden
	lookout_tick()

/// The catwalks can be seen from the cockpit, as they're level with it
/datum/realspace_vehicle/proc/hides_from(mob/living/rider, atom/movable/thing)
	if(get_deck(rider) == 2 && get_deck(thing) == REALSPACE_ROOF_DECK)
		return !is_piece(thing) // these have a picture instead
	return !same_deck(rider, thing)

/// Shows people in the cockpit who and what is on the catwalks
/datum/realspace_vehicle/proc/lookout_tick()
	deltimer(lookout_timer)
	lookout_timer = null
	var/list/viewers = list()
	for(var/mob/living/rider AS in riders)
		if(!rider.client)
			continue
		for(var/thing in lookout_images)
			rider.client.images -= lookout_images[thing]
		if(get_deck(rider) == 2 && !sees_outside(rider))
			viewers += rider
	lookout_images.Cut()
	if(!length(viewers) || !built)
		return
	for(var/atom/movable/thing AS in upstairs)
		if(upstairs[thing] != REALSPACE_ROOF_DECK)
			continue
		var/mutable_appearance/look = new(thing)
		look.layer = MOB_LAYER
		look.pixel_x = 0 // it's stuck to them already
		look.pixel_y = 0
		look.pixel_z = -REALSPACE_ROOF_HEIGHT
		var/image/picture = image(null, thing)
		picture.appearance = look
		picture.dir = thing.dir
		lookout_images[thing] = picture
	if(!length(lookout_images))
		return
	for(var/mob/living/viewer AS in viewers)
		for(var/thing in lookout_images)
			viewer.client.images += lookout_images[thing]
	lookout_timer = addtimer(CALLBACK(src, PROC_REF(lookout_tick)), REALSPACE_HEAT_INTERVAL, TIMER_STOPPABLE)

/datum/realspace_vehicle/proc/hide_decks_from(mob/living/rider)
	if(!rider.client)
		return
	for(var/thing in deck_blanks)
		rider.client.images -= deck_blanks[thing]
	for(var/thing in lookout_images)
		rider.client.images -= lookout_images[thing]

/// The floor of the cockpit, which others see as the roof on it
/obj/structure/realspace/part/cockpit_floor
	name = "cockpit"
	desc = "A small armoured room on top of the vehicle."
	icon_state = "roof_steel"
	damaged_icon = null
	outside = TRUE
	raised = TRUE
	pixel_z = REALSPACE_ROOF_HEIGHT
	layer = REALSPACE_WALL_LAYER + 0.06
	color = REALSPACE_COCKPIT_COLOR
	has_interior_look = TRUE
	interior_state = "frame_steel"
	max_integrity = 400

/obj/structure/realspace/part/cockpit_floor/style_interior_image(image/inside)
	. = ..()
	inside.layer = REALSPACE_FLOOR_LAYER + 0.007
	inside.color = "#b9c4c8"
	inside.mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/structure/realspace/part/cockpit_floor/unmount(turf/destination)
	. = ..()
	pixel_z = 0

/// Whoever aims at the roof means the wall on their side
/obj/structure/realspace/part/cockpit_floor/Click(location, control, params)
	if(!vehicle || !usr)
		return ..()
	var/towards = get_dir(src, usr)
	for(var/obj/structure/realspace/wall/wall in loc)
		if(wall.vehicle == vehicle && wall.raised && (wall.dir & towards))
			return wall.Click(location, control, params)
	return ..()

/obj/structure/realspace/part/deck_ladder
	name = "ladder"
	desc = "It goes from one deck to the other."
	icon = 'icons/obj/structures/structures.dmi'
	icon_state = "ladder11"
	damaged_icon = null
	max_integrity = 300
	integrity_failure = 0
	pixel_x = 9
	/// What climbers hold on to. It never moves relative to the ladder, so that climbing isn't interrupted when the ladder does.
	var/obj/effect/abstract/rungs

/obj/structure/realspace/part/deck_ladder/Initialize(mapload)
	. = ..()
	rungs = new(src)

/obj/structure/realspace/part/deck_ladder/Destroy()
	QDEL_NULL(rungs)
	return ..()

/obj/structure/realspace/part/deck_ladder/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	climb(user)
	return TRUE

/obj/structure/realspace/part/deck_ladder/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	if(xeno_attacker.a_intent == INTENT_HARM)
		return ..()
	climb(xeno_attacker)
	return TRUE

/obj/structure/realspace/part/deck_ladder/proc/climb(mob/living/user)
	if(!vehicle || !vehicle.is_aboard(user) || user.buckled || user.do_actions || vehicle.get_deck(user) == REALSPACE_ROOF_DECK)
		return FALSE
	var/new_deck = vehicle.get_deck(user) == 2 ? 1 : 2
	balloon_alert(user, "climbing [new_deck == 2 ? "up" : "down"]...")
	return do_after(user, 1 SECONDS, FALSE, rungs, BUSY_ICON_GENERIC, ignore_turf_checks = TRUE) && finish_climb(user)

/obj/structure/realspace/part/deck_ladder/proc/finish_climb(mob/living/user)
	if(!vehicle?.is_aboard(user) || user.buckled || !user.Adjacent(src) || vehicle.get_deck(user) == REALSPACE_ROOF_DECK)
		return FALSE
	var/new_deck = vehicle.get_deck(user) == 2 ? 1 : 2
	playsound(src, 'sound/effects/metalhit.ogg', 15, TRUE)
	var/atom/movable/dragged = user.pulling
	if(dragged && !vehicle.is_aboard(dragged))
		dragged = null
	// There's a hole in the floor here, and only here
	for(var/atom/movable/climber AS in dragged ? list(user, dragged) : list(user))
		vehicle.set_deck(climber, 1)
		if(climber.loc != loc)
			climber.forceMove(loc)
		vehicle.set_deck(climber, new_deck)
	if(dragged)
		user.start_pulling(dragged)
	return TRUE
