// The rest of tgstation's kitchen equipment (https://github.com/tgstation/tgstation), commit c945d4c9f27.

// ---- Monkey recycler ----

/obj/machinery/monkey_recycler
	parent_type = /obj/machinery/kitchen_machine
	name = "monkey recycler"
	desc = "A machine used for recycling dead monkeys into monkey cubes."
	icon = 'ntf_modular/icons/obj/machines/monkey_recycler.dmi'
	icon_state = "grinder"
	/// Monkeys worth of meat inside
	var/stored_matter = 0
	/// Cubes for every monkey
	var/cube_production = 0.4

/obj/machinery/monkey_recycler/update_overlays()
	. = ..()
	. += "grinder_monkey"

/obj/machinery/monkey_recycler/Initialize(mapload)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/monkey_recycler/examine(mob/user)
	. = ..()
	. += span_notice("It makes <b>[cube_production]</b> cubes for every monkey, and has enough for [stored_matter] right now. Drag or push a dead monkey into it.")

/obj/machinery/monkey_recycler/MouseDrop_T(atom/movable/dropping, mob/living/user)
	. = ..()
	if(isliving(dropping) && isliving(user) && user.Adjacent(src) && dropping.Adjacent(src))
		stuff_monkey_in(dropping, user)

/obj/machinery/monkey_recycler/attackby(obj/item/I, mob/user, params)
	var/obj/item/grab/grab = I
	if(istype(grab) && isliving(grab.grabbed_thing))
		stuff_monkey_in(grab.grabbed_thing, user)
		return TRUE
	return ..()

/obj/machinery/monkey_recycler/proc/stuff_monkey_in(mob/living/target, mob/living/user)
	if(!ismonkey(target) || target.client)
		balloon_alert(user, "monkeys only!")
		return
	if(!has_power())
		balloon_alert(user, "no power!")
		return
	if(target.stat == CONSCIOUS)
		balloon_alert(user, "it's struggling!")
		return
	if(target.buckled)
		balloon_alert(user, "it's attached to something!")
		return
	user.visible_message(span_danger("[user] stuffs [target] into [src]!"), span_notice("You stuff [target] into the machine."))
	qdel(target)
	playsound(src, 'sound/machines/juicer.ogg', 50, TRUE)
	use_power(active_power_usage)
	stored_matter = round(stored_matter + cube_production, 0.1)
	balloon_alert_to_viewers("[stored_matter] monkeys stored")

/obj/machinery/monkey_recycler/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(stored_matter < 1)
		balloon_alert(user, "needs more monkeys!")
		return
	playsound(src, 'sound/machines/hiss.ogg', 50, TRUE)
	while(stored_matter >= 1)
		stored_matter--
		new /obj/item/food/monkeycube(drop_location())
	return TRUE

// ---- More ways to dry things ----

/// Does what the rack does, but quicker, and it needs power
/obj/machinery/drying_rack/dehydrator
	name = "dehydrator"
	desc = "A machine that dries food, leaves and hides in no time. It hums."
	icon = 'icons/obj/machines/vending.dmi'
	icon_state = "smartfridge"
	use_power = IDLE_POWER_USE
	max_items = 40
	drying_time = 15 SECONDS

/obj/machinery/drying_rack/dehydrator/update_icon_state()
	. = ..()
	icon_state = has_power() ? "smartfridge" : "smartfridge-off"

/obj/machinery/drying_rack/dehydrator/update_overlays()
	. = ..()
	. -= "drying-rack-filled"

/obj/machinery/drying_rack/dehydrator/process()
	if(!has_power())
		return
	return ..()

// ---- Fridges ----

/obj/machinery/smartfridge/food
	name = "\improper Food SmartFridge"
	desc = "A refrigerated storage unit for food."

/obj/machinery/smartfridge/food/accept_check(obj/item/O)
	return istype(O, /obj/item/reagent_containers/food/snacks) || istype(O, /obj/item/reagent_containers/food/condiment) || istype(O, /obj/item/reagent_containers/cup/bowl)

/obj/machinery/smartfridge/food/nopower
	use_power = NO_POWER_USE

/obj/machinery/smartfridge/disks
	name = "disk compartmentalizer"
	desc = "A machine capable of storing a variety of disks. Denoted by most as the DSU (disk storage unit)."

/obj/machinery/smartfridge/disks/accept_check(obj/item/O)
	return istype(O, /obj/item/disk)

// ---- Food cart ----

