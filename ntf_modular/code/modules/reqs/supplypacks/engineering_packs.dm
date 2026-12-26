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

/datum/supply_packs/engineering/towerboard/cult
	name = "TC-4T Telecommunications Circuit Board (COE)"
	notes = "A modular component commonly used in machines."
	contains = list(/obj/item/circuitboard/machine/telecomms/relay/tower/faction/cult)
	cost = 50
	faction_lock = list(FACTION_CULT)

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

/datum/supply_packs/engineering/pickaxe
	name = "pickaxe"
	notes = "A pickaxe, it digs stuff, what do you expect?"
	contains = list(/obj/item/tool/pickaxe)
	cost = 10

/datum/supply_packs/engineering/pickaxe/drill
	name = "mining drill"
	notes = "A drill used to make tunnels and mine stuff, somehow."
	contains = list(/obj/item/tool/pickaxe/drill)
	cost = 25

/datum/supply_packs/engineering/pickaxe/drill
	name = "sonic jackhammer"
	notes = "A sonic jackhammer for mining."
	contains = list(/obj/item/tool/pickaxe/jackhammer)
	cost = 50

/datum/supply_packs/engineering/pickaxe/drill
	name = "diamond tipped drill"
	notes = "It's like minecraft but better."
	contains = list(/obj/item/tool/pickaxe/diamonddrill)
	cost = 150
