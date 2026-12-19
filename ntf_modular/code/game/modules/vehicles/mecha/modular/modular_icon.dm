/*
 * Modular exosuit rendering. The exosuit is drawn from its parts' sprites (48x48), each tinted
 * with its paint colour through a mask, with an optional decal.
 */

GLOBAL_LIST_INIT(modular_mech_icon_states, icon_states('ntf_modular/icons/mecha/modular/mech_parts.dmi'))
GLOBAL_LIST_INIT(modular_mech_decals, icon_states('ntf_modular/icons/mecha/modular/mech_decals.dmi') - list("mask", "template"))
GLOBAL_LIST_EMPTY(modular_mech_image_cache)
GLOBAL_LIST_EMPTY(modular_mech_decal_icon_cache)

/**
 * Returns a cached appearance for one part sprite.
 *
 * Arguments:
 * * state - icon_state in `icon_file`.
 * * icon_file - the icon to draw from.
 * * paint - colour applied through the "[state]_mask" state, or null for unpainted.
 * * decal - mech_decals.dmi state, masked to the part's paintable area, or null.
 * * side - optional half of a paired sprite to draw for an individual limb.
 */
/proc/get_modular_mech_image(state, icon_file, paint, decal, borrowed_mask_state, side)
	var/key = "[side]-[icon_file]-[state]-[paint || "none"]-[decal || "none"]-[borrowed_mask_state || "own"]"
	var/mutable_appearance/cached = GLOB.modular_mech_image_cache[key]
	if(cached)
		return cached
	var/icon/half_icon = side ? get_modular_mech_half_icon(icon_file, state, side) : null
	var/mutable_appearance/base = half_icon ? mutable_appearance(half_icon) : mutable_appearance(icon_file, state)
	var/icon/mask_icon = (paint || decal) ? get_modular_mech_mask(state, icon_file, borrowed_mask_state) : null
	if(half_icon && mask_icon)
		mask_icon = icon(mask_icon)
		mask_icon.AddAlphaMask(half_icon)
	if(paint && mask_icon)
		var/mutable_appearance/painted = mutable_appearance(mask_icon)
		painted.color = paint
		painted.blend_mode = BLEND_MULTIPLY
		base.overlays += painted
	if(decal && mask_icon)
		var/decal_key = "[side]-[decal]-[icon_file]-[state]-[borrowed_mask_state]"
		var/icon/decal_icon = GLOB.modular_mech_decal_icon_cache[decal_key]
		if(!decal_icon)
			decal_icon = icon('ntf_modular/icons/mecha/modular/mech_decals.dmi', decal)
			decal_icon.AddAlphaMask(mask_icon)
			GLOB.modular_mech_decal_icon_cache[decal_key] = decal_icon
		var/mutable_appearance/decal_overlay = mutable_appearance(decal_icon)
		decal_overlay.blend_mode = BLEND_MULTIPLY
		base.overlays += decal_overlay
	base.appearance_flags |= RESET_COLOR|KEEP_TOGETHER
	GLOB.modular_mech_image_cache[key] = base
	return base

GLOBAL_LIST_EMPTY(modular_mech_mask_cache)

/**
 * The paintable area of `state`, or null if there's none.
 * Normally the "[state]_mask" state next to it. Sprites without masks of their own (broken parts,
 * single arms) borrow `borrowed_mask_state` from mech_parts.dmi, cut down to their own outline.
 */
/proc/get_modular_mech_mask(state, icon_file, borrowed_mask_state)
	var/key = "[icon_file]-[state]-[borrowed_mask_state]"
	if(key in GLOB.modular_mech_mask_cache)
		return GLOB.modular_mech_mask_cache[key]
	var/icon/mask
	var/own_mask = "[state]_mask"
	if(icon_file == 'ntf_modular/icons/mecha/modular/mech_parts.dmi' ? (own_mask in GLOB.modular_mech_icon_states) : modular_mech_overlay_exists(icon_file, own_mask))
		mask = icon(icon_file, own_mask)
	else if(borrowed_mask_state && (borrowed_mask_state in GLOB.modular_mech_icon_states))
		mask = icon('ntf_modular/icons/mecha/modular/mech_parts.dmi', borrowed_mask_state)
		mask.AddAlphaMask(icon(icon_file, state))
	else
		// No mask anywhere (the crawler and cubical chassis): paint the bare metal.
		mask = get_modular_mech_auto_mask(icon_file, state)
	GLOB.modular_mech_mask_cache[key] = mask
	return mask

