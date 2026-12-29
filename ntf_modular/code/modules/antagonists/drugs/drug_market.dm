/*
 * Drugs with names people know. Some start with a plant people know as well. How they are cooked is made up,
 * and what they do is a game effect.
 */
/datum/reagent/street/hemp
	name = "Ground Hemp"
	color = "#5f8a3a"
	taste_description = "hay"

/datum/reagent/street/coca
	name = "Coca Mash"
	color = "#4a7a52"
	taste_description = "bitter tea"

/datum/reagent/street/poppy
	name = "Poppy Sap"
	color = "#c8b48a"
	taste_description = "bitter milk"

/datum/reagent/street/poppy_tar
	name = "Poppy Tar"
	color = "#3a2418"
	taste_description = "burnt sugar"

/obj/structure/drug_plant/wild_hemp
	name = "wild hemp"
	desc = "It got here before the colony did, somehow. You can smell it from here."
	icon_state = "wild_hemp"
	harvest = /obj/item/drug_ingredient/wild_hemp

/obj/structure/drug_plant/coca_bush
	name = "coca bush"
	desc = "A bush with small oval leaves and red berries. Somebody must have planted it."
	icon_state = "coca_bush"
	harvest = /obj/item/drug_ingredient/coca

/obj/structure/drug_plant/poppies
	name = "poppies"
	desc = "Bright red flowers on thin stalks."
	icon_state = "poppies"
	harvest = /obj/item/drug_ingredient/poppy

/obj/item/drug_ingredient/wild_hemp
	name = "hemp bud"
	desc = "A sticky green bud. The smell stays on your fingers."
	icon_state = "ingredient_wild_hemp"
	ground_reagent = /datum/reagent/street/hemp

/obj/item/drug_ingredient/coca
	name = "coca leaves"
	desc = "A handful of oval leaves."
	icon_state = "ingredient_coca"
	ground_reagent = /datum/reagent/street/coca

/obj/item/drug_ingredient/poppy
	name = "poppy pod"
	desc = "What's left once the petals fall off."
	icon_state = "ingredient_poppy"
	ground_reagent = /datum/reagent/street/poppy

/datum/reagent/street/product/weed
	name = "Weed"
	description = "Dried green crumbs, pressed into a pill."
	color = "#6fa04a"
	taste_description = "a damp lawn"
	notes = "Slows you down a little, and nothing hurts much. Hard to take too much of."
	pain_relief = PAIN_REDUCTION_LIGHT
	slowdown = 0.15
	trip = 8
	overdose_threshold = 40
	overdose_crit_threshold = 60
	feelings = list("You could really go for a snack.", "That's actually pretty funny.", "Wait, what were you doing?")
	comedown = "You're hungry, and a bit dim."
	comedown_stamina = 5

/datum/reagent/street/product/cocaine
	name = "Cocaine"
	description = "A white powder, pressed into a pill."
	color = "#f4f4f0"
	taste_description = "a numb tongue"
	notes = "Quick on your feet and very sure of yourself, for a short while."
	slowdown = -0.2
	stamina = 2
	trip = 0
	custom_metabolism = REAGENTS_METABOLISM
	overdose_threshold = 15
	overdose_crit_threshold = 25
	feelings = list("You're right about everything.", "You should tell somebody your business idea.", "Why is everybody so slow?")
	comedown = "Everything you said sounds stupid now."
	comedown_stamina = 40

/datum/reagent/street/product/heroin
	name = "Heroin"
	description = "A brown powder, pressed into a pill."
	color = "#8a5a3a"
	taste_description = "vinegar"
	notes = "No pain at all, and no hurry either. Easy to take too much of, and that puts you to sleep."
	pain_relief = PAIN_REDUCTION_VERY_HEAVY
	slowdown = 0.6
	trip = 0
	overdose_threshold = 11
	overdose_crit_threshold = 18
	feelings = list("You're wrapped in a warm blanket.", "Nothing matters very much.", "Your eyes close by themselves.")
	comedown = "Every bone in your body aches."
	comedown_stamina = 60

/datum/reagent/street/product/meth
	name = "Meth"
	description = "Bluish crystals, pressed into a pill."
	color = "#a8d8f0"
	taste_description = "a burning battery"
	notes = "You run, you never tire, and you see things in the corners. It eats you up while it's at it."
	slowdown = -0.3
	stamina = 4
	trip = 5
	overdose_threshold = 14
	overdose_crit_threshold = 22
	feelings = list("You could take this whole wall apart. And put it back.", "Your teeth itch.", "They're watching you. Be faster.")
	comedown = "You crash. Hard."
	comedown_stamina = 90

/datum/reagent/street/product/meth/on_mob_life(mob/living/L, metabolism)
	if(prob(10))
		L.jitter(3)
	if(prob(5))
		L.apply_damage(1, TOX)
	return ..()

