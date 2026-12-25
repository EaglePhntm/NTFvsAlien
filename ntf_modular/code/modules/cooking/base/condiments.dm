// Bottles, sacks and cartons of cooking ingredients. Ported from tgstation (https://github.com/tgstation/tgstation).

/obj/item/reagent_containers/food/condiment
	/// Does this keep its look, whatever is in it?
	var/fixed_look = FALSE

/obj/item/reagent_containers/food/condiment/on_reagent_change()
	if(fixed_look)
		return
	return ..()

/obj/item/reagent_containers/food/condiment/packaged
	name = "sack of ingredients"
	icon = 'ntf_modular/icons/obj/food/containers.dmi'
	icon_state = "flour"
	fixed_look = TRUE
	amount_per_transfer_from_this = 5
	possible_transfer_amounts = list(1, 5, 10, 15, 20, 25, 30, 50)

/obj/item/reagent_containers/food/condiment/packaged/milk
	name = "space milk"
	desc = "It's milk. White and nutritious goodness!"
	icon_state = "milk"
	list_reagents = list(/datum/reagent/consumable/milk = 50)

/obj/item/reagent_containers/food/condiment/packaged/flour
	name = "flour sack"
	desc = "A big bag of flour. Good for baking!"
	icon_state = "flour"
	list_reagents = list(/datum/reagent/consumable/flour = 50)

/obj/item/reagent_containers/food/condiment/packaged/soymilk
	name = "soy milk"
	desc = "It's soy milk. White and nutritious goodness!"
	icon_state = "soymilk"
	list_reagents = list(/datum/reagent/consumable/soymilk = 50)

/obj/item/reagent_containers/food/condiment/packaged/rice
	name = "rice sack"
	desc = "A big bag of rice. Good for cooking!"
	icon_state = "rice"
	list_reagents = list(/datum/reagent/consumable/rice = 50)

/obj/item/reagent_containers/food/condiment/packaged/cornmeal
	name = "cornmeal box"
	desc = "A big box of cornmeal. Great for southern style cooking."
	icon_state = "cornmeal"
	list_reagents = list(/datum/reagent/consumable/cornmeal = 50)

/obj/item/reagent_containers/food/condiment/packaged/bbqsauce
	name = "bbq sauce"
	desc = "Hand wipes not included."
	icon_state = "bbqsauce"
	list_reagents = list(/datum/reagent/consumable/bbqsauce = 50)

/obj/item/reagent_containers/food/condiment/packaged/soysauce
	name = "soy sauce"
	desc = "A salty soy-based flavoring."
	icon_state = "soysauce"
	list_reagents = list(/datum/reagent/consumable/soysauce = 50)

/obj/item/reagent_containers/food/condiment/packaged/mayonnaise
	name = "mayonnaise"
	desc = "An oily condiment made from egg yolks."
	icon_state = "mayonnaise"
	list_reagents = list(/datum/reagent/consumable/mayonnaise = 50)

/obj/item/reagent_containers/food/condiment/packaged/vinegar
	name = "vinegar"
	desc = "Perfect for chips, if you're feeling Space British."
	icon_state = "vinegar"
	list_reagents = list(/datum/reagent/consumable/vinegar = 50)

/obj/item/reagent_containers/food/condiment/packaged/vegetable_oil
	name = "cooking oil"
	desc = "For all your deep-frying needs."
	icon_state = "cooking_oil"
	list_reagents = list(/datum/reagent/consumable/nutriment/fat/oil = 50)

/obj/item/reagent_containers/food/condiment/packaged/olive_oil
	name = "quality oil"
	desc = "For the fancy chef inside everyone."
	icon_state = "oliveoil"
	list_reagents = list(/datum/reagent/consumable/nutriment/fat/oil/olive = 50)

/obj/item/reagent_containers/food/condiment/packaged/yoghurt
	name = "yoghurt carton"
	desc = "Creamy and smooth."
	icon_state = "yoghurt"
	list_reagents = list(/datum/reagent/consumable/yoghurt = 50)

/obj/item/reagent_containers/food/condiment/packaged/peanut_butter
	name = "peanut butter"
	desc = "Tasty, fattening processed peanuts in a jar."
	icon_state = "peanutbutter"
	list_reagents = list(/datum/reagent/consumable/peanut_butter = 50)

/obj/item/reagent_containers/food/condiment/packaged/cherryjelly
	name = "cherry jelly"
	desc = "A jar of super-sweet cherry jelly."
	icon_state = "cherryjelly"
	list_reagents = list(/datum/reagent/consumable/cherryjelly = 50)

/obj/item/reagent_containers/food/condiment/packaged/honey
	name = "honey"
	desc = "A jar of sweet and viscous honey."
	icon_state = "honey"
	list_reagents = list(/datum/reagent/consumable/honey = 50)

/obj/item/reagent_containers/food/condiment/packaged/ketchup
	name = "ketchup"
	desc = "A tomato slurry in a tall plastic bottle. Somehow still vaguely American."
	icon_state = "ketchup"
	list_reagents = list(/datum/reagent/consumable/ketchup = 50)

/obj/item/reagent_containers/food/condiment/packaged/mustard
	name = "mustard"
	desc = "A spicy and tangy sauce made out of the mustard plant. Great on hotdogs!"
	icon_state = "mustard"
	list_reagents = list(/datum/reagent/consumable/mustard = 50)

/obj/item/reagent_containers/food/condiment/packaged/worcestershire
	name = "worcestershire sauce"
	desc = "A fermented sauce of legend from old England. Makes almost anything better."
	icon_state = "worcestershire"
	list_reagents = list(/datum/reagent/consumable/worcestershire = 50)

/obj/item/reagent_containers/food/condiment/packaged/red_bay
	name = "\improper Red Bay seasoning"
	desc = "Mars' favourite seasoning."
	icon_state = "red_bay"
	list_reagents = list(/datum/reagent/consumable/red_bay = 50)

/obj/item/reagent_containers/food/condiment/packaged/curry_powder
	name = "curry powder"
	desc = "It's this yellow magic that makes curry taste like curry."
	icon_state = "curry_powder"
	list_reagents = list(/datum/reagent/consumable/curry_powder = 50)

/obj/item/reagent_containers/food/condiment/packaged/dashi_concentrate
	name = "dashi concentrate"
	desc = "A bottle of Amagi brand dashi concentrate. Simmer with water in a 1:8 ratio for a perfect dashi broth."
	icon_state = "dashi_concentrate"
	list_reagents = list(/datum/reagent/consumable/dashi_concentrate = 50)

/obj/item/reagent_containers/food/condiment/packaged/coconut_milk
	name = "coconut milk"
	desc = "It's coconut milk. Toasty!"
	icon_state = "coconut_milk"
	list_reagents = list(/datum/reagent/consumable/coconut_milk = 50)

/obj/item/reagent_containers/food/condiment/packaged/grounding_solution
	name = "grounding solution"
	desc = "A food-safe ionic solution designed to neutralise the enigmatic \"liquid electricity\" that is common to food from Sprout, forming harmless salt on contact."
	icon_state = "grounding_solution"
	list_reagents = list(/datum/reagent/consumable/grounding_solution = 50)

/obj/item/reagent_containers/food/condiment/packaged/protein
	name = "protein powder"
	desc = "Fuel for your inner Hulk - because you can't spell 'swole' without 'whey'!"
	icon_state = "protein"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 50)
