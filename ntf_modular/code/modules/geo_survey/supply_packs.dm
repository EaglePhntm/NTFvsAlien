/*
 * Requisitions supply packs for deposit mining, under "Mining".
 * Drills and the refinery arrive on the pad as they are, not in a crate.
 */

/datum/supply_packs/geo_survey
	group = "Mining"
	containertype = /obj/structure/closet/crate/supply

/datum/supply_packs/geo_survey/station
	name = "Portable survey station"
	notes = "Finds mineral deposits. Haul it planetside, away from the landing pads, and wrench it down. Runs on its own power."
	contains = list(/obj/machinery/computer/geo_survey/portable)
	containertype = null
	cost = 60

/datum/supply_packs/geo_survey/locators
	name = "Survey locators (x4)"
	notes = "Handheld positioning units for finding survey coordinates. Gear vendors that sell binoculars sell them too."
	contains = list(/obj/item/survey_locator, /obj/item/survey_locator, /obj/item/survey_locator, /obj/item/survey_locator)
	cost = 5

/datum/supply_packs/geo_survey/drill_basic
	name = "DR-1 \"Mole\" deposit drill"
	notes = "Low-grade drill. Wrench it down by hand to scan; rough bearings only."
	contains = list(/obj/machinery/deposit_drill)
	containertype = null
	cost = 30

/datum/supply_packs/geo_survey/drill_advanced
	name = "DR-4 \"Badger\" deposit drill"
	notes = "Self-bolting, exact offsets, fast drilling."
	contains = list(/obj/machinery/deposit_drill/advanced)
	containertype = null
	cost = 90

/datum/supply_packs/geo_survey/drill_heavy
	name = "DR-6 \"Mammoth\" heavy deposit drill"
	notes = "Self-bolting, armoured, 60% more ore."
	contains = list(/obj/machinery/deposit_drill/heavy)
	containertype = null
	cost = 130

/datum/supply_packs/geo_survey/drill_prospector
	name = "DR-5 \"Magpie\" prospecting drill"
	notes = "Self-bolting, long-range sensors, high chance of artifacts, a little less ore."
	contains = list(/obj/machinery/deposit_drill/prospector)
	containertype = null
	cost = 120

/datum/supply_packs/geo_survey/refinery
	name = "Ore refinery"
	notes = "Refines assayed ore into sheets, worth 60% more than the ore. Drag it somewhere with power and wrench it down. Works with conveyor belts."
	contains = list(/obj/machinery/ore_refinery/packed)
	containertype = null
	cost = 100
