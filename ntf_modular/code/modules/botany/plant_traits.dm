// Which traits our plants start out with.
// Generated from the seeds in modules/hydroponics/grown/*.dm of tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

/datum/seed/aloe
	genes = null

/datum/seed/ambrosia
	genes = null
	instability = 15

/datum/seed/ambrosiagaia
	genes = null
	instability = 15
	weed_rate = 2
	weed_chance = 30

/datum/seed/apple
	genes = list(/datum/plant_gene/trait/one_bite)

/datum/seed/banana
	genes = list(/datum/plant_gene/trait/slip)
	instability = 10
	graft_gene = /datum/plant_gene/trait/slip

/datum/seed/banana_mime
	genes = list(/datum/plant_gene/trait/slip)
	instability = 10
	graft_gene = /datum/plant_gene/trait/slip

/datum/seed/barrelmelon
	genes = list(/datum/plant_gene/trait/brewing)
	instability = 15
	graft_gene = /datum/plant_gene/trait/brewing

/datum/seed/bell_pepper
	genes = null
	instability = 15

/datum/seed/berry
	genes = null
	instability = 15

/datum/seed/bluecherries
	genes = null
	instability = 15

/datum/seed/blumpkin
	genes = null

/datum/seed/bungofruit
	genes = null
	instability = 15

/datum/seed/butterbeans
	genes = null

/datum/seed/cabbage
	genes = null
	instability = 10

/datum/seed/cahnroot
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy, /datum/plant_gene/trait/soil_lover)
	instability = 10
	graft_gene = /datum/plant_gene/trait/plant_type/weed_hardy

/datum/seed/cannabis
	genes = null
	instability = 15

/datum/seed/cannabis_rainbow
	genes = null
	instability = 15

/datum/seed/cannabis_white
	genes = null
	instability = 15

/datum/seed/carrots
	genes = list(/datum/plant_gene/trait/soil_lover)
	instability = 15

/datum/seed/cherries
	genes = null
	instability = 15

/datum/seed/cherrybulbs
	genes = list(/datum/plant_gene/trait/glow/pink)
	instability = 15
	graft_gene = /datum/plant_gene/trait/glow/pink

/datum/seed/chili
	genes = null
	instability = 15

/datum/seed/cocoa
	genes = null
	instability = 15

/datum/seed/coffee
	genes = null
	instability = 15

/datum/seed/corn
	genes = null
	instability = 15

/datum/seed/cotton
	genes = null
	instability = 15

/datum/seed/cucumber
	genes = null
	instability = 15

/datum/seed/eggplant
	genes = null

/datum/seed/eggy
	genes = null

/datum/seed/flower
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy, /datum/plant_gene/trait/preserved)
	instability = 1
	graft_gene = /datum/plant_gene/trait/plant_type/weed_hardy

/datum/seed/fraxinella
	genes = null
	instability = 1
	graft_gene = /datum/plant_gene/trait/preserved

/datum/seed/garlic
	genes = null

/datum/seed/geranium
	genes = list(/datum/plant_gene/trait/preserved)
	instability = 1

/datum/seed/ghost_chili
	genes = list(/datum/plant_gene/trait/chem_heating, /datum/plant_gene/trait/backfire/chili_heat)
	instability = 15
	graft_gene = /datum/plant_gene/trait/chem_heating

/datum/seed/glowcap
	genes = list(/datum/plant_gene/trait/glow/red, /datum/plant_gene/trait/cell_charge, /datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 15
	graft_gene = /datum/plant_gene/trait/cell_charge

/datum/seed/grapes
	genes = null

/datum/seed/grass
	genes = null
	instability = 10

/datum/seed/greenbeans
	genes = list(/datum/plant_gene/trait/never_mutate)
	instability = 0
	graft_gene = /datum/plant_gene/trait/never_mutate

/datum/seed/herbs
	genes = null

/datum/seed/holymelon
	genes = list(/datum/plant_gene/trait/glow/yellow, /datum/plant_gene/trait/anti_magic)
	instability = 15
	graft_gene = /datum/plant_gene/trait/glow/yellow

/datum/seed/jumpingbeans
	genes = list(/datum/plant_gene/trait/stable_stats)
	instability = 15
	graft_gene = /datum/plant_gene/trait/stable_stats

/datum/seed/jupitercup
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism, /datum/plant_gene/trait/carnivory/jupitercup)
	instability = 15
	graft_gene = /datum/plant_gene/trait/carnivory
	chems = list(/datum/reagent/consumable/nutriment = list(1, 10), /datum/reagent/consumable/liquidelectricity = list(1, 10))

