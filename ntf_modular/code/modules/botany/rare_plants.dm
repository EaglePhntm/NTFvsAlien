// The rarer plants of tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27. Most of these only show up as mutations.

/datum/seed/banana_bluespace
	name = "banana_bluespace"
	seed_name = "bluespace banana"
	display_name = "bluespace banana tree"
	packet_icon = "seed-banana-blue"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "banana-grow"
	plant_harvest_state = "bluespacebanana-harvest"
	plant_dead_state = "banana-dead"
	products = list(/obj/item/food/grown/banana/bluespace)
	chems = list(/datum/reagent/bluespace = list(1, 5), /datum/reagent/consumable/banana = list(1, 10), /datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/nutriment = list(1, 50))
	growth_stages = 6
	lifespan = 50
	maturation = 6
	production = 6
	yield = 3
	potency = 10
	harvest_repeat = TRUE
	genes = list(/datum/plant_gene/trait/slip, /datum/plant_gene/trait/teleport)
	instability = 15
	graft_gene = /datum/plant_gene/trait/teleport

/obj/item/seeds/banana_bluespace
	name = "bluespace banana seed"
	seed_type = "banana_bluespace"

/datum/seed/cherry_bomb
	name = "cherry_bomb"
	seed_name = "cherry bomb"
	display_name = "cherry bomb tree"
	packet_icon = "seed-cherry_bomb"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "cherry-grow"
	plant_harvest_state = "cherry-harvest"
	plant_dead_state = "cherry-dead"
	products = list(/obj/item/food/grown/cherry_bomb)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 10), /datum/reagent/consumable/sugar = list(1, 10), /datum/reagent/gunpowder = list(1, 1))
	growth_stages = 5
	lifespan = 35
	maturation = 5
	production = 5
	yield = 3
	potency = 10
	genes = list(/datum/plant_gene/trait/bomb_plant, /datum/plant_gene/trait/modified_volume/cherry_bomb)
	instability = 15

/obj/item/seeds/cherry_bomb
	name = "cherry bomb seed"
	seed_type = "cherry_bomb"

/datum/seed/firelemon
	name = "firelemon"
	seed_name = "combustible lemon"
	display_name = "combustible lemon tree"
	packet_icon = "seed-firelemon"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "lime-grow"
	plant_harvest_state = "firelemon-harvest"
	plant_dead_state = "lime-dead"
	products = list(/obj/item/food/grown/firelemon)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20), /datum/reagent/fuel = list(1, 20))
	growth_stages = 6
	lifespan = 55
	maturation = 6
	production = 6
	yield = 4
	potency = 10
	harvest_repeat = TRUE
	genes = list(/datum/plant_gene/trait/bomb_plant/potency_based)
	instability = 5

/obj/item/seeds/firelemon
	name = "combustible lemon seed"
	seed_type = "firelemon"

/datum/seed/orange_3d
	name = "orange_3d"
	seed_name = "extradimensional orange"
	display_name = "extradimensional orange tree"
	packet_icon = "seed-orange"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "lime-grow"
	plant_harvest_state = "orange-harvest"
	plant_dead_state = "lime-dead"
	products = list(/obj/item/food/grown/orange_3d)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/nutriment = list(1, 20), /datum/reagent/medicine/dylovene = list(1, 7))
	growth_stages = 6
	lifespan = 60
	maturation = 6
	production = 6
	yield = 5
	potency = 20
	harvest_repeat = TRUE
	genes = null
	instability = 15

/obj/item/seeds/orange_3d
	name = "extradimensional orange seed"
	seed_type = "orange_3d"

/datum/seed/snapcorn
	name = "snapcorn"
	seed_name = "snapcorn"
	display_name = "snapcorn stalks"
	packet_icon = "seed-snapcorn"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_vegetables.dmi'
	plant_grow_state = "corn-grow"
	plant_harvest_state = "snapcorn-harvest"
	plant_dead_state = "corn-dead"
	products = list(/obj/item/grown/snapcorn)
	chems = list(/datum/reagent/consumable/cornoil = list(1, 5), /datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/nutriment = list(1, 10))
	growth_stages = 3
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	genes = null
	instability = 15

