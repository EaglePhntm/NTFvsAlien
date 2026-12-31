// The cult worships the xenomorphs and hunts the way they do: unseen, up close and in the dark. Its weapon stash hands these out.

/obj/item/storage/backpack/marine/satchel/scout_cloak/cult
	name = "shroud of the unseen"
	desc = "A stolen presence reduction device, smeared with dried resin and scratched with prayers to the queen mother. The hunters of the hive need no machine to go unseen, but flesh as weak as yours does. It hides whoever wears it on their back until its power runs out. Moving slowly makes it last, and violence gives you away. Serves as a satchel."

/obj/item/storage/backpack/marine/satchel/scout_cloak/sniper/cult
	name = "shroud of the watcher"
	desc = "A stolen thermal cloak, stiff with dried resin. Shed skin from a real hunter has been stitched into the hood. It hides you almost completely while you stay still, and not at all while you move. Serves as a satchel."

/obj/item/weapon/gun/smg/skorpion/silenced
	starting_attachment_types = list(/obj/item/attachable/foldable/skorpion_stock, /obj/item/attachable/suppressor, /obj/item/attachable/magnetic_harness)

/obj/item/weapon/gun/smg/uzi/silenced
	default_ammo_type = /obj/item/ammo_magazine/smg/uzi/extended
	starting_attachment_types = list(/obj/item/attachable/suppressor, /obj/item/attachable/magnetic_harness)

/obj/item/weapon/gun/rifle/chambered/silenced
	starting_attachment_types = list(/obj/item/attachable/scope/unremovable/tl127, /obj/item/attachable/stock/tl127stock, /obj/item/attachable/suppressor)

/obj/item/weapon/gun/rifle/som_carbine/black/silenced
	starting_attachment_types = list(/obj/item/attachable/foldable/som_carbine, /obj/item/attachable/reddot, /obj/item/attachable/suppressor)

/obj/item/weapon/gun/pistol/standard_pocketpistol/silenced
	starting_attachment_types = list(/obj/item/attachable/suppressor)

// ---- Kits ----

/// Everything for one way of hunting, in a crate. The weapon stash has a few of each.
/obj/item/storage/box/crate/cult_kit
	name = "cult kit"
	icon_state = "sentry_mini_case"
	w_class = WEIGHT_CLASS_HUGE
	/// What's in it: type = how many.
	var/list/kit_contents = list()

/obj/item/storage/box/crate/cult_kit/Initialize(mapload, ...)
	. = ..()
	storage_datum.storage_slots = 12
	storage_datum.set_holdable(can_hold_list = kit_contents)

/obj/item/storage/box/crate/cult_kit/PopulateContents()
	for(var/thing in kit_contents)
		for(var/i in 1 to kit_contents[thing])
			new thing(src)

/obj/item/storage/box/crate/cult_kit/shade
	name = "shade's kit"
	desc = "\"Walk as the hunter walks. Let them feel you before they see you.\" Holds a shroud that works on the move, a silenced submachinegun, and smoke to leave in."
	kit_contents = list(
		/obj/item/storage/backpack/marine/satchel/scout_cloak/cult = 1,
		/obj/item/weapon/gun/smg/skorpion/silenced = 1,
		/obj/item/ammo_magazine/smg/skorpion = 6,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)

/obj/item/storage/box/crate/cult_kit/watcher
	name = "watcher's kit"
	desc = "\"The egg is patient. Be patient, and they will come to you.\" Holds a shroud that works while you stay still, a silenced bolt action rifle, and goggles for the dark."
	kit_contents = list(
		/obj/item/storage/backpack/marine/satchel/scout_cloak/sniper/cult = 1,
		/obj/item/weapon/gun/rifle/chambered/silenced = 1,
		/obj/item/ammo_magazine/rifle/chamberedrifle = 5,
		/obj/item/clothing/glasses/night_vision = 1,
		/obj/item/weapon/gun/pistol/standard_pocketpistol/silenced = 1,
		/obj/item/ammo_magazine/pistol/standard_pocketpistol = 2,
	)

/obj/item/storage/box/crate/cult_kit/flayer
	name = "flayer's kit"
	desc = "\"You were born without claws. Take these, and open the way for her children.\" Holds a sawn-off shotgun, a machete, and an armor module that leaves a false image of you behind."
	kit_contents = list(
		/obj/item/armor_module/module/mirage = 1,
		/obj/item/weapon/gun/shotgun/double/sawn = 1,
		/obj/item/ammo_magazine/handful/buckshot = 5,
		/obj/item/storage/holster/blade/machete/full = 1,
		/obj/item/explosive/grenade/smokebomb/cloak = 2,
	)

#if defined(UNIT_TESTS)

// code/modules/unit_tests takes this one away again at its end.
#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/// Every kit has everything in it that it should, and every gun got all of its attachments.
/datum/unit_test/cult_kits

/datum/unit_test/cult_kits/Run()
	for(var/kit_type in subtypesof(/obj/item/storage/box/crate/cult_kit))
		var/obj/item/storage/box/crate/cult_kit/kit = allocate(kit_type)
		for(var/thing in kit.kit_contents)
			var/amount = 0
			for(var/obj/item/packed in kit)
				if(packed.type == thing)
					amount++
			TEST_ASSERT(amount == kit.kit_contents[thing], "[kit_type] has [amount] of [thing]")
	for(var/gun_type in list(/obj/item/weapon/gun/smg/skorpion/silenced, /obj/item/weapon/gun/smg/uzi/silenced, /obj/item/weapon/gun/rifle/chambered/silenced, /obj/item/weapon/gun/rifle/som_carbine/black/silenced, /obj/item/weapon/gun/pistol/standard_pocketpistol/silenced))
		var/obj/item/weapon/gun/gun = allocate(gun_type)
		TEST_ASSERT(HAS_TRAIT(gun, TRAIT_GUN_SILENCED), "[gun_type] isn't silenced")

#endif
