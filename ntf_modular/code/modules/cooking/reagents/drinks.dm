// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// The drinks that were not here yet, and how to mix the ones that nobody could make.

/datum/reagent/consumable/ethanol/rum/aged
	name = "Aged Rum"
	description = "Sink me! That's some fancy rum to share with buckoos."
	color = "#c0b675"
	boozepwr = 70
	taste_description = "extra-spiked butterscotch"

/datum/reagent/consumable/ethanol/boston_sour
	name = "Boston Sour"
	description = "Whiskey sour texturally elevated by an egg white."
	boozepwr = 35
	color = "#ddc28b"
	taste_description = "foamy lemony sourness"

/datum/reagent/consumable/ethanol/star
	name = "Star"
	description = "A blend of applejack and vermouth accented with bitters."
	boozepwr = 40
	color = "#e5a654"
	taste_description = "vinous apples"

/datum/reagent/consumable/ethanol/old_fashioned
	name = "Old Fashioned"
	description = "By some measures the first cocktail, made by flavoring a hard spirit with sugar and bitters, with the spirit in question most often being whiskey in modern times."
	boozepwr = 60
	color = "#b4a287"
	taste_description = "rounded out whiskey"

/datum/reagent/consumable/ethanol/sazerac
	name = "Sazerac"
	description = "Whiskey made aromatic by absinthe and creole bitters."
	boozepwr = 65
	color = "#f43f69"
	taste_description = "flowery anise-scented whiskey"

/datum/reagent/consumable/ethanol/amaretto_sour
	name = "Amaretto Sour"
	description = "A sour made with sweet amaretto."
	boozepwr = 15
	color = "#ddc28b"
	taste_description = "foamy lemony sweetness"

/datum/reagent/consumable/ethanol/ramos_gin_fizz
	name = "Ramos Gin Fizz"
	description = "A complex twist on the concept of a gin fizz, adding cream and egg white along side lemon juice for an incomparable textural experience. In this version, the drink's signature usage of orange blossom water is replaced with a drop of orange liqueur."
	boozepwr = 35
	color = "#f9e7c2"
	taste_description = "creamy fluffy citrusy gin"

/datum/reagent/consumable/ethanol/french_75
	name = "French 75"
	description = "A sophisticated cocktail made by strengthening champagne with gin, then flavoring with lemon juice and sugar."
	boozepwr = 30
	color = "#ffffc1"
	taste_description = "glory and gunnery"

/datum/reagent/consumable/ethanol/sangria
	name = "Sangria"
	description = "A blood-red wine punch strengthened with liquor and sweetened with as much chopped fruit as one can get their hands on."
	boozepwr = 20
	color = "#c4383b"
	taste_description = "refreshing fruity wine"

/datum/reagent/consumable/ethanol/suffering_bastard
	name = "Suffering Bastard"
	description = "A tiki style hangover cure made from ginger beer, spirits, and bitters."
	boozepwr = 20
	color = "#e8ca78"
	taste_description = "ginger-flavored recuperation"

/datum/reagent/consumable/ethanol/blue_blazer
	name = "Blue Blazer"
	description = "The signature drink of a legendary bartender from the 19th century. While remembered for how he innovated the art of bartending, at the end of the day this drink is really just warmed and sweetened whiskey."
	boozepwr = 25
	color = "#b5949b"
	taste_description = "scorched sweet whiskey"

/datum/reagent/consumable/ethanol/hot_toddy
	name = "Hot Toddy"
	description = "A warmed blend of spirits, sugar, and spices. While the concept is ancient, this preparation with cognac and refined sugar is a bit more modern."
	boozepwr = 25
	color = "#f2d2b4"
	taste_description = "the warmth of a comfy fireplace"

/datum/reagent/consumable/ethanol/tizirian_sour
	name = "Tizirian Sour"
	description = "A twist on a trinidad sour, using korta nectar in place of orgeat. Despite the name, it was invented by a martian barkeep."
	boozepwr = 35
	color = "#9b4b3a"
	taste_description = "sweetened and spiced bitterness"

/datum/reagent/consumable/ethanol/daiquiri
	name = "Daiquiri"
	description = "In some ways the ultimate tropical cocktail, very few rum drinks are not in some way a descendant of this classic."
	boozepwr = 35
	color = "#b6d3a6"
	taste_description = "crisp lime"

