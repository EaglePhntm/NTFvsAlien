// Coffee machines, ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

#define COFFEE_BEAN_CAPACITY 10
#define COFFEE_CUPS 15
#define COFFEE_EXTRAS 10

/obj/machinery/coffeemaker
	parent_type = /obj/machinery/kitchen_machine
	name = "coffeemaker"
	desc = "A Modello 3 Coffeemaker that brews coffee and holds it at the perfect temperature of 176 fahrenheit. Made by Piccionaia Home Appliances."
	icon = 'ntf_modular/icons/obj/machines/coffeemaker.dmi'
	icon_state = "coffeemaker_nopot_nocart"
	density = FALSE
	layer = OBJ_LAYER
	/// The pot under the spout
	var/obj/item/reagent_containers/cup/coffeepot/coffeepot
	/// Where the coffee comes from
	var/obj/item/coffee_cartridge/cartridge
	var/brewing = FALSE
	var/brew_time = 20 SECONDS
	/// What people can take from it, name = amount left
	var/list/supplies = list("cup" = COFFEE_CUPS, "sugar" = COFFEE_EXTRAS, "sweetener" = COFFEE_EXTRAS, "creamer" = COFFEE_EXTRAS)
	/// What those are, name = type
	var/list/supply_types = list(
		"cup" = /obj/item/reagent_containers/cup/glass/coffee_cup,
		"sugar" = /obj/item/reagent_containers/food/condiment/coffee_pack/sugar,
		"sweetener" = /obj/item/reagent_containers/food/condiment/coffee_pack/astrotame,
		"creamer" = /obj/item/reagent_containers/food/condiment/coffee_pack/creamer,
	)
	/// What it has inside when new
	var/starting_cartridge = /obj/item/coffee_cartridge

/obj/machinery/coffeemaker/Initialize(mapload)
	. = ..()
	coffeepot = new(src)
	if(starting_cartridge)
		cartridge = new starting_cartridge(src)
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/coffeemaker/Destroy()
	QDEL_NULL(coffeepot)
	QDEL_NULL(cartridge)
	return ..()

/obj/machinery/coffeemaker/on_deconstruction()
	. = ..()
	coffeepot?.forceMove(drop_location())
	cartridge?.forceMove(drop_location())

/obj/machinery/coffeemaker/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == coffeepot)
		coffeepot = null
	else if(gone == cartridge)
		cartridge = null
	else
		return
	if(!QDELETED(src))
		update_appearance(UPDATE_OVERLAYS)

/obj/machinery/coffeemaker/examine(mob/user)
	. = ..()
	if(brewing)
		. += span_warning("It is brewing.")
	if(coffeepot)
		. += span_notice("The pot holds [coffeepot.reagents.total_volume] of [coffeepot.reagents.maximum_volume] units.")
	else
		. += span_warning("It has no coffeepot.")
	. += examine_coffee()
	var/list/left = list()
	for(var/supply in supplies)
		left += "[supplies[supply]] [supply]\s"
	. += span_notice("It has [english_list(left)] left.")

/// How much coffee can still be made
/obj/machinery/coffeemaker/proc/examine_coffee()
	if(!cartridge)
		return span_warning("It has no coffee cartridge.")
	return span_notice("The cartridge has [cartridge.charges] pot\s of coffee left.")

/obj/machinery/coffeemaker/update_overlays()
	. = ..()
	. += get_part_overlays()

/// Everything that can be seen on the machine
/obj/machinery/coffeemaker/proc/get_part_overlays()
	. = list()
	if(coffeepot)
		if(istype(coffeepot, /obj/item/reagent_containers/cup/coffeepot/bluespace))
			. += "coffeemaker_pot_bluespace"
		else
			. += "coffeemaker_pot_[coffeepot.reagents.total_volume ? "full" : "empty"]"
	if(cartridge)
		. += "coffeemaker_cartidge"

