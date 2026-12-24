// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: modules/hydroponics/grown/*.dm

/datum/seed/aloe
	name = "aloe"
	seed_name = "aloe"
	display_name = "aloe"
	packet_icon = "seed-aloe"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "aloe-grow"
	plant_harvest_state = "aloe-harvest"
	plant_dead_state = "aloe-dead"
	products = list(/obj/item/food/grown/aloe)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 20))
	growth_stages = 5
	lifespan = 60
	maturation = 4
	production = 4
	yield = 6
	potency = 20

/obj/item/seeds/aloe
	name = "aloe seed"
	seed_type = "aloe"

/datum/seed/ambrosiagaia
	name = "ambrosiagaia"
	seed_name = "ambrosia gaia"
	display_name = "ambrosia gaia"
	packet_icon = "seed-ambrosia_gaia"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "ambrosia_gaia-grow"
	plant_harvest_state = "ambrosia_gaia-harvest"
	plant_dead_state = "ambrosia-dead"
	products = list(/obj/item/food/grown/ambrosia/gaia)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 17), /datum/reagent/consumable/nutriment/vitamin = list(1, 20))
	mutants = list("ambrosiadeus")
	growth_stages = 6
	lifespan = 60
	maturation = 6
	production = 6
	yield = 6
	potency = 20

/obj/item/seeds/ambrosiagaia
	name = "ambrosia gaia seed"
	seed_type = "ambrosiagaia"

/datum/seed/banana_mime
	name = "banana_mime"
	seed_name = "mimana"
	display_name = "mimana tree"
	packet_icon = "seed-mimana"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "mimana-grow"
	plant_harvest_state = "mimana-harvest"
	plant_dead_state = "banana-dead"
	products = list(/obj/item/food/grown/banana/mime)
	chems = list(/datum/reagent/consumable/nothing = list(1, 10), /datum/reagent/consumable/nutriment = list(1, 50))
	growth_stages = 4
	lifespan = 50
	maturation = 6
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/banana_mime
	name = "mimana seed"
	seed_type = "banana_mime"

/datum/seed/koibeans
	name = "koibeans"
	seed_name = "koibean"
	display_name = "koibean plants"
	packet_icon = "seed-koibean"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "soybean-grow"
	plant_harvest_state = "koibean-harvest"
	plant_dead_state = "soybean-dead"
	products = list(/obj/item/food/grown/koibeans)
	chems = list(/datum/reagent/toxin/carpotoxin = list(1, 10), /datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 4
	lifespan = 25
	maturation = 4
	production = 4
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/koibeans
	name = "koibean seed"
	seed_type = "koibeans"

/datum/seed/butterbeans
	name = "butterbeans"
	seed_name = "butterbean"
	display_name = "butterbean plants"
	packet_icon = "seed-butterbean"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "soybean-grow"
	plant_harvest_state = "butterbean-harvest"
	plant_dead_state = "soybean-dead"
	products = list(/obj/item/food/grown/butterbeans)
	chems = list(/datum/reagent/consumable/milk = list(1, 20), /datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/cream = list(1, 20))
	growth_stages = 4
	lifespan = 25
	maturation = 4
	production = 4
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/butterbeans
	name = "butterbean seed"
	seed_type = "butterbeans"

/datum/seed/greenbeans
	name = "greenbeans"
	seed_name = "green bean"
	display_name = "green bean plants"
	packet_icon = "seed-greenbean"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "greenbean-grow"
	plant_harvest_state = "greenbean-harvest"
	plant_dead_state = "bean-dead"
	products = list(/obj/item/food/grown/greenbeans)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	mutants = list("jumpingbeans")
	growth_stages = 4
	lifespan = 25
	maturation = 4
	production = 3
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/greenbeans
	name = "green bean seed"
	seed_type = "greenbeans"

/datum/seed/jumpingbeans
	name = "jumpingbeans"
	seed_name = "jumping bean"
	display_name = "jumping bean plants"
	packet_icon = "seed-jumpingbean"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "jumpingbean-grow"
	plant_harvest_state = "jumpingbean-harvest"
	plant_dead_state = "bean-dead"
	products = list(/obj/item/food/grown/jumpingbeans)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	growth_stages = 4
	lifespan = 25
	maturation = 8
	production = 4
	yield = 2
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/jumpingbeans
	name = "jumping bean seed"
	seed_type = "jumpingbeans"

/datum/seed/toechtauese
	name = "toechtauese"
	seed_name = "töchtaüse berry"
	display_name = "töchtaüse bush"
	packet_icon = "seed-toechtauese"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "toechtauese-grow"
	plant_harvest_state = "toechtauese-harvest"
	plant_dead_state = "toechtauese-dead"
	products = list(/obj/item/food/grown/toechtauese)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 6
	lifespan = 25
	maturation = 5
	production = 5
	yield = 2
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/toechtauese
	name = "töchtaüse berry seed"
	seed_type = "toechtauese"

/datum/seed/lanternfruit
	name = "lanternfruit"
	seed_name = "lanternfruit"
	display_name = "lanternfruit pod"
	packet_icon = "seed-lanternfruit"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "lanternfruit-grow"
	plant_harvest_state = "lanternfruit-harvest"
	plant_dead_state = "lanternfruit-dead"
	products = list(/obj/item/food/grown/lanternfruit)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 14), /datum/reagent/sulfur = list(1, 14), /datum/reagent/consumable/sugar = list(1, 14), /datum/reagent/consumable/liquidelectricity = list(1, 14))
	growth_stages = 3
	lifespan = 35
	maturation = 5
	production = 5
	yield = 3
	potency = 20

