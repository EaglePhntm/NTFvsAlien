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

/// TRUE if `state` only animates while moving, as tracks and wheels do. Insert() forgets this about
/// the frames it's given, so copies have to pass it on, or they never stop animating.
/proc/modular_mech_animates_on_move(icon_file, state)
	return !length(icon_states(icon(icon_file, state, moving = FALSE)))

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
	var/on_move = modular_mech_animates_on_move(icon_file, state)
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
		result.Insert(frame, "", dir, moving = on_move)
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
	intact_icon = icon
	update_item_icon()

/obj/item/mech_part
	/// Item icon while it isn't wrecked.
	var/icon/intact_icon

/// TRUE if the loose part should look wrecked.
/obj/item/mech_part/proc/looks_wrecked()
	return is_wrecked()

/obj/item/mech_part/chassis/looks_wrecked()
	return ..() || frame_integrity == 0

/// Shows the wrecked sprite on the item itself, if it's wrecked and has one.
/obj/item/mech_part/proc/update_item_icon()
	if(!intact_icon)
		return
	var/static/icon/broken_icon = 'ntf_modular/icons/mecha/modular/mech_parts_held_broken.dmi'
	icon = looks_wrecked() && icon_exists(broken_icon, icon_state) ? broken_icon : intact_icon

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

/// Returns the sensors' overlay, or null if they aren't visible when facing `facing`.
/obj/vehicle/sealed/mecha/modular/proc/get_sensor_image(facing = dir)
	if(!head || body.hides_head)
		return
	if(!body.sensor_viewport)
		return get_part_image(head)
	// The viewport is only visible from the front.
	if(facing != SOUTH || head.is_wrecked() || body.is_wrecked())
		return
	return get_modular_mech_image(replacetext(head.icon_state, "_head", "_overlay"), MECH_PARTS_EXTRA_ICON, body.color)

/// TRUE while the cockpit hatch is shut.
/obj/vehicle/sealed/mecha/modular/proc/is_hatch_closed()
	return LAZYLEN(occupants) > 0

/obj/vehicle/sealed/mecha/modular/update_icon_state()
	. = ..()
	// The exosuit itself has no sprite. Everything is drawn by its parts.
	icon_state = body ? "" : "backbone"

/// Overlays cut down to some facings, shared by all exosuits: appearance = list("[facings]" = the cut one).
GLOBAL_LIST_EMPTY(modular_mech_cut_cache)
/// The cache is emptied at this size: pilots change their looks often, and old ones are never needed again.
#define MECH_CUT_CACHE_MAX 300

/**
 * All four facings are drawn at once, like any four-direction sprite, so turning needs no redraw and
 * the exosuit can't be left with the layers of another facing.
 */
/obj/vehicle/sealed/mecha/modular/update_overlays()
	. = ..()
	var/list/stacks = list()
	for(var/facing in GLOB.cardinals)
		var/list/stack = list()
		for(var/mutable_appearance/look as anything in get_facing_overlays(facing))
			stack += look.appearance
		stacks["[facing]"] = stack
	. += merge_facing_stacks(stacks)

/**
 * Merges one stack of overlays per facing into a single one that looks right from every side.
 * Whatever sits at the same place in all four is used as it is. Anything else is cut down to the
 * facings it belongs to, and is blank in the others.
 */
