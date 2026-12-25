// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: meatslab.dm

/obj/item/food/meat
	w_class = WEIGHT_CLASS_SMALL
	icon = 'ntf_modular/icons/obj/food/meat.dmi'

/obj/item/food/meat/slab
	parent_type = /obj/item/reagent_containers/food/snacks/meat
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "meat"
	desc = "A slab of meat."
	icon_state = "meat"
	bitesize = 3
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/consumable/nutriment/fat = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("meat" = 1)
	foodtypes = MEAT | RAW
	dry_result = /obj/item/food/sosjerky/healthy

/obj/item/food/meat/slab/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/meatsteak, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/reagent_containers/food/snacks/rawcutlet, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/meatproduct
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "meat product"
	icon_state = "meatproduct"
	desc = "A slab of station reclaimed and chemically processed meat product."
	tastes = list(
		"meat flavoring" = 2,
		"modified starches" = 2,
		"natural & artificial dyes" = 1,
		"butyric acid" = 1,
	)
	foodtypes = RAW | MEAT

/obj/item/food/meat/slab/meatproduct/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/meatproduct, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/bugmeat
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "bug meat"
	icon_state = "spidermeat"
	foodtypes = RAW | MEAT | BUGS

/obj/item/food/meat/slab/mouse
	name = "mouse meat"
	desc = "A slab of mouse meat. Best not eat it raw."
	foodtypes = RAW | MEAT | GORE

/obj/item/food/meat/slab/mothroach
	name = "mothroach meat"
	desc = "A light slab of meat."
	foodtypes = RAW | MEAT | GROSS

/obj/item/food/meat/slab/pug
	name = "pug meat"
	desc = "Tastes like... well you know..."
	foodtypes = RAW | MEAT | GORE

/obj/item/food/meat/slab/killertomato
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "killer tomato meat"
	desc = "A slice from a huge tomato."
	icon_state = "tomatomeat"
	list_reagents = list(/datum/reagent/consumable/nutriment = 2)
	tastes = list("tomato" = 1)
	foodtypes = FRUIT

/obj/item/food/meat/slab/killertomato/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/killertomato, rand(70 SECONDS, 85 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/killertomato/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/killertomato, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/spider
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "spider meat"
	desc = "A slab of spider meat. That is so Kafkaesque."
	icon_state = "spidermeat"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/toxin = 3,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	tastes = list("cobwebs" = 1)
	foodtypes = RAW | MEAT | TOXIC

/obj/item/food/meat/slab/spider/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/spider, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/spider/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/spider, rand(40 SECONDS, 70 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/goliath
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "goliath meat"
	desc = "A slab of goliath meat. It's not very edible now, but it grills well."
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/toxin = 5,
		/datum/reagent/consumable/nutriment/fat = 3,
	)
	icon_state = "goliathmeat"
	tastes = list("meat" = 1)
	foodtypes = RAW | MEAT | TOXIC

/obj/item/food/meat/slab/goliath/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/goliath, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/meatwheat
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "meatwheat clump"
	desc = "This doesn't look like meat, but your standards aren't <i>that</i> high to begin with."
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/blood = 5,
		/datum/reagent/consumable/nutriment/fat = 1,
	)
	icon_state = "meatwheat_clump"
	bitesize = 4
	tastes = list("meat" = 1, "wheat" = 1)

/obj/item/food/meat/slab/gorilla
	name = "gorilla meat"
	desc = "Much meatier than monkey meat."
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 7,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/consumable/nutriment/fat = 5,
	)

/obj/item/food/meat/rawbacon
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "raw piece of bacon"
	desc = "A raw piece of bacon."
	icon_state = "bacon"
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2, /datum/reagent/consumable/nutriment/fat = 3)
	tastes = list("bacon" = 1)
	foodtypes = RAW | MEAT
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/meat/rawbacon/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/bacon, rand(25 SECONDS, 45 SECONDS), TRUE, TRUE)

/obj/item/food/meat/bacon
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "piece of bacon"
	desc = "A delicious piece of bacon."
	icon_state = "baconcooked"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
		/datum/reagent/consumable/nutriment/fat = 2,
	)
	tastes = list("bacon" = 1)
	foodtypes = MEAT | BREAKFAST
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/meat/slab/penguin
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "penguin meat"
	icon_state = "birdmeat"
	desc = "A slab of penguin meat."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/consumable/nutriment/fat = 3)
	tastes = list("beef" = 1, "cod fish" = 1)

/obj/item/food/meat/slab/penguin/make_processable()
	. = ..()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/penguin, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/penguin/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/penguin, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/rawcrab
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "raw crab meat"
	desc = "A pile of raw crab meat."
	icon_state = "crabmeatraw"
	bitesize = 3
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 3, /datum/reagent/consumable/nutriment/fat = 3)
	tastes = list("raw crab" = 1)
	foodtypes = RAW | MEAT