/datum/reagent/street/product/lsd
	name = "LSD"
	description = "A clear drop on something edible."
	color = "#e0b0ff"
	taste_description = "purple"
	notes = "The walls breathe and the floor has opinions. Doesn't help with anything."
	trip = 50
	overdose_threshold = 30
	overdose_crit_threshold = 50
	feelings = list("The walls are breathing.", "You can hear that colour.", "Your hands have always been hands. Think about that.")
	comedown = "The world folds itself back up."
	comedown_stamina = 10

/datum/reagent/street/product/lsd/on_mob_life(mob/living/L, metabolism)
	if(prob(25))
		L.hallucinate(5)
	return ..()

/datum/reagent/street/product/ecstasy
	name = "Ecstasy"
	description = "A colourful pill with a smiley on it."
	color = "#ff9ad0"
	taste_description = "soap and sugar"
	notes = "You can dance all night, and you want to hug everybody."
	pain_relief = PAIN_REDUCTION_LIGHT
	stamina = 3
	trip = 20
	overdose_threshold = 18
	overdose_crit_threshold = 28
	feelings = list("You have to tell everybody how much they mean to you.", "You can feel the beat in the floor.", "Your skin is made of music.")
	comedown = "You feel like the last one at the party."
	comedown_stamina = 50

/datum/drug_recipe/weed
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/hemp = 10)
	result = /datum/reagent/street/product/weed

/datum/drug_recipe/ecstasy
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/syrup = 10, /datum/reagent/street/jelly = 5)
	result = /datum/reagent/street/product/ecstasy

/datum/drug_recipe/cocaine
	tool = DRUG_TOOL_STILL
	ingredients = list(/datum/reagent/street/coca = 10, /datum/reagent/street/grit = 5)
	result = /datum/reagent/street/product/cocaine

/datum/drug_recipe/lsd
	tool = DRUG_TOOL_STILL
	ingredients = list(/datum/reagent/street/lantern_paste = 10, /datum/reagent/street/jelly = 5)
	result = /datum/reagent/street/product/lsd

/datum/drug_recipe/poppy_tar
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/poppy = 10)
	result = /datum/reagent/street/poppy_tar

/datum/drug_recipe/heroin
	tool = DRUG_TOOL_STILL
	ingredients = list(/datum/reagent/street/poppy_tar = 10, /datum/reagent/street/syrup = 5)
	result = /datum/reagent/street/product/heroin

/datum/drug_recipe/meth
	tool = DRUG_TOOL_BURNER
	ingredients = list(/datum/reagent/street/lantern_paste = 10, /datum/reagent/street/jelly = 10)
	result = /datum/reagent/street/product/meth

// ---- The kit in requisitions ----

/datum/supply_packs/medical/field_lab
	name = "Portable kitchen chemistry set"
	notes = "Contains a grinder, a still, a burner, a pill press, beakers, pill boxes and a used notebook. Colonial Marshals are told about every order."
	contains = list(/obj/item/storage/box/field_lab/ordered)
	cost = 600

/// How many of the pack are in a list of packs or a cart.
/proc/count_field_labs(list/packs)
	. = 0
	for(var/pack in packs)
		if(pack == /datum/supply_packs/medical/field_lab)
			. += packs[pack] || 1
		else if(istype(pack, /datum/supply_packs/medical/field_lab))
			.++

/// The plants it takes have to grow somewhere, also in rounds without a dealer.
/obj/item/storage/box/field_lab/ordered/Initialize(mapload)
	. = ..()
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(grow_drug_plants))

/// Tells the police that somebody ordered drug making gear, and who.
/proc/report_field_lab_order(mob/living/buyer, amount)
	if(!amount)
		return
	var/message = "Requisitions flagged an order for [amount == 1 ? "a portable drug lab" : "[amount] portable drug labs"], paid for by [buyer.real_name] of [buyer.faction]."
	log_game("[key_name(buyer)] ordered [amount] field lab\s from requisitions.")
	var/alert = text2path("/proc/cmb_radio_alert") // Comes with the marshals' radio.
	if(alert)
		call(alert)(message, buyer)
	else
		broadcast_anonymously("[message] Location: [get_area_name(buyer, TRUE)].", "CMB Dispatch", FREQ_CMB)

/datum/controller/subsystem/points/buy_cart(mob/living/user)
	var/labs = count_field_labs(shopping_cart)
	. = ..()
	if(labs && !length(shopping_cart)) // It is emptied once it's paid for.
		report_field_lab_order(user, labs)

/datum/controller/subsystem/points/approve_request(datum/supply_order/O, mob/living/user)
	var/was_open = !approvedrequests["[O.id]"]
	. = ..()
	if(was_open && approvedrequests["[O.id]"])
		report_field_lab_order(user, count_field_labs(O.pack))
