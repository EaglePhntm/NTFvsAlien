// Snacks and pizza boxes of tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27, that are a surprise to open

/// Makes this taste, look and feed like one of the given kinds of snack
/obj/item/reagent_containers/food/snacks/proc/copy_flavour(flavour)
	var/obj/item/reagent_containers/food/snacks/sample = new flavour(null)
	name = sample.name
	desc = sample.desc
	icon_state = sample.icon_state
	trash = sample.trash
	tastes = sample.tastes?.Copy()
	list_reagents = sample.list_reagents?.Copy()
	qdel(sample)

/obj/item/food/peanuts/random/Initialize(mapload)
	copy_flavour(pick(subtypesof(/obj/item/food/peanuts) - list(/obj/item/food/peanuts/random, /obj/item/food/peanuts/ban_appeal)))
	return ..()

/obj/item/food/cnds/random/Initialize(mapload)
	copy_flavour(pick(subtypesof(/obj/item/food/cnds) - /obj/item/food/cnds/random))
	return ..()

/obj/item/food/cornchips/random/Initialize(mapload)
	copy_flavour(pick(subtypesof(/obj/item/food/cornchips) - /obj/item/food/cornchips/random))
	return ..()

/obj/item/food/sticko/random/Initialize(mapload)
	copy_flavour(pick(subtypesof(/obj/item/food/sticko) - /obj/item/food/sticko/random))
	return ..()

/obj/item/food/shok_roks/random/Initialize(mapload)
	copy_flavour(pick(subtypesof(/obj/item/food/shok_roks) - /obj/item/food/shok_roks/random))
	return ..()

// ---- Pizza boxes ----

/// This box always holds the favourite pizza of whoever opens it. Only admins have it, like on tgstation
/obj/item/pizzabox/infinite
	boxtag = "Your Favourite"
	/// Every pizza it can hold, by how likely it is to be somebody's favourite
	var/static/list/pizza_types = list(
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/meatpizza = 10,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/mushroompizza = 10,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/margherita = 10,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/sassysage = 8,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/vegetablepizza = 8,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple = 5,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/donkpocket = 3,
		/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/dank = 1,
	)
	/// The favourite of everybody who opened one
	var/static/list/favourites = list()

/obj/item/pizzabox/infinite/attack_self(mob/user)
	if(!open && !length(boxes) && user.ckey)
		if(!favourites[user.ckey])
			favourites[user.ckey] = pickweight(pizza_types)
		var/favourite = favourites[user.ckey]
		if(pizza?.type != favourite)
			QDEL_NULL(pizza)
			pizza = new favourite(src)
			to_chat(user, span_notice("Another pizza immediately appears in the box, what the hell?"))
	return ..()

/// Looks like any other pizza box, until it's opened
/obj/item/pizzabox/bomb
	/// Set once somebody opens it
	var/triggered = FALSE
	var/fuse = 5 SECONDS

/obj/item/pizzabox/bomb/Initialize(mapload)
	. = ..()
	var/obj/item/pizzabox/disguise = pick(/obj/item/pizzabox/margherita, /obj/item/pizzabox/meat, /obj/item/pizzabox/mushroom, /obj/item/pizzabox/vegetable)
	disguise = new disguise(null)
	pizza = disguise.pizza
	pizza.forceMove(src)
	disguise.pizza = null
	boxtag = disguise.boxtag
	qdel(disguise)

/obj/item/pizzabox/bomb/attack_self(mob/user)
	. = ..()
	if(!open || triggered)
		return
	triggered = TRUE
	update_appearance()
	playsound(src, 'sound/machines/triple_beep.ogg', 50, FALSE)
	user.visible_message(span_warning("[user] opens [src]. It starts beeping!"), span_userdanger("There's a bomb in this pizza box!"))
	log_bomber(user, "opened", src)
	addtimer(CALLBACK(src, PROC_REF(go_off)), fuse)

/obj/item/pizzabox/bomb/proc/go_off()
	explosion(src, light_impact_range = 2, flash_range = 3, explosion_cause = src)
	qdel(src)

/obj/item/pizzabox/bomb/update_overlays()
	. = ..()
	if(open && triggered)
		. += mutable_appearance('ntf_modular/icons/obj/food/pizzabox_bomb.dmi', "pizzabox_open_bomb_active")