/obj/item/food/meat/slab/rawcrab/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/crab, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/crab
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "crab meat"
	desc = "Some deliciously cooked crab meat."
	icon_state = "crabmeat"
	list_reagents = list(
		/datum/reagent/consumable/nutriment = 2,
		/datum/reagent/consumable/nutriment/vitamin = 2,
		/datum/reagent/consumable/nutriment/fat = 2,
	)
	tastes = list("crab" = 1)
	foodtypes = SEAFOOD
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/meat/slab/chicken
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "chicken meat"
	icon_state = "birdmeat"
	desc = "A slab of raw chicken. Remember to wash your hands!"
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 6)
	tastes = list("chicken" = 1)

/obj/item/food/meat/slab/chicken/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/chicken, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/chicken/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/chicken, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/pig
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "raw pork"
	desc = "A slab of raw pork. This little piggy went to the butcher's."
	icon_state = "pig_meat"
	tastes = list("pig" = 1)
	foodtypes = RAW | MEAT | GORE
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 2,
		/datum/reagent/consumable/nutriment/fat = 5,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)

/obj/item/food/meat/slab/pig/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/plain/pig, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/grassfed
	name = "eco meat"
	desc = "A slab of 100% grass fed award-winning farm meat."
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 3,
		/datum/reagent/consumable/nutriment/fat = 4,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)

/obj/item/food/meat/slab/blood_worm
	name = "blood worm meat"
	desc = "Who thought eating this would be a good idea? At least it's juicy..."
	foodtypes = RAW | MEAT | BUGS | GORE
	list_reagents = list(
		/datum/reagent/blood = 30,
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/consumable/nutriment/vitamin = 3,
		/datum/reagent/consumable/nutriment/fat = 2,
	)
	bitesize = 10

/obj/item/food/meat/slab/blood_worm/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/blood_worm, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/steak
	parent_type = /obj/item/reagent_containers/food/snacks/meatsteak
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "steak"
	desc = "A piece of hot spicy meat."
	icon_state = "meatsteak"
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 5,
		/datum/reagent/consumable/nutriment/fat = 2,
		/datum/reagent/consumable/nutriment/vitamin = 1,
	)
	foodtypes = MEAT
	tastes = list("meat" = 1)
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/meat/steak/plain
	parent_type = /obj/item/reagent_containers/food/snacks/meatsteak
	slice_path = null
	slices_num = 0

/obj/item/food/meat/steak/plain/human
	tastes = list("tender meat" = 1)
	foodtypes = MEAT | GORE

/obj/item/food/meat/steak/killertomato
	name = "killer tomato steak"
	tastes = list("tomato" = 1)
	foodtypes = FRUIT

/obj/item/food/meat/steak/bear
	name = "bear steak"
	tastes = list("meat" = 1, "salmon" = 1)

/obj/item/food/meat/steak/xeno
	name = "xeno steak"
	tastes = list("meat" = 1, "acid" = 1)

/obj/item/food/meat/steak/spider
	name = "spider steak"
	tastes = list("cobwebs" = 1)
	foodtypes = parent_type::foodtypes | TOXIC

/obj/item/food/meat/steak/goliath
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "goliath steak"
	desc = "A delicious steak from something that lives next to lava."
	icon_state = "goliathsteak"
	trash = null
	tastes = list("meat" = 1, "rock" = 1)

/obj/item/food/meat/steak/gondola
	name = "gondola steak"
	tastes = list("meat" = 1, "tranquility" = 1)

/obj/item/food/meat/steak/penguin
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "penguin steak"
	icon_state = "birdsteak"
	tastes = list("beef" = 1, "cod fish" = 1)

/obj/item/food/meat/steak/chicken
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "chicken steak" //Can you have chicken steaks? Maybe this should be renamed once it gets new sprites.
	icon_state = "birdsteak"
	tastes = list("chicken" = 1)

/obj/item/food/meat/steak/plain/human/lizard
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "lizard steak"
	icon_state = "birdsteak"
	tastes = list("juicy chicken" = 3, "scales" = 1)
	foodtypes = MEAT | GORE

/obj/item/food/meat/steak/meatproduct
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "thermally processed meat product"
	icon_state = "meatproductsteak"
	tastes = list(
		"enhanced char" = 2,
		"suspicious tenderness" = 2,
		"natural & artificial dyes" = 2,
		"emulsifying agents" = 1,
	)