/obj/item/seeds/lanternfruit
	name = "lanternfruit seed"
	seed_type = "lanternfruit"

/datum/seed/cannabis
	name = "cannabis"
	seed_name = "cannabis"
	display_name = "cannabis plant"
	packet_icon = "seed-cannabis"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "cannabis-grow"
	plant_harvest_state = "cannabis-harvest"
	plant_dead_state = "cannabis-dead"
	products = list(/obj/item/food/grown/cannabis)
	chems = list(/datum/reagent/space_drugs = list(1, 7))
	mutants = list("cannabis_rainbow", "cannabis_white")
	growth_stages = 1
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/cannabis
	name = "cannabis seed"
	seed_type = "cannabis"

/datum/seed/cannabis_rainbow
	name = "cannabis_rainbow"
	seed_name = "rainbow weed"
	display_name = "rainbow weed"
	packet_icon = "seed-megacannabis"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "megacannabis-grow"
	plant_harvest_state = "megacannabis-harvest"
	plant_dead_state = "cannabis-dead"
	products = list(/obj/item/food/grown/cannabis/rainbow)
	chems = list(/datum/reagent/toxin/mindbreaker = list(1, 10), /datum/reagent/space_drugs = list(1, 7))
	growth_stages = 1
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/cannabis_rainbow
	name = "rainbow weed seed"
	seed_type = "cannabis_rainbow"

/datum/seed/cannabis_white
	name = "cannabis_white"
	seed_name = "lifeweed"
	display_name = "lifeweed"
	packet_icon = "seed-whitecannabis"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "whitecannabis-grow"
	plant_harvest_state = "whitecannabis-harvest"
	plant_dead_state = "cannabis-dead"
	products = list(/obj/item/food/grown/cannabis/white)
	chems = list(/datum/reagent/medicine/tricordrazine = list(1, 3), /datum/reagent/space_drugs = list(1, 7))
	growth_stages = 1
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/cannabis_white
	name = "lifeweed seed"
	seed_type = "cannabis_white"

/datum/seed/oat
	name = "oat"
	seed_name = "oat"
	display_name = "oat stalks"
	packet_icon = "seed-oat"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "oat-grow"
	plant_harvest_state = "oat-harvest"
	plant_dead_state = "wheat-dead"
	products = list(/obj/item/food/grown/oat)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 8))
	growth_stages = 6
	lifespan = 25
	maturation = 6
	production = 1
	yield = 4
	potency = 20

/obj/item/seeds/oat
	name = "oat seed"
	seed_type = "oat"

/datum/seed/meatwheat
	name = "meatwheat"
	seed_name = "meatwheat"
	display_name = "meatwheat"
	packet_icon = "seed-meatwheat"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "meatwheat-grow"
	plant_harvest_state = "meatwheat-harvest"
	plant_dead_state = "wheat-dead"
	products = list(/obj/item/food/grown/meatwheat)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 8))
	growth_stages = 6
	lifespan = 25
	maturation = 6
	production = 1
	yield = 4
	potency = 20

/obj/item/seeds/meatwheat
	name = "meatwheat seed"
	seed_type = "meatwheat"

/datum/seed/bluecherries
	name = "bluecherries"
	seed_name = "blue cherry pit pack"
	display_name = "blue cherry tree"
	packet_icon = "seed-bluecherry"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "cherry-grow"
	plant_harvest_state = "cherry-harvest"
	plant_dead_state = "cherry-dead"
	products = list(/obj/item/food/grown/bluecherries)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 14), /datum/reagent/consumable/sugar = list(1, 14), /datum/reagent/oxygen = list(1, 14))
	growth_stages = 5
	lifespan = 35
	maturation = 5
	production = 5
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/bluecherries
	name = "blue cherry pit pack seed"
	seed_type = "bluecherries"