/obj/item/seeds/snapcorn
	name = "snapcorn seed"
	seed_type = "snapcorn"

/datum/seed/durathread
	name = "durathread"
	seed_name = "durathread"
	display_name = "durathread"
	packet_icon = "seed-durathread"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "durathread-grow"
	plant_harvest_state = "durathread-harvest"
	plant_dead_state = "cotton-dead"
	products = list(/obj/item/stack/sheet/durathread)
	growth_stages = 3
	lifespan = 80
	maturation = 15
	production = 1
	yield = 2
	potency = 50
	genes = null
	instability = 15

/obj/item/seeds/durathread
	name = "durathread seed"
	seed_type = "durathread"

/datum/seed/gatfruit
	name = "gatfruit"
	seed_name = "gatfruit"
	display_name = "gatfruit tree"
	packet_icon = "seed-gatfruit"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "gatfruit-grow"
	plant_harvest_state = "gatfruit-harvest"
	plant_dead_state = "gatfruit-dead"
	products = list(/obj/item/food/grown/gatfruit)
	chems = list(/datum/reagent/sulfur = list(1, 10), /datum/reagent/carbon = list(1, 10), /datum/reagent/nitrogen = list(1, 14), /datum/reagent/potassium = list(1, 20), /datum/reagent/toxin = list(1, 3))
	growth_stages = 2
	lifespan = 60 // Has to live long enough to bear fruit
	maturation = 40
	production = 10
	yield = 2
	potency = 60
	harvest_repeat = TRUE
	genes = null
	instability = 5

/obj/item/seeds/gatfruit
	name = "gatfruit seed"
	seed_type = "gatfruit"

/datum/seed/grass_fairy
	name = "grass_fairy"
	seed_name = "fairygrass"
	display_name = "fairygrass"
	packet_icon = "seed-fairygrass"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "fairygrass-grow"
	plant_harvest_state = "fairygrass-harvest"
	plant_dead_state = "fairygrass-dead"
	products = list(/obj/item/food/grown/grass/fairy)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 50), /datum/reagent/hydrogen = list(1, 20), /datum/reagent/space_drugs = list(1, 7))
	growth_stages = 2
	lifespan = 40
	maturation = 2
	production = 5
	yield = 5
	potency = 10
	harvest_repeat = TRUE
	genes = list(/datum/plant_gene/trait/glow/blue)
	instability = 10
	graft_gene = /datum/plant_gene/trait/glow/blue

/obj/item/seeds/grass_fairy
	name = "fairygrass seed"
	seed_type = "grass_fairy"

/datum/seed/grass_carpet
	name = "grass_carpet"
	seed_name = "carpet"
	display_name = "carpet"
	packet_icon = "seed-carpet"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "grass-grow"
	plant_harvest_state = "carpet-harvest"
	plant_dead_state = "grass-dead"
	products = list(/obj/item/food/grown/grass/carpet)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 50), /datum/reagent/hydrogen = list(1, 20))
	growth_stages = 2
	lifespan = 40
	maturation = 2
	production = 5
	yield = 5
	potency = 10
	harvest_repeat = TRUE
	genes = null
	instability = 10

/obj/item/seeds/grass_carpet
	name = "carpet seed"
	seed_type = "grass_carpet"

/datum/seed/shrub
	name = "shrub"
	seed_name = "shrub"
	display_name = "shrubbery"
	packet_icon = "seed-shrub"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "shrub-grow"
	plant_harvest_state = "shrub-harvest"
	plant_dead_state = "shrub-dead"
	products = list(/obj/item/grown/shrub)
	growth_stages = 3
	lifespan = 40
	maturation = 4
	production = 6
	yield = 2
	potency = 10
	genes = null
	instability = 10

