// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: sweets.dm

/obj/item/food/candy_corn
	parent_type = /obj/item/reagent_containers/food/snacks/candy_corn
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "candy corn"
	desc = "It's a handful of candy corn. Can be stored in a detective's hat."
	icon_state = "candy_corn"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 2)
	tastes = list("candy corn" = 1)
	foodtypes = JUNKFOOD | SUGAR
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/candy_corn/prison
	name = "desiccated candy corn"
	desc = "If this candy corn were any harder Security would confiscate it for being a potential shiv."
	tastes = list("bitter wax" = 1)
	foodtypes = GROSS

/obj/item/food/ant_candy
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "ant candy"
	desc = "A colony of ants suspended in hardened sugar. Those things are dead, right?"
	icon_state = "ant_pop"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/consumable/sugar = 5,
	)
	tastes = list("candy" = 1, "insects" = 1)
	foodtypes = JUNKFOOD | SUGAR | BUGS
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/virtual_chocolate
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "virtual chocolate bar"
	desc = "Digital food only gives off the sensation of eating... without any of the nutritional benefits."
	icon_state = "virtual_chocolate"
	tastes = list("nothing" = 1)
	foodtypes = NONE
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/chococoin
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "chocolate coin"
	desc = "A completely edible but non-flippable festive coin."
	icon_state = "chococoin"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/sugar = 1,
	)
	tastes = list("chocolate" = 1)
	foodtypes = JUNKFOOD | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/fudgedice
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "fudge dice"
	desc = "A little cube of chocolate that tends to have a less intense taste if you eat too many at once."
	icon_state = "chocodice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/sugar = 1,
	)
	tastes = list("fudge" = 1)
	foodtypes = JUNKFOOD | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/chocoorange
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "chocolate orange"
	desc = "A festive chocolate orange."
	icon_state = "chocoorange"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/sugar = 1)
	tastes = list("chocolate" = 3, "oranges" = 1)
	foodtypes = JUNKFOOD|FRUIT|SUGAR|ORANGES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/bonbon
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "bon bon"
	desc = "A tiny and sweet chocolate."
	icon_state = "tiny_chocolate"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/sugar = 1,
		/datum/reagent/consumable/coco = 1,
	)
	tastes = list("chocolate" = 1)
	foodtypes = JUNKFOOD|SUGAR
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/bonbon/caramel_truffle
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "caramel truffle"
	desc = "A bite-sized chocolate truffle with a chewy caramel filling."
	icon_state = "caramel_truffle"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("chocolate" = 1, "chewy caramel" = 1)
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/bonbon/chocolate_truffle
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "chocolate truffle"
	desc = "A bite-sized chocolate truffle with a rich chocolate mousse filling."
	icon_state = "chocolate_truffle"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)

/obj/item/food/bonbon/peanut_truffle
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "peanut truffle"
	desc = "A bite-sized chocolate truffle with crunchy peanuts mixed in."
	icon_state = "peanut_truffle"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("chocolate" = 1, "peanuts" = 1)
	foodtypes = SUGAR|JUNKFOOD|NUTS
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/bonbon/peanut_butter_cup
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "peanut butter cup"
	desc = "An ultra-sweet chocolate treat with a savory peanut butter filling."
	icon_state = "peanut_butter_cup"
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("chocolate" = 1, "peanut butter" = 1)
	foodtypes = SUGAR|JUNKFOOD|NUTS
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/bubblegum
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "bubblegum"
	desc = "A rubbery strip of gum. Not exactly filling, but it keeps you busy."
	icon_state = "bubblegum"
	color = "#E48AB5"
	list_reagents = list(/datum/reagent/consumable/sugar = 5)
	tastes = list("candy" = 1)
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/bubblegum/nicotine
	name = "nicotine gum"
	list_reagents = list(/datum/reagent/nicotine = 10, /datum/reagent/consumable/menthol = 5)
	tastes = list("mint" = 1)
	color = "#60A584"

/obj/item/food/bubblegum/happiness
	name = "HP+ gum"
	desc = "A rubbery strip of gum. It smells funny."
	tastes = list("paint thinner" = 1)
	color = "#EE35FF"

/obj/item/food/bubblegum/bubblegum
	name = "bubblegum gum"
	desc = "A rubbery strip of gum. You don't feel like eating it is a good idea."
	color = "#913D3D"
	list_reagents = list(/datum/reagent/blood = 15)
	tastes = list("hell" = 1, "people" = 1)

/obj/item/food/gumball
	name = "gumball"
	desc = "A colorful, sugary gumball."
	icon = 'ntf_modular/icons/obj/food/lollipop.dmi'
	icon_state = "gumball"
	list_reagents = list(/datum/reagent/consumable/sugar = 5)
	tastes = list("candy")
	foodtypes = JUNKFOOD
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/lollipop
	parent_type = /obj/item/reagent_containers/food/snacks/lollipop
	slice_path = null
	slices_num = 0
	name = "lollipop"
	desc = "A delicious lollipop. Makes for a great Valentine's present."
	icon = 'ntf_modular/icons/obj/food/lollipop.dmi'
	icon_state = "lollipop_stick"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/iron = 10,
		/datum/reagent/consumable/sugar = 5,
		/datum/reagent/medicine/tricordrazine = 2,
	)
	tastes = list("candy" = 1)
	foodtypes = JUNKFOOD | SUGAR
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/lollipop/cyborg
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/iron = 10,
		/datum/reagent/consumable/sugar = 5,
	)

/obj/item/food/spiderlollipop
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "spider lollipop"
	desc = "Still gross, but at least it has a mountain of sugar on it."
	icon_state = "spiderlollipop"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/toxin = 1,
		/datum/reagent/iron = 10,
		/datum/reagent/consumable/sugar = 5,
		/datum/reagent/medicine/tricordrazine = 2,
	)
	tastes = list("cobwebs" = 1, "sugar" = 2)
	foodtypes = JUNKFOOD|SUGAR|MEAT|BUGS
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/swirl_lollipop
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "swirl lollipop"
	desc = "A massive rainbow swirlled lollipop. Said to contain extra sugar."
	icon_state = "swirl_lollipop"
	list_reagents = list(/datum/reagent/consumable/sugar = 30, /datum/reagent/medicine/tricordrazine = 2)
	tastes = list("whimsical joy" = 1, "sugar" = 2)
	foodtypes = JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1