/datum/seed/cherrybulbs
	name = "cherrybulbs"
	seed_name = "cherry bulb pit pack"
	display_name = "cherry bulb tree"
	packet_icon = "seed-cherrybulb"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "cherry-grow"
	plant_harvest_state = "cherry-harvest"
	plant_dead_state = "cherry-dead"
	products = list(/obj/item/food/grown/cherrybulbs)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 14), /datum/reagent/consumable/sugar = list(1, 14))
	growth_stages = 5
	lifespan = 35
	maturation = 5
	production = 5
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/cherrybulbs
	name = "cherry bulb pit pack seed"
	seed_type = "cherrybulbs"

/datum/seed/ghost_chili
	name = "ghost_chili"
	seed_name = "ghost chili"
	display_name = "ghost chili plants"
	packet_icon = "seed-chilighost"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "chili-grow"
	plant_harvest_state = "chilighost-harvest"
	plant_dead_state = "chili-dead"
	products = list(/obj/item/food/grown/ghost_chili)
	chems = list(/datum/reagent/consumable/capsaicin/condensed = list(1, 3), /datum/reagent/consumable/nutriment = list(1, 25))
	growth_stages = 6
	lifespan = 25
	maturation = 10
	production = 10
	yield = 3
	potency = 20

/obj/item/seeds/ghost_chili
	name = "ghost chili seed"
	seed_type = "ghost_chili"

/datum/seed/bell_pepper
	name = "bell_pepper"
	seed_name = "bell pepper"
	display_name = "bell pepper plants"
	packet_icon = "seed-bell-pepper"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "chili-grow"
	plant_harvest_state = "bellpepper-harvest"
	plant_dead_state = "chili-dead"
	products = list(/obj/item/food/grown/bell_pepper)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 12))
	growth_stages = 6
	lifespan = 25
	maturation = 10
	production = 10
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/bell_pepper
	name = "bell pepper seed"
	seed_type = "bell_pepper"

