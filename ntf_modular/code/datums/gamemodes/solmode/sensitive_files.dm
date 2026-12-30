/// How many safes with files a colony has.
#define SENSITIVE_FILE_COUNT 3
/// How long it takes to open one with and without the right access.
#define SAFE_OPEN_TIME (2 SECONDS)
#define SAFE_CRACK_TIME (25 SECONDS)

/// Every file that hasn't been destroyed.
GLOBAL_LIST_EMPTY_TYPED(sensitive_files, /obj/item/sensitive_file)

/// Puts locked safes with files in the colony's restricted areas. Returns how many files there are.
/proc/place_sensitive_files()
	if(length(GLOB.sensitive_files))
		return length(GLOB.sensitive_files)
	var/list/used_areas = list()
	for(var/i in 1 to SENSITIVE_FILE_COUNT)
		var/turf/spot = find_restricted_turf(used_areas) || find_restricted_turf(used_areas, any_room = TRUE)
		if(!spot)
			break
		used_areas += spot.loc
		new /obj/structure/file_safe(spot)
	if(length(GLOB.sensitive_files) < SENSITIVE_FILE_COUNT)
		log_mapping("Only [length(GLOB.sensitive_files)] of [SENSITIVE_FILE_COUNT] sensitive files found a room.")
	return length(GLOB.sensitive_files)

/// A free spot against a wall, in a room of the colony whose name says that not everybody belongs there. With any_room, every room will do.
/proc/find_restricted_turf(list/used_areas, any_room = FALSE)
	var/static/regex/restricted = regex(@"security|marshal|police|armou?ry|command|administrat|director|vault|research|laborator|\blabs?\b|archive|operations|server", "i")
	var/list/areas = list()
	for(var/area/place AS in GLOB.areas)
		if((place in used_areas) || istype(place, /area/shuttle))
			continue
		if(place.outside && place.ceiling == CEILING_NONE) // Some maps only give their rooms a ceiling, and never say that they're indoors.
			continue
		if(istype(place, /area/antag_ship) || istype(place, /area/outerlands)) // The faction bases aren't part of the colony.
			continue
		if(any_room || findtext(place.name, restricted))
			areas += place
	while(length(areas))
		var/area/place = pick_n_take(areas)
		var/list/spots = list()
		for(var/turf/open/spot in place.get_turfs_from_all_zlevels())
			if(is_ground_level(spot.z) && is_safe_spot(spot) && (!any_room || can_have_indoor_job(spot)))
				spots += spot
		if(length(spots))
			return pick(spots)
	return null

/// Whether a safe can stand here without blocking a way through: a wall on one side, and nothing in the way on the others.
/proc/is_safe_spot(turf/open/spot)
	if(isspaceturf(spot) || istype(spot, /turf/open/liquid) || is_blocked_turf(spot) || (locate(/obj/machinery/door) in spot) || (locate(/obj/structure/ladder) in spot))
		return FALSE
	var/walls = 0
	for(var/direction in GLOB.cardinals)
		var/turf/next = get_step(spot, direction)
		if(isclosedturf(next))
			walls++
		else if(!next || (locate(/obj/machinery/door) in next))
			return FALSE
	return walls == 1 || walls == 2

/obj/structure/file_safe
	name = "file safe"
	desc = "A locked safe for the colony's sensitive files."
	icon = 'icons/obj/structures/structures.dmi'
	icon_state = "safe"
	anchored = TRUE
	density = TRUE
	layer = BELOW_OBJ_LAYER
	resistance_flags = RESIST_ALL
	req_one_access = list(ACCESS_CIVILIAN_SECURITY, ACCESS_ICC_PREP)
	/// What is in it. Null once somebody took it out.
	var/obj/item/sensitive_file/file

/obj/structure/file_safe/Initialize(mapload)
	. = ..()
	if(istype(get_area(src), /area/antag_ship)) // Furniture in a faction's base. The files are the colony's.
		icon_state = "safe-open"
		return
	file = new(src)

/obj/structure/file_safe/Destroy()
	file = null
	return ..()

