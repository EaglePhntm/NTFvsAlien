//CONTAINS: Evidence bags and fingerprint cards

/obj/item/evidencebag
	name = "evidence bag"
	desc = "An empty evidence bag."
	icon = 'icons/obj/items/storage/misc.dmi'
	icon_state = "evidenceobj"
	worn_icon_state = ""
	w_class = WEIGHT_CLASS_SMALL
	var/obj/item/stored_item = null

/obj/item/evidencebag/MouseDrop(obj/item/evidence)
	if(!ishuman(usr) || !usr.is_holding(src) || usr.incapacitated())
		return
	bag_evidence(evidence, usr)

/// Clicking something with the bag puts it inside. Doesn't leave any fingerprints on it.
/obj/item/evidencebag/preattack(atom/target, mob/user, params)
	if(!isitem(target) || istype(target, /obj/item/storage) || istype(target, /obj/item/evidencebag))
		return ..()
	bag_evidence(target, user)
	return TRUE

/// Puts something in the bag, off the floor, out of someone's hands or out of storage.
/obj/item/evidencebag/proc/bag_evidence(obj/item/evidence, mob/living/user)
	if(!istype(evidence) || evidence == src || evidence.anchored)
		return FALSE
	if(istype(evidence, /obj/item/evidencebag))
		to_chat(user, span_notice("You find putting an evidence bag in another evidence bag to be slightly absurd."))
		return FALSE
	if(stored_item)
		to_chat(user, span_notice("[src] already has something inside it."))
		return FALSE
	if(evidence.w_class > WEIGHT_CLASS_NORMAL || length(evidence.contents) && istype(evidence, /obj/item/storage))
		to_chat(user, span_notice("[evidence] won't fit in [src]."))
		return FALSE
	if(evidence.item_flags & IN_STORAGE)
		if(!evidence.Adjacent(user) || !evidence.loc.storage_datum?.remove_from_storage(evidence, get_turf(user), user))
			return FALSE
	else if(evidence.loc == user)
		if(!user.temporarilyRemoveItemFromInventory(evidence))
			return FALSE
	else if(!isturf(evidence.loc) || !user.Adjacent(evidence))
		return FALSE

	user.visible_message(span_notice("[user] puts [evidence] into [src]."), span_notice("You put [evidence] inside [src]."), "You hear a rustle as someone puts something into a plastic bag.")
	playsound(src, 'ntf_modular/sound/items/evidence_bag/evidence_bag_zip.ogg', 50, TRUE, SHORT_SOUND_RANGE)
	stored_item = evidence
	evidence.forceMove(src)
	w_class = max(evidence.w_class, WEIGHT_CLASS_SMALL)
	icon_state = "evidence"
	desc = "An evidence bag containing [evidence]."
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/item/evidencebag/update_overlays()
	. = ..()
	if(!stored_item)
		return
	var/mutable_appearance/contents_overlay = new(stored_item)
	contents_overlay.pixel_x = 0
	contents_overlay.pixel_y = 0
	contents_overlay.layer = FLOAT_LAYER
	contents_overlay.plane = FLOAT_PLANE
	. += contents_overlay
	. += "evidence"

/// Keeps the bag from looking full after its contents left some other way.
/obj/item/evidencebag/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != stored_item)
		return
	stored_item = null
	w_class = initial(w_class)
	icon_state = initial(icon_state)
	desc = initial(desc)
	update_appearance(UPDATE_OVERLAYS)

/obj/item/evidencebag/attack_self(mob/user)
	. = ..()
	if(!stored_item)
		to_chat(user, span_notice("[src] is empty."))
		return
	var/obj/item/evidence = stored_item
	playsound(src, 'ntf_modular/sound/items/evidence_bag/evidence_bag_unzip.ogg', 50, TRUE, SHORT_SOUND_RANGE)
	user.visible_message(span_notice("[user] takes [evidence] out of [src]."), span_notice("You take [evidence] out of [src]."), "You hear someone rustle around in a plastic bag, and remove something.")
	user.put_in_hands(evidence)

/obj/item/evidencebag/examine(mob/user)
	. = ..()
	if(stored_item)
		. += stored_item.examine(user)

/obj/item/storage/box/evidence
	name = "evidence bag box"
	desc = "A box claiming to contain evidence bags."
	spawn_type = /obj/item/evidencebag
	spawn_number = 6

/obj/item/f_card
	name = "finger print card"
	desc = "Used to take fingerprints."
	icon = 'icons/obj/items/card.dmi'
	icon_state = "fingerprint0"
	var/amount = 10
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/items/civilian_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/items/civilian_right.dmi',
	)
	worn_icon_state = "paper"
	throwforce = 1
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	throw_range = 5


/obj/item/fcardholder
	name = "fingerprint card case"
	desc = "Apply finger print card."
	icon = 'icons/obj/items/items.dmi'
	icon_state = "fcardholder0"
	worn_icon_list = list(
		slot_l_hand_str = 'icons/mob/inhands/items/civilian_left.dmi',
		slot_r_hand_str = 'icons/mob/inhands/items/civilian_right.dmi',
	)
	worn_icon_state = "clipboard"
