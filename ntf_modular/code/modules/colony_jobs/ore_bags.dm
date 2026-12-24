// Carrying ore. A mining satchel picks up the ore you walk over, and empties into an ore box or onto an export pad.

/obj/item/storage/bag/ore
	name = "mining satchel"
	desc = "Holds a lot of ore, and scoops up any you walk over while you're carrying it."

/obj/item/storage/bag/ore/examine(mob/user)
	. = ..()
	. += span_notice("Use it on an ore box or an export pad to empty it there.")

/obj/item/storage/bag/ore/equipped(mob/user, slot)
	. = ..()
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(scoop_ore), override = TRUE)

/obj/item/storage/bag/ore/dropped(mob/user)
	. = ..()
	UnregisterSignal(user, COMSIG_MOVABLE_MOVED)

/// Puts the ore under the carrier in the satchel, or in the ore box they're dragging.
/obj/item/storage/bag/ore/proc/scoop_ore(mob/living/source)
	SIGNAL_HANDLER
	if(!isturf(source.loc) || source.incapacitated())
		return
	var/obj/structure/ore_box/box = source.pulling
	var/scooped = FALSE
	for(var/obj/item/ore/ore in source.loc)
		if(istype(box))
			ore.forceMove(box)
			scooped = TRUE
		else if(storage_datum.can_be_inserted(ore, source, FALSE))
			INVOKE_ASYNC(storage_datum, TYPE_PROC_REF(/datum/storage, handle_item_insertion), ore, TRUE, source)
			scooped = TRUE
	if(scooped)
		playsound(source, SFX_RUSTLE, 20, TRUE)

/// Moves everything in the satchel somewhere else. Returns how much there was.
/obj/item/storage/bag/ore/proc/empty_into(atom/destination, mob/user)
	. = 0
	for(var/obj/item/ore/ore in contents)
		storage_datum.remove_from_storage(ore, destination, user, TRUE, TRUE)
		.++

/obj/structure/ore_box
	desc = "A heavy box for hauling ore. Drag it onto an export pad to sell what's inside."

/obj/structure/ore_box/examine(mob/user)
	. = ..()
	. += span_notice("It holds [length(contents)] piece\s of ore. Use it with an empty hand to tip them out.")

/obj/structure/ore_box/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/ore))
		if(user.transferItemToLoc(I, src))
			balloon_alert(user, "added")
		return TRUE
	if(istype(I, /obj/item/storage/bag/ore))
		var/obj/item/storage/bag/ore/satchel = I
		balloon_alert(user, satchel.empty_into(src, user) ? "emptied" : "nothing in it")
		return TRUE
	return ..()

/obj/structure/ore_box/attack_hand(mob/living/user)
	. = ..()
	if(. || !length(contents) || user.do_actions || !do_after(user, 2 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return
	dump_ore()
	return TRUE

/obj/structure/ore_box/proc/dump_ore()
	for(var/obj/item/ore/ore in src)
		ore.forceMove(drop_location())

/obj/structure/ore_box/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	dump_ore()
	return ..()

/obj/machinery/exportpad/attackby(obj/item/I, mob/user, params)
	var/obj/item/storage/bag/ore/satchel = I
	if(istype(satchel) && length(satchel.contents))
		satchel.empty_into(get_turf(src), user)
		balloon_alert(user, "emptied onto the pad")
		return TRUE
	return ..()

// ---- Getting them ----

/datum/crafting_recipe/ore_satchel
	name = "Mining Satchel"
	result = /obj/item/storage/bag/ore
	time = 4 SECONDS
	reqs = list(/obj/item/stack/sheet/cloth = 4)
	category = CAT_MISC

/datum/crafting_recipe/ore_box
	name = "Ore Box"
	result = /obj/structure/ore_box
	time = 5 SECONDS
	reqs = list(/obj/item/stack/sheet/wood = 6)
	category = CAT_STRUCTURE

/datum/supply_packs/engineering/mining_kit
	name = "Mining kit"
	contains = list(
		/obj/item/tool/pickaxe,
		/obj/item/tool/pickaxe,
		/obj/item/storage/bag/ore,
		/obj/item/storage/bag/ore,
		/obj/item/flashlight/lantern,
		/obj/item/flashlight/lantern,
		/obj/structure/ore_box,
	)
	cost = 60

/datum/outfit/job/survivor/miner
	l_hand = /obj/item/tool/pickaxe
	r_hand = /obj/item/weapon/twohanded/sledgehammer
	belt = /obj/item/storage/bag/ore
