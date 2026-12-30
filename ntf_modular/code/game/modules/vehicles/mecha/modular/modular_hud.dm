/*
 * Pilot HUD for modular exosuits, after Bay's exosuit interface.
 *
 * Left edge, top down: one button per hardpoint (equipment icon, name, status bar).
 * Plain on/off equipment (spotlights, shields, generators) switches as soon as its button is
 * clicked. Hands: click to arm or safe them (armed hands get a green outline and fire with their
 * mouse button). Other hardpoints: click to select (amber outline); click the selected one again
 * to use its control, or, for a shoulder weapon, to open its aim menu. Right-click any hardpoint
 * to use its equipment's control (reload, mode, on/off).
 * Left edge, bottom up, packed tight: power, hatch, lock, hardpoint lock, hands, sensors,
 * settings, eject, fire. Settings (melee arm, hotkeys and so on) are in modular_settings.dm.
 * Right edge: part damage diagram and power readout.
 *
 * Shown to whoever drives the exosuit, from entering until leaving (including death and forced
 * ejection). Re-shown if the pilot reconnects while inside.
 */

#define MECH_HUD_BAR_SEGMENTS 10
/// The bar sprites sit in the top half of their tile; this moves them to the bottom half.
#define MECH_HUD_BAR_DROP -16
/// First visible row of the button sprites in mech_hud.dmi.
#define MECH_HUD_BUTTON_BOTTOM 10
/// Extra lift for the control stack above the bottom of the screen, in pixels.
#define MECH_HUD_CONTROLS_RAISE 16

/obj/vehicle/sealed/mecha/modular
	/// All screen objects currently making up the HUD.
	var/list/hud_elements
	/// Hardpoint name -> its HUD button.
	var/list/hud_hardpoint_buttons
	var/atom/movable/screen/modular_mech/health/hud_health
	var/atom/movable/screen/modular_mech/power_readout/hud_power
	/// Sensor vision modes on.
	var/sensors_active = FALSE

/// Mobs that should see the HUD: the drivers.
/obj/vehicle/sealed/mecha/modular/proc/get_hud_viewers()
	. = list()
	for(var/mob/occupant as anything in occupants)
		if(occupants[occupant] & VEHICLE_CONTROL_DRIVE)
			. += occupant

/obj/vehicle/sealed/mecha/modular/proc/build_hud()
	if(hud_elements)
		return
	hud_elements = list()
	var/list/toggles = list(
		/atom/movable/screen/modular_mech/toggle/power,
		/atom/movable/screen/modular_mech/toggle/hatch,
		/atom/movable/screen/modular_mech/toggle/lock,
		/atom/movable/screen/modular_mech/toggle/hardpoint_lock,
		/atom/movable/screen/modular_mech/toggle/hands,
		/atom/movable/screen/modular_mech/toggle/sensors,
		/atom/movable/screen/modular_mech/toggle/power_link,
		/atom/movable/screen/modular_mech/settings,
		/atom/movable/screen/modular_mech/eject,
		/atom/movable/screen/modular_mech/fire,
	)
	// The button sprites only fill a strip of their 32px tile (from y = 10), so stack them by
	// their visible height instead of a tile each.
	var/pixel_y = 6 + MECH_HUD_CONTROLS_RAISE
	for(var/path in toggles)
		var/atom/movable/screen/modular_mech/button = new path(null, src)
		button.screen_loc = "WEST:6,SOUTH+1:[pixel_y - MECH_HUD_BUTTON_BOTTOM]"
		pixel_y += button.visible_height + 1
		hud_elements += button
	hud_health = new(null, src)
	hud_power = new(null, src)
	hud_elements += hud_health
	hud_elements += hud_power
	rebuild_hud_hardpoints()