/obj/vehicle/sealed/mecha/modular/proc/merge_facing_stacks(list/stacks)
	. = list()
	while(TRUE)
		var/next
		var/next_facings = NONE
		var/next_count = INFINITY
		for(var/key in stacks)
			var/list/stack = stacks[key]
			if(!length(stack))
				continue
			var/look = stack[1]
			var/facings = NONE
			var/count = 0
			var/wanted_later = FALSE
			for(var/other_key in stacks)
				var/list/other = stacks[other_key]
				if(!length(other))
					continue
				if(other[1] == look)
					facings |= text2num(other_key)
					count++
				else if(look in other)
					wanted_later = TRUE
			// Best is a layer nobody else needs further up. Failing that, split the odd one out.
			if(!wanted_later || count < next_count)
				next = look
				next_facings = facings
				next_count = count
			if(!wanted_later)
				break
		if(!next)
			break
		for(var/key in stacks)
			if(next_facings & text2num(key))
				var/list/stack = stacks[key]
				stack.Cut(1, 2)
		if(next_facings == (NORTH|SOUTH|EAST|WEST))
			. += next
			continue
		var/list/cuts = GLOB.modular_mech_cut_cache[next]
		if(!cuts)
			if(length(GLOB.modular_mech_cut_cache) >= MECH_CUT_CACHE_MAX)
				GLOB.modular_mech_cut_cache.Cut()
			cuts = list()
			GLOB.modular_mech_cut_cache[next] = cuts
		if(!cuts["[next_facings]"])
			cuts["[next_facings]"] = modular_mech_cut_to_facings(next, next_facings)
		. += cuts["[next_facings]"]

#undef MECH_CUT_CACHE_MAX

/// A copy of `look`, and everything on it, that only shows in `facings` (direction flags).
/proc/modular_mech_cut_to_facings(look, facings)
	var/mutable_appearance/result = new(look)
	var/state = modular_mech_drawn_state(result.icon, result.icon_state)
	if(!isnull(state))
		// Sprites with a single direction only have a south frame.
		var/one_direction = !length(icon_states(icon(result.icon, state, NORTH)))
		var/on_move = modular_mech_animates_on_move(result.icon, state)
		var/icon/cut = new
		for(var/facing in GLOB.cardinals)
			var/icon/frame = icon(result.icon, state, one_direction ? SOUTH : facing)
			// Turned fully transparent, not DrawBox(null, ...) over its size: BYOND says single legs
			// (see get_modular_mech_half_icon()) are 0 wide.
			if(!(facings & facing))
				frame.MapColors(0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0, 0,0,0,0)
			cut.Insert(frame, "", facing, moving = on_move)
		result.icon = cut
		result.icon_state = ""
	var/list/pieces = list()
	for(var/piece in result.overlays)
		pieces += modular_mech_cut_to_facings(piece, facings)
	result.overlays = pieces
	return result.appearance

/**
 * Everything the exosuit is drawn from when it faces `facing`, back to front.
 * This may differ between facings as much as it likes: update_overlays() sorts that out.
 */
/obj/vehicle/sealed/mecha/modular/proc/get_facing_overlays(facing = dir)
	. = list()
	if(!body)
		for(var/obj/item/mech_part/part as anything in get_parts())
			var/image/part_image = get_part_image(part)
			if(part_image)
				. += part_image
		return
	var/hatch_closed = is_hatch_closed()
	. += get_equipment_overlays(behind = TRUE, facing = facing)
	var/side_profile = body.pilot_masked_by_body && (facing == EAST || facing == WEST)
	// With the canopy shut, only the visor pass below should show the pilot.
	if(side_profile && (!hatch_closed || body.is_wrecked()))
		. += get_pilot_overlays(hatch_closed, facing = facing)
	// With a roof hatch, the open sprite is the whole body, so it replaces the shut one.
	var/roof_open = body.roof_hatch && !hatch_closed && !body.is_wrecked()
	// Facing away, the raised hatch is in front of the pilot.
	var/pilot_behind_hatch = body.roof_hatch && facing == NORTH
	if(pilot_behind_hatch)
		. += get_pilot_overlays(hatch_closed, facing = facing)
	var/image/layer_image = get_part_image(body, roof_open ? "_overlay_open" : "")
	if(layer_image)
		. += layer_image
	layer_image = get_sensor_image(facing)
	if(layer_image)
		. += layer_image
	// As on Bay: head equipment, the pilot, then the legs, then the hatch (shut or open) over them,
	// then the arms.
	. += get_equipment_overlays(under_pilot = TRUE, facing = facing)
	// From the rear the crawler rider sits in front of the handlebars and tracks.
	var/rider_in_front = facing == NORTH && istype(body, /obj/item/mech_part/chassis/crawler)
	if(!rider_in_front && !side_profile && !pilot_behind_hatch)
		. += get_pilot_overlays(hatch_closed, facing = facing)
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		layer_image = get_part_image(leg)
		if(layer_image)
			. += layer_image
	// A wrecked chassis has no canopy or cage left to draw.
	if(!body.is_wrecked() && !roof_open)
		layer_image = get_part_image(body, hatch_closed ? "_overlay" : "_overlay_open")
		if(layer_image)
			. += layer_image
		// Glimpsed through the visor of a shut canopy (the light chassis).
		if(hatch_closed && body.visor_alpha)
			. += get_pilot_overlays(hatch_closed, through_visor = TRUE, facing = facing)
	for(var/obj/item/mech_part/arms/arm as anything in get_arm_parts())
		layer_image = get_part_image(arm)
		if(layer_image)
			. += layer_image
	if(rider_in_front)
		. += get_pilot_overlays(hatch_closed, facing = facing)
	. += get_equipment_overlays(facing = facing)