/obj/structure/file_safe/examine(mob/user)
	. = ..()
	if(file)
		. += span_notice("It is locked. Forcing it takes [SAFE_CRACK_TIME / (1 SECONDS)] seconds and sets off an alarm.")
	else
		. += span_notice("It is open and empty.")

/obj/structure/file_safe/attack_hand(mob/living/user)
	. = ..()
	if(. || !ishuman(user) || user.do_actions)
		return
	if(!file)
		balloon_alert(user, "empty!")
		return
	var/has_key = allowed(user)
	if(!has_key)
		user.visible_message(span_warning("[user] starts to force [src] open!"), span_notice("You start to force [src] open. An alarm goes off somewhere."))
		faction_announce("Somebody is forcing the file safe in [get_area_name(src, TRUE)].", "Colony Security", to_faction = FACTION_ICC)
		if(get_governing_faction() != FACTION_ICC)
			faction_announce("Somebody is forcing the file safe in [get_area_name(src, TRUE)].", "Colony Security", to_faction = get_governing_faction())
	if(!do_after(user, has_key ? SAFE_OPEN_TIME : SAFE_CRACK_TIME, NONE, src, has_key ? BUSY_ICON_GENERIC : BUSY_ICON_HOSTILE) || !file)
		return
	log_game("[key_name(user)] took [file] out of its safe at [AREACOORD(src)].")
	file.forceMove(get_turf(src))
	user.put_in_hands(file)
	file = null
	icon_state = "safe-open"
	playsound(src, 'sound/machines/ding.ogg', 25)

/// Something the government would rather keep to itself.
/obj/item/sensitive_file
	name = "sensitive file"
	desc = "Names, addresses and orders. It belongs in a safe, or in a fire."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "folder_red"
	w_class = WEIGHT_CLASS_SMALL
	/// The faction of whoever had it in their hands last.
	var/holder_faction

/obj/item/sensitive_file/Initialize(mapload)
	. = ..()
	GLOB.sensitive_files += src
	name = "sensitive file #[rand(100, 999)]"

/obj/item/sensitive_file/Destroy()
	GLOB.sensitive_files -= src
	return ..()

/obj/item/sensitive_file/examine(mob/user)
	. = ..()
	. += span_notice("Hold a flame to it to burn it.")

/obj/item/sensitive_file/equipped(mob/user, slot)
	. = ..()
	if(user.faction)
		holder_faction = user.get_true_faction()

/obj/item/sensitive_file/attackby(obj/item/I, mob/user, params)
	if(I.heat < 400)
		return ..()
	user.visible_message(span_warning("[user] holds [I] to [src]!"), span_notice("You hold [I] to [src]."))
	if(!do_after(user, 4 SECONDS, NONE, src, BUSY_ICON_HOSTILE) || I.heat < 400)
		return TRUE
	log_game("[key_name(user)] burned [src] at [AREACOORD(src)].")
	visible_message(span_warning("[src] burns to ash."))
	new /obj/effect/decal/cleanable/ash(get_turf(src))
	qdel(src)
	return TRUE

/// Whether a faction has it: somebody alive carries it for them, or it is off the colony.
/obj/item/sensitive_file/proc/is_held_by(faction)
	if(holder_faction != faction)
		return FALSE
	var/mob/living/carrier = get_carrier()
	if(carrier)
		return carrier.get_true_faction() == faction && carrier.stat != DEAD
	var/turf/here = get_turf(src)
	return here && !is_ground_level(here.z)

/// Whoever has it on them, in a bag or not.
/obj/item/sensitive_file/proc/get_carrier()
	var/atom/holder = loc
	while(holder && !isturf(holder))
		if(isliving(holder))
			return holder
		holder = holder.loc
	return null

/proc/count_files(faction)
	. = 0
	for(var/obj/item/sensitive_file/file AS in GLOB.sensitive_files)
		if(file.is_held_by(faction))
			.++

#undef SENSITIVE_FILE_COUNT
#undef SAFE_OPEN_TIME
#undef SAFE_CRACK_TIME
