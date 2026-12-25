// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: egg.dm

/obj/item/food/egg
	parent_type = /obj/item/reagent_containers/food/snacks/egg
	slice_path = null
	slices_num = 0
	name = "egg"
	desc = "An egg!"
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg"
	list_reagents = list(/datum/reagent/consumable/eggyolk = 2, /datum/reagent/consumable/eggwhite = 4)
	foodtypes = MEAT | RAW
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/egg/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/boiledegg, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE)

/obj/item/food/egg/make_microwaveable()
	microwave_result = /obj/item/reagent_containers/food/snacks/boiledegg

/obj/item/food/egg/organic
	name = "organic egg"
	desc = "A 100% natural egg from the best hens."

/obj/item/food/egg/rotten
	foodtypes = GROSS

/obj/item/food/egg/rotten/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/boiledegg/rotten, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE)

/obj/item/food/egg/rotten/make_microwaveable()
	microwave_result = /obj/item/food/boiledegg/rotten

/obj/item/food/egg/blue
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-blue"

/obj/item/food/egg/green
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-green"

/obj/item/food/egg/mime
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-mime"

/obj/item/food/egg/orange
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-orange"

/obj/item/food/egg/purple
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-purple"

/obj/item/food/egg/rainbow
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-rainbow"

/obj/item/food/egg/red
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-red"

/obj/item/food/egg/yellow
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg-yellow"

/obj/item/food/egg/penguin_egg
	icon = 'ntf_modular/icons/obj/food/misc_food.dmi'
	icon_state = "penguin_egg"

/obj/item/food/rawegg
	name = "raw egg"
	desc = "Supposedly good for you, if you can stomach it. Better fried."
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "rawegg"
	bitesize = 1
	tastes = list("raw egg" = 6, "sliminess" = 1)
	foodtypes = MEAT | RAW
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/rawegg/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/friedegg, rand(20 SECONDS, 35 SECONDS), TRUE, FALSE)

/obj/item/food/boiledegg
	parent_type = /obj/item/reagent_containers/food/snacks/boiledegg
	slice_path = null
	slices_num = 0
	name = "boiled egg"
	desc = "A hard boiled egg."
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "egg"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("egg" = 1)
	foodtypes = MEAT | BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/eggsausage
	name = "egg with sausage"
	desc = "A good egg with a side of sausages."
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "eggsausage"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment = 4,
	)
	foodtypes = MEAT | FRIED | BREAKFAST
	tastes = list("egg" = 4, "meat" = 4)
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/boiledegg/rotten
	tastes = list("rotten egg" = 1)
	foodtypes = GROSS

/obj/item/food/benedict
	name = "eggs benedict"
	desc = "There is only one egg on this, how rude."
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "benedict"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment = 3,
	)
	w_class = WEIGHT_CLASS_SMALL
	tastes = list(
		"egg" = 1,
		"bacon" = 1,
		"bun" = 1,
	)
	foodtypes = MEAT|BREAKFAST|GRAIN|FRIED
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/eggwrap
	name = "egg wrap"
	desc = "The precursor to Pigs in a Blanket."
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "eggwrap"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/vitamin = 3,
	)
	tastes = list("egg" = 1)
	foodtypes = MEAT|VEGETABLES|FRIED
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/egg/gland
	desc = "An egg! It looks weird..."

/obj/item/food/egg/fertile
	name = "fertile-looking egg"
	desc = "An egg! It looks fertilized.\nQuite how you can tell this just by looking at it is a mystery."

/obj/item/food/friedegg
	parent_type = /obj/item/reagent_containers/food/snacks/friedegg
	slice_path = null
	slices_num = 0
	name = "fried egg"
	desc = "A fried egg. Would go well with a touch of salt and pepper."
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "friedegg"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/eggyolk = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	bitesize = 1
	tastes = list("egg" = 4)
	foodtypes = MEAT | FRIED | BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/spore_sack
	name = "spore sack"
	desc = "A spore sack. blobby and gooey!"
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "spore_sack"
	base_icon_state = "spore_sack"
	list_reagents = list(
		/datum/reagent/consumable/eggyolk = 4,
		/datum/reagent/toxin/spore = 4,
		/datum/reagent/consumable/eggwhite = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("sliminess" = 4, "blob" = 2)
	foodtypes = MEAT | RAW | TOXIC
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/spore_sack/Initialize(mapload)
	. = ..()
	if(prob(50))
		icon_state = "[base_icon_state]2"

/obj/item/food/spore_sack/independent
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	icon_state = "spore_sack_independent"
	base_icon_state = "spore_sack_independent"

/obj/item/food/friedegg/spore
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	name = "fried spore"
	desc = "A fried blob spore. Would go well with a dab of cold sauce."
	icon_state = "friedspore"
	list_reagents = list(/datum/reagent/consumable/nutriment/peptides = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("blob" = 4, "level 5 biohazard" = 2)

/obj/item/food/rawegg/spore
	icon = 'ntf_modular/icons/obj/food/egg.dmi'
	name = "burst spore"
	desc = "Is this the ant egg everyone is always talking about? Better fried."
	icon_state = "burstspore"
	tastes = list("sliminess" = 4, "blob" = 2)

/obj/item/food/rawegg/spore/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/friedegg/spore, rand(15 SECONDS, 25 SECONDS), TRUE, FALSE)
