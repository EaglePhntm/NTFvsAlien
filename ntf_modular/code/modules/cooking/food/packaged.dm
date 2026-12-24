// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: packaged.dm

/obj/item/food/canned
	name = "Canned Air"
	desc = "If you ever wondered where air came from..."
	list_reagents = list(/datum/reagent/oxygen = 6, /datum/reagent/nitrogen = 24)
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	icon_state = "peachcan"
	w_class = WEIGHT_CLASS_NORMAL
	volume = 30
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/canned/beans
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "tin of beans"
	desc = "Musical fruit in a slightly less musical container."
	icon_state = "beans"
	trash = /obj/item/trash/can
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/protein = 9,
		/datum/reagent/consumable/ketchup = 4,
	)
	tastes = list("beans" = 1)
	foodtypes = VEGETABLES
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/canned/peaches
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned peaches"
	desc = "Just a nice can of ripe peaches swimming in their own juices."
	icon_state = "peachcan"
	trash = /obj/item/trash/can
	list_reagents = list(
		/datum/reagent/consumable/peachjuice = 20,
		/datum/reagent/consumable/sugar = 8,
		/datum/reagent/consumable/nutriment = 2,
	)
	tastes = list("peaches" = 7, "tin" = 1)
	foodtypes = FRUIT | SUGAR

/obj/item/food/canned/peaches/maint
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "Maintenance Peaches"
	desc = "I have a mouth and I must eat."
	icon_state = "peachcanmaint"
	trash = /obj/item/trash/can
	tastes = list("peaches" = 1, "tin" = 7)

/obj/item/food/canned/tomatoes
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned San Marzano tomatoes"
	desc = "A can of premium San Marzano tomatoes, from the hills of Southern Italy."
	icon_state = "tomatoescan"
	trash = /obj/item/trash/can
	list_reagents = list(/datum/reagent/consumable/tomatojuice = 20, /datum/reagent/consumable/sodiumchloride = 2)
	tastes = list("tomato" = 7, "tin" = 1)
	foodtypes = VEGETABLES

/obj/item/food/canned/pine_nuts
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned pine nuts"
	desc = "A small can of pine nuts. Can be eaten on their own, if you're into that."
	icon_state = "pinenutscan"
	trash = /obj/item/trash/can
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("pine nuts" = 1)
	foodtypes = NUTS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/canned/squid_ink
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "canned squid ink"
	desc = "An odd ingredient in typical cooking, squid ink lends a taste of the sea to any dish- while also dyeing it jet black in the process."
	icon_state = "squidinkcan"
	trash = /obj/item/trash/can
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sodiumchloride = 5)
	tastes = list("seafood" = 7, "tin" = 1)
	foodtypes = SEAFOOD

/obj/item/food/canned/chap
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "can of CHAP"
	desc = "CHAP: Chopped Ham And Pork. The classic American canned meat product that won a world war, then sent millions of servicemen home with heart congestion."
	icon_state = "chapcan"
	trash = /obj/item/trash/can
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/consumable/sodiumchloride = 5)
	tastes = list("meat" = 7, "tin" = 1)
	foodtypes = MEAT

/obj/item/food/canned/chap/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/food/chapslice, 5, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/chapslice
	name = "slice of chap"
	desc = "A thin slice of chap. Useful for frying, or making sandwiches."
	icon = 'ntf_modular/icons/obj/food/martian.dmi'
	icon_state = "chapslice"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("meat" = 1)
	foodtypes = MEAT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/chapslice/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/grilled_chapslice, rand(20 SECONDS, 40 SECONDS), TRUE, TRUE)

/obj/item/food/grilled_chapslice
	name = "grilled slice of chap"
	desc = "A greasy hot slice of chap. Forms a good part of a balanced meal."
	icon = 'ntf_modular/icons/obj/food/martian.dmi'
	icon_state = "chapslice_grilled"
	list_reagents = list(/datum/reagent/consumable/nutriment/vitamin = 3)
	tastes = list("meat" = 1)
	foodtypes = MEAT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/ready_donk
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk: Bachelor Chow"
	desc = "A quick Donk-dinner: now with flavour!"
	icon_state = "ready_donk_bachelor"
	trash = /obj/item/trash/tray
	list_reagents = list(/datum/reagent/consumable/nutriment = 5)
	tastes = list("food?" = 2, "laziness" = 1)
	foodtypes = MEAT | JUNKFOOD
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/ready_donk/make_bakeable()
	AddComponent(/datum/component/bakeable, warm_type, rand(15 SECONDS, 20 SECONDS), TRUE, TRUE, added_reagents)

/obj/item/food/ready_donk/make_microwaveable()
	microwave_result = warm_type

/obj/item/food/ready_donk/warm
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk: Bachelor Chow"
	desc = "A quick Donk-dinner, now with flavour! And it's even hot!"
	icon_state = "ready_donk_bachelor_warm"
	list_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/medicine/tricordrazine = 3)
	tastes = list("food?" = 2, "laziness" = 1)

/obj/item/food/ready_donk/mac_n_cheese
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk: Donk-a-Roni"
	desc = "Neon-orange mac n' cheese in seconds!"
	icon_state = "ready_donk_mac"
	tastes = list("cheesy pasta" = 2, "laziness" = 1)
	foodtypes = GRAIN | DAIRY | JUNKFOOD

/obj/item/food/ready_donk/warm/mac_n_cheese
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk: Donk-a-Roni"
	desc = "Neon-orange mac n' cheese, ready to eat!"
	icon_state = "ready_donk_mac_warm"
	tastes = list("cheesy pasta" = 2, "laziness" = 1)
	foodtypes = GRAIN | DAIRY | JUNKFOOD

/obj/item/food/ready_donk/donkhiladas
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk: Donkhiladas"
	desc = "Donk Co's signature Donkhiladas with Donk sauce, for an 'authentic' taste of Mexico."
	icon_state = "ready_donk_mex"
	tastes = list("enchiladas" = 2, "laziness" = 1)
	foodtypes = GRAIN | DAIRY | MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/warm/donkhiladas
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk: Donkhiladas"
	desc = "Donk Co's signature Donkhiladas with Donk sauce, served as hot as the Mexican sun."
	icon_state = "ready_donk_mex_warm"
	tastes = list("enchiladas" = 2, "laziness" = 1)
	foodtypes = GRAIN | DAIRY | MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/nachos_grandes
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk: Donk Sol Series Boritos Nachos Grandes"
	desc = "Get ready for game day with Donk's classic Nachos Grandes, sponsors of the Donk Sol Series! Boritos chips loaded with cheese, spicy meat and beans, alongside separate guac, pico and donk sauce. Batter up!"
	icon_state = "ready_donk_nachos"
	tastes = list("nachos" = 2, "laziness" = 1)
	foodtypes = GRAIN | DAIRY | MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/warm/nachos_grandes
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk: Donk Sol Series Boritos Nachos Grandes"
	desc = "Get ready for game day with Donk's classic Nachos Grandes, sponsors of the Donk Sol Series! Boritos chips loaded with cheese, spicy meat and beans, alongside separate guac, pico and donk sauce. Served hotter than Sakamoto's fastball!"
	icon_state = "ready_donk_nachos_warm"
	tastes = list("nachos" = 2, "laziness" = 1)
	foodtypes = GRAIN | DAIRY | MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/donkrange_chicken
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk: Donk-range Chicken"
	desc = "A Chinese classic, it's Donk's original spicy orange chicken with stir-fried peppers and onions, all over steamed rice."
	icon_state = "ready_donk_orange"
	tastes = list("orange chicken" = 2, "laziness" = 1)
	foodtypes = GRAIN | MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/warm/donkrange_chicken
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk: Donk-range Chicken"
	desc = "A Chinese classic, it's Donk's original spicy orange chicken with stir-fried peppers and onions, all over steamed rice and served hotter than a dragon's breath."
	icon_state = "ready_donk_orange_warm"
	tastes = list("orange chicken" = 2, "laziness" = 1)
	foodtypes = GRAIN | MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/salisbury_steak
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk Donkriginals: Salisbury Steak"
	desc = "The original and best: it's a slab of moulded beef, drenched in brown gravy, with a side of mashed potatoes. Better find a TV to eat this in front of."
	icon_state = "ready_donk_salisbury"
	tastes = list("salisbury steak" = 2, "laziness" = 1)
	foodtypes = MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/warm/salisbury_steak
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk Donkriginals: Salisbury Steak"
	desc = "The original and best: it's a slab of moulded beef, drenched in brown gravy, with a side of mashed potatoes. It's almost as hot as a season finale."
	icon_state = "ready_donk_salisbury_warm"
	tastes = list("salisbury steak" = 2, "laziness" = 1)
	foodtypes = MEAT | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/country_chicken
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Ready-Donk Donkriginals: Country-Fried Chicken"
	desc = "A TV dinner classic: \"crispy\" fried chicken in country gravy, mashed potatoes, and green beans."
	icon_state = "ready_donk_chicken"
	tastes = list("country-fried chicken" = 2, "laziness" = 1)
	foodtypes = MEAT | DAIRY | VEGETABLES | JUNKFOOD

/obj/item/food/ready_donk/warm/country_chicken
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "warm Ready-Donk Donkriginals: Country-Fried Chicken"
	desc = "A TV dinner classic: \"crispy\" fried chicken in country gravy, mashed potatoes, and green beans. Get it while it's hot!"
	icon_state = "ready_donk_chicken_warm"
	tastes = list("country-fried chicken" = 2, "laziness" = 1)
	foodtypes = MEAT | DAIRY | VEGETABLES | JUNKFOOD

/obj/item/food/canned/envirochow
	icon = 'ntf_modular/icons/obj/food/canned.dmi'
	name = "dog eat dog envirochow"
	desc = "The first pet food product that is made fully sustainable by employing ancient British animal husbandry techniques."
	icon_state = "envirochow"
	trash = /obj/item/trash/can
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 9, /datum/reagent/consumable/nutriment/vitamin = 4)
	tastes = list("dog food" = 5, "狗肉" = 3)
	foodtypes = MEAT | GROSS
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/rationpack
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "ration pack"
	desc = "A square bar that sadly <i>looks</i> like chocolate, packaged in a nondescript grey wrapper. Has saved soldiers' lives before - usually by stopping bullets."
	icon_state = "rationpack"
	bitesize = 3
	tastes = list("cardboard" = 3, "sadness" = 3)
	foodtypes = null
	list_reagents = list(/datum/reagent/consumable/nutriment/stabilized = 10, /datum/reagent/consumable/nutriment = 2)
