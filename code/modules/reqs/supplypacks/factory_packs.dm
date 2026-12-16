/*******************************************************************************
FACTORY
*******************************************************************************/

/datum/supply_packs/factory
	group = "Factory"
	containertype = /obj/structure/closet/crate

/datum/supply_packs/factory/cutter
	name = "Industrial cutter"
	contains = list(/obj/machinery/factory/cutter)
	cost = 10

/datum/supply_packs/factory/heater
	name = "Industrial heater"
	contains = list(/obj/machinery/factory/heater)
	cost = 10

/datum/supply_packs/factory/flatter
	name = "Industrial flatter"
	contains = list(/obj/machinery/factory/flatter)
	cost = 10

/datum/supply_packs/factory/former
	name = "Industrial former"
	contains = list(/obj/machinery/factory/former)
	cost = 10

/datum/supply_packs/factory/reconstructor
	name = "Industrial reconstructor"
	contains = list(/obj/machinery/factory/reconstructor)
	cost = 10

/datum/supply_packs/factory/driller
	name = "Industrial driller"
	contains = list(/obj/machinery/factory/driller)
	cost = 10

/datum/supply_packs/factory/galvanizer
	name = "Industrial galvanizer"
	contains = list(/obj/machinery/factory/galvanizer)
	cost = 10

/datum/supply_packs/factory/compressor
	name = "Industrial compressor"
	contains = list(/obj/machinery/factory/compressor)
	cost = 10

/datum/supply_packs/factory/unboxer
	name = "Industrial Unboxer"
	contains = list(/obj/machinery/unboxer)
	cost = 10

/datum/supply_packs/factory/conveyors
	name = "conveyor refill"
	contains = list(/obj/item/stack/conveyor/thirty, /obj/item/conveyor_switch_construct)
	cost = 300

/datum/supply_packs/factory/bignaderefill
	name = "Rounded M15 plates refill"
	contains = list(/obj/item/factory_refill/bignade_refill)
	cost = 550

/datum/supply_packs/factory/incennaderefill
	name = "Incendiary grenade refill"
	contains = list(/obj/item/factory_refill/incennade_refill)
	cost = 550

/datum/supply_packs/factory/stickynaderefill
	name = "Adhesive grenade refill"
	contains = list(/obj/item/factory_refill/stickynade_refill)
	cost = 450

/datum/supply_packs/factory/phosphosrefill
	name = "Phosphorus-resistant plates refill"
	contains = list(/obj/item/factory_refill/phosnade_refill)
	cost = 1050

/datum/supply_packs/factory/cloaknade_refill
	name = "Cloak grenade refill"
	contains = list(/obj/item/factory_refill/cloaknade_refill)
	cost = 450

/datum/supply_packs/factory/trailblazerrefill
	name = "Trailblazer grenade refill"
	contains = list(/obj/item/factory_refill/trailblazer_refill)
	cost = 750

/datum/supply_packs/factory/lasenaderefill
	name = "Laserburster grenade refill"
	contains = list(/obj/item/factory_refill/lasenade_refill)
	cost = 450

/datum/supply_packs/factory/hefanaderefill
	name = "HEFA fragmentation grenade refill"
	contains = list(/obj/item/factory_refill/hefanade_refill)
	cost = 750

/datum/supply_packs/factory/antigasrefill
	name = "Anti-Gas grenade refill"
	contains = list(/obj/item/factory_refill/antigas_refill)
	cost = 900

/datum/supply_packs/factory/razornade_refill
	name = "Razornade assembly refill"
	contains = list(/obj/item/factory_refill/razornade_refill)
	cost = 750

/datum/supply_packs/factory/pizzarefill
	name = "Ninetails \"Eat healthy!\" margerita pizza kit refill"
	contains = list(/obj/item/factory_refill/pizza_refill)
	cost = 250 //allows a one point profit if all pizzas are processed and sold back to ASRS

/datum/supply_packs/factory/smartgun_minigun_box_refill
	name = "SG-85 ammo bin parts refill"
	contains = list(/obj/item/factory_refill/smartgunner_minigun_box_refill)
	cost = 350

