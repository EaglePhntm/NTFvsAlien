// The stranger things that go into food, ported from tgstation

/datum/reagent/toxin/slimejelly
	name = "Slime Jelly"
	description = "A gooey semi-liquid produced from one of the deadliest lifeforms in existence. SO REAL."
	color = "#a6959d"
	toxpwr = 0
	taste_description = "slime"
	taste_multi = 1.3

/datum/reagent/toxin/slimejelly/on_mob_life(mob/living/L, metabolism)
	if(prob(10))
		to_chat(L, span_danger("Your insides are burning!"))
		L.adjustToxLoss(rand(2, 6))
	else if(prob(40))
		L.heal_limb_damage(2)
	return ..()

/// We have no slimes to squeeze, but it can be mixed
/datum/chemical_reaction/slimejelly
	name = "Slime jelly"
	results = list(/datum/reagent/toxin/slimejelly = 5)
	required_reagents = list(/datum/reagent/fuel = 3, /datum/reagent/radium = 2, /datum/reagent/consumable/tinlux = 1)
	mob_react = FALSE

/datum/reagent/toxin/spore
	name = "Spore Toxin"
	description = "A natural toxin produced by blob spores that inhibits vision when ingested."
	color = "#9ACD32"
	toxpwr = 1
	taste_description = "spores"

/datum/reagent/toxin/spore/on_mob_life(mob/living/L, metabolism)
	L.adjust_blurriness(1)
	return ..()

/datum/reagent/toxin/mushroom_powder
	name = "Mushroom Powder"
	description = "Finely ground polypore mushrooms, ready to be steeped in water to make mushroom tea."
	color = "#67423A"
	toxpwr = 0.1
	taste_description = "mushrooms"

/datum/reagent/monkey_powder
	name = "Monkey Powder"
	description = "Just add water!"
	color = "#9C5A19"
	taste_description = "bananas"

/datum/chemical_reaction/monkey_powder
	name = "Monkey powder"
	results = list(/datum/reagent/monkey_powder = 5)
	required_reagents = list(/datum/reagent/consumable/banana = 1, /datum/reagent/consumable/nutriment = 2, /datum/reagent/consumable/liquidgibs = 1)

/datum/chemical_reaction/monkey
	name = "Monkey"
	required_reagents = list(/datum/reagent/monkey_powder = 50, /datum/reagent/water = 1)
	mob_react = FALSE

/datum/chemical_reaction/monkey/on_reaction(datum/reagents/holder, created_volume)
	. = ..()
	var/turf/location = get_turf(holder.my_atom)
	if(!location)
		return
	new /mob/living/carbon/human/species/monkey(location)
	location.visible_message(span_notice("A monkey bursts out of [holder.my_atom]!"))

/datum/reagent/lye
	name = "Lye"
	description = "Also known as sodium hydroxide. As a profession making this is somewhat underwhelming."
	color = "#FFFFD6"
	taste_description = "acid"

/datum/chemical_reaction/lye
	name = "Lye"
	results = list(/datum/reagent/lye = 3)
	required_reagents = list(/datum/reagent/sodium = 1, /datum/reagent/hydrogen = 1, /datum/reagent/oxygen = 1)

/datum/reagent/colorful_reagent
	name = "Colorful Reagent"
	description = "Thoroughly sample the rainbow."
	color = "#FF00FF"
	taste_description = "rainbows"
	var/static/list/random_colors = list("#00aedb", "#a200ff", "#f47835", "#d41243", "#d11141", "#00b159", "#00aedb", "#f37735", "#ffc425", "#008744", "#0057e7", "#d62d20", "#ffa700")

/datum/reagent/colorful_reagent/reaction_obj(obj/O, volume)
	if(volume >= 1 && isitem(O))
		O.color = pick(random_colors)

/datum/reagent/colorful_reagent/reaction_turf(turf/T, volume)
	if(volume >= 5)
		T.color = pick(random_colors)

/datum/chemical_reaction/colorful_reagent
	name = "Colorful reagent"
	results = list(/datum/reagent/colorful_reagent = 5)
	required_reagents = list(/datum/reagent/toxin/phoron = 1, /datum/reagent/radium = 1, /datum/reagent/space_drugs = 1, /datum/reagent/cryptobiolin = 1, /datum/reagent/consumable/triple_citrus = 1)

/// Molten fat that sets, candles in other words
/datum/chemical_reaction/candlefication
	name = "Candlefication"
	required_reagents = list(/datum/reagent/consumable/liquidgibs = 5, /datum/reagent/oxygen = 5)
	required_temp = 374
	mob_react = FALSE

/datum/chemical_reaction/candlefication/on_reaction(datum/reagents/holder, created_volume)
	. = ..()
	for(var/i in 1 to created_volume)
		new /obj/item/tool/candle(get_turf(holder.my_atom))

/datum/chemical_reaction/soapification
	name = "Soapification"
	required_reagents = list(/datum/reagent/consumable/liquidgibs = 10, /datum/reagent/lye = 10)
	required_temp = 374
	mob_react = FALSE

/datum/chemical_reaction/soapification/on_reaction(datum/reagents/holder, created_volume)
	. = ..()
	for(var/i in 1 to created_volume)
		new /obj/item/tool/soap(get_turf(holder.my_atom))

/datum/chemical_reaction/meatification
	name = "Meatification"
	required_reagents = list(/datum/reagent/consumable/liquidgibs = 10, /datum/reagent/consumable/nutriment = 10, /datum/reagent/carbon = 10)
	mob_react = FALSE

/datum/chemical_reaction/meatification/on_reaction(datum/reagents/holder, created_volume)
	. = ..()
	for(var/i in 1 to created_volume)
		new /obj/item/reagent_containers/food/snacks/meat(get_turf(holder.my_atom))

/datum/crafting_recipe/food/reaction/candle
	reaction = /datum/chemical_reaction/candlefication
	result = /obj/item/tool/candle

/datum/crafting_recipe/food/reaction/soap
	reaction = /datum/chemical_reaction/soapification
	result = /obj/item/tool/soap

/datum/crafting_recipe/food/reaction/meatification
	reaction = /datum/chemical_reaction/meatification
	result = /obj/item/reagent_containers/food/snacks/meat
	category = CAT_MEAT