/// Remakes the hardpoint buttons to match the current hardpoints.
/obj/vehicle/sealed/mecha/modular/proc/rebuild_hud_hardpoints()
	if(!hud_elements)
		return
	var/list/viewers = get_hud_viewers()
	for(var/hardpoint in hud_hardpoint_buttons)
		var/atom/movable/screen/modular_mech/hardpoint/old_button = hud_hardpoint_buttons[hardpoint]
		for(var/mob/viewer as anything in viewers)
			viewer.client?.screen -= old_button
		hud_elements -= old_button
		qdel(old_button)
	hud_hardpoint_buttons = list()
	var/row = 0
	for(var/hardpoint in hardpoints)
		var/atom/movable/screen/modular_mech/hardpoint/button = new(null, src, hardpoint)
		button.screen_loc = "WEST:6,NORTH-[row]:-6"
		row++
		hud_hardpoint_buttons[hardpoint] = button
		hud_elements += button
		for(var/mob/viewer as anything in viewers)
			viewer.client?.screen |= button

/obj/vehicle/sealed/mecha/modular/proc/show_hud(mob/viewer)
	if(!viewer.client)
		return
	build_hud()
	update_hud()
	viewer.client.screen |= hud_elements

/obj/vehicle/sealed/mecha/modular/proc/hide_hud(mob/viewer)
	if(!hud_elements)
		return
	viewer.client?.screen -= hud_elements

/obj/vehicle/sealed/mecha/modular/proc/destroy_hud()
	for(var/mob/viewer as anything in occupants)
		hide_hud(viewer)
	QDEL_LIST(hud_elements)
	hud_elements = null
	hud_hardpoint_buttons = null
	hud_health = null
	hud_power = null

/// Refreshes every HUD element.
/obj/vehicle/sealed/mecha/modular/proc/update_hud()
	if(!hud_elements)
		return
	var/list/current = list()
	for(var/hardpoint in hardpoints)
		current += hardpoint
	var/list/shown = list()
	for(var/hardpoint in hud_hardpoint_buttons)
		shown += hardpoint
	if(current ~! shown)
		rebuild_hud_hardpoints()
	for(var/atom/movable/screen/modular_mech/element as anything in hud_elements)
		element.update()

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	if(!.)
		return
	RegisterSignal(M, COMSIG_MOB_LOGIN, PROC_REF(on_pilot_login), override = TRUE)
	if(M in get_hud_viewers())
		show_hud(M)
		// Powered armor shows its own diagram in the same corner.
		if(ishuman(M))
			var/mob/living/carbon/human/pilot = M
			var/datum/power_frame/powerr = pilot.get_power_frame()
			powerr?.hide_hud(M)

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	UnregisterSignal(M, COMSIG_MOB_LOGIN)
	hide_hud(M)
	. = ..()
	if(ishuman(M))
		var/mob/living/carbon/human/pilot = M
		var/datum/power_frame/powerr = pilot.get_power_frame()
		powerr?.show_hud()
	M.update_sight()

/obj/vehicle/sealed/mecha/modular/proc/on_pilot_login(mob/source)
	SIGNAL_HANDLER
	if(source in get_hud_viewers())
		show_hud(source)

/obj/vehicle/sealed/mecha/modular/Destroy()
	destroy_hud()
	return ..()

/*
 * Sensors.
 */

/// Turns the sensors' vision modes on or off. Returns TRUE if they're now on.
/obj/vehicle/sealed/mecha/modular/proc/toggle_sensors(mob/user)
	if(!sensors_active)
		if(power != MECH_POWER_ON)
			balloon_alert(user, "power is off!")
			return FALSE
		if(!head?.is_functional())
			balloon_alert(user, "sensors offline!")
			return FALSE
		if(!head.night_vision)
			balloon_alert(user, "no vision modes!")
			return FALSE
	sensors_active = !sensors_active
	balloon_alert(user, "sensors [sensors_active ? "on" : "off"]")
	playsound(src, 'sound/mecha/imag_enh.ogg', 40, TRUE)
	update_all_pilot_vision()
	update_hud()
	return sensors_active

/// TRUE if the sensors' vision modes are currently working.
/obj/vehicle/sealed/mecha/modular/proc/sensors_working()
	return sensors_active && power == MECH_POWER_ON && head?.is_functional() && head.night_vision

/// TRUE if `pilot` is using the sensors' vision modes.
/obj/vehicle/sealed/mecha/modular/proc/sees_through_sensors(mob/living/pilot)
	return pilot.stat != DEAD && (pilot in occupants) && sensors_working()

/*
 * Screen objects.
 */

/atom/movable/screen/modular_mech
	icon = 'ntf_modular/icons/mecha/modular/mech_hud.dmi'
	icon_state = "base"
	maptext_width = 128
	maptext_x = 34
	maptext_y = 10
	var/obj/vehicle/sealed/mecha/modular/owner
	/// Height of the sprite's visible part, for stacking buttons.
	var/visible_height = 32

/atom/movable/screen/modular_mech/Initialize(mapload, obj/vehicle/sealed/mecha/modular/new_owner)
	. = ..()
	owner = new_owner

/atom/movable/screen/modular_mech/Destroy()
	owner = null
	return ..()

/atom/movable/screen/modular_mech/Click(location, control, params)
	if(!owner || !(usr in owner.occupants) || usr.incapacitated(TRUE))
		return
	on_click(usr, params2list(params))

/atom/movable/screen/modular_mech/proc/on_click(mob/user, list/modifiers)
	return

/// Redraws this element.
/atom/movable/screen/modular_mech/proc/update()
	return

/atom/movable/screen/modular_mech/proc/set_label(text, colour = "#ffffff")
	maptext = MAPTEXT("<span style='color:[colour];font-size:7px;-dm-text-outline:1px black'>[text]</span>")

/**
 * Outlines the button's sprite (not its label) in `colour`, or clears the outline with null.
 * Drawn as an underlay so the text stays clean.
 */
/atom/movable/screen/modular_mech/proc/set_glow(colour)
	underlays.Cut()
	if(!colour)
		return
	var/mutable_appearance/glow = mutable_appearance(icon, icon_state)
	glow.filters = filter(type = "outline", size = 1, color = colour)
	underlays += glow

/// Hardpoint button: what's mounted, how healthy it is, and whether it's selected.
/atom/movable/screen/modular_mech/hardpoint
	icon_state = "hardpoint"
	// Text in the top half of the row only, so it never runs into the bar or the next row.
	maptext_y = 16
	maptext_height = 16
	var/hardpoint

/atom/movable/screen/modular_mech/hardpoint/Initialize(mapload, new_owner, new_hardpoint)
	. = ..()
	hardpoint = new_hardpoint
	name = hardpoint

/atom/movable/screen/modular_mech/hardpoint/on_click(mob/user, list/modifiers)
	if(!(user in owner.return_controllers_with_flag(VEHICLE_CONTROL_EQUIPMENT)))
		return
	// Clicking again while one of the exosuit's menus is open just closes it.
	if(owner.close_hud_menu(user))
		return
	var/obj/item/mecha_parts/mecha_equipment/equip = owner.hardpoints[hardpoint]
	// Right-click on equipment with a second control of its own (the spotlight's mode).
	if(LAZYACCESS(modifiers, RIGHT_CLICK) && equip?.has_hud_alt_control())
		if(owner.can_use_equipment(user, equip))
			INVOKE_ASYNC(src, PROC_REF(alt_toggle_equipment), equip, user)
		return
	// Right-click, or any click on plain on/off equipment: the equipment's own control.
	if(LAZYACCESS(modifiers, RIGHT_CLICK) || equip?.hud_instant_toggle())
		if(equip?.can_hud_toggle() && (equip.hud_always_works() || owner.can_use_equipment(user, equip)))
			INVOKE_ASYNC(src, PROC_REF(toggle_equipment), equip, user)
		return
	// Hands: arm or safe.
	if(is_hand_hardpoint(hardpoint))
		owner.select_hardpoint(hardpoint, user)
		return
	if(equip && owner.selected_hardpoint == hardpoint)
		// Clicking the selected hardpoint again: shoulder weapons open their aim menu, other
		// equipment with a switch is switched.
		if(owner.uses_fixed_aim(equip))
			INVOKE_ASYNC(owner, TYPE_PROC_REF(/obj/vehicle/sealed/mecha/modular, open_aim_menu), hardpoint, user)
			return
		if(equip.can_hud_toggle())
			if(owner.can_use_equipment(user, equip))
				INVOKE_ASYNC(src, PROC_REF(toggle_equipment), equip, user)
			return
	owner.select_hardpoint(hardpoint, user)

