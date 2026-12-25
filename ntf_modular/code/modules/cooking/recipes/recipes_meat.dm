// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_meat.dm

/datum/crafting_recipe/food/humankebab
	name = "Human kebab"
	reqs = list(/obj/item/stack/rods = 1, /obj/item/food/meat/steak/plain/human = 2)
	result = /obj/item/reagent_containers/food/snacks/human/kabob
	category = CAT_MEAT

/datum/crafting_recipe/food/kebab
	name = "Kebab"
	reqs = list(/obj/item/stack/rods = 1, /obj/item/reagent_containers/food/snacks/meatsteak = 2)
	result = /obj/item/reagent_containers/food/snacks/monkeykabob
	category = CAT_MEAT

/datum/crafting_recipe/food/tofukebab
	name = "Tofu kebab"
	reqs = list(/obj/item/stack/rods = 1, /obj/item/reagent_containers/food/snacks/tofu = 2)
	result = /obj/item/reagent_containers/food/snacks/tofukabob
	category = CAT_MEAT

/datum/crafting_recipe/food/fiestaskewer
	name = "Fiesta Skewer"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/food/kebab/fiesta
	category = CAT_MEAT

/datum/crafting_recipe/food/spidereggsham
	name = "Spider eggs ham"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 1,
		/obj/item/food/spidereggs = 1,
		/obj/item/food/meat/cutlet/spider = 2,
	)
	result = /obj/item/food/spidereggsham
	removed_foodtypes = TOXIC
	category = CAT_MEAT

/datum/crafting_recipe/food/tempehstarter
	name = "Tempeh starter"
	reqs = list(/obj/item/reagent_containers/food/snacks/grown/soybeans = 5, /obj/item/seeds/plumpmycelium = 1)
	result = /obj/item/food/tempehstarter
	added_foodtypes = GROSS
	category = CAT_MEAT

/datum/crafting_recipe/food/cornedbeef
	name = "Corned beef"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 5,
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 2,
	)
	result = /obj/item/food/cornedbeef
	category = CAT_MEAT

/datum/crafting_recipe/food/bearsteak
	name = "Filet migrawr"
	reqs = list(/datum/reagent/consumable/ethanol/manly_dorf = 5, /obj/item/food/meat/steak/bear = 1)
	tool_paths = list(/obj/item/tool/lighter)
	result = /obj/item/food/bearsteak
	added_foodtypes = ALCOHOL
	category = CAT_MEAT

/datum/crafting_recipe/food/stewedsoymeat
	name = "Stewed soymeat"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/soydope = 2,
		/obj/item/reagent_containers/food/snacks/grown/carrot = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/stewedsoymeat
	category = CAT_MEAT

/datum/crafting_recipe/food/sausage
	name = "Raw sausage"
	reqs = list(/obj/item/reagent_containers/food/snacks/rawmeatball = 1, /obj/item/reagent_containers/food/snacks/rawcutlet = 2)
	result = /obj/item/food/raw_sausage
	category = CAT_MEAT

/datum/crafting_recipe/food/nugget
	name = "Chicken nugget"
	reqs = list(/obj/item/reagent_containers/food/snacks/cutlet = 1)
	result = /obj/item/food/nugget
	category = CAT_MEAT

/datum/crafting_recipe/food/rawkhinkali
	name = "Raw Khinkali"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/doughslice = 1,
		/obj/item/food/grown/garlic = 1,
		/obj/item/reagent_containers/food/snacks/meatball = 1,
	)
	result = /obj/item/food/rawkhinkali
	category = CAT_MEAT

/datum/crafting_recipe/food/meatbun
	name = "Meat bun"
	reqs = list(
		/datum/reagent/consumable/soysauce = 5,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/meatball = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
	)
	result = /obj/item/food/meatbun
	category = CAT_MEAT

/datum/crafting_recipe/food/pigblanket
	name = "Pig in a Blanket"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/food/butterslice = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
	)
	result = /obj/item/food/pigblanket
	category = CAT_MEAT

/datum/crafting_recipe/food/ricepork
	name = "Rice and Pork"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
	)
	result = /obj/item/food/salad/ricepork
	removed_foodtypes = BREAKFAST
	category = CAT_MEAT

/datum/crafting_recipe/food/ribs
	name = "BBQ Ribs"
	reqs = list(
		/datum/reagent/consumable/bbqsauce = 5,
		/obj/item/reagent_containers/food/snacks/meatsteak = 2,
		/obj/item/stack/rods = 2,
	)
	result = /obj/item/food/bbqribs
	added_foodtypes = SUGAR
	category = CAT_MEAT

/datum/crafting_recipe/food/meatclown
	name = "Meat Clown"
	reqs = list(/obj/item/reagent_containers/food/snacks/meatsteak = 1, /obj/item/reagent_containers/food/snacks/grown/banana = 1)
	result = /obj/item/food/meatclown
	category = CAT_MEAT

/datum/crafting_recipe/food/lasagna
	name = "Lasagna"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/pizzapasta/raw = 1,
	)
	result = /obj/item/food/lasagna
	category = CAT_MEAT

/datum/crafting_recipe/food/gumbo
	name = "Black eyed gumbo"
	reqs = list(
		/obj/item/reagent_containers/cup/bowl = 1,
		/obj/item/reagent_containers/food/snacks/soup/boiledrice = 1,
		/obj/item/food/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 1,
	)
	result = /obj/item/food/salad/gumbo
	removed_foodtypes = BREAKFAST
	category = CAT_MEAT

