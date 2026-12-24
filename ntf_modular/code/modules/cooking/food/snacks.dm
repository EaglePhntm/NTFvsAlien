// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: snacks.dm

/obj/item/food/sosjerky
	parent_type = /obj/item/reagent_containers/food/snacks/sosjerky
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Scaredy's Private Reserve Beef Jerky"
	icon_state = "sosjerky"
	desc = "Beef jerky made from the finest space cows."
	trash = /obj/item/trash/sosjerky
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/sodiumchloride = 2,
	)
	tastes = list("dried meat" = 1)
	w_class = WEIGHT_CLASS_SMALL
	foodtypes = JUNKFOOD | MEAT | SUGAR
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/sosjerky/healthy
	name = "homemade beef jerky"
	desc = "Homemade beef jerky made from the finest space cows."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6, /datum/reagent/consumable/nutriment/vitamin = 1)

/obj/item/food/chips
	parent_type = /obj/item/reagent_containers/food/snacks/chips
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "chips"
	desc = "Commander Riker's What-The-Crisps."
	icon_state = "chips"
	trash = /obj/item/trash/chips
	bitesize = 1
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/sugar = 3,
		/datum/reagent/consumable/sodiumchloride = 1,
	)
	tastes = list("salt" = 1, "crisps" = 1)
	foodtypes = VEGETABLES|JUNKFOOD|FRIED
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/chips/shrimp
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "shrimp chips"
	desc = "Deep-fried, shrimp flavored chips. A favorite junkfood among seafood connoisseurs!"
	icon_state = "shrimp_chips"
	trash = /obj/item/trash/chips
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 1,
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/nutriment/fat/oil = 3,
		/datum/reagent/consumable/sodiumchloride = 1,
	)
	tastes = list("salt" = 1, "shrimp" = 1)
	foodtypes = JUNKFOOD | FRIED | SEAFOOD
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/no_raisin
	parent_type = /obj/item/reagent_containers/food/snacks/no_raisin
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper 4no raisins"
	icon_state = "4no_raisins"
	desc = "Best raisins in the universe. Not sure why."
	trash = /obj/item/trash/raisins
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 4)
	tastes = list("dried raisins" = 1)
	foodtypes = JUNKFOOD | FRUIT | SUGAR
	w_class = WEIGHT_CLASS_SMALL
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/no_raisin/healthy
	name = "homemade raisins"
	desc = "Homemade raisins, the best in all of spess."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/nutriment/vitamin = 2)
	foodtypes = FRUIT
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/candy_trash
	name = "candy cigarette butt"
	icon = 'ntf_modular/icons/obj/food/misc_food.dmi'
	icon_state = "candybum"
	desc = "The leftover from a smoked-out candy cigarette. Can be eaten!"
	list_reagents = list(/datum/reagent/consumable/sugar = 4, /datum/reagent/carbon = 3)
	foodtypes = JUNKFOOD | SUGAR
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/candy_trash/nicotine
	desc = "The leftover from a smoked-out candy cigarette. Smells like nicotine...?"
	list_reagents = list(
		/datum/reagent/consumable/sugar = 4,
		/datum/reagent/carbon = 3,
		/datum/reagent/nicotine = 1,
	)

/obj/item/food/energybar
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper High-power energy bars"
	icon_state = "energybar"
	desc = "An energy bar with a lot of punch, you probably shouldn't eat this if you're not an Ethereal."
	trash = /obj/item/trash/candy
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/consumable/liquidelectricity/enriched = 3)
	tastes = list("pure electricity" = 3, "fitness" = 2)
	foodtypes = TOXIC
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/peanuts
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Gallery's peanuts"
	desc = "A favourite amongst the terminally angry."
	icon_state = "peanuts"
	trash = /obj/item/trash/candy
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("peanuts" = 4, "anger" = 1)
	foodtypes = JUNKFOOD | NUTS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/peanuts/grind_results()
	return list(/datum/reagent/consumable/peanut_butter = 5, /datum/reagent/consumable/nutriment/fat/oil = 2)

/obj/item/food/peanuts/salted
	name = "\improper Gallery's salt reserves peanuts"
	desc = "Tastes salty."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sodiumchloride = 1)
	tastes = list(
		"peanuts" = 3,
		"salt" = 1,
		"high blood pressure" = 1,
	)

/obj/item/food/peanuts/wasabi
	name = "\improper Gallery's raging wasabi peanuts"
	desc = "The angriest of all peanut flavours."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/capsaicin = 1)
	tastes = list(
		"peanuts" = 3,
		"wasabi" = 1,
		"rage" = 1,
	)

/obj/item/food/peanuts/honey_roasted
	name = "\improper Gallery's delete sweet peanuts"
	desc = "Oddly bitter for a sweet treat."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/sugar = 1)
	tastes = list(
		"peanuts" = 3,
		"honey" = 1,
		"bitterness" = 1,
	)

/obj/item/food/peanuts/barbecue
	name = "\improper Gallery's IDEDBBQ peanuts"
	desc = "Where there's smoke, there's not necessarily fire- sometimes it's just BBQ sauce."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/bbqsauce = 1)
	tastes = list(
		"peanuts" = 3,
		"bbq sauce" = 1,
		"arguments" = 1,
	)

/obj/item/food/cnds
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper C&Ds"
	desc = "Legally, we cannot say that these won't melt in your hands."
	icon_state = "cnds"
	trash = /obj/item/trash/candy
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/coco = 1)
	tastes = list("chocolate candy" = 3)
	foodtypes = JUNKFOOD
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/cnds/caramel
	name = "caramel C&Ds"
	desc = "Stuffed with sugary sweet caramel, making them a diabetic's worst nightmare."
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/caramel = 1,
	)
	tastes = list("chocolate candy" = 2, "caramel" = 1)

/obj/item/food/cnds/pretzel
	name = "pretzel C&Ds"
	desc = "Eine köstliche Begleitung zu Ihrem Lieblingsbier."
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/coco = 1,
	)
	tastes = list("chocolate candy" = 2, "pretzel" = 1)
	foodtypes = JUNKFOOD | GRAIN

/obj/item/food/cnds/peanut_butter
	name = "peanut butter C&Ds"
	desc = "Beloved by small children and aliens alike."
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/peanut_butter = 1,
	)
	tastes = list("chocolate candy" = 2, "peanut butter" = 1)

/obj/item/food/cnds/banana_honk
	name = "banana honk C&Ds"
	desc = "The official candy of clowns everywhere. Honk honk!"
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/banana = 1,
	)
	tastes = list("chocolate candy" = 2, "banana" = 1)

/obj/item/food/pistachios
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Sweetie's Pistachios"
	desc = "A pack of Sweetie's brand premium pistacios."
	icon_state = "pistachio"
	trash = /obj/item/trash/pistachios
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list("pistachios" = 4, "subtle sweetness" = 1)
	foodtypes = JUNKFOOD | NUTS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/pistachios/grind_results()
	return list(/datum/reagent/consumable/peanut_butter = 5, /datum/reagent/consumable/nutriment/fat/oil = 2)

/obj/item/food/semki
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Semki Sunflower Seeds"
	desc = "A pack of roasted sunflower seeds. Beloved by space Russians and babushka alike."
	icon_state = "semki"
	trash = /obj/item/trash/semki
	list_reagents = list(/datum/reagent/consumable/nutriment/fat/oil = 1, /datum/reagent/consumable/sodiumchloride = 6)
	tastes = list("sunflowers" = 5)
	foodtypes = JUNKFOOD | NUTS
	bitesize = 1
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/semki/healthy
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "roasted sunflower seeds"
	desc = "Homemade roasted sunflower seeds in a paper cup. A healthy and filling snack to nibble as you watch people pass."
	icon_state = "sunseeds"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/iron = 2,
	)
	foodtypes = JUNKFOOD | NUTS
	trash = /obj/item/trash/semki
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/cornchips
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Boritos corn chips"
	desc = "Triangular corn chips. They do seem a bit bland but would probably go well with some kind of dipping sauce."
	icon_state = "boritos"
	trash = /obj/item/trash/chips
	bitesize = 2
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
		/datum/reagent/consumable/sodiumchloride = 3,
	)
	tastes = list("fried corn" = 1)
	foodtypes = JUNKFOOD | FRIED
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/cornchips/blue
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Coolest Ranch Boritos corn chips"
	desc = "Which came first, ranch or cool ranch?"
	icon_state = "boritos"
	trash = /obj/item/trash/chips
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
		/datum/reagent/consumable/sodiumchloride = 3,
		/datum/reagent/consumable/yoghurt = 1,
		/datum/reagent/consumable/garlic = 1,
	)
	tastes = list("fried corn" = 1, "coolest ranch" = 3)

/obj/item/food/cornchips/green
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Spess Salsa Boritos corn chips"
	desc = "It has the salsa baked in, so you don't need dip."
	icon_state = "boritosgreen"
	trash = /obj/item/trash/chips
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
		/datum/reagent/consumable/sodiumchloride = 3,
		/datum/reagent/consumable/blackpepper = 1,
	)
	tastes = list("fried corn" = 1, "spess salsa" = 3)

/obj/item/food/cornchips/red
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Nacho Cheese Boritos corn chips"
	desc = "Notorious for helping cover everything you touch in orange cheese dust."
	icon_state = "boritosred"
	trash = /obj/item/trash/chips
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
		/datum/reagent/consumable/sodiumchloride = 3,
		/datum/reagent/consumable/cornmeal = 1,
	)
	tastes = list("fried corn" = 1, "nacho cheese" = 3)

/obj/item/food/cornchips/purple
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Spicy Sweet Chili Boritos corn chips"
	desc = "The only flavour that actually tastes spicy like proper nachos."
	icon_state = "boritospurple"
	trash = /obj/item/trash/chips
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 3,
		/datum/reagent/consumable/nutriment/fat/oil = 2,
		/datum/reagent/consumable/sodiumchloride = 3,
		/datum/reagent/consumable/capsaicin = 1,
		/datum/reagent/consumable/sugar = 1,
	)
	tastes = list("fried corn" = 1, "spicy & sweet chili" = 3)

/obj/item/food/hot_shots
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Hot Shots"
	desc = "The ultimate baseball snack. Once you start, it's hard to stop!"
	icon_state = "hot_shots"
	trash = /obj/item/trash/chips
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/nutriment/vitamin = 1)
	tastes = list(
		"popcorn" = 1,
		"caramel" = 1,
		"peanuts" = 1,
	)
	foodtypes = JUNKFOOD | SUGAR | NUTS
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/hot_shots/grind_results()
	return list(/datum/reagent/consumable/nutriment/fat/oil = 3, /datum/reagent/consumable/caramel = 2)

/obj/item/food/sticko
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Sticko Classic"
	desc = "A classic treat for all ages, it's Sticko, the original chocolate-coated biscuit stick! This one's the original (and as some would say, best) flavour: biscuit and milk chocolate."
	icon_state = "sticko_classic"
	trash = /obj/item/trash/candy
	list_reagents = list(/datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/coco = 1)
	tastes = list("biscuit" = 1, "chocolate" = 1)
	foodtypes = JUNKFOOD | GRAIN
	w_class = WEIGHT_CLASS_SMALL

/obj/item/food/sticko/matcha
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Sticko Matcha"
	desc = "A classic treat for all ages, it's Sticko, the original chocolate-coated biscuit stick! This one's got matcha flavoured white chocolate as its coating, to evoke feelings of tradition."
	icon_state = "sticko_matcha"
	trash = /obj/item/trash/candy
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/caramel = 1,
	)
	tastes = list("biscuit" = 1, "matcha" = 1)

/obj/item/food/sticko/nutty
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Sticko Nutty"
	desc = "A classic treat for all ages, it's Sticko, the original chocolate-coated biscuit stick! This one's got peanut-butter flavoured chocolate as its coating, for a nutty twist."
	icon_state = "sticko_nutty"
	trash = /obj/item/trash/candy
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/nutriment = 1,
		/datum/reagent/consumable/coco = 1,
	)
	tastes = list("biscuit" = 1, "peanut butter" = 1)
	foodtypes = JUNKFOOD | GRAIN | NUTS

/obj/item/food/sticko/pineapple
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Sticko Pineapple"
	desc = "A classic treat for all ages, it's Sticko, the original chocolate-coated biscuit stick! This one's got pineapple flavoured white chocolate as its coating, for those ananas fan-as."
	icon_state = "sticko_pineapple"
	trash = /obj/item/trash/candy
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/peanut_butter = 1,
	)
	tastes = list("biscuit" = 1, "pineapple" = 1)
	foodtypes = JUNKFOOD | GRAIN | PINEAPPLE

/obj/item/food/sticko/yuyake
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Sticko Yūyake"
	desc = "A classic treat for all ages, it's Sticko, the original chocolate-coated biscuit stick! This one's got Yūyake flavoured white chocolate as its coating, for a refreshing melony treat."
	icon_state = "sticko_yuyake"
	trash = /obj/item/trash/candy
	list_reagents = list(
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/coco = 1,
		/datum/reagent/consumable/banana = 1,
	)
	tastes = list("biscuit" = 1, "melon" = 1)

/obj/item/food/shok_roks
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Shok-Roks - Stormcloud Candy flavour"
	desc = "You've heard of Snap-Roks, now get ready for Shok-Roks: the popping candy for Ethereals! Available in 5 exciting flavours, of which this bag contains Stormcloud Candy- like cotton candy, but electric!"
	icon_state = "shok_roks_candy"
	trash = /obj/item/trash/candy
	list_reagents = list(/datum/reagent/consumable/liquidelectricity/enriched = 2, /datum/reagent/consumable/sugar = 3)
	tastes = list("sugar" = 1, "lightning" = 1)

/obj/item/food/shok_roks/citrus
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Shok-Roks - Cirrus Citrus flavour"
	desc = "You've heard of Snap-Roks, now get ready for Shok-Roks: the popping candy for Ethereals! Available in 5 exciting flavours, of which this bag contains Cirrus Citrus- all the citrus flavour, none of the real citrus extract."
	icon_state = "shok_roks_citrus"
	trash = /obj/item/trash/candy
	tastes = list("citrus" = 1, "lightning" = 1)

/obj/item/food/shok_roks/berry
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Shok-Roks - Berry Storm flavour"
	desc = "You've heard of Snap-Roks, now get ready for Shok-Roks: the popping candy for Ethereals! Available in 5 exciting flavours, of which this bag contains Berry Storm- filled with nondescript sour berry flavour!"
	icon_state = "shok_roks_berry"
	trash = /obj/item/trash/candy
	tastes = list("sour berry" = 1, "lightning" = 1)

/obj/item/food/shok_roks/tropical
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Shok-Roks - Tropical Thunder flavour"
	desc = "You've heard of Snap-Roks, now get ready for Shok-Roks: the popping candy for Ethereals! Available in 5 exciting flavours, of which this bag contains Tropical Thunder- all the tropical fruits! ALL OF THEM!"
	icon_state = "shok_roks_tropical"
	trash = /obj/item/trash/candy
	tastes = list("tropical fruits" = 1, "lightning" = 1)

/obj/item/food/shok_roks/lanternfruit
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Shok-Roks - Lightning Lanternfruit flavour"
	desc = "You've heard of Snap-Roks, now get ready for Shok-Roks: the popping candy for Ethereals! Available in 5 exciting flavours, of which this bag contains Lightning Lanternfruit- the only Sprout-native fruit in any Shok-Rok flavour."
	icon_state = "shok_roks_lanternfruit"
	trash = /obj/item/trash/candy
	tastes = list("sour pear" = 1, "lightning" = 1)

/obj/item/food/candy
	parent_type = /obj/item/reagent_containers/food/snacks/candy
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "candy"
	desc = "It's nougat, love it or hate it."
	icon_state = "candy"
	trash = /obj/item/trash/candy
	list_reagents = list(/datum/reagent/consumable/nutriment = 1, /datum/reagent/consumable/sugar = 3)
	tastes = list("candy" = 1)
	foodtypes = JUNKFOOD | SUGAR
	w_class = WEIGHT_CLASS_TINY
	crafting_complexity = FOOD_COMPLEXITY_2

/obj/item/food/candy/bronx
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper South Bronx Paradise bar"
	desc = "Lose weight, guaranteed! Caramel Mocha Flavor. Something about product consumption..."
	icon_state = "bronx"
	trash = /obj/item/trash/candy
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 4,
		/datum/reagent/consumable/sugar = 2,
		/datum/reagent/consumable/mold = 1,
	)
	bitesize = 10
	tastes = list(
		"candy" = 5,
		"weight loss" = 4,
		"insect larva" = 1,
	)
	foodtypes = JUNKFOOD | RAW | BUGS
	w_class = WEIGHT_CLASS_TINY

/obj/item/food/peanuts/ban_appeal
	name = "\improper Gallery's peanuts Ban Appel mix"
	desc = "An ill-fated attempt at trail mix, banned in 6 sectors. Yearly lobbying to overturn is denied not because the apples are toxic, but because they keep evading the ban."
	list_reagents = list(/datum/reagent/consumable/nutriment = 2, /datum/reagent/toxin/cyanide = 1)
	tastes = list(
		"peanuts" = 3,
		"apples" = 1,
		"regret" = 1,
	)

/obj/item/food/peanuts/random
	icon = 'ntf_modular/icons/obj/food/food.dmi'
	name = "\improper Gallery's every-flavour peanuts"
	desc = "What flavour will you get?"
	icon_state = "peanuts"

/obj/item/food/cnds/random
	name = "mystery filled C&Ds"
	desc = "Filled with one of four delicious flavours!"

/obj/item/food/cornchips/random
	name = "\improper Boritos cornchips"
	desc = "Filled with one of four delicious flavours!"

/obj/item/food/sticko/random
	name = "\improper Sticko Mystery"
	desc = "A classic treat for all ages, it's Sticko, the original chocolate-coated biscuit stick! This one's got an obscuring paper sheath, to hide the true flavour..."

/obj/item/food/shok_roks/random
	name = "\improper Shok-Roks - Hidden Hurricane flavour"
	desc = "You've heard of Snap-Roks, now get ready for Shok-Roks: the popping candy for Ethereals! Available in 5 exciting flavours, any of which could be in this bag!"
