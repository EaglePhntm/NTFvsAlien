/*
 * Integrity doll on the wearer's HUD, under the health and stamina indicators. Torso, arms and legs
 * are coloured by their plating's integrity (grey for a bare frame), with the cell charge printed
 * beneath. The head is the wearer's own helmet, so it's always grey.
 *
 * It's part of the wearer's HUD info display (like the health indicator), so it survives the HUD
 * being rebuilt (F12, reviving, relogging) and hides with the rest of the HUD in F12's no-HUD mode.
 */
/atom/movable/screen/power_armor_doll
	name = "exoskeleton integrity"
	icon = 'ntf_modular/icons/mecha/modular/mech_hud.dmi'
	icon_state = "health"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	screen_loc = "EAST-1:28,CENTER-3:11"
	maptext_width = 64
	maptext_height = 16
	maptext_x = -32 // Right-aligned with the doll, so the text doesn't run off the edge of the screen.
	maptext_y = -12
	var/datum/power_frame/frame
	var/last_display
	var/last_dim
	var/list/section_colours = list()

/atom/movable/screen/power_armor_doll/Initialize(mapload, datum/hud/hud_owner, datum/power_frame/new_frame)
	. = ..()
	frame = new_frame

/atom/movable/screen/power_armor_doll/Destroy()
	frame = null
	return ..()

/// Colour for a section at `fraction` integrity; null for no plating.
/atom/movable/screen/power_armor_doll/proc/integrity_color(fraction)
	if(isnull(fraction))
		return "#444444"
	if(fraction <= 0)
		return "#660000"
	if(fraction < 0.25)
		return "#ff0000"
	if(fraction < POWER_ARMOR_MODULE_DAMAGED)
		return "#ff8800"
	if(fraction < 0.75)
		return "#ffff00"
	return "#00ff00"

/atom/movable/screen/power_armor_doll/update_overlays()
	. = ..()
	if(!frame)
		return
	var/dim = !frame.is_powered() || frame.is_emped()
	// Both arms share a shoulder plate, and both legs share a knee plate.
	var/static/list/states = list("head" = "dam_head", POWER_ARMOR_TORSO = "dam_body", POWER_ARMOR_ARMS = "dam_arms", POWER_ARMOR_LEGS = "dam_legs")
	for(var/part in states)
		var/mutable_appearance/overlay = mutable_appearance(icon, states[part])
		overlay.color = section_colours[part] || integrity_color(null)
		if(dim)
			overlay.alpha = 110
		. += overlay

/atom/movable/screen/power_armor_doll/proc/refresh(check_sections = TRUE)
	if(!frame)
		return
	var/dim = !frame.is_powered() || frame.is_emped()
	var/redraw = isnull(last_dim) || dim != last_dim
	if(check_sections || isnull(last_dim))
		for(var/name in frame.sections)
			var/datum/power_section/section = frame.sections[name]
			var/colour_now = integrity_color(section.has_plating() ? section.integrity_fraction() : null)
			if(section_colours[name] != colour_now)
				section_colours[name] = colour_now
				redraw = TRUE
	if(redraw)
		last_dim = dim
		update_appearance(UPDATE_OVERLAYS)
	// Negative sentinels distinguish an absent cell and EMP from a flat cell.
	var/display = !frame.cell ? -1 : (frame.is_emped() ? -2 : round(frame.cell.percent()))
	if(!isnull(last_display) && last_display == display)
		return
	last_display = display
	var/text
	var/colour = "#ffffff"
	if(!frame.cell)
		text = "NO CELL"
		colour = "#ff4444"
	else if(frame.is_emped())
		text = "EMP"
		colour = "#66ccff"
	else
		var/percent = display
		text = "PWR [percent]%"
		if(percent < POWER_ARMOR_LOW_POWER * 100)
			colour = "#ff4444"
	maptext = MAPTEXT("<span style='text-align:right;color:[colour]'>[text]</span>")

/// Puts the doll on the wearer's HUD. Also runs on login, in case the mob got a new HUD.
/datum/power_frame/proc/show_hud(datum/source)
	SIGNAL_HANDLER
	if(!wearer)
		return
	// An exosuit's diagram takes this one's place while driving it.
	var/obj/vehicle/sealed/mecha/modular/exosuit = wearer.loc
	if(istype(exosuit) && (wearer in exosuit.get_hud_viewers()))
		return
	var/datum/hud/wearer_hud = wearer.hud_used
	if(!hud_doll)
		hud_doll = new(null, wearer_hud, src)
	else if(hud_doll.hud != wearer_hud)
		if(hud_doll.hud)
			hud_doll.hud.infodisplay -= hud_doll
		hud_doll.set_new_hud(wearer_hud)
	hud_doll.refresh()
	// In the HUD's info display, show_hud() puts it back whenever the HUD is rebuilt.
	if(wearer_hud)
		wearer_hud.infodisplay |= hud_doll
		if(wearer_hud.hud_version == HUD_STYLE_NOHUD)
			return
	wearer.client?.screen |= hud_doll

/datum/power_frame/proc/hide_hud(mob/user)
	if(hud_doll)
		if(hud_doll.hud)
			hud_doll.hud.infodisplay -= hud_doll
		user?.client?.screen -= hud_doll
	QDEL_NULL(hud_doll)