/// Short names for the hardpoint buttons.
GLOBAL_LIST_INIT(modular_mech_hardpoint_tags, list(
	HARDPOINT_LEFT_HAND = "L HAND",
	HARDPOINT_RIGHT_HAND = "R HAND",
	HARDPOINT_LEFT_SHOULDER = "L SHLDR",
	HARDPOINT_RIGHT_SHOULDER = "R SHLDR",
	HARDPOINT_BACK = "BACK",
	HARDPOINT_HEAD = "HEAD",
))

/// Equipment name for the HUD: without "mounted"/"exosuit", and short enough for one line.
/proc/modular_mech_short_name(name)
	for(var/prefix in list("mounted ", "exosuit ", "the "))
		if(findtext(name, prefix) == 1)
			name = copytext(name, length(prefix) + 1)
	if(length(name) > 20)
		name = "[copytext(name, 1, 19)]."
	return name

/**
 * Row layout, 32px tall: the button on the left; to its right, two lines of text in the top
 * half (hardpoint and state, then the equipment) and the status bar in the bottom half.
 */
/atom/movable/screen/modular_mech/hardpoint/update()
	var/obj/item/mecha_parts/mecha_equipment/equip = owner.hardpoints[hardpoint]
	var/armed = is_hand_hardpoint(hardpoint) && owner.armed_hands[hardpoint]
	var/selected = armed || owner.selected_hardpoint == hardpoint
	icon_state = selected ? "hardpoint_selected" : "hardpoint"
	// Green outline for an armed hand or the backup battery in use, amber for the selected hardpoint.
	var/powering = equip && owner.power == MECH_POWER_ON && owner.get_battery_in_use() == equip
	set_glow(armed || powering ? "#33ff33" : (selected ? "#ffb000" : null))
	cut_overlays()
	var/tag = GLOB.modular_mech_hardpoint_tags[hardpoint] || uppertext(hardpoint)
	if(!equip)
		set_label("[tag]<br>-empty-", "#888888")
		return
	var/mutable_appearance/equip_icon = mutable_appearance(equip.icon, equip.icon_state)
	equip_icon.appearance_flags = RESET_COLOR
	var/paint = equip.takes_paint ? owner.get_hardpoint_paint(hardpoint) : null
	if(paint)
		var/icon/equip_mask = get_modular_mech_auto_mask(equip.icon, equip.icon_state)
		if(equip_mask)
			var/mutable_appearance/painted = mutable_appearance(equip_mask)
			painted.color = paint
			painted.blend_mode = BLEND_MULTIPLY
			equip_icon.overlays += painted
	add_overlay(equip_icon)
	var/short_name = modular_mech_short_name(equip.get_hud_name())
	if(owner.power != MECH_POWER_ON || !owner.get_charge())
		set_label("[tag]<br>[short_name]", "#888888")
		return
	var/state = equip.get_hud_state_text()
	if(equip.is_component_broken())
		state = "BROKEN"
	else if(owner.uses_fixed_aim(equip))
		state = "AIM [owner.get_aim_text(hardpoint)]"
	else if(is_hand_hardpoint(hardpoint))
		state = armed ? "ARMED" : "SAFE"
	set_label("[tag][state ? " <span style='color:[armed || (state in list("ON", "UP", "FLOOD", "SPOT")) ? "#66ff66" : "#ffcc66"]'>[state]</span>" : ""]<br>[short_name]", owner.can_use_equipment(null, equip) ? "#ffffff" : "#ff6666")
	// Status bar: ammo, charge, drill head wear, or integrity, depending on the equipment.
	var/value = equip.get_hud_status_value()
	if(isnull(value))
		return
	var/mutable_appearance/background = mutable_appearance(icon, "bar_bkg")
	background.pixel_x = 34
	background.pixel_y = MECH_HUD_BAR_DROP
	add_overlay(background)
	var/segments = round(clamp(value, 0, 1) * MECH_HUD_BAR_SEGMENTS)
	if(!segments)
		var/mutable_appearance/empty = mutable_appearance(icon, "bar_flash")
		empty.pixel_x = 24
		empty.pixel_y = MECH_HUD_BAR_DROP
		empty.color = "#ff0000"
		add_overlay(empty)
		return
	for(var/i in 0 to segments - 1)
		var/mutable_appearance/segment = mutable_appearance(icon, "bar")
		segment.pixel_x = 24 + (i * 2)
		segment.pixel_y = MECH_HUD_BAR_DROP
		segment.color = i > 5 ? "#00ff00" : (i > 1 ? "#ffff00" : "#ff0000")
		add_overlay(segment)