/obj/item/food/meat/steak/plain/synth
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "synthsteak"
	desc = "A synthetic meat steak. It doesn't look quite right, now does it?"
	icon_state = "meatsteak_old"
	tastes = list("meat" = 4, "cryoxandone" = 1)

/obj/item/food/meat/steak/plain/pig
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "pork chops"
	desc = "A pork chop. Quit bustin' my chops!"
	icon_state = "pigsteak"
	tastes = list("pig" = 1)
	foodtypes = MEAT

/obj/item/food/meat/steak/blood_worm
	name = "blood worm steak"
	desc = "Now that's a bloody good steak!"
	tastes = list("meat" = 1)
	foodtypes = MEAT | BUGS

/obj/item/food/meat/rawcutlet
	parent_type = /obj/item/reagent_containers/food/snacks/rawcutlet
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "raw cutlet"
	desc = "A raw meat cutlet."
	icon_state = "rawcutlet"
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2)
	tastes = list("meat" = 1)
	foodtypes = MEAT | RAW

/obj/item/food/meat/rawcutlet/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/reagent_containers/food/snacks/cutlet, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/plain
	parent_type = /obj/item/reagent_containers/food/snacks/rawcutlet
	slice_path = null
	slices_num = 0
	foodtypes = MEAT

/obj/item/food/meat/rawcutlet/plain/human
	tastes = list("tender meat" = 1)
	foodtypes = MEAT | RAW | GORE

/obj/item/food/meat/rawcutlet/plain/human/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/plain/human, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/killertomato
	name = "raw killer tomato cutlet"
	tastes = list("tomato" = 1)
	foodtypes = FRUIT

/obj/item/food/meat/rawcutlet/killertomato/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/killertomato, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/bear
	name = "raw bear cutlet"
	tastes = list("meat" = 1, "salmon" = 1)

/obj/item/food/meat/rawcutlet/bear/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/bear, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/xeno
	name = "raw xeno cutlet"
	tastes = list("meat" = 1, "acid" = 1)

/obj/item/food/meat/rawcutlet/xeno/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/xeno, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/spider
	name = "raw spider cutlet"
	tastes = list("cobwebs" = 1)
	foodtypes = parent_type::foodtypes | TOXIC

/obj/item/food/meat/rawcutlet/spider/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/spider, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/gondola
	name = "raw gondola cutlet"
	tastes = list("meat" = 1, "tranquility" = 1)

/obj/item/food/meat/rawcutlet/gondola/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/gondola, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/penguin
	name = "raw penguin cutlet"
	tastes = list("beef" = 1, "cod fish" = 1)

/obj/item/food/meat/rawcutlet/penguin/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/penguin, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/rawcutlet/chicken
	name = "raw chicken cutlet"
	tastes = list("chicken" = 1)

/obj/item/food/meat/rawcutlet/chicken/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/cutlet/chicken, rand(35 SECONDS, 50 SECONDS), TRUE, TRUE)

/obj/item/food/meat/cutlet
	parent_type = /obj/item/reagent_containers/food/snacks/cutlet
	slice_path = null
	slices_num = 0
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "cutlet"
	desc = "A cooked meat cutlet."
	icon_state = "cutlet"
	bitesize = 2
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 2)
	tastes = list("meat" = 1)
	foodtypes = MEAT
	crafting_complexity = FOOD_COMPLEXITY_1

/obj/item/food/meat/cutlet/plain
	parent_type = /obj/item/reagent_containers/food/snacks/cutlet
	slice_path = null
	slices_num = 0

/obj/item/food/meat/cutlet/plain/human
	tastes = list("tender meat" = 1)
	foodtypes = MEAT | GORE

/obj/item/food/meat/cutlet/killertomato
	name = "killer tomato cutlet"
	tastes = list("tomato" = 1)
	foodtypes = FRUIT

/obj/item/food/meat/cutlet/bear
	name = "bear cutlet"
	tastes = list("meat" = 1, "salmon" = 1)

/obj/item/food/meat/cutlet/xeno
	name = "xeno cutlet"
	tastes = list("meat" = 1, "acid" = 1)

/obj/item/food/meat/cutlet/spider
	name = "spider cutlet"
	tastes = list("cobwebs" = 1)
	foodtypes = parent_type::foodtypes | TOXIC

/obj/item/food/meat/cutlet/gondola
	name = "gondola cutlet"
	tastes = list("meat" = 1, "tranquility" = 1)

/obj/item/food/meat/cutlet/penguin
	name = "penguin cutlet"
	tastes = list("beef" = 1, "cod fish" = 1)

/obj/item/food/meat/cutlet/chicken
	name = "chicken cutlet"
	tastes = list("chicken" = 1)

