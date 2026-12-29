/// Starting money from the smuggler's last deal.
#define SMUGGLER_SEED_MONEY 1500

/datum/antagonist/colony/gun_smuggler
	name = "Gun Smuggler"
	description = "Call in a stash of guns with a small radio, buy them with money and sell them on at your own price."
	show_in_antagpanel = TRUE
	who_can = "Colonists only, except marshals"
	suspect_name = "Unidentified Gun Smuggler"
	crime = "Arms trafficking"
	crime_details = "Militia rifles with filed-off serial numbers keep turning up in the colony. Somebody here brings them in."
	gear = list(
		/obj/item/stash_radio = 1,
		/obj/item/clothing/mask/balaclava = 1,
		/obj/item/clothing/gloves/black = 1,
		/obj/item/storage/backpack/satchel/norm = 1,
	)

/datum/antagonist/colony/gun_smuggler/can_be_picked(mob/living/carbon/human/candidate)
	return ..() && istype(candidate.job, /datum/job/survivor)

/datum/antagonist/colony/gun_smuggler/New()
	. = ..()
	briefing = list(
		"You bring guns into the colony. The police have found a few in crime scenes and on terrorists, but don't know who sells them.",
		"Use your shortwave radio somewhere quiet to call in your gun stash, and again next to the stash to pack it up.",
		"The stash takes money from your bank account, which is on your ID. Your last deal left you [SMUGGLER_SEED_MONEY]c. What you charge your customers is up to you.",
		"The serial numbers on your guns are filed off. Guns from requisitions have one, and the marshals hear who buys them, so yours are worth more.",
	)

/datum/antagonist/colony/gun_smuggler/give_gear()
	. = ..()
	if(ishuman(owner.current))
		deposit_to_account(get_or_create_account(owner.current), SMUGGLER_SEED_MONEY, "Private sender", "Birthday present")

/datum/antagonist/colony/gun_smuggler/make_objectives()
	add_objective(/datum/objective/colony/arm_people)
	add_objective(/datum/objective/colony/survive)

/datum/objective/colony/arm_people
	name = "arm people"
	target_amount = 4
	/// Who has already had one of these guns, as minds.
	var/list/customers = list()

/datum/objective/colony/arm_people/New(text)
	explanation_text = "Get guns from your stash into the hands of [target_amount] other people."
	return ..()

/// Looks like a pocket radio. In the smuggler's hand it brings the stash.
/obj/item/stash_radio
	name = "shortwave radio"
	desc = "A small battered radio that gets nothing but static."
	icon = 'icons/obj/items/radio.dmi'
	icon_state = "walkietalkie"
	w_class = WEIGHT_CLASS_SMALL
	/// The stash it called in.
	var/obj/machinery/vending/black_market/gun_stash/stash
	/// How much was left of each thing in the last stash.
	var/list/leftover_stock

/obj/item/stash_radio/Destroy()
	if(stash)
		stash.remote = null
		stash = null
	return ..()

/obj/item/stash_radio/examine(mob/user)
	. = ..()
	if(user.mind?.has_antag_datum(/datum/antagonist/colony/gun_smuggler))
		. += span_notice("Use it in your hand to call in your stash in front of you, or next to the stash to pack it up.")

