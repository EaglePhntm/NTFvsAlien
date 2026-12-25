/datum/supply_packs/operations/xeno_cage
	name = "NTC special containment cage"
	contains = list(/obj/structure/closet/secure_closet/xeno_cage)
	cost = 50

/datum/supply_packs/operations/xeno_cage_grenade
	name = "NTC cage grenade"
	contains = list(/obj/item/explosive/grenade/cagenade)
	cost = 100

/datum/supply_packs/operations/xeno_shackles
	name = "NTC xenomorph supression shackles"
	contains = list(/obj/item/restraints/handcuffs/shackles)
	cost = 300

/datum/supply_packs/operations/droppod/sentry
	name = "sentry drop pod"
	contains = list(/obj/structure/droppod/nonmob/turret_pod)
	containertype = null
	faction_lock = list(FACTION_TERRAGOV)
	cost = 100 //compared to som they need to do labour and wait for the req elevator and shit, while som gets free cope teles.

/datum/supply_packs/operations/droppod/supply
	name = "supply drop pod"
	contains = list(/obj/structure/droppod/nonmob/supply_pod)
	containertype = null
	cost = 50

/datum/supply_packs/operations/fulton_extraction_pack/advanced
	name = "advanced fulton extraction pack"
	contains = list(/obj/item/fulton_extraction_pack/adminbus/advanced)
	cost = 200

/datum/supply_packs/operations/extraction_beacon
	name = "fulton extraction beacon"
	contains = list(/obj/structure/fulton_extraction_point)
	cost = 100

/datum/supply_packs/operations/motion_tracker/advanced/pocket
	name = "AC-2M pocket tactical motion tracker"
	contains = list(/obj/item/attachable/motiondetector/advanced/pocket)
	cost = 300
	faction_lock = null //no lock, its sold.

//factional things down here
/datum/supply_packs/operations/motion_tracker/advanced
	name = "AC-2 tactical motion tracker"
	contains = list(/obj/item/attachable/motiondetector/advanced)
	cost = 500
	faction_lock = list(FACTION_TERRAGOV) //archercorp

/datum/supply_packs/operations/motion_tracker/advanced/covert
	name = "NTAC covert motion tracker"
	contains = list(/obj/item/attachable/motiondetector/advanced/covert)
	cost = 700
	faction_lock = list(FACTION_TERRAGOV)

/datum/supply_packs/operations/motion_tracker/advanced/pocket/covert
	name = "NTACM covert pocket motion tracker"
	contains = list(/obj/item/attachable/motiondetector/advanced/pocket/covert)
	cost = 500
	faction_lock = list(FACTION_TERRAGOV)

/datum/supply_packs/vehicles/heavybike
	name = "AC Heavy Weaponized Motorbike"
	contains = list(/obj/vehicle/ridden/big_bike)
	cost = 500
	containertype = null
	faction_lock = list(FACTION_TERRAGOV)

/datum/supply_packs/vehicles/hoverbike
	name = "SOM Weaponiezed hoverbike"
	contains = list(/obj/vehicle/ridden/hover_bike)
	cost = 500
	containertype = null
	faction_lock = list(FACTION_SOM)

/datum/supply_packs/operations/job_namer
	name = "ID job title change documents."
	contains = list(/obj/item/paper/jobnamer)
	cost = 5

/datum/supply_packs/operations/police
	name = "police equipment"
	contains = list(
		/obj/item/weapon/gun/energy/taser,
		/obj/item/weapon/gun/energy/taser,
		/obj/item/cell/lasgun/taser,
		/obj/item/cell/lasgun/taser,
		/obj/item/storage/box/forensics,
		/obj/item/wanted_tablet,
		/obj/item/tool/taperoll/police,
		/obj/item/evidence_board,
	)
	cost = 100
