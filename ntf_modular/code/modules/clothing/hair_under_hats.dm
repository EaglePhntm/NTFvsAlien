/*
 * Hair goes under hats. Whatever part of a haircut lies above the lower edge of the hat is cut away, and the rest
 * comes out from under it. The edge is read from the hat's own worn sprite, so new hats need nothing extra.
 */

/// The lowest row that still counts as part of a hat, from the bottom of the sprite. Below it are chin straps and scarves.
#define HAT_LOWEST_ROW 11
/// A hat has to reach this row over the middle of the head, or it's a flower or a headband. A row less is enough for one with a brim.
#define SCALP_ROW 30
#define BRIM_WIDTH 11
#define SOLID_ALPHA 100

/// Shapes of the hair that may show, by worn sprite. FALSE for things that sit in the hair instead of on it.
GLOBAL_LIST_EMPTY(hair_under_hat_masks)

/obj/item/clothing/head
	/// TRUE for things that sit on top of the hair, like ears and little caps.
	var/sits_on_hair = FALSE

/obj/item/clothing/head/nursehat
	sits_on_hair = TRUE

/obj/item/clothing/head/kitty
	sits_on_hair = TRUE

/// The part of any haircut that shows under this hat: an icon with four directions, or null to leave the hair alone.
/obj/item/clothing/head/proc/get_hair_mask(species_type)
	if(sits_on_hair || inv_hide_flags & (HIDEALLHAIR|HIDETOPHAIR|HIDE_EXCESS_HAIR))
		return null
	if(worn_x_dimension != 32 || worn_y_dimension != 32)
		return null
	var/hat_file = get_worn_icon_file(species_type, slot_head_str, 'icons/mob/clothing/headwear/head_0.dmi')
	var/hat_state = get_species_worn_icon_state(species_type, slot_head_str, hat_file, get_worn_icon_state(slot_head_str))
	var/key = "[hat_file]|[hat_state]"
	if(isnull(GLOB.hair_under_hat_masks[key]))
		GLOB.hair_under_hat_masks[key] = make_hair_mask(hat_file, hat_state) || FALSE
	return GLOB.hair_under_hat_masks[key] || null

/proc/make_hair_mask(hat_file, hat_state)
	if(!(hat_state in icon_states(hat_file)))
		return null
	var/icon/mask = new
	for(var/direction in GLOB.cardinals)
		var/icon/hat = icon(hat_file, hat_state, direction, 1)
		var/list/edges = new(32) // The lowest row of the hat in every column.
		var/first_column
		var/last_column
		var/tall_columns = 0
		var/low_columns = 0
		for(var/column in 1 to 32)
			var/row = 32
			while(row >= HAT_LOWEST_ROW && !is_solid_pixel(hat, column, row))
				row--
			if(row < HAT_LOWEST_ROW)
				continue
			var/top = row
			while(row > HAT_LOWEST_ROW && is_solid_pixel(hat, column, row - 1))
				row--
			edges[column] = row
			first_column ||= column
			last_column = column
			if(ISINRANGE(column, 14, 19))
				if(top >= SCALP_ROW)
					tall_columns++
				if(top >= SCALP_ROW - 1 && top - row >= 2)
					low_columns++
		var/has_brim = last_column - first_column + 1 >= BRIM_WIDTH
		if(direction == SOUTH && tall_columns < 4 && (low_columns < 4 || !has_brim))
			return null
		var/icon/visible = icon('icons/mob/human_face.dmi', "bald_s", SOUTH, 1)
		var/edge = first_column ? edges[first_column] : 33
		for(var/column in 1 to 32) // Columns beside the hat go by its nearest edge.
			edge = edges[column] || edge
			if(edge > 1)
				visible.DrawBox("#ffffff", column, 1, column, edge - 1)
		mask.Insert(visible, "", direction)
	return mask

/proc/is_solid_pixel(icon/picture, column, row)
	var/pixel = picture.GetPixel(column, row)
	if(!pixel)
		return FALSE
	return length(pixel) < 9 || hex2num(copytext(pixel, 8, 10)) >= SOLID_ALPHA

/// Cuts away the hair that would stick out of the hat they wear.
/mob/living/carbon/human/proc/tuck_hair_under_hat(mutable_appearance/hair)
	var/obj/item/clothing/head/hat = head
	if(!istype(hat))
		return
	var/icon/mask = hat.get_hair_mask(species.name)
	if(!mask)
		return
	var/image/shape = image(mask)
	shape.render_target = "*under_hat[REF(src)]"
	hair.overlays += shape
	hair.filters += filter(arglist(alpha_mask_filter(0, 0, null, "*under_hat[REF(src)]")))

#undef HAT_LOWEST_ROW
#undef SCALP_ROW
#undef BRIM_WIDTH
#undef SOLID_ALPHA
