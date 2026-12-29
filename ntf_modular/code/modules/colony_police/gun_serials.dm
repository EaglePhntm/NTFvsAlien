/*
 * Every gun has a serial number. The ones that come from requisitions are on file under the name of whoever bought them,
 * and the marshals hear about the purchase. Guns from a smuggler have it filed off, so nobody can trace them.
 */

/// Every serial number that is on file: serial -> who it belongs to, in words.
GLOBAL_LIST_EMPTY(gun_registry)

/obj/item/weapon/gun
	/// Set the first time somebody asks for it.
	var/serial_number
	var/serial_filed_off = FALSE

/// Its serial number, or null if it doesn't have a readable one.
/obj/item/weapon/gun/proc/get_serial()
	if(serial_filed_off || (gun_features_flags & GUN_IS_ATTACHMENT))
		return null
	if(!serial_number)
		serial_number = "[uppertext(pick(GLOB.alphabet))][uppertext(pick(GLOB.alphabet))]-[rand(100, 999)]-[rand(1000, 9999)]"
	return serial_number

/// Who the gun is on file for, or null.
/obj/item/weapon/gun/proc/get_registered_owner()
	var/serial = get_serial()
	return serial ? GLOB.gun_registry[serial] : null

/obj/item/weapon/gun/examine(mob/user)
	. = ..()
	if(serial_filed_off)
		. += span_warning("The serial number has been filed off.")
		return
	var/serial = get_serial()
	if(serial)
		. += "The serial number is <b>[serial]</b>."

/// Puts every gun of an order on file. Called when the crate arrives.
/proc/register_order_guns(atom/movable/crate, datum/supply_order/order)
	for(var/obj/item/weapon/gun/gun in list(crate) + crate.GetAllContents())
		var/serial = gun.get_serial()
		if(serial)
			GLOB.gun_registry[serial] = "[order.authorised_by || order.orderer], [order.faction] (order #[order.id])"

/// The guns in a list of packs or a cart: name -> how many.
/proc/count_ordered_guns(list/packs)
	. = list()
	for(var/entry in packs)
		var/amount = isnum(packs[entry]) ? packs[entry] : 1
		var/datum/supply_packs/pack = ispath(entry) ? SSpoints.supply_packs[entry] : entry
		if(!istype(pack))
			continue
		for(var/obj/item/weapon/gun/gun AS in pack.contains)
			if(ispath(gun, /obj/item/weapon/gun))
				.[initial(gun.name)] += amount

/proc/report_gun_order(mob/living/buyer, list/guns)
	if(!length(guns))
		return
	var/list/parts = list()
	for(var/gun_name in guns)
		parts += "[guns[gun_name]] x [replacetext(replacetext(gun_name, "\improper ", ""), "\proper ", "")]"
	log_game("[key_name(buyer)] ordered guns from requisitions: [english_list(parts)].")
	cmb_radio_alert("Weapon purchase on file: [english_list(parts)], bought by [buyer.real_name] of [buyer.faction].", null, "CMB Weapon Registry")

/datum/controller/subsystem/points/buy_cart(mob/living/user)
	var/list/guns = count_ordered_guns(shopping_cart)
	. = ..()
	if(!length(shopping_cart)) // It is emptied once it's paid for.
		report_gun_order(user, guns)

/datum/controller/subsystem/points/approve_request(datum/supply_order/O, mob/living/user)
	var/was_open = !approvedrequests["[O.id]"]
	. = ..()
	if(was_open && approvedrequests["[O.id]"])
		report_gun_order(user, count_ordered_guns(O.pack))