/obj/item/food/meat/slab/human
	parent_type = /obj/item/reagent_containers/food/snacks/meat/human
	slice_path = null
	slices_num = 0
	name = "meat"
	tastes = list("tender meat" = 1)
	foodtypes = MEAT | RAW | GORE

/obj/item/food/meat/slab/human/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/plain/human, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/human/make_processable()
	add_processing(TOOL_KNIFE,  /obj/item/food/meat/rawcutlet/plain/human, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/human/mutant/slime
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "slimemeat"
	desc = "Because jello wasn't offensive enough to vegans."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/toxin/slimejelly = 3)
	tastes = list("slime" = 1, "jelly" = 1)
	foodtypes = MEAT | RAW | TOXIC

/obj/item/food/meat/slab/human/mutant/golem
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "golemmeat"
	desc = "Edible rocks, welcome to the future."
	list_reagents = list(/datum/reagent/consumable/nutriment = 3, /datum/reagent/iron = 3)
	tastes = list("rock" = 1)
	foodtypes = MEAT | RAW | GROSS

/obj/item/food/meat/slab/human/mutant/golem/adamantine
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "agolemmeat"
	desc = "From the slime pen to the rune to the kitchen, science."
	foodtypes = MEAT | RAW | GROSS

/obj/item/food/meat/slab/human/mutant/lizard
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "lizardmeat"
	desc = "Delicious dino damage."
	tastes = list("meat" = 4, "scales" = 1)
	foodtypes = MEAT | RAW | GORE

/obj/item/food/meat/slab/human/mutant/lizard/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/plain/human/lizard, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)

/obj/item/food/meat/slab/human/mutant/shadow
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "shadowmeat"
	desc = "Ow, the edge."
	tastes = list("darkness" = 1, "meat" = 1)
	foodtypes = MEAT | RAW | GORE

/obj/item/food/meat/slab/human/mutant/fly
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "flymeat"
	desc = "Nothing says tasty like maggot filled radioactive mutant flesh."
	list_reagents = list(/datum/reagent/consumable/nutriment/protein = 4, /datum/reagent/uranium = 3)
	tastes = list("maggots" = 1, "the inside of a reactor" = 1)
	foodtypes = MEAT | RAW | GROSS | BUGS | GORE

/obj/item/food/meat/slab/human/mutant/moth
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "mothmeat"
	desc = "Unpleasantly powdery and dry. Kind of pretty, though."
	tastes = list(
		"dust" = 1,
		"powder" = 1,
		"meat" = 2,
	)
	foodtypes = MEAT | RAW | BUGS | GORE

/obj/item/food/meat/slab/human/mutant/skeleton
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "bone"
	icon_state = "skeletonmeat"
	desc = "There's a point where this needs to stop, and clearly we have passed it."
	tastes = list("bone" = 1)
	foodtypes = GROSS | GORE

/obj/item/food/meat/slab/human/mutant/skeleton/make_processable()
	return

/obj/item/food/meat/slab/human/mutant/skeleton/make_grillable()
	return

/obj/item/food/meat/slab/human/mutant/zombie
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	name = "meat (rotten)"
	icon_state = "rottenmeat"
	desc = "Halfway to becoming fertilizer for your garden."
	tastes = list("brains" = 1, "meat" = 1)
	foodtypes = RAW | MEAT | TOXIC | GORE | GROSS

/obj/item/food/meat/slab/human/mutant/ethereal
	icon = 'ntf_modular/icons/obj/food/meat.dmi'
	icon_state = "etherealmeat"
	desc = "So shiny you feel like ingesting it might make you shine too"
	list_reagents = list(/datum/reagent/consumable/liquidelectricity/enriched = 10)
	tastes = list("pure electricity" = 2, "meat" = 1)
	foodtypes = RAW | MEAT | TOXIC | GORE

/obj/item/food/meat/slab/gondola
	name = "gondola meat"
	desc = "According to legends of old, consuming raw gondola flesh grants one inner peace."
	list_reagents = list(
		/datum/reagent/consumable/nutriment/protein = 4,
		/datum/reagent/space_drugs = 5,
		/datum/reagent/consumable/nutriment/fat = 3,
	)
	tastes = list("meat" = 4, "tranquility" = 1)
	foodtypes = RAW | MEAT | GORE

/obj/item/food/meat/slab/gondola/make_processable()
	add_processing(TOOL_KNIFE, /obj/item/food/meat/rawcutlet/gondola, 3, 3 SECONDS, table_required = TRUE, action_verb = "Cut")

/obj/item/food/meat/slab/gondola/make_grillable()
	AddComponent(/datum/component/grillable, /obj/item/food/meat/steak/gondola, rand(30 SECONDS, 90 SECONDS), TRUE, TRUE)
