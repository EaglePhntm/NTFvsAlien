// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: food_mixtures.dm

/datum/chemical_reaction/food/candycorn
	required_reagents = list(/datum/reagent/consumable/nutriment/fat/oil = 5)
	required_catalysts = list(/datum/reagent/consumable/sugar = 5)
	resulting_food_path = /obj/item/reagent_containers/food/snacks/candy_corn

/datum/chemical_reaction/food/chocolatepudding
	results = list(/datum/reagent/consumable/chocolatepudding = 20)
	required_reagents = list(
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/coco = 5,
		/datum/reagent/consumable/eggyolk = 2,
	)

/datum/chemical_reaction/food/vanillapudding
	results = list(/datum/reagent/consumable/vanillapudding = 20)
	required_reagents = list(
		/datum/reagent/consumable/vanilla = 5,
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/eggyolk = 2,
	)

/datum/chemical_reaction/food/chocolate_bar2
	required_reagents = list(/datum/reagent/consumable/milk/chocolate_milk = 4, /datum/reagent/consumable/sugar = 2)
	resulting_food_path = /obj/item/reagent_containers/food/snacks/chocolatebar

/datum/chemical_reaction/food/corn_syrup
	results = list(/datum/reagent/consumable/corn_syrup = 5)
	required_reagents = list(/datum/reagent/consumable/corn_starch = 1, /datum/reagent/toxin/acid = 1)
	required_temp = 374

/datum/chemical_reaction/food/rice_flour
	results = list(/datum/reagent/consumable/rice_flour = 10)
	required_reagents = list(/datum/reagent/consumable/flour = 5, /datum/reagent/consumable/rice = 5)

/datum/chemical_reaction/food/caramel
	results = list(/datum/reagent/consumable/caramel = 1)
	required_reagents = list(/datum/reagent/consumable/sugar = 1)
	required_temp = 413.15

/datum/chemical_reaction/food/caramel_burned
	results = list(/datum/reagent/carbon = 1)
	required_reagents = list(/datum/reagent/consumable/caramel = 1)
	required_temp = 483.15

/datum/chemical_reaction/food/imitationcarpmeat
	required_reagents = list(/datum/reagent/toxin/carpotoxin = 5)
	required_container = /obj/item/reagent_containers/food/snacks/tofu
	mix_message = "The mixture becomes similar to carp meat."

/datum/chemical_reaction/food/dough
	required_reagents = list(/datum/reagent/water = 10, /datum/reagent/consumable/flour = 15)
	mix_message = "The ingredients form a dough."
	resulting_food_path = /obj/item/reagent_containers/food/snacks/dough

/datum/chemical_reaction/food/rice_dough
	required_reagents = list(/datum/reagent/consumable/rice_flour = 20, /datum/reagent/water = 10)
	mix_message = "The ingredients form a rice dough."
	resulting_food_path = /obj/item/food/rice_dough

/datum/chemical_reaction/food/cakebatter
	required_reagents = list(
		/datum/reagent/consumable/eggyolk = 6,
		/datum/reagent/consumable/eggwhite = 12,
		/datum/reagent/consumable/flour = 15,
		/datum/reagent/consumable/sugar = 5,
	)
	mix_message = "The ingredients form a cake batter."
	resulting_food_path = /obj/item/food/cakebatter

/datum/chemical_reaction/food/cakebatter/vegan
	required_reagents = list(
		/datum/reagent/consumable/soymilk = 15,
		/datum/reagent/consumable/flour = 15,
		/datum/reagent/consumable/sugar = 5,
	)
	resulting_food_path = /obj/item/food/cakebatter/vegan

/datum/chemical_reaction/food/pancakebatter
	results = list(/datum/reagent/consumable/pancakebatter = 15)
	required_reagents = list(
		/datum/reagent/consumable/eggyolk = 6,
		/datum/reagent/consumable/eggwhite = 12,
		/datum/reagent/consumable/milk = 10,
		/datum/reagent/consumable/flour = 5,
	)

/datum/chemical_reaction/food/uncooked_rice
	required_reagents = list(/datum/reagent/consumable/rice = 10, /datum/reagent/water = 10)
	mix_message = "The rice absorbs the water."

/datum/chemical_reaction/food/bbqsauce
	results = list(/datum/reagent/consumable/bbqsauce = 5)
	required_reagents = list(
		/datum/reagent/carbon = 1,
		/datum/reagent/consumable/tomatojuice = 1,
		/datum/reagent/water/salt = 3,
		/datum/reagent/consumable/blackpepper = 1,
	)

/datum/chemical_reaction/food/gravy
	results = list(/datum/reagent/consumable/gravy = 3)
	required_reagents = list(
		/datum/reagent/consumable/milk = 1,
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/flour = 1,
	)

/datum/chemical_reaction/food/mothic_pizza_dough
	required_reagents = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/nutriment/fat/oil/olive = 2,
		/datum/reagent/water/salt = 5,
		/datum/reagent/consumable/cornmeal = 10,
		/datum/reagent/consumable/flour = 5,
	)
	mix_message = "The ingredients form a pizza dough."
	resulting_food_path = /obj/item/food/mothic_pizza_dough

/datum/chemical_reaction/food/curd_cheese
	required_reagents = list(
		/datum/reagent/consumable/milk = 15,
		/datum/reagent/consumable/vinegar = 5,
		/datum/reagent/consumable/cream = 5,
	)
	mix_message = "The milk curdles into cheese."
	required_temp = 353
	resulting_food_path = /obj/item/food/cheese/curd_cheese

/datum/chemical_reaction/food/mozzarella
	required_reagents = list(/datum/reagent/consumable/milk = 10, /datum/reagent/consumable/cream = 10)
	required_catalysts = list(/datum/reagent/consumable/enzyme = 1)
	mix_message = "Fine ribbons of curd form in the milk."
	required_temp = 353
	resulting_food_path = /obj/item/food/cheese/mozzarella

/datum/chemical_reaction/food/cornmeal_batter
	results = list(/datum/reagent/consumable/cornmeal_batter = 35)
	required_reagents = list(
		/datum/reagent/consumable/cornmeal = 20,
		/datum/reagent/consumable/yoghurt = 10,
		/datum/reagent/consumable/eggyolk = 5,
	)
	mix_message = "A silky batter forms."

/datum/chemical_reaction/food/cornbread
	required_reagents = list(/datum/reagent/consumable/cornmeal_batter = 25)
	mix_message = "The batter bakes into cornbread- somehow!"
	required_temp = 473
	resulting_food_path = /obj/item/food/bread/corn

/datum/chemical_reaction/food/yoghurt
	required_reagents = list(/datum/reagent/consumable/cream = 10, /datum/reagent/consumable/virus_food = 2)
	results = list(/datum/reagent/consumable/yoghurt = 10)
	mix_message = "The mixture thickens into yoghurt."

/datum/chemical_reaction/food/olive_oil_upconvert
	required_catalysts = list(/datum/reagent/consumable/nutriment/fat/oil/olive = 1)
	required_reagents = list(/datum/reagent/consumable/nutriment/fat/oil = 2)
	results = list(/datum/reagent/consumable/nutriment/fat/oil/olive = 2)
	mix_message = "The cooking oil dilutes the quality oil- how delightfully devilish..."

/datum/chemical_reaction/food/olive_oil
	results = list(/datum/reagent/consumable/nutriment/fat/oil/olive = 2)
	required_reagents = list(/datum/reagent/consumable/olivepaste = 4, /datum/reagent/water = 1)

/datum/chemical_reaction/food/wine_vinegar
	results = list(/datum/reagent/consumable/vinegar = 5)
	required_reagents = list(
		/datum/reagent/consumable/ethanol/wine = 1,
		/datum/reagent/water = 1,
		/datum/reagent/consumable/sugar = 1,
	)

/datum/chemical_reaction/food/grounding_neutralise
	results = list(/datum/reagent/consumable/sodiumchloride = 2)
	required_reagents = list(/datum/reagent/consumable/liquidelectricity/enriched = 2, /datum/reagent/consumable/grounding_solution = 1)
	mix_message = "The mixture lets off a sharp snap as the electricity discharges."

/datum/chemical_reaction/food/martian_batter
	results = list(/datum/reagent/consumable/martian_batter = 10)
	required_reagents = list(/datum/reagent/consumable/flour = 5, /datum/reagent/consumable/nutriment/soup/dashi = 5)
	mix_message = "A smooth batter forms."

/datum/chemical_reaction/food/grape_vinegar
	results = list(/datum/reagent/consumable/vinegar = 5)
	required_reagents = list(/datum/reagent/consumable/grapejuice = 5)
	required_catalysts = list(/datum/reagent/consumable/enzyme = 5)
	mix_message = "The smell of the mixture reminds you of how you lost access to the country club..."

/datum/chemical_reaction/food/spore_detoxification
	results = list(/datum/reagent/consumable/nutriment/vitamin = 1)
	required_reagents = list(/datum/reagent/toxin/spore = 1, /datum/reagent/consumable/eggwhite = 0.5)
	required_temp = 350