/datum/seed/koibeans
	genes = null

/datum/seed/korta_nut
	genes = list(/datum/plant_gene/trait/one_bite)

/datum/seed/korta_nut_sweet
	genes = list(/datum/plant_gene/trait/one_bite)

/datum/seed/kudzu
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy)
	instability = 15
	graft_gene = /datum/plant_gene/trait/plant_type/weed_hardy

/datum/seed/lanternfruit
	genes = list(/datum/plant_gene/trait/glow/yellow)
	instability = 15
	graft_gene = /datum/plant_gene/trait/glow/yellow

/datum/seed/laugh
	genes = list(/datum/plant_gene/trait/glow/purple, /datum/plant_gene/trait/plant_laughter)
	instability = 15
	graft_gene = /datum/plant_gene/trait/plant_laughter

/datum/seed/lemon
	genes = null

/datum/seed/lily
	genes = list(/datum/plant_gene/trait/preserved)
	instability = 1

/datum/seed/lime
	genes = null

/datum/seed/meatwheat
	genes = null
	instability = 15

/datum/seed/moonflower
	genes = list(/datum/plant_gene/trait/glow/purple, /datum/plant_gene/trait/preserved)
	instability = 1
	graft_gene = /datum/plant_gene/trait/glow/purple

/datum/seed/mushroom
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 15
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/nettle
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy, /datum/plant_gene/trait/attack/nettle_attack, /datum/plant_gene/trait/backfire/nettle_burn)
	instability = 15
	graft_gene = /datum/plant_gene/trait/plant_type/weed_hardy

/datum/seed/oat
	genes = null
	instability = 15

/datum/seed/odious_puffball
	genes = list(/datum/plant_gene/trait/smoke, /datum/plant_gene/trait/plant_type/fungal_metabolism, /datum/plant_gene/trait/squash)
	instability = 15
	graft_gene = /datum/plant_gene/trait/smoke

/datum/seed/olive
	genes = list(/datum/plant_gene/trait/one_bite)

/datum/seed/onion
	genes = null
	instability = 10
	weed_chance = 3

/datum/seed/onion_red
	genes = null
	instability = 10
	weed_chance = 1

/datum/seed/orange
	genes = null

/datum/seed/parsnip
	genes = list(/datum/plant_gene/trait/soil_lover)
	instability = 15

/datum/seed/peace
	genes = list(/datum/plant_gene/trait/glow/blue)
	instability = 15
	graft_gene = /datum/plant_gene/trait/glow/blue

/datum/seed/peanuts
	genes = list(/datum/plant_gene/trait/one_bite)

/datum/seed/peas
	genes = null
	instability = 15

/datum/seed/peppercorn
	genes = null
	instability = 15

/datum/seed/pineapple
	genes = list(/datum/plant_gene/trait/juicing)
	graft_gene = /datum/plant_gene/trait/juicing

/datum/seed/plum
	genes = list(/datum/plant_gene/trait/one_bite)

/datum/seed/potato
	genes = list(/datum/plant_gene/trait/battery, /datum/plant_gene/trait/one_bite, /datum/plant_gene/trait/soil_lover)
	graft_gene = /datum/plant_gene/trait/battery

/datum/seed/potato_sweet
	genes = list(/datum/plant_gene/trait/battery)
	graft_gene = /datum/plant_gene/trait/battery

/datum/seed/pumpkin
	genes = null

/datum/seed/rainbow_flower
	genes = list(/datum/plant_gene/trait/preserved)
	instability = 15
	graft_gene = /datum/plant_gene/trait/preserved

/datum/seed/redbeet
	genes = list(/datum/plant_gene/trait/soil_lover, /datum/plant_gene/trait/maxchem)
	instability = 15
	graft_gene = /datum/plant_gene/trait/maxchem