/obj/item/stash_radio/attack_self(mob/user)
	. = ..()
	if(!user.mind?.has_antag_datum(/datum/antagonist/colony/gun_smuggler))
		playsound(src, 'sound/effects/radiostatic.ogg', 20, TRUE)
		to_chat(user, span_notice("Nothing but static."))
		return
	if(stash)
		if(!user.Adjacent(stash))
			balloon_alert(user, "stash is in [get_area_name(stash, TRUE)]")
			return
		balloon_alert(user, "packing up...")
		if(do_after(user, 4 SECONDS, NONE, stash, BUSY_ICON_BUILD) && stash && user.is_holding(src))
			stash.pack_up()
		return
	var/turf/spot = get_step(user, user.dir)
	if(!is_stash_turf(spot))
		balloon_alert(user, "no room in front!")
		return
	balloon_alert(user, "calling it in...")
	if(!do_after(user, 6 SECONDS, NONE, spot, BUSY_ICON_BUILD) || stash || !user.is_holding(src) || !is_stash_turf(spot))
		return
	stash = new(spot)
	stash.remote = src
	for(var/datum/vending_product/product AS in stash.product_records)
		if(product.product_path in leftover_stock)
			product.amount = leftover_stock[product.product_path]
	playsound(spot, 'sound/effects/thud.ogg', 30, TRUE)
	user.visible_message(span_notice("A crate thumps down in front of [user]."), span_notice("Your stash is here."))

/proc/is_stash_turf(turf/spot)
	if(!isopenturf(spot) || spot.density || isspaceturf(spot))
		return FALSE
	for(var/obj/thing in spot)
		if(thing.density)
			return FALSE
	return TRUE

/// A shop for people the rest of the colony shouldn't know about. Nobody else can open it, pay at it or take it apart.
/obj/machinery/vending/black_market
	name = "suspicious crate"
	desc = "A freight crate with no markings. There is a card reader hidden under the lid."
	icon = 'ntf_modular/icons/obj/antagonists.dmi'
	icon_state = "gun_stash"
	icon_vend = null
	icon_deny = null
	density = TRUE
	anchored = TRUE
	use_power = NO_POWER_USE
	hacking_safety = TRUE
	shut_up = TRUE

/// It has its own battery.
/obj/machinery/vending/black_market/powered(chan)
	return TRUE

/obj/machinery/vending/black_market/proc/is_customer(mob/user)
	return FALSE

/obj/machinery/vending/black_market/attack_hand(mob/living/user)
	if(!is_customer(user))
		to_chat(user, span_notice("It is locked, and there is no obvious way in."))
		return
	return ..()

/obj/machinery/vending/black_market/ui_status(mob/user, datum/ui_state/state)
	return is_customer(user) ? ..() : UI_CLOSE

/obj/machinery/vending/black_market/attackby(obj/item/I, mob/user, params)
	if(isscrewdriver(I) || ((istype(I, /obj/item/card) || istype(I, /obj/item/spacecash)) && !is_customer(user)))
		balloon_alert(user, "sealed shut!")
		return TRUE
	return ..()

