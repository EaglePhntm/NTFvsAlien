/*
 * Hardpoints. Each part gives the exosuit some named hardpoints (hands, shoulders, back, head).
 * Equipment is mounted on one hardpoint.
 *
 * Hands are armed or safe, each on its own (click a hand's HUD button). An armed left hand is
 * used by left clicks, an armed right hand by right clicks; a safe hand ignores clicks. One other
 * hardpoint can be selected: left clicks use it while the left hand is safe, except shoulder
 * weapons, which only fire from the FIRE button (modular_aim.dm).
 *
 * Equipment still lives in the base mech's equip_by_category, so the tgui panel and existing
 * equipment code keep working: hand hardpoints map to the arm slots, everything else to the
 * equipment's own category.
 */

/obj/vehicle/sealed/mecha/modular
	/// Hardpoint name -> mounted equipment, or null when empty. Built from the parts.
	var/list/hardpoints = list()
	/// Selected non-hand hardpoint (FIRE button, HUD controls, left clicks while the left hand is safe).
	var/selected_hardpoint
	/// Hand hardpoint -> TRUE while armed. Armed hands fire with their own mouse button.
	var/list/armed_hands = list()
	/// Premades: hardpoint name -> equipment typepath to mount on Initialize.
	var/list/initial_systems
	/// While TRUE, equipment can't be unbolted from outside with a wrench. Set from the cockpit.
	/// Needs power to engage and lets go when the exosuit powers down. Draws no power itself.
	var/hardpoints_locked = FALSE

/obj/item/mecha_parts/mecha_equipment
	/// Takes the paint of the exosuit part it's mounted on.
	var/takes_paint = TRUE
	/// Keep the entire hand sprite together even facing south (e.g. a ballistic shield).
	var/hides_behind_on_far_side = FALSE

/// Called when the hand this is mounted in is armed or made safe.
/obj/item/mecha_parts/mecha_equipment/proc/on_hand_armed(armed, mob/user)
	return

/// TRUE if `hardpoint` (a hand) is on the side of the exosuit away from the viewer when it faces `facing`.
/proc/mech_hand_is_far_side(hardpoint, facing)
	switch(facing)
		if(NORTH)
			return TRUE
		if(EAST)
			return hardpoint == HARDPOINT_RIGHT_HAND
		if(WEST)
			return hardpoint == HARDPOINT_LEFT_HAND
	return FALSE

