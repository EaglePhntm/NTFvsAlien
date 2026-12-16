// Experiments: things to scan with the research scanner. See /datum/rnd_experiment.

/datum/rnd_experiment/typed/tools
	id = "scan_tools"
	name = "Tool survey"
	desc = "Scan four different kinds of hand tool."
	required = 4
	point_reward = 300
	target_types = list(/obj/item/tool)
	excluded_types = list(/obj/item/tool/research)

/datum/rnd_experiment/typed/power_cells
	id = "scan_power_cells"
	name = "Cell chemistry"
	desc = "Scan three different kinds of power cell."
	required = 3
	point_reward = 300
	target_types = list(/obj/item/cell)

/datum/rnd_experiment/typed/stock_parts
	id = "scan_stock_parts"
	name = "Component analysis"
	desc = "Scan five different kinds of machine stock part."
	required = 5
	point_reward = 400
	target_types = list(/obj/item/stock_parts)

/datum/rnd_experiment/typed/phoron
	id = "scan_phoron"
	name = "Phoron sampling"
	desc = "Scan a sheet of phoron."
	point_reward = 300
	target_types = list(/obj/item/stack/sheet/mineral/phoron)

/datum/rnd_experiment/typed/weapons
	id = "scan_weapons"
	name = "Ballistics survey"
	desc = "Scan four different kinds of firearm."
	required = 4
	point_reward = 500
	target_types = list(/obj/item/weapon/gun)

/datum/rnd_experiment/typed/implants
	id = "scan_implant"
	name = "Implant teardown"
	desc = "Scan an implanter."
	point_reward = 500
	target_types = list(/obj/item/implanter)

/datum/rnd_experiment/typed/xeno_samples
	id = "scan_xeno_samples"
	name = "Xenomorph tissue samples"
	desc = "Scan three xenomorph research samples."
	required = 3
	unique_types = FALSE
	point_reward = 600
	target_types = list(/obj/item/research_resource/xeno, /obj/item/research_resource/xenofluid)

/datum/rnd_experiment/typed/mech_parts
	id = "scan_mech_parts"
	name = "Exosuit teardown"
	desc = "Scan three different exosuit parts."
	required = 3
	point_reward = 600
	optional = TRUE
	target_types = list("/obj/item/mech_part")

/datum/rnd_experiment/human_body/crew
	id = "scan_humans"
	name = "Human baseline"
	desc = "Scan three different people, alive or dead."
	required = 3
	point_reward = 300

/datum/rnd_experiment/xeno_corpse/any
	id = "scan_xeno_corpse"
	name = "Xenomorph autopsy"
	desc = "Scan two dead xenomorphs."
	required = 2
	point_reward = 600

/datum/rnd_experiment/xeno_corpse/advanced
	id = "scan_xeno_corpse_t2"
	name = "Advanced xenomorph autopsy"
	desc = "Scan a dead xenomorph of tier two or higher."
	min_tier = 2
	point_reward = 1000
