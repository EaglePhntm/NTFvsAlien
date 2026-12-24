// Shared by the security, employment and medical records consoles.

/// Redraws the console for whoever pressed a button and anyone else using it.
/// Closing any other popup clears the user's interactee, which used to leave these windows stuck on their old page.
/obj/machinery/computer/proc/refresh_records_dialog(mob/user)
	if(user?.client && can_interact(user))
		user.set_interaction(src)
	ENABLE_BITFIELD(obj_flags, IN_USE)
	updateUsrDialog()

/datum/data/record
	/// How the person looked shortly after joining. Only flattened into a photo when somebody opens the record.
	var/mutable_appearance/photo_appearance

/datum/data/record/Destroy()
	photo_appearance = null
	return ..()

/// Remembers how someone looks, for their record photos.
/datum/datacore/proc/snapshot_record_photo(datum/weakref/human_ref, datum/data/record/general_record)
	var/mob/living/carbon/human/subject = human_ref?.resolve()
	if(QDELETED(subject) || QDELETED(general_record))
		return
	general_record.photo_appearance = new(subject)
	// getFlatIcon() only uses the direction it's given if this one is south. Otherwise both photos show whichever way they were facing.
	general_record.photo_appearance.dir = SOUTH

/// Sends a record's photo to the user and returns the file name to use as an img source, or null if there is none.
/// field is "photo_front" or "photo_side".
/proc/send_record_photo(mob/user, datum/data/record/record, field)
	if(!user?.client || !record)
		return null
	if(!record.fields[field] && record.photo_appearance)
		var/icon/flat = getFlatIcon(record.photo_appearance, field == "photo_side" ? WEST : SOUTH, no_anim = TRUE)
		if(flat)
			var/datum/picture/picture = new(record.fields["name"], "A record photo of [record.fields["name"]].", null, null, flat, null, 32, 32)
			record.fields[field] = new /obj/item/photo(null, picture)
	var/obj/item/photo/photo = record.fields[field]
	if(!istype(photo) || !photo.picture?.picture_image)
		return null
	// The name changes with the photo so the browser can't show somebody else's cached one.
	var/file_name = "[field]_[ckey(REF(photo))].png"
	DIRECT_OUTPUT(user, browse_rsc(photo.picture.picture_image, file_name))
	return file_name

/// The img tag for a record's photo, or a placeholder.
/proc/record_photo_html(mob/user, datum/data/record/record, field, size = 80)
	var/file_name = send_record_photo(user, record, field)
	if(!file_name)
		return "<i>No photo</i>"
	return "<img src='[file_name]' height=[size] width=[size] border=4 style='image-rendering: pixelated'>"

/// The medical, security or general record that belongs to a general record.
/proc/find_matching_record(list/records, datum/data/record/general_record)
	for(var/datum/data/record/candidate in records)
		if(candidate.fields["id"] == general_record.fields["id"] && candidate.fields["name"] == general_record.fields["name"])
			return candidate