/// The smuggler's stock: old militia guns, and a few military ones at a price.
/obj/machinery/vending/black_market/gun_stash
	resistance_flags = XENO_DAMAGEABLE
	max_integrity = 200
	/// The radio that called it in.
	var/obj/item/stash_radio/remote
	products = list(
		"Militia" = list(
			/obj/item/weapon/gun/pistol/holdout = 5,
			/obj/item/weapon/gun/revolver/small = 5,
			/obj/item/weapon/gun/pistol/m1911 = 5,
			/obj/item/weapon/gun/shotgun/double/sawn = 4,
			/obj/item/weapon/gun/shotgun/pump/bolt = 4,
			/obj/item/weapon/gun/shotgun/pump/lever = 3,
			/obj/item/weapon/gun/smg/skorpion = 3,
			/obj/item/weapon/gun/smg/uzi = 3,
			/obj/item/weapon/gun/smg/ppsh = 2,
			/obj/item/weapon/gun/rifle/mpi_km = 10,
		),
		"Military" = list(
			/obj/item/weapon/gun/pistol/vp70 = 5,
			/obj/item/weapon/gun/smg/m25 = 5,
			/obj/item/weapon/gun/shotgun/combat = 3,
			/obj/item/weapon/gun/rifle/m16 = 5,
			/obj/item/weapon/gun/rifle/m41a = 3,
			/obj/item/weapon/gun/rifle/valerian = 2,
		),
		"Gear" = list(
			/obj/item/clothing/suit/armor/bulletproof = 15,
			/obj/item/clothing/head/helmet/marine/stolen = 15,
			/obj/item/clothing/suit/modular/xenonauten/ablative/vest = 3,
			/obj/item/clothing/suit/modular/xenonauten/ablative/bikini = 3,
			/obj/item/clothing/suit/modular/xenonauten/bulletresistant/vest = 3,
			/obj/item/clothing/suit/modular/xenonauten/bulletresistant/bikini = 3,
			/obj/item/explosive/grenade/flashbang = 10,
			/obj/item/explosive/grenade/incendiary/molotov = 50,
		),
		"Ammunition" = list(
			/obj/item/ammo_magazine/pistol/holdout = 50,
			/obj/item/ammo_magazine/revolver/small = 30,
			/obj/item/ammo_magazine/pistol/m1911 = 50,
			/obj/item/ammo_magazine/handful/buckshot = 50,
			/obj/item/ammo_magazine/packet/pwarsaw = 15,
			/obj/item/ammo_magazine/packet/magnum = 15,
			/obj/item/ammo_magazine/smg/skorpion = 30,
			/obj/item/ammo_magazine/smg/uzi = 50,
			/obj/item/ammo_magazine/smg/ppsh = 40,
			/obj/item/ammo_magazine/smg/ppsh/extended = 10,
			/obj/item/ammo_magazine/rifle/mpi_km = 50,
			/obj/item/ammo_magazine/pistol/vp70 = 50,
			/obj/item/ammo_magazine/smg/m25 = 50,
			/obj/item/ammo_magazine/rifle/m16 = 50,
			/obj/item/ammo_magazine/rifle/m41a = 50,
			/obj/item/ammo_magazine/rifle/valerian = 30,
		),
		"Attachments" = list(
			/obj/item/attachable/angledgrip = 30,
			/obj/item/attachable/reddot = 30,
			/obj/item/attachable/compensator = 20,
			/obj/item/attachable/extended_barrel = 30,
			/obj/item/attachable/verticalgrip = 20,
			/obj/item/attachable/suppressor = 10,
			/obj/item/attachable/scope/mini = 30,
			/obj/item/attachable/heavy_barrel = 4,
		),
	)
	prices = list(
		/obj/item/weapon/gun/pistol/holdout = 10,
		/obj/item/weapon/gun/revolver/small = 20,
		/obj/item/weapon/gun/pistol/m1911 = 20,
		/obj/item/weapon/gun/shotgun/double/sawn = 10,
		/obj/item/weapon/gun/shotgun/pump/bolt = 20,
		/obj/item/weapon/gun/shotgun/pump/lever = 25,
		/obj/item/weapon/gun/smg/skorpion = 10,
		/obj/item/weapon/gun/smg/uzi = 25,
		/obj/item/weapon/gun/smg/ppsh = 35,
		/obj/item/weapon/gun/rifle/mpi_km = 75,
		/obj/item/weapon/gun/rifle/valerian = 125,
		/obj/item/weapon/gun/pistol/vp70 = 10,
		/obj/item/weapon/gun/smg/m25 = 75,
		/obj/item/weapon/gun/shotgun/combat = 100,
		/obj/item/weapon/gun/rifle/m16 = 50,
		/obj/item/weapon/gun/rifle/m41a = 150,
		/obj/item/ammo_magazine/pistol/holdout = 10,
		/obj/item/ammo_magazine/revolver/small = 10,
		/obj/item/ammo_magazine/pistol/m1911 = 2,
		/obj/item/ammo_magazine/handful/buckshot = 1,
		/obj/item/ammo_magazine/packet/pwarsaw = 5,
		/obj/item/ammo_magazine/packet/magnum = 5,
		/obj/item/ammo_magazine/smg/skorpion = 2,
		/obj/item/ammo_magazine/smg/uzi = 2,
		/obj/item/ammo_magazine/smg/ppsh = 2,
		/obj/item/ammo_magazine/smg/ppsh/extended = 5,
		/obj/item/ammo_magazine/rifle/mpi_km = 10,
		/obj/item/ammo_magazine/pistol/vp70 = 2,
		/obj/item/ammo_magazine/smg/m25 = 3,
		/obj/item/ammo_magazine/rifle/m16 = 5,
		/obj/item/ammo_magazine/rifle/m41a = 5,
		/obj/item/attachable/angledgrip = 10,
		/obj/item/attachable/reddot = 5,
		/obj/item/attachable/compensator = 5,
		/obj/item/attachable/extended_barrel = 5,
		/obj/item/attachable/verticalgrip = 10,
		/obj/item/attachable/suppressor = 10,
		/obj/item/attachable/scope/mini = 10,
		/obj/item/attachable/heavy_barrel = 20,
		/obj/item/clothing/suit/armor/bulletproof = 20,
		/obj/item/clothing/head/helmet/marine/stolen = 13,
		/obj/item/clothing/suit/modular/xenonauten/ablative/vest = 50,
		/obj/item/clothing/suit/modular/xenonauten/ablative/bikini = 50,
		/obj/item/clothing/suit/modular/xenonauten/bulletresistant/vest = 50,
		/obj/item/clothing/suit/modular/xenonauten/bulletresistant/bikini = 50,
		/obj/item/explosive/grenade/flashbang = 10,
		/obj/item/explosive/grenade/incendiary/molotov = 5,
	)

