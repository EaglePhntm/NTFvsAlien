// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_burger.dm

/datum/crafting_recipe/food/humanburger
	name = "Human burger"
	reqs = list(/obj/item/reagent_containers/food/snacks/burger/bun = 1, /obj/item/food/patty/human = 1)
	result = /obj/item/food/burger/human
	category = CAT_BURGER

/datum/crafting_recipe/food/burger
	name = "Plain Burger"
	reqs = list(/obj/item/food/patty/plain = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/plain
	category = CAT_BURGER

/datum/crafting_recipe/food/corgiburger
	name = "Corgi burger"
	reqs = list(/obj/item/food/patty/corgi = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/food/burger/corgi
	category = CAT_BURGER

/datum/crafting_recipe/food/appendixburger
	name = "Appendix burger"
	reqs = list(/obj/item/organ/appendix = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/appendix
	added_foodtypes = MEAT | GORE
	category = CAT_BURGER

/datum/crafting_recipe/food/brainburger
	name = "Brain burger"
	reqs = list(/obj/item/organ/brain = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/brain
	added_foodtypes = MEAT | GORE
	category = CAT_BURGER

/datum/crafting_recipe/food/xenoburger
	name = "Xeno burger"
	reqs = list(/obj/item/food/patty/xeno = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/xeno
	category = CAT_BURGER

/datum/crafting_recipe/food/bearger
	name = "Bearger"
	reqs = list(/obj/item/food/patty/bear = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/bearger
	category = CAT_BURGER

/datum/crafting_recipe/food/fishburger
	name = "Fish burger"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/carpmeat = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/fishburger
	category = CAT_BURGER

/datum/crafting_recipe/food/tofuburger
	name = "Tofu burger"
	reqs = list(/obj/item/reagent_containers/food/snacks/tofu = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/tofu
	category = CAT_BURGER

/datum/crafting_recipe/food/ghostburger
	name = "Ghost burger"
	reqs = list(
		/obj/item/ectoplasm = 1,
		/datum/reagent/consumable/sodiumchloride = 2,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/ghostburger
	category = CAT_BURGER

/datum/crafting_recipe/food/clownburger
	name = "Clown burger"
	reqs = list(/obj/item/clothing/mask/gas/clown_hat = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/clown
	category = CAT_BURGER

/datum/crafting_recipe/food/mimeburger
	name = "Mime burger"
	reqs = list(/obj/item/clothing/mask/gas/mime = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/mime
	category = CAT_BURGER

/datum/crafting_recipe/food/redburger
	name = "Red burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/red = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/red
	category = CAT_BURGER

/datum/crafting_recipe/food/orangeburger
	name = "Orange burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/orange = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/orange
	category = CAT_BURGER

/datum/crafting_recipe/food/yellowburger
	name = "Yellow burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/yellow = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/yellow
	category = CAT_BURGER

/datum/crafting_recipe/food/greenburger
	name = "Green burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/green = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/green
	category = CAT_BURGER

/datum/crafting_recipe/food/blueburger
	name = "Blue burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/blue = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/blue
	category = CAT_BURGER

/datum/crafting_recipe/food/purpleburger
	name = "Purple burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/purple = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/purple
	category = CAT_BURGER

/datum/crafting_recipe/food/blackburger
	name = "Black burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/mime = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/black
	category = CAT_BURGER

/datum/crafting_recipe/food/whiteburger
	name = "White burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/toy/crayon/mime = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/white
	category = CAT_BURGER

/datum/crafting_recipe/food/spellburger
	name = "Spell burger"
	reqs = list(/obj/item/clothing/head/wizard = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/spell
	category = CAT_BURGER

/datum/crafting_recipe/food/bigbiteburger
	name = "Big bite burger"
	reqs = list(
		/obj/item/food/patty/plain = 3,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/bigbite
	category = CAT_BURGER

/datum/crafting_recipe/food/superbiteburger
	name = "Super bite burger"
	reqs = list(
		/datum/reagent/consumable/sodiumchloride = 5,
		/datum/reagent/consumable/blackpepper = 5,
		/obj/item/food/patty/plain = 5,
		/obj/item/reagent_containers/food/snacks/grown/tomato = 4,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 3,
		/obj/item/reagent_containers/food/snacks/boiledegg = 1,
		/obj/item/food/meat/bacon = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/food/pickle = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/superbite
	removed_foodtypes = BREAKFAST
	category = CAT_BURGER

/datum/crafting_recipe/food/jellyburger
	name = "Jelly burger"
	reqs = list(/datum/reagent/consumable/cherryjelly = 5, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/food/burger/jelly/cherry
	added_foodtypes = FRUIT
	category = CAT_BURGER

/datum/crafting_recipe/food/fivealarmburger
	name = "Five alarm burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/food/grown/ghost_chili = 2,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/fivealarm
	category = CAT_BURGER

/datum/crafting_recipe/food/baseballburger
	name = "Home run baseball burger"
	reqs = list(/obj/item/weapon/baseballbat = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/baseball
	added_foodtypes = GROSS
	category = CAT_BURGER

/datum/crafting_recipe/food/baconburger
	name = "Bacon Burger"
	reqs = list(/obj/item/food/meat/bacon = 3, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/baconburger
	removed_foodtypes = BREAKFAST
	category = CAT_BURGER

/datum/crafting_recipe/food/empoweredburger
	name = "Empowered Burger"
	reqs = list(/obj/item/stack/sheet/mineral/phoron = 2, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/empoweredburger
	added_foodtypes = TOXIC
	category = CAT_BURGER

/datum/crafting_recipe/food/crabburger
	name = "Crab Burger"
	reqs = list(/obj/item/food/meat/crab = 2, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/crab
	category = CAT_BURGER

/datum/crafting_recipe/food/cheeseburger
	name = "Cheese Burger"
	reqs = list(
		/obj/item/food/patty/plain = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/cheese
	category = CAT_BURGER

/datum/crafting_recipe/food/soylentburger
	name = "Soylent Burger"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/soylentgreen = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/soylent
	category = CAT_BURGER

/datum/crafting_recipe/food/ribburger
	name = "McRib"
	reqs = list(
		/obj/item/food/bbqribs = 1,
		/obj/item/food/onion_slice = 1,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sandwiches/rib
	category = CAT_BURGER

/datum/crafting_recipe/food/mcguffin
	name = "McGuffin"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/friedegg = 1,
		/obj/item/food/meat/bacon = 2,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sandwiches/mcguffin
	category = CAT_BURGER

/datum/crafting_recipe/food/chickenburger
	name = "Chicken Sandwich"
	reqs = list(
		/obj/item/food/patty/chicken = 1,
		/datum/reagent/consumable/mayonnaise = 5,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/chicken
	category = CAT_BURGER

/datum/crafting_recipe/food/sloppy_moe
	name = "Sloppy moe"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/food/onion_slice = 1,
		/datum/reagent/consumable/bbqsauce = 5,
	)
	result = /obj/item/food/burger/sloppy_moe
	category = CAT_BURGER

/datum/crafting_recipe/food/kortaburger
	name = "Plain Rootburger"
	reqs = list(/obj/item/food/patty/plain = 1, /obj/item/food/rootroll = 1)
	result = /obj/item/food/burger/plain/korta
	category = CAT_BURGER

/datum/crafting_recipe/food/rootguffin
	name = "Root-Guffin"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/friedegg = 1,
		/obj/item/food/meat/bacon = 2,
		/obj/item/food/rootroll = 1,
	)
	result = /obj/item/food/burger/rootguffin
	category = CAT_BURGER

/datum/crafting_recipe/food/rootrib
	name = "RootRib"
	reqs = list(
		/obj/item/food/bbqribs = 1,
		/obj/item/food/onion_slice = 1,
		/obj/item/food/rootroll = 1,
	)
	result = /obj/item/food/burger/rootrib
	category = CAT_BURGER

/datum/crafting_recipe/food/rootchicken
	name = "Chicken Rootwich"
	reqs = list(
		/obj/item/food/patty/chicken = 1,
		/datum/reagent/consumable/mayonnaise = 5,
		/obj/item/food/rootroll = 1,
	)
	result = /obj/item/food/burger/rootchicken
	category = CAT_BURGER

/datum/crafting_recipe/food/rootfish
	name = "Fish rootburger"
	reqs = list(/obj/item/reagent_containers/food/snacks/carpmeat = 1, /obj/item/food/rootroll = 1)
	result = /obj/item/food/burger/rootfish
	category = CAT_BURGER

/datum/crafting_recipe/food/sloppyroot
	name = "Sssloppy moe"
	reqs = list(
		/obj/item/food/rootroll = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 2,
		/obj/item/food/onion_slice = 1,
		/datum/reagent/consumable/bbqsauce = 5,
	)
	result = /obj/item/food/burger/sloppyroot
	category = CAT_BURGER

/datum/crafting_recipe/food/slimeburger
	name = "Jelly burger"
	reqs = list(/datum/reagent/toxin/slimejelly = 5, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/food/burger/jelly/slime
	added_foodtypes = TOXIC
	category = CAT_BURGER

/datum/crafting_recipe/food/ratburger
	name = "Rat burger"
	reqs = list(/obj/item/food/deadmouse = 1, /obj/item/reagent_containers/food/snacks/burger/bun = 1)
	result = /obj/item/reagent_containers/food/snacks/burger/rat
	category = CAT_BURGER

/datum/crafting_recipe/food/catburger
	name = "Cat burger"
	reqs = list(
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/food/patty/plain = 1,
		/obj/item/clothing/head/cat = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/catburger
	added_foodtypes = GORE
	category = CAT_BURGER

/datum/crafting_recipe/food/crazyhamburger
	name = "Crazy hamburger"
	reqs = list(
		/obj/item/food/patty/plain = 2,
		/obj/item/reagent_containers/food/snacks/burger/bun = 1,
		/obj/item/reagent_containers/food/snacks/cheesewedge = 2,
		/obj/item/reagent_containers/food/snacks/grown/chili = 1,
		/obj/item/reagent_containers/food/snacks/grown/cabbage = 1,
		/obj/item/toy/crayon/green = 1,
		/obj/item/explosive/grenade/flare/civilian = 1,
		/datum/reagent/consumable/nutriment/fat/oil = 15,
	)
	result = /obj/item/reagent_containers/food/snacks/burger/crazy
	category = CAT_BURGER

/datum/crafting_recipe/food/ratkorta
	name = "Rat Rootburger"
	reqs = list(/obj/item/food/deadmouse = 1, /obj/item/food/rootroll = 1)
	result = /obj/item/food/burger/rat/korta
	category = CAT_BURGER
