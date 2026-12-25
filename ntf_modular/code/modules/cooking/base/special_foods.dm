// Foods that do something special

/obj/item/food/pizza/make_processable()
	if(slice_type)
		add_processing(TOOL_KNIFE, slice_type, 6, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/// Made by putting anything you like on pizza bread
/obj/item/food/pizza/custom
	name = "pizza"
	desc = "A personalized pan pizza meant for only one person."
	icon_state = "pizzamargherita"
	slice_type = /obj/item/food/pizzaslice/custom

/obj/item/food/pizzaslice/custom
	name = "pizza slice"
	desc = "A slice of somebody's own creation."
	icon_state = "pizzamargheritaslice"

// ---- Pancakes ----

/obj/item/food/pancakes/raw
	/// What the finished pancake is
	var/finished_type = /obj/item/food/pancakes

/obj/item/food/pancakes/raw/make_grillable()
	AddComponent(/datum/component/grillable, finished_type, rand(20 SECONDS, 26 SECONDS), TRUE, TRUE)

/obj/item/food/pancakes/raw/examine(mob/user)
	. = ..()
	. += span_notice("You can put berries or chocolate in it.")

/obj/item/food/pancakes/raw/attackby(obj/item/I, mob/user, params)
	var/new_type
	if(istype(I, /obj/item/reagent_containers/food/snacks/grown/berries))
		new_type = /obj/item/food/pancakes/blueberry
	else if(istype(I, /obj/item/reagent_containers/food/snacks/chocolatebar))
		new_type = /obj/item/food/pancakes/chocolatechip
	if(!new_type || finished_type != /obj/item/food/pancakes)
		return ..()
	if(!user.temporarilyRemoveItemFromInventory(I))
		return TRUE
	prepare_cooking()
	finished_type = new_type
	name = "goopy [initial(finished_type:name)]"
	var/datum/component/grillable/cooking = GetComponent(/datum/component/grillable)
	if(cooking)
		cooking.cook_result = finished_type
	balloon_alert(user, "[I.name] added")
	qdel(I)
	return TRUE

// ---- Cans ----

/obj/item/food/canned
	package = TRUE

/obj/item/food/canned/examine(mob/user)
	. = ..()
	if(package)
		. += span_notice("It is closed. <b>Use it in your hand</b> to open it.")

/obj/item/food/canned/attack_self(mob/user)
	if(!package)
		return ..()
	package = FALSE
	icon_state = "[icon_state]_open"
	playsound(src, 'sound/effects/can_open1.ogg', 25, TRUE)
	balloon_alert(user, "opened")

// ---- Butter on a stick ----

/obj/item/food/butter/attackby(obj/item/I, mob/user, params)
	if(!istype(I, /obj/item/stack/rods) || type != /obj/item/food/butter)
		return ..()
	var/obj/item/stack/rods/rods = I
	if(!rods.use(1))
		return TRUE
	var/obj/item/food/butter/on_a_stick/result = new(drop_location())
	become_cooked(result)
	if(loc == user)
		user.temporarilyRemoveItemFromInventory(src)
		user.put_in_hands(result)
	to_chat(user, span_notice("You stick the rod into the stick of butter."))
	qdel(src)
	return TRUE

/obj/item/food/butter/on_a_stick/make_processable()
	return

// ---- Donk-pockets ----

/obj/item/reagent_containers/food/snacks/donkpocket
	/// What this turns into when heated
	var/warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm
	/// Is that a good thing?
	var/positive_result = TRUE
	var/baking_time_short = 25 SECONDS
	var/baking_time_long = 30 SECONDS
	/// How much medicine the heated version gets
	var/omnizine_to_add = 6

/obj/item/reagent_containers/food/snacks/donkpocket/warm
	// Heating them again burns them
	warm_type = /obj/item/reagent_containers/food/snacks/badrecipe
	positive_result = FALSE
	baking_time_short = 10 SECONDS
	baking_time_long = 15 SECONDS
	omnizine_to_add = 0

/obj/item/reagent_containers/food/snacks/donkpocket/spicy
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/spicy

/obj/item/reagent_containers/food/snacks/donkpocket/teriyaki
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/teriyaki

/obj/item/reagent_containers/food/snacks/donkpocket/pizza
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/pizza

/obj/item/reagent_containers/food/snacks/donkpocket/honk
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/honk

/obj/item/reagent_containers/food/snacks/donkpocket/berry
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/berry

/obj/item/reagent_containers/food/snacks/donkpocket/gondola
	warm_type = /obj/item/reagent_containers/food/snacks/donkpocket/warm/gondola

// ---- Ready-Donks ----

/obj/item/food/ready_donk
	/// What this turns into when heated
	var/warm_type = /obj/item/food/ready_donk/warm
	/// What heating it adds
	var/list/added_reagents = list(/datum/reagent/medicine/tricordrazine = 3)

/obj/item/food/ready_donk/warm/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/badrecipe, rand(15 SECONDS, 20 SECONDS), FALSE)

/obj/item/food/ready_donk/warm/make_microwaveable()
	return

/obj/item/food/ready_donk/mac_n_cheese
	warm_type = /obj/item/food/ready_donk/warm/mac_n_cheese

/obj/item/food/ready_donk/donkhiladas
	warm_type = /obj/item/food/ready_donk/warm/donkhiladas

/obj/item/food/ready_donk/nachos_grandes
	warm_type = /obj/item/food/ready_donk/warm/nachos_grandes

/obj/item/food/ready_donk/donkrange_chicken
	warm_type = /obj/item/food/ready_donk/warm/donkrange_chicken

/obj/item/food/ready_donk/salisbury_steak
	warm_type = /obj/item/food/ready_donk/warm/salisbury_steak

/obj/item/food/ready_donk/country_chicken
	warm_type = /obj/item/food/ready_donk/warm/country_chicken

// ---- Eggs are cracked into batter ----

/obj/item/reagent_containers/food/snacks/egg
	// Without plain nutriment, or ground eggs would turn milk and flour into gravy instead of pancake batter
	list_reagents = list(/datum/reagent/consumable/eggyolk = 2, /datum/reagent/consumable/eggwhite = 4)

// ---- Pickled things ----

/datum/crafting_recipe/food/pickle
	name = "Pickles"
	reqs = list(/obj/item/food/grown/cucumber = 1, /datum/reagent/consumable/vinegar = 5, /datum/reagent/consumable/sodiumchloride = 1)
	result = /obj/item/food/pickle
	category = CAT_MISCFOOD

/datum/crafting_recipe/food/steeped_mushrooms
	name = "Steeped mushrooms"
	reqs = list(/obj/item/reagent_containers/food/snacks/grown/mushroom = 1, /datum/reagent/consumable/vinegar = 5)
	result = /obj/item/food/steeped_mushrooms
	category = CAT_LIZARD

// ---- Potatoes are cut into wedges ----

/obj/item/reagent_containers/food/snacks/grown/potato/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/grown/potato/wedges, 1, 1.5 SECONDS, table_required = TRUE, action_verb = "Cut")
