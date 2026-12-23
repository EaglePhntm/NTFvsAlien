// Adult aphrotoxin supply packs.

/datum/supply_packs/medical/aphrotoxin
	name = "Aphrotoxin bottle"
	notes = "Contains 1 bottle of aphrotoxin with 60 units each."
	contains = list(
		/obj/item/reagent_containers/glass/bottle/aphrotoxin
	)
	cost = 50

/datum/supply_packs/explosives/explosives_aphrotoxin
	name = "NT-2 Aphrotoxin gas grenade box"
	notes = "Contains 25 grenades"
	contains = list(
		/obj/item/storage/box/visual/grenade/aphrotoxin,
	)
	cost = 250

/datum/supply_packs/explosives/mortar_ammo_aphro
	name = "T-50S mortar aphrotoxin smoke shell (x2)"
	contains = list(/obj/item/mortal_shell/smoke/aphrotox, /obj/item/mortal_shell/smoke/aphrotox)
	cost = 5

/datum/supply_packs/explosives/mlrs_rockets_aphro
	name = "TA-40L Aphrotoxin MLRS Rocket Pack (x16)"
	contains = list(/obj/item/storage/box/mlrs_rockets/aphro)
	cost = 100

