// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: food_reagents.dm, soup_mixtures.dm

/datum/reagent/consumable/nutriment/fat
	name = "Fat"
	description = "Triglycerides found in vegetable oils and fatty animal tissue."
	color = "#f0eed7"
	taste_description = "lard"
	nutriment_factor = 9

/datum/reagent/consumable/nutriment/fat/oil
	name = "Vegetable Oil"
	description = "A variety of cooking oil derived from plant fats. Used in food preparation and frying."
	color = "#EADD6B"
	taste_multi = 0.8
	taste_description = "oil"
	nutriment_factor = 3.5

/datum/reagent/consumable/nutriment/fat/oil/olive
	name = "Olive Oil"
	description = "A high quality oil, suitable for dishes where the oil is a key flavour."
	taste_description = "olive oil"
	color = "#DBCF5C"
	nutriment_factor = 5

/datum/reagent/consumable/mustard
	name = "Mustard"
	description = "Spicy, tangy sauce, made from the mustard plant."
	nutriment_factor = 2.5
	color = "#ffd129"
	taste_description = "mustard"

/datum/reagent/consumable/garlic
	name = "Garlic Juice"
	description = "Crushed garlic. Chefs love it, but it can make you smell bad."
	color = "#FEFEFE"
	taste_description = "garlic"

/datum/reagent/consumable/tearjuice
	name = "Tear Juice"
	description = "A blinding substance extracted from certain onions."
	color = "#c0c9a0"
	taste_description = "bitterness"

/datum/reagent/consumable/nutraslop
	name = "Nutraslop"
	description = "Mixture of leftover prison foods served on previous days."
	nutriment_factor = 2.5
	color = "#3E4A00"
	taste_description = "your imprisonment"

/datum/reagent/consumable/flour
	name = "Flour"
	description = "This is what you rub all over yourself to pretend to be a ghost."
	color = COLOR_WHITE
	taste_description = "chalky wheat"

/datum/reagent/consumable/bluecherryjelly
	name = "Blue Cherry Jelly"
	description = "Blue and tastier kind of cherry jelly."
	color = "#00F0FF"
	taste_description = "blue cherry"

/datum/reagent/consumable/rice_flour
	name = "Rice Flour"
	description = "Flour mixed with Rice"
	color = COLOR_WHITE
	taste_description = "chalky wheat with rice"

/datum/reagent/consumable/eggyolk
	name = "Egg Yolk"
	description = "It's full of protein."
	nutriment_factor = 4
	color = "#FFB500"
	taste_description = "egg"

/datum/reagent/consumable/eggwhite
	name = "Egg White"
	description = "It's full of even more protein."
	nutriment_factor = 2
	color = "#fffdf7"
	taste_description = "bland egg"

/datum/reagent/consumable/corn_starch
	name = "Corn Starch"
	description = "A slippery solution."
	color = "#DBCE95"
	taste_description = "slime"

/datum/reagent/consumable/corn_syrup
	name = "Corn Syrup"
	description = "Decays into sugar."
	color = "#DBCE95"
	taste_description = "sweet slime"

/datum/reagent/consumable/mayonnaise
	name = "Mayonnaise"
	description = "A white and oily mixture of mixed egg yolks."
	color = "#DFDFDF"
	taste_description = "mayonnaise"

/datum/reagent/consumable/liquidelectricity
	name = "Liquid Electricity"
	description = "The blood of Ethereals, and the stuff that keeps them going. Great for them, horrid for anyone else."
	nutriment_factor = 2.5
	color = "#97ee63"
	taste_description = "pure electricity"

/datum/reagent/consumable/liquidelectricity/enriched
	name = "Enriched Liquid Electricity"

/datum/reagent/consumable/nutriment/peptides
	name = "Peptides"
	color = "#BBD4D9"
	taste_description = "mint frosting"
	description = "These restorative peptides not only speed up wound healing, but are nutritious as well!"
	nutriment_factor = 5

/datum/reagent/consumable/bbqsauce
	name = "BBQ Sauce"
	description = "Sweet, smoky, savory, and gets everywhere. Perfect for grilling."
	nutriment_factor = 2.5
	color = "#78280A"
	taste_multi = 2.5
	taste_description = "smokey sweetness"

/datum/reagent/consumable/chocolatepudding
	name = "Chocolate Pudding"
	description = "A great dessert for chocolate lovers."
	color = COLOR_MAROON
	nutriment_factor = 2
	taste_description = "sweet chocolate"