/obj/item/seeds/shrub
	name = "shrub seed"
	seed_type = "shrub"

/datum/seed/organ_tree
	name = "organ_tree"
	seed_name = "organ tree"
	display_name = "organ tree"
	packet_icon = "seed-organ"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "organ-grow"
	plant_harvest_state = "organ-harvest"
	plant_dead_state = "organ-dead"
	products = list(/obj/item/organ/heart)
	growth_stages = 3
	lifespan = 25
	maturation = 5
	production = 15 
	yield = 1
	potency = 10
	harvest_style = HARVEST_ORGANS
	genes = list(/datum/plant_gene/trait/complex_harvest)
	instability = 2

/obj/item/seeds/organ_tree
	name = "organ tree seed"
	seed_type = "organ_tree"

/datum/seed/kronkus
	name = "kronkus"
	seed_name = "kronkus"
	display_name = "kronkus vine"
	packet_icon = "seed-kronkus"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "kronkus-grow"
	plant_harvest_state = "kronkus-harvest"
	plant_dead_state = "kronkus-dead"
	products = list(/obj/item/food/grown/kronkus)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20))
	growth_stages = 3
	lifespan = 60
	maturation = 6
	production = 4
	yield = 3
	potency = 10
	genes = null
	instability = 5

/obj/item/seeds/kronkus
	name = "kronkus seed"
	seed_type = "kronkus"

/datum/seed/cannabis_anti
	name = "cannabis_anti"
	seed_name = "anti weed"
	display_name = "anti weed"
	packet_icon = "seed-ocannabis"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "ocannabis-grow"
	plant_harvest_state = "ocannabis-harvest"
	plant_dead_state = "cannabis-dead"
	products = list(/obj/item/food/grown/cannabis/anti)
	chems = list(/datum/reagent/medicine/dylovene = list(1, 3), /datum/reagent/medicine/ethylredoxrazine = list(1, 5))
	growth_stages = 1
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE
	genes = list(/datum/plant_gene/trait/glow/shadow)
	instability = 0

/obj/item/seeds/cannabis_anti
	name = "anti weed seed"
	seed_type = "cannabis_anti"

/datum/seed/cannabis_death
	name = "cannabis_death"
	seed_name = "deathweed"
	display_name = "deathweed"
	packet_icon = "seed-blackcannabis"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "blackcannabis-grow"
	plant_harvest_state = "blackcannabis-harvest"
	plant_dead_state = "cannabis-dead"
	products = list(/obj/item/food/grown/cannabis/death)
	chems = list(/datum/reagent/toxin/cyanide = list(1, 3), /datum/reagent/space_drugs = list(1, 7))
	growth_stages = 1
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE
	genes = null
	instability = 15

/obj/item/seeds/cannabis_death
	name = "deathweed seed"
	seed_type = "cannabis_death"

/datum/seed/cannabis_ultimate
	name = "cannabis_ultimate"
	seed_name = "omega weed"
	display_name = "omega weed"
	packet_icon = "seed-ocannabis"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "ocannabis-grow"
	plant_harvest_state = "ocannabis-harvest"
	plant_dead_state = "cannabis-dead"
	products = list(/obj/item/food/grown/cannabis/ultimate)
	chems = list(/datum/reagent/space_drugs = list(1, 3), /datum/reagent/toxin/mindbreaker = list(1, 3), /datum/reagent/mercury = list(1, 7), /datum/reagent/lithium = list(1, 7), /datum/reagent/medicine/tricordrazine = list(1, 7), /datum/reagent/medicine/synaptizine = list(1, 7), /datum/reagent/consumable/psilocybin = list(1, 7), /datum/reagent/impedrezene = list(1, 7), /datum/reagent/consumable/lipozine = list(1, 7), /datum/reagent/nicotine = list(1, 10))
	growth_stages = 1
	lifespan = 25
	maturation = 8
	production = 6
	yield = 3
	potency = 20
	harvest_repeat = TRUE
	genes = list(/datum/plant_gene/trait/glow/green, /datum/plant_gene/trait/modified_volume/omega_weed)
	instability = 15
	graft_gene = /datum/plant_gene/trait/glow/green

