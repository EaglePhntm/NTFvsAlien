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

/obj/machinery/drying_rack/proc/hang(obj/item/reagent_containers/food/snacks/thing)
	drying[thing] = 0
	start_processing()
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/drying_rack/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(istype(I, /obj/item/storage/bag/plants) || istype(I, /obj/item/storage/kitchen_tray))
		var/added = 0
		for(var/obj/item/reagent_containers/food/snacks/thing in I)
			if(!thing.dry_result || length(drying) >= max_items || !I.storage_datum.remove_from_storage(thing, src, user))
				continue
			hang(thing)
			added++
		balloon_alert(user, "[added] item\s hung up")
		return TRUE
	var/obj/item/reagent_containers/food/snacks/food = I
	if(!istype(food))
		return ..()
	if(!food.dry_result)
		balloon_alert(user, "can't be dried!")
		return TRUE
	if(length(drying) >= max_items)
		balloon_alert(user, "full!")
		return TRUE
	if(user.transferItemToLoc(food, src))
		hang(food)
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
	for(var/obj/item/reagent_containers/food/snacks/thing AS in drying)
		drying[thing] += 2 SECONDS
		if(drying[thing] < drying_time)
			continue
		var/obj/item/dried = new thing.dry_result(drop_location())
		thing.become_cooked(dried)
		dried.pixel_x = rand(-8, 8)
		dried.pixel_y = rand(-8, 8)
		qdel(thing)
		finished++
	if(finished)
		balloon_alert_to_viewers("finished drying")

/datum/crafting_recipe/drying_rack
	name = "Drying Rack"
	result = /obj/machinery/drying_rack
	reqs = list(/obj/item/stack/sheet/wood = 10)
	time = 3 SECONDS
	category = CAT_STRUCTURE
	skill_req = 0
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND
