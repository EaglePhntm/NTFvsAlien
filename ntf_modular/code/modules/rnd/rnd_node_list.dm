/*
 * The tech tree. Each node only says what it needs (`prereq_ids`); the registry lays the tree out
 * from that. See /datum/rnd_node.
 *
 * Tiers: the first techs after Basic Research cost points only. Later ones add experiments. The
 * hidden techs at the end are rolled into the tree some rounds and must be revealed with artifacts.
 */

/datum/rnd_node/basic_research
	id = "basic_research"
	ui_icon = "rd"
	name = "Basic Research"
	desc = "The groundwork: standard machine parts, R&D machine boards and basic tools."
	group = "Basics"
	starting = TRUE
	design_ids = list(
		"matter_bin", "manipulator", "micro_laser", "scanning_module", "capacitor", "console_screen",
		"board_protolathe", "board_circuit_imprinter", "board_exofab", "board_scanner", "board_server", "board_console",
		"rnd_data_disk", "wrench", "screwdriver", "crowbar", "wirecutters", "welder",
	)

// Engineering

/datum/rnd_node/engineering_1
	id = "engineering_1"
	ui_icon = "wrench"
	name = "Engineering Design Mk I"
	desc = "Better welding gear, power cells and portable generators."
	group = "Engineering"
	cost = 1000
	prereq_ids = list("basic_research")
	design_ids = list("welder_large", "utility_belt", "welding_goggles", "gas_analyzer", "cell_high", "board_pacman")

/datum/rnd_node/engineering_2
	id = "engineering_2"
	ui_icon = "jawsoflife"
	name = "Engineering Design Mk II"
	desc = "Industrial tools and power monitoring."
	group = "Engineering"
	cost = 2500
	prereq_ids = list("engineering_1")
	experiment_ids = list("scan_tools")
	design_ids = list("welder_huge", "meson_goggles", "board_power_monitor")

/datum/rnd_node/engineering_3
	id = "engineering_3"
	ui_icon = "rped"
	name = "Engineering Design Mk III"
	desc = "Phoron-driven tools: the plasma cutter and the experimental welder."
	group = "Engineering"
	cost = 6000
	prereq_ids = list("engineering_2", "phoron_2")
	design_ids = list("plasma_cutter", "welder_experimental")

// Power

/datum/rnd_node/power_1
	id = "power_1"
	ui_icon = "cell"
	name = "Power Storage I"
	desc = "Denser power cells and a handheld charger."
	group = "Power"
	cost = 1500
	prereq_ids = list("engineering_1")
	experiment_ids = list("scan_power_cells")
	design_ids = list("cell_super", "handheld_charger")

/datum/rnd_node/power_2
	id = "power_2"
	ui_icon = "supercell"
	name = "Power Storage II"
	desc = "Phoron-doped hyper-capacity cells."
	group = "Power"
	cost = 4000
	prereq_ids = list("power_1", "phoron_1")
	design_ids = list("cell_hyper")

// Materials

/datum/rnd_node/phoron_1
	id = "phoron_1"
	ui_icon = "plasmablock"
	name = "Phoron Research I"
	desc = "Handling phoron safely, and larger lab glassware."
	group = "Materials"
	cost = 1500
	prereq_ids = list("basic_research")
	design_ids = list("large_beaker")

/datum/rnd_node/phoron_2
	id = "phoron_2"
	ui_icon = "diamond"
	name = "Phoron Research II"
	desc = "Phoron-stabilised containment, such as bluespace beakers."
	group = "Materials"
	cost = 4000
	prereq_ids = list("phoron_1", "parts_2")
	experiment_ids = list("scan_phoron")
	design_ids = list("bluespace_beaker")

/datum/rnd_node/parts_2
	id = "parts_2"
	ui_icon = "advmatterbin"
	name = "Advanced Machine Parts"
	desc = "Second-generation stock parts."
	group = "Materials"
	cost = 2000
	prereq_ids = list("engineering_1")
	experiment_ids = list("scan_stock_parts")
	design_ids = list("matter_bin_adv", "manipulator_nano", "micro_laser_high", "scanning_module_adv", "capacitor_adv")

/datum/rnd_node/parts_3
	id = "parts_3"
	ui_icon = "supermatterbin"
	name = "Superior Machine Parts"
	desc = "Third-generation stock parts."
	group = "Materials"
	cost = 7000
	prereq_ids = list("parts_2", "phoron_2")
	design_ids = list("matter_bin_super", "manipulator_pico", "micro_laser_ultra", "scanning_module_phasic", "capacitor_super")