/datum/reagent/consumable/ethanol/flip_cocktail
	name = "Flip Cocktail"
	description = "A simplified and modernized adaptation of a much older drink that predates the Cocktail. While the older version used ale and was heated before it was drunk, this version is chilled. Really, the main similarity is the use of a whole egg."
	boozepwr = 30
	color = "#dddfca"
	taste_description = "creamy brandy and nutmeg"

/datum/reagent/consumable/fruit_punch
	name = "fruit punch"
	description = "Impossibly sweet fruit punch. Nobody knows what fruits were used to make it, not even it's creators... \
		It's unique recipe heals and rejuvinates the drinker, but is unsafe to consume without the support of a nearby watercooler."
	color = "#f7b2e3"
	taste_description = "dangerously sweet fruit"

/datum/reagent/consumable/ethanol/bitters_soda
	name = "Bitters and Soda"
	description = "A simple beverage of soda water flavored with aromatic bitters. Soothes upset stomachs."
	boozepwr = 0
	color = "#f1c1b3"
	taste_description = "mild aromatics"

/datum/reagent/consumable/lean
	name = "Lean"
	description = "The drank that makes you go wheezy."
	color = "#DE55ED"
	taste_description = "purple and a hint of opioid."

/datum/glass_style/drinking_glass/boston_sour
	required_drink_type = /datum/reagent/consumable/ethanol/boston_sour
	name = "Boston Sour"
	desc = "A classic twist upon a whiskey sour that uses an egg white to provide texture and structure. Despite what some say, the egg white is not sterilized by the alcohol of the whiskey, but if the eggs are handled properly it's probably fine..."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "boston_sour"

/datum/glass_style/drinking_glass/star
	required_drink_type = /datum/reagent/consumable/ethanol/star
	name = "Star"
	desc = "This cocktail takes rustic applejack and refines it with sweet vermouth. As comfortable out in the orchard as it is within the estate."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "star"

/datum/glass_style/drinking_glass/old_fashioned
	required_drink_type = /datum/reagent/consumable/ethanol/old_fashioned
	name = "Old Fashioned"
	desc = "The original Cocktail... With some added anachronisms."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "old_fashioned"

/datum/glass_style/drinking_glass/sazerac
	required_drink_type = /datum/reagent/consumable/ethanol/sazerac
	name = "Sazerac"
	desc = "A classic cocktail from New Orleans, this drink uses creole style bitters and an absinthe rinse of the serving glass to impart a delightful anise scent."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "sazerac"

/datum/glass_style/drinking_glass/amaretto_sour
	required_drink_type = /datum/reagent/consumable/ethanol/amaretto_sour
	name = "Amaretto Sour"
	desc = "This sweet play on the sour formula has gained popularity among tizirian audiences due to it's nutty-eggy nature. It's still perfectly suited to most anyone's palette, as long as they're not vegan."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "amaretto_sour"

/datum/glass_style/drinking_glass/ramos_gin_fizz
	required_drink_type = /datum/reagent/consumable/ethanol/ramos_gin_fizz
	name = "Ramos Gin Fizz"
	desc = "This cocktail commits the heresy of combining citrus and cream, but with proper technique avoids curdling and creates a beautifully textural head of foam. Famously delicious, famously innovative, famously annoying to make."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "ramos_gin_fizz"

/datum/glass_style/drinking_glass/french_75
	required_drink_type = /datum/reagent/consumable/ethanol/french_75
	name = "French 75"
	desc = "Named after a field artillery piece used by french forces in the early 20th century, this classy champagne cocktail has changed many times throughout history, although it's ability to evoke victory has remained constant."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "french_75"

/datum/glass_style/drinking_glass/sangria
	required_drink_type = /datum/reagent/consumable/ethanol/sangria
	name = "Sangria"
	desc = "A wine punch for hot summer days. No bloodletting is involved in it's creation, one hopes."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "sangria"

/datum/glass_style/drinking_glass/suffering_bastard
	required_drink_type = /datum/reagent/consumable/ethanol/suffering_bastard
	name = "Suffering Bastard"
	desc = "Originally meant as a hangover cure for soldiers away from home, then later adapted into tiki aesthetics, this drink has an uncanny ability to cure headaches and settle stomachs."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "suffering_bastard"

