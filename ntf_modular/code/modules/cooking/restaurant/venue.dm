// A restaurant and a bar for robot tourists, ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Set up a portal, put seats down with the placer, open up, and hand the customers what they order.

#define VENUE_BAR_MINIMUM_REAGENTS 10
#define MEAL_BASE_PRICE 30
#define MEAL_COMPLEXITY_PRICE 15
#define DRINK_VENUE_PRICE 35
/// How far away seats can be
#define SEAT_RANGE 9

GLOBAL_LIST_INIT(restaurant_venues, init_restaurant_venues())
GLOBAL_LIST_INIT(restaurant_customers, init_restaurant_customers())

/proc/init_restaurant_venues()
	. = list()
	for(var/venue_type in subtypesof(/datum/venue))
		.[venue_type] = new venue_type()

/proc/init_restaurant_customers()
	. = list()
	for(var/customer_type in subtypesof(/datum/customer_data))
		.[customer_type] = new customer_type()

/// A place that robots visit
/datum/venue
	var/name = "unnamed venue"
	/// Which list of a customer's wishes we go by
	var/venue_type = VENUE_RESTAURANT
	/// Most guests at any time
	var/max_guests = 6
	/// Weighted list of customer types
	var/list/customer_types
	/// Is the venue open at the moment?
	var/open = FALSE
	var/list/obj/machinery/restaurant_portal/portals = list()
	var/list/mob/living/simple_animal/robot_customer/current_visitors = list()
	COOLDOWN_DECLARE(visit_cooldown)
	var/min_time_between_visitor = 80 SECONDS
	var/max_time_between_visitor = 100 SECONDS
	/// How many robots got what they wanted
	var/customers_served = 0
	var/total_income = 0
	/// People who bother the customers, ref = warnings
	var/list/mob_blacklist = list()
	/// Seat = the robot sitting in it, if any
	var/list/linked_seats = list()

/datum/venue/restaurant
	name = "restaurant"
	customer_types = list(
		/datum/customer_data/american = 50,
		/datum/customer_data/italian = 30,
		/datum/customer_data/french = 30,
		/datum/customer_data/mexican = 30,
		/datum/customer_data/japanese = 30,
		/datum/customer_data/japanese/salaryman = 20,
		/datum/customer_data/british/bobby = 20,
		/datum/customer_data/british/gent = 20,
		/datum/customer_data/moth = 1,
		/datum/customer_data/malfunction = 1,
	)

/datum/venue/bar
	name = "bar"
	venue_type = VENUE_BAR
	min_time_between_visitor = 60 SECONDS
	max_time_between_visitor = 80 SECONDS
	customer_types = list(
		/datum/customer_data/american = 50,
		/datum/customer_data/italian = 30,
		/datum/customer_data/french = 30,
		/datum/customer_data/mexican = 30,
		/datum/customer_data/japanese = 30,
		/datum/customer_data/japanese/salaryman = 20,
		/datum/customer_data/british/bobby = 20,
		/datum/customer_data/british/gent = 20,
	)

/datum/venue/process()
	if(!COOLDOWN_FINISHED(src, visit_cooldown))
		return
	COOLDOWN_START(src, visit_cooldown, rand(min_time_between_visitor, max_time_between_visitor))
	// Not above max guests, and not more than one waiting customer
	if(length(current_visitors) < max_guests && length(current_visitors) < length(linked_seats) + 1)
		create_new_customer()

/datum/venue/proc/create_new_customer()
	var/list/usable = list()
	for(var/obj/machinery/restaurant_portal/portal AS in portals)
		if(portal.is_usable())
			usable += portal
	if(!length(usable))
		return
	var/obj/machinery/restaurant_portal/portal = pick(usable)
	var/list/choices = customer_types.Copy()
	while(length(choices))
		var/chosen = pickweight(choices)
		var/datum/customer_data/customer = GLOB.restaurant_customers[chosen]
		if(!customer.can_use(portal))
			choices -= chosen
			continue
		if(customer.is_unique)
			customer_types -= chosen
		return new /mob/living/simple_animal/robot_customer(get_turf(portal), customer, src, portal)

/// The robot picks something and says so. Returns a type, or a custom order.
/datum/venue/proc/order_food(mob/living/simple_animal/robot_customer/customer)
	var/order = pickweight(customer.customer_info.orderable_objects[venue_type])
	if(ispath(order, /datum/custom_order))
		return new order(customer)
	if(ispath(order, /datum/reagent))
		if(ispath(order, /datum/reagent/consumable/nutriment/soup))
			return new /datum/custom_order/reagent/soup(customer, order)
		return new /datum/custom_order/reagent/drink(customer, order)
	return order

/// What the order looks like
/datum/venue/proc/order_appearance(order)
	if(istype(order, /datum/custom_order))
		var/datum/custom_order/custom_order = order
		return custom_order.get_appearance()
	var/static/list/looks = list()
	if(!looks[order])
		var/obj/item/example = new order()
		looks[order] = example.appearance
		qdel(example)
	return looks[order]

/datum/venue/proc/order_line(order)
	if(istype(order, /datum/custom_order))
		var/datum/custom_order/custom_order = order
		return custom_order.get_line()
	var/obj/item/wanted = order
	return "I'll take \a [replacetext(initial(wanted.name), "\improper", "")]"

/datum/venue/proc/is_correct_order(obj/item/given, order)
	if(istype(order, /datum/custom_order))
		var/datum/custom_order/custom_order = order
		return custom_order.is_correct(given)
	return order && istype(given, order)

/// What we pay for this
/datum/venue/proc/get_price(obj/item/given, order)
	if(istype(order, /datum/custom_order/reagent/drink))
		return DRINK_VENUE_PRICE
	var/obj/item/reagent_containers/food/snacks/dish = given
	if(istype(dish))
		return MEAL_BASE_PRICE + MEAL_COMPLEXITY_PRICE * dish.crafting_complexity
	return MEAL_BASE_PRICE + MEAL_COMPLEXITY_PRICE

/datum/venue/proc/toggle_open()
	if(open)
		close()
	else
		open = TRUE
		COOLDOWN_START(src, visit_cooldown, 4 SECONDS)
		START_PROCESSING(SSobj, src)
	for(var/obj/machinery/restaurant_portal/portal AS in portals)
		portal.update_appearance(UPDATE_OVERLAYS)

/datum/venue/proc/close()
	open = FALSE
	STOP_PROCESSING(SSobj, src)
	for(var/mob/living/simple_animal/robot_customer/customer AS in current_visitors)
		customer.leave()

// ---- The way in ----

/obj/machinery/restaurant_portal
	parent_type = /obj/machinery/kitchen_machine
	name = "restaurant delivery drone hatch"
	desc = "A frosted glass box with an elevator underneath for delivery drones only. A gate into the wonders of local cuisine!"
	icon = 'ntf_modular/icons/obj/machines/restaurant_portal.dmi'
	icon_state = "portal"
	density = FALSE
	/// The venue people come here for, a type that turns into the datum
	var/datum/venue/linked_venue = /datum/venue/restaurant
	/// Whoever opened up last
	var/datum/weakref/opened_by

/obj/machinery/restaurant_portal/bar
	name = "bar delivery hatch"
	linked_venue = /datum/venue/bar

/obj/machinery/restaurant_portal/Initialize(mapload)
	. = ..()
	linked_venue = GLOB.restaurant_venues[linked_venue]
	linked_venue.portals += src
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/restaurant_portal/Destroy()
	linked_venue.portals -= src
	if(linked_venue.open && !length(linked_venue.portals))
		linked_venue.close()
	linked_venue = null
	return ..()

/obj/machinery/restaurant_portal/proc/is_usable()
	return anchored && has_power() && isturf(loc)

/obj/machinery/restaurant_portal/update_overlays()
	. = ..()
	if(istype(linked_venue) && !linked_venue.open)
		. += "portal_door"

/obj/machinery/restaurant_portal/examine(mob/user)
	. = ..()
	. += span_notice("The [linked_venue.name] is [linked_venue.open ? "open" : "closed"]. It has [length(linked_venue.linked_seats)] seat\s, served [linked_venue.customers_served] customer\s and earned [linked_venue.total_income]c.")
	. += span_notice("Click it with an empty hand to open or close. Seats go within [SEAT_RANGE] tiles, use a seating indicator placer.")

/obj/machinery/restaurant_portal/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!is_usable() && !linked_venue.open)
		balloon_alert(user, "needs power and bolts!")
		return
	opened_by = WEAKREF(user)
	linked_venue.toggle_open()
	balloon_alert_to_viewers(linked_venue.open ? "open!" : "closed")
	return TRUE

// ---- Seats ----

