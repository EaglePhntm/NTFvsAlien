// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: cake.dm

/obj/item/food/cake
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	bitesize = 3
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list("cake" = 1)
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/cake/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/food/cakeslice
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("cake" = 1)
	foodtypes = GRAIN | DAIRY
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/cake/plain
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "plain cake"
	desc = "A plain cake, not a lie."
	icon_state = "plaincake"
	list_reagents = list(/datum/reagent/consumable/nutriment = 30, /datum/reagent/consumable/nutriment/vitamin = 7)
	tastes = list("sweetness" = 2, "cake" = 5)
	foodtypes = GRAIN | DAIRY | SUGAR
	slice_type = /obj/item/food/cakeslice/plain
	var/cake_holder = /obj/item/food/cake/empty

/obj/item/food/cake/plain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, cake_holder, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 16)

/obj/item/food/cake/plain/vegan
	name = "vegan plain cake"
	desc = "A plain vegan cake, not a lie."
	tastes = list("cake" = 5)
	foodtypes = GRAIN
	cake_holder = /obj/item/food/cake/empty/vegan
	slice_type = /obj/item/food/cakeslice/plain/vegan

/obj/item/food/cakeslice/plain/vegan
	name = "plain vegan cake slice"
	desc = "Just a slice of vegan cake, it is enough for everyone."
	tastes = list("cake" = 5)
	foodtypes = GRAIN

/obj/item/food/cakeslice/plain
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "plain cake slice"
	desc = "Just a slice of cake, it is enough for everyone."
	icon_state = "plaincake_slice"
	tastes = list("sweetness" = 2, "cake" = 5)
	foodtypes = GRAIN | DAIRY | SUGAR

/obj/item/food/cake/empty
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "cake"
	desc = "A custom cake made by an insane chef."
	icon_state = "cake_custom"
	foodtypes = GRAIN | DAIRY | SUGAR
	slice_type = /obj/item/food/cakeslice/empty

/obj/item/food/cakeslice/empty
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "cake slice"
	desc = "A slice of custom cake, made by an insane chef."
	icon_state = "cake_custom_slice"
	foodtypes = GRAIN | DAIRY | SUGAR

/obj/item/food/cakeslice/empty/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 16)

/obj/item/food/cake/empty/vegan
	name = "vegan cake"
	desc = "A custom vegan cake made by an really insane chef."
	foodtypes = GRAIN
	slice_type = /obj/item/food/cakeslice/empty/vegan

/obj/item/food/cakeslice/empty/vegan
	name = "vegan cake slice"
	desc = "A slice of custom vegan cake, made by an really insane chef."
	foodtypes = GRAIN

/obj/item/food/cakeslice/slimecake
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "slime cake slice"
	desc = "A slice of slime cake."
	icon_state = "slimecake_slice"
	tastes = list(
		"cake" = 5,
		"sweetness" = 1,
		"slime" = 1,
	)
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cakeslice/berry_vanilla_cake
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "blackberry and strawberry vanilla cake slice"
	desc = "Just a slice of cake  filled with assortment of blackberries and strawberries!"
	icon_state = "blackbarry_strawberries_cake_vanilla_slice"
	tastes = list(
		"blackberry" = 2,
		"strawberries" = 2,
		"vanilla" = 2,
		"sweetness" = 2,
		"cake" = 3,
	)
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cake/berry_chocolate_cake
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "strawberry chocolate cake"
	desc = "A chocolate cake with five strawberries on top. For some reason, this configuration of cake is particularly aesthetically pleasing to AIs in SELF."
	icon_state = "liars_cake"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 20,
		/datum/reagent/consumable/nutriment/vitamin = 5,
		/datum/reagent/consumable/coco = 5,
	)
	tastes = list(
		"blackberry" = 2,
		"strawberries" = 2,
		"chocolate" = 2,
		"sweetness" = 2,
		"cake" = 3,
	)
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	slice_type = /obj/item/reagent_containers/food/snacks/pastries/bsvcslice
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/cakeslice/trumpet
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "spaceman's cake slice"
	desc = "A spaceman's trumpet frosted cake."
	icon_state = "trumpetcakeslice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/cream = 1,
		/datum/reagent/consumable/berryjuice = 1,
	)
	tastes = list(
		"cake" = 4,
		"violets" = 2,
		"jam" = 2,
	)
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/cake/pavlova
	parent_type = /obj/item/reagent_containers/food/snacks/sliceable/pastries/pavlova
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pavlova"
	desc = "A sweet berry pavlova. Invented in New Zealand, but named after a Russian ballerina... And scientifically proven to be the best at dinner parties!"
	icon_state = "pavlova"
	tastes = list(
		"meringue" = 5,
		"creaminess" = 1,
		"berries" = 1,
	)
	foodtypes = DAIRY | FRUIT | SUGAR
	slice_type = /obj/item/reagent_containers/food/snacks/pastries/cakeslicepavlova
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cake/pavlova/nuts
	name = "pavlova with nuts"
	foodtypes = NUTS | FRUIT | SUGAR
	slice_type = /obj/item/food/cakeslice/pavlova/nuts

