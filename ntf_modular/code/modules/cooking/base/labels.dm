/// Asks what to write on something with the pen in hand. Returns safe text, or null if nothing should be written.
/proc/ask_for_label(mob/user, atom/thing, message, default = "", max_length = MAX_NAME_LEN)
	var/obj/item/pen = user.get_active_held_item()
	var/label = stripped_input(user, message, "Write", default, max_length)
	if(isnull(label) || QDELETED(thing) || QDELETED(pen))
		return
	if(user.get_active_held_item() != pen || !user.Adjacent(thing) || user.incapacitated())
		return
	if(is_ic_filtered(label) || NON_ASCII_CHECK(label))
		to_chat(user, span_warning("You can't write that."))
		return
	return label