/obj/item/restaurant_seater
	name = "restaurant seating indicator placer"
	desc = "Use this to place seats for your restaurant guests! Use it on a seat to take it away again."
	icon = 'ntf_modular/icons/obj/restaurant_seater.dmi'
	icon_state = "signmaker_service"
	w_class = WEIGHT_CLASS_SMALL
	var/seat_type = /obj/effect/robot_seat

/obj/item/restaurant_seater/bar
	name = "bar seating indicator placer"
	seat_type = /obj/effect/robot_seat/bar

/obj/item/restaurant_seater/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity)
		return
	var/turf/spot = get_turf(target)
	if(!isopenturf(spot) || spot.density)
		return
	var/obj/effect/robot_seat/old_seat = locate() in spot
	if(old_seat)
		if(old_seat.linked_venue.linked_seats[old_seat])
			balloon_alert(user, "somebody sits there!")
			return
		qdel(old_seat)
		balloon_alert(user, "seat removed")
		return
	if(!do_after(user, 1 SECONDS, TRUE, spot, BUSY_ICON_BUILD) || (locate(/obj/effect/robot_seat) in spot))
		return
	new seat_type(spot)
	balloon_alert(user, "seat placed")

/obj/effect/robot_seat
	name = "restaurant delivery spot"
	desc = "Used to indicate a place to wait for a robot delivery drone. I better be careful."
	icon = 'ntf_modular/icons/mob/customer_effects.dmi'
	icon_state = "eating_zone"
	layer = BELOW_MOB_LAYER
	anchored = TRUE
	var/datum/venue/linked_venue = /datum/venue/restaurant

/obj/effect/robot_seat/bar
	name = "bar delivery spot"
	linked_venue = /datum/venue/bar

/obj/effect/robot_seat/Initialize(mapload)
	. = ..()
	linked_venue = GLOB.restaurant_venues[linked_venue]
	linked_venue.linked_seats[src] = null

/obj/effect/robot_seat/Destroy()
	linked_venue.linked_seats -= src
	return ..()

// ---- Orders that are more than one item ----

/datum/custom_order/proc/get_appearance()
	return

/datum/custom_order/proc/get_line()
	return

/datum/custom_order/proc/is_correct(obj/item/given)
	return FALSE

/// What happens to the item, by default it is swallowed whole
/datum/custom_order/proc/consume(mob/living/simple_animal/robot_customer/customer, obj/item/given)
	return FALSE

/// Moths want your clothes
/datum/custom_order/moth_clothing
	var/obj/item/wanted

/datum/custom_order/moth_clothing/New(mob/living/simple_animal/robot_customer/customer)
	var/mob/living/carbon/human/buffet = customer.home?.opened_by?.resolve()
	var/list/orderable = list()
	if(istype(buffet))
		if(buffet.head)
			orderable[buffet.head.type] = 5
		if(buffet.gloves)
			orderable[buffet.gloves.type] = 5
		if(buffet.shoes)
			orderable[buffet.shoes.type] = 1
	if(!length(orderable))
		orderable = list(/obj/item/clothing/head/chefhat = 3, /obj/item/clothing/shoes/black = 3, /obj/item/clothing/gloves/black = 1)
	wanted = pickweight(orderable)

/datum/custom_order/moth_clothing/get_appearance()
	return mutable_appearance(initial(wanted.icon), initial(wanted.icon_state))

/datum/custom_order/moth_clothing/get_line()
	return "I'll take your [initial(wanted.name)]"

/datum/custom_order/moth_clothing/is_correct(obj/item/given)
	return istype(given, wanted)

/// Ice cream in particular flavours
/datum/custom_order/icecream
	var/list/wanted_flavours = list()
	var/obj/item/food/icecream/cone_type = /obj/item/food/icecream

/datum/custom_order/icecream/New()
	if(prob(33))
		cone_type = /obj/item/food/icecream/chocolate
	for(var/i in 1 to rand(1, 3))
		var/datum/ice_cream_flavour/flavour = pick(typesof(/datum/ice_cream_flavour))
		wanted_flavours += initial(flavour.name)
	sortTim(wanted_flavours, GLOBAL_PROC_REF(cmp_text_asc))

/datum/custom_order/icecream/get_line()
	return "I'll take [english_list(wanted_flavours)] ice cream in a [initial(cone_type.name)]"

/datum/custom_order/icecream/get_appearance()
	var/obj/item/food/icecream/example = new cone_type()
	example.scoops = wanted_flavours
	example.scoop_colors = list()
	for(var/datum/ice_cream_flavour/flavour AS in typesof(/datum/ice_cream_flavour))
		for(var/wanted in wanted_flavours)
			if(wanted == initial(flavour.name))
				example.scoop_colors += initial(flavour.color)
	example.update_appearance()
	. = example.appearance
	qdel(example)