/datum/reagent/consumable/vanillapudding
	name = "Vanilla Pudding"
	description = "A great dessert for vanilla lovers."
	color = "#FAFAD2"
	nutriment_factor = 2
	taste_description = "sweet vanilla"

/datum/reagent/consumable/laughsyrup
	name = "Laughin' Syrup"
	description = "The product of juicing Laughin' Peas. Fizzy, and seems to change flavour based on what it's used with!"
	color = "#803280"
	nutriment_factor = 2.5
	taste_multi = 2
	taste_description = "fizzy sweetness"

/datum/reagent/consumable/gravy
	name = "Gravy"
	description = "A mixture of flour, water, and the juices of cooked meat."
	taste_description = "gravy"
	color = "#623301"
	taste_multi = 1.2

/datum/reagent/consumable/pancakebatter
	name = "Pancake Batter"
	description = "A very milky batter. 5 units of this on the griddle makes a mean pancake."
	taste_description = "milky batter"
	color = "#fccc98"

/datum/reagent/consumable/korta_flour
	name = "Korta Flour"
	description = "A coarsely-ground, peppery flour made from korta nut shells."
	taste_description = "earthy heat"
	color = "#EEC39A"

/datum/reagent/consumable/korta_milk
	name = "Korta Milk"
	description = "A milky liquid made by crushing the centre of a korta nut."
	taste_description = "sugary milk"
	color = COLOR_WHITE

/datum/reagent/consumable/korta_nectar
	name = "Korta Nectar"
	description = "A sweet, sugary syrup made from crushed sweet korta nuts."
	color = "#d3a308"
	nutriment_factor = 2.5
	taste_description = "peppery sweetness"

/datum/reagent/consumable/whipped_cream
	name = "Whipped Cream"
	description = "A white fluffy cream made from whipping cream at intense speed."
	color = "#efeff0"
	nutriment_factor = 2
	taste_description = "fluffy sweet cream"

/datum/reagent/consumable/peanut_butter
	name = "Peanut Butter"
	description = "A rich, creamy spread produced by grinding peanuts."
	taste_description = "peanuts"
	color = "#D9A066"
	nutriment_factor = 7.5

/datum/reagent/consumable/vinegar
	name = "Vinegar"
	description = "Useful for pickling, or putting on chips."
	taste_description = "acid"
	color = "#661F1E"

/datum/reagent/consumable/cornmeal
	name = "Cornmeal"
	description = "Ground cornmeal, for making corn related things."
	taste_description = "raw cornmeal"
	color = "#ebca85"

/datum/reagent/consumable/yoghurt
	name = "Yoghurt"
	description = "Creamy natural yoghurt, with applications in both food and drinks."
	taste_description = "yoghurt"
	color = "#efeff0"
	nutriment_factor = 1

/datum/reagent/consumable/cornmeal_batter
	name = "Cornmeal Batter"
	description = "An eggy, milky, corny mixture that's not very good raw."
	taste_description = "raw batter"
	color = "#ebca85"

/datum/reagent/consumable/olivepaste
	name = "Olive Paste"
	description = "A mushy pile of finely ground olives."
	taste_description = "mushy olives"
	color = "#adcf77"

/datum/reagent/consumable/creamer
	name = "Coffee Creamer"
	description = "Powdered milk for cheap coffee. How delightful."
	taste_description = "milk"
	color = "#efeff0"
	nutriment_factor = 0.75

/datum/reagent/consumable/worcestershire
	name = "Worcestershire Sauce"
	description = "That's \"Woostershire\" sauce, by the way."
	nutriment_factor = 1
	color = "#572b26"
	taste_description = "sweet fish"

/datum/reagent/consumable/red_bay
	name = "Red Bay Seasoning"
	description = "A secret blend of herbs and spices that goes well with anything- according to Martians, at least."
	color = "#8E4C00"
	taste_description = "spice"

/datum/reagent/consumable/curry_powder
	name = "Curry Powder"
	description = "One of humanity's most common spices. Typically used to make curry."
	color = "#F6C800"
	taste_description = "dry curry"

/datum/reagent/consumable/dashi_concentrate
	name = "Dashi Concentrate"
	description = "A concentrated form of dashi. Simmer with water in a 1:8 ratio to produce a tasty dashi broth."
	color = "#372926"
	taste_description = "extreme umami"

