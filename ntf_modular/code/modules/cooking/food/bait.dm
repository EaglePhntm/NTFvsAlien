// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

/obj/item/food/bait/doughball
	name = "doughball"
	desc = "Small piece of dough. Simple but effective fishing bait."
	icon = 'ntf_modular/icons/obj/food/odd_food.dmi'
	icon_state = "doughball"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 1)
	tastes = list("dough" = 1)
	foodtypes = GRAIN
	w_class = WEIGHT_CLASS_TINY
