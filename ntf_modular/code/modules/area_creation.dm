/*
 * The button above the crafting one. It turns the enclosed room you're standing in into a new area,
 * or adds the room to an area next to it, so the room can have its own APC.
 */

#define MAX_NEW_AREA_SIZE 300
#define AREA_CREATION_TIME (10 SECONDS)

/area/player_made
	name = "New Room"
	icon_state = "blue"
	unique = FALSE
	outside = FALSE
	ceiling = CEILING_METAL
	// Nothing is powered until someone builds an APC.
	power_light = FALSE
	power_equip = FALSE
	power_environ = FALSE

/atom/movable/screen/area_creation
	name = "create area"
	icon = 'ntf_modular/icons/placeholder_sprites.dmi'
	icon_state = "area_button_Midnight"
	screen_loc = "EAST-4:22,SOUTH:21"
	mouse_over_pointer = MOUSE_HAND_POINTER

/datum/component/personal_crafting/create_mob_button(mob/user)
	. = ..()
	if(!ishuman(user))
		return
	var/datum/hud/hud = user.hud_used
	var/atom/movable/screen/area_creation/area_button = new
	var/style = "area_button_[user.client.prefs.ui_style]"
	if(style in icon_states(area_button.icon))
		area_button.icon_state = style
	hud.static_inventory += area_button
	user.client.screen += area_button

/atom/movable/screen/area_creation/Click(location, control, params)
	if(isliving(usr) && !usr.incapacitated())
		create_player_area(usr)

/// TRUE if this turf closes a room off: a wall, a window, or a door that isn't just an opening.
/proc/blocks_new_area(turf/spot)
	if(isclosedturf(spot))
		return TRUE
	if(locate(/obj/structure/window/framed) in spot)
		return TRUE
	return !!(locate(/obj/machinery/door) in spot) || !!(locate(/obj/structure/mineral_door) in spot)

/// Every turf of the room around the start, with its doors and windows. Null if it's open to space or the sky, or too big.
/proc/find_enclosed_room(turf/start)
	var/list/room = list(start)
	var/index = 1
	while(index <= length(room))
		var/turf/spot = room[index++]
		if(isspaceturf(spot) || isopenspaceturf(spot) || length(room) > MAX_NEW_AREA_SIZE)
			return null
		if(blocks_new_area(spot) && spot != start)
			continue // Doors and windows belong to the room, but it ends there.
		for(var/direction in GLOB.cardinals)
			var/turf/next = get_step(spot, direction)
			if(!next)
				return null
			if(!isclosedturf(next))
				room |= next
	return room

/// The areas that can't be built over or added to.
/proc/can_change_area(area/checked)
	return !istype(checked, /area/shuttle) && !(checked.area_flags & NO_CONSTRUCTION)

/proc/create_player_area(mob/living/user)
	if(user.do_actions)
		return FALSE
	var/turf/start = get_turf(user)
	var/list/room = find_enclosed_room(start)
	if(!room)
		to_chat(user, span_warning("This isn't an enclosed room of up to [MAX_NEW_AREA_SIZE] tiles. Close every gap with walls, windows or doors first."))
		return FALSE
	var/area/old_area = get_area(start)
	var/list/choices = list("New area")
	for(var/turf/spot AS in room)
		if(!can_change_area(spot.loc))
			to_chat(user, span_warning("[spot.loc] can't be changed."))
			return FALSE
		for(var/direction in GLOB.cardinals)
			var/turf/beside = get_step(spot, direction)
			var/area/beside_area = beside?.loc
			if(istype(beside_area, /area/player_made) && beside_area != old_area)
				choices["Add to [beside_area.name]"] = beside_area
	var/choice = length(choices) > 1 ? tgui_input_list(user, "Make a new area, or add this room to one next to it?", "Create Area", choices) : choices[1]
	if(!choice)
		return FALSE
	var/area/new_area = choices[choice]
	var/new_name
	if(!new_area)
		new_name = reject_bad_name(tgui_input_text(user, "What should the area be called?", "Create Area", max_length = MAX_NAME_LEN), TRUE)
		if(!new_name)
			return FALSE
		if(!CAN_BYPASS_FILTER(user) && is_ic_filtered(new_name))
			to_chat(user, span_warning("That name isn't allowed."))
			return FALSE
	if(get_turf(user) != start) // They walked off with the window open.
		to_chat(user, span_warning("You have to stay in the room."))
		return FALSE
	to_chat(user, span_notice("You start marking out the room."))
	if(!do_after(user, AREA_CREATION_TIME, NONE, start, BUSY_ICON_BUILD))
		return FALSE
	room = find_enclosed_room(start) // It may have been opened up meanwhile.
	if(!room)
		to_chat(user, span_warning("The room isn't enclosed any more."))
		return FALSE
	for(var/turf/spot AS in room)
		if(!can_change_area(spot.loc))
			to_chat(user, span_warning("[spot.loc] can't be changed."))
			return FALSE
	convert_room(room, new_area, new_name)
	log_game("[key_name(user)] made [length(room)] tiles into the area [new_area?.name || new_name] at [AREACOORD(start)].")
	to_chat(user, span_notice("This is now [new_area?.name || new_name]. [new_area ? "" : "Build an APC here to power it."]"))
	return TRUE

/// Moves the room's turfs into the area, or into a new one with this name. Returns the area.
/proc/convert_room(list/room, area/new_area, new_name)
	var/list/old_areas = list()
	if(!new_area)
		new_area = new /area/player_made(null)
		new_area.name = new_name
		var/area/previous = get_area(room[1])
		if(previous.ceiling >= CEILING_UNDERGROUND)
			new_area.ceiling = previous.ceiling
		require_area_resort()
	for(var/turf/spot AS in room)
		var/area/old_area = spot.loc
		if(old_area == new_area)
			continue
		old_areas |= old_area
		spot.change_area(old_area, new_area)
		for(var/obj/machinery/power/apc/apc in spot)
			apc.area = new_area
			apc.name = "\improper [new_area.name] APC"
		for(var/obj/machinery/machine in spot)
			machine.power_change()
	new_area.power_change()
	for(var/area/old_area AS in old_areas)
		old_area.power_change()
	return new_area

#undef MAX_NEW_AREA_SIZE
#undef AREA_CREATION_TIME