/datum/seed/vanillapod
	name = "vanillapod"
	seed_name = "vanilla pod"
	display_name = "vanilla tree"
	packet_icon = "seed-vanillapod"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "cocoapod-grow"
	plant_harvest_state = "vanillapod-harvest"
	plant_dead_state = "cocoapod-dead"
	products = list(/obj/item/food/grown/vanillapod)
	chems = list(/datum/reagent/consumable/vanilla = list(1, 4), /datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 5
	lifespan = 25
	maturation = 5
	production = 5
	yield = 2
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/vanillapod
	name = "vanilla pod seed"
	seed_type = "vanillapod"

/datum/seed/bungofruit
	name = "bungofruit"
	seed_name = "bungo tree"
	display_name = "bungo tree"
	packet_icon = "seed-bungotree"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "bungotree-grow"
	plant_harvest_state = "bungotree-harvest"
	plant_dead_state = "bungotree-dead"
	products = list(/obj/item/food/grown/bungofruit)
	chems = list(/datum/reagent/consumable/enzyme = list(1, 10), /datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 4
	lifespan = 30
	maturation = 4
	production = 7
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/bungofruit
	name = "bungo tree seed"
	seed_type = "bungofruit"

/datum/seed/peppercorn
	name = "peppercorn"
	seed_name = "pepper-corn"
	display_name = "pepper-corn stalks"
	packet_icon = "seed-peppercorn"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "corn-grow"
	plant_harvest_state = "peppercorn-harvest"
	plant_dead_state = "corn-dead"
	products = list(/obj/item/food/grown/peppercorn)
	chems = list(/datum/reagent/consumable/blackpepper = list(1, 5), /datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 3
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20

/obj/item/seeds/peppercorn
	name = "pepper-corn seed"
	seed_type = "peppercorn"

/datum/seed/cucumber
	name = "cucumber"
	seed_name = "cucumber"
	display_name = "cucumber plant"
	packet_icon = "seed-cucumber"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "cucumber-grow"
	plant_harvest_state = "cucumber-harvest"
	plant_dead_state = "cucumber-dead"
	products = list(/obj/item/food/grown/cucumber)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 6
	lifespan = 25
	maturation = 10
	production = 1
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/cucumber
	name = "cucumber seed"
	seed_type = "cucumber"

/datum/seed/eggy
	name = "eggy"
	seed_name = "egg-plant"
	display_name = "egg-plants"
	packet_icon = "seed-eggy"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "eggplant-grow"
	plant_harvest_state = "eggy-harvest"
	plant_dead_state = "eggplant-dead"
	products = list(/obj/item/food/grown/eggy)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 6
	lifespan = 75
	maturation = 6
	production = 12
	yield = 2
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/eggy
	name = "egg-plant seed"
	seed_type = "eggy"

/datum/seed/lily
	name = "lily"
	seed_name = "lily"
	display_name = "lily plants"
	packet_icon = "seed-lily"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "lily-grow"
	plant_harvest_state = "lily-harvest"
	plant_dead_state = "lily-dead"
	products = list(/obj/item/food/grown/poppy/lily)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	mutants = list("trumpet")
	growth_stages = 3
	lifespan = 25
	maturation = 8
	production = 6
	yield = 6
	potency = 20

/obj/item/seeds/lily
	name = "lily seed"
	seed_type = "lily"

/datum/seed/trumpet
	name = "trumpet"
	seed_name = "spaceman's trumpet"
	display_name = "spaceman's trumpet plant"
	packet_icon = "seed-trumpet"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "spacemanstrumpet-grow"
	plant_harvest_state = "spacemanstrumpet-harvest"
	plant_dead_state = "spacemanstrumpet-dead"
	products = list(/obj/item/food/grown/trumpet)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	growth_stages = 4
	lifespan = 80
	maturation = 12
	production = 5
	yield = 4
	potency = 20

/obj/item/seeds/trumpet
	name = "spaceman's trumpet seed"
	seed_type = "trumpet"

/datum/seed/geranium
	name = "geranium"
	seed_name = "geranium"
	display_name = "geranium plants"
	packet_icon = "seed-geranium"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "geranium-grow"
	plant_harvest_state = "geranium-harvest"
	plant_dead_state = "geranium-dead"
	products = list(/obj/item/food/grown/poppy/geranium)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	mutants = list("fraxinella")
	growth_stages = 3
	lifespan = 25
	maturation = 8
	production = 6
	yield = 6
	potency = 20

/obj/item/seeds/geranium
	name = "geranium seed"
	seed_type = "geranium"

/datum/seed/fraxinella
	name = "fraxinella"
	seed_name = "fraxinella"
	display_name = "fraxinella plants"
	packet_icon = "seed-fraxinella"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "geranium-grow"
	plant_harvest_state = "fraxinella-harvest"
	plant_dead_state = "geranium-dead"
	products = list(/obj/item/food/grown/poppy/geranium/fraxinella)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	growth_stages = 3
	lifespan = 25
	maturation = 8
	production = 6
	yield = 6
	potency = 20

/obj/item/seeds/fraxinella
	name = "fraxinella seed"
	seed_type = "fraxinella"

/datum/seed/moonflower
	name = "moonflower"
	seed_name = "moonflower"
	display_name = "moonflowers"
	packet_icon = "seed-moonflower"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "moonflower-grow"
	plant_harvest_state = "moonflower-harvest"
	plant_dead_state = "sunflower-dead"
	products = list(/obj/item/food/grown/moonflower)
	chems = list(/datum/reagent/consumable/ethanol/moonshine = list(1, 5), /datum/reagent/consumable/nutriment/vitamin = list(1, 50))
	growth_stages = 3
	lifespan = 25
	maturation = 6
	production = 2
	yield = 2
	potency = 20

/obj/item/seeds/moonflower
	name = "moonflower seed"
	seed_type = "moonflower"

/datum/seed/rose
	name = "rose"
	seed_name = "rose"
	display_name = "rose bush"
	packet_icon = "seed-rose"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "rose-grow"
	plant_harvest_state = "rose-harvest"
	plant_dead_state = "rose-dead"
	products = list(/obj/item/food/grown/rose)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	growth_stages = 3
	lifespan = 25
	maturation = 6
	production = 6
	yield = 6
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/rose
	name = "rose seed"
	seed_type = "rose"

/datum/seed/garlic
	name = "garlic"
	seed_name = "garlic"
	display_name = "garlic sprouts"
	packet_icon = "seed-garlic"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "garlic-grow"
	plant_harvest_state = "garlic-harvest"
	plant_dead_state = "garlic-dead"
	products = list(/obj/item/food/grown/garlic)
	chems = list(/datum/reagent/consumable/garlic = list(1, 7), /datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 3
	lifespan = 25
	maturation = 6
	production = 6
	yield = 6
	potency = 20

/obj/item/seeds/garlic
	name = "garlic seed"
	seed_type = "garlic"

/datum/seed/herbs
	name = "herbs"
	seed_name = "herb"
	display_name = "herbs"
	packet_icon = "seed-herbs"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "herbs-grow"
	plant_harvest_state = "herbs-harvest"
	plant_dead_state = "herbs-dead"
	products = list(/obj/item/food/grown/herbs)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 2
	lifespan = 25
	maturation = 6
	production = 6
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/herbs
	name = "herb seed"
	seed_type = "herbs"

/datum/seed/korta_nut
	name = "korta_nut"
	seed_name = "korta nut"
	display_name = "korta nut bush"
	packet_icon = "seed-korta"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "kortanut-grow"
	plant_harvest_state = "kortanut-harvest"
	plant_dead_state = "kortanut-dead"
	products = list(/obj/item/food/grown/korta_nut)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	mutants = list("korta_nut_sweet")
	growth_stages = 6
	lifespan = 55
	maturation = 6
	production = 6
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/korta_nut
	name = "korta nut seed"
	seed_type = "korta_nut"

/datum/seed/korta_nut_sweet
	name = "korta_nut_sweet"
	seed_name = "sweet korta nut"
	display_name = "sweet korta nut bush"
	packet_icon = "seed-sweetkorta"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "kortanut-grow"
	plant_harvest_state = "kortanut-harvest"
	plant_dead_state = "kortanut-dead"
	products = list(/obj/item/food/grown/korta_nut/sweet)
	chems = list(/datum/reagent/consumable/korta_nectar = list(1, 10), /datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 6
	lifespan = 55
	maturation = 10
	production = 10
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/korta_nut_sweet
	name = "sweet korta nut seed"
	seed_type = "korta_nut_sweet"

/datum/seed/holymelon
	name = "holymelon"
	seed_name = "holymelon"
	display_name = "holy melon vines"
	packet_icon = "seed-holymelon"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "holymelon-grow"
	plant_harvest_state = "holymelon-harvest"
	plant_dead_state = "watermelon-dead"
	products = list(/obj/item/food/grown/holymelon)
	chems = list(/datum/reagent/water = list(1, 5), /datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 6
	lifespan = 50
	maturation = 6
	production = 6
	yield = 3
	potency = 20

/obj/item/seeds/holymelon
	name = "holymelon seed"
	seed_type = "holymelon"

/datum/seed/barrelmelon
	name = "barrelmelon"
	seed_name = "barrelmelon"
	display_name = "barrel melon vines"
	packet_icon = "seed-barrelmelon"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "barrelmelon-grow"
	plant_harvest_state = "barrelmelon-harvest"
	plant_dead_state = "watermelon-dead"
	products = list(/obj/item/food/grown/barrelmelon)
	chems = list(/datum/reagent/consumable/ethanol/ale = list(1, 5), /datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 6
	lifespan = 50
	maturation = 6
	production = 6
	yield = 3
	potency = 20

/obj/item/seeds/barrelmelon
	name = "barrelmelon seed"
	seed_type = "barrelmelon"

/datum/seed/jupitercup
	name = "jupitercup"
	seed_name = "jupiter cup pack"
	seed_noun = "mycelium"
	display_name = "jupiter cups"
	packet_icon = "mycelium-jupitercup"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_mushrooms.dmi'
	plant_grow_state = "jupitercup-grow"
	plant_harvest_state = "jupitercup-harvest"
	plant_dead_state = "jupitercup-dead"
	products = list(/obj/item/food/grown/mushroom/jupitercup)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 2
	lifespan = 40
	maturation = 7
	production = 4
	yield = 4
	potency = 20

/obj/item/seeds/jupitercup
	name = "jupiter cup pack mycelium"
	seed_type = "jupitercup"

/datum/seed/glowcap
	name = "glowcap"
	seed_name = "glowcap pack"
	seed_noun = "mycelium"
	display_name = "glowcaps"
	packet_icon = "mycelium-glowcap"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_mushrooms.dmi'
	plant_grow_state = "glowcap-grow"
	plant_harvest_state = "glowcap-harvest"
	plant_dead_state = "glowcap-dead"
	products = list(/obj/item/food/grown/mushroom/glowshroom/glowcap)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 25))
	growth_stages = 4
	lifespan = 100
	maturation = 15
	production = 1
	yield = 3
	potency = 20

/obj/item/seeds/glowcap
	name = "glowcap pack mycelium"
	seed_type = "glowcap"

/datum/seed/shadowshroom
	name = "shadowshroom"
	seed_name = "shadowshroom pack"
	seed_noun = "mycelium"
	display_name = "shadowshrooms"
	packet_icon = "mycelium-shadowshroom"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_mushrooms.dmi'
	plant_grow_state = "shadowshroom-grow"
	plant_harvest_state = "shadowshroom-grow4"
	plant_dead_state = "shadowshroom-dead"
	products = list(/obj/item/food/grown/mushroom/glowshroom/shadowshroom)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 25))
	growth_stages = 4
	lifespan = 100
	maturation = 15
	production = 1
	yield = 3
	potency = 20

/obj/item/seeds/shadowshroom
	name = "shadowshroom pack mycelium"
	seed_type = "shadowshroom"

/datum/seed/odious_puffball
	name = "odious_puffball"
	seed_name = "odious pullball spore pack"
	display_name = "odious puffballs"
	packet_icon = "seed-odiouspuffball"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_mushrooms.dmi'
	plant_grow_state = "odiouspuffball-grow"
	plant_harvest_state = "odiouspuffball-harvest"
	plant_dead_state = "odiouspuffball-dead"
	products = list(/obj/item/food/grown/mushroom/odious_puffball)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 25))
	growth_stages = 3
	lifespan = 25
	maturation = 3
	production = 8
	yield = 3
	potency = 20

/obj/item/seeds/odious_puffball
	name = "odious pullball spore pack seed"
	seed_type = "odious_puffball"

/datum/seed/olive
	name = "olive"
	seed_name = "olive"
	display_name = "olive tree"
	packet_icon = "seed-olive"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "olive-grow"
	plant_harvest_state = "olive-harvest"
	plant_dead_state = "olive-dead"
	products = list(/obj/item/food/grown/olive)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 6
	lifespan = 150
	maturation = 10
	production = 6
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/olive
	name = "olive seed"
	seed_type = "olive"

/datum/seed/onion
	name = "onion"
	seed_name = "onion"
	display_name = "onion sprouts"
	packet_icon = "seed-onion"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "onion-grow"
	plant_harvest_state = "onion-harvest"
	plant_dead_state = "onion-dead"
	products = list(/obj/item/food/grown/onion)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/tearjuice = list(1, 4))
	mutants = list("onion_red")
	growth_stages = 3
	lifespan = 25
	maturation = 3
	production = 4
	yield = 6
	potency = 20