/// Runs the equipment's right-click HUD control, then redraws.
/atom/movable/screen/modular_mech/hardpoint/proc/alt_toggle_equipment(obj/item/mecha_parts/mecha_equipment/equip, mob/user)
	equip.hud_alt_toggle(user)
	owner?.update_hud()

/// Runs the equipment's HUD control (it may open a menu and wait), then redraws.
/atom/movable/screen/modular_mech/hardpoint/proc/toggle_equipment(obj/item/mecha_parts/mecha_equipment/equip, mob/user)
	equip.hud_toggle(user)
	owner?.update_hud()

/// Two-state button.
/atom/movable/screen/modular_mech/toggle
	icon_state = "small"
	maptext_x = 4
	maptext_y = 12
	maptext_width = 64
	visible_height = 11
	var/label = "TOGGLE"

/atom/movable/screen/modular_mech/toggle/update()
	var/on = is_on()
	icon_state = "[initial(icon_state)][on ? "_enabled" : ""]"
	set_glow(on ? "#33ff33" : null)
	set_label(label, on ? "#aaffaa" : "#ffffff")

/atom/movable/screen/modular_mech/toggle/proc/is_on()
	return FALSE

/atom/movable/screen/modular_mech/toggle/power
	name = "power"
	icon_state = "large"
	// The large box sits 2px lower than the small ones (rows 8-22 against 12-22).
	maptext_y = 10
	visible_height = 15
	label = "POWER"

/atom/movable/screen/modular_mech/toggle/power/is_on()
	return owner.power == MECH_POWER_ON

/atom/movable/screen/modular_mech/toggle/power/on_click(mob/user, list/modifiers)
	if(!(user in owner.return_controllers_with_flag(VEHICLE_CONTROL_SETTINGS)))
		return
	if(owner.power == MECH_POWER_OFF)
		INVOKE_ASYNC(owner, TYPE_PROC_REF(/obj/vehicle/sealed/mecha/modular, power_up), user)
	else if(owner.power == MECH_POWER_ON)
		owner.power_down("Powering down.")

/atom/movable/screen/modular_mech/toggle/hatch
	name = "hatch"
	label = "HATCH"

/atom/movable/screen/modular_mech/toggle/hatch/is_on()
	return owner.hatch_closed

/atom/movable/screen/modular_mech/toggle/hatch/on_click(mob/user, list/modifiers)
	owner.set_hatch(!owner.hatch_closed, user)

/atom/movable/screen/modular_mech/toggle/lock
	name = "hatch lock"
	label = "LOCK"

/atom/movable/screen/modular_mech/toggle/lock/is_on()
	return owner.hatch_locked