/// Pilots seen through open or transparent cockpits. `through_visor`: only what shows through the
/// visor glass of the shut canopy, faintly.
/obj/vehicle/sealed/mecha/modular/proc/get_pilot_overlays(hatch_closed, through_visor = FALSE, facing = dir)
	. = list()
	if(!body || !body.show_pilot || !(body.transparent_cabin || !body.is_enclosed() || !hatch_closed))
		return
	var/mask_state = (body.pilot_masked_by_body || body.roof_hatch) ? body.icon_state : "[body.icon_state]_pilot_mask[hatch_closed ? "" : "_open"]"
	if(body.roof_hatch && body.is_wrecked()) // No hatch left to stick out of.
		return
	var/has_mask = body.pilot_masked_by_body || body.roof_hatch || body.has_pilot_mask(mask_state)
	var/seat = 0
	for(var/mob/living/pilot as anything in occupants)
		if(!can_pilot(pilot))
			continue
		seat++
		if(seat > length(body.pilot_positions))
			break
		var/list/offsets = body.pilot_positions[seat]["[facing]"]
		// Drawn as one flat picture: a copy of the person, with their body and clothes as nested
		// sub-layers, ends up under the exosuit's parts in game, all but the sleeves hidden.
		// The cockpit cut-out is baked in here too, rather than left to a filter: drawn by the client,
		// the filter's mask didn't line up and left only a few of the pilot's pixels showing.
		var/icon/pilot_icon = get_flat_pilot_icon(pilot, seat, has_mask ? mask_state : null)
		if(!pilot_icon)
			continue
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
			// Not pixel_x and pixel_y: the client sorts by those, and draws whatever is higher up
			// behind the rest, whatever its place in the overlays.
			pilot_image.pixel_w = offsets[1]
			pilot_image.pixel_z = offsets[2]
		. += pilot_image
	// Facing south, the driver sits between the viewer and the rear passenger.
	if(facing == SOUTH && length(.) == 2 && istype(body, /obj/item/mech_part/chassis/powerloader))
		reverseRange(.)

/obj/vehicle/sealed/mecha/modular
	/// `pilot`'s picture cut to the visor, by pilot ref: list(the picture it was cut from, the cut).
	var/list/visor_pilot_cache

/// Cut every facing to its own visor so a turn can use the same icon.
/obj/vehicle/sealed/mecha/modular/proc/get_visor_pilot_icon(mob/living/pilot, icon/pilot_icon)
	var/list/cached = LAZYACCESS(visor_pilot_cache, REF(pilot))
	if(cached && cached[1] == pilot_icon)
		return cached[2]
	var/icon/seen = new
	for(var/facing in GLOB.cardinals)
		var/icon/visor = body.get_visor_mask(facing)
		var/icon/cut = icon(pilot_icon, "", facing, 1)
		if(visor)
			cut.AddAlphaMask(visor)
		else
			cut.DrawBox(null, 1, 1, cut.Width(), cut.Height())
		seen.Insert(cut, "", facing)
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

