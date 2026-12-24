// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: all food files (cooking data for food that already existed here)

/obj/item/reagent_containers/food/snacks/worm
	foodtypes = GROSS | MEAT | BUGS

/obj/item/reagent_containers/food/snacks/sandwiches/bread
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_1
	slice_type = /obj/item/reagent_containers/food/snacks/sandwiches/breadslice

/obj/item/reagent_containers/food/snacks/sandwiches/bread/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/sandwiches/bread/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/bread/empty, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 8)

/obj/item/reagent_containers/food/snacks/sandwiches/breadslice
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/sandwiches/breadslice/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/griddle_toast, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/sandwiches/breadslice/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_STACK)

/obj/item/reagent_containers/food/snacks/sliceable/sandwiches/meatbread
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sandwiches/meatbreadslice
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sliceable/sandwiches/xenomeatbread
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sandwiches/xenomeatbreadslice
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sliceable/sandwiches/bananabread
	foodtypes = GRAIN | FRUIT | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sandwiches/bananabreadslice
	foodtypes = GRAIN | FRUIT | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sliceable/sandwiches/tofubread
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sandwiches/tofubreadslice
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sandwiches/creamcheesebread
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2
	slice_type = /obj/item/reagent_containers/food/snacks/sandwiches/creamcheesebreadslice
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/sandwiches/creamcheesebread/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/sandwiches/creamcheesebreadslice
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/baguette
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/plain
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/appendix
	foodtypes = GRAIN | MEAT | GORE
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/fishburger
	foodtypes = GRAIN | SEAFOOD | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/tofu
	foodtypes = GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/roburger
	foodtypes = GRAIN | TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/xeno
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/bearger
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/clown
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/mime
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/brain
	foodtypes = GRAIN | MEAT | GORE
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/ghostburger
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/red
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/orange
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/yellow
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/green
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/blue
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/purple
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/black
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/white
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/spell
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/bigbite
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/jelly
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/superbite
	foodtypes = GRAIN | MEAT | DAIRY | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/reagent_containers/food/snacks/burger/fivealarm
	foodtypes = GRAIN | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/rat
	foodtypes = GRAIN | MEAT | GORE | RAW
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/baseball
	foodtypes = GRAIN | GROSS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/baconburger
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/empoweredburger
	foodtypes = GRAIN | TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/burger/catburger
	foodtypes = GRAIN | MEAT | GORE
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/crab
	foodtypes = GRAIN | SEAFOOD
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/soylent
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sandwiches/rib
	foodtypes = GRAIN | MEAT | SUGAR | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sandwiches/mcguffin
	foodtypes = GRAIN | MEAT | BREAKFAST | FRIED
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/chicken
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/cheese
	foodtypes = GRAIN | MEAT | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/burger/crazy
	foodtypes = GRAIN | MEAT | DAIRY | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pastries/carrotcake
	foodtypes = GRAIN | DAIRY | VEGETABLES | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/carrotcakeslice
	foodtypes = GRAIN | DAIRY | VEGETABLES | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/braincake
	foodtypes = GRAIN | DAIRY | MEAT | GORE | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/braincakeslice
	foodtypes = GRAIN | DAIRY | MEAT | GORE | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/cheesecake
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/cheesecakeslice
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/orangecake
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR | ORANGES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/orangecakeslice
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR | ORANGES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/limecake
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/limecakeslice
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/lemoncake
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/lemoncakeslice
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/chocolatecake
	foodtypes = GRAIN | DAIRY | JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/chocolatecakeslice
	foodtypes = GRAIN | DAIRY | JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake
	foodtypes = GRAIN | DAIRY | JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake/make_microwaveable()
	microwave_result = /obj/item/clothing/head/cakehat

/obj/item/reagent_containers/food/snacks/pastries/birthdaycakeslice
	foodtypes = GRAIN | DAIRY | JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake/energy
	foodtypes = GRAIN | DAIRY | JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pastries/birthdaycake/energy/make_microwaveable()
	microwave_result = /obj/item/clothing/head/cakehat/energycake