/obj/machinery/coffeemaker/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	if(brewing)
		balloon_alert(user, "busy!")
		return TRUE
	if(istype(I, /obj/item/reagent_containers/cup/coffeepot))
		if(!user.transferItemToLoc(I, src))
			return TRUE
		var/obj/item/old_pot = coffeepot
		coffeepot = I
		if(old_pot)
			user.put_in_hands(old_pot)
		coffeepot = I
		balloon_alert(user, "pot inserted")
		update_appearance(UPDATE_OVERLAYS)
		return TRUE
	for(var/supply in supply_types)
		if(!istype(I, supply_types[supply]))
			continue
		restock(supply, I, user)
		return TRUE
	if(add_coffee(I, user))
		return TRUE
	return ..()

/// Puts something back into the holder
/obj/machinery/coffeemaker/proc/restock(supply, obj/item/reagent_containers/thing, mob/user)
	var/clean = supply == "cup" ? !thing.reagents.total_volume : thing.reagents.holder_full()
	if(!clean)
		balloon_alert(user, supply == "cup" ? "must be empty!" : "must be full!")
		return
	if(supplies[supply] >= initial_supply(supply))
		balloon_alert(user, "no room!")
		return
	if(!user.transferItemToLoc(thing, src))
		return
	qdel(thing)
	supplies[supply]++
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/coffeemaker/proc/initial_supply(supply)
	return supply == "cup" ? COFFEE_CUPS : COFFEE_EXTRAS

/// Loads something to make coffee from, returns TRUE if it was meant for that
/obj/machinery/coffeemaker/proc/add_coffee(obj/item/I, mob/user)
	if(!istype(I, /obj/item/coffee_cartridge))
		return FALSE
	if(!user.transferItemToLoc(I, src))
		return TRUE
	var/obj/item/old_cartridge = cartridge
	cartridge = null
	if(old_cartridge)
		user.put_in_hands(old_cartridge)
	cartridge = I
	balloon_alert(user, "cartridge inserted")
	update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/machinery/coffeemaker/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(brewing)
		balloon_alert(user, "busy!")
		return
	var/static/icon/buttons = 'ntf_modular/icons/obj/food/radial_coffee.dmi'
	var/list/choices = list("brew" = image(buttons, icon_state = "radial_brew"))
	if(coffeepot)
		choices["take the pot"] = image(buttons, icon_state = "radial_eject_pot")
	if(cartridge)
		choices["take the cartridge"] = image(buttons, icon_state = "radial_eject_cartridge")
	for(var/supply in supplies)
		if(supplies[supply])
			choices["take [supply]"] = image(buttons, icon_state = "radial_take_[supply]")
	var/choice = show_radial_menu(user, src, choices, require_near = TRUE, tooltips = TRUE)
	if(!choice || QDELETED(src) || brewing || !can_interact(user))
		return
	switch(choice)
		if("brew")
			brew(user)
		if("take the pot")
			if(coffeepot)
				user.put_in_hands(coffeepot)
		if("take the cartridge")
			if(cartridge)
				user.put_in_hands(cartridge)
		else
			take_supply(copytext(choice, length("take ") + 1), user)
	return TRUE

/obj/machinery/coffeemaker/proc/take_supply(supply, mob/user)
	if(!supplies[supply])
		balloon_alert(user, "none left!")
		return
	supplies[supply]--
	var/supply_type = supply_types[supply]
	user.put_in_hands(new supply_type(drop_location()))
	update_appearance(UPDATE_OVERLAYS)

/// Is there anything to make coffee from?
/obj/machinery/coffeemaker/proc/has_coffee(mob/user)
	if(!cartridge)
		balloon_alert(user, "no cartridge!")
		return FALSE
	if(cartridge.charges < 1)
		balloon_alert(user, "cartridge empty!")
		return FALSE
	return TRUE

/obj/machinery/coffeemaker/proc/brew(mob/user)
	if(brewing || !has_coffee(user))
		return
	if(!coffeepot)
		balloon_alert(user, "no coffeepot!")
		return
	if(!has_power())
		balloon_alert(user, "no power!")
		return
	if(coffeepot.reagents.holder_full())
		balloon_alert(user, "pot full!")
		return
	brewing = TRUE
	playsound(src, 'ntf_modular/sound/machines/coffeemaker_brew.ogg', 20, TRUE)
	use_power(active_power_usage)
	balloon_alert(user, "brewing...")
	addtimer(CALLBACK(src, PROC_REF(finish_brewing)), brew_time)

