/*
 * Factory plates: what makes the ready-made suits (Jaeger Mk.II, Xenonauten, TDF, SOM and combat
 * robot armor) modular.
 *
 * Such a suit is a bare frame that comes with its own chest, arm and leg plates fitted. When it's
 * made, the armor and slowdown in its definition are divided over those plates, so a complete suit has
 * exactly the ratings it was given. The plates come off like any other attachment, and jaeger plates
 * from the vendors (except on robots) or plates from another suit of the same kind can go on instead.
 *
 * The suits are drawn as one sprite. While all of its own plates are on, that sprite is used as it is.
 * With any missing, the bare frame is drawn, and each plate gets its part of the sprite.
 * Painting the suit paints them either way.
 */

#define FACTORY_KIND_JAEGER "jaeger"
#define FACTORY_KIND_XENONAUTEN "xenonauten"
#define FACTORY_KIND_TDF "tdf"
#define FACTORY_KIND_SOM "som"
#define FACTORY_KIND_ROBOT "robot"

/// The most armor and slowdown an arm or leg plate takes on, as on the vendors' jaeger plates.
#define FACTORY_LIMB_ARMOR 10
#define FACTORY_LIMB_SLOWDOWN 0.1

/obj/item/clothing/suit/modular
	/// If it comes with its own plates, which suits those can be swapped between.
	var/factory_kind
	/// The suit's own look, kept while it's drawn as a bare frame. Null while it's complete.
	var/list/factory_look

/obj/item/clothing/suit/modular/jaeger
	factory_kind = FACTORY_KIND_JAEGER

/obj/item/clothing/suit/modular/xenonauten
	factory_kind = FACTORY_KIND_XENONAUTEN

/obj/item/clothing/suit/modular/tdf
	factory_kind = FACTORY_KIND_TDF

/obj/item/clothing/suit/modular/som
	factory_kind = FACTORY_KIND_SOM

/obj/item/clothing/suit/modular/robot
	factory_kind = FACTORY_KIND_ROBOT

/obj/item/clothing/suit/modular/proc/factory_plates_allowed()
	var/static/list/own_plates = list(
		/obj/item/armor_module/armor/factory/chest,
		/obj/item/armor_module/armor/factory/arms,
		/obj/item/armor_module/armor/factory/legs,
	)
	var/static/list/jaeger_plates
	if(!jaeger_plates)
		jaeger_plates = list()
		var/obj/item/clothing/suit/modular/frame = /obj/item/clothing/suit/modular/goon
		frame = new frame
		for(var/path in frame.attachments_allowed)
			if(ispath(path, /obj/item/armor_module/armor/chest) || ispath(path, /obj/item/armor_module/armor/arms) || ispath(path, /obj/item/armor_module/armor/legs))
				jaeger_plates += path
		qdel(frame)
	return factory_kind == FACTORY_KIND_ROBOT ? own_plates : own_plates + jaeger_plates

/// Divides the suit's own armor and slowdown over a new set of plates.
/obj/item/clothing/suit/modular/proc/fit_factory_plates()
	// Modules that came with the suit have been added to its armor already.
	var/datum/armor/own_armor = soft_armor
	for(var/key in attachments_by_slot)
		var/obj/item/armor_module/fitted = attachments_by_slot[key]
		if(istype(fitted))
			own_armor = own_armor.detachArmor(fitted.soft_armor)
	var/own_slowdown = initial(slowdown)
	soft_armor = soft_armor.detachArmor(own_armor)
	slowdown -= own_slowdown

	var/list/ratings = own_armor.getList()
	var/list/limb_ratings = list()
	for(var/rating in ratings)
		limb_ratings[rating] = clamp(round(ratings[rating] / 3), 0, FACTORY_LIMB_ARMOR)
	var/datum/armor/limb_armor = getArmor(arglist(limb_ratings))
	var/limb_slowdown = clamp(own_slowdown / 3, 0, FACTORY_LIMB_SLOWDOWN)

	for(var/path in list(/obj/item/armor_module/armor/factory/chest, /obj/item/armor_module/armor/factory/arms, /obj/item/armor_module/armor/factory/legs))
		var/obj/item/armor_module/armor/factory/plate = new path(src)
		var/is_chest = plate.slot == ATTACHMENT_SLOT_CHESTPLATE
		plate.factory_kind = factory_kind
		plate.suit_armor = own_armor
		plate.soft_armor = is_chest ? own_armor.detachArmor(limb_armor).detachArmor(limb_armor) : limb_armor
		plate.slowdown = is_chest ? own_slowdown - limb_slowdown * 2 : limb_slowdown
		plate.name = "[name] [plate.name]"
		SEND_SIGNAL(src, COMSIG_LOADOUT_VENDOR_VENDED_ARMOR_ATTACHMENT, plate)