/datum/custom_order/icecream/is_correct(obj/item/given)
	var/obj/item/food/icecream/cone = given
	if(!istype(cone) || istype(cone, /obj/item/food/icecream/chocolate) != ispath(cone_type, /obj/item/food/icecream/chocolate))
		return FALSE
	if(length(cone.scoops) != length(wanted_flavours))
		return FALSE
	var/list/given_flavours = cone.scoops.Copy()
	for(var/flavour in wanted_flavours)
		if(!(flavour in given_flavours))
			return FALSE
		given_flavours -= flavour
	return TRUE

/// Something liquid
/datum/custom_order/reagent
	var/datum/reagent/wanted
	/// What it has to be served in
	var/obj/item/container_needed
	var/amount_needed = VENUE_BAR_MINIMUM_REAGENTS

/datum/custom_order/reagent/New(mob/living/simple_animal/robot_customer/customer, wanted)
	src.wanted = wanted

/datum/custom_order/reagent/get_line()
	return "I'll take [amount_needed]u of [initial(wanted.name)]"

/datum/custom_order/reagent/get_appearance()
	var/datum/glass_style/style = GLOB.glass_style_singletons[container_needed]?[wanted]
	return mutable_appearance(style?.icon || initial(container_needed.icon), style?.icon_state || initial(container_needed.icon_state))

/datum/custom_order/reagent/is_correct(obj/item/given)
	if(!istype(given, container_needed) || !given.reagents)
		return FALSE
	// Mostly what they asked for, no watering it down
	var/total = given.reagents.total_volume
	return total >= amount_needed && given.reagents.get_reagent_amount(wanted) >= total * 0.33 && given.reagents.get_master_reagent_id() == wanted

/datum/custom_order/reagent/consume(mob/living/simple_animal/robot_customer/customer, obj/item/given)
	playsound(customer, 'sound/items/drink.ogg', 30, TRUE)
	customer.visible_message(span_notice("[customer] empties [given] in one go!"))
	given.reagents.clear_reagents()
	return TRUE

/datum/custom_order/reagent/drink
	container_needed = /obj/item/reagent_containers/cup/glass/drinkingglass

/datum/custom_order/reagent/soup
	container_needed = /obj/item/reagent_containers/cup/bowl
	var/serving

/datum/custom_order/reagent/soup/New(mob/living/simple_animal/robot_customer/customer, wanted)
	. = ..()
	var/static/list/servings = list("small" = 15, "medium" = 20, "large" = 25)
	serving = pick(servings)
	amount_needed = servings[serving]

/datum/custom_order/reagent/soup/get_line()
	return "I'll take a [serving] serving ([amount_needed]u) of [initial(wanted.name)]"

// ---- The customers ----

/mob/living/simple_animal/robot_customer
	name = "delivery drone"
	desc = "I wonder what they'll order..."
	icon = 'ntf_modular/icons/mob/tourists.dmi'
	icon_state = "amerifat"
	icon_living = "amerifat"
	health = 150
	maxHealth = 150
	gender = NEUTER
	wander = FALSE
	del_on_death = TRUE
	melee_damage = 15
	attacktext = "clobbers"
	deathmessage = "falls apart!"
	speak_emote = list("states")
	response_help = "pokes"
	healable = FALSE
	var/datum/customer_data/customer_info
	var/datum/venue/venue
	/// Where they came from
	var/obj/machinery/restaurant_portal/home
	var/obj/effect/robot_seat/seat
	/// What they want, a type or a custom order
	var/order
	/// How much longer they wait
	var/patience
	var/leaving = FALSE
	var/served = FALSE
	var/said_no_seat = FALSE
	/// Somebody who went too far
	var/datum/weakref/target_ref
	var/clothes_set
	/// Ref of what they are walking to
	var/walking_to
	/// Where they were when we last looked
	var/turf/last_spot
	var/robot_color

/mob/living/simple_animal/robot_customer/Initialize(mapload, datum/customer_data/customer_info, datum/venue/venue, obj/machinery/restaurant_portal/home)
	. = ..()
	src.customer_info = customer_info || GLOB.restaurant_customers[/datum/customer_data/american]
	src.venue = venue || GLOB.restaurant_venues[/datum/venue/restaurant]
	src.home = home
	src.venue.current_visitors += src
	patience = src.customer_info.total_patience
	icon_state = src.customer_info.base_icon_state
	icon_living = icon_state
	name = "[pick(src.customer_info.name_prefixes)]-bot"
	real_name = name
	clothes_set = pick(src.customer_info.clothing_sets)
	add_atom_colour(rgb(rand(80, 255), rand(80, 255), rand(80, 255)), FIXED_COLOR_PRIORITY)
	update_appearance(UPDATE_OVERLAYS)

