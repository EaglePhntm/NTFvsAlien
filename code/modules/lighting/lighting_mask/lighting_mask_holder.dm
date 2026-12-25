///Holder for lighting mask, this is done for ensuing correct render as a viscontents
/obj/effect/lighting_mask_holder
	name = ""
	anchored = TRUE
	appearance_flags = NONE	//Removes TILE_BOUND meaning that the lighting mask will be visible even if the source turf is not.
	glide_size = INFINITY //prevent shadow jitter
	///The movable mask this holder is holding in its vis contents
	var/atom/movable/lighting_mask/held_mask

/obj/effect/lighting_mask_holder/proc/assign_mask(atom/movable/lighting_mask/mask)
	vis_contents += mask
	held_mask = mask
	mask.mask_holder = src
	update_mask_plane()

/// The mask is never on a turf itself, so it has to be told which level's lighting plane to draw on.
/obj/effect/lighting_mask_holder/proc/update_mask_plane()
	if(held_mask && z)
		SET_PLANE_EXPLICIT(held_mask, PLANE_TO_TRUE(held_mask.plane), src)

/obj/effect/lighting_mask_holder/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents = TRUE)
	. = ..()
	if(!same_z_layer)
		update_mask_plane()

/obj/effect/lighting_mask_holder/Destroy(force)
	vis_contents -= held_mask
	QDEL_NULL(held_mask)
	return ..()

/obj/effect/lighting_mask_holder/Moved(atom/OldLoc, Dir)
	. = ..()
	held_mask?.queue_mask_update()//held mask can be null when it is deleted