/obj/machinery/coffeemaker/proc/finish_brewing()
	brewing = FALSE
	if(!coffeepot || !has_power())
		return
	pour_coffee()
	update_appearance(UPDATE_OVERLAYS)
	balloon_alert_to_viewers("coffee's ready")

/obj/machinery/coffeemaker/proc/pour_coffee()
	if(!cartridge?.charges)
		return
	coffeepot.reagents.add_reagent_list(cartridge.drink_type)
	cartridge.charges--

/// Makes coffee out of whole dried beans
/obj/machinery/coffeemaker/impressa
	name = "impressa coffeemaker"
	desc = "An industry-grade Impressa Modello 5 Coffeemaker of the Piccionaia Home Appliances premium coffeemakers product line."
	icon_state = "coffeemaker_impressa"
	density = TRUE
	brew_time = 15 SECONDS
	starting_cartridge = null
	supply_types = list(
		"cup" = /obj/item/reagent_containers/cup/glass/coffee/no_lid,
		"sugar" = /obj/item/reagent_containers/food/condiment/coffee_pack/sugar,
		"sweetener" = /obj/item/reagent_containers/food/condiment/coffee_pack/astrotame,
		"creamer" = /obj/item/reagent_containers/food/condiment/coffee_pack/creamer,
	)
	/// The beans in the grinder
	var/list/beans = list()

/obj/machinery/coffeemaker/impressa/Destroy()
	QDEL_LIST(beans)
	return ..()

/obj/machinery/coffeemaker/impressa/on_deconstruction()
	. = ..()
	for(var/obj/item/bean AS in beans)
		bean.forceMove(drop_location())

/obj/machinery/coffeemaker/impressa/Exited(atom/movable/gone, direction)
	. = ..()
	beans -= gone

/obj/machinery/coffeemaker/impressa/examine_coffee()
	return span_notice("The grinder holds [length(beans)] of [COFFEE_BEAN_CAPACITY] scoops of coffee beans.")

/obj/machinery/coffeemaker/impressa/get_part_overlays()
	. = list()
	if(coffeepot)
		if(istype(coffeepot, /obj/item/reagent_containers/cup/coffeepot/bluespace))
			. += "pot_bluespace"
		else
			. += "pot_[coffeepot.reagents.total_volume ? "full" : "empty"]"
	if(supplies["cup"])
		. += "cups_[CEILING(supplies["cup"] / (COFFEE_CUPS / 3), 1)]"
	if(supplies["sugar"])
		. += "extras_1"
	if(supplies["creamer"])
		. += "extras_2"
	if(supplies["sweetener"])
		. += "extras_3"
	if(length(beans))
		. += length(beans) < 0.7 * COFFEE_BEAN_CAPACITY ? "grinder_half" : "grinder_full"

/obj/machinery/coffeemaker/impressa/add_coffee(obj/item/I, mob/user)
	if(istype(I, /obj/item/storage/box/coffeepack))
		var/added = 0
		for(var/obj/item/food/grown/coffee/bean in I)
			if(length(beans) >= COFFEE_BEAN_CAPACITY)
				break
			if(!bean.dried || !I.storage_datum.remove_from_storage(bean, src, user))
				continue
			beans += bean
			added++
		balloon_alert(user, added ? "added [added] scoops" : "nothing added!")
		update_appearance(UPDATE_OVERLAYS)
		return TRUE
	var/obj/item/food/grown/coffee/bean = I
	if(!istype(bean))
		return FALSE
	if(!bean.dried)
		balloon_alert(user, "must be dried!")
		return TRUE
	if(length(beans) >= COFFEE_BEAN_CAPACITY)
		balloon_alert(user, "grinder full!")
		return TRUE
	if(user.transferItemToLoc(bean, src))
		beans += bean
		balloon_alert(user, "added beans")
		update_appearance(UPDATE_OVERLAYS)
	return TRUE