/datum/glass_style/drinking_glass/blue_blazer
	required_drink_type = /datum/reagent/consumable/ethanol/blue_blazer
	name = "Blue Blazer"
	desc = "A visually stunning drink created by one of the fathers of cocktail bartending, made by tossing flaming whiskey between two glasses. Not to be served if it's above fifty degrees farenheit outside, although that's not much of a concern on a space station."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "blue_blazer"

/datum/glass_style/drinking_glass/hot_toddy
	required_drink_type = /datum/reagent/consumable/ethanol/hot_toddy
	name = "Hot Toddy"
	desc = "Transports you away from the cold of whatever sub-zero hellhole you're in, if only for a moment."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "hot_toddy"

/datum/glass_style/drinking_glass/tizirian_sour
	required_drink_type = /datum/reagent/consumable/ethanol/tizirian_sour
	name = "Tizirian Sour"
	desc = "From Trinidad to Tobago to Tiziria, it's quite rare to find a cocktail that uses bitters as a base spirit like this."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "tizirian_sour"

/datum/glass_style/drinking_glass/daiquiri
	required_drink_type = /datum/reagent/consumable/ethanol/daiquiri
	name = "Daiquiri"
	desc = "Pure, simple, natural. A cuban classic."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "daiquiri"

/datum/glass_style/drinking_glass/flip_cocktail
	required_drink_type = /datum/reagent/consumable/ethanol/flip_cocktail
	name = "Flip Cocktail"
	desc = "No red-hot iron poker included, unfortunately."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "flip_cocktail"

/datum/glass_style/drinking_glass/bitters_soda
	required_drink_type = /datum/reagent/consumable/ethanol/bitters_soda
	name = "Bitters and Soda"
	desc = "A milder, dryer alternative to ginger beer for the task of settling rumbling tummies. Technically contains alcohol, but in low enough concentrations that children or the pregnant can enjoy without worrying."
	icon = 'ntf_modular/icons/obj/cocktails.dmi'
	icon_state = "bitters_soda"

// ---- What they do ----

/datum/reagent/consumable/lean/on_mob_life(mob/living/L, metabolism)
	L.jitter(3)
	L.druggy(5)
	if(prob(10))
		L.emote(pick("twitch", "laugh", "moan", "blink"))
	return ..()

/// Good for you as long as you stay near a watercooler
/datum/reagent/consumable/fruit_punch/on_mob_life(mob/living/L, metabolism)
	for(var/obj/structure/reagent_dispensers/water_cooler/cooler in range(4, L))
		L.adjustToxLoss(-0.3)
		L.heal_limb_damage(0.3, 0.3)
		return ..()
	L.adjustToxLoss(0.75)
	if(prob(10))
		to_chat(L, span_warning("You feel an urge to gather around a watercooler."))
	return ..()

/datum/reagent/consumable/ethanol/bitters_soda/on_mob_life(mob/living/L, metabolism)
	if(iscarbon(L))
		var/mob/living/carbon/drinker = L
		drinker.adjust_dizziness(-1)
	return ..()

/datum/reagent/consumable/ethanol/suffering_bastard/on_mob_life(mob/living/L, metabolism)
	L.adjust_dizziness(-3)
	return ..()

// ---- Mixing ----

/datum/chemical_reaction/drink/greenbeer
	results = list(/datum/reagent/consumable/ethanol/beer/green = 10)
	required_reagents = list(/datum/reagent/colorful_reagent = 1, /datum/reagent/consumable/ethanol/beer = 10)

/datum/chemical_reaction/drink/pina_olivada
	results = list(/datum/reagent/consumable/ethanol/pina_olivada = 5)
	required_reagents = list(/datum/reagent/consumable/pineapplejuice = 3, /datum/reagent/consumable/ethanol/rum = 1, /datum/reagent/consumable/nutriment/fat/oil/olive = 1)

/datum/chemical_reaction/drink/eggnog
	results = list(/datum/reagent/consumable/ethanol/eggnog = 15)
	required_reagents = list(/datum/reagent/consumable/ethanol/rum = 5, /datum/reagent/consumable/cream = 5, /datum/reagent/consumable/eggyolk = 2)