/// Offers vendor plates for painting when the suit is right clicked with paint, as powered frames do.
/obj/item/clothing/suit/modular/proc/offer_plates_for_paint(datum/source, mob/user, list/secondaries)
	SIGNAL_HANDLER
	for(var/key in attachments_by_slot)
		var/obj/item/armor_module/armor/plate = attachments_by_slot[key]
		if(istype(plate) && (key in list(ATTACHMENT_SLOT_CHESTPLATE, ATTACHMENT_SLOT_SHOULDER, ATTACHMENT_SLOT_KNEE)) && plate.colorable_allowed && !plate.secondary_color)
			secondaries |= plate

/// Bins one of the plates it came with, for a loadout that has another in its place.
/obj/item/clothing/suit/modular/proc/discard_factory_plate(slot)
	var/obj/item/armor_module/armor/factory/plate = attachments_by_slot[slot]
	if(!istype(plate))
		return
	var/datum/component/attachment_handler/handler = GetComponent(/datum/component/attachment_handler)
	var/list/attachment_data = handler.attachment_data_by_slot[slot]
	attachments_by_slot[slot] = null
	plate.on_detach(src)
	handler.finish_detach(plate, attachment_data)

/// Which look its plates have, to tell a matching set from a mixed one.
/obj/item/clothing/suit/modular/proc/factory_look_key()
	return "[type]-[greyscale_colors]-[current_variant]"

/// Draws the bare frame, handing each of its own plates (and `leaving`) its part of the sprite.
/obj/item/clothing/suit/modular/proc/show_bare_frame(obj/item/armor_module/armor/factory/leaving)
	if(factory_look)
		return
	factory_look = list(
		"key" = factory_look_key(),
		"icon" = icon,
		"icon_state" = icon_state,
		"worn_icon_state" = worn_icon_state,
		"worn_icon" = worn_icon_list[slot_wear_suit_str],
	)
	worn_icon_list = worn_icon_list.Copy()
	wear_bare_frame()
	for(var/obj/item/armor_module/armor/factory/plate as anything in factory_plates_fitted() | leaving)
		if(!plate.look_key)
			plate.take_look(src)

/obj/item/clothing/suit/modular/proc/wear_bare_frame()
	icon = 'icons/mob/modular/modular_armor.dmi'
	icon_state = "underarmor"
	worn_icon_state = "underarmor"
	worn_icon_list[slot_wear_suit_str] = 'icons/mob/modular/modular_armor.dmi'

/// After painting: moves the new look off the bare frame and onto the plates made for this kind of suit.
/obj/item/clothing/suit/modular/proc/repaint_factory_plates()
	if(icon != 'icons/mob/modular/modular_armor.dmi')
		factory_look["icon"] = icon
		factory_look["worn_icon"] = worn_icon_list[slot_wear_suit_str]
	if(icon_state != "underarmor")
		factory_look["icon_state"] = icon_state
		factory_look["worn_icon_state"] = worn_icon_state
	wear_bare_frame()
	var/new_key = factory_look_key()
	if(factory_look["key"] == new_key)
		return
	factory_look["key"] = new_key
	for(var/obj/item/armor_module/armor/factory/plate as anything in factory_plates_fitted())
		if(plate.look_type == type)
			plate.take_look(src)
	check_factory_set()

/obj/item/clothing/suit/modular/update_greyscale()
	. = ..()
	if(factory_look)
		repaint_factory_plates()

/obj/item/clothing/suit/modular/update_icon_state()
	. = ..()
	if(factory_look)
		repaint_factory_plates()

/// Goes back to the suit's own sprite if a matching set of its own plates is on.
/obj/item/clothing/suit/modular/proc/check_factory_set()
	if(!factory_look)
		return
	var/list/plates = factory_plates_fitted()
	if(length(plates) < 3)
		return
	for(var/obj/item/armor_module/armor/factory/plate as anything in plates)
		if(plate.look_key != factory_look["key"])
			return
	icon = factory_look["icon"]
	icon_state = factory_look["icon_state"]
	worn_icon_state = factory_look["worn_icon_state"]
	worn_icon_list[slot_wear_suit_str] = factory_look["worn_icon"]
	factory_look = null
	for(var/obj/item/armor_module/armor/factory/plate as anything in plates)
		plate.blend_in()