/// Hardpoints a piece of equipment can go on.
/obj/item/mecha_parts/mecha_equipment/proc/get_modular_hardpoints()
	if(modular_hardpoints)
		return modular_hardpoints
	switch(equipment_slot)
		if(MECHA_WEAPON)
			return list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
		if(MECHA_POWER, MECHA_ARMOR)
			return list(HARDPOINT_BACK, HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	return ALL_MECH_HARDPOINTS

/// Rebuilds the hardpoint list from the parts. Equipment on hardpoints that went away drops off.
/obj/vehicle/sealed/mecha/modular/proc/refresh_hardpoints()
	var/list/available = list()
	for(var/obj/item/mech_part/part as anything in get_parts())
		available |= part.get_hardpoints()
	for(var/hardpoint in hardpoints)
		if(hardpoint in available)
			continue
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		equip?.detach(drop_location())
	var/list/new_hardpoints = list()
	for(var/hardpoint in ALL_MECH_HARDPOINTS)
		if(hardpoint in available)
			new_hardpoints[hardpoint] = hardpoints[hardpoint]
	hardpoints = new_hardpoints
	if(selected_hardpoint && !(selected_hardpoint in hardpoints))
		selected_hardpoint = null

/// Free hardpoints `equip` could be mounted on.
/obj/vehicle/sealed/mecha/modular/proc/get_free_hardpoints_for(obj/item/mecha_parts/mecha_equipment/equip)
	. = list()
	if(!equip.is_modular_compatible())
		return
	var/list/allowed = equip.get_modular_hardpoints()
	for(var/hardpoint in hardpoints)
		if(hardpoints[hardpoint] || !(hardpoint in allowed))
			continue
		// A wrecked arm or sensor pod can't hold anything.
		var/obj/item/mech_part/holder = get_part_for_hardpoint(hardpoint)
		if(holder && holder != body && holder.is_wrecked())
			continue
		. += hardpoint

/**
 * Mounts equipment on a hardpoint. Returns TRUE on success.
 * Does not check the maintenance panel; callers that come from players do.
 */
/obj/vehicle/sealed/mecha/modular/proc/install_system(obj/item/mecha_parts/mecha_equipment/equip, hardpoint)
	if(!(hardpoint in get_free_hardpoints_for(equip)))
		return FALSE
	equip.mounted_hardpoint = hardpoint
	equip.attach(src, hardpoint == HARDPOINT_RIGHT_HAND)
	update_appearance()
	return TRUE

/obj/vehicle/sealed/mecha/modular/register_equipment(obj/item/mecha_parts/mecha_equipment/equip, attach_right)
	var/hardpoint = equip.mounted_hardpoint
	if(!hardpoint)
		// Something attached without going through install_system(). Find it a home.
		var/list/free = get_free_hardpoints_for(equip)
		hardpoint = length(free) ? free[1] : null
		equip.mounted_hardpoint = hardpoint
	if(hardpoint)
		hardpoints[hardpoint] = equip
	switch(hardpoint)
		if(HARDPOINT_LEFT_HAND)
			equip_by_category[MECHA_L_ARM] = equip
		if(HARDPOINT_RIGHT_HAND)
			equip_by_category[MECHA_R_ARM] = equip
		else
			var/category = equip.equipment_slot == MECHA_WEAPON ? MECHA_UTILITY : equip.equipment_slot
			equip_by_category[category] += equip
	var/obj/item/mecha_parts/mecha_equipment/weapon/gun = equip
	if(istype(gun))
		gun.set_full_auto(burst_weapons_full_auto)
	update_hud()

/obj/vehicle/sealed/mecha/modular/unregister_equipment(obj/item/mecha_parts/mecha_equipment/equip)
	if(equip.mounted_hardpoint && hardpoints[equip.mounted_hardpoint] == equip)
		hardpoints[equip.mounted_hardpoint] = null
	if(equip_by_category[MECHA_L_ARM] == equip)
		equip_by_category[MECHA_L_ARM] = null
	if(equip_by_category[MECHA_R_ARM] == equip)
		equip_by_category[MECHA_R_ARM] = null
	for(var/category in list(MECHA_UTILITY, MECHA_POWER, MECHA_ARMOR))
		equip_by_category[category] -= equip
	if(selected_hardpoint == equip.mounted_hardpoint)
		selected_hardpoint = null
	// New equipment in a hand starts safe.
	armed_hands -= equip.mounted_hardpoint
	// The next weapon on that hardpoint starts aimed straight ahead.
	shoulder_aim -= equip.mounted_hardpoint
	equip.mounted_hardpoint = null
	var/obj/item/mecha_parts/mecha_equipment/weapon/gun = equip
	if(istype(gun))
		gun.set_full_auto(null)
	if(!QDELING(src))
		update_appearance()
		update_hud()

/obj/vehicle/sealed/mecha/modular/proc/install_initial_systems()
	for(var/hardpoint in initial_systems)
		var/path = initial_systems[hardpoint]
		var/obj/item/mecha_parts/mecha_equipment/equip = new path(src)
		if(!install_system(equip, hardpoint))
			stack_trace("[type] couldn't mount [path] on [hardpoint]")
			qdel(equip)

/// Mounting from a player's hand: bolted straight onto a free hardpoint, no panel to open. Locked
/// hardpoints (see set_hardpoints_locked()) refuse new equipment.
/obj/vehicle/sealed/mecha/modular/proc/try_mount_from(obj/item/mecha_parts/mecha_equipment/equip, mob/user)
	if(hardpoints_locked && power == MECH_POWER_ON)
		to_chat(user, span_warning("[src]'s hardpoint clamps are locked: nothing new can be bolted on."))
		return FALSE
	if(!equip.is_modular_compatible())
		to_chat(user, span_warning("[equip] won't fit on a modular exosuit."))
		return FALSE
	var/list/free = get_free_hardpoints_for(equip)
	if(!length(free))
		to_chat(user, span_warning("[src] has no free hardpoint that fits [equip]. It fits: [english_list(equip.get_modular_hardpoints())]."))
		return FALSE
	var/hardpoint = length(free) == 1 ? free[1] : modular_mech_pick(user, src, free)
	if(!hardpoint || !user.modular_mech_can_reach(src) || !(hardpoint in get_free_hardpoints_for(equip)))
		return FALSE
	user.visible_message(span_notice("[user] starts bolting [equip] onto [src]'s [hardpoint]."), span_notice("You start bolting [equip] onto [src]'s [hardpoint]."))
	if(!do_after(user, MECH_MOUNT_TIME, NONE, src, BUSY_ICON_GENERIC) || !(hardpoint in get_free_hardpoints_for(equip)) || (hardpoints_locked && power == MECH_POWER_ON))
		return FALSE
	if(!user.temporarilyRemoveItemFromInventory(equip))
		return FALSE
	if(!install_system(equip, hardpoint))
		user.put_in_hands(equip)
		return FALSE
	playsound(src, 'sound/items/ratchet.ogg', 50, TRUE)
	user.visible_message(span_notice("[user] mounts [equip] on [src]'s [hardpoint]."), span_notice("You mount [equip] on [src]'s [hardpoint]."))
	return TRUE

/// TRUE for the two hand hardpoints.
/proc/is_hand_hardpoint(hardpoint)
	return hardpoint == HARDPOINT_LEFT_HAND || hardpoint == HARDPOINT_RIGHT_HAND

/**
 * Selects a hardpoint and tells the pilot. Hands toggle between armed and safe instead.
 * Null clears the selected non-hand hardpoint.
 */
/obj/vehicle/sealed/mecha/modular/proc/select_hardpoint(hardpoint, mob/user)
	if(hardpoint && !(hardpoint in hardpoints))
		return FALSE
	if(is_hand_hardpoint(hardpoint))
		return set_hand_armed(hardpoint, !armed_hands[hardpoint], user)
	selected_hardpoint = hardpoint
	update_hud()
	if(user && hardpoint)
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		balloon_alert(user, "[hardpoint]: [equip ? equip.name : "empty"]")
	return TRUE

/// Arms (`armed` TRUE) or safes a hand. Armed hands fire with their mouse button.
/obj/vehicle/sealed/mecha/modular/proc/set_hand_armed(hardpoint, armed, mob/user)
	if(!is_hand_hardpoint(hardpoint) || !(hardpoint in hardpoints))
		return FALSE
	if(armed)
		armed_hands[hardpoint] = TRUE
	else
		armed_hands -= hardpoint
	var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
	equip?.on_hand_armed(armed, user)
	update_hud()
	if(user)
		balloon_alert(user, "[hardpoint] [armed ? "armed" : "safe"][equip ? ": [equip.name]" : ""]")
	playsound(src, armed ? 'sound/weapons/guns/interact/cocked.ogg' : 'sound/machines/click.ogg', 30, TRUE)
	return TRUE

/// The selected non-hand hardpoint's equipment, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_selected_equipment()
	return selected_hardpoint ? hardpoints[selected_hardpoint] : null

/// Cycles the selected hardpoint through the ones that have equipment.
/obj/vehicle/sealed/mecha/modular/proc/cycle_hardpoint(mob/user)
	var/list/options = list()
	for(var/hardpoint in hardpoints)
		if(hardpoints[hardpoint])
			options += hardpoint
	if(!length(options))
		balloon_alert(user, "no equipment mounted")
		return
	options -= list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	if(!length(options))
		balloon_alert(user, "no equipment mounted")
		return
	var/index = options.Find(selected_hardpoint)
	select_hardpoint(options[(index % length(options)) + 1], user)

/obj/vehicle/sealed/mecha/modular/get_click_equipment(mob/living/user, list/modifiers)
	// The FIRE button firing a shoulder weapon.
	if(firing_fixed_aim)
		return get_selected_equipment()
	if(LAZYACCESS(modifiers, RIGHT_CLICK))
		return armed_hands[HARDPOINT_RIGHT_HAND] ? hardpoints[HARDPOINT_RIGHT_HAND] : null
	if(armed_hands[HARDPOINT_LEFT_HAND] && hardpoints[HARDPOINT_LEFT_HAND])
		return hardpoints[HARDPOINT_LEFT_HAND]
	// Shoulder weapons never fire at the cursor.
	var/obj/item/mecha_parts/mecha_equipment/selected = get_selected_equipment()
	return uses_fixed_aim(selected) ? null : selected

/obj/vehicle/sealed/mecha/modular/can_use_equipment(mob/living/user, obj/item/mecha_parts/mecha_equipment/equip)
	var/problem
	if(power != MECH_POWER_ON)
		problem = "Power is off!"
	else if(flipped && equip.equipment_slot != MECHA_WEAPON)
		// Lying down, only the weapons still bear.
		problem = "Only weapons can be used while the exosuit is down!"
	else if(is_hand_hardpoint(equip.mounted_hardpoint))
		var/obj/item/mech_part/arms/arm = get_arm_for_hand(equip.mounted_hardpoint)
		if(!arm?.is_functional())
			problem = "[capitalize(equip.mounted_hardpoint == HARDPOINT_LEFT_HAND ? MECH_SIDE_LEFT : MECH_SIDE_RIGHT)] arm is not responding!"
	else if(equip.mounted_hardpoint == HARDPOINT_HEAD && !head?.is_functional())
		problem = "Sensors are not responding!"
	else if(equip.required_software && !(equip.required_software in get_software()))
		problem = "Missing software: [equip.required_software]."
	if(!problem)
		return TRUE
	if(user && !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
		to_chat(user, "[icon2html(src, user)][span_warning(problem)]")
		TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
	return FALSE

/**
 * Overlays for mounted equipment.
 * Two-piece sprites normally straddle the hull. From the sides and back, both pieces of
 * a hand tool stay on the same side of the hull as its hand.
 */
/obj/vehicle/sealed/mecha/modular/get_equipment_overlays(behind = FALSE, under_pilot = FALSE)
	. = list()
	for(var/hardpoint in hardpoints)
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		if(!equip?.mech_overlay_state)
			continue
		// Head equipment (the spotlight) sits on the exosuit behind the pilot, as on Bay, and so does
		// back equipment (the winch) unless the exosuit faces away. Everything else goes over the pilot.
		var/sits_under_pilot = hardpoint == HARDPOINT_HEAD || (hardpoint == HARDPOINT_BACK && dir != NORTH)
		if(!behind && (sits_under_pilot != under_pilot))
			continue
		var/state = "[equip.mech_overlay_state]_[hardpoint]"
		if(!modular_mech_overlay_exists(equip.mech_overlay_icon, state))
			state = "[equip.mech_overlay_fallback]_[hardpoint]"
			if(!equip.mech_overlay_fallback || !modular_mech_overlay_exists(equip.mech_overlay_icon, state))
				// Some sprites (the shield drone) aren't made per hardpoint at all.
				state = equip.mech_overlay_state
				if(!modular_mech_overlay_exists(equip.mech_overlay_icon, state))
					continue
		// Keep both tools. Draw the far hand behind the chassis and the near hand over it.
		if(is_hand_hardpoint(hardpoint) && (dir != SOUTH || equip.hides_behind_on_far_side))
			if(behind != mech_hand_is_far_side(hardpoint, dir))
				continue
			if(modular_mech_overlay_exists(equip.mech_overlay_icon, "[state]_over"))
				. += get_modular_mech_equipment_image(state, equip.mech_overlay_icon, equip.takes_paint ? get_hardpoint_paint(hardpoint) : null)
				state = "[state]_over"
		else
			var/two_piece = modular_mech_overlay_exists(equip.mech_overlay_icon, "[state]_over")
			if(behind)
				if(!two_piece)
					continue
			else if(two_piece)
				state = "[state]_over"
		// Equipment takes the paint of the part it's mounted on, but not the decal. Sprites without a
		// mask of their own are painted on their bare-metal pixels (see get_modular_mech_auto_mask).
		. += get_modular_mech_equipment_image(state, equip.mech_overlay_icon, equip.takes_paint ? get_hardpoint_paint(hardpoint) : null)
	// Energy shield bubble. It's projected in front of the exosuit, so facing away from the viewer
	// (north) it goes behind the exosuit instead of over it.
	if(!under_pilot && behind == (dir == NORTH))
		for(var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator in flat_equipment)
			if(generator.activated)
				var/mutable_appearance/bubble = mutable_appearance('ntf_modular/icons/mecha/modular/shield.dmi', "shield")
				bubble.pixel_x = 8
				bubble.pixel_y = 4
				bubble.appearance_flags = RESET_COLOR
				. += bubble
				break

/// Paint colour of the part `hardpoint` belongs to, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_hardpoint_paint(hardpoint)
	var/obj/item/mech_part/painted_by = get_part_for_hardpoint(hardpoint)
	return painted_by?.color

/**
 * Unbolting equipment from outside with a wrench. Anyone can do it, pilot inside or not, unless
 * the pilot has locked the hardpoints.
 */
/obj/vehicle/sealed/mecha/modular/proc/try_unbolt_equipment(mob/living/user, obj/item/tool)
	if(hardpoints_locked && power == MECH_POWER_ON)
		to_chat(user, span_warning("[src]'s hardpoint clamps are locked tight."))
		playsound(src, 'sound/machines/buzz-sigh.ogg', 30, TRUE)
		return FALSE
	var/list/choices = list()
	for(var/hardpoint in hardpoints)
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		if(equip?.detachable)
			choices["[equip.name] ([hardpoint])"] = equip
	if(!length(choices))
		to_chat(user, span_warning("There's nothing bolted to [src]."))
		return FALSE
	var/obj/item/mecha_parts/mecha_equipment/equip = length(choices) == 1 ? choices[choices[1]] : modular_mech_pick(user, src, choices)
	if(!equip || equip.chassis != src || !user.modular_mech_can_reach(src))
		return FALSE
	var/hardpoint = equip.mounted_hardpoint
	user.visible_message(span_warning("[user] starts unbolting [equip] from [src]."), span_notice("You start unbolting [equip] from [src]."))
	if(LAZYLEN(occupants))
		to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("Someone is unbolting [equip] from the [hardpoint]!")]")
	if(!tool.use_tool(src, user, 5 SECONDS, volume = 50) || equip.chassis != src || (hardpoints_locked && power == MECH_POWER_ON))
		return FALSE
	equip.detach(drop_location())
	user.put_in_hands(equip)
	user.visible_message(span_warning("[user] unbolts [equip] from [src]."), span_notice("You unbolt [equip] from [src]."))
	return TRUE

/// Locks or unlocks the hardpoint clamps from the cockpit.
/obj/vehicle/sealed/mecha/modular/proc/set_hardpoints_locked(locked, mob/user)
	if(locked == hardpoints_locked)
		return FALSE
	if(locked && power != MECH_POWER_ON)
		if(user)
			balloon_alert(user, "power is off!")
		return FALSE
	hardpoints_locked = locked
	playsound(src, locked ? 'sound/machines/boltsdown.ogg' : 'sound/machines/boltsup.ogg', 40, TRUE)
	if(user)
		balloon_alert(user, "hardpoints [locked ? "locked" : "unlocked"]")
	update_hud()
	return TRUE

/obj/vehicle/sealed/mecha/modular/wrench_act(mob/living/user, obj/item/tool)
	// With the maintenance panel unlocked the wrench works the panel bolts, as on any exosuit.
	if(construction_state == MECHA_SECURE_BOLTS || construction_state == MECHA_LOOSE_BOLTS || (user in occupants))
		return ..()
	. = TRUE
	try_unbolt_equipment(user, tool)

GLOBAL_LIST_EMPTY(modular_mech_auto_mask_cache)

/**
 * A paint mask for an equipment sprite: its own "[state]_mask" if it has one, otherwise one made
 * from its bare-metal pixels (light, unsaturated greys), so lights, glass and dark parts keep their
 * colour. Cached; built once per sprite.
 */
/proc/get_modular_mech_auto_mask(icon_file, state)
	var/key = "[icon_file]-[state]"
	if(key in GLOB.modular_mech_auto_mask_cache)
		return GLOB.modular_mech_auto_mask_cache[key]
	var/icon/mask
	if(modular_mech_overlay_exists(icon_file, "[state]_mask"))
		mask = icon(icon_file, "[state]_mask")
	else if(modular_mech_overlay_exists(icon_file, state))
		// One direction at a time (first frame only), reassembled into a four-direction mask.
		mask = new
		for(var/dir in GLOB.cardinals)
			var/icon/frame = icon(icon_file, state, dir, 1)
			for(var/x in 1 to frame.Width())
				for(var/y in 1 to frame.Height())
					var/pixel = frame.GetPixel(x, y)
					if(!pixel)
						continue
					var/list/rgb = rgb2num(pixel)
					var/brightest = max(rgb[1], rgb[2], rgb[3])
					var/darkest = min(rgb[1], rgb[2], rgb[3])
					// Coloured or dark pixels (lights, glass, shadows) keep their colour.
					if(brightest - darkest > 40 || brightest < 70)
						frame.DrawBox(null, x, y)
			mask.Insert(frame, dir = dir)
	GLOB.modular_mech_auto_mask_cache[key] = mask
	return mask

/// An equipment overlay painted `paint` through its (possibly automatic) mask.
/proc/get_modular_mech_equipment_image(state, icon_file, paint)
	var/key = "equip-[icon_file]-[state]-[paint || "none"]"
	var/mutable_appearance/cached = GLOB.modular_mech_image_cache[key]
	if(cached)
		return cached
	var/mutable_appearance/base = mutable_appearance(icon_file, state)
	var/icon/mask = paint && get_modular_mech_auto_mask(icon_file, state)
	if(mask)
		var/mutable_appearance/painted = mutable_appearance(mask)
		painted.color = paint
		painted.blend_mode = BLEND_MULTIPLY
		base.overlays += painted
	base.appearance_flags |= RESET_COLOR|KEEP_TOGETHER
	GLOB.modular_mech_image_cache[key] = base
	return base

GLOBAL_LIST_INIT(modular_mech_weapon_overlay_states, icon_states('ntf_modular/icons/mecha/modular/mech_weapon_overlays.dmi'))
/// Icon -> its icon_states, for equipment overlay icons.
GLOBAL_LIST_EMPTY(modular_mech_overlay_state_cache)

/// TRUE if `icon_file` has `state`.
/proc/modular_mech_overlay_exists(icon_file, state)
	var/key = "[icon_file]"
	var/list/states = GLOB.modular_mech_overlay_state_cache[key]
	if(!states)
		states = list()
		for(var/existing in icon_states(icon_file))
			states[existing] = TRUE
		GLOB.modular_mech_overlay_state_cache[key] = states
	return states[state]