/obj/item/seeds/cannabis_ultimate
	name = "omega weed seed"
	seed_type = "cannabis_ultimate"

/datum/seed/starthistle
	name = "starthistle"
	seed_name = "starthistle"
	display_name = "starthistle"
	packet_icon = "seed-starthistle"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "starthistle-grow"
	plant_harvest_state = "starthistle-harvest"
	plant_dead_state = "starthistle-dead"
	products = list(/obj/item/seeds/starthistle)
	growth_stages = 3
	lifespan = 70
	maturation = 5
	production = 1
	yield = 2
	potency = 10
	harvest_style = HARVEST_SEEDS
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy)
	instability = 15
	graft_gene = /datum/plant_gene/trait/plant_type/weed_hardy

/obj/item/seeds/starthistle
	name = "starthistle seed"
	seed_type = "starthistle"

/datum/seed/corpse_flower
	name = "corpse_flower"
	seed_name = "corpse flower"
	display_name = "corpse flower"
	packet_icon = "seed-corpse-flower"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "corpse-flower-grow"
	plant_harvest_state = "corpse-flower-harvest"
	plant_dead_state = "corpse-flower-dead"
	products = list(/obj/item/seeds/corpse_flower)
	chems = list(/datum/reagent/toxin = list(1, 10), /datum/reagent/fluorine = list(1, 10))
	growth_stages = 3
	lifespan = 70
	maturation = 5
	production = 2
	yield = 2
	potency = 10
	harvest_style = HARVEST_SEEDS
	genes = list(/datum/plant_gene/trait/gas_production)
	instability = 15
	graft_gene = /datum/plant_gene/trait/plant_type/weed_hardy

/obj/item/seeds/corpse_flower
	name = "corpse flower seed"
	seed_type = "corpse_flower"

/datum/seed/galaxythistle
	name = "galaxythistle"
	seed_name = "galaxythistle"
	display_name = "galaxythistle"
	packet_icon = "seed-galaxythistle"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "galaxythistle-grow"
	plant_harvest_state = "galaxythistle-harvest"
	plant_dead_state = "galaxythistle-dead"
	products = list(/obj/item/food/grown/galaxythistle)
	chems = list(/datum/reagent/consumable/nutriment = list(1, 20), /datum/reagent/medicine/silibinin = list(1, 10))
	growth_stages = 3
	lifespan = 70
	maturation = 3
	production = 2
	yield = 2
	potency = 25
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy, /datum/plant_gene/trait/invasive/galaxythistle)
	instability = 15
	graft_gene = /datum/plant_gene/trait/invasive

/obj/item/seeds/galaxythistle
	name = "galaxythistle seed"
	seed_type = "galaxythistle"

/datum/seed/carbon_rose
	name = "carbon_rose"
	seed_name = "carbon rose"
	display_name = "carbon rose flower"
	packet_icon = "seed-carbonrose"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "carbonrose-grow"
	plant_harvest_state = "carbonrose-harvest"
	plant_dead_state = "carbonrose-dead"
	products = list(/obj/item/grown/carbon_rose)
	growth_stages = 3
	lifespan = 25
	maturation = 6
	production = 6
	yield = 6
	potency = 15
	chems = list(/datum/reagent/carbon = list(1, 10))
	genes = list(/datum/plant_gene/trait/preserved)
	instability = 3
	graft_gene = /datum/plant_gene/reagent/preset/carbon

/obj/item/seeds/carbon_rose
	name = "carbon rose seed"
	seed_type = "carbon_rose"