GLOBAL_LIST_EMPTY(modular_mech_half_icon_cache)

/**
 * `state` from `icon_file` with one side of the exosuit cut away, for single legs. Facing south,
 * the exosuit's left is on the viewer's right; facing north, on the left. Side views keep the
 * whole sprite, since the near and far legs overlap there anyway. Cached.
 */
/proc/get_modular_mech_half_icon(icon_file, state, side)
	var/key = "[icon_file]-[state]-[side]"
	if(key in GLOB.modular_mech_half_icon_cache)
		return GLOB.modular_mech_half_icon_cache[key]
	var/icon/result = new
	for(var/dir in GLOB.cardinals)
		var/icon/frame = icon(icon_file, state, dir)
		if(dir == NORTH || dir == SOUTH)
			var/width = frame.Width()
			var/half = round(width / 2)
			var/keep_screen_right = (dir == SOUTH) == (side == MECH_SIDE_LEFT)
			if(keep_screen_right)
				frame.DrawBox(null, 1, 1, half, frame.Height())
			else
				frame.DrawBox(null, half + 1, 1, width, frame.Height())
		result.Insert(frame, "", dir)
	GLOB.modular_mech_half_icon_cache[key] = result
	return result

/// A single arm's or leg's item sprite: the pair's held sprite with the other side cut away, recentred.
/// Keeps the state's name, so code that reads icon_state is unaffected. Cached.
/proc/get_modular_mech_single_item_icon(icon_file, state)
	var/key = "item-[icon_file]-[state]"
	if(key in GLOB.modular_mech_half_icon_cache)
		return GLOB.modular_mech_half_icon_cache[key]
	var/icon/frame = icon(icon_file, state, SOUTH, 1)
	var/width = frame.Width()
	var/half = round(width / 2)
	// Facing south, the exosuit's left arm or leg is on the viewer's right.
	frame.DrawBox(null, 1, 1, half, frame.Height())
	frame.Shift(WEST, round(half / 2))
	var/icon/result = new
	result.Insert(frame, state)
	GLOB.modular_mech_half_icon_cache[key] = result
	return result

/obj/item/mech_part/Initialize(mapload)
	. = ..()
	if(!paired && icon_exists(icon, icon_state))
		icon = get_modular_mech_single_item_icon(icon, icon_state)

/proc/get_modular_mech_half_image(state, icon_file, side, paint, decal, borrowed_mask_state)
	return get_modular_mech_image(state, icon_file, paint, decal, borrowed_mask_state, side)

/// Sprites for wrecked parts. See get_broken_state().
#define MECH_PARTS_EXTRA_ICON 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'

/// The state this part is drawn with on an exosuit.
/obj/item/mech_part/proc/get_mech_state()
	return on_mech_state || icon_state

/// This part's wrecked sprite in mech_parts_extra.dmi, or null if it has none.
/obj/item/mech_part/proc/get_broken_state()
	var/base = get_mech_state()
	for(var/candidate in list("[base]-broken", "[replacetext(base, "_arms", "-arms")]-broken"))
		if(modular_mech_overlay_exists(MECH_PARTS_EXTRA_ICON, candidate))
			return candidate
	return null

/**
 * Returns this part's on-exosuit sprite (painted, with decal), or null if the state doesn't exist.
 * Wrecked parts (or `broken`) use their broken sprite where there is one.
 */
/obj/item/mech_part/proc/get_mech_image(state_suffix = "", painted = TRUE, broken = FALSE)
	var/mask_borrow = "[icon_state][state_suffix]_mask"
	if(!state_suffix && (broken || damage_state == MECH_PART_WRECKED))
		var/broken_state = get_broken_state()
		if(broken_state)
			return get_modular_mech_image(broken_state, MECH_PARTS_EXTRA_ICON, painted ? color : null, painted ? decal : null, mask_borrow)
	var/state = "[get_mech_state()][state_suffix]"
	if(on_mech_icon == 'ntf_modular/icons/mecha/modular/mech_parts.dmi' ? !(state in GLOB.modular_mech_icon_states) : !modular_mech_overlay_exists(on_mech_icon, state))
		return null
	return get_modular_mech_image(state, on_mech_icon, painted ? color : null, painted ? decal : null, mask_borrow)

