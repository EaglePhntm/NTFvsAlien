/*
 * How exosuits look standing or lying in water. As for anyone else in water, a mask cuts the sprite
 * off at the water line. Here the mask also has to follow an exosuit that has toppled: it's applied
 * before the sprite is turned, so it's turned the other way to keep the water level.
 */

/// Half the height and width of an exosuit's sprite.
#define MECH_SPRITE_HALF 24
/// Pixels between the edge of the turned sprite and the lowest part of a toppled exosuit: seen from a side, and from the front.
#define MECH_LYING_GAP_SIDE 13
#define MECH_LYING_GAP_FRONT 8

/obj/vehicle/sealed/mecha/modular
	/// Degrees the sprite is turned clockwise by while toppled. See update_flip_transform().
	var/lying_turn = 0
	/// How far up the exosuit the water comes, in pixels.
	var/submerged_height = 0
	/// The lying_turn the mask in use was made for.
	var/submerge_mask_turn = 0

/obj/vehicle/sealed/mecha/modular/set_submerge_level(turf/new_loc, turf/old_loc, submerge_icon, submerge_icon_state, duration = move_delay)
	var/old_depth = istype(old_loc) ? old_loc.get_submerge_depth() : 0
	var/new_depth = istype(new_loc) ? new_loc.get_submerge_depth() : 0
	if(new_depth != old_depth)
		animate(src, pixel_y = new_depth - old_depth, time = duration, flags = ANIMATION_PARALLEL|ANIMATION_RELATIVE)
	var/new_height = (istype(new_loc) ? new_loc.get_submerge_height() : 0) || 0
	if(new_height || new_depth)
		ADD_TRAIT(src, TRAIT_SUBMERGED, SUBMERGED_TRAIT)
	else
		REMOVE_TRAIT(src, TRAIT_SUBMERGED, SUBMERGED_TRAIT)
	if(new_height == submerged_height)
		return
	submerged_height = new_height
	update_submerge_mask(duration)

/// Moves the mask to the water line, over `duration`, for how the exosuit stands or lies now.
/obj/vehicle/sealed/mecha/modular/proc/update_submerge_mask(duration = 0)
	var/has_mask = !!get_filter(AM_SUBMERGE_MASK)
	if(!submerged_height && !has_mask)
		return
	if(!has_mask || submerge_mask_turn != lying_turn)
		submerge_mask_turn = lying_turn
		// The parts have to be cut as one picture.
		appearance_flags |= KEEP_TOGETHER
		var/list/dry = get_submerge_mask_offset(0)
		add_filter(AM_SUBMERGE_MASK, 1, alpha_mask_filter(dry["x"], dry["y"], get_mech_submerge_mask(lying_turn), null, MASK_INVERSE))
	transition_filter(AM_SUBMERGE_MASK, get_submerge_mask_offset(submerged_height), duration)
	if(!submerged_height)
		addtimer(CALLBACK(src, PROC_REF(clear_submerge_mask)), duration, TIMER_UNIQUE|TIMER_OVERRIDE)

/// Out of the water again.
/obj/vehicle/sealed/mecha/modular/proc/clear_submerge_mask()
	if(submerged_height) // Back in already.
		return
	remove_filter(AM_SUBMERGE_MASK)
	appearance_flags &= ~KEEP_TOGETHER

/// Where the mask goes for water `height` pixels up the exosuit, from the lowest part of it.
/obj/vehicle/sealed/mecha/modular/proc/get_submerge_mask_offset(height)
	if(!lying_turn)
		return list("x" = 0, "y" = height - MECH_SPRITE_HALF)
	if(height)
		height += (dir & (EAST|WEST)) ? MECH_LYING_GAP_SIDE : MECH_LYING_GAP_FRONT
	// Turned clockwise, the sprite's right side is the one in the water.
	var/offset = MECH_SPRITE_HALF - height
	return list("x" = lying_turn > 0 ? offset : -offset, "y" = 0)

/**
 * The mask for an exosuit turned by `lying_turn` degrees (0, 90 or -90): opaque on the side that's
 * down, up to the middle, where it fades out as the game's own does.
 */
/proc/get_mech_submerge_mask(lying_turn)
	var/static/list/masks = list()
	var/key = "[lying_turn]"
	if(masks[key])
		return masks[key]
	var/icon/mask
	if(!lying_turn)
		mask = icon('icons/turf/alpha_128.dmi', "liquid_alpha")
	else
		mask = icon('icons/blanks/96x96.dmi', "nothing")
		mask.Scale(128, 128)
		var/list/fade = list(50, 50, 100, 150, 200)
		for(var/i in 1 to 64)
			var/column = lying_turn > 0 ? 64 + i : 65 - i
			mask.DrawBox(rgb(255, 255, 255, i <= length(fade) ? fade[i] : 254), column, 1, column, 128)
	masks[key] = mask
	return mask

#undef MECH_SPRITE_HALF
#undef MECH_LYING_GAP_SIDE
#undef MECH_LYING_GAP_FRONT
