// Gear for the adult Emergency Response Pranksters event.

/obj/item/clothing/head/tgmcberet/red2/erp
	name = "\improper ERP Red Beret"
	desc = "An ERP-approved improved design of the red beret, how this small piece of cloth has such good padding is a closely guarded ERP-secret."

/obj/item/clothing/head/tgmcberet/red2/erp/masterprankster
	desc = "An ERP-approved improved design of the red beret, how this small piece of cloth has such good padding is a closely guarded ERP-secret. This one is held by Master Pranksters only!"
	icon_state = "beretred"

/obj/item/clothing/under/rank/clown/erp
	name = "reinforced clown suit"
	desc = "<b><i>'HONK!'</i></b>"
	has_sensor = 2
	siemens_coefficient = 0.9
	attachments_allowed = list(/obj/item/armor_module/storage/uniform/webbing/erp)
	starting_attachments = list(/obj/item/armor_module/storage/uniform/webbing/erp)

/obj/item/clothing/suit/modular/rownin/erp
	name = "\improper ERP rownin Skeleton"
	desc = "A modified version of the Rowning Skeleton that offers much better, more entertaining and prank-inducing, design. Oh, also improved armor, but that part isn't as important. Alt-Click to remove attached items. Use it to toggle the built-in flashlight."
	soft_armor = MARINE_ARMOR_MEDIUM
	slowdown = SLOWDOWN_ARMOR_MEDIUM

	allowed_uniform_type = /obj/item/clothing/under/rank/clown/erp

/obj/item/armor_module/storage/uniform/webbing/erp
	storage_type = /datum/storage/internal/vest

/obj/item/clothing/shoes/clown_shoes/erp
	desc ="The prankster's military-standard-issue clowning shoes. Damn they're huge! And reinforced!"
	name = "reinforced clown shoes"
	armor_protection_flags = FEET
	cold_protection_flags = FEET
	heat_protection_flags = FEET
	inventory_flags = NOQUICKEQUIP|NOSLIPPING
	min_cold_protection_temperature = SHOE_MIN_COLD_PROTECTION_TEMPERATURE
	max_heat_protection_temperature = SHOE_MAX_HEAT_PROTECTION_TEMPERATURE
	siemens_coefficient = 0.7

/obj/item/radio/headset/distress/erp
	name = "prankster headset"
	keyslot = /obj/item/encryptionkey/erp
	frequency = FREQ_PRANKSTERS

/obj/item/encryptionkey/erp
	name = "\improper Pranksters encryption key"
	channels = list(RADIO_CHANNEL_PRANKSTERS = TRUE)
	independent = TRUE

/obj/item/explosive/grenade/creampie
	name = "\improper ERP4 HE Banana Cream Pie grenade"
	desc = "A high explosive munition, hidden in the form of a tasty cream pie!"
	icon = 'icons/obj/items/food/piecake.dmi'
	icon_state = "pie"

/obj/item/weapon/gun/grenade_launcher/multinade_launcher/erp
	name = "\improper PL-70 assault pie launcher"
	icon_state = "t70_erp"
	worn_icon_state = "t70_erp"
	fire_animation = "t70_erp_fire"
	starting_attachment_types = list(/obj/item/attachable/magnetic_harness)
	default_ammo_type = /obj/item/explosive/grenade/creampie