/obj/machinery/coffeemaker/impressa/has_coffee(mob/user)
	if(length(beans))
		return TRUE
	balloon_alert(user, "no beans!")
	return FALSE

/obj/machinery/coffeemaker/impressa/pour_coffee()
	if(!length(beans))
		return
	var/obj/item/food/grown/coffee/bean = beans[1]
	beans -= bean
	// Whatever is special about these beans ends up in the pot
	for(var/datum/reagent/substance AS in bean.reagents.reagent_list)
		if(istype(substance, /datum/reagent/consumable/nutriment) || substance.type == /datum/reagent/consumable/coffee)
			continue
		coffeepot.reagents.add_reagent(substance.type, substance.volume)
	qdel(bean)
	coffeepot.reagents.add_reagent(/datum/reagent/consumable/coffee, max(120 - coffeepot.reagents.total_volume, 0))

#undef COFFEE_BEAN_CAPACITY
#undef COFFEE_CUPS
#undef COFFEE_EXTRAS

// ---- What goes in it ----

/obj/item/coffee_cartridge
	name = "coffeemaker cartridge - Caffè Generico"
	desc = "A coffee cartridge manufactured by Piccionaia Coffee, for use with the Modello 3 system."
	icon = 'ntf_modular/icons/obj/food/coffee_supplies.dmi'
	icon_state = "cartridge_basic"
	w_class = WEIGHT_CLASS_SMALL
	/// Pots of coffee left in it
	var/charges = 4
	var/list/drink_type = list(/datum/reagent/consumable/coffee = 120)

/obj/item/coffee_cartridge/examine(mob/user)
	. = ..()
	. += span_notice(charges ? "The cartridge has [charges] portion\s of grounds remaining." : "The cartridge has no unspent grounds remaining.")

/obj/item/coffee_cartridge/fancy
	name = "coffeemaker cartridge - Caffè Fantasioso"
	desc = "A fancy coffee cartridge manufactured by Piccionaia Coffee, for use with the Modello 3 system."
	icon_state = "cartridge_blend"

/obj/item/coffee_cartridge/fancy/Initialize(mapload)
	. = ..()
	var/static/list/blends = list(
		"cartridge_blend" = "Miscela di Piccione",
		"cartridge_blue_mtn" = "Montagna Blu",
		"cartridge_kilimanjaro" = "Kilimangiaro",
		"cartridge_mocha" = "Moka Arabica",
	)
	icon_state = pick(blends)
	name = "coffeemaker cartridge - [blends[icon_state]]"

/obj/item/coffee_cartridge/decaf
	name = "coffeemaker cartridge - Caffè Decaffeinato"
	desc = "A decaf coffee cartridge manufactured by Piccionaia Coffee, for use with the Modello 3 system."
	icon_state = "cartridge_decaf"

/obj/item/coffee_cartridge/bootleg
	name = "coffeemaker cartridge - Botany Blend"
	desc = "A jury-rigged coffee cartridge. Should work with a Modello 3 system, though it might void the warranty."
	icon_state = "cartridge_bootleg"

/obj/item/blank_coffee_cartridge
	name = "blank coffee cartridge"
	desc = "A blank coffee cartridge, ready to be filled with coffee paste."
	icon = 'ntf_modular/icons/obj/food/coffee_supplies.dmi'
	icon_state = "cartridge_blank"
	w_class = WEIGHT_CLASS_SMALL

/datum/crafting_recipe/blank_coffee_cartridge
	name = "Blank Coffee Cartridge"
	result = /obj/item/blank_coffee_cartridge
	reqs = list(/obj/item/stack/sheet/metal = 1)
	time = 2 SECONDS
	category = CAT_MISC
	skill_req = 0

/datum/crafting_recipe/coffee_cartridge
	name = "Bootleg Coffee Cartridge"
	result = /obj/item/coffee_cartridge/bootleg
	reqs = list(/obj/item/blank_coffee_cartridge = 1, /datum/reagent/consumable/coffee = 10)
	time = 2 SECONDS
	category = CAT_MISC
	skill_req = 0

