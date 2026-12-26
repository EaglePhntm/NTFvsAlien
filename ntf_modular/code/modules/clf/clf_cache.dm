/// The cell's one crate of extra weapons, hidden outside the first time a CLF member spawns.
GLOBAL_DATUM(clf_cache, /obj/structure/closet/crate/clf_cache)

/// The cache, hidden now if it wasn't yet. Null if the map has nowhere to put it.
/proc/get_clf_cache()
	if(GLOB.clf_cache)
		return GLOB.clf_cache
	var/turf/hiding_spot = find_quiet_ground_turf()
	if(hiding_spot)
		GLOB.clf_cache = new(hiding_spot)
	return GLOB.clf_cache

/// A random free open turf on the ground, away from bases and landing zones.
/proc/find_quiet_ground_turf(attempts = 2000)
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(ground_levels))
		return null
	for(var/i in 1 to attempts)
		var/turf/candidate = locate(rand(10, world.maxx - 10), rand(10, world.maxy - 10), ground_levels[1])
		if(is_free_job_turf(candidate))
			return candidate
	return null

/obj/structure/closet/crate/clf_cache
	name = "old crate"
	desc = "A battered crate, half buried and covered with a dirty tarp."

/obj/structure/closet/crate/clf_cache/PopulateContents()
	new /obj/item/weapon/gun/shotgun/pump/bolt(src)
	new /obj/item/weapon/gun/shotgun/pump/bolt(src)
	new /obj/item/weapon/gun/shotgun/double/sawn(src)
	new /obj/item/weapon/gun/shotgun/double/sawn(src)
	new /obj/item/weapon/gun/smg/uzi(src)
	new /obj/item/weapon/gun/smg/uzi(src)
	new /obj/item/weapon/gun/pistol/m1911(src)
	new /obj/item/weapon/gun/pistol/m1911(src)
	for(var/i in 1 to 3)
		new /obj/item/ammo_magazine/rifle/bolt(src)
		new /obj/item/ammo_magazine/rifle/bolt(src)
		new /obj/item/ammo_magazine/rifle/boltclip(src)
		new /obj/item/ammo_magazine/rifle/boltclip(src)
		new /obj/item/ammo_magazine/rifle/boltclip(src)
		new /obj/item/ammo_magazine/handful/buckshot(src)
		new /obj/item/ammo_magazine/smg/uzi(src)
		new /obj/item/ammo_magazine/smg/uzi(src)
		new /obj/item/ammo_magazine/smg/uzi(src)
		new /obj/item/ammo_magazine/pistol/m1911(src)
		new /obj/item/ammo_magazine/pistol/m1911(src)
		new /obj/item/ammo_magazine/pistol/m1911(src)
		new /obj/item/explosive/grenade/incendiary/molotov(src)
		new /obj/item/explosive/grenade/incendiary/molotov(src)
	new /obj/item/explosive/grenade/pipe_bomb(src)
	new /obj/item/explosive/grenade/pipe_bomb(src)
	new /obj/item/storage/firstaid/regular(src)

/obj/structure/closet/crate/clf_cache/Destroy()
	if(GLOB.clf_cache == src)
		GLOB.clf_cache = null
	return ..()

/obj/item/clf_map
	name = "scrap of map"
	desc = "A torn corner of a colony map with a pencil mark on it. Use it in your hand to work out where the mark is."
	icon = 'icons/obj/items/paper.dmi'
	icon_state = "paper_words"
	w_class = WEIGHT_CLASS_TINY

/obj/item/clf_map/attack_self(mob/user)
	. = ..()
	if(!HAS_TRAIT(user, TRAIT_CLF))
		to_chat(user, span_notice("The pencil mark could mean anything."))
		return
	var/obj/structure/closet/crate/clf_cache/cache = GLOB.clf_cache
	var/turf/here = get_turf(user)
	var/turf/there = get_turf(cache)
	if(!there)
		to_chat(user, span_warning("There is no cache left to find."))
		return
	if(here.z != there.z)
		to_chat(user, span_notice("The cache is on the colony, in [get_area_name(there, TRUE)]."))
		return
	var/distance = get_dist(here, there)
	if(distance <= 1)
		to_chat(user, span_notice("This is the place."))
		return
	to_chat(user, span_notice("The cache is about [distance] steps to the [dir2text(get_dir(here, there))], in [get_area_name(there, TRUE)]."))

/obj/item/radio/headset/survivor/clf
	keyslot = /obj/item/encryptionkey/clf

/obj/item/encryptionkey/clf
	name = "scratched encryption key"
	desc = "An encryption key with its label scratched off. It reaches a private channel no comms tower listens to."
	channels = list(RADIO_CHANNEL_CLF = TRUE)
	independent = TRUE

/obj/item/explosive/grenade/pipe_bomb
	name = "pipe bomb"
	desc = "A capped length of pipe with a fuse. Weaker than a real grenade."
	icon_state = "grenade_stick"
	det_time = 4 SECONDS
	light_impact_range = 2
	weak_impact_range = 3
	arm_sound = 'sound/items/welder2.ogg'
