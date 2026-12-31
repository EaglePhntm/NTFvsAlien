/*
 * The cargo hold built into every chassis. It works like any bag: someone outside drags the exosuit (or a
 * loose chassis) onto themselves to open it. It takes MECH_CARGO_HOLD_SLOTS things of any size: mech parts,
 * rocket tubes, deployables. It has no lock. The cargo goes with the chassis when it's unbolted, and spills
 * if the exosuit is destroyed.
 */

/datum/storage/mech_cargo_hold
	storage_slots = MECH_CARGO_HOLD_SLOTS
	max_w_class = WEIGHT_CLASS_GIGANTIC
	max_storage_space = MECH_CARGO_HOLD_SLOTS * WEIGHT_CLASS_GIGANTIC
	allow_drawing_method = FALSE

/datum/storage/mech_cargo_hold/New(atom/parent)
	. = ..()
	set_holdable(cant_hold_list = list(/obj/item/mech_part/chassis))

/// What's in a chassis's hold. Kept apart from the chassis's own contents, which are its components.
/obj/item/mech_cargo_hold
	name = "exosuit cargo hold"
	icon = 'ntf_modular/icons/mecha/modular/mech_parts.dmi'
	icon_state = "backbone"
	w_class = WEIGHT_CLASS_GIGANTIC // So bags fit in it.

/obj/item/mech_cargo_hold/Initialize(mapload)
	. = ..()
	create_storage(/datum/storage/mech_cargo_hold)

/obj/item/mech_cargo_hold/Destroy()
	empty_hold(get_turf(src))
	return ..()

/obj/item/mech_cargo_hold/proc/empty_hold(turf/where)
	if(!where)
		return
	for(var/obj/item/stowed in contents)
		storage_datum.remove_from_storage(stowed, where, null, TRUE, TRUE)

/// Opens it for `user`, who's next to `where`: the exosuit or loose chassis it's in.
/obj/item/mech_cargo_hold/proc/open_for(mob/living/carbon/human/user, atom/where)
	if(istype(user) && !user.lying_angle && user.modular_mech_can_reach(where))
		storage_datum.open(user)

/// Closes it for anyone who's no longer next to it.
/obj/item/mech_cargo_hold/proc/close_out_of_reach()
	for(var/mob/viewer as anything in storage_datum.content_watchers.Copy())
		if(!viewer.CanReach(src))
			storage_datum.close(viewer)

/obj/item/mech_part/chassis
	var/obj/item/mech_cargo_hold/hold

/obj/item/mech_part/chassis/Initialize(mapload)
	. = ..()
	hold = new(src)

/obj/item/mech_part/chassis/Destroy()
	QDEL_NULL(hold)
	return ..()

/obj/item/mech_part/chassis/examine(mob/user)
	. = ..()
	if(hold)
		. += span_notice("Drag it onto yourself to open its cargo hold.")

/obj/item/mech_part/chassis/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	if(over != usr || !isturf(loc) || !hold)
		return ..()
	INVOKE_ASYNC(hold, TYPE_PROC_REF(/obj/item/mech_cargo_hold, open_for), usr, src)

/*
 * On the exosuit.
 */

// The pilot can't reach it from inside.
/obj/vehicle/sealed/mecha/modular/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	if(over != usr || (usr in occupants) || !body?.hold)
		return ..()
	if(!is_out_of_reach(usr))
		INVOKE_ASYNC(body.hold, TYPE_PROC_REF(/obj/item/mech_cargo_hold, open_for), usr, src)

/obj/vehicle/sealed/mecha/modular/Moved(atom/old_loc, movement_dir, forced = FALSE, list/old_locs)
	. = ..()
	if(length(body?.hold?.storage_datum?.content_watchers))
		body.hold.close_out_of_reach()

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	if(body?.hold)
		. += span_notice("Drag it onto yourself to open its cargo hold.")

// Before the chassis goes into the wreck.
/obj/vehicle/sealed/mecha/modular/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	body?.hold?.empty_hold(drop_location())
	return ..()
