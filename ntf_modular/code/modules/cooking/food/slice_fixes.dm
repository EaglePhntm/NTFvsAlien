// Small fixes for slices and for finishing food.

/obj/item/reagent_containers/food/snacks/pastries/berry_vanilla_slice
	name = "blackberry and strawberry vanilla cake slice"
	desc = "A slice of plain cake, filled with an assortment of blackberries and strawberries!"
	icon_state = "blackbarry_strawberries_cake_vanilla_slice"
	tastes = list("blackberry" = 2, "strawberries" = 2, "vanilla" = 2, "sweetness" = 2, "cake" = 3)
	foodtypes = GRAIN | DAIRY | FRUIT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_3

/// Less than this left in food counts as crumbs, which go down with the last bite.
#define FOOD_CRUMBS 0.5

/obj/item/reagent_containers/food/snacks/On_Consume(mob/consumer, mob/feeder)
	reagents?.update_total()
	if(reagents?.total_volume && reagents.total_volume < FOOD_CRUMBS)
		reagents.trans_to(consumer, reagents.total_volume)
		reagents.clear_reagents() // Whatever didn't fit in them anymore.
	return ..()

#undef FOOD_CRUMBS