/datum/reagent/consumable/martian_batter
	name = "Martian Batter"
	description = "A thick batter made with dashi and flour, used for making dishes such as okonomiyaki and takoyaki."
	color = "#D49D26"
	taste_description = "umami dough"

/datum/reagent/consumable/grounding_solution
	name = "Grounding Solution"
	description = "A food-safe ionic solution designed to neutralise the enigmatic \"liquid electricity\" that is common to food from Sprout, forming harmless salt on contact."
	color = "#efeff0"
	taste_description = "metallic salt"

/datum/reagent/consumable/nutriment/soup
	name = "Soup"
	nutriment_factor = 6

/datum/reagent/consumable/nutriment/soup/meatball_soup
	name = "Meatball Soup"
	description = "You've got balls kid, BALLS!"
	color = "#FFFDCF"

/datum/reagent/consumable/nutriment/soup/vegetable_soup
	name = "Vegetable Soup"
	description = "A true vegan meal."
	color = "#FAA810"

/datum/reagent/consumable/nutriment/soup/nettle
	name = "Nettle Soup"
	description = "To think, the botanist would've beat you to death with one of these."
	color = "#C1E212"

/datum/reagent/consumable/nutriment/soup/wingfangchu
	name = "Wing Fang Chu"
	description = "A savory dish of alien wing wang in soy."
	color = "#C1E212"

/datum/reagent/consumable/nutriment/soup/hotchili
	name = "Hot Chili"
	description = "A five alarm Texan Chili!"
	color = "#E23D12"

/datum/reagent/consumable/nutriment/soup/coldchili
	name = "Cold Chili"
	description = "This slush is barely a liquid!"
	color = "#3861C2"

/datum/reagent/consumable/nutriment/soup/clownchili
	name = "Chili Con Carnival"
	description = "A delicious stew of meat, chiles, and salty, salty clown tears."
	color = COLOR_RED

/datum/reagent/consumable/nutriment/soup/chili_sin_carne
	name = "Chili Sin Carne"
	description = "For the hombres who don't want carne."
	color = "#E23D12"

/datum/reagent/consumable/nutriment/soup/tomato
	name = "Tomato Soup"
	description = "Drinking this feels like being a vampire! A tomato vampire..."
	color = COLOR_RED

/datum/reagent/consumable/nutriment/soup/eyeball
	name = "Eyeball Soup"
	description = "It looks back at you..."
	color = "#FF1C1C"

/datum/reagent/consumable/nutriment/soup/miso
	name = "Miso Soup"
	description = "The universes best soup! Yum!!!"
	color = "#E2BD12"

/datum/reagent/consumable/nutriment/soup/slime
	name = "Slime Soup"
	description = "If no water is available, you may substitute tears."
	color = "#41C0C0"

/datum/reagent/consumable/nutriment/soup/clown_tears
	name = "Clown's Tears"
	description = "The sorrow and melancholy of a thousand bereaved clowns, forever denied their Honkmechs."
	nutriment_factor = 2.5
	color = "#EEF442"

/datum/reagent/consumable/nutriment/soup/mystery
	name = "Mystery Soup"
	description = "The mystery is, why aren't you eating it?"
	color = "#4C2A18"

/datum/reagent/consumable/nutriment/soup/monkey
	name = "Monkey's Delight"
	description = "A delicious soup with dumplings and hunks of monkey meat simmered to perfection, in a broth that tastes faintly of bananas."
	color = "#4C2A18"

/datum/reagent/consumable/nutriment/soup/mushroom
	name = "Chantrelle Soup"
	description = "A delicious and hearty mushroom soup."
	color = "#CEB1B0"

/datum/reagent/consumable/nutriment/soup/white_beet
	name = "Beet Soup"
	description = "Wait, how do you spell it again..?"
	color = "#E00000"

/datum/reagent/consumable/nutriment/soup/stew
	name = "Stew"
	description = "A nice and warm stew. Healthy and strong."
	color = "#EB7C82"

/datum/reagent/consumable/nutriment/soup/sweetpotato
	name = "Sweet Potato Soup"
	description = "Delicious sweet potato in soup form."
	color = "#903E22"

/datum/reagent/consumable/nutriment/soup/red_beet
	name = "Red Beet Soup"
	description = "Quite a delicacy."
	color = "#851127"

/datum/reagent/consumable/nutriment/soup/french_onion
	name = "French Onion Soup"
	description = "Good enough to make a grown mime cry."
	color = "#E1C47F"

/datum/reagent/consumable/nutriment/soup/bisque
	name = "Bisque"
	description = "A classic entree from Space-France."
	color = "#C8682F"

/datum/reagent/consumable/nutriment/soup/bungo
	name = "Bungo Curry"
	description = "A spicy vegetable curry made with the humble bungo fruit, Exotic!"
	color = "#E6BC32"

/datum/reagent/consumable/nutriment/soup/electrons
	name = "Electron Soup"
	description = "A gastronomic curiosity of ethereal origin. It is famed for the miniature weather system formed over a properly prepared soup."
	color = "#E60040"

/datum/reagent/consumable/nutriment/soup/pea
	name = "Pea Soup"
	description = "A humble split pea soup."
	color = "#9D7B20"

/datum/reagent/consumable/nutriment/soup/indian_curry
	name = "Indian Chicken Curry"
	description = "A mild, creamy curry from the old subcontinent. Liked by the Space-British, because it reminds them of the Raj."
	color = "#BB2D1A"

/datum/reagent/consumable/nutriment/soup/oatmeal
	name = "Oatmeal"
	description = "A nice bowl of oatmeal."
	color = "#FFD7B4"

/datum/reagent/consumable/nutriment/soup/zurek
	name = "Zurek"
	description = "A traditional Polish soup composed of vegetables, meat, and an egg. Goes great with bread."
	color = "#F1CB6D"

/datum/reagent/consumable/nutriment/soup/cullen_skink
	name = "Cullen Skink"
	description = "A thick Scottish soup made of smoked fish, potatoes and onions."
	color = "#F6F664"

/datum/reagent/consumable/nutriment/soup/chicken_noodle_soup
	name = "Chicken Noodle Soup"
	description = "A hearty bowl of chicken noodle soup, perfect for when you're stuck at home and sick."
	color = "#DDB23E"

/datum/reagent/consumable/nutriment/soup/corn_chowder
	name = "Corn Chowder"
	description = "A creamy bowl of corn chowder, with bacon bits and mixed vegetables. One bowl is never enough."
	color = "#FFF200"

/datum/reagent/consumable/nutriment/soup/atrakor_dumplings
	name = "\improper Atrakor dumpling soup"
	description = "A bowl of rich, meaty dumpling soup, traditionally served during the festival of Atrakor's Might on Tizira. The dumplings are shaped like the Night Sky Lord himself."
	color = "#7B453B"

/datum/reagent/consumable/nutriment/soup/meatball_noodles
	name = "Meatball Noodle Soup"
	description = "A hearty noodle soup made from meatballs and nizaya in a rich broth. Commonly topped with a handful of chopped nuts."
	color = "#915145"

/datum/reagent/consumable/nutriment/soup/black_broth
	name = "\improper Tiziran black broth"
	description = "A bowl of sausage, onion, blood and vinegar, served ice cold. Every bit as rough as it sounds."
	color = "#340010"

/datum/reagent/consumable/nutriment/soup/jellyfish
	name = "Jellyfish Stew"
	description = "A slimy bowl of jellyfish stew. It jiggles if you shake it."
	color = "#3FAA7E"

/datum/reagent/consumable/nutriment/soup/rootbread
	name = "Rootbread Soup"
	description = "A big bowl of spicy, savoury soup made with rootbread. Heavily seasoned, and very tasty."
	color = "#AC3232"

/datum/reagent/consumable/nutriment/soup/cottonball
	name = "Flöfrölenmæsch"
	description = "A soup made from raw cotton in a flavourful vegetable broth. Enjoyed only by moths and the criminally tasteless."
	color = "#E6A625"

/datum/reagent/consumable/nutriment/soup/cheese
	name = "Ælosterrmæsch"
	description = "A simple and filling soup made from homemade cheese and sweet potato. The curds provide texture while the whey provides volume- and they both provide deliciousness!"
	color = "#F3CE3A"

/datum/reagent/consumable/nutriment/soup/seed
	name = "Misklmæsch"
	description = "A seed based soup, made by germinating seeds and then boiling them. Produces a particularly bitter broth which is usually balanced by the addition of vinegar."
	color = "#4F6F31"

