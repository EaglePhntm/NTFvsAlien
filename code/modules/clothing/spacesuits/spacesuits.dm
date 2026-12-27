//Spacesuit
//Note: Everything in modules/clothing/spacesuits should have the entire suit grouped together.
//      Meaning the the suit is defined directly after the corrisponding helmet. Just like below!
/obj/item/clothing/head/helmet/space
	name = "Space helmet"
	icon = 'icons/obj/clothing/headwear/space_suit_helmets.dmi'
	worn_icon_list = list(slot_head_str = 'icons/mob/clothing/headwear/space_suit_helmets.dmi')
	icon_state = "space_helm"
	desc = "A special helmet designed for work in a hazardous, low-pressure environment."
	permeability_coefficient = 0.01
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	inventory_flags = COVEREYES|COVERMOUTH|NOPRESSUREDMAGE|BLOCKSHARPOBJ
	inv_hide_flags = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEALLHAIR
	armor_protection_flags = HEAD|FACE|EYES
	cold_protection_flags = HEAD
	min_cold_protection_temperature = SPACE_HELMET_MIN_COLD_PROTECTION_TEMPERATURE
	siemens_coefficient = 0.9
	eye_protection = 2

/obj/item/clothing/suit/space
	name = "Space suit"
	desc = "A suit that protects against low pressure environments."
	icon = 'icons/obj/clothing/suits/space_suits.dmi'
	worn_icon_list = list(slot_wear_suit_str = 'icons/mob/clothing/suits/space_suits.dmi')
	icon_state = "space"
	w_class = WEIGHT_CLASS_BULKY
	gas_transfer_coefficient = 0.01
	permeability_coefficient = 0.02
	armor_protection_flags = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	allowed = list(/obj/item/flashlight,/obj/item/tank/emergency_oxygen,/obj/item/suit_cooling_unit)
	slowdown = 3
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 100, FIRE = 0, ACID = 0)
	inventory_flags = BLOCKSHARPOBJ|NOPRESSUREDMAGE
	inv_hide_flags = HIDEGLOVES|HIDESHOES|HIDEJUMPSUIT
	cold_protection_flags = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	min_cold_protection_temperature = SPACE_SUIT_MIN_COLD_PROTECTION_TEMPERATURE
	siemens_coefficient = 0.9
	attachments_allowed = list(
		/obj/item/armor_module/module/better_shoulder_lamp,
		/obj/item/armor_module/module/valkyrie_autodoc,
		/obj/item/armor_module/module/fire_proof,
		/obj/item/armor_module/module/tyr_extra_armor,
		/obj/item/armor_module/module/tyr_extra_armor/mark1,
		/obj/item/armor_module/module/mimir_environment_protection,
		/obj/item/armor_module/module/mimir_environment_protection/mark1,
		/obj/item/armor_module/module/hlin_explosive_armor,
		/obj/item/armor_module/module/ballistic_armor,
		/obj/item/armor_module/module/chemsystem,
		/obj/item/armor_module/module/knight,
		/obj/item/armor_module/module/eshield,
		/obj/item/armor_module/module/eshield/absorbant/energy,
		/obj/item/armor_module/module/eshield/absorbant/ballistic,
		/obj/item/armor_module/module/eshield/overclocked,
		/obj/item/armor_module/module/mirage,
		/obj/item/armor_module/module/armorlock,

		/obj/item/armor_module/storage/general,
		/obj/item/armor_module/storage/ammo_mag,
		/obj/item/armor_module/storage/engineering,
		/obj/item/armor_module/storage/medical,
		/obj/item/armor_module/storage/general/som,
		/obj/item/armor_module/storage/engineering/som,
		/obj/item/armor_module/storage/medical/som,
		/obj/item/armor_module/storage/injector,
		/obj/item/armor_module/storage/grenade,
		/obj/item/armor_module/storage/integrated,
		/obj/item/armor_module/armor/badge,
	)
	/// Type of helmet that can be kept inside this suit and pulled up with an action button. Null for suits without one.
	var/helmet_type
	/// The helmet kept inside the suit at the moment.
	var/obj/item/clothing/head/helmet/space/stored_helmet

/obj/item/clothing/suit/space/Destroy()
	QDEL_NULL(stored_helmet)
	return ..()

/obj/item/clothing/suit/space/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone == stored_helmet)
		stored_helmet = null

