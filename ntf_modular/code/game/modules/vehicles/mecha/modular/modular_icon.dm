/*
 * Modular exosuit rendering. The exosuit is drawn from its parts' sprites (48x48), each tinted
 * with its paint colour through a mask, with an optional decal. Draw order, back to front:
 * chassis and sensors, cockpit interior, pilots, legs, cockpit glass/cage, arms, equipment.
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
 */
/proc/get_modular_mech_image(state, icon_file, paint, decal, borrowed_mask_state)
	var/key = "[icon_file]-[state]-[paint || "none"]-[decal || "none"]-[borrowed_mask_state || "own"]"
	var/mutable_appearance/cached = GLOB.modular_mech_image_cache[key]
	if(cached)
		return cached
	var/mutable_appearance/base = mutable_appearance(icon_file, state)
	var/icon/mask_icon = get_modular_mech_mask(state, icon_file, borrowed_mask_state)
	if(paint && mask_icon)
		var/mutable_appearance/painted = mutable_appearance(mask_icon)
		painted.color = paint
		painted.blend_mode = BLEND_MULTIPLY
		base.overlays += painted
	if(decal && mask_icon)
		var/decal_key = "[decal]-[icon_file]-[state]-[borrowed_mask_state]"
		var/icon/decal_icon = GLOB.modular_mech_decal_icon_cache[decal_key]
		if(!decal_icon)
			decal_icon = icon('ntf_modular/icons/mecha/modular/mech_decals.dmi', decal)
			decal_icon.AddAlphaMask(mask_icon)
			GLOB.modular_mech_decal_icon_cache[decal_key] = decal_icon
		var/mutable_appearance/decal_overlay = mutable_appearance(decal_icon)
		decal_overlay.blend_mode = BLEND_MULTIPLY
		base.overlays += decal_overlay
	base.appearance_flags |= RESET_COLOR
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

/// Like get_modular_mech_image(), for one side of a sprite (see get_modular_mech_half_icon()).
/proc/get_modular_mech_half_image(state, icon_file, side, paint, decal, borrowed_mask_state)
	var/key = "half-[icon_file]-[state]-[side]-[paint || "none"]-[decal || "none"]-[borrowed_mask_state || "own"]"
	var/mutable_appearance/cached = GLOB.modular_mech_image_cache[key]
	if(cached)
		return cached
	var/icon/half_icon = get_modular_mech_half_icon(icon_file, state, side)
	var/mutable_appearance/base = mutable_appearance(half_icon)
	var/icon/full_mask = (paint || decal) && get_modular_mech_mask(state, icon_file, borrowed_mask_state)
	if(full_mask)
		var/icon/mask_icon = icon(full_mask)
		mask_icon.AddAlphaMask(half_icon)
		if(paint)
			var/mutable_appearance/painted = mutable_appearance(mask_icon)
			painted.color = paint
			painted.blend_mode = BLEND_MULTIPLY
			base.overlays += painted
		if(decal)
			var/icon/decal_icon = icon('ntf_modular/icons/mecha/modular/mech_decals.dmi', decal)
			decal_icon.AddAlphaMask(mask_icon)
			var/mutable_appearance/decal_overlay = mutable_appearance(decal_icon)
			decal_overlay.blend_mode = BLEND_MULTIPLY
			base.overlays += decal_overlay
	base.appearance_flags |= RESET_COLOR
	GLOB.modular_mech_image_cache[key] = base
	return base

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
	. += get_equipment_overlays(behind = TRUE)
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
		// Drawn as one flat picture: a copy of the person, with their body and clothes as nested
		// sub-layers, ends up under the exosuit's parts in game, all but the sleeves hidden.
		// The cockpit cut-out is baked in here too, rather than left to a filter: drawn by the client,
		// the filter's mask didn't line up and left only a few of the pilot's pixels showing.
		var/icon/pilot_icon = get_flat_pilot_icon(pilot, dir, has_mask ? mask_state : null, offsets)
		if(through_visor)
			if(!has_mask)
				continue
			pilot_icon = get_visor_pilot_icon(pilot, pilot_icon)
			if(!pilot_icon)
				continue
		var/mutable_appearance/pilot_image = mutable_appearance(pilot_icon)
		if(through_visor)
			pilot_image.alpha = body.visor_alpha
		pilot_image.plane = FLOAT_PLANE
		pilot_image.layer = FLOAT_LAYER
		if(!has_mask)
			pilot_image.pixel_x = offsets[1]
			pilot_image.pixel_y = offsets[2]
		. += pilot_image

/obj/vehicle/sealed/mecha/modular
	/// `pilot`'s picture cut to the visor, by pilot ref: list(the picture it was cut from, the cut).
	var/list/visor_pilot_cache

/// `pilot_icon` (the pilot's picture in the cockpit, filed under the exosuit's facing) cut to the
/// visor glass of the shut canopy, or null if it has none facing this way.
/obj/vehicle/sealed/mecha/modular/proc/get_visor_pilot_icon(mob/living/pilot, icon/pilot_icon)
	var/list/cached = LAZYACCESS(visor_pilot_cache, REF(pilot))
	if(cached && cached[1] == pilot_icon)
		return cached[2]
	var/icon/visor = body.get_visor_mask(dir)
	var/icon/seen
	if(visor)
		var/icon/cut = icon(pilot_icon, "", dir, 1)
		cut.AddAlphaMask(visor)
		// Filed under the facing, as the pilot's picture is.
		seen = icon('icons/blanks/32x32.dmi', "nothing")
		seen.Scale(cut.Width(), cut.Height())
		seen.Insert(cut, "", dir)
	LAZYSET(visor_pilot_cache, REF(pilot), list(pilot_icon, seen))
	return seen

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

