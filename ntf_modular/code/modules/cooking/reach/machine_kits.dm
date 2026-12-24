// How people get their hands on the kitchen machines

/obj/item/circuitboard/machine/kitchen
	frame_desc = "Requires 1 Matter Bin and 1 Micro-Laser."
	req_components = list(
		/obj/item/stock_parts/matter_bin = 1,
		/obj/item/stock_parts/micro_laser = 1,
	)

/obj/item/circuitboard/machine/kitchen/oven
	name = "Circuit board (Oven)"
	build_path = /obj/machinery/oven

/obj/item/circuitboard/machine/kitchen/range
	name = "Circuit board (Range)"
	build_path = /obj/machinery/oven/range

/obj/item/circuitboard/machine/kitchen/stove
	name = "Circuit board (Stove)"
	build_path = /obj/machinery/stove

/obj/item/circuitboard/machine/kitchen/deep_fryer
	name = "Circuit board (Deep Fryer)"
	build_path = /obj/machinery/deepfryer

/obj/item/circuitboard/machine/kitchen/griddle
	name = "Circuit board (Griddle)"
	build_path = /obj/machinery/griddle

/obj/item/circuitboard/machine/kitchen/processor
	name = "Circuit board (Food Processor)"
	build_path = /obj/machinery/processor

/obj/item/circuitboard/machine/kitchen/microwave
	name = "Circuit board (Microwave)"
	build_path = /obj/machinery/microwave

/obj/item/circuitboard/machine/kitchen/grinder
	name = "Circuit board (All-In-One Grinder)"
	build_path = /obj/machinery/reagentgrinder

/obj/item/circuitboard/machine/kitchen/biogenerator
	name = "Circuit board (Biogenerator)"
	build_path = /obj/machinery/biogenerator

/obj/item/circuitboard/machine/kitchen/seed_extractor
	name = "Circuit board (Seed Extractor)"
	build_path = /obj/machinery/seed_extractor

/// A machine in a box, anybody can set it up
/obj/item/machine_kit
	name = "flat-packed machine"
	desc = "A machine, neatly folded into a box. Unfolds where you stand."
	icon = 'icons/obj/items/storage/box.dmi'
	icon_state = "box"
	w_class = WEIGHT_CLASS_BULKY
	/// What is in the box
	var/obj/machinery/machine_type

/obj/item/machine_kit/Initialize(mapload)
	. = ..()
	if(machine_type)
		name = "flat-packed [lowertext(replacetext(initial(machine_type.name), "\improper", ""))]"

/obj/item/machine_kit/examine(mob/user)
	. = ..()
	. += span_notice("<b>Use it in your hand</b> to set it up in front of you.")

/obj/item/machine_kit/attack_self(mob/user)
	. = ..()
	var/turf/target = get_step(user, user.dir)
	if(!isopenturf(target) || target.density)
		balloon_alert(user, "no room!")
		return
	for(var/obj/thing in target)
		if(thing.density)
			balloon_alert(user, "no room!")
			return
	balloon_alert(user, "setting up...")
	if(!do_after(user, 4 SECONDS, TRUE, target, BUSY_ICON_BUILD) || QDELETED(src))
		return
	for(var/obj/thing in target)
		if(thing.density)
			balloon_alert(user, "no room!")
			return
	var/obj/machinery/machine = new machine_type(target)
	playsound(target, 'sound/items/deconstruct.ogg', 50, TRUE)
	user.visible_message(span_notice("[user] sets up \a [machine]."), span_notice("You set up [machine]."))
	qdel(src)

/obj/item/machine_kit/range
	machine_type = /obj/machinery/oven/range

/obj/item/machine_kit/oven
	machine_type = /obj/machinery/oven

/obj/item/machine_kit/stove
	machine_type = /obj/machinery/stove

/obj/item/machine_kit/deep_fryer
	machine_type = /obj/machinery/deepfryer

/obj/item/machine_kit/griddle
	machine_type = /obj/machinery/griddle

/obj/item/machine_kit/grill
	machine_type = /obj/machinery/grill

/obj/item/machine_kit/processor
	machine_type = /obj/machinery/processor

/obj/item/machine_kit/microwave
	machine_type = /obj/machinery/microwave

/obj/item/machine_kit/grinder
	machine_type = /obj/machinery/reagentgrinder

/obj/item/machine_kit/icecream_vat
	machine_type = /obj/machinery/icecream_vat

/obj/item/machine_kit/drying_rack
	machine_type = /obj/machinery/drying_rack

/obj/item/machine_kit/hydroponics
	machine_type = /obj/machinery/hydroponics

/obj/item/machine_kit/biogenerator
	machine_type = /obj/machinery/biogenerator

/obj/item/machine_kit/seed_extractor
	machine_type = /obj/machinery/seed_extractor

// Things anybody can put together out of scrap

/datum/crafting_recipe/kitchen_range
	name = "Range"
	result = /obj/machinery/oven/range
	reqs = list(/obj/item/stack/sheet/metal = 15, /obj/item/stack/cable_coil = 10, /obj/item/stack/sheet/glass/glass = 2)
	tool_behaviors = list(TOOL_WRENCH)
	time = 10 SECONDS
	category = CAT_STRUCTURE
	skill_req = 0
	crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND

/datum/crafting_recipe/kitchen_range/griddle
	name = "Griddle"
	result = /obj/machinery/griddle
	reqs = list(/obj/item/stack/sheet/metal = 10, /obj/item/stack/cable_coil = 10)

/datum/crafting_recipe/kitchen_range/deep_fryer
	name = "Deep Fryer"
	result = /obj/machinery/deepfryer
	reqs = list(/obj/item/stack/sheet/metal = 10, /obj/item/stack/cable_coil = 10)

/datum/crafting_recipe/soup_pot
	name = "Soup Pot"
	result = /obj/item/reagent_containers/cup/soup_pot
	reqs = list(/obj/item/stack/sheet/metal = 5)
	time = 3 SECONDS
	category = CAT_CONTAINERS
	skill_req = 0
	crafting_flags = NONE

/datum/crafting_recipe/soup_pot/oven_tray
	name = "Oven Tray"
	result = /obj/item/plate/oven_tray
	reqs = list(/obj/item/stack/sheet/metal = 2)

/datum/crafting_recipe/soup_pot/bowl
	name = "Bowl"
	result = /obj/item/reagent_containers/cup/bowl
	reqs = list(/obj/item/stack/sheet/metal = 1)

/datum/crafting_recipe/soup_pot/plate
	name = "Plate"
	result = /obj/item/plate
	reqs = list(/obj/item/stack/sheet/metal = 1)
