// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

/obj/item/food/monkeycube
	parent_type = /obj/item/reagent_containers/food/snacks/monkeycube
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "monkey cube"
	desc = "Just add water!"
	icon_state = "monkeycube"
	bitesize = 12
	list_reagents = list(/datum/reagent/consumable/nutriment = 10)
	tastes = list("the jungle" = 1, "bananas" = 1)
	foodtypes = MEAT | SUGAR
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/monkeycube/chicken
	monkey_type = /mob/living/simple_animal/chicken
	name = "chicken cube"
	desc = "A new Nanotrasen classic, the chicken cube. Tastes like everything!"
	bitesize = 20
	list_reagents = list(/datum/reagent/consumable/eggyolk = 30, /datum/reagent/medicine/tricordrazine = 1)
	tastes = list(
		"chicken" = 1,
		"the country" = 1,
		"chicken bouillon" = 1,
	)

/obj/item/food/monkeycube/bee
	monkey_type = /mob/living/simple_animal/hostile/bee
	name = "bee cube"
	desc = "We were sure it was a good idea. Just add water."
	bitesize = 20
	list_reagents = list(
		/datum/reagent/consumable/honey = 10,
		/datum/reagent/toxin = 5,
		/datum/reagent/medicine/tricordrazine = 1,
	)
	tastes = list(
		"buzzing" = 1,
		"honey" = 1,
		"regret" = 1,
	)

/obj/item/food/monkeycube/random
	name = "monster cube"
	desc = "A cube that, when water is added, creates a random creature. Who knows what's inside?"
	list_reagents = list(/datum/reagent/toxin = 15, /datum/reagent/medicine/tricordrazine = 1)

/obj/item/food/monkeycube/random/Initialize(mapload)
	. = ..()
	monkey_type = pick(
		/mob/living/simple_animal/cat,
		/mob/living/simple_animal/corgi,
		/mob/living/simple_animal/cow,
		/mob/living/simple_animal/chick,
		/mob/living/simple_animal/crab,
		/mob/living/simple_animal/lizard,
		/mob/living/simple_animal/mouse,
		/mob/living/simple_animal/mothroach,
		/mob/living/simple_animal/hostile/retaliate/goat,
		/mob/living/simple_animal/hostile/bear,
		/mob/living/simple_animal/hostile/carp,
	)

/// Any water does, not just a sink
/obj/item/reagent_containers/food/snacks/monkeycube/attackby(obj/item/I, mob/user, params)
	if(package || !istype(I, /obj/item/reagent_containers) || !I.is_open_container() || !I.reagents?.has_reagent(/datum/reagent/water, 1))
		return ..()
	I.reagents.remove_reagent(/datum/reagent/water, 1)
	to_chat(user, span_notice("You pour some water over [src]..."))
	Expand()
	return TRUE