/datum/seed/novaflower
	name = "novaflower"
	seed_name = "novaflower"
	display_name = "novaflowers"
	packet_icon = "seed-novaflower"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_flowers.dmi'
	plant_grow_state = "novaflower-grow"
	plant_harvest_state = "novaflower-harvest"
	plant_dead_state = "sunflower-dead"
	products = list(/obj/item/grown/novaflower)
	chems = list(/datum/reagent/consumable/capsaicin/condensed = list(1, 4), /datum/reagent/consumable/capsaicin = list(1, 3), /datum/reagent/toxin/acid = list(1, 20))
	growth_stages = 3
	lifespan = 25
	maturation = 6
	production = 2
	yield = 2
	potency = 10
	genes = list(/datum/plant_gene/trait/backfire/novaflower_heat, /datum/plant_gene/trait/attack/novaflower_attack, /datum/plant_gene/trait/preserved)
	instability = 1

/obj/item/seeds/novaflower
	name = "novaflower seed"
	seed_type = "novaflower"

/datum/seed/bamboo
	name = "bamboo"
	seed_name = "bamboo"
	display_name = "bamboo"
	packet_icon = "seed-bamboo"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "bamboo-grow"
	plant_harvest_state = "bamboo-harvest"
	plant_dead_state = "bamboo-dead"
	products = list(/obj/item/grown/log/bamboo)
	growth_stages = 3
	lifespan = 80
	maturation = 15
	production = 2
	yield = 5
	potency = 50
	harvest_repeat = TRUE
	genes = null
	instability = 5

/obj/item/seeds/bamboo
	name = "bamboo seed"
	seed_type = "bamboo"

/datum/seed/steelcap
	name = "steelcap"
	seed_name = "steel-cap"
	display_name = "steel caps"
	seed_noun = "mycelium"
	packet_icon = "mycelium-steelcap"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_mushrooms.dmi'
	plant_grow_state = "steelcap-grow"
	plant_harvest_state = "steelcap-grow3"
	plant_dead_state = "towercap-dead"
	products = list(/obj/item/grown/log/steel)
	chems = list(/datum/reagent/iron = list(1, 20))
	growth_stages = 3
	lifespan = 80
	maturation = 15
	production = 1
	yield = 5
	potency = 50
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/obj/item/seeds/steelcap
	name = "steel-cap seed"
	seed_type = "steelcap"

/datum/seed/seedling
	name = "seedling"
	seed_name = "seedling"
	display_name = "seedling plant"
	packet_icon = "seed-seedling"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "seedling-grow"
	plant_harvest_state = "seedling-harvest"
	plant_dead_state = "seedling-dead"
	products = list(/mob/living/simple_animal/hostile/seedling)
	growth_stages = 2
	lifespan = 40
	maturation = 10
	production = 1
	yield = 1
	potency = 30
	harvest_style = HARVEST_SEEDLING
	genes = null
	instability = 15

/obj/item/seeds/seedling
	name = "seedling seed"
	seed_type = "seedling"

/datum/seed/seedling_evil
	name = "seedling_evil"
	seed_name = "seedling"
	display_name = "seedling plant"
	packet_icon = "seed-seedling-evil"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "seedling-grow"
	plant_harvest_state = "seedling-harvest"
	plant_dead_state = "seedling-dead"
	products = list(/mob/living/simple_animal/hostile/seedling/meanie)
	growth_stages = 2
	lifespan = 40
	maturation = 10
	production = 1
	yield = 1
	potency = 30
	harvest_style = HARVEST_SEEDLING
	genes = null
	instability = 15

/obj/item/seeds/seedling_evil
	name = "seedling seed"
	seed_type = "seedling_evil"