/obj/vehicle/sealed/mecha/modular/proc/get_part_image(obj/item/mech_part/part, state_suffix = "", painted = TRUE)
	return part.get_mech_image(state_suffix, painted)

/// TRUE while the cockpit hatch is shut.
/obj/vehicle/sealed/mecha/modular/proc/is_hatch_closed()
	return LAZYLEN(occupants) > 0

/obj/vehicle/sealed/mecha/modular/update_icon_state()
	. = ..()
	// The exosuit itself has no sprite. Everything is drawn by its parts.
	icon_state = body ? "" : "backbone"

/obj/vehicle/sealed/mecha/modular/update_overlays()
	. = ..()
	if(!body)
		for(var/obj/item/mech_part/part as anything in get_parts())
			var/image/part_image = get_part_image(part)
			if(part_image)
				. += part_image
		return
	var/hatch_closed = is_hatch_closed()
	var/first_part = length(.) + 1
	. += get_equipment_overlays(behind = TRUE)
	var/crawler = istype(body, /obj/item/mech_part/chassis/crawler)
	var/side_profile = body.pilot_masked_by_body && (dir == EAST || dir == WEST)
	// With the canopy shut, only the visor pass below should show the pilot.
	if((crawler && dir == SOUTH) || (side_profile && (!hatch_closed || body.is_wrecked())))
		. += get_pilot_overlays(hatch_closed)
	var/image/layer_image = get_part_image(body)
	if(layer_image)
		. += layer_image
	if(head && !body.hides_head)
		layer_image = get_part_image(head)
		if(layer_image)
			. += layer_image
	// As on Bay: head equipment, the pilot, then the legs, then the hatch (shut or open) over them,
	// then the arms.
	. += get_equipment_overlays(under_pilot = TRUE)
	if(!side_profile && !(crawler && (dir == NORTH || dir == SOUTH)))
		. += get_pilot_overlays(hatch_closed)
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		layer_image = get_part_image(leg)
		if(layer_image)
			. += layer_image
	// A wrecked chassis has no canopy or cage left to draw.
	if(!body.is_wrecked())
		layer_image = get_part_image(body, hatch_closed ? "_overlay" : "_overlay_open")
		if(layer_image)
			. += layer_image
		// Glimpsed through the visor of a shut canopy (the light chassis).
		if(hatch_closed && body.visor_alpha)
			. += get_pilot_overlays(hatch_closed, through_visor = TRUE)
	for(var/obj/item/mech_part/arms/arm as anything in get_arm_parts())
		layer_image = get_part_image(arm)
		if(layer_image)
			. += layer_image
	. += get_equipment_overlays()
	if(crawler && dir == NORTH)
		. += get_pilot_overlays(hatch_closed)

	// Each mech overlay gets its own relative layer. Keep the pilot's clothing together
	// on one of them. Never change a cached sprite shared with another mech.
	for(var/i in first_part to length(.))
		var/mutable_appearance/part = .[i]
		var/mutable_appearance/placed = new(part.appearance)
		placed.layer = i - length(.) - 2
		.[i] = placed

/// Pilots seen through open or transparent cockpits. `through_visor`: only what shows through the
/// visor glass of the shut canopy, faintly.
/obj/vehicle/sealed/mecha/modular/proc/get_pilot_overlays(hatch_closed, through_visor = FALSE)
	. = list()
	if(!body || !body.show_pilot || !(body.transparent_cabin || !body.is_enclosed() || !hatch_closed))
		return
	var/mask_state = body.pilot_masked_by_body ? body.icon_state : "[body.icon_state]_pilot_mask[hatch_closed ? "" : "_open"]"
	var/has_mask = body.pilot_masked_by_body || body.has_pilot_mask(mask_state)
	var/seat = 0
	for(var/mob/living/pilot as anything in occupants)
		if(!ishuman(pilot))
			continue
		seat++
		if(seat > length(body.pilot_positions))
			break
		var/list/offsets = body.pilot_positions[seat]["[dir]"]
		// Keep the person's real overlays and filters together. In particular, the
		// helmet's hidden hair mask must stay a filter input, never a painted layer.
		var/mutable_appearance/pilot_image = new(pilot.appearance)
		pilot_image.plane = FLOAT_PLANE
		pilot_image.appearance_flags = (pilot_image.appearance_flags & ~(KEEP_APART|TILE_BOUND|RESET_TRANSFORM)) | KEEP_TOGETHER | RESET_COLOR
		pilot_image.render_target = null
		pilot_image.transform = null
		pilot_image.dir = dir
		pilot_image.pixel_x = offsets[1]
		pilot_image.pixel_y = offsets[2]
		pilot_image.pixel_w = 0
		pilot_image.pixel_z = 0
		if(has_mask)
			var/icon/cutout = body.get_cockpit_mask(mask_state, dir, through_visor)
			if(!cutout)
				continue
			// Centre the 48px chassis mask on the mech, accounting for the seat offset.
			pilot_image.filters += filter(type = "alpha", icon = cutout, x = 8 - offsets[1], y = 8 - offsets[2])
		if(through_visor)
			pilot_image.alpha = body.visor_alpha
		// Sort the seat against the hull, not the human's individual clothing layers.
		var/mutable_appearance/seat_image = new()
		seat_image.plane = FLOAT_PLANE
		seat_image.appearance_flags = KEEP_TOGETHER
		pilot_image.layer = FLOAT_LAYER
		seat_image.overlays += pilot_image
		. += seat_image
	// Facing south, the driver sits between the viewer and the rear passenger.
	if(dir == SOUTH && length(.) == 2 && istype(body, /obj/item/mech_part/chassis/powerloader))
		reverseRange(.)