/obj/item/seeds/onion
	name = "onion seed"
	seed_type = "onion"

/datum/seed/onion_red
	name = "onion_red"
	seed_name = "red onion"
	display_name = "red onion sprouts"
	packet_icon = "seed-onionred"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "onion_red-grow"
	plant_harvest_state = "onion_red-harvest"
	plant_dead_state = "onion_red-dead"
	products = list(/obj/item/food/grown/onion/red)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/tearjuice = list(1, 4))
	growth_stages = 3
	lifespan = 25
	maturation = 3
	production = 4
	yield = 6
	potency = 20

/obj/item/seeds/onion_red
	name = "red onion seed"
	seed_type = "onion_red"

/datum/seed/peas
	name = "peas"
	seed_name = "pea pod pack"
	display_name = "pea vines"
	packet_icon = "seed-peas"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "peas-grow"
	plant_harvest_state = "peas-harvest"
	plant_dead_state = "peas-dead"
	products = list(/obj/item/food/grown/peas)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 10), /datum/reagent/consumable/nutriment = list(1, 20), /datum/reagent/water = list(1, 20))
	mutants = list("laugh")
	growth_stages = 3
	lifespan = 25
	maturation = 3
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/peas
	name = "pea pod pack seed"
	seed_type = "peas"

/datum/seed/laugh
	name = "laugh"
	seed_name = "laughin' pea pack"
	display_name = "laughin' peas"
	packet_icon = "seed-laughpeas"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "laughpeas-grow"
	plant_harvest_state = "laughpeas-harvest"
	plant_dead_state = "laughpeas-dead"
	products = list(/obj/item/food/grown/laugh)
	chems = list(/datum/reagent/consumable/laughter = list(1, 20), /datum/reagent/consumable/sugar = list(1, 20), /datum/reagent/consumable/nutriment = list(1, 14))
	mutants = list("peace")
	growth_stages = 3
	lifespan = 25
	maturation = 7
	production = 5
	yield = 7
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/laugh
	name = "laughin' pea pack seed"
	seed_type = "laugh"