/obj/item/reagent_containers/food/snacks/pastries/energycakeslice
	foodtypes = GRAIN | DAIRY | JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pastries/applecake
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/applecakeslice
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/sliceableslimecake
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3
	slice_type = /obj/item/food/cakeslice/slimecake

/obj/item/reagent_containers/food/snacks/pastries/sliceableslimecake/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/sliceable/pastries/pumpkinspicecake
	foodtypes = GRAIN|DAIRY|SUGAR|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/pumpkinspicecakesslice
	foodtypes = GRAIN|DAIRY|SUGAR|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/bsvc
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/bsvcslice
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pastries/holy_cake
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/holy_cakeslice
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sliceable/pastries/poundcake
	foodtypes = GRAIN | DAIRY | SUGAR | JUNKFOOD
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/poundcakeslice
	foodtypes = GRAIN | DAIRY | SUGAR | JUNKFOOD
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sliceable/pastries/hardware_cake
	foodtypes = GRAIN|DAIRY|SUGAR|GROSS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/hardware_cakelice
	foodtypes = GRAIN|DAIRY|SUGAR|GROSS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/vanilla_cake
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/cakeslicevanilla_slice
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/clown_cake
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/reagent_containers/food/snacks/pastries/cakesliceclown_slice
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/reagent_containers/food/snacks/sliceable/pastries/trumpet
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pastries/brioche
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/cakeslicebrioche
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sliceable/pastries/pavlova
	foodtypes = DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/cakeslicepavlova
	foodtypes = DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/fruitcake
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/pastries/cakeslicefruit
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/cheesewedge
	foodtypes = DAIRY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel
	foodtypes = DAIRY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/sliceable/cheesewheel/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/baked_cheese, rand(20 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/donkpocket
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/dankpocket
	foodtypes = GRAIN|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donkpocket/dankpocket/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/dankpocket/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/spicy
	foodtypes = VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/spicy/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/spicy/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm/spicy
	foodtypes = VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/spicy/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/spicy/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/teriyaki
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/teriyaki/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/teriyaki/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm/teriyaki
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/teriyaki/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/teriyaki/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/pizza
	foodtypes = VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/pizza/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/pizza/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm/pizza
	foodtypes = VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/pizza/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/pizza/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/honk
	foodtypes = GRAIN|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/honk/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/honk/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm/honk
	foodtypes = GRAIN|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/honk/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/honk/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/berry
	foodtypes = GRAIN|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/berry/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/berry/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm/berry
	foodtypes = GRAIN|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/berry/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/berry/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/gondola
	foodtypes = GRAIN|MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/gondola/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/gondola/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donkpocket/warm/gondola
	foodtypes = GRAIN|MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donkpocket/warm/gondola/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(baking_time_short, baking_time_long), positive_result, TRUE, list(/datum/reagent/medicine/tricordrazine = omnizine_to_add))

/obj/item/reagent_containers/food/snacks/donkpocket/warm/gondola/make_microwaveable()
	microwave_result = warm_type

/obj/item/reagent_containers/food/snacks/donut
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/normal
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/chaos
	foodtypes = GRAIN|DAIRY|JUNKFOOD|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/meat
	foodtypes = GRAIN|DAIRY|JUNKFOOD|FRIED|BREAKFAST|MEAT|GORE
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/berry
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/trumpet
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/apple
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/caramel
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/choco
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/blumpkin
	foodtypes = parent_type::foodtypes|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/bungo
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/matcha
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/laugh
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/donut/jelly
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/berry
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/trumpet
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/apple
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/caramel
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/choco
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/blumpkin
	foodtypes = parent_type::foodtypes|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/bungo
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/matcha
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/laugh
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/plain
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/trumpet
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/apple
	foodtypes = parent_type::foodtypes|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/caramel
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/choco
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/blumpkin
	foodtypes = parent_type::foodtypes|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/bungo
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/matcha
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/donut/jelly/slimejelly/laugh
	foodtypes = GRAIN|DAIRY|JUNKFOOD|SUGAR|FRIED|BREAKFAST|TOXIC
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/dough
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_0

