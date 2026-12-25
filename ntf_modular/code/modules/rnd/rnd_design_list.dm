// Designs. Costs are in units, 100 per sheet. Mech parts are optional so this compiles without modular mechs.

// --- Stock parts ---

/datum/rnd_design/stock_part
	category = "Stock Parts"
	build_time = 2 SECONDS

/datum/rnd_design/stock_part/matter_bin
	id = "matter_bin"
	build_path = /obj/item/stock_parts/matter_bin
	materials = list(RND_MAT_METAL = 80)

/datum/rnd_design/stock_part/manipulator
	id = "manipulator"
	build_path = /obj/item/stock_parts/manipulator
	materials = list(RND_MAT_METAL = 30)

/datum/rnd_design/stock_part/micro_laser
	id = "micro_laser"
	build_path = /obj/item/stock_parts/micro_laser
	materials = list(RND_MAT_METAL = 10, RND_MAT_GLASS = 20)

/datum/rnd_design/stock_part/scanning_module
	id = "scanning_module"
	build_path = /obj/item/stock_parts/scanning_module
	materials = list(RND_MAT_METAL = 50, RND_MAT_GLASS = 20)

/datum/rnd_design/stock_part/capacitor
	id = "capacitor"
	build_path = /obj/item/stock_parts/capacitor
	materials = list(RND_MAT_METAL = 50, RND_MAT_GLASS = 50)

/datum/rnd_design/stock_part/console_screen
	id = "console_screen"
	build_path = /obj/item/stock_parts/console_screen
	materials = list(RND_MAT_GLASS = 20)

/datum/rnd_design/stock_part/matter_bin_adv
	id = "matter_bin_adv"
	build_path = /obj/item/stock_parts/matter_bin/adv
	materials = list(RND_MAT_METAL = 150, RND_MAT_SILVER = 20)

/datum/rnd_design/stock_part/manipulator_nano
	id = "manipulator_nano"
	build_path = /obj/item/stock_parts/manipulator/nano
	materials = list(RND_MAT_METAL = 60, RND_MAT_SILVER = 20)

/datum/rnd_design/stock_part/micro_laser_high
	id = "micro_laser_high"
	build_path = /obj/item/stock_parts/micro_laser/high
	materials = list(RND_MAT_METAL = 20, RND_MAT_GLASS = 40, RND_MAT_GOLD = 20)

/datum/rnd_design/stock_part/scanning_module_adv
	id = "scanning_module_adv"
	build_path = /obj/item/stock_parts/scanning_module/adv
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 40, RND_MAT_GOLD = 20)

/datum/rnd_design/stock_part/capacitor_adv
	id = "capacitor_adv"
	build_path = /obj/item/stock_parts/capacitor/adv
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 100, RND_MAT_SILVER = 20)

/datum/rnd_design/stock_part/matter_bin_super
	id = "matter_bin_super"
	build_path = /obj/item/stock_parts/matter_bin/super
	materials = list(RND_MAT_METAL = 250, RND_MAT_PHORON = 50, RND_MAT_DIAMOND = 20)

/datum/rnd_design/stock_part/manipulator_pico
	id = "manipulator_pico"
	build_path = /obj/item/stock_parts/manipulator/pico
	materials = list(RND_MAT_METAL = 100, RND_MAT_PHORON = 30, RND_MAT_DIAMOND = 20)

/datum/rnd_design/stock_part/micro_laser_ultra
	id = "micro_laser_ultra"
	build_path = /obj/item/stock_parts/micro_laser/ultra
	materials = list(RND_MAT_METAL = 30, RND_MAT_GLASS = 60, RND_MAT_URANIUM = 30, RND_MAT_DIAMOND = 20)

/datum/rnd_design/stock_part/scanning_module_phasic
	id = "scanning_module_phasic"
	build_path = /obj/item/stock_parts/scanning_module/phasic
	materials = list(RND_MAT_METAL = 150, RND_MAT_GLASS = 60, RND_MAT_PHORON = 50, RND_MAT_DIAMOND = 20)

/datum/rnd_design/stock_part/capacitor_super
	id = "capacitor_super"
	build_path = /obj/item/stock_parts/capacitor/super
	materials = list(RND_MAT_METAL = 150, RND_MAT_GLASS = 150, RND_MAT_GOLD = 50, RND_MAT_PHORON = 50)

// --- Circuit boards ---

/datum/rnd_design/board
	category = "Circuit Boards"
	build_type = RND_BUILD_IMPRINTER
	build_time = 3 SECONDS
	materials = list(RND_MAT_GLASS = 100, RND_MAT_GOLD = 10)

/datum/rnd_design/board/protolathe
	id = "board_protolathe"
	build_path = /obj/item/circuitboard/machine/protolathe

/datum/rnd_design/board/circuit_imprinter
	id = "board_circuit_imprinter"
	build_path = /obj/item/circuitboard/machine/circuit_imprinter

/datum/rnd_design/board/exofab
	id = "board_exofab"
	build_path = /obj/item/circuitboard/machine/mechfab

/datum/rnd_design/board/scanner
	id = "board_scanner"
	build_path = /obj/item/circuitboard/machine/destructive_analyzer

/datum/rnd_design/board/server
	id = "board_server"
	build_path = /obj/item/circuitboard/machine/rdserver
	materials = list(RND_MAT_GLASS = 100, RND_MAT_GOLD = 40)

/datum/rnd_design/board/console
	id = "board_console"
	build_path = /obj/item/circuitboard/computer/rnd_console

/datum/rnd_design/board/pacman
	id = "board_pacman"
	build_path = /obj/item/circuitboard/machine/pacman
	materials = list(RND_MAT_GLASS = 100, RND_MAT_PHORON = 20)

/datum/rnd_design/board/power_monitor
	id = "board_power_monitor"
	build_path = /obj/item/circuitboard/computer/powermonitor

/datum/rnd_design/data_disk
	id = "rnd_data_disk"
	category = "Data"
	build_type = RND_BUILD_PROTOLATHE | RND_BUILD_IMPRINTER
	build_path = /obj/item/disk/rnd_data
	materials = list(RND_MAT_METAL = 30, RND_MAT_GLASS = 10)
	build_time = 2 SECONDS

// --- Tools and engineering ---

/datum/rnd_design/tool
	category = "Tools"
	build_time = 3 SECONDS

/datum/rnd_design/tool/wrench
	id = "wrench"
	build_path = /obj/item/tool/wrench
	materials = list(RND_MAT_METAL = 150)

/datum/rnd_design/tool/screwdriver
	id = "screwdriver"
	build_path = /obj/item/tool/screwdriver
	materials = list(RND_MAT_METAL = 75)

/datum/rnd_design/tool/crowbar
	id = "crowbar"
	build_path = /obj/item/tool/crowbar
	materials = list(RND_MAT_METAL = 50)

/datum/rnd_design/tool/wirecutters
	id = "wirecutters"
	build_path = /obj/item/tool/wirecutters
	materials = list(RND_MAT_METAL = 80)

/datum/rnd_design/tool/welder
	id = "welder"
	build_path = /obj/item/tool/weldingtool
	materials = list(RND_MAT_METAL = 70, RND_MAT_GLASS = 20)

/datum/rnd_design/tool/welder_large
	id = "welder_large"
	build_path = /obj/item/tool/weldingtool/largetank
	materials = list(RND_MAT_METAL = 150, RND_MAT_GLASS = 60)

/datum/rnd_design/tool/welder_huge
	id = "welder_huge"
	build_path = /obj/item/tool/weldingtool/hugetank
	materials = list(RND_MAT_METAL = 250, RND_MAT_GLASS = 100)

/datum/rnd_design/tool/welder_experimental
	id = "welder_experimental"
	build_path = /obj/item/tool/weldingtool/experimental
	materials = list(RND_MAT_METAL = 300, RND_MAT_GLASS = 100, RND_MAT_PHORON = 100, RND_MAT_URANIUM = 50)

/datum/rnd_design/tool/plasma_cutter
	id = "plasma_cutter"
	build_path = /obj/item/tool/pickaxe/plasmacutter
	materials = list(RND_MAT_METAL = 500, RND_MAT_PHORON = 200, RND_MAT_GOLD = 50)
	build_time = 10 SECONDS

/datum/rnd_design/tool/utility_belt
	id = "utility_belt"
	build_path = /obj/item/storage/belt/utility
	materials = list(RND_MAT_PLASTIC = 100)

/datum/rnd_design/tool/welding_goggles
	id = "welding_goggles"
	build_path = /obj/item/clothing/glasses/welding
	materials = list(RND_MAT_METAL = 50, RND_MAT_GLASS = 50)

/datum/rnd_design/tool/meson_goggles
	id = "meson_goggles"
	build_path = /obj/item/clothing/glasses/meson
	materials = list(RND_MAT_METAL = 50, RND_MAT_GLASS = 100)

/datum/rnd_design/tool/gas_analyzer
	id = "gas_analyzer"
	build_path = /obj/item/tool/analyzer
	materials = list(RND_MAT_METAL = 30, RND_MAT_GLASS = 20)

// --- Power ---

/datum/rnd_design/power
	category = "Power"
	build_time = 4 SECONDS

/datum/rnd_design/power/cell_high
	id = "cell_high"
	build_path = /obj/item/cell/high
	materials = list(RND_MAT_METAL = 70, RND_MAT_GLASS = 60)

/datum/rnd_design/power/cell_super
	id = "cell_super"
	build_path = /obj/item/cell/super
	materials = list(RND_MAT_METAL = 70, RND_MAT_GLASS = 70, RND_MAT_SILVER = 40)

/datum/rnd_design/power/cell_hyper
	id = "cell_hyper"
	build_path = /obj/item/cell/hyper
	materials = list(RND_MAT_METAL = 80, RND_MAT_GLASS = 80, RND_MAT_GOLD = 50, RND_MAT_PHORON = 50)

/datum/rnd_design/power/cell_nuclear
	id = "cell_nuclear"
	build_path = /obj/item/cell/nuclear
	materials = list(RND_MAT_METAL = 200, RND_MAT_PLASTEEL = 200, RND_MAT_GOLD = 100, RND_MAT_URANIUM = 500)
	build_time = 10 SECONDS

/datum/rnd_design/power/handheld_charger
	id = "handheld_charger"
	build_path = /obj/item/tool/handheld_charger
	materials = list(RND_MAT_METAL = 150, RND_MAT_GLASS = 50)

// --- Medical and biotech ---

/datum/rnd_design/medical
	category = "Medical"
	build_time = 4 SECONDS

/datum/rnd_design/medical/health_analyzer
	id = "health_analyzer"
	build_path = /obj/item/healthanalyzer
	materials = list(RND_MAT_METAL = 50, RND_MAT_GLASS = 20)

/datum/rnd_design/medical/health_hud
	id = "health_hud"
	build_path = /obj/item/clothing/glasses/hud/health
	materials = list(RND_MAT_METAL = 50, RND_MAT_GLASS = 50)

/datum/rnd_design/medical/large_beaker
	id = "large_beaker"
	build_path = /obj/item/reagent_containers/glass/beaker/large
	materials = list(RND_MAT_GLASS = 50)
	build_time = 2 SECONDS

/datum/rnd_design/medical/bluespace_beaker
	id = "bluespace_beaker"
	build_path = /obj/item/reagent_containers/glass/beaker/bluespace
	materials = list(RND_MAT_GLASS = 150, RND_MAT_PHORON = 100, RND_MAT_DIAMOND = 20)

/datum/rnd_design/medical/defibrillator
	id = "defibrillator"
	build_path = /obj/item/defibrillator
	materials = list(RND_MAT_METAL = 300, RND_MAT_GLASS = 100, RND_MAT_SILVER = 50)
	build_time = 8 SECONDS