/datum/seed/peace
	name = "peace"
	seed_name = "world pea pack"
	display_name = "world peas"
	packet_icon = "seed-worldpeas"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "worldpeas-grow"
	plant_harvest_state = "worldpeas-harvest"
	plant_dead_state = "worldpeas-dead"
	products = list(/obj/item/food/grown/peace)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 7))
	growth_stages = 3
	lifespan = 25
	maturation = 20
	production = 10
	yield = 1
	potency = 20

/obj/item/seeds/peace
	name = "world pea pack seed"
	seed_type = "peace"

/datum/seed/pineapple
	name = "pineapple"
	seed_name = "pineapple"
	display_name = "pineapple plant"
	packet_icon = "seed-pineapple"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "pineapple-grow"
	plant_harvest_state = "pineapple-harvest"
	plant_dead_state = "pineapple-dead"
	products = list(/obj/item/food/grown/pineapple)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 50), /datum/reagent/water = list(1, 25))
	mutants = list("apple")
	growth_stages = 3
	lifespan = 40
	maturation = 6
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/pineapple
	name = "pineapple seed"
	seed_type = "pineapple"

/datum/seed/plum
	name = "plum"
	seed_name = "plum"
	display_name = "plum tree"
	packet_icon = "seed-plum"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "plum-grow"
	plant_harvest_state = "plum-harvest"
	plant_dead_state = "plum-dead"
	products = list(/obj/item/food/grown/plum)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25))
	growth_stages = 6
	lifespan = 55
	maturation = 6
	production = 6
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/plum
	name = "plum seed"
	seed_type = "plum"

/datum/seed/potato_sweet
	name = "potato_sweet"
	seed_name = "sweet potato"
	display_name = "sweet potato plants"
	packet_icon = "seed-sweetpotato"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "potato-grow"
	plant_harvest_state = "sweetpotato-harvest"
	plant_dead_state = "potato-dead"
	products = list(/obj/item/food/grown/potato/sweet)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 10), /datum/reagent/consumable/sugar = list(1, 10))
	growth_stages = 4
	lifespan = 30
	maturation = 10
	production = 1
	yield = 4
	potency = 20

/obj/item/seeds/potato_sweet
	name = "sweet potato seed"
	seed_type = "potato_sweet"

/datum/seed/blumpkin
	name = "blumpkin"
	seed_name = "blumpkin"
	display_name = "blumpkin vines"
	packet_icon = "seed-blumpkin"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "pumpkin-grow"
	plant_harvest_state = "blumpkin-harvest"
	plant_dead_state = "pumpkin-dead"
	products = list(/obj/item/food/grown/pumpkin/blumpkin)
	chems = list(/datum/reagent/ammonia = list(1, 5), /datum/reagent/chlorine = list(1, 10), /datum/reagent/consumable/nutriment = list(1, 5))
	growth_stages = 3
	lifespan = 50
	maturation = 6
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/blumpkin
	name = "blumpkin seed"
	seed_type = "blumpkin"

/datum/seed/rainbow_flower
	name = "rainbow_flower"
	seed_name = "rainbow bunch"
	display_name = "rainbow flowers"
	packet_icon = "seed-rainbowbunch"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "rainbowbunch-grow"
	plant_harvest_state = "rainbowbunch-harvest"
	plant_dead_state = "rainbowbunch-dead"
	products = list(/obj/item/food/grown/rainbow_flower)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	growth_stages = 4
	lifespan = 25
	maturation = 6
	production = 3
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/rainbow_flower
	name = "rainbow bunch seed"
	seed_type = "rainbow_flower"

/datum/seed/parsnip
	name = "parsnip"
	seed_name = "parsnip"
	display_name = "parsnip"
	packet_icon = "seed-parsnip"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "parsnip-grow"
	plant_harvest_state = "parsnip-harvest"
	plant_dead_state = "carrot-dead"
	products = list(/obj/item/food/grown/parsnip)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 20), /datum/reagent/aluminum = list(1, 20))
	growth_stages = 3
	lifespan = 25
	maturation = 10
	production = 1
	yield = 5
	potency = 20

/obj/item/seeds/parsnip
	name = "parsnip seed"
	seed_type = "parsnip"

/datum/seed/cahnroot
	name = "cahnroot"
	seed_name = "cahn'root"
	display_name = "cahn'root"
	packet_icon = "seed-cahn'root"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "cahn'root-grow"
	plant_harvest_state = "cahn'root-harvest"
	plant_dead_state = "cahn'root-dead"
	products = list(/obj/item/food/grown/cahnroot)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 20), /datum/reagent/consumable/sugar = list(1, 100))
	growth_stages = 3
	lifespan = 25
	maturation = 10
	production = 1
	yield = 5
	potency = 20

/obj/item/seeds/cahnroot
	name = "cahn'root seed"
	seed_type = "cahnroot"

/datum/seed/redbeet
	name = "redbeet"
	seed_name = "redbeet"
	display_name = "red-beet plants"
	packet_icon = "seed-redbeet"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "redbeet-grow"
	plant_harvest_state = "redbeet-harvest"
	plant_dead_state = "whitebeet-dead"
	products = list(/obj/item/food/grown/redbeet)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 20))
	growth_stages = 6
	lifespan = 60
	maturation = 6
	production = 6
	yield = 5
	potency = 20

/obj/item/seeds/redbeet
	name = "redbeet seed"
	seed_type = "redbeet"

/datum/seed/saltcane
	name = "saltcane"
	seed_name = "saltcane"
	display_name = "saltcane"
	packet_icon = "seed-saltcane"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "saltcane-grow"
	plant_harvest_state = "saltcane-harvest"
	plant_dead_state = "saltcane-dead"
	products = list(/obj/item/food/grown/sugarcane/saltcane)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 10), /datum/reagent/consumable/sodiumchloride = list(1, 4))
	growth_stages = 2
	lifespan = 60
	maturation = 3
	production = 6
	yield = 4
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/saltcane
	name = "saltcane seed"
	seed_type = "saltcane"

/datum/seed/tea
	name = "tea"
	seed_name = "tea aspera"
	display_name = "tea aspera plant"
	packet_icon = "seed-teaaspera"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "teaaspera-grow"
	plant_harvest_state = "teaaspera-harvest"
	plant_dead_state = "tea-dead"
	products = list(/obj/item/food/grown/tea)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/tea = list(1, 10))
	mutants = list("tea_astra")
	growth_stages = 5
	lifespan = 25
	maturation = 5
	production = 5
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/tea
	name = "tea aspera seed"
	seed_type = "tea"

/datum/seed/tea_astra
	name = "tea_astra"
	seed_name = "tea astra"
	display_name = "tea astra plant"
	packet_icon = "seed-teaastra"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "teaastra-grow"
	plant_harvest_state = "teaastra-harvest"
	plant_dead_state = "tea-dead"
	products = list(/obj/item/food/grown/tea/astra)
	chems = list(/datum/reagent/medicine/synaptizine = list(1, 10), /datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/tea = list(1, 10))
	growth_stages = 5
	lifespan = 25
	maturation = 5
	production = 5
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/tea_astra
	name = "tea astra seed"
	seed_type = "tea_astra"

/datum/seed/coffee
	name = "coffee"
	seed_name = "coffee arabica"
	display_name = "coffee arabica bush"
	packet_icon = "seed-coffeea"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "coffeea-grow"
	plant_harvest_state = "coffeea-harvest"
	plant_dead_state = "coffee-dead"
	products = list(/obj/item/food/grown/coffee)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/coffee = list(1, 10), /datum/reagent/nitrogen = list(1, 20))
	mutants = list("robusta")
	growth_stages = 5
	lifespan = 30
	maturation = 5
	production = 5
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/coffee
	name = "coffee arabica seed"
	seed_type = "coffee"

/datum/seed/robusta
	name = "robusta"
	seed_name = "coffee robusta"
	display_name = "coffee robusta bush"
	packet_icon = "seed-coffeer"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "coffeer-grow"
	plant_harvest_state = "coffeer-harvest"
	plant_dead_state = "coffee-dead"
	products = list(/obj/item/food/grown/coffee/robusta)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/coffee = list(1, 10))
	growth_stages = 5
	lifespan = 30
	maturation = 5
	production = 5
	yield = 5
	potency = 20
	harvest_repeat = TRUE

/obj/item/seeds/robusta
	name = "coffee robusta seed"
	seed_type = "robusta"

/datum/seed/tobacco
	name = "tobacco"
	seed_name = "tobacco"
	display_name = "tobacco plant"
	packet_icon = "seed-tobacco"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "tobacco-grow"
	plant_harvest_state = "tobacco-harvest"
	plant_dead_state = "tobacco-dead"
	products = list(/obj/item/food/grown/tobacco)
	chems = list(/datum/reagent/nicotine = list(1, 33), /datum/reagent/consumable/nutriment = list(1, 33))
	mutants = list("tobacco_space")
	growth_stages = 3
	lifespan = 25
	maturation = 5
	production = 5
	yield = 10
	potency = 20

/obj/item/seeds/tobacco
	name = "tobacco seed"
	seed_type = "tobacco"

/datum/seed/tobacco_space
	name = "tobacco_space"
	seed_name = "space tobacco"
	display_name = "space tobacco plant"
	packet_icon = "seed-stobacco"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "stobacco-grow"
	plant_harvest_state = "stobacco-harvest"
	plant_dead_state = "tobacco-dead"
	products = list(/obj/item/food/grown/tobacco/space)
	chems = list(/datum/reagent/medicine/dexalin = list(1, 20), /datum/reagent/nicotine = list(1, 12), /datum/reagent/consumable/nutriment = list(1, 33))
	growth_stages = 3
	lifespan = 25
	maturation = 5
	production = 5
	yield = 10
	potency = 20

/obj/item/seeds/tobacco_space
	name = "space tobacco seed"
	seed_type = "tobacco_space"

/datum/seed/cotton
	name = "cotton"
	seed_name = "cotton"
	display_name = "cotton"
	packet_icon = "seed-cotton"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "cotton-grow"
	plant_harvest_state = "cotton-harvest"
	plant_dead_state = "cotton-dead"
	products = list(/obj/item/stack/sheet/cloth)
	growth_stages = 3
	lifespan = 35
	maturation = 15
	production = 1
	yield = 2
	potency = 20

/obj/item/seeds/cotton
	name = "cotton seed"
	seed_type = "cotton"
