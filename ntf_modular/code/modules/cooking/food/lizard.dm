// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: lizard.dm

/obj/item/food/raw_headcheese
	name = "raw headcheese block"
	desc = "A common food on Tizira, headcheese is traditionally made of an animal's head, with the organs removed, boiled until it falls apart, at which point it is collected, strained of moisture, salted heavily, packed into blocks, and left to dry and age for several months. The resulting hard block tastes similar to cheese."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "raw_lizard_cheese"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 15, /datum/reagent/consumable/sodiumchloride = 5)
	tastes = list("meat" = 1, "salt" = 1)
	foodtypes = MEAT|RAW|GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1
	dry_result = /obj/item/food/headcheese

/obj/item/food/headcheese
	name = "headcheese block"
	desc = "A cured block of headcheese. Delicious, if you're a lizard."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "lizard_cheese"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 15, /datum/reagent/consumable/sodiumchloride = 5)
	tastes = list("cheese" = 1, "salt" = 1)
	foodtypes = MEAT | GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/headcheese/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/headcheese_slice, 5, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/food/headcheese_slice
	name = "headcheese slice"
	desc = "A slice of headcheese, useful for making sandwiches and snacks. Or surviving the cold Tiziran winters."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "lizard_cheese_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/sodiumchloride = 1)
	tastes = list("cheese" = 1, "salt" = 1)
	foodtypes = MEAT | GORE
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/tsatsikh
	name = "tsatsikh"
	desc = "A Tiziran dish consisting of spiced ground offal, stuffed into a stomach and boiled. Pretty foul to anyone who's not used to the taste."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "tsatsikh"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 10)
	tastes = list("assorted minced organs" = 1)
	foodtypes = MEAT | GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/liver_pate
	name = "liver pate"
	desc = "A rich, meaty paste made from liver, meat, and a few additions for extra flavour."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "pate"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 5)
	tastes = list("liver" = 1)
	foodtypes = MEAT|VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/moonfish_eggs
	name = "moonfish eggs"
	gender = PLURAL
	desc = "The moonfish lays large, translucent blue eggs which are prized in lizard cooking. Their flavour is similar to caviar, but generally is described as deeper and more complex."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "moonfish_eggs"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 5, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("caviar" = 1)
	foodtypes = SEAFOOD
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/moonfish_caviar
	name = "moonfish caviar paste"
	desc = "A rich paste made from moonfish eggs. Generally the only way most lizards can get them, and used fairly heavily in coastal cooking."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "moonfish_caviar"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("caviar" = 1)
	foodtypes = SEAFOOD
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/fried_blood_sausage
	name = "fried blood sausage"
	desc = "A blood sausage, battered and deep fried. Commonly served with fries as a quick and simple snack on the streets of Zagoskeld."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "fried_blood_sausage"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/sodiumchloride = 1,
		/datum/reagent/consumable/nutriment/fat/oil = 1,
	)
	tastes = list(
		"black pudding" = 1,
		"batter" = 1,
		"oil" = 1,
	)
	foodtypes = MEAT|NUTS|FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/lizard_fries
	name = "loaded poms-franzisks"
	desc = "One of the many human foods to make its way to the lizards was french fries, which are called poms-franzisks in Draconic. When topped with barbecued meat and sauce, they make a hearty meal."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "lizard_fries"
	trash = /obj/item/plate
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/sodiumchloride = 1,
		/datum/reagent/consumable/bbqsauce = 2,
	)
	tastes = list(
		"fries" = 2,
		"bbq sauce" = 1,
		"barbecued meat" = 1,
	)
	foodtypes = MEAT | VEGETABLES | FRIED
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/brain_pate
	name = "eyeball-and-brain pate"
	desc = "A thick pink puree made from finely chopped poached eyeballs and brains, fried onions, and fat. Lizards swear it's delicious!"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "brain_pate"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/liquidgibs = 2)
	tastes = list("brains" = 2)
	foodtypes = MEAT | VEGETABLES | GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/crispy_headcheese
	name = "crispy breaded headcheese"
	desc = "A delicious snack from the streets of Zagoskeld, consisting of headcheese coated in rootbread breadcrumbs. Commonly served with fries."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "crispy_headcheese"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
	)
	tastes = list("cheese" = 1, "oil" = 1)
	foodtypes = MEAT | VEGETABLES | NUTS | GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/kebab/picoss_skewers
	name = "picoss skewer"
	desc = "A popular Tiziran streetfood consisting of vinegar-marinated armorfish on a skewer with onion and chillis."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "picoss_skewer"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/vinegar = 1,
		/datum/reagent/consumable/capsaicin = 1,
	)
	tastes = list(
		"fish" = 1,
		"acid" = 1,
		"onion" = 1,
		"heat" = 1,
	)
	foodtypes = VEGETABLES|SEAFOOD
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/nectar_larvae
	name = "nectar larvae"
	desc = "Little crispy larvae in a korta nectar based sweet and spicy sauce. Bugtastic!"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "nectar_larvae"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/korta_nectar = 3,
		/datum/reagent/consumable/capsaicin = 1,
	)
	tastes = list(
		"meat" = 1,
		"sweet" = 1,
		"heat" = 1,
	)
	foodtypes = MEAT|VEGETABLES|BUGS|GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/mushroomy_stirfry
	name = "mushroomy stirfry"
	desc = "A medley of mushrooms, made to meet your monstrous munchies. Marvelous!"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "mushroomy_stirfry"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("marvelous mushrooms" = 1, "sublime shrooms" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/grilled_moonfish
	name = "grilled moonfish"
	desc = "A slab of grilled moonfish. Traditionally served over scalloped roots with a wine-based sauce."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "grilled_moonfish"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("fish" = 1)
	foodtypes = SEAFOOD
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/moonfish_demiglace
	name = "moonfish demiglace"
	desc = "A slab of beautifully seared moonfish on a bed of potatoes and carrots, with a wine and demiglace reduction on top. Simply marvelous."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "moonfish_demiglace"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/nutriment = 2,
	)
	tastes = list(
		"fish" = 2,
		"potatoes" = 1,
		"carrots" = 1,
	)
	foodtypes = VEGETABLES|SEAFOOD
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/lizard_surf_n_turf
	name = "\improper Zagosk surf 'n' turf smorgasbord"
	desc = "A massive platter of Tizira's finest meat and seafood, typically shared by groups at the beach. Of course, nothing's stopping you eating it on your own... fatass."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "surf_n_turf"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/protein = 10,
		/datum/reagent/consumable/nutriment/vitamin = 10,
	)
	tastes = list("surf" = 1, "turf" = 1)
	foodtypes = MEAT | SEAFOOD | VEGETABLES
	w_class = WEIGHT_CLASS_BULKY
	crafting_complexity = FOOD_COMPLEXITY_5

/obj/item/food/spaghetti/nizaya
	name = "nizaya pasta"
	desc = "A form of root and nut pasta originally native to the oceanside regions of Tizira. It's similar in texture and appearance to gnocchi."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "nizaya"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("gnocchi" = 1)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/spaghetti/nizaya/egg
	foodtypes = parent_type::foodtypes | MEAT

/obj/item/food/spaghetti/snail_nizaya
	name = "desert snail nizaya"
	desc = "A high class pasta dish from Tizira's vineyard region of Valyngia. Traditionally made with only the finest Tiziran wine... but the human swill will do, in a pinch."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "snail_nizaya"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list(
		"snails" = 1,
		"wine" = 1,
		"gnocchi" = 1,
	)
	foodtypes = VEGETABLES | MEAT | NUTS
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/garlic_nizaya
	name = "garlic-and-oil nizaya"
	desc = "A lizard adaptation of the Italian pasta dish, aglio e olio, made with nizaya pasta."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "garlic_nizaya"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list(
		"garlic" = 1,
		"oil" = 1,
		"gnocchi" = 1,
	)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/spaghetti/demit_nizaya
	name = "demit nizaya"
	desc = "A sweet, creamy nizaya pasta dish made with korta milk and nectar."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "demit_nizaya"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/korta_nectar = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"peppery sweet" = 1,
		"veggies" = 1,
		"gnocchi" = 1,
	)
	foodtypes = VEGETABLES|NUTS|SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/spaghetti/mushroom_nizaya
	name = "mushroom nizaya"
	desc = "A nizaya pasta dish made with seraka mushrooms and quality oil. Has a pronounced nutty flavour."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "mushroom_nizaya"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8, /datum/reagent/consumable/nutriment/vitamin = 10)
	tastes = list(
		"savouriness" = 1,
		"nuttiness" = 1,
		"gnocchi" = 1,
	)
	foodtypes = VEGETABLES|NUTS
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/rootdough
	name = "root dough"
	desc = "A root based dough, made with nuts and tubers. Used in a wide range of Tiziran cooking."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "rootdough"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	w_class = WEIGHT_CLASS_SMALL
	tastes = list("potato" = 1, "earthy heat" = 1)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_1
	var/bread_type = /obj/item/food/bread/root
	var/flat_type = /obj/item/food/flatrootdough

/obj/item/food/rootdough/make_bakeable()
	AddComponent(/datum/component/bakeable, bread_type, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/food/rootdough/make_processable()
	add_processing(TOOL_ROLLINGPIN, flat_type, 1, 3 SECONDS, table_required = TRUE, action_verb = "Flatten")

/obj/item/food/rootdough/egg
	desc = "A root based dough, made with nuts, tubers and eggs. Used in a wide range of Tiziran cooking."
	foodtypes = parent_type::foodtypes | MEAT
	bread_type = /obj/item/food/bread/root/egg
	flat_type = /obj/item/food/flatrootdough/egg

/obj/item/food/flatrootdough
	name = "flat rootdough"
	desc = "Flattened rootdough, ready to be made into a flatbread, or cut into segments."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "flat_rootdough"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6)
	tastes = list("potato" = 1, "earthy heat" = 1)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_1
	var/process_type = /obj/item/food/rootdoughslice
	var/grill_type = /obj/item/food/root_flatbread

/obj/item/food/flatrootdough/make_processable()
	add_processing(TOOL_KNIFE, process_type, 3, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/food/flatrootdough/make_grillable()
	AddComponent(/datum/component/grillable, grill_type, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/food/flatrootdough/egg
	foodtypes = parent_type::foodtypes | MEAT
	process_type = /obj/item/food/rootdoughslice/egg
	grill_type = /obj/item/food/root_flatbread/egg

/obj/item/food/rootdoughslice
	name = "rootdough ball"
	desc = "A ball of root dough. Perfect for making pasta or rolls."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "rootdough_slice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	w_class = WEIGHT_CLASS_SMALL
	tastes = list("potato" = 1, "earthy heat" = 1)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_1
	var/process_type = /obj/item/food/spaghetti/nizaya

/obj/item/food/rootdoughslice/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/spaghetti/nizaya, 1, 3 SECONDS, table_required = TRUE, action_verb = "Slice")

/obj/item/food/rootdoughslice/make_bakeable()
	AddComponent(/datum/component/bakeable, /obj/item/food/rootroll, rand(15 SECONDS, 25 SECONDS), TRUE, TRUE)

/obj/item/food/rootdoughslice/egg
	foodtypes = parent_type::foodtypes | MEAT

/obj/item/food/root_flatbread
	name = "root flatbread"
	desc = "A plain grilled root flatbread. Can be topped with a variety of foods that lizards like to eat."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "root_flatbread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 8)
	tastes = list("bread" = 1, "earthy heat" = 1)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/root_flatbread/egg
	foodtypes = parent_type::foodtypes | MEAT

/obj/item/food/rootroll
	name = "rootroll"
	desc = "A dense, chewy roll, made from roots. A nice companion to a bowl of soup."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "rootroll"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	w_class = WEIGHT_CLASS_SMALL
	tastes = list("roll" = 1)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/rootroll/egg
	foodtypes = parent_type::foodtypes | MEAT

/obj/item/food/bread/root
	name = "rootbread"
	desc = "The lizard equivalent to bread, made from tubers like potatoes and yams mixed with ground nuts and seeds. Noticeably denser than regular bread."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "lizard_bread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20)
	tastes = list("bread" = 8, "nuts" = 2)
	foodtypes = VEGETABLES | NUTS
	w_class = WEIGHT_CLASS_SMALL
	slice_type = /obj/item/food/breadslice/root

/obj/item/food/bread/root/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, /obj/item/food/bread/empty, CUSTOM_INGREDIENT_ICON_FILL, max_ingredients = 8)

/obj/item/food/bread/root/egg
	foodtypes = parent_type::foodtypes | MEAT
	slice_type = /obj/item/food/breadslice/root/egg

/obj/item/food/breadslice/root
	name = "rootbread slice"
	desc = "A slice of dense, chewy rootbread."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "lizard_breadslice"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("bread" = 8, "nuts" = 2)
	foodtypes = VEGETABLES | NUTS

/obj/item/food/breadslice/root/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/ingredients_holder, null, CUSTOM_INGREDIENT_ICON_STACK)

/obj/item/food/breadslice/root/egg
	foodtypes = parent_type::foodtypes | MEAT

/obj/item/food/pizza/flatbread
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = null
	slice_type = null

/obj/item/food/pizza/flatbread/rustic
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "rustic flatbread"
	desc = "A simple Tiziran country dish, popular as a side to meat or fish dishes. Topped with herbs and oil."
	icon_state = "rustic_flatbread"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/vitamin = 15,
		/datum/reagent/consumable/garlic = 2,
	)
	tastes = list(
		"bread" = 1,
		"herb" = 1,
		"oil" = 1,
		"garlic" = 1,
	)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/flatbread/italic
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "\improper Italic flatbread"
	desc = "The introduction of human foods to Tizira led to an advancement in lizard cooking- the Italic flatbread is now a common sight on the menus of takeout stores on the planet."
	icon_state = "italic_flatbread"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/protein = 10,
		/datum/reagent/consumable/nutriment/vitamin = 15,
	)
	tastes = list(
		"bread" = 1,
		"herb" = 1,
		"oil" = 1,
		"garlic" = 1,
		"tomato" = 1,
		"meat" = 1,
	)
	foodtypes = VEGETABLES | NUTS | MEAT
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/pizza/flatbread/imperial
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "\improper Imperial flatbread"
	desc = "A flatbread topped with pate, pickled vegetables, and cubed headcheese. Not very suited to anyone's tastes but the lizards."
	icon_state = "imperial_flatbread"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/protein = 15,
		/datum/reagent/consumable/nutriment/vitamin = 10,
	)
	tastes = list(
		"bread" = 1,
		"herb" = 1,
		"oil" = 1,
		"garlic" = 1,
		"tomato" = 1,
		"meat" = 1,
	)
	foodtypes = VEGETABLES | MEAT | NUTS | GORE
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/pizza/flatbread/rawmeat
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "meatlovers flatbread"
	desc = "Oddly enough, this Tiziran dish is actually a favorite of some health-minded humans."
	icon_state = "rawmeat_flatbread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 15, /datum/reagent/consumable/nutriment/protein = 10)
	tastes = list("bread" = 1, "meat" = 1)
	foodtypes = MEAT|VEGETABLES|RAW|NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/flatbread/stinging
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "\improper Stinging flatbread"
	desc = "The electric mix of jellyfish and bee larva makes for a flavor sensation that leaves you asking for more!"
	icon_state = "stinging_flatbread"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/nutriment/protein = 20,
		/datum/reagent/consumable/honey = 2,
	)
	tastes = list(
		"bread" = 1,
		"sweetness" = 1,
		"stinging" = 1,
		"slime" = 1,
	)
	foodtypes = MEAT|VEGETABLES|NUTS|SEAFOOD|BUGS|GORE
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/flatbread/zmorgast
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "\improper Zmorgast flatbread"
	desc = "A Tiziran spin on the original Swedish sandwich cake, the Zmorgast is a common dish at family gatherings."
	icon_state = "zmorgast_flatbread"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 16,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list(
		"bread" = 1,
		"liver" = 1,
		"family" = 1,
	)
	foodtypes = VEGETABLES | NUTS | MEAT
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/pizza/flatbread/fish
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "\improper BBQ fish flatbread"
	desc = "Superengine delamination, clown ops, too cold outside, I just want to grill for Tizira's sake!"
	icon_state = "fish_flatbread"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 20,
		/datum/reagent/consumable/nutriment/protein = 15,
		/datum/reagent/consumable/bbqsauce = 2,
	)
	tastes = list("bread" = 1, "fish" = 1)
	foodtypes = VEGETABLES|NUTS|SEAFOOD
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/pizza/flatbread/mushroom
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "mushroom and tomato flatbread"
	desc = "A simple alternative to the Italic flatbread, for when you've already filled up on meat elsewhere."
	icon_state = "mushroom_flatbread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 18, /datum/reagent/consumable/nutriment/vitamin = 5)
	tastes = list(
		"bread" = 1,
		"mushroom" = 1,
		"tomatoes" = 1,
	)
	foodtypes = VEGETABLES | NUTS
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/pizza/flatbread/nutty
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	name = "nut paste flatbread"
	desc = "Modern advances in cuisine now allow for a double helping of the delicious taste of korta nuts, both as the base and as a topping on this flatbread."
	icon_state = "nutty_flatbread"
	list_reagents = list(/datum/reagent/consumable/nutriment = 20)
	tastes = list("bread" = 1, "nuts" = 2)
	foodtypes = NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/black_eggs
	name = "black scrambled eggs"
	desc = "A country dish from rural Tizira. Made with eggs, blood, and foraged greens. Traditionally eaten with rootbread and a spicy sauce."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "black_eggs"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/nutriment/vitamin = 6)
	tastes = list(
		"eggs" = 1,
		"greens" = 1,
		"blood" = 1,
	)
	foodtypes = MEAT | BREAKFAST | GORE
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/patzikula
	name = "patzikula"
	desc = "A smooth and spicy tomato-based sauce topped with eggs and baked. Delicious."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "patzikula"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 6,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/capsaicin = 2,
	)
	tastes = list(
		"eggs" = 1,
		"tomato" = 1,
		"heat" = 1,
	)
	foodtypes = VEGETABLES | MEAT | BREAKFAST
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cake/korta_brittle
	name = "korta brittle slab"
	desc = "A big slab of korta nut brittle. So sugary it should be a crime!"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "korta_brittle"
	list_reagents = list(
		/datum/reagent/consumable/sugar = 20,
		/datum/reagent/consumable/nutriment = 15,
		/datum/reagent/consumable/korta_nectar = 15,
	)
	tastes = list("peppery heat" = 1, "sweetness" = 1)
	foodtypes = NUTS | SUGAR
	slice_type = /obj/item/food/cakeslice/korta_brittle
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/cakeslice/korta_brittle
	name = "korta brittle slice"
	desc = "A little slice of korta nut brittle. A diabetic's worst enemy."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "korta_brittle_slice"
	list_reagents = list(
		/datum/reagent/consumable/sugar = 4,
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/korta_nectar = 3,
	)
	tastes = list("peppery heat" = 1, "sweetness" = 1)
	foodtypes = NUTS | SUGAR

/obj/item/food/snowcones/korta_ice
	name = "korta ice"
	desc = "Shaved ice, korta nectar and berries. A sweet treat to eat to beat summer heat!"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "korta_ice"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/vitamin = 8,
		/datum/reagent/consumable/ice = 4,
		/datum/reagent/consumable/berryjuice = 6,
	)
	tastes = list("peppery sweet" = 1, "berry" = 1)
	foodtypes = NUTS | SUGAR | FRUIT

/obj/item/food/kebab/candied_mushrooms
	name = "candied mushrooms"
	desc = "A slightly bizarre dish from Tizira, consisting of seraka mushrooms coated with caramel on a skewer. Carries a pronounced 'sweet and savoury' kick."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "candied_mushrooms"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 8,
		/datum/reagent/consumable/nutriment/vitamin = 6,
		/datum/reagent/consumable/caramel = 4,
	)
	tastes = list("savouriness" = 1, "sweetness" = 1)
	foodtypes = SUGAR | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/sauerkraut
	name = "sauerkraut"
	desc = "Pickled cabbage, as made famous by Germans, and which has become common in lizard cooking, where it is known as Zauerkrat."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "sauerkraut"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4)
	tastes = list("cabbage" = 1, "acid" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/lizard_dumplings
	name = "\improper Tiziran dumplings"
	desc = "Mashed root vegetables, mixed with korta flour and boiled to produce a large, round and slightly spicy dumpling. Commonly eaten in soup."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "lizard_dumplings"
	list_reagents = list(/datum/reagent/consumable/nutriment = 4, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("potato" = 1, "earthy heat" = 1)
	foodtypes = VEGETABLES | NUTS
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/steeped_mushrooms
	name = "steeped seraka mushrooms"
	desc = "Seraka mushrooms that have been steeped in alkaline water to remove the extract, thereby making them completely safe to consume."
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	icon_state = "steeped_mushrooms"
	list_reagents = list(/datum/reagent/consumable/nutriment = 6, /datum/reagent/consumable/nutriment/vitamin = 2)
	tastes = list("savouriness" = 1, "nuttiness" = 1)
	foodtypes = VEGETABLES
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/canned/jellyfish
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned gunner jellyfish"
	desc = "A can of gunner jellyfish packed in brine. Contains a mild hallucinogen which is destroyed by cooking."
	icon_state = "jellyfish"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/toxin/mindbreaker = 2,
		/datum/reagent/consumable/sodiumchloride = 1,
	)
	trash = /obj/item/trash/can
	tastes = list(
		"slime" = 1,
		"burning" = 1,
		"salt" = 1,
	)
	foodtypes = SEAFOOD | GORE
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/canned/desert_snails
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned desert snails"
	desc = "Giant snails from the Tiziran desert, packaged in brine. Shells included. Probably best not eaten raw, unless you're a lizard."
	icon_state = "snails"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/sodiumchloride = 2)
	trash = /obj/item/trash/can
	tastes = list("snails" = 1)
	foodtypes = MEAT | GORE
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/canned/larvae
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned bee larva"
	desc = "A can of bee larva packaged in honey. Probably appetizing to someone."
	icon_state = "larvae"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 8, /datum/reagent/consumable/honey = 2)
	trash = /obj/item/trash/can
	tastes = list("sweet bugs" = 1)
	foodtypes = MEAT | GORE | BUGS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/rootbread_peanut_butter_jelly
	name = "peanut butter and jelly rootwich"
	desc = "A classic PB&J rootwich, just like the replicant that replaced your mom used to make."
	icon_state = "peanutbutter-jelly"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"peanut butter" = 1,
		"jelly" = 1,
		"rootbread" = 2,
	)
	foodtypes = FRUIT|VEGETABLES|NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/rootbread_peanut_butter_banana
	name = "peanut butter and banana rootwich"
	desc = "A peanut butter rootwich with banana slices mixed in, a good high protein treat."
	icon_state = "peanutbutter-banana"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/banana = 5,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list(
		"peanut butter" = 1,
		"banana" = 1,
		"rootbread" = 2,
	)
	foodtypes = FRUIT|VEGETABLES|NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/burger/plain/korta
	name = "plain rootburger"
	desc = "A simple patty in a rootdough bun."
	icon_state = "kortaburger"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	foodtypes = MEAT|VEGETABLES|NUTS
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/burger/rat/korta
	name = "rat rootburger"
	desc = "Pretty much what you'd expect... Just in a rootdough bun."
	icon_state = "ratburger"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 2,
	)
	tastes = list("dead rat" = 4, "bun" = 2)
	foodtypes = NUTS | MEAT | GORE | VEGETABLES | RAW
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/burger/rootguffin
	name = "root-guffin"
	desc = "A cheap and greasy lizard-friendly imitation of an eggs benedict."
	icon_state = "rootguffin"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/eggyolk = 3,
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("muffin" = 2, "bacon" = 3)
	foodtypes = NUTS | MEAT | BREAKFAST | VEGETABLES | FRIED
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/burger/rootrib
	name = "rootrib"
	desc = "An elusive rib shaped burger with limited availability across the galaxy. Now meeting subhuman requirements."
	icon_state = "rootrib"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/nutriment/vitamin = 4,
		/datum/reagent/consumable/bbqsauce = 1,
	)
	tastes = list("bun" = 2, "pork patty" = 4)
	foodtypes = NUTS | MEAT | VEGETABLES | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/burger/rootchicken
	name = "chicken rootwich"
	desc = "A delicious chicken sandwich, in a soft rootbread roll."
	icon_state = "rootchicken"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/mayonnaise = 3,
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
	)
	tastes = list(
		"bun" = 2,
		"chicken" = 4,
		"God's covenant" = 1,
	)
	foodtypes = NUTS | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4

/obj/item/food/burger/rootfish
	name = "Fish rootwich"
	desc = "Lightly battered fish, sandwiched in a rootroll."
	icon_state = "rootfish"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/protein = 6,
		/datum/reagent/consumable/nutriment/vitamin = 4,
	)
	tastes = list("bun" = 4, "fish" = 4)
	foodtypes = VEGETABLES | NUTS | SEAFOOD
	crafting_complexity = FOOD_COMPLEXITY_3

/obj/item/food/burger/sloppyroot
	name = "sssloppy moe"
	desc = "Ground meat mixed with onions and barbecue sssauce, sssloppily plopped onto a rootroll. Delicious, but guaranteed to get your hands dirty."
	icon_state = "sloppyroot"
	icon = 'ntf_modular/icons/obj/food/lizard.dmi'
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 10,
		/datum/reagent/consumable/nutriment/protein = 8,
		/datum/reagent/consumable/nutriment/vitamin = 6,
	)
	tastes = list(
		"juicy meat" = 4,
		"BBQ sauce" = 3,
		"onions" = 2,
		"bun" = 2,
	)
	foodtypes = NUTS | MEAT | VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_4