/datum/rnd_design/medical/advanced_hypospray
	id = "advanced_hypospray"
	build_path = /obj/item/reagent_containers/hypospray/advanced
	materials = list(RND_MAT_METAL = 150, RND_MAT_GLASS = 100, RND_MAT_PLASTIC = 50)

// --- Xenobiology ---

/datum/rnd_design/xeno
	category = "Xenobiology"
	build_time = 6 SECONDS

/datum/rnd_design/xeno/translator
	id = "xeno_translator"
	build_path = /obj/item/tool/research/xeno_analyzer
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 50, RND_MAT_SILVER = 30)

/datum/rnd_design/xeno/excavation_tool
	id = "excavation_tool"
	build_path = /obj/item/tool/research/excavation_tool
	materials = list(RND_MAT_METAL = 150, RND_MAT_GLASS = 50)

/datum/rnd_design/xeno/blood_implant
	id = "implant_blood"
	build_path = /obj/item/implanter/chem/blood
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 100, RND_MAT_GOLD = 50, RND_MAT_PHORON = 50)
	build_time = 15 SECONDS

/datum/rnd_design/xeno/blade_implant
	id = "implant_blade"
	build_path = /obj/item/implanter/blade
	materials = list(RND_MAT_METAL = 300, RND_MAT_PLASTEEL = 200, RND_MAT_DIAMOND = 30)
	build_time = 20 SECONDS

// --- Optics ---

/datum/rnd_design/optics
	category = "Optics"
	build_time = 6 SECONDS

/datum/rnd_design/optics/night_vision
	id = "night_vision"
	build_path = /obj/item/clothing/glasses/night
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 150, RND_MAT_URANIUM = 50)

/datum/rnd_design/optics/thermal
	id = "thermal_goggles"
	build_path = /obj/item/clothing/glasses/thermal
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 150, RND_MAT_DIAMOND = 30, RND_MAT_PHORON = 100)
	build_time = 12 SECONDS

// --- Weapons ---

/datum/rnd_design/weapon
	category = "Weapons"
	build_time = 10 SECONDS

/datum/rnd_design/weapon/lasrifle_cell
	id = "lasrifle_cell"
	build_path = /obj/item/cell/lasgun/lasrifle
	materials = list(RND_MAT_METAL = 100, RND_MAT_GLASS = 50, RND_MAT_SILVER = 20)
	build_time = 4 SECONDS

/datum/rnd_design/weapon/shoulder_mount
	id = "shoulder_mount"
	build_path = /obj/item/attachable/shoulder_mount
	materials = list(RND_MAT_METAL = 300, RND_MAT_PLASTEEL = 100, RND_MAT_GOLD = 30)

/datum/rnd_design/weapon/lasrifle
	id = "lasrifle"
	build_path = /obj/item/weapon/gun/energy/lasgun/lasrifle
	materials = list(RND_MAT_METAL = 500, RND_MAT_PLASTEEL = 200, RND_MAT_GLASS = 100, RND_MAT_URANIUM = 50)
	build_time = 20 SECONDS

// --- Exosuit parts (modular mechs; left out if they don't exist) ---

/datum/rnd_design/mech
	category = "Exosuit Parts"
	build_type = RND_BUILD_MECHFAB
	optional = TRUE
	build_time = 20 SECONDS

/datum/rnd_design/mech/powerloader_chassis
	id = "mech_powerloader_chassis"
	build_path = "/obj/item/mech_part/chassis/powerloader"
	materials = list(RND_MAT_METAL = 1000, RND_MAT_GLASS = 200)

/datum/rnd_design/mech/powerloader_arms
	id = "mech_powerloader_arms"
	build_path = "/obj/item/mech_part/arms/powerloader"
	materials = list(RND_MAT_METAL = 600)

/datum/rnd_design/mech/powerloader_legs
	id = "mech_powerloader_legs"
	build_path = "/obj/item/mech_part/legs/powerloader"
	materials = list(RND_MAT_METAL = 600)

/datum/rnd_design/mech/powerloader_sensors
	id = "mech_powerloader_sensors"
	build_path = "/obj/item/mech_part/sensors/powerloader"
	materials = list(RND_MAT_METAL = 200, RND_MAT_GLASS = 200)

/datum/rnd_design/mech/wiring_harness
	id = "mech_wiring_harness"
	build_path = "/obj/item/mech_wiring_harness"
	materials = list(RND_MAT_METAL = 200)

/datum/rnd_design/mech/light_chassis
	id = "mech_light_chassis"
	build_path = "/obj/item/mech_part/chassis/light"
	materials = list(RND_MAT_METAL = 1200, RND_MAT_GLASS = 300)

/datum/rnd_design/mech/pod_chassis
	id = "mech_pod_chassis"
	build_path = "/obj/item/mech_part/chassis/pod"
	materials = list(RND_MAT_METAL = 1200, RND_MAT_GLASS = 400)

/datum/rnd_design/mech/light_arms
	id = "mech_light_arms"
	build_path = "/obj/item/mech_part/arms/light"
	materials = list(RND_MAT_METAL = 700)

/datum/rnd_design/mech/light_legs
	id = "mech_light_legs"
	build_path = "/obj/item/mech_part/legs/light"
	materials = list(RND_MAT_METAL = 700)

/datum/rnd_design/mech/light_sensors
	id = "mech_light_sensors"
	build_path = "/obj/item/mech_part/sensors/light"
	materials = list(RND_MAT_METAL = 200, RND_MAT_GLASS = 300, RND_MAT_SILVER = 50)

/datum/rnd_design/mech/combat_chassis
	id = "mech_combat_chassis"
	build_path = "/obj/item/mech_part/chassis/combat"
	materials = list(RND_MAT_METAL = 1500, RND_MAT_PLASTEEL = 600, RND_MAT_GLASS = 300)
	build_time = 30 SECONDS

/datum/rnd_design/mech/combat_arms
	id = "mech_combat_arms"
	build_path = "/obj/item/mech_part/arms/combat"
	materials = list(RND_MAT_METAL = 800, RND_MAT_PLASTEEL = 300)

/datum/rnd_design/mech/combat_legs
	id = "mech_combat_legs"
	build_path = "/obj/item/mech_part/legs/combat"
	materials = list(RND_MAT_METAL = 800, RND_MAT_PLASTEEL = 300)

/datum/rnd_design/mech/combat_sensors
	id = "mech_combat_sensors"
	build_path = "/obj/item/mech_part/sensors/combat"
	materials = list(RND_MAT_METAL = 300, RND_MAT_GLASS = 300, RND_MAT_GOLD = 50)

/datum/rnd_design/mech/heavy_chassis
	id = "mech_heavy_chassis"
	build_path = "/obj/item/mech_part/chassis/heavy"
	materials = list(RND_MAT_METAL = 2000, RND_MAT_PLASTEEL = 1000, RND_MAT_URANIUM = 200)
	build_time = 40 SECONDS

/datum/rnd_design/mech/heavy_arms
	id = "mech_heavy_arms"
	build_path = "/obj/item/mech_part/arms/heavy"
	materials = list(RND_MAT_METAL = 1000, RND_MAT_PLASTEEL = 500)

/datum/rnd_design/mech/heavy_legs
	id = "mech_heavy_legs"
	build_path = "/obj/item/mech_part/legs/heavy"
	materials = list(RND_MAT_METAL = 1000, RND_MAT_PLASTEEL = 500)

/datum/rnd_design/mech/heavy_sensors
	id = "mech_heavy_sensors"
	build_path = "/obj/item/mech_part/sensors/heavy"
	materials = list(RND_MAT_METAL = 400, RND_MAT_GLASS = 300, RND_MAT_GOLD = 80)

// --- Prototypes (hidden techs) ---

/datum/rnd_design/prototype
	category = "Prototypes"
	build_time = 30 SECONDS