/datum/chemical_reaction/drink/quintuplesec
	results = list(/datum/reagent/consumable/ethanol/quintuple_sec = 15)
	required_reagents = list(/datum/reagent/consumable/ethanol/quadruple_sec = 5, /datum/reagent/consumable/nutriment/soup/clown_tears = 5, /datum/reagent/consumable/ethanol/syndicatebomb = 5)
	mix_message = "Judgement is upon you."

/datum/chemical_reaction/drink/squirt_cider
	results = list(/datum/reagent/consumable/ethanol/squirt_cider = 4)
	required_reagents = list(/datum/reagent/water/salt = 2, /datum/reagent/consumable/tomatojuice = 2, /datum/reagent/consumable/nutriment = 1)
	mix_message = "The mix swirls and turns a bright red that reminds you of an apple's skin."

/datum/chemical_reaction/drink/turbo
	results = list(/datum/reagent/consumable/ethanol/turbo = 5)
	required_reagents = list(/datum/reagent/consumable/ethanol/moonshine = 2, /datum/reagent/ammonia = 1, /datum/reagent/consumable/ethanol/sugar_rush = 1, /datum/reagent/consumable/pwr_game = 1)

/datum/chemical_reaction/drink/rubberneck
	results = list(/datum/reagent/consumable/ethanol/rubberneck = 10)
	required_reagents = list(/datum/reagent/consumable/ethanol = 4, /datum/reagent/consumable/grey_bull = 5, /datum/reagent/consumable/astrotame = 1)

/datum/chemical_reaction/drink/blazaam
	results = list(/datum/reagent/consumable/ethanol/blazaam = 3)
	required_reagents = list(/datum/reagent/consumable/ethanol/gin = 2, /datum/reagent/consumable/peachjuice = 1, /datum/reagent/bluespace = 1)

/datum/chemical_reaction/drink/planet_cracker
	results = list(/datum/reagent/consumable/ethanol/planet_cracker = 20)
	required_reagents = list(/datum/reagent/consumable/ethanol/champagne = 10, /datum/reagent/consumable/ethanol/lizardwine = 10, /datum/reagent/consumable/eggyolk = 2, /datum/reagent/gold = 5)
	mix_message = "The liquid's color starts shifting as the nanogold is alternately corroded and redeposited."

/datum/chemical_reaction/drink/the_juice
	results = list(/datum/reagent/consumable/ethanol/the_juice = 5)
	required_reagents = list(/datum/reagent/consumable/mushroom_tea = 1, /datum/reagent/bluespace = 1, /datum/reagent/toxin/mindbreaker = 1, /datum/reagent/consumable/ethanol/neurotoxin = 1, /datum/reagent/medicine/tramadol = 1)
	mix_message = "The liquids all swirl together into a deep purple."

/datum/chemical_reaction/drink/red_city_am
	results = list(/datum/reagent/consumable/ethanol/red_city_am = 10)
	required_reagents = list(/datum/reagent/consumable/ethanol/rice_beer = 5, /datum/reagent/consumable/limejuice = 1, /datum/reagent/consumable/red_bay = 1, /datum/reagent/consumable/soysauce = 1, /datum/reagent/consumable/tomatojuice = 2)

/datum/chemical_reaction/drink/boston_sour
	results = list(/datum/reagent/consumable/ethanol/boston_sour = 15)
	required_reagents = list(/datum/reagent/consumable/ethanol/whiskey_sour = 15, /datum/reagent/consumable/eggwhite = 2, /datum/reagent/consumable/ethanol/bitters = 1)
	mix_message = "A frothy head forms over the mixture."

/datum/chemical_reaction/drink/star
	results = list(/datum/reagent/consumable/ethanol/star = 10)
	required_reagents = list(/datum/reagent/consumable/ethanol/applejack = 5, /datum/reagent/consumable/ethanol/vermouth = 5, /datum/reagent/consumable/ethanol/bitters = 1)

/datum/chemical_reaction/drink/old_fashioned
	results = list(/datum/reagent/consumable/ethanol/old_fashioned = 30)
	required_reagents = list(/datum/reagent/consumable/ethanol/whiskey = 25, /datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/ethanol/bitters = 2)
	mix_message = "The sugar dissolves into the bitters and whiskey."