/datum/seed/rice
	genes = list(/datum/plant_gene/trait/semiaquatic)
	instability = 1

/datum/seed/robusta
	genes = null
	instability = 15

/datum/seed/rose
	genes = list(/datum/plant_gene/trait/backfire/rose_thorns, /datum/plant_gene/trait/preserved)
	instability = 15

/datum/seed/saltcane
	genes = null
	instability = 15

/datum/seed/shadowshroom
	genes = list(/datum/plant_gene/trait/glow/shadow, /datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 15
	graft_gene = /datum/plant_gene/trait/glow/shadow

/datum/seed/soybean
	genes = null

/datum/seed/sugarcane
	genes = null
	instability = 15

/datum/seed/tea
	genes = null

/datum/seed/tea_astra
	genes = null

/datum/seed/tobacco
	genes = null

/datum/seed/tobacco_space
	genes = null

/datum/seed/toechtauese
	genes = null
	instability = 15

/datum/seed/tomato
	genes = list(/datum/plant_gene/trait/squash)
	instability = 15
	graft_gene = /datum/plant_gene/trait/squash

/datum/seed/trumpet
	genes = list(/datum/plant_gene/trait/preserved)
	instability = 1
	weed_rate = 2
	weed_chance = 10
	graft_gene = /datum/plant_gene/reagent/preset/polypyr

/datum/seed/vanillapod
	genes = null
	instability = 15

/datum/seed/watermelon
	genes = null
	instability = 15

/datum/seed/wheat
	genes = null
	instability = 15

/datum/seed/whitebeets
	genes = list(/datum/plant_gene/trait/soil_lover)
	instability = 10

/datum/seed/ambrosia/deus
	genes = null
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/apple/gold
	genes = null
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/berry/glow
	genes = list(/datum/plant_gene/trait/glow/white)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/glow/white

/datum/seed/berry/poison
	genes = null
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/chili/ice
	genes = list(/datum/plant_gene/trait/chem_heating/cooling)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/chem_heating/cooling

/datum/seed/eggplant/eggs
	genes = null
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/flower/poppy
	genes = list(/datum/plant_gene/trait/preserved, /datum/plant_gene/trait/opium_production)
	instability = 1
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/flower/sunflower
	genes = list(/datum/plant_gene/trait/attack/sunflower_attack, /datum/plant_gene/trait/preserved)
	instability = 1
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/grapes/green
	genes = null
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/mushroom/glowshroom
	genes = list(/datum/plant_gene/trait/glow, /datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/glow

/datum/seed/mushroom/hallucinogenic
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/mushroom/plump
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/mushroom/poison
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/mushroom/towercap
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/mushroom/walking
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism, /datum/plant_gene/trait/mob_transformation/shroom)
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/eyes

/datum/seed/nettle/death
	genes = list(/datum/plant_gene/trait/plant_type/weed_hardy, /datum/plant_gene/trait/stinging, /datum/plant_gene/trait/attack/nettle_attack/death, /datum/plant_gene/trait/backfire/nettle_burn/death)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/stinging

/datum/seed/tomato/blood
	genes = list(/datum/plant_gene/trait/squash)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/squash

/datum/seed/tomato/blue
	genes = list(/datum/plant_gene/trait/slip)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/slip

/datum/seed/tomato/killer
	genes = list(/datum/plant_gene/trait/mob_transformation/tomato)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/squash

/datum/seed/berry/poison/death
	genes = list(/datum/plant_gene/trait/tox_resistance)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/tox_resistance

/datum/seed/mushroom/hallucinogenic/strong
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 10
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/mushroom/poison/death
	genes = list(/datum/plant_gene/trait/plant_type/fungal_metabolism)
	instability = 5
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/plant_type/fungal_metabolism

/datum/seed/tomato/blue/teleport
	genes = list(/datum/plant_gene/trait/squash, /datum/plant_gene/trait/slip, /datum/plant_gene/trait/teleport, /datum/plant_gene/trait/backfire/bluespace)
	instability = 15
	weed_rate = 1
	weed_chance = 5
	graft_gene = /datum/plant_gene/trait/teleport