// Biotech

/datum/rnd_node/biotech_1
	id = "biotech_1"
	ui_icon = "healthanalyzer"
	name = "Biotech I"
	desc = "Basic diagnostic equipment."
	group = "Biotech"
	cost = 1000
	prereq_ids = list("basic_research")
	design_ids = list("health_analyzer", "health_hud")

/datum/rnd_node/biotech_2
	id = "biotech_2"
	ui_icon = "sleeper"
	name = "Biotech II"
	desc = "Field resuscitation and drug delivery."
	group = "Biotech"
	cost = 3000
	prereq_ids = list("biotech_1")
	experiment_ids = list("scan_humans")
	design_ids = list("defibrillator", "advanced_hypospray")

/datum/rnd_node/combat_implants
	id = "combat_implants"
	ui_icon = "binarykey"
	name = "Combat Implants"
	desc = "Implants built on what the xenomorphs taught us."
	group = "Biotech"
	cost = 10000
	prereq_ids = list("biotech_2", "xenobiology_2")
	experiment_ids = list("scan_implant")
	design_ids = list("implant_blade")

// Xenobiology

/datum/rnd_node/xenobiology_1
	id = "xenobiology_1"
	ui_icon = "mob"
	name = "Xenobiology I"
	desc = "Field tools for studying the xenomorphs."
	group = "Xenobiology"
	cost = 2000
	prereq_ids = list("biotech_1")
	experiment_ids = list("scan_xeno_corpse")
	design_ids = list("xeno_translator", "excavation_tool")

/datum/rnd_node/xenobiology_2
	id = "xenobiology_2"
	ui_icon = "vialbox"
	name = "Xenobiology II"
	desc = "Regenerative implants based on xenomorph tissue."
	group = "Xenobiology"
	cost = 5000
	prereq_ids = list("xenobiology_1")
	experiment_ids = list("scan_xeno_corpse_t2", "scan_xeno_samples")
	design_ids = list("implant_blood")

// Optics

/datum/rnd_node/optics_1
	id = "optics_1"
	ui_icon = "night"
	name = "Low-Light Optics"
	desc = "Night vision goggles."
	group = "Optics"
	cost = 2500
	prereq_ids = list("engineering_1", "biotech_1")
	design_ids = list("night_vision")

/datum/rnd_node/optics_2
	id = "optics_2"
	ui_icon = "rigscanner"
	name = "Thermal Optics"
	desc = "Goggles that see body heat through walls."
	group = "Optics"
	cost = 6000
	prereq_ids = list("optics_1", "xenobiology_1")
	design_ids = list("thermal_goggles")

// Weapons

/datum/rnd_node/weapons_1
	id = "weapons_1"
	ui_icon = "stunbaton"
	name = "Weapon Systems I"
	desc = "Laser rifle cells and the experimental shoulder mount."
	group = "Weapons"
	cost = 3000
	prereq_ids = list("engineering_1")
	experiment_ids = list("scan_weapons")
	design_ids = list("lasrifle_cell", "shoulder_mount")

/datum/rnd_node/weapons_2
	id = "weapons_2"
	ui_icon = "submachinegun"
	name = "Weapon Systems II"
	desc = "Laser rifles."
	group = "Weapons"
	cost = 6000
	prereq_ids = list("weapons_1", "power_2")
	design_ids = list("lasrifle")

// Exosuits

/datum/rnd_node/exosuits_1
	id = "exosuits_1"
	ui_icon = "ripley"
	name = "Exosuit Engineering I"
	desc = "Power loader parts for the exosuit fabricator."
	group = "Exosuits"
	cost = 2000
	prereq_ids = list("engineering_1")
	design_ids = list("mech_powerloader_chassis", "mech_powerloader_arms", "mech_powerloader_legs", "mech_powerloader_sensors")

/datum/rnd_node/exosuits_2
	id = "exosuits_2"
	ui_icon = "odyssey"
	name = "Exosuit Engineering II"
	desc = "Light frames and pods."
	group = "Exosuits"
	cost = 4000
	prereq_ids = list("exosuits_1")
	experiment_ids = list("scan_mech_parts")
	design_ids = list("mech_light_chassis", "mech_pod_chassis", "mech_light_arms", "mech_light_legs", "mech_light_sensors")

/datum/rnd_node/exosuits_3
	id = "exosuits_3"
	ui_icon = "gygax"
	name = "Combat Exosuits"
	desc = "Armoured combat frames."
	group = "Exosuits"
	cost = 8000
	prereq_ids = list("exosuits_2", "weapons_1")
	design_ids = list("mech_combat_chassis", "mech_combat_arms", "mech_combat_legs", "mech_combat_sensors")

