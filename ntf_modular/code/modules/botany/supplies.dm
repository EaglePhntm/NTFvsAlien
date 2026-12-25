// Where botanists get their things

/obj/item/circuitboard/machine/kitchen/plantgenes
	name = "Circuit board (Plant DNA Manipulator)"
	build_path = /obj/machinery/plantgenes

/obj/item/machine_kit/plantgenes
	machine_type = /obj/machinery/plantgenes

/obj/item/machine_kit/beebox
	name = "flat-packed apiary"
	machine_type = /obj/structure/beebox

/obj/item/machine_kit/fermenting_barrel
	name = "flat-packed barrel"
	machine_type = /obj/structure/fermenting_barrel

/// Everything to start breeding plants with, apart from the machine
/obj/item/storage/box/botany_tools
	name = "plant breeding kit"
	desc = "Tools for somebody who wants to make better plants."
	storage_type = /datum/storage/box/cooking_kit

/obj/item/storage/box/botany_tools/PopulateContents()
	new /obj/item/secateurs(src)
	new /obj/item/geneshears(src)
	new /obj/item/tool/analyzer/plant_analyzer(src)
	new /obj/item/tool/minihoe/cultivator(src)
	new /obj/item/storage/box/plantgene_disks(src)
	new /obj/item/reagent_containers/glass/fertilizer/ez(src)
	new /obj/item/reagent_containers/glass/fertilizer/ez(src)
	new /obj/item/reagent_containers/glass/fertilizer/l4z(src)
	new /obj/item/reagent_containers/glass/fertilizer/l4z(src)
	new /obj/item/reagent_containers/glass/fertilizer/rh(src)

/obj/item/storage/box/beekeeping
	name = "beekeeping kit"
	desc = "Everything but the apiary. The suits come in crates of their own."
	storage_type = /datum/storage/box/cooking_kit

/obj/item/storage/box/beekeeping/PopulateContents()
	new /obj/item/queen_bee(src)
	new /obj/item/honey_frame(src)
	new /obj/item/honey_frame(src)
	new /obj/item/honey_frame(src)
	new /obj/item/bee_smoker(src)
	new /obj/item/book/manual/hydroponics_beekeeping(src)

/obj/machinery/vending/hydronutrients/Initialize(mapload)
	products = products + list(
		/obj/item/secateurs = 3,
		/obj/item/geneshears = 1,
		/obj/item/tool/analyzer/plant_analyzer = 3,
		/obj/item/tool/minihoe/cultivator = 3,
		/obj/item/tool/shovel = 2,
		/obj/item/tool/minihoe/rake = 2,
		/obj/item/storage/bag/plants/portaseeder = 2,
		/obj/item/storage/box/plantgene_disks = 2,
		/obj/item/soil_sack = 5,
		/obj/item/soil_sack/rich = 5,
		/obj/item/soil_sack/vermaculite = 3,
		/obj/item/soil_sack/gel = 3,
		/obj/item/soil_sack/coir = 3,
		/obj/item/soil_sack/worm = 3,
	)
	return ..()

/obj/structure/closet/secure_closet/hydroponics/Initialize(mapload, ...)
	. = ..()
	new /obj/item/storage/box/botany_tools(src)

/datum/outfit/job/survivor/botanist
	r_hand = /obj/item/storage/box/botany_tools

/datum/job/survivor/botanist/get_spawn_message_information(mob/new_player)
	. = ..()
	. += separator_hr("[span_role_header("<b>Botany</b>")]")
	. += span_role_body("Get seeds from a MegaSeed Servitor, plant them in a hydroponics tray, and keep them watered and fed. Scan a plant with your analyzer to see its traits and what it can mutate into. \
		Chefs need what you grow. Soil sacks from the NutriMax let you garden anywhere.")

/datum/supply_packs/imports/botany_genetics
	name = "Plant genetics lab (DNA manipulator, somatoray, tools)"
	contains = list(
		/obj/item/machine_kit/plantgenes,
		/obj/item/floral_somatoray,
		/obj/item/storage/box/botany_tools,
		/obj/item/circuitboard/machine/kitchen/plantgenes,
	)
	cost = 20

/datum/supply_packs/imports/botany_soil
	name = "Soil sampler"
	contains = list(
		/obj/item/soil_sack,
		/obj/item/soil_sack,
		/obj/item/soil_sack/rich,
		/obj/item/soil_sack/vermaculite,
		/obj/item/soil_sack/gel,
		/obj/item/soil_sack/coir,
		/obj/item/soil_sack/worm,
		/obj/item/tool/shovel,
	)
	cost = 10

/datum/supply_packs/imports/botany_bees
	name = "Beekeeping and brewing (apiary, bees, barrel)"
	contains = list(
		/obj/item/machine_kit/beebox,
		/obj/item/storage/box/beekeeping,
		/obj/item/clothing/suit/beekeeper_suit,
		/obj/item/clothing/head/beekeeper_head,
		/obj/item/machine_kit/fermenting_barrel,
	)
	cost = 15
