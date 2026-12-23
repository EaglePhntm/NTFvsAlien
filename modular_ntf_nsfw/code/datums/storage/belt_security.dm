// Restore the adult Quik-Clap grenade to the security belt storage whitelist.

/datum/storage/belt/security/New(atom/parent)
	. = ..()
	set_holdable(
		can_hold_list = list(
			/obj/item/explosive/grenade/flashbang,
			/obj/item/explosive/grenade/chem_grenade/teargas,
			/obj/item/explosive/grenade/bednade,
			/obj/item/cell/lasgun/taser,
			/obj/item/clothing/ears/earmuffs,
			/obj/item/reagent_containers/spray/pepper,
			/obj/item/restraints/handcuffs,
			/obj/item/flash,
			/obj/item/clothing/glasses,
			/obj/item/ammo_magazine/rifle,
			/obj/item/ammo_magazine/pistol,
			/obj/item/ammo_magazine/handful,
			/obj/item/reagent_containers/food/snacks/donut,
			/obj/item/weapon/baton,
			/obj/item/weapon/gun/energy/taser,
			/obj/item/tool/lighter/zippo,
			/obj/item/storage/fancy/cigarettes,
			/obj/item/clothing/glasses/hud/security,
			/obj/item/flashlight,
			/obj/item/radio/headset,
			/obj/item/tool/taperoll/police,
			/obj/item/ammo_magazine/rifle/pepperball,
			/obj/item/ammo_magazine/rifle/pepperball/pepperball_mini,
			/obj/item/weapon/baton/stunprod,
			/obj/item/explosive/grenade/smokebomb/sleep,
			/obj/item/roller/bedroll,
			/obj/item/weapon/telebaton,
			/obj/item/book/manual/marine_law
		),
	)