/obj/item/reagent_containers/food/snacks/dough/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sandwiches/bread, rand(30 SECONDS, 45 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/dough/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/reagent_containers/food/snacks/sliceable/flatdough, 1, 3 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/reagent_containers/food/snacks/sliceable/flatdough
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_0

/obj/item/reagent_containers/food/snacks/sliceable/flatdough/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/pizzabread, rand(30 SECONDS, 45 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/doughslice
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_0

/obj/item/reagent_containers/food/snacks/doughslice/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/bait/doughball, 5, 3 SECONDS, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/doughslice/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/burger/bun, rand(20 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/burger/bun
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/burger/bun/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/burger/empty, CUSTOM_INGREDIENT_ICON_STACKPLUSTOP)

/obj/item/reagent_containers/food/snacks/chocolateegg
	foodtypes = JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/egg
	foodtypes = MEAT | RAW

/obj/item/reagent_containers/food/snacks/egg/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/boiledegg, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/egg/make_microwaveable()
	microwave_result = /obj/item/reagent_containers/food/snacks/boiledegg

/obj/item/reagent_containers/food/snacks/friedegg
	foodtypes = MEAT | FRIED | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/boiledegg
	foodtypes = MEAT | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/omelette
	foodtypes = MEAT | BREAKFAST | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/chawanmushi
	foodtypes = MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/frozen/icecreamsandwich
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/strawberryicecreamsandwich
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/frozen/spacefreezy
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3
	max_scoops = 3

/obj/item/reagent_containers/food/snacks/frozen/sundae
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3
	max_scoops = 3
	scoop_y = -2

/obj/item/reagent_containers/food/snacks/frozen/honkdae
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4
	max_scoops = 3
	scoop_y = -2

/obj/item/reagent_containers/food/snacks/frozen/snowcones
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/lime
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/lemon
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/apple
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/grape
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/orange
	foodtypes = FRUIT | ORANGES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/blue
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/red
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/berry
	foodtypes = FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/fruitsalad
	foodtypes = FRUIT | ORANGES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/pineapple
	foodtypes = PINEAPPLE
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/mime
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/clown
	foodtypes = SUGAR | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/soda
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/spacemountainwind
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/pwrgame
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/snowcones/honey
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/frozen/snowcones/rainbow
	foodtypes = SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/frozen/popsicle
	foodtypes = DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/frozen/popsicle/creamsicle_orange
	foodtypes = FRUIT | DAIRY | SUGAR | ORANGES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/frozen/popsicle/creamsicle_berry
	foodtypes = FRUIT | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/frozen/popsicle/jumbo
	foodtypes = DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/frozen/cornuto
	foodtypes = GRAIN|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/raw_lizard_sausage
	foodtypes = MEAT|RAW
	crafting_complexity = FOOD_COMPLEXITY_1
	dry_result = /obj/item/reagent_containers/food/snacks/lizard_sausage

/obj/item/reagent_containers/food/snacks/lizard_sausage
	foodtypes = MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/soup/shredded_lungs
	foodtypes = MEAT | VEGETABLES | GORE
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/soup/lizard_escargot
	foodtypes = MEAT|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sandwiches/emperor_roll
	foodtypes = VEGETABLES | NUTS | MEAT | GORE | SEAFOOD
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sandwiches/honey_roll
	foodtypes = VEGETABLES | NUTS | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/cubancarp
	foodtypes = VEGETABLES|GRAIN|SEAFOOD|FRIED
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/carpmeat
	foodtypes = SEAFOOD

/obj/item/reagent_containers/food/snacks/fishfingers
	foodtypes = GRAIN|SEAFOOD|FRIED
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/fishandchips
	foodtypes = SEAFOOD | VEGETABLES | FRIED
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/tofu
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/rawmeatball
	foodtypes = MEAT | RAW

/obj/item/reagent_containers/food/snacks/rawmeatball/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/meatball, rand(30 SECONDS, 40 SECONDS), TRUE)

/obj/item/reagent_containers/food/snacks/rawmeatball/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/food/raw_patty, 1, table_required = TRUE, action_verb = "Flatten")

