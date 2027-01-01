// The shared box sprites show a flashing error over this box while it's closed, though its label is in there.
// Its label has a file of its own instead, which has no error picture to fall back on.
/obj/item/storage/box/visual/grenade/antigas
	closed_overlay = null

/obj/item/storage/box/visual/grenade/antigas/update_overlays()
	. = ..()
	if(!deployed)
		. += mutable_appearance('ntf_modular/icons/obj/items/storage/antigas_box_label.dmi', "label")
