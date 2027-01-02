// Broken equipment has its own picture
/obj/structure/realspace/part/proc/update_equipment_state()
	icon_state = broken ? "[initial(icon_state)]_broken" : initial(icon_state)

/obj/structure/realspace/part/battery/update_icon_state()
	. = ..()
	if(broken)
		icon_state = "battery_broken"
	else
		icon_state = cell ? "battery" : "battery_empty"

/obj/structure/realspace/part/alternator/update_icon_state()
	. = ..()
	update_equipment_state()

/obj/structure/realspace/part/stowage/update_icon_state()
	. = ..()
	update_equipment_state()

/obj/structure/realspace/part/welding_rig/update_icon_state()
	. = ..()
	update_equipment_state()

/obj/structure/realspace/part/smoke_launcher/update_icon_state()
	. = ..()
	update_equipment_state()

/// Holds a power cell which starts the engine and runs the lights and cameras
/obj/structure/realspace/part/battery
	name = "vehicle battery"
	desc = "A holder for a power cell, wired up to the vehicle."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "battery"
	damaged_icon = null
	max_integrity = 100
	integrity_failure = 30
	rebuild_amount = 2
	layer = ABOVE_OBJ_LAYER
	pixel_x = -8
	pixel_y = 7
	var/obj/item/cell/cell

/obj/structure/realspace/part/battery/Destroy()
	QDEL_NULL(cell)
	return ..()

/obj/structure/realspace/part/battery/examine(mob/user)
	. = ..()
	. += span_notice("[cell ? "The cell in it is at [round(cell.percent())]%. A screwdriver gets it out." : "It has no cell in it."]")

/obj/structure/realspace/part/battery/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/cell))
		return ..()
	if(cell)
		balloon_alert(user, "already has a cell")
		return TRUE
	if(!user.transferItemToLoc(I, src))
		return TRUE
	cell = I
	update_appearance()
	balloon_alert(user, "cell connected")
	playsound(src, 'sound/machines/click.ogg', 25, TRUE)
	vehicle?.systems_changed()
	return TRUE

/obj/structure/realspace/part/battery/screwdriver_act(mob/living/user, obj/item/I)
	if(!cell)
		return FALSE
	cell.update_appearance()
	user.put_in_hands(cell)
	cell = null
	update_appearance()
	balloon_alert(user, "cell removed")
	vehicle?.systems_changed()
	return TRUE

/// Charges the battery while the engine runs
/obj/structure/realspace/part/alternator
	name = "vehicle alternator"
	desc = "Charges the battery while the engine is running."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "alternator"
	damaged_icon = null
	max_integrity = 120
	integrity_failure = 40
	rebuild_amount = 5
	layer = ABOVE_OBJ_LAYER
	pixel_x = 8
	pixel_y = 7

/// Rows of the map further south are drawn over the ones before them, and that includes how dark they are. Without the
/// layer the half of a beam which is south of its lamp is hidden in any area with ordinary lighting.
/atom/movable/lighting_mask/conical/headlight
	layer = LIGHTING_MASK_LAYER + TOPDOWN_LAYER

/// Lights up what's ahead
/obj/structure/realspace/part/headlight
	name = "vehicle headlight"
	desc = "A bright lamp behind thick glass."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "headlight"
	damaged_icon = null
	outside = TRUE
	layer = REALSPACE_WALL_LAYER + 0.005
	max_integrity = 60
	integrity_failure = 20
	rebuild_amount = 2
	light_system = HYBRID_LIGHT
	light_mask_type = /atom/movable/lighting_mask/conical/headlight
	light_color = "#fff2d0"
	var/lit = FALSE

/obj/structure/realspace/part/headlight/proc/set_lit(new_lit)
	if(lit == new_lit)
		return
	lit = new_lit
	set_light(lit ? 9 : 0, lit ? 6 : 0)

/obj/structure/realspace/part/headlight/unmount(turf/destination)
	set_lit(FALSE)
	. = ..()
	setDir(dir)

/obj/structure/realspace/part/headlight/update_icon_state()
	. = ..()
	update_equipment_state()

/// The beam has to be told to turn as well, or it keeps pointing the way it did when it was switched on
/obj/structure/realspace/part/headlight/setDir(newdir)
	. = ..()
	place_on_edge(vehicle ? 12 : 0)
	for(var/datum/dynamic_light_source/beam AS in hybrid_light_sources)
		beam.our_mask.rotate_mask_on_holder_turn(dir)

/// The lamps are already part of the picture of the vehicle
/obj/structure/realspace/part/headlight/built_in
	built_in = TRUE

/obj/structure/realspace/part/headlight/built_in/update_icon(updates)
	. = ..()
	icon = vehicle ? null : initial(icon)

/// Puts up smoke that hides people in it
/obj/structure/realspace/part/smoke_launcher
	name = "smoke launcher"
	desc = "Launches smoke all around the vehicle. It's loaded with smoke grenades."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "smoke_launcher"
	damaged_icon = null
	max_integrity = 100
	integrity_failure = 40
	rebuild_amount = 5
	layer = ABOVE_OBJ_LAYER
	pixel_x = 10
	pixel_y = -8
	var/charges = 3
	var/max_charges = 3
	COOLDOWN_DECLARE(launch_cooldown)

/obj/structure/realspace/part/smoke_launcher/examine(mob/user)
	. = ..()
	. += span_notice("It has [charges] of [max_charges] charges left.")

/obj/structure/realspace/part/smoke_launcher/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/explosive/grenade/smokebomb))
		return ..()
	if(charges >= max_charges)
		balloon_alert(user, "already full")
		return TRUE
	if(!user.temporarilyRemoveItemFromInventory(I))
		return TRUE
	qdel(I)
	charges++
	balloon_alert(user, "[charges]/[max_charges]")
	return TRUE