/atom/movable/screen/modular_mech/toggle/lock/on_click(mob/user, list/modifiers)
	owner.set_hatch_lock(!owner.hatch_locked, user)

/// Locks the hardpoint clamps so nobody outside can unbolt the equipment with a wrench.
/// Only holds while the exosuit has power.
/atom/movable/screen/modular_mech/toggle/hardpoint_lock
	name = "hardpoint lock"
	label = "HARDPOINT"

/atom/movable/screen/modular_mech/toggle/hardpoint_lock/is_on()
	return owner.hardpoints_locked && owner.power == MECH_POWER_ON

/atom/movable/screen/modular_mech/toggle/hardpoint_lock/on_click(mob/user, list/modifiers)
	if(!(user in owner.return_controllers_with_flag(VEHICLE_CONTROL_SETTINGS)))
		return
	owner.set_hardpoints_locked(!owner.hardpoints_locked, user)

/// Reach out of the open cockpit with the pilot's own hands (see modular_reach.dm).
/atom/movable/screen/modular_mech/toggle/hands
	name = "use own hands"
	label = "HANDS"

/atom/movable/screen/modular_mech/toggle/hands/is_on()
	return owner.can_reach_out()

/atom/movable/screen/modular_mech/toggle/hands/on_click(mob/user, list/modifiers)
	owner.set_reaching_out(!owner.reaching_out, user)

/atom/movable/screen/modular_mech/toggle/sensors
	name = "sensors"
	label = "SENSOR"

/atom/movable/screen/modular_mech/toggle/sensors/is_on()
	return owner.sensors_working()

/atom/movable/screen/modular_mech/toggle/sensors/on_click(mob/user, list/modifiers)
	owner.toggle_sensors(user)

/// Opens the exosuit's settings menu (melee arm, hotkeys, auto-reload...). Click again to close it.
/atom/movable/screen/modular_mech/settings
	name = "settings"
	icon_state = "small"
	maptext_x = 4
	maptext_y = 12
	maptext_width = 64
	visible_height = 11

/atom/movable/screen/modular_mech/settings/update()
	set_label("SETTINGS")

/atom/movable/screen/modular_mech/settings/on_click(mob/user, list/modifiers)
	if(!(user in owner.return_controllers_with_flag(VEHICLE_CONTROL_SETTINGS)))
		return
	INVOKE_ASYNC(owner, TYPE_PROC_REF(/obj/vehicle/sealed/mecha/modular, open_settings_menu), user)

/atom/movable/screen/modular_mech/eject
	name = "eject"
	icon_state = "small_important"
	maptext_x = 4
	maptext_y = 12
	maptext_width = 64
	visible_height = 11

/atom/movable/screen/modular_mech/eject/update()
	set_label("EJECT")

/atom/movable/screen/modular_mech/eject/on_click(mob/user, list/modifiers)
	INVOKE_ASYNC(owner, TYPE_PROC_REF(/atom/movable, resisted_against), user)

/// Fires the selected shoulder weapon along its aim. Pressing it is handled on mouse down (see
/// on_mouseclick() in modular_aim.dm), so holding it keeps an automatic weapon firing.
/atom/movable/screen/modular_mech/fire
	name = "fire"
	icon_state = "small_important"
	maptext_x = 4
	maptext_y = 12
	maptext_width = 64
	visible_height = 11

/atom/movable/screen/modular_mech/fire/update()
	var/obj/item/mecha_parts/mecha_equipment/equip = owner.get_selected_equipment()
	var/ready = owner.uses_fixed_aim(equip)
	set_glow(ready ? "#ffb000" : null)
	set_label("FIRE", ready ? "#ffffff" : "#888888")

/// Part damage diagram.
/atom/movable/screen/modular_mech/health
	name = "exosuit integrity"
	icon_state = "health"
	screen_loc = "EAST-1:28,CENTER-3:11"
	maptext_x = -34
	maptext_y = -8