/obj/item/clothing/suit/space/examine(mob/user)
	. = ..()
	if(!helmet_type)
		return
	if(stored_helmet)
		. += span_notice("It has \a [stored_helmet] folded into the collar. Use the suit in hand to take it out, or the action button while worn to pull it over your head.")
	else
		. += span_notice("A matching helmet can be folded into the collar, by clicking the suit with it or with the action button while wearing both.")
	. += span_notice("Click it with armor modules or storage to attach them. To remove them, hold it with your other hand empty and Alt-Click it.")

/obj/item/clothing/suit/space/item_action_slot_check(mob/user, slot)
	return ishuman(user) && slot == SLOT_WEAR_SUIT

/obj/item/clothing/suit/space/ui_action_click(mob/user, datum/action/item_action/action)
	if(istype(action, /datum/action/item_action/space_helmet))
		return toggle_helmet(user)
	return ..()

/obj/item/clothing/suit/space/attack_self(mob/user)
	. = ..()
	if(. || !ishuman(user))
		return
	var/mob/living/carbon/human/human_user = user
	if(human_user.wear_suit != src)
		if(stored_helmet)
			balloon_alert(user, "helmet taken out")
			user.put_in_hands(stored_helmet)
		return
	if(!(/datum/action/item_action/toggle/suit_toggle/light in actions_types))
		return
	if(!isturf(user.loc))
		to_chat(user, span_warning("You cannot turn the light on while in [user.loc]."))
		return
	return turn_light(user, !light_on) == CHECKS_PASSED

/obj/item/clothing/suit/space/attackby(obj/item/attacking_item, mob/user, params)
	if(helmet_type && istype(attacking_item, helmet_type))
		store_helmet(attacking_item, user)
		return TRUE
	return ..()

/// Pulls the stored helmet over the wearer's head, or folds the one they're wearing back into the suit.
/obj/item/clothing/suit/space/proc/toggle_helmet(mob/living/carbon/human/user)
	if(!ishuman(user) || user.wear_suit != src)
		return FALSE
	if(!stored_helmet)
		if(!istype(user.head, helmet_type))
			balloon_alert(user, "no matching helmet!")
			return FALSE
		return store_helmet(user.head, user)
	if(user.head)
		balloon_alert(user, "something's on your head!")
		return FALSE
	var/obj/item/clothing/head/helmet/space/helmet = stored_helmet
	if(!user.equip_to_slot_if_possible(helmet, SLOT_HEAD))
		return FALSE
	playsound(src, 'sound/machines/click.ogg', 15, TRUE, SHORT_SOUND_RANGE)
	user.visible_message(span_notice("[user]'s [helmet.name] unfolds from [src]."), span_notice("You pull up [helmet]."), null, 4)
	update_helmet_button()
	return TRUE

/// Folds a helmet, worn or held by the user, into the suit.
/obj/item/clothing/suit/space/proc/store_helmet(obj/item/clothing/head/helmet/space/helmet, mob/living/user)
	if(stored_helmet)
		balloon_alert(user, "already has a helmet!")
		return FALSE
	if(!user.transferItemToLoc(helmet, src))
		return FALSE
	stored_helmet = helmet
	helmet.on_stored()
	playsound(src, 'sound/machines/click.ogg', 15, TRUE, SHORT_SOUND_RANGE)
	user.visible_message(span_notice("[user] folds [helmet] into [src]."), span_notice("You fold [helmet] into [src]."), null, 4)
	update_helmet_button()
	return TRUE

/obj/item/clothing/suit/space/proc/update_helmet_button()
	var/datum/action/item_action/space_helmet/action = locate() in actions
	action?.update_button_icon()

/// Called when the helmet is folded into a suit.
/obj/item/clothing/head/helmet/space/proc/on_stored()
	return

/datum/action/item_action/space_helmet
	name = "Toggle Helmet"
	desc = "Pull up the helmet kept in your suit, or fold the one you're wearing back into it."
	use_obj_appeareance = FALSE

/datum/action/item_action/space_helmet/New(obj/item/clothing/suit/space/suit)
	var/obj/item/clothing/head/helmet/space/helmet_path = suit.helmet_type
	return ..(suit, null, initial(helmet_path.icon), initial(helmet_path.icon_state))

/// Shows the helmet this suit actually has.
/datum/action/item_action/space_helmet/update_button_icon()
	var/obj/item/clothing/suit/space/suit = target
	var/mob/living/carbon/human/wearer = owner
	var/obj/item/helmet = suit?.stored_helmet
	if(!helmet && istype(wearer) && istype(wearer.head, suit?.helmet_type))
		helmet = wearer.head
	if(helmet)
		action_icon_state = initial(helmet.icon_state)
	return ..()