/obj/item/reagent_containers/food/snacks/meatball
	foodtypes = MEAT
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/sausage
	foodtypes = MEAT | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sausage/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/salami, 6, 3 SECONDS, table_required = TRUE,  action_verb = "Slice")
	add_processing(TOOL_KNIFE, /obj/item/food/sausage/american, 1, 3 SECONDS, table_required = TRUE,  action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/stewedsoymeat
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/human/kabob
	foodtypes = MEAT | GORE
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/monkeykabob
	foodtypes = MEAT
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/tofukabob
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/meat
	foodtypes = MEAT | RAW
	dry_result = /obj/item/food/sosjerky/healthy

/obj/item/reagent_containers/food/snacks/meat/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/meatsteak, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/meat/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/reagent_containers/food/snacks/rawcutlet, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/meat/human
	foodtypes = MEAT | RAW | GORE
	dry_result = /obj/item/food/sosjerky/healthy

/obj/item/reagent_containers/food/snacks/meat/human/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/plain/human, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/meat/human/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/food/meat/rawcutlet/plain/human, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/meat/syntiflesh
	foodtypes = RAW | MEAT
	dry_result = /obj/item/food/sosjerky/healthy

/obj/item/reagent_containers/food/snacks/meat/syntiflesh/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/plain/synth, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/meat/syntiflesh/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/reagent_containers/food/snacks/rawcutlet, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/meat/monkey
	foodtypes = RAW | MEAT
	dry_result = /obj/item/food/sosjerky/healthy

/obj/item/reagent_containers/food/snacks/meat/monkey/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/meatsteak, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/meat/monkey/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/reagent_containers/food/snacks/rawcutlet, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/meat/corgi
	foodtypes = RAW | MEAT | GORE

/obj/item/reagent_containers/food/snacks/meat/corgi/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/meatsteak, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/meat/corgi/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/reagent_containers/food/snacks/rawcutlet, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/bearmeat
	foodtypes = RAW | MEAT

/obj/item/reagent_containers/food/snacks/bearmeat/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/bear, rand(40 SECONDS, 70 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/bearmeat/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/bear, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/meat/xeno
	foodtypes = RAW | MEAT
	dry_result = /obj/item/food/sosjerky/healthy

/obj/item/reagent_containers/food/snacks/meat/xeno/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/xeno, rand(40 SECONDS, 70 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/meat/xeno/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/xeno, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/reagent_containers/food/snacks/meatsteak
	foodtypes = MEAT
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/rawcutlet
	foodtypes = MEAT | RAW

/obj/item/reagent_containers/food/snacks/rawcutlet/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/cutlet, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/cutlet
	foodtypes = MEAT
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/tortilla
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/tortilla/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/hard_taco_shell, rand(15 SECONDS, 30 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/mexican/burrito
	foodtypes = VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/mexican/cheesyburrito
	foodtypes = VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/mexican/carneburrito
	foodtypes = VEGETABLES|GRAIN|MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/mexican/fuegoburrito
	foodtypes = VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/mexican/nachos
	foodtypes = GRAIN | FRIED
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/mexican/cheesynachos
	foodtypes = GRAIN | FRIED | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/mexican/cubannachos
	foodtypes = VEGETABLES|FRIED|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/mexican/taco
	foodtypes = MEAT | DAIRY | GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/mexican/taco/plain
	foodtypes = MEAT | DAIRY | GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/mexican/enchiladas
	foodtypes = MEAT|VEGETABLES|GRAIN
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/watermelonslice
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/watermelonslice/juice_typepath()
	return /datum/reagent/consumable/watermelonjuice

/obj/item/reagent_containers/food/snacks/hugemushroomslice
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/popcorn
	foodtypes = JUNKFOOD

/obj/item/reagent_containers/food/snacks/soydope
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/badrecipe
	foodtypes = GROSS

/obj/item/reagent_containers/food/snacks/badrecipe/make_bakeable()
	return

/obj/item/reagent_containers/food/snacks/badrecipe/make_grillable()
	return

/obj/item/reagent_containers/food/snacks/monkeycube
	foodtypes = MEAT | SUGAR

/obj/item/reagent_containers/food/snacks/baked_cheese
	foodtypes = DAIRY
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/soup/hua_mulan_congee
	foodtypes = MEAT|GRAIN|FRIED
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sandwiches/corn
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/muffin
	foodtypes = GRAIN|DAIRY|SUGAR|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/waffles
	foodtypes = GRAIN|DAIRY|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2
	max_scoops = 1
	scoop_x = -2

/obj/item/reagent_containers/food/snacks/soylentgreen
	foodtypes = MEAT|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/soylenviridians
	foodtypes = VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/rofflewaffles
	foodtypes = GRAIN|DAIRY|VEGETABLES|BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3
	max_scoops = 1
	scoop_x = -2

/obj/item/reagent_containers/food/snacks/cookie
	foodtypes = GRAIN | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/fortunecookie
	foodtypes = GRAIN|SUGAR|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/poppypretzel
	foodtypes = GRAIN|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/plumphelmetbiscuit
	foodtypes = VEGETABLES|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/cracker
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/pie
	foodtypes = GRAIN|DAIRY|SUGAR|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/pie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/berryclafoutis
	foodtypes = GRAIN|FRUIT|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/berryclafoutis/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/bearypie
	foodtypes = GRAIN|DAIRY|SUGAR|MEAT|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/pastries/bearypie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/meatpie
	foodtypes = GRAIN|DAIRY|MEAT
	crafting_complexity = FOOD_COMPLEXITY_3
	slice_type = /obj/item/food/pieslice/meatpie

/obj/item/reagent_containers/food/snacks/pastries/meatpie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/tofupie
	foodtypes = GRAIN|DAIRY|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3
	slice_type = /obj/item/food/pieslice/tofupie

/obj/item/reagent_containers/food/snacks/pastries/tofupie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/amanita_pie
	foodtypes = GRAIN|DAIRY|VEGETABLES|TOXIC|GROSS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/amanita_pie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/plump_pie
	foodtypes = GRAIN|DAIRY|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/plump_pie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/sliceable/pastries/xemeatpie
	foodtypes = MEAT|GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/applepie
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/applepieslice
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/cherrypie
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/cherrypieslice
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/pumpkinpie
	foodtypes = GRAIN|DAIRY|VEGETABLES|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/pumpkinpieslice
	foodtypes = GRAIN|DAIRY|VEGETABLES|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/appletart
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/pastries/appletart/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/grapetart
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/pastries/grapetart/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/mimetart
	foodtypes = GRAIN|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/mimetart/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/berrytart
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/berrytart/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/pastries/cocolavatart
	foodtypes = GRAIN|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pastries/cocolavatart/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/sliceable/pastries/dulcedebatata
	foodtypes = VEGETABLES | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/dulcedebatataslice
	foodtypes = VEGETABLES | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/frostypie
	foodtypes = GRAIN|DAIRY|FRUIT|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/frostypieslice
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	foodtypes = GRAIN | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pastries/baklava
	foodtypes = GRAIN|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/pastries/baklavaslice
	foodtypes = GRAIN|DAIRY|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pastries/frenchsilkpie
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pastries/frenchsilkpieslice
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/margherita
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/margheritaslice
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/margheritaslice/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/stack/sheet/pizza, 1, 1 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/reagent_containers/food/snacks/pizzapasta/margheritaslice/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 12)

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/meatpizza
	foodtypes = GRAIN | VEGETABLES| DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/meatpizzaslice
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/meatpizzaslice/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/stack/sheet/pizza, 1, 1 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/mushroompizza
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/mushroompizzaslice
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/mushroompizzaslice/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/stack/sheet/pizza, 1, 1 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/vegetablepizza
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/vegetablepizzaslice
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/vegetablepizzaslice/make_processable()
	add_processing(TOOL_ROLLINGPIN, /obj/item/stack/sheet/pizza, 1, 1 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/donkpocket
	foodtypes = GRAIN|VEGETABLES|DAIRY|JUNKFOOD
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/donkpocket/raw
	foodtypes = GRAIN|VEGETABLES|DAIRY|JUNKFOOD|RAW
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/donkpocket/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/donkpocket, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/pizzapasta/donkpocket
	foodtypes = GRAIN|VEGETABLES|DAIRY|JUNKFOOD
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/dank
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/dank/raw
	foodtypes = GRAIN | VEGETABLES | DAIRY | RAW
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/dank/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/dank, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/pizzapasta/dank
	foodtypes = GRAIN | VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/sassysage
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/sassysage/raw
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT | RAW
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/sassysage/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/sassysage, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/pizzapasta/sassysage
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT | FRUIT | PINEAPPLE
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple/raw
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT | FRUIT | PINEAPPLE | RAW
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple/raw/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/sliceable/pizzapasta/pineapple, rand(70 SECONDS, 80 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/pizzapasta/pineapple
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT | FRUIT | PINEAPPLE
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/ants
	foodtypes = GRAIN | VEGETABLES | DAIRY | BUGS
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/soup/aesirsalad
	foodtypes = VEGETABLES | FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/validsalad
	foodtypes = VEGETABLES | MEAT | FRIED
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/soup/boiledrice
	foodtypes = GRAIN | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/soup/ricepudding
	foodtypes = GRAIN | DAIRY | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sandwiches/sandwich
	foodtypes = GRAIN | VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sandwiches/cheese_sandwich
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sandwiches/cheese_sandwich/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/sandwiches/grilled_cheese_sandwich, rand(30 SECONDS, 60 SECONDS), TRUE)

/obj/item/reagent_containers/food/snacks/sandwiches/grilled_cheese_sandwich
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sandwiches/jellysandwich
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sandwiches/notasandwich
	foodtypes = GRAIN | GROSS
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sandwiches/butteredtoast
	foodtypes = GRAIN | BREAKFAST | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sandwiches/jelliedtoast
	foodtypes = GRAIN | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sandwiches/twobread
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/hotdog
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/sandwiches/blt
	foodtypes = GRAIN | MEAT | VEGETABLES | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/candy
	foodtypes = JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/sosjerky
	foodtypes = JUNKFOOD | MEAT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/chips
	foodtypes = VEGETABLES|JUNKFOOD|FRIED

/obj/item/reagent_containers/food/snacks/no_raisin
	foodtypes = JUNKFOOD | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/spacetwinkie
	foodtypes = JUNKFOOD | GRAIN | SUGAR

/obj/item/reagent_containers/food/snacks/cheesiehonkers
	foodtypes = JUNKFOOD | DAIRY | SUGAR

/obj/item/reagent_containers/food/snacks/syndicake
	foodtypes = GRAIN | FRUIT | VEGETABLES

/obj/item/reagent_containers/food/snacks/soup/wishsoup
	foodtypes = NONE

/obj/item/reagent_containers/food/snacks/soup/mammi
	foodtypes = SUGAR | DAIRY | JUNKFOOD | GRAIN
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/soup/spacylibertyduff
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/soup/amanitajelly
	foodtypes = VEGETABLES | TOXIC
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/spagetti
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_1

/// Also works in the older microwave recipes, which ask for the parent
/obj/item/reagent_containers/food/snacks/pizzapasta/raw
	parent_type = /obj/item/reagent_containers/food/snacks/pizzapasta/spagetti

/obj/item/reagent_containers/food/snacks/pizzapasta/spagetti/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/reagent_containers/food/snacks/pizzapasta/boiledspaghetti, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/pizzapasta/spagetti/make_microwaveable()
	microwave_result = /obj/item/reagent_containers/food/snacks/pizzapasta/boiledspaghetti

/obj/item/reagent_containers/food/snacks/pizzapasta/boiledspaghetti
	foodtypes = GRAIN
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/pizzapasta/boiledspaghetti/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_SCATTER, max_ingredients = 6)

/obj/item/reagent_containers/food/snacks/pizzapasta/pastatomato
	foodtypes = GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/copypasta
	foodtypes = GRAIN | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/meatballspaghetti
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/spesslaw
	foodtypes = GRAIN | MEAT
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/chowmein
	foodtypes = GRAIN | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/beefnoodle
	foodtypes = GRAIN | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/pizzapasta/butternoodles
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/pizzapasta/mac_n_cheese
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/reagent_containers/food/snacks/candy_corn
	foodtypes = JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/candiedapple
	foodtypes = JUNKFOOD | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/mint
	foodtypes = TOXIC | SUGAR

/obj/item/reagent_containers/food/snacks/chocolatebar
	foodtypes = JUNKFOOD | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/reagent_containers/food/snacks/lollipop
	foodtypes = JUNKFOOD | SUGAR

/obj/item/reagent_containers/food/snacks/eggplantparm
	foodtypes = VEGETABLES | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/reagent_containers/food/snacks/loadedbakedpotato
	foodtypes = VEGETABLES | DAIRY | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/reagent_containers/food/snacks/fries
	foodtypes = VEGETABLES | FRIED
	crafting_complexity = FOOD_COMPLEXITY_1
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/cheesyfries
	foodtypes = VEGETABLES|DAIRY|FRIED
	crafting_complexity = FOOD_COMPLEXITY_2
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/carrotfries
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_1
	dunk_amount = 10

/obj/item/reagent_containers/food/snacks/grown/ambrosiavulgaris
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/ambrosiadeus
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/apple
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/apple/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/appleslice, 5, 20, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/grown/apple/juice_typepath()
	return /datum/reagent/consumable/applejuice

/obj/item/reagent_containers/food/snacks/grown/goldapple
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/goldapple/make_processable()
	return

/obj/item/reagent_containers/food/snacks/grown/goldapple/juice_typepath()
	return /datum/reagent/consumable/applejuice

/obj/item/reagent_containers/food/snacks/grown/banana
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/banana/juice_typepath()
	return /datum/reagent/consumable/banana

/obj/item/reagent_containers/food/snacks/grown/soybeans
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/soybeans/juice_typepath()
	return /datum/reagent/consumable/soymilk

/obj/item/reagent_containers/food/snacks/grown/berries
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/berries/juice_typepath()
	return /datum/reagent/consumable/berryjuice

/obj/item/reagent_containers/food/snacks/grown/poisonberries
	foodtypes = FRUIT | TOXIC

/obj/item/reagent_containers/food/snacks/grown/poisonberries/juice_typepath()
	return /datum/reagent/consumable/poisonberryjuice

/obj/item/reagent_containers/food/snacks/grown/deathberries
	foodtypes = FRUIT | TOXIC

/obj/item/reagent_containers/food/snacks/grown/deathberries/juice_typepath()
	return /datum/reagent/consumable/poisonberryjuice

/obj/item/reagent_containers/food/snacks/grown/glowberries
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/glowberries/juice_typepath()
	return /datum/reagent/consumable/berryjuice

/obj/item/reagent_containers/food/snacks/grown/grapes
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/grapes/juice_typepath()
	return /datum/reagent/consumable/grapejuice

/obj/item/reagent_containers/food/snacks/grown/greengrapes
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/greengrapes/juice_typepath()
	return /datum/reagent/consumable/grapejuice

/obj/item/reagent_containers/food/snacks/grown/wheat
	foodtypes = GRAIN

/obj/item/reagent_containers/food/snacks/grown/wheat/grind_results()
	return list(/datum/reagent/consumable/flour = 0)

/obj/item/reagent_containers/food/snacks/grown/ricestalk
	foodtypes = GRAIN

/obj/item/reagent_containers/food/snacks/grown/ricestalk/grind_results()
	return list(/datum/reagent/consumable/rice = 0)

/obj/item/reagent_containers/food/snacks/grown/cherries
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/cherries/grind_results()
	return list(/datum/reagent/consumable/cherryjelly = 0)

/obj/item/reagent_containers/food/snacks/grown/chili
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/icepepper
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/lime
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/lime/juice_typepath()
	return /datum/reagent/consumable/limejuice

/obj/item/reagent_containers/food/snacks/grown/orange
	foodtypes = ORANGES | FRUIT

/obj/item/reagent_containers/food/snacks/grown/orange/juice_typepath()
	return /datum/reagent/consumable/orangejuice

/obj/item/reagent_containers/food/snacks/grown/lemon
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/lemon/juice_typepath()
	return /datum/reagent/consumable/lemonjuice

/obj/item/reagent_containers/food/snacks/grown/cocoapod
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/corn
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/corn/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/oven_baked_corn, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/grown/corn/make_microwaveable()
	microwave_result = /obj/item/reagent_containers/food/snacks/popcorn

/obj/item/reagent_containers/food/snacks/grown/corn/juice_typepath()
	return /datum/reagent/consumable/corn_starch

/obj/item/reagent_containers/food/snacks/grown/corn/grind_results()
	return list(/datum/reagent/consumable/cornmeal = 0, /datum/reagent/consumable/cornoil = 0)

/obj/item/reagent_containers/food/snacks/grown/eggplant
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/poppy
	foodtypes = VEGETABLES | GROSS

/obj/item/reagent_containers/food/snacks/grown/watermelon
	foodtypes = FRUIT

/obj/item/reagent_containers/food/snacks/grown/watermelon/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/reagent_containers/food/snacks/watermelonslice, 5, 20, action_verb = "Slice")

/obj/item/reagent_containers/food/snacks/grown/watermelon/juice_typepath()
	return /datum/reagent/consumable/watermelonjuice

/obj/item/reagent_containers/food/snacks/grown/mushroom
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/reishi
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/amanita
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/angel
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/libertycap
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/walkingmushroom
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/chanterelle
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/mushroom/glowshroom
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/peanut
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	foodtypes = NUTS

/obj/item/reagent_containers/food/snacks/grown/peanut/grind_results()
	return list(/datum/reagent/consumable/peanut_butter = 0)

/obj/item/reagent_containers/food/snacks/grown/potato
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/potato/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/baked_potato, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/reagent_containers/food/snacks/grown/potato/juice_typepath()
	return /datum/reagent/consumable/potato_juice

/obj/item/reagent_containers/food/snacks/grown/pumpkin
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/pumpkin/juice_typepath()
	return /datum/reagent/consumable/pumpkinjuice

/obj/item/reagent_containers/food/snacks/grown/cabbage
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/carrot
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/carrot/juice_typepath()
	return /datum/reagent/consumable/carrotjuice

/obj/item/reagent_containers/food/snacks/grown/whitebeet
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/sugarcane
	foodtypes = VEGETABLES | SUGAR

/obj/item/reagent_containers/food/snacks/grown/tomato
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/tomato/juice_typepath()
	return /datum/reagent/consumable/tomatojuice

/obj/item/reagent_containers/food/snacks/grown/tomato/grind_results()
	return list(/datum/reagent/consumable/ketchup = 0)

/obj/item/reagent_containers/food/snacks/grown/bloodtomato
	foodtypes = VEGETABLES | GORE

/obj/item/reagent_containers/food/snacks/grown/bloodtomato/juice_typepath()
	return /datum/reagent/consumable/tomatojuice

/obj/item/reagent_containers/food/snacks/grown/bloodtomato/grind_results()
	return list(/datum/reagent/consumable/ketchup = 0, /datum/reagent/blood = 0)

/obj/item/reagent_containers/food/snacks/grown/bluetomato
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/bluetomato/juice_typepath()
	return /datum/reagent/consumable/tomatojuice

/obj/item/reagent_containers/food/snacks/grown/bluetomato/grind_results()
	return list(/datum/reagent/consumable/ketchup = 0)

/obj/item/reagent_containers/food/snacks/grown/bluespacetomato
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/bluespacetomato/juice_typepath()
	return /datum/reagent/consumable/tomatojuice

/obj/item/reagent_containers/food/snacks/grown/bluespacetomato/grind_results()
	return list(/datum/reagent/consumable/ketchup = 0)

/obj/item/reagent_containers/food/snacks/grown/killertomato
	foodtypes = VEGETABLES

/obj/item/reagent_containers/food/snacks/grown/killertomato/juice_typepath()
	return /datum/reagent/consumable/tomatojuice

/obj/item/reagent_containers/food/snacks/grown/killertomato/grind_results()
	return list(/datum/reagent/consumable/ketchup = 0)

/obj/item/reagent_containers/food/snacks/pastries/meatpieslice
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'

/obj/item/reagent_containers/food/snacks/pastries/xemeatpieslice
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