/obj/item/food/cakeslice/pavlova
	parent_type = /obj/item/reagent_containers/food/snacks/pastries/cakeslicepavlova
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pavlova slice"
	desc = "A cracked slice of pavlova stacked with berries. You even got it sliced in such a way that more berries ended up on your slice, how delightfully devilish."
	icon_state = "pavlova_slice"
	tastes = list(
		"meringue" = 5,
		"creaminess" = 1,
		"berries" = 1,
	)
	foodtypes = DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cakeslice/pavlova/nuts
	foodtypes = NUTS | FRUIT | SUGAR

/obj/item/food/cake/plum
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "plum cake"
	desc = "A cake centred with Plums."
	icon_state = "plumcake"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list(
		"cake" = 5,
		"sweetness" = 1,
		"plum" = 2,
	)
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	slice_type = /obj/item/food/cakeslice/plum
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cakeslice/plum
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "plum cake slice"
	desc = "A slice of plum cake."
	icon_state = "plumcakeslice"
	tastes = list(
		"cake" = 5,
		"sweetness" = 1,
		"plum" = 2,
	)
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cake/wedding
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "wedding cake"
	desc = "An expensive, multi-tiered cake."
	icon_state = "weddingcake"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 40,
		/datum/reagent/consumable/sugar = 30,
		/datum/reagent/consumable/nutriment/vitamin = 10,
	)
	tastes = list("cake" = 3, "frosting" = 1)
	foodtypes = GRAIN | DAIRY | SUGAR
	slice_type = /obj/item/food/cakeslice/wedding
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cakeslice/wedding
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "wedding cake slice"
	desc = "Traditionally, those getting married feed each other a slice of cake."
	icon_state = "weddingcake_slice"
	tastes = list("cake" = 3, "frosting" = 1)
	foodtypes = GRAIN | DAIRY | SUGAR

/obj/item/food/cake/pineapple_cream_cake
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pineapple cream cake"
	desc = "A vibrant cake with a layer of thick cream and pineapple on top."
	icon_state = "pineapple_cream_cake"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 30,
		/datum/reagent/consumable/sugar = 15,
		/datum/reagent/consumable/nutriment/vitamin = 15,
	)
	tastes = list(
		"cake" = 2,
		"cream" = 3,
		"pineapple" = 4,
	)
	foodtypes = GRAIN | DAIRY | SUGAR | FRUIT | PINEAPPLE
	slice_type = /obj/item/food/cakeslice/pineapple_cream_cake
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cakeslice/pineapple_cream_cake
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pineapple cream cake slice"
	desc = "A vibrant cake with a layer of thick cream and pineapple on top."
	icon_state = "pineapple_cream_cake_slice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/sugar = 3,
		/datum/reagent/consumable/nutriment/vitamin = 3,
	)
	tastes = list(
		"cake" = 2,
		"cream" = 3,
		"pineapple" = 4,
	)
	foodtypes = GRAIN | DAIRY | SUGAR | FRUIT | PINEAPPLE
	crafting_complexity = FOOD_COMPLEXITY_3
