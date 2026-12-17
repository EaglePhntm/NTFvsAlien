/*
 * R&D data disks, the circuit boards that build the R&D machines, and supply packs for them.
 */

/obj/item/disk/rnd_data
	name = "R&D data disk"
	desc = "Holds a copy of a research network's knowledge. Use it in an R&D server's disk slot."
	icon_state = "datadisk2"
	w_class = WEIGHT_CLASS_TINY
	/// Node id -> TRUE.
	var/list/stored_nodes = list()
	/// Design id -> TRUE.
	var/list/stored_designs = list()
	/// Hidden tech id -> TRUE, for hidden techs revealed but not researched.
	var/list/stored_revealed = list()
	var/source_faction

/obj/item/disk/rnd_data/examine(mob/user)
	. = ..()
	if(!length(stored_nodes) && !length(stored_designs))
		. += span_notice("It's blank.")
		return
	. += span_notice("It holds [length(stored_nodes)] research node\s and [length(stored_designs)] design\s[source_faction ? ", copied from [source_faction]" : ""].")

// Machine boards. The R&D ones used to build decorative props or nothing.

/obj/item/circuitboard/machine/protolathe
	build_path = /obj/machinery/rnd/production/protolathe

/obj/item/circuitboard/machine/circuit_imprinter
	build_path = /obj/machinery/rnd/production/circuit_imprinter

/obj/item/circuitboard/machine/mechfab
	build_path = /obj/machinery/rnd/production/exofab

/obj/item/circuitboard/machine/destructive_analyzer
	name = "Circuit board (Research Scanner)"
	build_path = /obj/machinery/rnd/scanner

/obj/item/circuitboard/machine/rdserver
	build_path = /obj/machinery/rnd/server

/obj/item/circuitboard/computer/rnd_console
	name = "Circuit board (R&D Console)"
	build_path = /obj/machinery/computer/rnd_console

// Supply packs. The machines come unbolted; bolting one down claims it for your faction.

/datum/supply_packs/operations/rnd_server
	name = "R&D server"
	contains = list(/obj/machinery/rnd/server/packed)
	containertype = null
	cost = 300

/datum/supply_packs/operations/rnd_console
	name = "R&D console"
	contains = list(/obj/machinery/computer/rnd_console/packed)
	containertype = null
	cost = 150

/datum/supply_packs/operations/rnd_protolathe
	name = "Protolathe"
	contains = list(/obj/machinery/rnd/production/protolathe/packed)
	containertype = null
	cost = 200

/datum/supply_packs/operations/rnd_circuit_imprinter
	name = "Circuit imprinter"
	contains = list(/obj/machinery/rnd/production/circuit_imprinter/packed)
	containertype = null
	cost = 150

/datum/supply_packs/operations/rnd_exofab
	name = "Exosuit fabricator"
	contains = list(/obj/machinery/rnd/production/exofab/packed)
	containertype = null
	cost = 250

/datum/supply_packs/operations/rnd_scanner
	name = "Research scanner"
	contains = list(/obj/machinery/rnd/scanner/packed)
	containertype = null
	cost = 150

/datum/supply_packs/operations/rnd_data_disks
	name = "R&D data disks (3)"
	contains = list(/obj/item/disk/rnd_data, /obj/item/disk/rnd_data, /obj/item/disk/rnd_data)
	cost = 20
