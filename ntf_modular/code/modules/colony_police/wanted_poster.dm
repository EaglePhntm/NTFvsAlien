// Wanted posters, printed from the security records console and put up on walls.

/obj/item/contraband/poster/wanted
	name = "rolled-up wanted poster"
	desc = "Use it on a wall to put it up."
	var/wanted_name = "Unknown"
	var/reason
	var/icon/photo

/obj/item/contraband/poster/wanted/Initialize(mapload, given_serial, wanted_name, reason, icon/photo)
	. = ..(mapload, 1)
	if(wanted_name)
		src.wanted_name = wanted_name
	src.reason = reason
	src.photo = photo
	name = "rolled-up wanted poster - [src.wanted_name]"

/obj/item/contraband/poster/wanted/examine(mob/user)
	. = ..()
	. += span_notice("It says [wanted_name] is wanted[reason ? ": [reason]" : "."]")

/turf/closed/wall/place_poster(obj/item/contraband/poster/P, mob/user)
	var/obj/item/contraband/poster/wanted/poster = P
	if(!istype(poster))
		return ..()
	for(var/obj/structure/sign/other in src)
		balloon_alert(user, "no room here")
		return
	if(!do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_GENERIC) || QDELETED(poster) || !user.is_holding(poster) || (locate(/obj/structure/sign) in src))
		return
	var/obj/structure/sign/poster/wanted/placed = new(src, 1, poster.wanted_name, poster.reason, poster.photo)
	placed.add_fingerprint(user, "put up")
	playsound(src, 'sound/items/poster_being_created.ogg', 25, TRUE, MEDIUM_SOUND_RANGE)
	qdel(poster)

/obj/structure/sign/poster/wanted
	autoplace = TRUE
	var/wanted_name = "Unknown"
	var/reason
	var/icon/photo

/obj/structure/sign/poster/wanted/Initialize(mapload, serial, wanted_name, reason, icon/photo)
	. = ..(mapload, 1)
	if(wanted_name)
		src.wanted_name = wanted_name
	src.reason = reason
	src.photo = photo
	name = "wanted poster - [src.wanted_name]"
	desc = "[src.wanted_name] is wanted by the Colonial Marshals[reason ? ": [reason]" : ". Report them if you see them."]"
	icon = 'ntf_modular/icons/colony_police.dmi'
	icon_state = "wanted_poster"
	if(!photo)
		return
	var/icon/face = icon(photo, dir = SOUTH, frame = 1)
	if(face.Width() == 32 && face.Height() == 32) // A record photo. Just the head and shoulders.
		face.Crop(9, 17, 24, 32)
	else // Taken with a camera.
		face.Scale(16, 16)
	var/icon/printed = icon(icon, icon_state)
	printed.Blend(face, ICON_OVERLAY, 9, 6)
	icon = printed

/obj/structure/sign/poster/wanted/attack_hand(mob/living/user)
	. = ..()
	if(!ruined)
		return
	icon = 'icons/obj/contraband.dmi'

/obj/structure/sign/poster/wanted/roll_and_drop(turf/newloc)
	new /obj/item/contraband/poster/wanted(newloc, 1, wanted_name, reason, photo)
	qdel(src)