/datum/reagent/consumable/nutriment/soup/beans
	name = "Prickeldröndolhaskl"
	description = "A spicy bean stew with lots of veggies, commonly served aboard the fleet as a filling and satisfying meal with rice or bread."
	color = "#DF7126"

/datum/reagent/consumable/nutriment/soup/moth_oats
	name = "Häfmisklhaskl"
	description = "A spicy bean stew with lots of veggies, commonly served aboard the fleet as a filling and satisfying meal with rice or bread."
	color = "#CAA94E"

/datum/reagent/consumable/nutriment/soup/fire_soup
	name = "Tömpröttkrakklmæsch"
	description = "Tömpröttkrakklmæsch, or heartburn soup, is a cold soup dish that originated amongst the jungle moths, and is named for two things- its rosy pink colour, and its scorchingly hot chili heat."
	color = "#FBA8F3"

/datum/reagent/consumable/nutriment/soup/rice_porridge
	name = "Rice Porridge"
	description = "A plate of rice porridge. It's mostly flavourless, but it does fill a spot. To the Chinese it's congee, and moths call it höllflöfmisklsløsk."
	color = "#EDE3E3"

/datum/reagent/consumable/nutriment/soup/cornmeal_porridge
	name = "Cornmeal Porridge"
	description = "A plate of cornmeal porridge. It's more flavourful than most porridges, and makes a good base for other flavours, too."
	color = "#ECDA7B"

/datum/reagent/consumable/nutriment/soup/cheese_porridge
	name = "Cheesy Porridge"
	description = "A rich and creamy bowl of cheesy cornmeal porridge."
	color = "#F0DD5A"

/datum/reagent/consumable/nutriment/soup/toechtauese_rice_porridge
	name = "Töchtaüse Rice Porridge"
	description = "Commonly served aboard the mothic fleet, rice porridge with töchtaüse syrup is more palatable than the regular stuff, if even just because it's spicier than normal."
	color = "#D8CFCC"

/datum/reagent/consumable/nutriment/soup/red_porridge
	name = "Eltsløsk ül a priktæolk"
	description = "Red porridge with yoghurt. The name and vegetable ingredients obscure the sweet nature of the dish, which is commonly served as a dessert aboard the fleet."
	color = "#FF858B"

/datum/reagent/consumable/nutriment/soup/dashi
	name = "Dashi"
	description = "Made with kombu and katsuobushi, this mother stock forms the basis for a large number of Japanese dishes."
	color = "#D49D26"

/datum/reagent/consumable/nutriment/soup/teriyaki
	name = "Teriyaki Sauce"
	description = "A Japanese sauce that's heavy on umami."
	color = "#3F0D02"

/datum/reagent/consumable/nutriment/soup/curry_sauce
	name = "Curry Sauce"
	description = "A basic curry sauce that goes well on a wide range of foods."
	color = "#F6C800"

/datum/reagent/consumable/nutriment/soup/shoyu_ramen
	name = "Shōyu Ramen"
	description = "A soy-sauce based ramen, with noodles, fishcake, barbecued meat and a boiled egg."
	color = "#442621"

/datum/reagent/consumable/nutriment/soup/gyuramen
	name = "Gyuramen Miy Käzu"
	description = "A rich beef and onion ramen with cheese, blending several cultural influences seemlessly into one tasty dish."
	color = "#442621"

/datum/reagent/consumable/nutriment/soup/new_osaka_sunrise
	name = "New Osaka Sunrise Soup"
	description = "A bright, flavourful miso soup with tofu that commonly forms part of a traditional Martian breakfast, at least in the capital."
	color = "#EAB26E"

/datum/reagent/consumable/nutriment/soup/satsuma_black
	name = "Satsuma Black Soup"
	description = "A rich, heavy seafood and noodle soup from Mars, employing squid ink to give a strong taste of the sea."
	color = "#171221"

/datum/reagent/consumable/nutriment/soup/dragon_ramen
	name = "Dragon Style Ramen"
	description = "For the ramen fan who hates their tastebuds and digestive tract. Traditionally made with seven different chilis, although after two or so the point sorta gets lost."
	color = "#980F00"

/datum/reagent/consumable/nutriment/soup/hong_kong_borscht
	name = "Hong Kong Borscht"
	description = "Also known as luo song tang or Russian soup, this dish bears little to no resemblance to Eastern European borscht; indeed, it's a tomato-based soup with no beets in sight."
	color = "#CA4810"