/obj/vehicle/sealed/mecha/modular
	/// Flattened pictures of the pilots, by pilot ref: list(what they looked like, facing, icon).
	var/list/flat_pilot_cache

/**
 * `pilot` facing `facing`, flattened into one icon. With a `mask_state`, they're drawn at `offsets`
 * on a canvas the size of the exosuit's sprite and cut to its cockpit; without, the icon is the
 * pilot alone. Cached until they look different, face another way or the cockpit changes, since
 * flattening a person is slow.
 */
/obj/vehicle/sealed/mecha/modular/proc/get_flat_pilot_icon(mob/living/pilot, facing, mask_state, list/offsets)
	var/pilot_ref = REF(pilot)
	var/look = "[REF(pilot.appearance)]-[facing]-[mask_state]-[offsets?[1]]-[offsets?[2]]"
	var/list/cached = LAZYACCESS(flat_pilot_cache, pilot_ref)
	if(cached && cached[1] == look)
		return cached[2]
	var/icon/flat = modular_mech_flatten(pilot, facing)
	if(mask_state)
		var/icon/mask = icon(body.on_mech_icon, mask_state, facing)
		var/icon/canvas = icon('icons/blanks/32x32.dmi', "nothing")
		canvas.Scale(mask.Width(), mask.Height())
		canvas.Blend(flat, ICON_OVERLAY, offsets[1] + 1, offsets[2] + 1)
		canvas.AddAlphaMask(mask)
		flat = canvas
	// Filed under the direction it was drawn for, so it's drawn the same way by anything that asks
	// for that direction (the exosuit faces it whenever this is shown).
	var/icon/facing_icon = icon('icons/blanks/32x32.dmi', "nothing")
	facing_icon.Scale(flat.Width(), flat.Height())
	facing_icon.Insert(flat, "", facing)
	LAZYSET(flat_pilot_cache, pilot_ref, list(look, facing_icon))
	return facing_icon

/**
 * Flattens `thing`'s appearance facing `facing` into one 32x32 icon. People are drawn mostly as
 * nested overlays (blank containers holding tinted hair, limbs and clothes), which NTF's own
 * getFlatIcon() can't handle (it returns an empty icon). This walks them: underlays, then the
 * thing's own sprite, then its overlays in layer order, each tinted by its own or its parent's
 * colour. Anything on another plane (emissive blockers) is left out.
 */
/proc/modular_mech_flatten(atom/thing, facing)
	var/icon/canvas = icon('icons/blanks/32x32.dmi', "nothing")
	modular_mech_flatten_into(canvas, thing.appearance, facing, null, 0, 0, thing.plane)
	return canvas

/proc/modular_mech_flatten_into(icon/canvas, image/piece, facing, parent_color, offset_x, offset_y, base_plane)
	var/piece_color = piece.color || parent_color
	var/x = offset_x + piece.pixel_x
	var/y = offset_y + piece.pixel_y
	for(var/image/under as anything in modular_mech_sorted_layers(piece.underlays, base_plane))
		modular_mech_flatten_into(canvas, under, facing, piece_color, x, y, base_plane)
	var/state = modular_mech_drawn_state(piece.icon, piece.icon_state)
	if(!isnull(state))
		var/icon/sprite = icon(piece.icon, state, facing, 1)
		if(istext(piece_color) && piece_color != "#ffffff" && piece_color != "#FFFFFF")
			sprite.Blend(piece_color, ICON_MULTIPLY)
		else if(islist(piece_color) && (length(piece_color) in list(9, 12, 16, 20)))
			// Colour matrices (skin tones, some dyes).
			sprite.MapColors(arglist(piece_color))
		if(piece.alpha < 255)
			sprite.ChangeOpacity(piece.alpha / 255)
		canvas.Blend(sprite, ICON_OVERLAY, 1 + x, 1 + y)
	for(var/image/over as anything in modular_mech_sorted_layers(piece.overlays, base_plane))
		modular_mech_flatten_into(canvas, over, facing, piece_color, x, y, base_plane)

/**
 * The state BYOND actually draws for `icon_state` in `icon_file`: that state, or the unnamed one when
 * it has no such state (a person's body is a generated icon with only an unnamed state, while their
 * icon_state stays "body_m_s"), or null if neither exists. Reads the icon's own states each time:
 * generated icons can share a file name with the icon they were made from.
 */
/proc/modular_mech_drawn_state(icon_file, icon_state)
	if(!icon_file)
		return null
	var/list/states = icon_states(icon_file)
	if(icon_state && (icon_state in states))
		return icon_state
	if("" in states)
		return ""
	return null

/// `layers` (overlays or underlays) that draw with their parent, lowest layer first, ties in order.
/proc/modular_mech_sorted_layers(list/layers, base_plane)
	var/list/sorted = list()
	for(var/image/layer_piece as anything in layers)
		if(layer_piece.plane != FLOAT_PLANE && layer_piece.plane != base_plane)
			continue
		var/index = length(sorted) + 1
		while(index > 1)
			var/image/before = sorted[index - 1]
			if(before.layer <= layer_piece.layer)
				break
			index--
		sorted.Insert(index, layer_piece)
	return sorted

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
