// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: pastries.dm

/obj/item/food/muffin
	parent_type = /obj/item/reagent_containers/food/snacks/muffin
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "muffin"
	desc = "A delicious and spongy little cake."
	icon_state = "muffin"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("muffin" = 1)
	foodtypes = GRAIN|DAIRY|SUGAR|BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/muffin/berry
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "berry muffin"
	icon_state = "berrymuffin"
	desc = "A delicious and spongy little cake, with berries."
	tastes = list("muffin" = 3, "berry" = 1)
	foodtypes = GRAIN|DAIRY|SUGAR|BREAKFAST|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/muffin/booberry
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "booberry muffin"
	icon_state = "berrymuffin"
	desc = "My stomach is a graveyard! No living being can quench my bloodthirst!"
	tastes = list("muffin" = 3, "spookiness" = 1)
	foodtypes = GRAIN|DAIRY|SUGAR|BREAKFAST|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/muffin/moffin
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "moffin"
	icon_state = "moffin_1"
	base_icon_state = "moffin"
	desc = "A delicious and spongy little cake."
	tastes = list(
		"muffin" = 3,
		"dust" = 1,
		"lint" = 1,
	)
	foodtypes = CLOTH|DAIRY|GRAIN|SUGAR|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/muffin/moffin/Initialize(mapload)
	. = ..()
	icon_state = "[base_icon_state]_[rand(1, 3)]"

/obj/item/food/cookie
	parent_type = /obj/item/reagent_containers/food/snacks/cookie
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "cookie"
	desc = "COOKIE!!!"
	icon_state = "COOKIE!!!"
	bitesize = 1
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("cookie" = 1)
	foodtypes = GRAIN | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/food/cookie/sleepy
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/toxin/chloralhydrate = 10)

/obj/item/food/cookie/sugar
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "sugar cookie"
	desc = "Just like your little sister used to make."
	icon_state = "sugarcookie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/sugar = 6)
	tastes = list("sweetness" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/chococornet
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "chocolate cornet"
	desc = "Which side's the head, the fat end or the thin end?"
	icon_state = "chococornet"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("biscuit" = 3, "chocolate" = 1)
	foodtypes = JUNKFOOD|GRAIN|DAIRY|SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cookie/oatmeal
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "oatmeal cookie"
	desc = "The best of both cookie and oat."
	icon_state = "oatmealcookie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("cookie" = 2, "oat" = 1)
	foodtypes = GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cookie/raisin
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "raisin cookie"
	desc = "Why would you put raisins on a cookie?"
	icon_state = "raisincookie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("cookie" = 1, "raisins" = 1)
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/khachapuri
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "khachapuri"
	desc = "Bread with egg and cheese?"
	icon_state = "khachapuri"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 11,
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"bread" = 1,
		"egg" = 1,
		"cheese" = 1,
	)
	foodtypes = GRAIN | MEAT | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cherrycupcake
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "cherry cupcake"
	desc = "A sweet cupcake with cherry bits."
	icon_state = "cherrycupcake"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("cake" = 3, "cherry" = 1)
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cherrycupcake/blue
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "blue cherry cupcake"
	desc = "Blue cherries inside a delicious cupcake."
	icon_state = "bluecherrycupcake"
	tastes = list("cake" = 3, "blue cherry" = 1)
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/jupitercupcake
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "jupiter-cup-cake"
	desc = "A static dessert."
	icon_state = "jupitercupcake"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/caramel = 3,
		/datum/reagent/consumable/liquidelectricity/enriched = 3,
	)
	tastes = list(
		"cake" = 3,
		"caramel" = 2,
		"zap" = 1,
	)
	foodtypes = GRAIN|DAIRY|VEGETABLES|SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/honeybun
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "honey bun"
	desc = "A sticky pastry bun glazed with honey."
	icon_state = "honeybun"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/honey = 6)
	tastes = list("pastry" = 1, "sweetness" = 1)
	foodtypes = GRAIN|DAIRY|SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cannoli
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "cannoli"
	desc = "A Sicilian treat that makes you into a wise guy."
	icon_state = "cannoli"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("pastry" = 1)
	foodtypes = GRAIN | DAIRY | SUGAR
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/icecream
	name = "waffle cone"
	desc = "Delicious waffle cone, but no ice cream."
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	icon_state = "icecream_cone_waffle"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("cream" = 2, "waffle" = 1)
	bitesize = 4
	foodtypes = DAIRY | SUGAR | GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2
	volume = 10
	max_scoops = 3

/obj/item/food/icecream/chocolate
	icon = 'ntf_modular/icons/obj/service/kitchen.dmi'
	name = "chocolate cone"
	desc = "Delicious chocolate cone, but no ice cream."
	icon_state = "icecream_cone_chocolate"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/coco = 1)