/datum/seed/plumb
	name = "plumb"
	seed_name = "plumb"
	display_name = "plumb tree"
	packet_icon = "seed-plumb"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing_fruits.dmi'
	plant_grow_state = "plum-grow"
	plant_harvest_state = "plumb-harvest"
	plant_dead_state = "plum-dead"
	products = list(/obj/item/food/grown/plum/plumb)
	chems = list(/datum/reagent/consumable/nutriment/vitamin = list(1, 25), /datum/reagent/consumable/nutriment = list(1, 10), /datum/reagent/mercury = list(1, 25))
	growth_stages = 6
	lifespan = 55
	maturation = 6
	production = 6
	yield = 5
	potency = 10
	harvest_repeat = TRUE
	genes = null
	instability = 5

/obj/item/seeds/plumb
	name = "plumb seed"
	seed_type = "plumb"

/datum/seed/replicapod
	name = "replicapod"
	seed_name = "replica pod"
	display_name = "replica pod"
	packet_icon = "seed-replicapod"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "replicapod-grow"
	plant_harvest_state = "replicapod-harvest"
	plant_dead_state = "replicapod-dead"
	products = list(/obj/item/seeds/replicapod)
	growth_stages = 6
	lifespan = 50
	maturation = 10
	production = 1
	yield = 1
	potency = 30
	harvest_style = HARVEST_POD_PERSON
	genes = null
	instability = 15

/obj/item/seeds/replicapod
	name = "replica pod seed"
	seed_type = "replicapod"

// ---- Strange seeds, different every time ----

/datum/seed/strange
	name = "strange"
	seed_name = "strange"
	display_name = "strange plant"
	packet_icon = "seed-x"
	packet_icon_file = 'ntf_modular/icons/obj/service/hydroponics/seeds.dmi'
	plant_icon_file = 'ntf_modular/icons/obj/service/hydroponics/growing.dmi'
	plant_grow_state = "xpod-grow"
	plant_harvest_state = "xpod-harvest"
	plant_dead_state = "xpod-dead"
	products = list(/obj/item/food/grown/random)
	growth_stages = 4
	lifespan = 25
	maturation = 6
	production = 6
	yield = 3
	potency = 10
	instability = 15

/obj/item/seeds/random
	name = "strange seed"
	desc = "Mysterious seeds as strange as their name implies. Spooky."
	seed_type = "strange"

/obj/item/seeds/random/Initialize(mapload, update = TRUE)
	. = ..()
	if(!update || !seed)
		return
	var/datum/seed/line = seed.make_unique()
	line.potency = rand(1, 50)
	line.yield = rand(1, 5)
	line.production = rand(4, 10)
	line.lifespan = rand(10, 60)
	line.endurance = rand(10, 60)
	line.instability = rand(5, 60)
	line.chems = list()
	if(prob(60))
		// Only things that already come out of plants, and some milder medicine and poison
		var/static/list/possible_chems = subtypesof(/datum/reagent/consumable) + list(
			/datum/reagent/medicine/inaprovaline,
			/datum/reagent/medicine/paracetamol,
			/datum/reagent/medicine/kelotane,
			/datum/reagent/medicine/bicaridine,
			/datum/reagent/medicine/dylovene,
			/datum/reagent/medicine/tricordrazine,
			/datum/reagent/medicine/alkysine,
			/datum/reagent/toxin/amatoxin,
			/datum/reagent/toxin/mindbreaker,
			/datum/reagent/toxin/carpotoxin,
			/datum/reagent/toxin/sleeptoxin,
			/datum/reagent/toxin/slimejelly,
			/datum/reagent/toxin/mutagen,
			/datum/reagent/space_drugs,
			/datum/reagent/bluespace,
			/datum/reagent/gunpowder,
		)
		for(var/i in 1 to rand(1, 3))
			line.chems[pick(possible_chems)] = list(1, rand(5, 25))
	if(prob(50))
		for(var/i in 1 to rand(1, 2))
			line.mutate_trait()
	line.register_line()
	seed = line
	seed_type = line.name

/obj/item/food/grown/random
	name = "strange plant"
	desc = "What could this even be?"
	icon = 'ntf_modular/icons/obj/service/hydroponics/harvest.dmi'
	icon_state = "crunchy"
	foodtypes = VEGETABLES