/obj/item/clothing/suit/modular/proc/factory_plates_fitted()
	. = list()
	for(var/key in attachments_by_slot)
		if(istype(attachments_by_slot[key], /obj/item/armor_module/armor/factory))
			. += attachments_by_slot[key]

/obj/item/armor_module/armor/factory
	name = "plates"
	desc = "Armor plating from a ready-made suit. It fits any suit of the same line."
	icon_state = ""
	greyscale_colors = null
	colorable_allowed = NONE
	item_map_variant_flags = NONE
	/// The suits it fits.
	var/factory_kind
	/// Which suit's sprite its own is cut from. Null while it's drawn as part of the suit.
	var/look_key
	/// The type of that suit. Painting another of that type repaints this too.
	var/look_type
	/// The state of the sprite sheet with this plate's part of the body.
	var/mask_state
	/// The armor of the whole suit it was made for.
	var/datum/armor/suit_armor
	/// How well it wears, next to a chest plate.
	var/wear_scale = 1

/obj/item/armor_module/armor/factory/chest
	name = "chest plates"
	slot = ATTACHMENT_SLOT_CHESTPLATE
	mask_state = "chest"

/obj/item/armor_module/armor/factory/arms
	name = "arm plates"
	slot = ATTACHMENT_SLOT_SHOULDER
	mask_state = "arm"
	wear_scale = 0.4

/obj/item/armor_module/armor/factory/legs
	name = "leg plates"
	slot = ATTACHMENT_SLOT_KNEE
	mask_state = "leg"
	wear_scale = 0.4

/obj/item/armor_module/armor/factory/can_attach(obj/item/attaching_to, mob/user)
	. = ..()
	if(!.)
		return
	var/obj/item/clothing/suit/modular/suit = attaching_to
	if(istype(suit) && suit.factory_kind == factory_kind)
		return TRUE
	if(user)
		balloon_alert(user, "wrong kind of suit!")
	return FALSE

/obj/item/armor_module/armor/factory/on_attach(obj/item/attaching_to, mob/user)
	. = ..()
	icon_state = ""
	var/obj/item/clothing/suit/modular/suit = attaching_to
	suit.check_factory_set()

/obj/item/armor_module/armor/factory/on_detach(obj/item/detaching_from, mob/user)
	var/obj/item/clothing/suit/modular/suit = detaching_from
	suit.show_bare_frame(src)
	return ..()

/// Cuts its part out of the suit's sprite.
/obj/item/armor_module/armor/factory/proc/take_look(obj/item/clothing/suit/modular/suit)
	var/list/look = suit.factory_look
	look_key = look["key"]
	look_type = suit.type
	var/static/list/cut_icons = list()
	var/cache_key = "[look_key]-[mask_state]"
	if(!cut_icons[cache_key])
		var/icon/cut = icon(look["icon"], look["icon_state"])
		cut.AddAlphaMask(icon('ntf_modular/icons/mob/modular/factory_plate_masks.dmi', mask_state))
		cut_icons[cache_key] = fcopy_rsc(cut)
	icon = cut_icons[cache_key]
	update_icon() // Redraws the suit it's on.

/// Leaves the drawing to the suit's own sprite.
/obj/item/armor_module/armor/factory/proc/blend_in()
	look_key = null
	icon = initial(icon)
	update_icon()

// Wears as the ready-made suits always have, going by the armor of the whole suit.
/obj/item/armor_module/armor/factory/pa_max_integrity()
	return suit_armor ? suit_armor.power_plate_integrity(wear_scale) : ..()

/obj/item/armor_module/armor/factory/pa_armor()
	return suit_armor || ..()

/// Only powered frames know what to do with a wrecked plate, so others don't take one.
/obj/item/armor_module/armor/can_attach(obj/item/attaching_to, mob/user)
	. = ..()
	if(!. || pa_integrity != 0 || isnull(pa_integrity))
		return
	var/obj/item/clothing/suit/modular/suit = attaching_to
	if(!istype(suit) || suit.power_frame)
		return
	if(user)
		balloon_alert(user, "wrecked, weld it first!")
	return FALSE

#undef FACTORY_KIND_JAEGER
#undef FACTORY_KIND_XENONAUTEN
#undef FACTORY_KIND_TDF
#undef FACTORY_KIND_SOM
#undef FACTORY_KIND_ROBOT
#undef FACTORY_LIMB_ARMOR
#undef FACTORY_LIMB_SLOWDOWN