/mob/living/simple_animal/robot_customer/Destroy()
	walk(src, 0)
	venue.current_visitors -= src
	if(seat && venue.linked_seats[seat] == src)
		venue.linked_seats[seat] = null
	seat = null
	home = null
	last_spot = null
	if(istype(order, /datum/custom_order))
		qdel(order)
	order = null
	return ..()

/mob/living/simple_animal/robot_customer/on_death()
	new /obj/effect/decal/cleanable/blood/gibs/robot(drop_location())
	return ..()

/mob/living/simple_animal/robot_customer/update_overlays()
	. = ..()
	if(!customer_info)
		return
	. += mutable_appearance(icon, "[icon_state]_features", appearance_flags = RESET_COLOR|KEEP_APART)
	. += mutable_appearance(icon, clothes_set, appearance_flags = RESET_COLOR|KEEP_APART)
	if(leaving && icon_state == "french")
		. += mutable_appearance(icon, "french_flag", appearance_flags = RESET_COLOR|KEEP_APART)
	if(icon_state == "mothbot")
		. += mutable_appearance(icon, "mothbot_jetpack", appearance_flags = RESET_COLOR|KEEP_APART)
	if(leaving && served && customer_info.hearts)
		. += mutable_appearance('ntf_modular/icons/mob/customer_effects.dmi', "love_hearts", appearance_flags = RESET_COLOR|KEEP_APART)
	if(!order || leaving)
		return
	var/mutable_appearance/bubble = mutable_appearance('ntf_modular/icons/mob/customer_effects.dmi', "thought_bubble", ABOVE_MOB_LAYER, appearance_flags = RESET_COLOR|KEEP_APART)
	bubble.pixel_x = 16
	bubble.pixel_y = 26
	. += bubble
	var/mutable_appearance/wish = new(venue.order_appearance(order))
	wish.layer = ABOVE_MOB_LAYER + 0.01
	wish.plane = FLOAT_PLANE
	wish.appearance_flags = RESET_COLOR|KEEP_APART
	wish.pixel_x = 16
	wish.pixel_y = 28
	wish.transform = matrix().Scale(0.7, 0.7)
	. += wish

/mob/living/simple_animal/robot_customer/examine(mob/user)
	. = ..()
	if(order)
		. += span_notice("Their order was: \"[venue.order_line(order)].\"")

/mob/living/simple_animal/robot_customer/say(message, bubble_type, list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null)
	. = ..()
	if(customer_info)
		playsound(src, customer_info.speech_sound, 30, FALSE)

/mob/living/simple_animal/robot_customer/Life(seconds_per_tick, times_fired)
	. = ..()
	if(QDELETED(src) || stat == DEAD || !isturf(loc))
		return
	var/mob/living/enemy = target_ref?.resolve()
	if(enemy)
		if(enemy.stat != CONSCIOUS || get_dist(src, enemy) > 10)
			target_ref = null
			leave()
			return
		if(!Adjacent(enemy))
			head_for(enemy, 1, 4)
			return
		face_atom(enemy)
		enemy.attack_animal(src)
		return
	if(leaving)
		if(QDELETED(home) || !isturf(home.loc) || loc == home.loc || patience < -60 SECONDS)
			qdel(src)
			return
		// Stuck customers disappear after a while
		patience = min(patience, 0) - 2 SECONDS
		head_for(home)
		return
	if(!seat || QDELETED(seat))
		find_seat()
		return
	if(loc != seat.loc)
		head_for(seat)
		patience -= 2 SECONDS
		if(patience <= 0)
			leave(pick(customer_info.leave_mad_lines))
		return
	walk(src, 0)
	var/obj/structure/bed/chair/chair = locate() in loc
	if(chair)
		setDir(chair.dir)
	if(!order)
		order = venue.order_food(src)
		say(venue.order_line(order))
		update_appearance(UPDATE_OVERLAYS)
		return
	patience -= 2 SECONDS
	if(patience <= 0)
		leave(pick(customer_info.leave_mad_lines))
		return
	if(prob(2))
		say(pick(customer_info.wait_for_food_lines))
	// Food can be put on the table in front of them
	for(var/obj/item/thing in get_step(src, dir))
		if(venue.is_correct_order(thing, order))
			take_order(thing)
			return

