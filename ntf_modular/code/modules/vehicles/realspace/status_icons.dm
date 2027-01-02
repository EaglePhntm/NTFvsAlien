/*
 * The icons over people for health, squad and so on are drawn separately from them, so they show even over somebody who
 * can't be seen, and give away where they are. While people are hidden in a vehicle theirs are on a plane which only
 * those inside get to see.
 */
/datum/realspace_vehicle
	/// Icons of people hidden inside = list(plane, pixel_w, pixel_z) they had before
	var/list/moved_icons = list()

/atom/movable/screen/plane_master/realspace_icons
	name = "Vehicle crew icons"
	documentation = "The icons over people who are hidden in a vehicle. Only shown to those inside. For everybody else it's hidden, and what's on it ends up under the floor."
	plane = REALSPACE_ICON_PLANE
	render_relay_planes = list(RENDER_PLANE_GAME_WORLD)
	multiz_scaled = FALSE
	start_hidden = TRUE

/// For those inside they're over everything else
/atom/movable/screen/plane_master/realspace_icons/generate_relay_to(target_plane, relay_loc, client/show_to, blend_override, relay_layer)
	return ..(target_plane, relay_loc, show_to, blend_override, relay_layer || (REALSPACE_PLANE_ASIDE_4 + 0.5 + abs(LOWEST_EVER_PLANE * 30)))

/datum/realspace_vehicle/proc/get_status_icons(atom/movable/thing)
	. = list()
	for(var/atom/movable/holder AS in get_people(thing) | thing)
		for(var/hud_type in holder.hud_list)
			var/list/icons = holder.hud_list[hud_type]
			for(var/image/icon in (islist(icons) ? icons : list(icons)))
				. += icon

/datum/realspace_vehicle/proc/hide_status_icons(atom/movable/thing)
	var/list/offset = get_icon_offset(thing)
	for(var/image/icon AS in get_status_icons(thing))
		if(!moved_icons[icon])
			moved_icons[icon] = list(icon.plane, icon.pixel_w, icon.pixel_z)
			SET_PLANE_EXPLICIT(icon, REALSPACE_ICON_PLANE, thing)
		icon.pixel_w = moved_icons[icon][2] + offset[1]
		icon.pixel_z = moved_icons[icon][3] + offset[2]

/datum/realspace_vehicle/proc/show_status_icons(atom/movable/thing)
	for(var/image/icon AS in get_status_icons(thing))
		var/list/before = moved_icons[icon]
		if(!before)
			continue
		icon.plane = before[1]
		icon.pixel_w = before[2]
		icon.pixel_z = before[3]
		moved_icons -= icon

/// How far from where somebody is their icons have to be drawn, in pixels
/datum/realspace_vehicle/proc/get_icon_offset(atom/movable/thing)
	return list(0, 0)

/// Lets somebody see the icons of those inside, or not
/datum/realspace_vehicle/proc/update_icon_view(mob/living/viewer)
	if(!hide_interior)
		return
	var/visible = (viewer in riders) && !sees_outside(viewer)
	for(var/atom/movable/screen/plane_master/master AS in viewer.hud_used?.get_true_plane_masters(REALSPACE_ICON_PLANE))
		if(!visible)
			master.hide_plane(viewer)
		else if(master.force_hidden)
			master.unhide_plane(viewer)

/datum/realspace_vehicle/refresh_sight(mob/living/rider)
	. = ..()
	update_icon_view(rider)

/datum/realspace_vehicle/refresh_interior(mob/living/rider)
	. = ..()
	update_icon_view(rider)

/datum/realspace_vehicle/remove_rider(mob/living/rider)
	. = ..()
	update_icon_view(rider)
