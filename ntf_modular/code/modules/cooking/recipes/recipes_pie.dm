// Ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
// Generated from: recipes_pie.dm

/datum/crafting_recipe/food/bananacreampie
	name = "Banana cream pie"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/grown/banana = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/pie
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/meatpie
	name = "Meat pie"
	reqs = list(
		/datum/reagent/consumable/blackpepper = 1,
		/datum/reagent/consumable/sodiumchloride = 1,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/meatsteak = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/meatpie
	category = CAT_PIE

/datum/crafting_recipe/food/tofupie
	name = "Tofu pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/reagent_containers/food/snacks/tofu = 1)
	result = /obj/item/reagent_containers/food/snacks/pastries/tofupie
	category = CAT_PIE

/datum/crafting_recipe/food/xenopie
	name = "Xeno pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/food/meat/cutlet/xeno = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/xemeatpie
	category = CAT_PIE

/datum/crafting_recipe/food/cherrypie
	name = "Cherry pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/reagent_containers/food/snacks/grown/cherries = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/cherrypie
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/berryclafoutis
	name = "Berry clafoutis"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/reagent_containers/food/snacks/grown/berries = 1)
	result = /obj/item/reagent_containers/food/snacks/pastries/berryclafoutis
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/bearypie
	name = "Beary Pie"
	reqs = list(
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/grown/berries = 1,
		/obj/item/food/meat/steak/bear = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/bearypie
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/amanitapie
	name = "Amanita pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/reagent_containers/food/snacks/grown/mushroom/amanita = 1)
	result = /obj/item/reagent_containers/food/snacks/pastries/amanita_pie
	added_foodtypes = TOXIC|GROSS
	category = CAT_PIE

/datum/crafting_recipe/food/plumppie
	name = "Plump pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/reagent_containers/food/snacks/grown/mushroom/plumphelmet = 1)
	result = /obj/item/reagent_containers/food/snacks/pastries/plump_pie
	category = CAT_PIE

/datum/crafting_recipe/food/applepie
	name = "Apple pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/reagent_containers/food/snacks/grown/apple = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/applepie
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/pumpkinpie
	name = "Pumpkin pie"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/grown/pumpkin = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/pumpkinpie
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/goldenappletart
	name = "Golden apple tart"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/grown/goldapple = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/appletart
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/grapetart
	name = "Grape tart"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/grown/grapes = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/grapetart
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/mimetart
	name = "Mime tart"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/datum/reagent/consumable/nothing = 5,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/mimetart
	category = CAT_PIE
	added_foodtypes = SUGAR

/datum/crafting_recipe/food/berrytart
	name = "Berry tart"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/grown/berries = 3,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/berrytart
	category = CAT_PIE
	added_foodtypes = SUGAR

/datum/crafting_recipe/food/blumpkinpie
	name = "Blumpkin pie"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/food/grown/pumpkin/blumpkin = 1,
	)
	result = /obj/item/food/pie/blumpkinpie
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/dulcedebatata
	name = "Dulce de batata"
	reqs = list(
		/datum/reagent/consumable/vanilla = 5,
		/datum/reagent/water = 5,
		/obj/item/food/grown/potato/sweet = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/dulcedebatata
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/frostypie
	name = "Frosty pie"
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/food/grown/bluecherries = 1)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/frostypie
	added_foodtypes = FRUIT|SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/baklava
	name = "Baklava pie"
	reqs = list(
		/obj/item/food/butterslice = 2,
		/obj/item/reagent_containers/food/snacks/tortilla = 4,
		/obj/item/seeds/oat = 4,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/baklava
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/frenchsilkpie
	name = "French silk pie"
	reqs = list(
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 2,
	)
	result = /obj/item/reagent_containers/food/snacks/sliceable/pastries/frenchsilkpie
	removed_foodtypes = JUNKFOOD
	added_foodtypes = SUGAR
	category = CAT_PIE

/datum/crafting_recipe/food/shepherds_pie
	name = "Shepherds pie"
	reqs = list(
		/obj/item/food/mashed_potatoes = 1,
		/obj/item/reagent_containers/food/snacks/cutlet = 3,
		/obj/item/food/grown/onion = 1,
		/obj/item/food/grown/peas = 1,
		/obj/item/reagent_containers/food/snacks/grown/corn = 1,
		/obj/item/food/grown/garlic = 1,
	)
	result = /obj/item/food/pie/shepherds_pie
	category = CAT_PIE

/datum/crafting_recipe/food/asdfpie
	name = "Pie-flavored pie"
	reqs = list(/obj/item/food/pie/plain = 2)
	result = /obj/item/food/pie/asdfpie
	category = CAT_PIE

/datum/crafting_recipe/food/bacid_pie
	reqs = list(/obj/item/food/pie/plain = 1, /obj/item/cell = 2)
	result = /obj/item/food/pie/bacid_pie
	added_foodtypes = TOXIC
	category = CAT_PIE

/datum/crafting_recipe/food/cocolavatart
	name = "Chocolate Lava tart"
	reqs = list(
		/datum/reagent/consumable/milk = 5,
		/datum/reagent/consumable/sugar = 5,
		/obj/item/food/pie/plain = 1,
		/obj/item/reagent_containers/food/snacks/chocolatebar = 3,
		/datum/reagent/toxin/slimejelly = 1,
	)
	result = /obj/item/reagent_containers/food/snacks/pastries/cocolavatart
	category = CAT_PIE
	added_foodtypes = SUGAR
	removed_foodtypes = JUNKFOOD