/obj/vehicle/sealed/mecha/modular
	var/list/flat_pilot_cache

/// Build all four frames together. The client can turn the existing sprite immediately.
/obj/vehicle/sealed/mecha/modular/proc/get_flat_pilot_icon(mob/living/pilot, seat, mask_state)
	var/pilot_ref = REF(pilot)
	var/mutable_appearance/look = new(pilot.appearance)
	look.dir = SOUTH
	var/list/cached = LAZYACCESS(flat_pilot_cache, pilot_ref)
	if(cached && cached[1] == look.appearance && cached[2] == seat && cached[3] == mask_state && cached[4] == body.type)
		return cached[5]
	var/list/frames = isxeno(pilot) ? modular_mech_flatten_xeno(pilot, !!mask_state) : modular_mech_flatten(pilot)
	var/icon/result = new
	for(var/facing in GLOB.cardinals)
		var/icon/flat = frames[facing]
		if(mask_state)
			var/list/offsets = body.pilot_positions[seat]["[facing]"]
			var/icon/mask = icon(body.on_mech_icon, mask_state, facing)
			var/icon/canvas = icon('icons/blanks/32x32.dmi', "nothing")
			if(!mask.Width() || !mask.Height())
				return null
			if(body.roof_hatch)
				// Show everything above the roof line, and only the opening below it.
				var/list/opening = body.roof_hatch["[facing]"] || list(1, mask.Width())
				mask.DrawBox(null, 1, 1, mask.Width(), mask.Height())
				mask.DrawBox("#ffffff", 1, 38, mask.Width(), mask.Height())
				mask.DrawBox("#ffffff", opening[1], 34, opening[2], 37)
			canvas.Scale(mask.Width(), mask.Height())
			canvas.Blend(flat, ICON_OVERLAY, offsets[1] + 1, offsets[2] + 1)
			if(body.pilot_masked_by_body && (facing == EAST || facing == WEST))
				// The light cockpit is recessed. Only the head can extend past its front lip.
				canvas.DrawBox(null, 1, 1, canvas.Width(), 21)
			else
				canvas.AddAlphaMask(mask)
			flat = canvas
		result.Insert(flat, "", facing)
	LAZYSET(flat_pilot_cache, pilot_ref, list(look.appearance, seat, mask_state, body.type, result))
	return result

// Bound both nesting and total work, including repeated subtrees of a pilot appearance.
#define MECH_PILOT_MAX_DEPTH 16
#define MECH_PILOT_MAX_LAYERS 256

/// Walk the pilot once. Each layer supplies the first frame for all four directions.
/proc/modular_mech_flatten(atom/thing)
	var/list/frames = new/list(8) // Indexed by cardinal direction flags.
	for(var/facing in GLOB.cardinals)
		frames[facing] = icon('icons/blanks/32x32.dmi', "nothing")
	modular_mech_flatten_into(frames, thing.appearance, null, 0, 0, thing.plane)
	return frames