/datum/crafting_recipe/food/fried_chicken
	name = "Fried Chicken"
	reqs = list(
		/obj/item/food/meat/slab/chicken = 1,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/corn_starch = 5,
	)
	result = /obj/item/food/fried_chicken
	removed_foodtypes = RAW
	added_foodtypes = FRIED
	category = CAT_MEAT

/datum/crafting_recipe/food/beef_stroganoff
	name = "Beef Stroganoff"
	reqs = list(
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 2,
		/obj/item/food/grown/onion = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
		/obj/item/reagent_containers/cup/bowl = 1,
	)
	result = /obj/item/food/beef_stroganoff
	added_foodtypes = DAIRY
	category = CAT_MEAT

/datum/crafting_recipe/food/beef_wellington
	name = "Beef Wellington"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 1,
		/obj/item/food/grown/garlic = 1,
		/obj/item/food/meat/bacon = 1,
		/obj/item/reagent_containers/food/snacks/sliceable/flatdough = 1,
		/datum/reagent/consumable/cream = 5,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/food/beef_wellington
	removed_foodtypes = BREAKFAST
	category = CAT_MEAT

/datum/crafting_recipe/food/korta_wellington
	name = "Korta Wellington"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 1,
		/obj/item/food/grown/garlic = 1,
		/obj/item/food/meat/bacon = 1,
		/obj/item/food/flatrootdough = 1,
		/datum/reagent/consumable/korta_milk = 5,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/food/korta_wellington
	removed_foodtypes = BREAKFAST
	category = CAT_MEAT

/datum/crafting_recipe/food/full_roast
	name = "Roast Chicken Dinner"
	reqs = list(
		/obj/item/food/meat/steak/chicken = 2,
		/obj/item/food/roastparsnip = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/food/grown/herbs = 1,
		/datum/reagent/consumable/flour = 5,
		/datum/reagent/consumable/gravy = 15,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/food/roast_dinner
	added_foodtypes = GRAIN
	category = CAT_MEAT

/datum/crafting_recipe/food/full_roast_lizzy
	name = "Grain-Free Roast Chicken Dinner"
	reqs = list(
		/obj/item/food/meat/steak/chicken = 2,
		/obj/item/food/roastparsnip = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/food/grown/herbs = 1,
		/datum/reagent/consumable/korta_flour = 25,
		/datum/reagent/consumable/nutriment = 5,
		/datum/reagent/blood = 5,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/food/roast_dinner_lizzy
	added_foodtypes = NUTS
	category = CAT_MEAT

/datum/crafting_recipe/food/full_roast_tofu
	name = "Meat-Free Roast Dinner"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/tofu = 6,
		/obj/item/food/roastparsnip = 1,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/grown/potato = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/food/grown/herbs = 1,
		/datum/reagent/consumable/flour = 15,
		/datum/reagent/consumable/soymilk = 15,
		/datum/reagent/consumable/sodiumchloride = 2,
		/datum/reagent/consumable/blackpepper = 2,
	)
	result = /obj/item/food/roast_dinner_tofu
	added_foodtypes = GRAIN
	category = CAT_MEAT

/datum/crafting_recipe/food/full_english
	name = "Full English Breakfast"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/sausage = 1,
		/obj/item/reagent_containers/food/snacks/friedegg = 2,
		/obj/item/food/meat/bacon = 1,
		/obj/item/reagent_containers/food/snacks/grown/mushroom = 1,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 1,
		/obj/item/food/canned/beans = 1,
		/obj/item/reagent_containers/food/snacks/sandwiches/butteredtoast = 1,
	)
	result = /obj/item/food/full_english
	category = CAT_MEAT

/datum/crafting_recipe/food/meatloaf
	name = "Meatloaf"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meat = 2,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/grown/garlic = 1,
		/datum/reagent/consumable/ketchup = 10,
	)
	result = /obj/item/food/raw_meatloaf
	category = CAT_MEAT

/datum/crafting_recipe/food/sweet_and_sour_meatballs
	name = "Sweet and sour meatballs"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/meatball = 3,
		/obj/item/food/pineappleslice = 1,
		/obj/item/food/grown/bell_pepper = 1,
		/datum/reagent/consumable/sugar = 5,
	)
	result = /obj/item/food/sweet_and_sour_meatballs
	category = CAT_MEAT

/datum/crafting_recipe/food/pineapple_skewer
	name = "Pineapple skewer"
	reqs = list(
		/obj/item/stack/rods = 1,
		/obj/item/food/pineappleslice = 2,
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
	)
	result = /obj/item/food/kebab/pineapple_skewer
	category = CAT_MEAT

/datum/crafting_recipe/food/tailkebab
	name = "Lizard tail kebab"
	reqs = list(/obj/item/stack/rods = 1, /obj/item/food/meat/slab/human/mutant/lizard = 1)
	result = /obj/item/food/kebab/tail
	category = CAT_MEAT

/datum/crafting_recipe/food/ratkebab
	name = "Rat Kebab"
	reqs = list(/obj/item/stack/rods = 1, /obj/item/food/deadmouse = 1)
	result = /obj/item/food/kebab/rat
	category = CAT_MEAT

/datum/crafting_recipe/food/doubleratkebab
	name = "Double Rat Kebab"
	reqs = list(/obj/item/stack/rods = 1, /obj/item/food/deadmouse = 2)
	result = /obj/item/food/kebab/rat/double
	category = CAT_MEAT

/datum/crafting_recipe/food/envirochow
	name = "Envirochow"
	reqs = list(/obj/item/reagent_containers/food/snacks/meat/corgi = 2, /datum/reagent/consumable/nutriment/vitamin = 5)
	result = /obj/item/food/canned/envirochow
	removed_foodtypes = RAW|GORE
	added_foodtypes = GROSS
	category = CAT_MEAT