/datum/reagent/consumable/nutriment/soup/hong_kong_macaroni
	name = "Hong Kong Macaroni Soup"
	description = "A favourite from Hong Kong's Cha Chaan Tengs, this macaroni soup came to Mars with Cantonese settlers under Cybersun Industries, and has become as much of a breakfast staple there as it is in its homeland."
	color = "#FFFAB5"

/datum/reagent/consumable/nutriment/soup/foxs_prize_soup
	name = "Fox's Prize Soup"
	description = "Originally based on the Chinese classic of egg-drop soup, fox's prize soup iterated on the concept via the addition of aburaage and dashi, making a dish that would truly appeal to any hungry fox."
	color = "#E9B200"

/datum/reagent/consumable/nutriment/soup/secret_noodle_soup
	name = "Secret Noodle Soup"
	description = "Made to a secret family recipe (that's in several cookbooks). What is the secret ingredient, you ask? Well, let's just say it could be anything..."
	color = "#D9BB79"

/datum/reagent/consumable/nutriment/soup/budae_jjigae
	name = "Budae-Jjigae"
	description = "A dish born of the American presence in South Korea, made with ingredients typical to the 1960s American army base- hot dogs, chap, and baked beans, as well as a number of native Korean ingredients such as gochujang and kimchi."
	color = "#C8400E"

/datum/reagent/consumable/nutriment/organ_tissue
	name = "Organ Tissue"
	description = "Natural tissues that make up the bulk of organs, providing many vitamins and minerals."
	taste_description = "rich earthy pungent"

/datum/reagent/consumable/nutriment/organ_tissue/stomach_lining
	name = "Stomach Lining"
	description = "Natural tissue that keeps your stomach safe."

/datum/reagent/consumable/nutriment/cloth_fibers
	name = "Cloth Fibers"
	description = "It's not actually a form of nutriment but it does keep Mothpeople going for a short while..."
	taste_description = "cloth"
	nutriment_factor = 15

/datum/reagent/consumable/nutriment/mineral
	name = "Mineral Slurry"
	description = "Minerals pounded into a paste, nutritious only if you too are made of rocks."
	taste_description = "minerals"
	color = "#666666"

/datum/reagent/consumable/moltobeso
	name = "Molt'Obeso"
	description = "Concentrated gluttony."
	color = "#f8fc36"
	taste_description = "gluttony"
	taste_multi = 0.3
	nutriment_factor = 0

/datum/reagent/consumable/eggrot
	name = "Rotten Eggyolk"
	description = "It smells absolutely dreadful."
	color ="#708a88"
	taste_description = "rotten eggs"

/datum/reagent/consumable/nutriment/stabilized
	name = "Stabilized Nutriment"
	description = "A bioengineered protein-nutrient structure designed to decompose in high saturation. In layman's terms, it won't get you fat."
	nutriment_factor = 7.5
	color = "#664330"

/datum/reagent/consumable/entpoly
	name = "Entropic Polypnium"
	description = "An ichor, derived from a certain mushroom, makes for a bad time."
	color = "#1d043d"
	taste_description = "bitter mushroom"

/datum/reagent/consumable/tinlux
	name = "Tinea Luxor"
	description = "A stimulating ichor which causes luminescent fungi to grow on the skin. "
	color = "#b5a213"
	taste_description = "tingling mushroom"

/datum/reagent/consumable/vitfro
	name = "Vitrium Froth"
	description = "A bubbly paste that heals wounds of the skin."
	color = "#d3a308"
	nutriment_factor = 1.5
	taste_description = "fruity mushroom"

/datum/reagent/consumable/astrotame
	name = "Astrotame"
	description = "A space age artificial sweetener."
	nutriment_factor = 0
	color = COLOR_WHITE
	taste_multi = 8
	taste_description = "sweetness"

/datum/reagent/consumable/secretsauce
	name = "Secret Sauce"
	description = "What could it be?"
	nutriment_factor = 1
	color = "#792300"
	taste_description = "indescribable"
	taste_multi = 100

/datum/reagent/consumable/char
	name = "Char"
	description = "Essence of the grill. Has strange properties when overdosed."
	nutriment_factor = 2.5
	color = "#C8C8C8"
	taste_multi = 6
	taste_description = "smoke"

/datum/reagent/consumable/mintextract
	name = "Mint Extract"
	description = "Useful for dealing with undesirable customers."
	color = "#CF3600"
	taste_description = "mint"