/obj/structure/realspace/part/smoke_launcher/proc/launch()
	if(broken || !vehicle || charges <= 0 || !COOLDOWN_FINISHED(src, launch_cooldown))
		return FALSE
	COOLDOWN_START(src, launch_cooldown, 5 SECONDS)
	charges--
	vehicle.play_hull_noise(src, 'sound/effects/smoke_bomb.ogg', 40)
	var/datum/effect_system/smoke_spread/tactical/smoke = new
	smoke.set_up(max(vehicle.length, vehicle.width) + 2, loc, 9)
	smoke.start()
	return TRUE

/// Somewhere to put things
/obj/structure/realspace/part/stowage
	name = "stowage bin"
	desc = "A bin bolted to the floor."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "stowage"
	layer = ABOVE_OBJ_LAYER
	pixel_x = -4
	pixel_y = -8
	damaged_icon = null
	rebuild_material = /obj/item/stack/sheet/metal
	rebuild_amount = 5

/obj/structure/realspace/part/stowage/Initialize(mapload)
	. = ..()
	create_storage(/datum/storage/realspace_stowage)

/obj/structure/realspace/part/stowage/unmount(turf/destination)
	var/turf/spot = destination || get_turf(src)
	for(var/obj/item/thing in contents)
		storage_datum.remove_from_storage(thing, spot)
	return ..()

/obj/structure/realspace/part/stowage/lose_support()
	for(var/obj/item/thing in contents)
		thing.forceMove(get_turf(src))
	return ..()

/datum/storage/realspace_stowage
	max_w_class = WEIGHT_CLASS_BULKY
	storage_slots = null
	max_storage_space = 40

/// A blowtorch on a hose, which burns the vehicle's own fuel
/obj/structure/realspace/part/welding_rig
	name = "vehicle welding rig"
	desc = "A blowtorch on a short hose, fed from the vehicle's fuel tank."
	icon = 'ntf_modular/icons/obj/vehicles/realspace_equipment.dmi'
	icon_state = "welding_rig"
	damaged_icon = null
	max_integrity = 100
	integrity_failure = 40
	rebuild_amount = 5
	layer = ABOVE_OBJ_LAYER
	pixel_x = -4
	pixel_y = 8
	var/obj/item/tool/weldingtool/realspace_rig/torch

/obj/structure/realspace/part/welding_rig/Initialize(mapload)
	. = ..()
	torch = new(src)
	torch.rig = src

/obj/structure/realspace/part/welding_rig/Destroy()
	QDEL_NULL(torch)
	return ..()

/obj/structure/realspace/part/welding_rig/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(broken || !vehicle)
		balloon_alert(user, "it's not working!")
		return TRUE
	if(torch.loc != src)
		balloon_alert(user, "torch is in use")
		return TRUE
	torch.fill_up()
	user.put_in_hands(torch)
	return TRUE

/obj/structure/realspace/part/welding_rig/attackby(obj/item/I, mob/user, params)
	if(I == torch)
		user.dropItemToGround(I)
		return TRUE
	return ..()

/obj/structure/realspace/part/welding_rig/unmount(turf/destination)
	torch.go_back()
	return ..()

/obj/item/tool/weldingtool/realspace_rig
	name = "hose-fed blowtorch"
	desc = "A blowtorch on a hose. It doesn't go far."
	max_fuel = 10
	var/obj/structure/realspace/part/welding_rig/rig
	var/mob/living/holder

/obj/item/tool/weldingtool/realspace_rig/Destroy()
	set_holder(null)
	if(rig?.torch == src)
		rig.torch = null
	rig = null
	return ..()

/// Draws fuel from the vehicle
/obj/item/tool/weldingtool/realspace_rig/proc/fill_up()
	for(var/obj/structure/realspace/part/fuel_tank/tank AS in rig?.vehicle?.get_pieces(/obj/structure/realspace/part/fuel_tank))
		var/amount = min(max_fuel - get_fuel(), tank.reagents.total_volume)
		if(amount <= 0)
			continue
		tank.reagents.remove_reagent(/datum/reagent/fuel, amount)
		reagents.add_reagent(/datum/reagent/fuel, amount)

/obj/item/tool/weldingtool/realspace_rig/use(used = 0)
	fill_up()
	return ..()

/obj/item/tool/weldingtool/realspace_rig/proc/set_holder(mob/living/new_holder)
	if(holder == new_holder)
		return
	if(holder)
		UnregisterSignal(holder, COMSIG_MOVABLE_MOVED)
	holder = new_holder
	if(holder)
		RegisterSignal(holder, COMSIG_MOVABLE_MOVED, PROC_REF(check_hose))

/obj/item/tool/weldingtool/realspace_rig/equipped(mob/user, slot)
	. = ..()
	set_holder(user)

/obj/item/tool/weldingtool/realspace_rig/dropped(mob/user)
	. = ..()
	set_holder(null)
	if(!QDELETED(src))
		addtimer(CALLBACK(src, PROC_REF(go_back)), 1)

/obj/item/tool/weldingtool/realspace_rig/proc/check_hose()
	SIGNAL_HANDLER
	if(rig && holder && get_dist(rig, holder) > 2)
		holder.balloon_alert(holder, "the hose pulls tight!")
		holder.dropItemToGround(src)

/// Winds the hose back up
/obj/item/tool/weldingtool/realspace_rig/proc/go_back()
	if(QDELETED(src) || (holder && loc == holder && get_dist(rig, holder) <= 2 && rig?.vehicle))
		return
	if(QDELETED(rig))
		qdel(src)
		return
	if(welding)
		toggle()
	if(holder)
		holder.temporarilyRemoveItemFromInventory(src, TRUE)
		set_holder(null)
	forceMove(rig)