/datum/supply_packs/factory/smartgun_magazine_refill
	name = "SG-29 ammo drum parts refill"
	contains = list(/obj/item/factory_refill/smartgunner_machinegun_magazine_refill)
	cost = 350

/datum/supply_packs/factory/smartgun_targetrifle_refill
	name = "SG-62 ammo magazine parts refill"
	contains = list(/obj/item/factory_refill/smartgunner_targetrifle_magazine_refill)
	cost = 400

/datum/supply_packs/factory/smartgun_targetrifle_ammobin_refill
	name = "SG-62 ammo bin parts refill"
	contains = list(/obj/item/factory_refill/smartgunner_targetrifle_ammobin_refill)
	cost = 400

/datum/supply_packs/factory/smartgun_spottingrifle_ammobin_refill
	name = "SG-153 ammo bin parts refill"
	contains = list(/obj/item/factory_refill/smartgunner_spottingrifle_ammobin_refill)
	cost = 400

/datum/supply_packs/factory/swat_mask_refill
	name = "SWAT mask assembly refill"
	contains = list(/obj/item/factory_refill/swat_mask_refill)
	cost = 480

/datum/supply_packs/factory/module_valk_refill
	name = "Valkyrie Automedical Armor System assembly refill"
	contains = list(/obj/item/factory_refill/module_valk_refill)
	cost = 580

/datum/supply_packs/factory/module_mimir2_refill
	name = "Mark 2 Mimir Environmental Resistance System assembly refill"
	contains = list(/obj/item/factory_refill/module_mimir2_refill)
	cost = 580

/datum/supply_packs/factory/module_tyr2_refill
	name = "Mark 2 Tyr Armor Reinforcement assembly refill"
	contains = list(/obj/item/factory_refill/module_tyr2_refill)
	cost = 580

/datum/supply_packs/factory/module_hlin_refill
	name = "Hlin Explosive Compensation Module assembly refill"
	contains = list(/obj/item/factory_refill/module_hlin_refill)
	cost = 580

/datum/supply_packs/factory/module_surt_refill
	name = "Surt Pyrotechnical Insulation System assembly refill"
	contains = list(/obj/item/factory_refill/module_surt_refill)
	cost = 580

/datum/supply_packs/factory/plastique_refill
	name = "C4 assembly refill"
	contains = list(/obj/item/factory_refill/plastique_refill)
	cost = 150

/datum/supply_packs/factory/plastique_incendiary_refill
	name = "EX-62 Genghis incendiary assembly refill"
	contains = list(/obj/item/factory_refill/plastique_incendiary_refill)
	cost = 150

/datum/supply_packs/factory/detpack_refill
	name = "Detpack assembly refill"
	contains = list(/obj/item/factory_refill/detpack_refill)
	cost = 250

/datum/supply_packs/factory/drop_pod_refill
	name = "Zeus orbital drop pod assembly refill"
	contains = list(/obj/item/factory_refill/drop_pod_refill)
	cost = 230

/// TO-DO-LATER
/datum/supply_packs/factory/ar12
	name = "AR12 assembly refill"
	notes = "Contains enough for three weapons"
	contains = list(/obj/item/factory_refill/basic_assaultrifle)
	cost = 180

/datum/supply_packs/factory/sr127
	name = "SR127 assembly refill"
	notes = "Contains enough for two weapons"
	contains = list(/obj/item/factory_refill/basic_sniperrifle)
	cost = 250

/datum/supply_packs/factory/st480
	name = "ST480 assembly refill"
	notes = "Contains enough for two automated guns"
	contains = list(/obj/item/factory_refill/light_sentry)
	cost = 600

/datum/supply_packs/factory/deployable_floodlight_refill
	name = "Deployable floodlight assembly refill"
	contains = list(/obj/item/factory_refill/deployable_floodlight_refill)
	cost = 150

/datum/supply_packs/factory/deployable_camera_refill
	name = "Deplyable security camera refill"
	contains = list(/obj/item/factory_refill/deployable_camera_refill)
	cost = 100

/datum/supply_packs/factory/cigarette_refill
	name = "500 Cigarettes refill"
	contains = list(/obj/item/factory_refill/cigarette_refill)
	cost = 500