/obj/item/food/icecream/korta
	name = "korta cone"
	desc = "Delicious lizard-friendly cone, but no ice cream."
	foodtypes = NUTS | SUGAR

/obj/item/food/cookie/peanut_butter
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "peanut butter cookie"
	desc = "A tasty, chewy peanut butter cookie."
	icon_state = "peanut_butter_cookie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/peanut_butter = 5)
	tastes = list("peanut butter" = 2, "cookie" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/raw_brownie_batter
	name = "raw brownie batter"
	desc = "A sticky mixture of raw brownie batter, cook it in the oven!"
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "raw_brownie_batter"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("raw brownie batter" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/raw_brownie_batter/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/brownie_sheet, rand(20 SECONDS, 30 SECONDS), TRUE, TRUE)

/obj/item/food/brownie_sheet
	name = "brownie sheet"
	desc = "An uncut sheet of cooked brownie, use a knife to cut it!."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "brownie_sheet"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/sugar = 12)
	tastes = list("brownie" = 1, "chocolatey goodness" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/brownie_sheet/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/brownie, 4, 3 SECONDS, table_required = TRUE,  action_verb = "Slice")

/obj/item/food/brownie
	name = "brownie"
	desc = "A square slice of delicious, chewy brownie. Often the target of potheads."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "brownie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sugar = 3)
	tastes = list("brownie" = 1, "chocolatey goodness" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/peanut_butter_brownie_batter
	name = "raw peanut butter brownie batter"
	desc = "A sticky mixture of raw peanut butter brownie batter, cook it in the oven!"
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "peanut_butter_brownie_batter"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/peanut_butter = 4,
	)
	tastes = list("raw brownie batter" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|BREAKFAST|NUTS
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/peanut_butter_brownie_batter/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/peanut_butter_brownie_sheet, rand(20 SECONDS, 30 SECONDS), TRUE, TRUE)

/obj/item/food/peanut_butter_brownie_sheet
	name = "peanut butter brownie sheet"
	desc = "An uncut sheet of cooked peanut butter brownie, use a knife to cut it!"
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "peanut_butter_brownie_sheet"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 24,
		/datum/reagent/consumable/sugar = 16,
		/datum/reagent/consumable/peanut_butter = 20,
	)
	tastes = list(
		"brownie" = 1,
		"chocolatey goodness" = 1,
		"peanut butter" = 1,
	)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|BREAKFAST|NUTS
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/peanut_butter_brownie_sheet/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/peanut_butter_brownie, 4, 3 SECONDS, table_required = TRUE,  action_verb = "Slice")

/obj/item/food/peanut_butter_brownie
	name = "peanut butter brownie"
	desc = "A square slice of delicious, chewy peanut butter brownie. Often the target of potheads."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "peanut_butter_brownie"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/sugar = 4,
		/datum/reagent/consumable/peanut_butter = 5,
	)
	tastes = list("brownie" = 1, "chocolatey goodness" = 1)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|BREAKFAST|NUTS
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/crunchy_peanut_butter_tart
	name = "crunchy peanut butter tart"
	desc = "A miniature pie with a peanut butter filling, creamy icing, and topping of chopped nuts."
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	icon_state = "crunchy_peanut_butter_tart"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/sugar = 6,
		/datum/reagent/consumable/peanut_butter = 5,
	)
	tastes = list(
		"peanut butter" = 1,
		"peanuts" = 1,
		"cream" = 1,
	)
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|NUTS
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cookie/chocolate_chip_cookie
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "chocolate chip cookie"
	desc = "A delightful-smelling chocolate chip cookie. Where's the milk?"
	icon_state = "COOKIE!!!"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("soft cookie" = 2, "chocolate" = 3)
	foodtypes = GRAIN | SUGAR | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cookie/snickerdoodle
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "snickerdoodle"
	desc = "A soft cookie made from vanilla and cinnamon."
	icon_state = "snickerdoodle"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("soft cookie" = 2, "vanilla" = 3)
	foodtypes = GRAIN | SUGAR | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cookie/macaron
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "macaron"
	desc = "A sandwich-like confectionary with a soft cookie shell and a creamy meringue center."
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	icon_state = "macaron_1"
	base_icon_state = "macaron"
	tastes = list("wafer" = 2, "creamy meringue" = 3)
	foodtypes = GRAIN | SUGAR | DAIRY
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cookie/macaron/Initialize(mapload)
	. = ..()
	icon_state = "[base_icon_state]_[rand(1, 4)]"

/obj/item/food/cookie/thumbprint_cookie
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "thumbprint cookie"
	desc = "A cookie with a thumb-sized indent in the middle made for fillings. This one is filled with cherry jelly"
	icon_state = "thumbprint_cookie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("cookie" = 2, "cherry jelly" = 3)
	foodtypes = GRAIN|DAIRY|SUGAR|FRUIT
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3