/// Coffee beans, ready to brew
/obj/item/storage/box/coffeepack
	name = "arabica beans"
	desc = "A bag containing fresh, dry coffee arabica beans. Ethically sourced and packaged by Waffle Corp."
	icon = 'ntf_modular/icons/obj/food/coffee_supplies.dmi'
	icon_state = "arabica_beans"
	storage_type = /datum/storage/box/coffee
	var/bean_type = /obj/item/food/grown/coffee

/datum/storage/box/coffee
	storage_slots = 5
	max_w_class = WEIGHT_CLASS_NORMAL
	max_storage_space = 20

/datum/storage/box/coffee/New(atom/parent)
	. = ..()
	set_holdable(list(/obj/item/food/grown/coffee))

/obj/item/storage/box/coffeepack/PopulateContents()
	for(var/i in 1 to 5)
		var/obj/item/food/grown/coffee/bean = new bean_type(src)
		bean.become_dried()

/obj/item/storage/box/coffeepack/robusta
	name = "robusta beans"
	desc = "A bag containing fresh, dry coffee robusta beans. Ethically sourced and packaged by Waffle Corp."
	icon_state = "robusta_beans"
	bean_type = /obj/item/food/grown/coffee/robusta

/// A rack of cartridges
/obj/item/storage/box/coffee_cart_rack
	name = "coffeemaker cartridge rack"
	desc = "A small rack for storing coffeemaker cartridges."
	icon = 'ntf_modular/icons/obj/food/coffee_supplies.dmi'
	icon_state = "coffee_cartrack4"
	storage_type = /datum/storage/box/coffee_cart_rack

/datum/storage/box/coffee_cart_rack
	storage_slots = 4
	max_w_class = WEIGHT_CLASS_SMALL
	max_storage_space = 12

/datum/storage/box/coffee_cart_rack/New(atom/parent)
	. = ..()
	set_holdable(list(/obj/item/coffee_cartridge, /obj/item/blank_coffee_cartridge))

/obj/item/storage/box/coffee_cart_rack/PopulateContents()
	new /obj/item/coffee_cartridge(src)
	new /obj/item/coffee_cartridge(src)
	new /obj/item/coffee_cartridge/fancy(src)
	new /obj/item/coffee_cartridge/decaf(src)

/obj/item/storage/box/coffee_cart_rack/update_icon_state()
	. = ..()
	icon_state = "coffee_cartrack[min(length(contents), 4)]"

/obj/item/storage/box/coffee_cart_rack/Entered(atom/movable/arrived)
	. = ..()
	update_appearance(UPDATE_ICON_STATE)

/obj/item/storage/box/coffee_cart_rack/Exited(atom/movable/gone, direction)
	. = ..()
	if(!QDELETED(src))
		update_appearance(UPDATE_ICON_STATE)

/// Little packs of things to put in a cup of coffee
/obj/item/reagent_containers/food/condiment/coffee_pack
	name = "sugar pack"
	desc = "A small packet, just enough for one cup."
	icon = 'ntf_modular/icons/obj/food/coffee_supplies.dmi'
	icon_state = "condi_sugar"
	volume = 5
	amount_per_transfer_from_this = 5
	possible_transfer_amounts = list(5)
	w_class = WEIGHT_CLASS_TINY

/obj/item/reagent_containers/food/condiment/coffee_pack/on_reagent_change()
	return

/obj/item/reagent_containers/food/condiment/coffee_pack/sugar
	list_reagents = list(/datum/reagent/consumable/sugar = 5)

/obj/item/reagent_containers/food/condiment/coffee_pack/astrotame
	name = "astrotame pack"
	icon_state = "condi_astrotame"
	list_reagents = list(/datum/reagent/consumable/astrotame = 5)

/obj/item/reagent_containers/food/condiment/coffee_pack/creamer
	name = "coffee creamer pack"
	desc = "Better not think about what they're making this from."
	icon_state = "condi_creamer"
	list_reagents = list(/datum/reagent/consumable/creamer = 5)