/datum/rnd_design/prototype/plasma_rifle
	id = "plasma_rifle"
	build_path = /obj/item/weapon/gun/energy/lasgun/lasrifle/plasma/rifle/standard
	materials = list(RND_MAT_METAL = 800, RND_MAT_PLASTEEL = 400, RND_MAT_PHORON = 400, RND_MAT_DIAMOND = 50)

/datum/rnd_design/prototype/plasma_smg
	id = "plasma_smg"
	build_path = /obj/item/weapon/gun/energy/lasgun/lasrifle/plasma/smg/standard
	materials = list(RND_MAT_METAL = 600, RND_MAT_PLASTEEL = 300, RND_MAT_PHORON = 300)

/datum/rnd_design/prototype/volkite_caliver
	id = "volkite_caliver"
	build_path = /obj/item/weapon/gun/energy/lasgun/lasrifle/volkite/caliver/standard
	materials = list(RND_MAT_METAL = 800, RND_MAT_PLASTEEL = 400, RND_MAT_GOLD = 150, RND_MAT_URANIUM = 150)

/datum/rnd_design/prototype/volkite_charger
	id = "volkite_charger"
	build_path = /obj/item/weapon/gun/energy/lasgun/lasrifle/volkite/charger
	materials = list(RND_MAT_METAL = 500, RND_MAT_PLASTEEL = 200, RND_MAT_GOLD = 100, RND_MAT_URANIUM = 100)

/datum/rnd_design/prototype/tesla_rifle
	id = "tesla_rifle"
	build_path = /obj/item/weapon/gun/energy/lasgun/lasrifle/tesla
	materials = list(RND_MAT_METAL = 700, RND_MAT_PLASTEEL = 300, RND_MAT_SILVER = 200, RND_MAT_GOLD = 100)

/datum/rnd_design/prototype/eshield_module
	id = "eshield_module"
	build_path = /obj/item/armor_module/module/eshield
	materials = list(RND_MAT_METAL = 400, RND_MAT_GLASS = 200, RND_MAT_PHORON = 200, RND_MAT_DIAMOND = 30)

/datum/rnd_design/prototype/eshield_module_overclocked
	id = "eshield_module_overclocked"
	build_path = /obj/item/armor_module/module/eshield/overclocked
	materials = list(RND_MAT_METAL = 500, RND_MAT_GLASS = 300, RND_MAT_PHORON = 300, RND_MAT_DIAMOND = 60)

/datum/rnd_design/prototype/jetpack
	id = "jetpack"
	build_path = /obj/item/jetpack_marine
	materials = list(RND_MAT_METAL = 600, RND_MAT_PLASTEEL = 300, RND_MAT_PHORON = 200)

/datum/rnd_design/prototype/jetpack_heavy
	id = "jetpack_heavy"
	build_path = /obj/item/jetpack_marine/heavy
	materials = list(RND_MAT_METAL = 900, RND_MAT_PLASTEEL = 500, RND_MAT_PHORON = 300)

/datum/rnd_design/prototype/cloak_implant
	id = "implant_cloak"
	build_path = /obj/item/implanter/cloak
	materials = list(RND_MAT_METAL = 200, RND_MAT_GLASS = 200, RND_MAT_PHORON = 200, RND_MAT_DIAMOND = 50, RND_MAT_URANIUM = 100)

/datum/rnd_design/prototype/mirage_module
	id = "mirage_module"
	build_path = /obj/item/armor_module/module/mirage
	materials = list(RND_MAT_METAL = 400, RND_MAT_GLASS = 300, RND_MAT_SILVER = 150, RND_MAT_DIAMOND = 40)

/datum/rnd_design/prototype/resin_jelly
	id = "resin_jelly"
	build_path = /obj/item/resin_jelly
	materials = list(RND_MAT_PLASTIC = 100, RND_MAT_PHORON = 50)
	build_time = 10 SECONDS

/datum/rnd_design/prototype/autodoc_module
	id = "autodoc_module"
	build_path = /obj/item/armor_module/module/valkyrie_autodoc
	materials = list(RND_MAT_METAL = 400, RND_MAT_GLASS = 200, RND_MAT_SILVER = 150, RND_MAT_GOLD = 100)