/// Draw underlays, the layer itself, then overlays. Return the remaining allowance to siblings.
/proc/modular_mech_flatten_into(list/frames, image/piece, parent_color, offset_x, offset_y, base_plane, depth = 0, remaining = MECH_PILOT_MAX_LAYERS)
	if(!remaining)
		return 0
	remaining--
	if(!piece || !piece.alpha || depth >= MECH_PILOT_MAX_DEPTH)
		return remaining
	if(modular_mech_is_hidden_piece(piece))
		return remaining
	// Drawn apart from the rest, so the cut-out only trims this piece.
	var/image/cutout = modular_mech_get_cutout(piece)
	var/list/whole_frames = frames
	if(cutout)
		frames = new/list(8)
		for(var/facing in GLOB.cardinals)
			frames[facing] = icon('icons/blanks/32x32.dmi', "nothing")
	var/piece_color = piece.color || parent_color
	var/x = offset_x + piece.pixel_x
	var/y = offset_y + piece.pixel_y
	for(var/image/under as anything in modular_mech_sorted_layers(piece.underlays, base_plane, remaining))
		remaining = modular_mech_flatten_into(frames, under, piece_color, x, y, base_plane, depth + 1, remaining)
		if(!remaining)
			break
	var/state = modular_mech_drawn_state(piece.icon, piece.icon_state)
	if(!isnull(state))
		for(var/facing in GLOB.cardinals)
			var/icon/sprite = icon(piece.icon, state, facing, 1)
			if(!sprite.Width() || !sprite.Height())
				continue
			if(istext(piece_color) && piece_color != "#ffffff" && piece_color != "#FFFFFF")
				sprite.Blend(piece_color, ICON_MULTIPLY)
			else if(islist(piece_color) && (length(piece_color) in list(9, 12, 16, 20)))
				sprite.MapColors(arglist(piece_color))
			if(piece.alpha < 255)
				sprite.ChangeOpacity(piece.alpha / 255)
			var/icon/canvas = frames[facing]
			canvas.Blend(sprite, ICON_OVERLAY, 1 + x, 1 + y)
	for(var/image/over as anything in modular_mech_sorted_layers(piece.overlays, base_plane, remaining))
		remaining = modular_mech_flatten_into(frames, over, piece_color, x, y, base_plane, depth + 1, remaining)
		if(!remaining)
			break
	if(cutout)
		for(var/facing in GLOB.cardinals)
			var/icon/trimmed = frames[facing]
			trimmed.AddAlphaMask(icon(cutout.icon, cutout.icon_state, facing, 1))
			var/icon/canvas = whole_frames[facing]
			canvas.Blend(trimmed, ICON_OVERLAY)
	return remaining

/// TRUE for pieces the game never shows as they are: hidden shapes that only trim something else, and
/// overlays that need everything but such a shape cut out of them, which can't be done here.
/proc/modular_mech_is_hidden_piece(image/piece)
	// A render target starting with * is never drawn itself.
	if(findtext(piece.render_target, "*", 1, 2))
		return TRUE
	// The white shape hats trim hair with, however it got here.
	if(piece.icon_state == "Jeager_Mask")
		return TRUE
	for(var/cut in piece.filters)
		if(cut:type == "alpha" && cut:render_source && (cut:flags & MASK_INVERSE))
			return TRUE
	return FALSE

/// The hidden overlay that `piece` is trimmed to, if any. Hats use one to tuck long hair in.
/proc/modular_mech_get_cutout(image/piece)
	for(var/cut in piece.filters)
		if(cut:type != "alpha" || !cut:render_source)
			continue
		for(var/image/over as anything in piece.overlays)
			if(over.render_target == cut:render_source)
				return over

#undef MECH_PILOT_MAX_DEPTH
#undef MECH_PILOT_MAX_LAYERS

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
/proc/modular_mech_sorted_layers(list/layers, base_plane, remaining)
	var/list/sorted = list()
	for(var/i in 1 to min(length(layers), remaining))
		var/image/layer_piece = layers[i]
		if(!layer_piece || !layer_piece.alpha)
			continue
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
/obj/vehicle/sealed/mecha/modular/proc/get_equipment_overlays(behind = FALSE, under_pilot = FALSE, facing = dir)
	return list()

/obj/vehicle/sealed/mecha/modular/setDir(newdir)
	. = ..()
	// NTF mechs turn to face dir_in (south) whenever someone gets in or out. Modular exosuits stay
	// facing the way they are.
	dir_in = dir