/// Starting the same walk over makes them stumble, so only do that if they got stuck
/mob/living/simple_animal/robot_customer/proc/head_for(atom/destination, distance = 0, step_delay = 5)
	var/destination_ref = REF(destination)
	var/stuck = loc == last_spot
	last_spot = loc
	if(walking_to == destination_ref && !stuck)
		return
	walking_to = destination_ref
	glide_to(destination, distance, step_delay)

/mob/living/simple_animal/robot_customer/proc/find_seat()
	seat = null
	for(var/obj/effect/robot_seat/option in range(SEAT_RANGE, home || src))
		if(option.linked_venue != venue || venue.linked_seats[option])
			continue
		var/turf/spot = option.loc
		if(!istype(spot) || spot.density || (locate(/mob/living) in spot))
			continue
		seat = option
		venue.linked_seats[option] = src
		say(pick(customer_info.found_seat_lines))
		head_for(seat)
		return
	patience -= 2 SECONDS
	if(patience <= 0)
		leave(pick(customer_info.leave_mad_lines))
		return
	if(!said_no_seat || prob(3))
		said_no_seat = TRUE
		say(pick(customer_info.cant_find_seat_lines))

/mob/living/simple_animal/robot_customer/proc/leave(line)
	if(leaving)
		return
	leaving = TRUE
	patience = 0
	if(seat && venue.linked_seats[seat] == src)
		venue.linked_seats[seat] = null
	seat = null
	if(line)
		say(line)
	update_appearance(UPDATE_OVERLAYS)

/// Eats what they are given and pays
/mob/living/simple_animal/robot_customer/proc/take_order(obj/item/given, mob/living/chef)
	if(served || leaving || !order)
		return
	served = TRUE
	var/price = venue.get_price(given, order)
	var/turf/table = isturf(given.loc) ? given.loc : drop_location()
	var/datum/custom_order/custom_order = order
	if(!istype(custom_order) || !custom_order.consume(src, given))
		visible_message(span_notice("[src] pushes [given] into their storage compartment!"))
		playsound(src, 'sound/items/eatfood.ogg', 30, TRUE)
		chef?.temporarilyRemoveItemFromInventory(given)
		qdel(given)
	venue.customers_served++
	venue.total_income += price
	var/obj/item/spacecash/bundle/money = new(table)
	money.worth = price
	money.update_appearance()
	playsound(src, 'sound/machines/ping.ogg', 40, TRUE)
	visible_message(span_notice("[src] pays [price]c."))
	if(istype(order, /datum/custom_order))
		qdel(order)
	order = null
	leave(pick(customer_info.leave_happy_lines))

/mob/living/simple_animal/robot_customer/attackby(obj/item/I, mob/living/user, params)
	if(user.a_intent == INTENT_HARM)
		. = ..()
		warn_pest(user)
		return
	if(!order || leaving)
		return ..()
	if(venue.is_correct_order(I, order))
		to_chat(user, span_notice("You hand [I] to [src]."))
		take_order(I, user)
		return TRUE
	say(customer_info.wrong_item_line)
	return TRUE

/mob/living/simple_animal/robot_customer/attack_hand(mob/living/user)
	. = ..()
	if(user.a_intent == INTENT_HARM || user.a_intent == INTENT_DISARM)
		warn_pest(user)

/mob/living/simple_animal/robot_customer/bullet_act(atom/movable/projectile/proj)
	. = ..()
	if(isliving(proj.firer))
		warn_pest(proj.firer)

/// Three strikes and they fight back
/mob/living/simple_animal/robot_customer/proc/warn_pest(mob/living/pest)
	if(stat == DEAD || QDELETED(src))
		return
	var/pest_ref = REF(pest)
	venue.mob_blacklist[pest_ref] += 1
	switch(venue.mob_blacklist[pest_ref])
		if(1)
			say(customer_info.first_warning_line)
		if(2)
			say(customer_info.second_warning_line)
		else
			if(!target_ref)
				say(customer_info.self_defense_line)
			target_ref = WEAKREF(pest)

#undef VENUE_BAR_MINIMUM_REAGENTS
#undef MEAL_BASE_PRICE
#undef MEAL_COMPLEXITY_PRICE
#undef DRINK_VENUE_PRICE
#undef SEAT_RANGE