/datum/rnd_node/exosuits_4
	id = "exosuits_4"
	ui_icon = "durand"
	name = "Heavy Exosuits"
	desc = "Heavy assault frames."
	group = "Exosuits"
	cost = 12000
	prereq_ids = list("exosuits_3", "parts_3")
	design_ids = list("mech_heavy_chassis", "mech_heavy_arms", "mech_heavy_legs", "mech_heavy_sensors")

// Hidden techs. RND_HIDDEN_PER_ROUND of these are rolled into the tree each round, shown as
// "Unknown" until revealed by deconstructing artifacts of the kinds rolled for them.

/datum/rnd_node/hidden
	group = "Prototype"
	hidden = TRUE

/datum/rnd_node/hidden/plasma_weapons
	id = "plasma_weapons"
	ui_icon = "tempgun"
	name = "Plasma Weaponry"
	desc = "Magnetically contained plasma rifles and SMGs."
	cost = 15000
	prereq_ids = list("weapons_2", "phoron_2")
	possible_sources = list(RND_ARTIFACT_INTEL, RND_ARTIFACT_SALVAGE, RND_ARTIFACT_EXCAVATION)
	design_ids = list("plasma_rifle", "plasma_smg")

/datum/rnd_node/hidden/volkite_arms
	id = "volkite_arms"
	ui_icon = "stunrevolver"
	name = "Volkite Arms"
	desc = "Deflagrating heat-ray weapons, reverse-engineered."
	cost = 15000
	prereq_ids = list("weapons_2", "power_2")
	possible_sources = list(RND_ARTIFACT_INTEL, RND_ARTIFACT_SALVAGE)
	design_ids = list("volkite_caliver", "volkite_charger")

/datum/rnd_node/hidden/tesla_weapons
	id = "tesla_weapons"
	ui_icon = "teslagun"
	name = "Arc Weaponry"
	desc = "A rifle that throws chained lightning."
	cost = 12000
	prereq_ids = list("weapons_1", "power_2")
	possible_sources = list(RND_ARTIFACT_SALVAGE, RND_ARTIFACT_EXCAVATION)
	design_ids = list("tesla_rifle")

/datum/rnd_node/hidden/personal_shielding
	id = "personal_shielding"
	ui_icon = "shield"
	name = "Personal Shielding"
	desc = "Armour-mounted energy shields."
	cost = 14000
	prereq_ids = list("power_2", "parts_3")
	possible_sources = list(RND_ARTIFACT_INTEL, RND_ARTIFACT_SALVAGE, RND_ARTIFACT_ALIEN)
	design_ids = list("eshield_module", "eshield_module_overclocked")

/datum/rnd_node/hidden/jump_propulsion
	id = "jump_propulsion"
	ui_icon = "booster"
	name = "Jump Propulsion"
	desc = "Back-mounted jump jets."
	cost = 12000
	prereq_ids = list("exosuits_2", "power_2")
	possible_sources = list(RND_ARTIFACT_SALVAGE, RND_ARTIFACT_INTEL)
	design_ids = list("jetpack", "jetpack_heavy")

/datum/rnd_node/hidden/active_camouflage
	id = "active_camouflage"
	ui_icon = "chamelion"
	name = "Active Camouflage"
	desc = "Light-bending implants and armour."
	cost = 16000
	prereq_ids = list("optics_2", "xenobiology_2")
	possible_sources = list(RND_ARTIFACT_ALIEN, RND_ARTIFACT_INTEL)
	design_ids = list("implant_cloak", "mirage_module")

/datum/rnd_node/hidden/resin_synthesis
	id = "resin_synthesis"
	ui_icon = "toxincoater"
	name = "Resin Synthesis"
	desc = "Fire-proofing jelly grown from xenomorph resin, still only works on xenomorphs."
	cost = 10000
	prereq_ids = list("xenobiology_2", "phoron_2")
	possible_sources = list(RND_ARTIFACT_ALIEN, RND_ARTIFACT_EXCAVATION)
	design_ids = list("resin_jelly")

/datum/rnd_node/hidden/autodoc_armor
	id = "autodoc_armor"
	ui_icon = "traumateam"
	name = "Autodoc Armour"
	desc = "Armour module that treats its wearer."
	cost = 12000
	prereq_ids = list("biotech_2", "parts_3")
	possible_sources = list(RND_ARTIFACT_ALIEN, RND_ARTIFACT_INTEL)
	design_ids = list("autodoc_module")
