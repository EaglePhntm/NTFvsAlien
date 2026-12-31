/datum/supply_packs/engineering/swelding
	name = "Superior welding goggles"
	contains = list(/obj/item/clothing/glasses/welding/superior)
	cost = 500

/datum/supply_packs/engineering/sweldingmod
	name = "Superior welding module"
	contains = list(/obj/item/armor_module/module/welding/superior)
	cost = 400

/datum/supply_packs/engineering/light_replacer
	name = "Light replacer"
	contains = list(/obj/item/lightreplacer)
	cost = 50

/datum/supply_packs/engineering/smes_circuit
	name = "SMES circuitboard"
	notes = "Coils sold separately.  A SMES requires a circuitboard and 1-6 coils."
	contains = list(/obj/item/circuitboard/machine/smes)
	cost = 200

/datum/supply_packs/engineering/smes_coil
	name = "SMES storage coil"
	notes = "Circuitboards sold separately.  A SMES requires a circuitboard and 1-6 coils."
	contains = list(/obj/item/stock_parts/smes_coil)
	cost = 200

/datum/supply_packs/engineering/fusion_fuel_cell
	name = "WL-6 universal fusion fuel cell"
	notes = "A rechargable fuel cell designed to work as a power source for the Cheyenne-Class transport or for Westingland S-52 Reactors."
	contains = list(/obj/item/fuel_cell)
	cost = 50

/datum/supply_packs/engineering/scanningcomponent
	name = "Scanning component"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/stock_parts/scanning_module)
	cost = 50

/datum/supply_packs/engineering/scanningcomponent
	name = "Manipulator component"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/stock_parts/manipulator)
	cost = 50

/datum/supply_packs/engineering/capacitorcomponent
	name = "Capacitor component"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/stock_parts/capacitor)
	cost = 50

/datum/supply_packs/engineering/consolescreencomponent
	name = "Console Screen component"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/stock_parts/console_screen)
	cost = 50

/datum/supply_packs/engineering/microlasercomponent
	name = "Micro Laser component"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/stock_parts/micro_laser)
	cost = 50

/datum/supply_packs/engineering/matterbincomponent
	name = "Matter Bin component"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/stock_parts/matter_bin)
	cost = 50

/datum/supply_packs/engineering/fusion_circuit
	name = "Fusion Engine circuitboard"
	notes = "A circuitboard used to build a fusion reactor."
	contains = list(/obj/item/circuitboard/machine/fusionengine)
	cost = 1200

/datum/supply_packs/engineering/towerboard/ntc
	name = "TC-4T Telecommunications Circuit Board (NTC)"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/circuitboard/machine/telecomms/relay/tower/faction)
	cost = 50
	faction_lock = list(FACTION_TERRAGOV, FACTION_NANOTRASEN)

/datum/supply_packs/engineering/towerboard/som
	name = "TC-4T Telecommunications Circuit Board (SOM)"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/circuitboard/machine/telecomms/relay/tower/faction/som)
	cost = 50
	faction_lock = list(FACTION_SOM)

/datum/supply_packs/engineering/towerboard/icc
	name = "TC-4T Telecommunications Circuit Board (CM/Colony)"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/circuitboard/machine/telecomms/relay/tower/faction/icc)
	cost = 50
	faction_lock = list(FACTION_ICC, FACTION_NEUTRAL)

/datum/supply_packs/engineering/towerboard/clf
	name = "TC-4T Telecommunications Circuit Board (COE)"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/circuitboard/machine/telecomms/relay/tower/faction/clf)
	cost = 50
	faction_lock = list(FACTION_CLF)

/datum/supply_packs/engineering/towerboard/kn
	name = "TC-4T Telecommunications Circuit Board (KN)"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/circuitboard/machine/telecomms/relay/tower/faction/kn)
	cost = 50
	faction_lock = list(FACTION_VSD)

/datum/supply_packs/engineering/floodlight
	name = "floodlight crate (x4)"
	notes = "Four large floodlights, used to illuminate large areas."
	contains = list(/obj/structure/largecrate/supply/floodlights)
	cost = 100

/datum/supply_packs/engineering/crate_rack
	name = "Crate Rack"
	notes = "Holds four crates. Mind how you roll it."
	contains = list(/obj/structure/crate_rack)
	cost = 5
	containertype = null

/datum/supply_packs/engineering/nuclear_cell
	name = "Nuclear power cell"
	notes = "A large, high-capacity cell that recharges itself."
	contains = list(/obj/item/cell/nuclear)
	cost = 1500

/*
 * Materials. Priced at about twice what the same amount of refined ore sells for, so mining them
 * (see code/modules/geo_survey/ore_refinery.dm) is always the better deal.
 * Metal, glass, plasteel, plastic, phoron and larger amounts of uranium have packs of their own.
 */
/datum/supply_packs/engineering/material
	notes = "Imported at a steep markup. Mining and refining your own is far cheaper."

/datum/supply_packs/engineering/material/iron
	name = "20 iron sheets"
	contains = list(/obj/item/stack/sheet/mineral/iron/cargo_stack)
	cost = 250

/datum/supply_packs/engineering/material/silver
	name = "10 silver ingots"
	contains = list(/obj/item/stack/sheet/mineral/silver/cargo_stack)
	cost = 250

/datum/supply_packs/engineering/material/gold
	name = "10 gold ingots"
	contains = list(/obj/item/stack/sheet/mineral/gold/cargo_stack)
	cost = 400

/datum/supply_packs/engineering/material/uranium
	name = "10 uranium rods"
	contains = list(/obj/item/stack/sheet/mineral/uranium/small_stack)
	cost = 400

/datum/supply_packs/engineering/material/platinum
	name = "10 platinum ingots"
	contains = list(/obj/item/stack/sheet/mineral/platinum/cargo_stack)
	cost = 500

/datum/supply_packs/engineering/material/osmium
	name = "10 osmium ingots"
	contains = list(/obj/item/stack/sheet/mineral/osmium/cargo_stack)
	cost = 500

/datum/supply_packs/engineering/material/mhydrogen
	name = "10 metallic hydrogen ingots"
	contains = list(/obj/item/stack/sheet/mineral/mhydrogen/cargo_stack)
	cost = 650

/datum/supply_packs/engineering/material/diamond
	name = "10 diamonds"
	contains = list(/obj/item/stack/sheet/mineral/diamond/cargo_stack)
	cost = 750

/obj/item/stack/sheet/mineral/iron/cargo_stack
	amount = 20
	merge_type = /obj/item/stack/sheet/mineral/iron

/obj/item/stack/sheet/mineral/silver/cargo_stack
	amount = 10
	merge_type = /obj/item/stack/sheet/mineral/silver

/obj/item/stack/sheet/mineral/gold/cargo_stack
	amount = 10
	merge_type = /obj/item/stack/sheet/mineral/gold

/obj/item/stack/sheet/mineral/platinum/cargo_stack
	amount = 10
	merge_type = /obj/item/stack/sheet/mineral/platinum

/obj/item/stack/sheet/mineral/osmium/cargo_stack
	amount = 10
	merge_type = /obj/item/stack/sheet/mineral/osmium

/obj/item/stack/sheet/mineral/mhydrogen/cargo_stack
	amount = 10
	merge_type = /obj/item/stack/sheet/mineral/mhydrogen

/obj/item/stack/sheet/mineral/diamond/cargo_stack
	amount = 10
	merge_type = /obj/item/stack/sheet/mineral/diamond