/// Only chassis art is cached. Pilot appearances belong to BYOND.
/obj/item/mech_part/chassis/proc/get_cockpit_mask(state, facing, through_visor)
	if(through_visor)
		return get_visor_mask(facing)
	var/static/list/masks = list()
	var/key = "[on_mech_icon]-[state]-[facing]"
	if(!masks[key])
		var/icon/cutout = icon(on_mech_icon, state, facing, 1)
		if(pilot_masked_by_body && (facing == EAST || facing == WEST))
			// The light chassis itself hides the seated pilot below the opening.
			cutout.DrawBox(null, 1, 1, 48, 48)
			cutout.DrawBox("#ffffff", 1, 22, 48, 48)
		masks[key] = cutout
	return masks[key]

/// Cut-outs of the visor glass in chassis canopies, by "[icon_state]-[dir]". Null if none.
GLOBAL_LIST_EMPTY(modular_mech_visor_masks)

/**
 * The visor glass (its blue pixels) in this chassis's shut canopy sprite facing `facing`, as a mask
 * the size of the sprite, or null if the canopy has no glass that way. Worked out once per facing.
 */
/obj/item/mech_part/chassis/proc/get_visor_mask(facing)
	var/key = "[icon_state]-[facing]"
	if(key in GLOB.modular_mech_visor_masks)
		return GLOB.modular_mech_visor_masks[key]
	var/icon/canopy = icon(on_mech_icon, "[icon_state]_overlay", facing, 1)
	var/icon/mask = icon('icons/blanks/32x32.dmi', "nothing")
	if(!canopy.Width() || !canopy.Height())
		return null
	mask.Scale(canopy.Width(), canopy.Height())
	var/found = FALSE
	for(var/x in 1 to canopy.Width())
		for(var/y in 1 to canopy.Height())
			var/colour = canopy.GetPixel(x, y)
			if(!colour)
				continue
			var/list/rgb = rgb2num(colour)
			if(rgb[3] > 150 && rgb[1] < 120)
				mask.DrawBox("#ffffff", x, y)
				found = TRUE
	GLOB.modular_mech_visor_masks[key] = found ? mask : null
	return GLOB.modular_mech_visor_masks[key]

/// TRUE if the chassis' sprite has a cockpit cut-out for its pilots (`mask_state`, or the shut one).
/obj/item/mech_part/chassis/proc/has_pilot_mask(mask_state = "[icon_state]_pilot_mask")
	return mask_state in GLOB.modular_mech_icon_states

/// Overlays for mounted equipment. Filled in by the hardpoint system.
/obj/vehicle/sealed/mecha/modular/proc/get_equipment_overlays(behind = FALSE, under_pilot = FALSE)
	return list()

/obj/vehicle/sealed/mecha/modular/setDir(newdir)
	var/old_dir = dir
	. = ..()
	// NTF mechs turn to face dir_in (south) whenever someone gets in or out. Modular exosuits stay
	// facing the way they are.
	dir_in = dir
	// Pilots and the energy shield bubble are drawn differently depending on facing.
	if(dir != old_dir)
		update_appearance(UPDATE_OVERLAYS)
