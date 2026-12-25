// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: pie.dm

/obj/item/food/pie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	bitesize = 3
	w_class = WEIGHT_CLASS_NORMAL
	volume = 80
	list_reagents = list(/datum/reagent/consumable/nutriment = 10, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("pie" = 1)
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pie/make_processable()
	if (slice_type)
		add_processing(TOOL_KNIFE, slice_type, slice_yield, table_required = TRUE, action_verb = "Slice")

/obj/item/food/pieslice
	name = "pie slice"
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	w_class = WEIGHT_CLASS_TINY
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("pie" = 1, "uncertainty" = 1)
	foodtypes = GRAIN | DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pie/plain
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "plain pie"
	desc = "A simple pie, still delicious."
	icon_state = "pie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("pie" = 1)
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pie/plain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/pie/empty, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 8)

/obj/item/food/pie/empty
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pie"
	desc = "A custom pie made by a crazed chef."
	icon_state = "pie_custom"
	slice_type = /obj/item/food/pieslice/empty

/obj/item/food/pieslice/empty
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pie slice"
	desc = "A custom pie slice made by a crazed chef."
	icon_state = "pie_custom_slice"

/obj/item/food/pieslice/empty/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 8)

/obj/item/food/pie/cream
	parent_type = /obj/item/reagent_containers/food/snacks/pastries/pie
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "banana cream pie"
	desc = "Just like back home, on clown planet! HONK!"
	icon_state = "pie"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/banana = 5,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("pie" = 1)
	foodtypes = GRAIN|DAIRY|SUGAR|FRUIT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/cream/nostun

/obj/item/food/pieslice/meatpie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "meat-pie slice"
	desc = "Oh nice, meat pie!"
	icon_state = "meatpie_slice"
	tastes = list("pie" = 1, "meat" = 1)
	foodtypes = GRAIN|DAIRY|MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pieslice/tofupie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "tofu-pie slice"
	desc = "Oh nice, meat pie- WAIT A MINUTE!!"
	icon_state = "meatpie_slice"
	tastes = list(
		"pie" = 1,
		"disappointment" = 1,
		"tofu" = 1,
	)
	foodtypes = GRAIN|DAIRY|VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pieslice/xemeatpie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "xeno-pie slice"
	desc = "Oh god... Is that still moving?"
	icon_state = "xenopie_slice"
	tastes = list(
		"pie" = 1,
		"acid" = 1,
		"meat" = 1,
	)
	foodtypes = GRAIN|DAIRY|MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/blumpkinpie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "blumpkin pie"
	desc = "An odd blue pie made with toxic blumpkin."
	icon_state = "blumpkinpie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 13, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list("pie" = 1, "a mouthful of pool water" = 1)
	foodtypes = GRAIN|DAIRY|VEGETABLES|SUGAR
	slice_type = /obj/item/food/pieslice/blumpkin
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pieslice/blumpkin
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "blumpkin pie slice"
	desc = "A slice of blumpkin pie, with whipped cream on top. Is this edible?"
	icon_state = "blumpkinpieslice"
	tastes = list("pie" = 1, "a mouthful of pool water" = 1)
	foodtypes = GRAIN|DAIRY|VEGETABLES|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pie/shepherds_pie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "shepherds pie"
	desc = "A dish of minced meat and mixed vegetables baked under a layer of creamy mashed potatoes. Sliceable."
	icon_state = "shepherds_pie"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 40,
		/datum/reagent/consumable/nutriment/vitamin = 12,
		/datum/reagent/consumable/nutriment/protein = 20,
	)
	tastes = list(
		"juicy meat" = 2,
		"mashed potatoes" = 2,
		"baked veggies" = 2,
	)
	foodtypes = MEAT | DAIRY | VEGETABLES
	slice_type = /obj/item/food/pieslice/shepherds_pie
	slice_yield = 4
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/food/pieslice/shepherds_pie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "shepherds pie slice"
	desc = "A messy slice of shepherds pie, made of minced meat and mixed vegetables baked under a layer of creamy mashed potatoes. Dangerously tasty."
	icon_state = "shepherds_pie_slice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment/protein = 5,
	)
	tastes = list(
		"juicy meat" = 1,
		"mashed potatoes" = 1,
		"baked veggies" = 1,
	)
	foodtypes = MEAT | DAIRY | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/food/pie/asdfpie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "pie-flavored pie"
	desc = "I baked you a pie!"
	icon_state = "asdfpie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 16, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("pie" = 1, "the far off year of 2010" = 1)
	foodtypes = GRAIN|DAIRY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/pie/bacid_pie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "battery acid pie"
	desc = "Ooh it's a pie made of... battery acid? You suppose an ethereal could find some enjoyement in eating this."
	icon_state = "bacid_pie"
	list_reagents = list(/datum/reagent/consumable/nutriment = 18, /datum/reagent/consumable/liquidelectricity/enriched = 18)
	tastes = list(
		"battery acid" = 2,
		"electricity" = 2,
		"a cyber world" = 2,
	)
	foodtypes = GRAIN|DAIRY|TOXIC
	slice_type = /obj/item/food/pieslice/bacid_pie
	slice_yield = 4
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pieslice/bacid_pie
	icon = 'ntf_modular/icons/obj/food/piecake.dmi'
	name = "battery acid pie slice"
	desc = "The battery acid filling has a concerningly appealing bright green color"
	icon_state = "bacid_pie_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4.5, /datum/reagent/consumable/liquidelectricity/enriched = 4.5)
	tastes = list(
		"battery acid" = 1,
		"electricity" = 1,
		"a cyber world" = 1,
	)
	foodtypes = TOXIC
	crafting_complexity = FOOD_COMPLEXITY_3