/datum/chemical_reaction/drink/sazerac
	results = list(/datum/reagent/consumable/ethanol/sazerac = 10)
	required_reagents = list(/datum/reagent/consumable/ethanol/old_fashioned = 10, /datum/reagent/consumable/ethanol/absinthe = 1)
	mix_message = "The mixture takes on a pleasing pink hue."

/datum/chemical_reaction/drink/amaretto_sour
	results = list(/datum/reagent/consumable/ethanol/amaretto_sour = 15)
	required_reagents = list(/datum/reagent/consumable/ethanol/amaretto = 10, /datum/reagent/consumable/lemonjuice = 5, /datum/reagent/consumable/eggwhite = 2)
	mix_message = "A frothy head forms over the mixture."

/datum/chemical_reaction/drink/ramos_gin_fizz
	results = list(/datum/reagent/consumable/ethanol/ramos_gin_fizz = 25)
	required_reagents = list(/datum/reagent/consumable/ethanol/ginfizz = 12, /datum/reagent/consumable/lemonjuice = 3, /datum/reagent/consumable/sugar = 3, /datum/reagent/consumable/eggwhite = 3, /datum/reagent/consumable/cream = 3, /datum/reagent/consumable/ethanol/triple_sec = 1)
	mix_message = "The drink forms a rising head of foam that begins to creep out of the top of the glass."

/datum/chemical_reaction/drink/french_75
	results = list(/datum/reagent/consumable/ethanol/french_75 = 10)
	required_reagents = list(/datum/reagent/consumable/ethanol/champagne = 5, /datum/reagent/consumable/ethanol/gin = 3, /datum/reagent/consumable/lemonjuice = 1, /datum/reagent/consumable/sugar = 1)

/datum/chemical_reaction/drink/sangria
	results = list(/datum/reagent/consumable/ethanol/sangria = 20)
	required_reagents = list(/datum/reagent/consumable/ethanol/wine = 10, /datum/reagent/consumable/ethanol/cognac = 3, /datum/reagent/consumable/triple_citrus = 3, /datum/reagent/consumable/sodawater = 3, /datum/reagent/consumable/sugar = 1)

/datum/chemical_reaction/drink/suffering_bastard
	results = list(/datum/reagent/consumable/ethanol/suffering_bastard = 20)
	required_reagents = list(/datum/reagent/consumable/sol_dry = 10, /datum/reagent/consumable/ethanol/cognac = 3, /datum/reagent/consumable/ethanol/gin = 3, /datum/reagent/consumable/limejuice = 2, /datum/reagent/consumable/ethanol/bitters = 1, /datum/reagent/consumable/sugar = 1)

/datum/chemical_reaction/drink/hot_toddy
	results = list(/datum/reagent/consumable/ethanol/hot_toddy = 10)
	required_reagents = list(/datum/reagent/water = 5, /datum/reagent/consumable/ethanol/cognac = 3, /datum/reagent/consumable/sugar = 1, /datum/reagent/consumable/lemonjuice = 1)
	mix_message = "The scent of warm cognac fills the air."
	required_temp = 320

/datum/chemical_reaction/drink/tizirian_sour
	results = list(/datum/reagent/consumable/ethanol/tizirian_sour = 8)
	required_reagents = list(/datum/reagent/consumable/ethanol/bitters = 3, /datum/reagent/consumable/lemonjuice = 2, /datum/reagent/consumable/korta_nectar = 2, /datum/reagent/consumable/sugar = 1)

/datum/chemical_reaction/drink/daiquiri
	results = list(/datum/reagent/consumable/ethanol/daiquiri = 6)
	required_reagents = list(/datum/reagent/consumable/ethanol/rum = 3, /datum/reagent/consumable/limejuice = 1, /datum/reagent/consumable/sugar = 1, /datum/reagent/consumable/ice = 1)

/datum/chemical_reaction/drink/mushi_kombucha
	results = list(/datum/reagent/consumable/ethanol/mushi_kombucha = 5)
	required_reagents = list(/datum/reagent/consumable/mushroom_tea = 3, /datum/reagent/consumable/korta_nectar = 2)