/// However it goes, the next one comes with what was left in it.
/obj/machinery/vending/black_market/gun_stash/Destroy()
	if(remote)
		remote.leftover_stock = list()
		for(var/datum/vending_product/product AS in product_records)
			remote.leftover_stock[product.product_path] = product.amount
		remote.stash = null
		remote = null
	return ..()

/obj/machinery/vending/black_market/gun_stash/is_customer(mob/user)
	return !!user.mind?.has_antag_datum(/datum/antagonist/colony/gun_smuggler)

/// Nothing from here can be traced.
/obj/machinery/vending/black_market/release_item(datum/vending_product/product, mob/user)
	. = ..()
	if(isgun(.))
		var/obj/item/weapon/gun/gun = .
		gun.serial_filed_off = TRUE

/obj/machinery/vending/black_market/gun_stash/release_item(datum/vending_product/product, mob/user)
	. = ..()
	if(isgun(.))
		var/obj/item/weapon/gun/gun = .
		gun.AddComponent(/datum/component/smuggled_gun, user?.mind)

/// Takes the crate away.
/obj/machinery/vending/black_market/gun_stash/proc/pack_up()
	playsound(src, 'sound/effects/thud.ogg', 30, TRUE)
	visible_message(span_notice("[src] is hauled off."))
	qdel(src)

/// A gun with no papers. Tells the smuggler who ends up with it.
/datum/component/smuggled_gun
	var/datum/weakref/smuggler_ref

/datum/component/smuggled_gun/Initialize(datum/mind/smuggler)
	if(!isgun(parent))
		return COMPONENT_INCOMPATIBLE
	if(smuggler)
		smuggler_ref = WEAKREF(smuggler)

/datum/component/smuggled_gun/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equipped))

/datum/component/smuggled_gun/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_ITEM_EQUIPPED)

/datum/component/smuggled_gun/proc/on_equipped(datum/source, mob/equipper, slot)
	SIGNAL_HANDLER
	var/datum/mind/smuggler = smuggler_ref?.resolve()
	if(!smuggler || !equipper.mind || equipper.mind == smuggler)
		return
	var/datum/antagonist/colony/gun_smuggler/antag = smuggler.has_antag_datum(/datum/antagonist/colony/gun_smuggler)
	var/datum/objective/colony/arm_people/goal = antag ? (locate(/datum/objective/colony/arm_people) in antag.objectives) : null
	if(!goal || (equipper.mind in goal.customers))
		return
	goal.customers += equipper.mind
	goal.add_progress()

#undef SMUGGLER_SEED_MONEY