/obj/machinery/food_cart
	parent_type = /obj/machinery/kitchen_machine
	name = "food cart"
	desc = "A compact unpackable mobile cooking stand. Wow! When unpacked, it reminds you of those greasy gamer setups some people on NTNet have."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "foodcart"
	anchored = FALSE
	use_power = NO_POWER_USE
	/// Is the stand set up?
	var/unpacked = FALSE
	/// Everything folded up in it, thing = where it goes relative to the cart
	var/list/packed_things

/obj/machinery/food_cart/Initialize(mapload)
	. = ..()
	packed_things = list(
		new /obj/structure/table/reinforced/food_cart(src) = list(1, 0),
		new /obj/machinery/smartfridge/food/nopower(src) = list(-1, 0),
		new /obj/machinery/griddle/nopower(src) = list(2, 0),
		new /obj/effect/food_cart_stand(src) = list(0, 0),
	)
	for(var/atom/movable/thing AS in packed_things)
		RegisterSignal(thing, COMSIG_QDELETING, PROC_REF(lost_part))

/obj/machinery/food_cart/Destroy()
	for(var/atom/movable/thing AS in packed_things)
		UnregisterSignal(thing, list(COMSIG_QDELETING, COMSIG_MOVABLE_MOVED))
		qdel(thing)
	packed_things = null
	return ..()

/obj/machinery/food_cart/examine(mob/user)
	. = ..()
	. += span_notice("Click it with an empty hand to [unpacked ? "pack it up" : "set it up"]. It needs a free row, one tile to the left and two to the right.")

/obj/machinery/food_cart/wrench_act(mob/living/user, obj/item/tool)
	if(unpacked)
		balloon_alert(user, "pack it up first!")
		return TRUE
	return ..()

/obj/machinery/food_cart/proc/lost_part(datum/source)
	SIGNAL_HANDLER
	packed_things -= source

/obj/machinery/food_cart/proc/part_moved(atom/movable/source)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_QDELETING, COMSIG_MOVABLE_MOVED))
	packed_things -= source

/obj/machinery/food_cart/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!unpacked && !has_room())
		balloon_alert(user, "not enough room!")
		return
	balloon_alert(user, unpacked ? "packing up..." : "setting up...")
	if(!do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD))
		return
	if(unpacked)
		pack_up()
	else if(has_room())
		unpack()
	return TRUE

/obj/machinery/food_cart/proc/has_room()
	for(var/thing in packed_things)
		var/list/offset = packed_things[thing]
		if(!offset[1])
			continue
		var/turf/spot = locate(x + offset[1], y + offset[2], z)
		if(!isopenturf(spot) || spot.density)
			return FALSE
		for(var/atom/movable/blocker in spot)
			if(blocker.density)
				return FALSE
	return TRUE

/obj/machinery/food_cart/proc/unpack()
	if(unpacked)
		return
	unpacked = TRUE
	setAnchored(TRUE)
	for(var/atom/movable/thing AS in packed_things)
		var/list/offset = packed_things[thing]
		thing.forceMove(locate(x + offset[1], y + offset[2], z))
		RegisterSignal(thing, COMSIG_MOVABLE_MOVED, PROC_REF(part_moved))
	visible_message(span_notice("[src] expands into a full stand."))

/obj/machinery/food_cart/proc/pack_up()
	if(!unpacked)
		return
	unpacked = FALSE
	for(var/atom/movable/thing AS in packed_things)
		UnregisterSignal(thing, COMSIG_MOVABLE_MOVED)
		thing.forceMove(src)
	setAnchored(FALSE)
	visible_message(span_notice("[src] retracts all of its unpacked components."))

/// Starts out folded up in the cart, where there is nothing to connect to
/obj/structure/table/reinforced/food_cart
	smoothing_flags = NONE

/obj/effect/food_cart_stand
	name = "food cart tent"
	desc = "Something to battle the sun, for there are no breaks for the burger flippers."
	icon = 'ntf_modular/icons/obj/food_cart_tent.dmi'
	icon_state = "stand"
	layer = ABOVE_MOB_LAYER
	pixel_x = -32
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE

// ---- A microwave that brings its own power ----

/obj/machinery/microwave/engineering
	name = "wireless microwave oven"
	desc = "For the hard-working engineer who's tired of finding a socket on a break. Runs on its own cell."
	use_power = NO_POWER_USE

/obj/machinery/microwave/engineering/power_change()
	machine_stat &= ~NOPOWER