/atom/movable/screen/modular_mech/health/update()
	cut_overlays()
	// Each arm and leg is shown on its own side. The diagram faces the viewer, like a person's health
	// doll: the exosuit's left side is on the right. A pair (quadlegs, tracks) colours both sides.
	add_overlay(get_part_overlay(get_doll_half("dam_head"), owner.head))
	add_overlay(get_part_overlay(get_doll_half("dam_body"), owner.body))
	add_overlay(get_part_overlay(get_doll_half("dam_arms", MECH_SIDE_LEFT), owner.left_arm))
	add_overlay(get_part_overlay(get_doll_half("dam_arms", MECH_SIDE_RIGHT), owner.right_arm))
	add_overlay(get_part_overlay(get_doll_half("dam_legs", MECH_SIDE_LEFT), owner.left_leg))
	add_overlay(get_part_overlay(get_doll_half("dam_legs", MECH_SIDE_RIGHT), owner.right_leg))
	set_label("FRAME [round(100 * owner.obj_integrity / owner.max_integrity)]%")

/// `doll_icon` coloured for `part`'s damage, or dark grey if there's no part there.
/atom/movable/screen/modular_mech/health/proc/get_part_overlay(icon/doll_icon, obj/item/mech_part/part)
	var/mutable_appearance/overlay = mutable_appearance(doll_icon)
	if(!part)
		overlay.color = "#444444"
		return overlay
	switch(part.damage_state)
		if(MECH_PART_UNDAMAGED)
			overlay.color = "#00ff00"
		if(MECH_PART_DAMAGED)
			overlay.color = "#ffff00"
		if(MECH_PART_DAMAGED_BAD)
			overlay.color = "#ff8800"
		else
			overlay.color = "#ff0000"
	return overlay

GLOBAL_LIST_EMPTY(modular_mech_doll_halves)

/// One side's half of a symmetric doll state (the arms or the legs), cut down the middle, or the whole
/// state with no `side`. The exosuit's left is the viewer's right. Cached: a new icon every update
/// would be sent to the pilot's client as a new picture each time.
/atom/movable/screen/modular_mech/health/proc/get_doll_half(state, side)
	var/key = "[state]-[side]"
	var/icon/half = GLOB.modular_mech_doll_halves[key]
	if(half)
		return half
	half = icon(icon, state)
	if(side == MECH_SIDE_LEFT)
		half.DrawBox(null, 1, 1, 16, 32)
	else if(side == MECH_SIDE_RIGHT)
		half.DrawBox(null, 17, 1, 32, 32)
	GLOB.modular_mech_doll_halves[key] = half
	return half

/atom/movable/screen/modular_mech/health/Click(location, control, params)
	if(owner && (usr in owner.occupants))
		to_chat(usr, boxed_message("<b>[owner] diagnostics</b>\n[jointext(owner.get_diagnostics(), "\n")]"))

/// Power readout.
/atom/movable/screen/modular_mech/power_readout
	name = "power"
	icon_state = null
	screen_loc = "EAST-1:24,CENTER-4:25"
	maptext_x = -24
	maptext_y = 0

/atom/movable/screen/modular_mech/power_readout/update()
	var/list/cells = owner.get_power_cells()
	if(!length(cells))
		set_label(!owner.is_wired() ? "NO WIRING" : (owner.body?.cell ? "CELL BROKEN" : "NO CELL"), "#ff0000")
		return
	var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery = owner.get_battery_in_use()
	var/obj/item/cell/source = battery ? battery.cell : cells[1]
	var/percent = round(source.percent())
	var/state_text = owner.power == MECH_POWER_ON ? "ON" : (owner.power == MECH_POWER_TRANSITION ? "BOOT" : "OFF")
	set_label("[battery ? "BKP" : "PWR"] [percent]% [state_text]", percent > 25 ? "#ffffff" : "#ff6666")

#undef MECH_HUD_BAR_SEGMENTS
#undef MECH_HUD_BUTTON_BOTTOM
#undef MECH_HUD_CONTROLS_RAISE