/datum/chemical_reaction/drink/mushroom_tea
	results = list(/datum/reagent/consumable/mushroom_tea = 5)
	required_reagents = list(/datum/reagent/toxin/mushroom_powder = 1, /datum/reagent/water = 5)

/datum/chemical_reaction/drink/protein_blend
	results = list(/datum/reagent/consumable/ethanol/protein_blend = 5)
	required_reagents = list(/datum/reagent/consumable/mold = 1, /datum/reagent/consumable/korta_flour = 1, /datum/reagent/blood = 1, /datum/reagent/consumable/ethanol = 2)

/datum/chemical_reaction/drink/salt_and_swell
	results = list(/datum/reagent/consumable/ethanol/salt_and_swell = 10)
	required_reagents = list(/datum/reagent/consumable/ethanol/navy_rum = 4, /datum/reagent/consumable/toechtauese_syrup = 3, /datum/reagent/consumable/eggwhite = 2, /datum/reagent/water/salt = 1)

/datum/chemical_reaction/drink/tiltaellen
	results = list(/datum/reagent/consumable/ethanol/tiltaellen = 10)
	required_reagents = list(/datum/reagent/consumable/yoghurt = 8, /datum/reagent/consumable/vinegar = 1, /datum/reagent/consumable/sodiumchloride = 1)
	mix_message = "The mixture curdles and thickens."

/datum/chemical_reaction/drink/hoticecoffee
	results = list(/datum/reagent/consumable/hot_ice_coffee = 3)
	required_reagents = list(/datum/reagent/cryptobiolin = 1, /datum/reagent/consumable/coffee = 2)

/datum/chemical_reaction/drink/bluecherryshake
	results = list(/datum/reagent/consumable/bluecherryshake = 3)
	required_reagents = list(/datum/reagent/consumable/bluecherryjelly = 1, /datum/reagent/consumable/ice = 1, /datum/reagent/consumable/cream = 1)

/datum/chemical_reaction/drink/red_queen
	results = list(/datum/reagent/consumable/red_queen = 10)
	required_reagents = list(/datum/reagent/consumable/tea = 6, /datum/reagent/mercury = 2, /datum/reagent/consumable/blackpepper = 1, /datum/reagent/consumable/nutriment/protein = 1)

/datum/chemical_reaction/drink/italian_coco
	results = list(/datum/reagent/consumable/italian_coco = 10)
	required_reagents = list(/datum/reagent/consumable/hot_coco  = 5, /datum/reagent/consumable/corn_starch = 1, /datum/reagent/consumable/whipped_cream = 4)

/datum/chemical_reaction/drink/mississippi_queen
	results = list(/datum/reagent/consumable/mississippi_queen = 50)
	required_reagents = list(/datum/reagent/consumable/tomatojuice = 15, /datum/reagent/consumable/mayonnaise = 10, /datum/reagent/consumable/soysauce = 5, /datum/reagent/consumable/vinegar = 2, /datum/reagent/consumable/capsaicin = 10, /datum/reagent/consumable/coco = 2)

/datum/chemical_reaction/drink/bitters_soda
	results = list(/datum/reagent/consumable/ethanol/bitters_soda = 15)
	required_reagents = list(/datum/reagent/consumable/sodawater = 10, /datum/reagent/consumable/ice = 5, /datum/reagent/consumable/ethanol/bitters = 1)

/datum/chemical_reaction/drink/flip_cocktail
	results = list(/datum/reagent/consumable/ethanol/flip_cocktail = 25)
	required_reagents = list(/datum/reagent/consumable/ethanol/cognac = 15, /datum/reagent/consumable/sugar = 5, /datum/reagent/consumable/eggwhite = 4, /datum/reagent/consumable/eggyolk = 2)
	mix_message = "The egg emulsifies into a smooth mixture."

/datum/chemical_reaction/drink/blue_blazer
	results = list(/datum/reagent/consumable/ethanol/blue_blazer = 9)
	required_reagents = list(/datum/reagent/consumable/ethanol/whiskey = 4, /datum/reagent/water = 4, /datum/reagent/consumable/sugar = 1)
	mix_message = "The whiskey ignites in a brilliant blue flame!"
	required_temp = 365 // Autoignition temperature of ethanol
