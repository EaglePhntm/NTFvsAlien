/// Dries leaves, meat and fruit. Needs no power, just patience.
/obj/machinery/drying_rack
	parent_type = /obj/machinery/kitchen_machine
	name = "drying rack"
	desc = "A wooden contraption, used to dry plant products, food and hide."
	icon = 'ntf_modular/icons/obj/machines/drying_rack.dmi'
	icon_state = "drying-rack"
	use_power = NO_POWER_USE
	/// Assoc list of food hanging here = time spent drying
	var/list/drying = list()
	/// How much fits
	var/max_items = 20
	/// How long drying takes
	var/drying_time = 40 SECONDS

/obj/machinery/drying_rack/Destroy()
	for(var/obj/item/thing in src)
		thing.forceMove(drop_location())
	return ..()

/obj/machinery/drying_rack/examine(mob/user)
	. = ..()
	if(length(drying))
		var/list/names = list()
		for(var/atom/thing AS in drying)
			names += thing.name
		. += span_notice("Hanging on it you can see [english_list(names)].")
	. += span_notice("Click it with an empty hand to take everything off.")

/obj/machinery/drying_rack/update_overlays()
	. = ..()
	if(length(drying))
		. += "drying-rack-filled"

/obj/machinery/drying_rack/proc/hang(obj/item/thing)
	drying[thing] = 0
	start_processing()
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/drying_rack/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/storage/bag/plants) || istype(I, /obj/item/storage/kitchen_tray))
		var/added = 0
		for(var/obj/item/thing in I)
			if(!thing.get_dry_result() || length(drying) >= max_items || !I.storage_datum.remove_from_storage(thing, src, user))
				continue
			hang(thing)
			added++
		balloon_alert(user, "[added] item\s hung up")
		return TRUE
	if(!I.get_dry_result())
		if(!istype(I, /obj/item/reagent_containers/food/snacks))
			return ..()
		balloon_alert(user, "can't be dried!")
		return TRUE
	if(length(drying) >= max_items)
		balloon_alert(user, "full!")
		return TRUE
	if(user.transferItemToLoc(I, src))
		hang(I)
		balloon_alert(user, "hung up")
	return TRUE

/obj/machinery/drying_rack/Exited(atom/movable/gone, direction)
	. = ..()
	drying -= gone
	if(!QDELETED(src))
		update_appearance(UPDATE_OVERLAYS)

/obj/machinery/drying_rack/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!length(contents))
		return
	for(var/obj/item/thing in src)
		thing.forceMove(drop_location())
	balloon_alert(user, "emptied")
	return TRUE

/obj/machinery/drying_rack/process()
	if(!length(drying))
		return PROCESS_KILL
	var/finished = 0
	for(var/obj/item/thing AS in drying)
		drying[thing] += 2 SECONDS
		if(drying[thing] < drying_time)
			continue
		if(istype(thing, /obj/item/stack/tile/grass))
			var/obj/item/stack/tile/grass/grass = thing
			new /obj/item/stack/tile/hay(drop_location(), grass.amount)
			qdel(grass)
			finished++
			continue
		var/result = thing.get_dry_result()
		var/obj/item/reagent_containers/food/snacks/food = thing
		if(result == thing.type)
			thing.forceMove(drop_location())
			food.become_dried()
			finished++
			continue
		var/obj/item/dried = new result(drop_location())
		if(istype(food))
			food.become_cooked(dried)
		dried.pixel_x = rand(-8, 8)
		dried.pixel_y = rand(-8, 8)
		qdel(thing)
		finished++
	if(finished)
		balloon_alert_to_viewers("finished drying")

/// What this turns into on a drying rack. Its own type means it stays what it is, but dry.
/obj/item/proc/get_dry_result()
	return

/obj/item/grown/sunflower/get_dry_result()
	return /obj/item/food/semki/healthy

/obj/item/reagent_containers/food/snacks/get_dry_result()
	return dry_result

/obj/item/reagent_containers/food/snacks/grown
	/// Has this been on a drying rack?
	var/dried = FALSE

/obj/item/reagent_containers/food/snacks/grown/get_dry_result()
	if(dried)
		return
	return dry_result || type

/obj/item/reagent_containers/food/snacks/grown/grapes
	dry_result = /obj/item/food/no_raisin/healthy

/obj/item/food/grown/sugarcane/saltcane
	dry_result = /obj/item/food/seaweedsheet/saltcane

/obj/item/reagent_containers/food/snacks/proc/become_dried()
	return

/obj/item/reagent_containers/food/snacks/grown/become_dried()
	dried = TRUE
	name = "dried [name]"
	add_atom_colour("#d4b483", FIXED_COLOR_PRIORITY)

/datum/crafting_recipe/drying_rack
	name = "Drying Rack"
	result = /obj/machinery/drying_rack
	reqs = list(/obj/item/stack/sheet/wood = 10)
	time = 3 SECONDS
	category = CAT_STRUCTURE
	skill_req = 0
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND
