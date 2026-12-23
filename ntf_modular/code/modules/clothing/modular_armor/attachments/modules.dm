
/*////////////////////////
	energy shield module
*/////////////////////////
//worst of ideas brought to you by vide noir

/obj/item/armor_module/module/eshield/absorbant
	name = "Theoritical absorbant shield"
	desc = "nomnomnom"
	slot = ATTACHMENT_SLOT_MODULE
	var/list/blocked_attack_types = list()

	max_shield_health = 40 //less than standard e shield by base
	var/overcharge_max_health = 345

	//pale ass but black-white absorbing/deflect light and shit like that.
	shield_color_low = COLOR_DARKER_RED
	shield_color_mid = COLOR_DARK_RED
	shield_color_full = COLOR_GRAY
	damaged_shield_cooldown = 20 SECONDS
	var/shield_color_overmax_full = COLOR_WHITE
	var/shield_color_overmax_full_danger = COLOR_VIVID_RED
	var/last_warning_time
	var/explode_on_overload = TRUE
	///percent chance to go off without exploding.
	var/auto_release_chance = 75

/obj/item/armor_module/module/eshield/absorbant/energy
	name = "NT Voidwalker Anti-Energy Shield System"
	desc = "NineTails Corporation's special modification of Svalinn energy shield system, allowing the shield to fully nullify energy attacks by absorbing them in an antienergy field\
converting the absorbed energy into shield power, warning: overcharging too much will result in an explosion, accumulated energy dissipates over time using heatsinks. Does not prevent deflagrates or fires."
	blocked_attack_types = list(LASER, ENERGY)
	soft_armor = list(MELEE = -10, BULLET = 0, LASER = -5, ENERGY = -5, BOMB = 0, BIO = -5, FIRE = 10, ACID = -5)

///Handles the interception of damage.
/obj/item/armor_module/module/eshield/absorbant/intercept_damage(attack_type, incoming_damage, damage_type, silent, shield_flags)
	if(attack_type == COMBAT_TOUCH_ATTACK) //Touch attack so runners can pounce
		return incoming_damage
	if(attack_type == COMBAT_PROJ_ATTACK || attack_type == COMBAT_MELEE_ATTACK)
		if(incoming_damage <= 0)
			return 0
		var/found_type = FALSE
		for(var/damage_fuckening in blocked_attack_types) //didnt work any other way.
			if(damage_fuckening == damage_type)
				found_type = TRUE
				break
		var/shield_left
		if(found_type)
			shield_left = shield_health + incoming_damage
		else
			shield_left = shield_health - incoming_damage
		var/mob/living/affected = parent.loc
		if(shield_left >= overcharge_max_health)
			shield_health = 0
			if((!explode_on_overload) || prob(auto_release_chance)) //chance to save before exploding.
				balloon_alert_to_viewers("emergency release!")
				playsound(src.loc, 'sound/effects/airhiss.ogg', 40)
			else
				balloon_alert_to_viewers("shield break!")
				explosion(src.loc,0,0,0,3,0,0,0,smoke = TRUE,explosion_cause = src)
			affected.remove_filter("eshield[shield_layer]")
			STOP_PROCESSING(SSobj, src)
			recharge_timer = addtimer(CALLBACK(src, PROC_REF(begin_recharge)), damaged_shield_cooldown * 1.2, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_OVERRIDE|TIMER_NO_HASH_WAIT) //Gives it a bunch extra time for the cooldown.
			return (shield_left - overcharge_max_health)
		if(shield_left > 0)
			if(found_type ? (shield_health > max_shield_health) : (shield_health < max_shield_health))
				STOP_PROCESSING(SSobj, src)
				recharge_timer = addtimer(CALLBACK(src, PROC_REF(begin_recharge)), damaged_shield_cooldown, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_OVERRIDE|TIMER_NO_HASH_WAIT)
			shield_health = shield_left
			var/level
			if(shield_health > max_shield_health)
				level = 1 + ((shield_health - max_shield_health) / (overcharge_max_health - max_shield_health))
			else
				level = shield_health / max_shield_health
			current_color = gradient(0, shield_color_low, 0.5, shield_color_mid, 1, shield_color_full, 1.5, shield_color_overmax_full, 2, shield_color_overmax_full_danger, space = COLORSPACE_HCY, index = level)
			affected.add_filter("eshield[shield_layer]", 2-shield_layer, outline_filter(1, current_color))

			spark_system.start()
			if(shield_health > (max_shield_health + ((overcharge_max_health - max_shield_health)/2)) && world.time > (last_warning_time + 2 SECONDS))
				last_warning_time = world.time
				balloon_alert_to_viewers("overloading! [shield_health]/[overcharge_max_health]")
				playsound(src.loc, 'sound/machines/beepalert.ogg', 40)
			return 0
		else
			shield_health = 0
			affected.remove_filter("eshield[shield_layer]")
			STOP_PROCESSING(SSobj, src)
			recharge_timer = addtimer(CALLBACK(src, PROC_REF(begin_recharge)), damaged_shield_cooldown + 1, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_OVERRIDE|TIMER_NO_HASH_WAIT) //Gives it a little extra time for the cooldown.
			return -shield_left
	else
		return incoming_damage

/obj/item/armor_module/module/eshield/absorbant/process()
	if(shield_health < max_shield_health)
		shield_health = min(shield_health + recharge_rate, max_shield_health)
	if(shield_health > max_shield_health)
		shield_health = max(shield_health - recharge_rate, max_shield_health)
	var/level
	if(shield_health > max_shield_health)
		level = 1 + ((shield_health - max_shield_health) / (overcharge_max_health - max_shield_health))
	else
		level = shield_health / max_shield_health
	var/new_color = gradient(0, shield_color_low, 0.5, shield_color_mid, 1, shield_color_full, 1.5, shield_color_overmax_full, 2, shield_color_overmax_full_danger, space = COLORSPACE_HCY, index = level)
	if(level < 0.2 || level > 1.8)
		playsound(parent.loc, 'sound/items/eshield_down.ogg', 40)
	if(new_color != current_color)
		current_color = new_color
		var/mob/living/affected = parent.loc
		affected.add_filter("eshield[shield_layer]", 2-shield_layer, outline_filter(1, current_color))
	if(shield_health == max_shield_health) //Once health is full, we don't need to process until the next time we take damage.
		STOP_PROCESSING(SSobj, src)

//boolet shield
/obj/item/armor_module/module/eshield/absorbant/ballistic
	name = "KN Ronin Anti-Ballistics Shield System"
	desc = "Kurogane Neuro-Kinetics's specialized anti-ballistic shield allowing the shield utilize the kinetic energy created by bullet impacts to overcharge itself.\
warning: overcharging too much will result in an explosion, accumulated energy dissipates over time using heatsinks."
	soft_armor = list(MELEE = -10, BULLET = -10, LASER = 0, ENERGY = 0, BOMB = 0, BIO = -5, FIRE = 10, ACID = -5)
	blocked_attack_types = list(BULLET)
	shield_color_low = COLOR_MAROON
	shield_color_mid = COLOR_OLIVE
	shield_color_full = COLOR_LIGHT_ORANGE
	shield_color_overmax_full = COLOR_VERY_SOFT_YELLOW
	shield_color_overmax_full_danger = COLOR_BRIGHT_ORANGE

//module invisibility
/obj/item/armor_module/module
	var/invisible_toggle = FALSE

/obj/item/armor_module/module/examine(mob/user)
	. = ..()
	. += span_notice("This can be toggled invisible using RCLICK, it's currently [invisible_toggle ? "invisible" : "visible"].")

/obj/item/armor_module/module/RightClick(mob/user)
	. = ..()
	invisible_toggle = !invisible_toggle
	if(invisible_toggle)
		balloon_alert(user, "Invisible")
		worn_icon_state = ""
		variants_by_parent_type = list(/obj/item = "")
	else
		balloon_alert(user, "Visible")
		worn_icon_state = initial(worn_icon_state)
		variants_by_parent_type = initial(variants_by_parent_type)

/obj/item/armor_module/module/Initialize(mapload)
	if(invisible_toggle)
		worn_icon_state = ""
		variants_by_parent_type = list(/obj/item = "")
	. = ..()

/obj/item/armor_module/module/antenna/integrated
	invisible_toggle = TRUE

// Storage module invisible

/obj/item/armor_module/storage
	var/invisible_toggle = FALSE

/obj/item/armor_module/storage/examine(mob/user)
	. = ..()
	. += span_notice("This can be toggled invisible using ALT-RCLICK, it's currently [invisible_toggle ? "invisible" : "visible"].")

/obj/item/armor_module/storage/AltRightClick(mob/user)
	. = ..()
	invisible_toggle = !invisible_toggle
	if(invisible_toggle)
		balloon_alert(user, "Invisible")
		worn_icon_state = ""
		variants_by_parent_type = list(/obj/item = "")
	else
		balloon_alert(user, "Visible")
		worn_icon_state = initial(worn_icon_state)
		variants_by_parent_type = initial(variants_by_parent_type)

/obj/item/storage/belt
	var/invisible_toggle = FALSE

/obj/item/storage/belt/Initialize(mapload)
	if(invisible_toggle)
		worn_icon_state = ""
	. = ..()

/obj/item/storage/belt/examine(mob/user)
	. = ..()
	. += span_notice("This can be toggled invisible using ALT-RCLICK, it's currently [invisible_toggle ? "invisible" : "visible"].")

/obj/item/storage/belt/AltRightClick(mob/user)
	. = ..()
	invisible_toggle = !invisible_toggle
	if(invisible_toggle)
		balloon_alert(user, "Invisible")
		worn_icon_state = "invisible"
		item_state_worn = 1
	else
		balloon_alert(user, "Visible")
		worn_icon_state = initial(worn_icon_state)
		item_state_worn = 0

/obj/item/storage/backpack
	var/invisible_toggle = FALSE

/obj/item/storage/backpack/examine(mob/user)
	. = ..()
	. += span_notice("This can be toggled invisible using ALT-RCLICK, it's currently [invisible_toggle ? "invisible" : "visible"].")

/obj/item/storage/backpack/AltRightClick(mob/user)
	. = ..()
	invisible_toggle = !invisible_toggle
	if(invisible_toggle)
		balloon_alert(user, "Invisible")
		worn_icon_state = "invisible"
		item_state_worn = 1
	else
		balloon_alert(user, "Visible")
		worn_icon_state = initial(worn_icon_state)
		item_state_worn = 0

/obj/item/storage/backpack/Initialize(mapload)
	if(invisible_toggle)
		worn_icon_state = ""
	. = ..()

/obj/item/card/id
	var/invisible_toggle = FALSE

/obj/item/card/id/examine(mob/user)
	. = ..()
	. += span_notice("This can be toggled invisible using ALT-RCLICK, it's currently [invisible_toggle ? "invisible" : "visible"].")

/obj/item/card/id/AltRightClick(mob/user)
	. = ..()
	invisible_toggle = !invisible_toggle
	if(invisible_toggle)
		balloon_alert(user, "Invisible")
		worn_icon_state = "invisible"
		item_state_worn = 1
	else
		balloon_alert(user, "Visible")
		worn_icon_state = initial(worn_icon_state)
		item_state_worn = 0

/obj/item/card/id/Initialize(mapload)
	if(invisible_toggle)
		worn_icon_state = ""
	. = ..()


/**
 * Hardwired helmet IFF. It takes no helmet module slot and cannot be removed.
 * While active, the wearer's guns will not fire if an ally recognized by their IFF is
 * at the target or anywhere along the firing line.
 */
/obj/item/armor_module/module/helmet_iff
	name = "\improper IFF safety helmet module"
	desc = "A hardwired helmet safety interlock. While active, your guns refuse to fire into anything your IFF recognizes as an ally. However it is not all-knowing of course and can not tell if you are aiming past an ally, shooting relatively close will be enough to make it stop you."
	icon = 'ntf_modular/icons/mob/modular/modular_armor_modules.dmi'
	icon_state = "iff_module"
	slot = ATTACHMENT_SLOT_IFF
	attach_features_flags = ATTACH_REMOVABLE|ATTACH_ACTIVATION|ATTACH_BYPASS_ALLOWED_LIST
	active = TRUE
	prefered_slot = SLOT_HEAD
	toggle_signal = COMSIG_KB_HELMETMODULE

/obj/item/armor_module/module/helmet_iff/can_attach(obj/item/attaching_to, mob/user)
	return istype(attaching_to, /obj/item/clothing/head/modular)

/obj/item/armor_module/module/helmet_iff/Initialize(mapload)
	. = ..()
	var/datum/action/item_action/toggle/toggle_action = locate(/datum/action/item_action/toggle) in actions
	toggle_action?.set_toggle(active)
	update_iff_action_icon()

/obj/item/armor_module/module/helmet_iff/on_attach(obj/item/attaching_to, mob/user)
	. = ..()
	if(isliving(parent?.loc))
		update_iff_trait(parent.loc)

/obj/item/armor_module/module/helmet_iff/on_detach(obj/item/detaching_from, mob/user)
	remove_iff_trait()
	return ..()

/obj/item/armor_module/module/helmet_iff/Destroy()
	remove_iff_trait()
	return ..()

/obj/item/armor_module/module/helmet_iff/handle_actions(datum/source, mob/user, slot)
	if(user)
		update_iff_trait(user)
	update_iff_action_icon()
	return ..()

/obj/item/armor_module/module/helmet_iff/ui_action_click(mob/user, datum/action/item_action/toggle/action)
	. = ..()
	update_iff_action_icon()

///Swaps the action button's icon between the on/off states in the helmet module DMI.
/obj/item/armor_module/module/helmet_iff/proc/update_iff_action_icon()
	var/datum/action/item_action/toggle/toggle_action = locate(/datum/action/item_action/toggle) in actions
	if(!toggle_action)
		return
	toggle_action.use_obj_appeareance = FALSE
	toggle_action.action_icon = 'ntf_modular/icons/mob/modular/modular_armor_modules.dmi'
	toggle_action.action_icon_state = active ? "iff_module_on" : "iff_module_off"
	toggle_action.update_button_icon()

/obj/item/armor_module/module/helmet_iff/activate(mob/living/user)
	active = !active
	var/wearer = parent?.loc
	if(isliving(wearer))
		update_iff_trait(wearer)
	SEND_SIGNAL(parent, COMSIG_ITEM_TOGGLE_ACTION, user)
	to_chat(user, span_notice("You [active ? "enable" : "disable"] the helmet IFF weapon connection."))
	playsound(src, active ? 'sound/items/googles_on.ogg' : 'sound/items/googles_off.ogg', 50, FALSE, SUPPRESSED_SOUND_RANGE)
	return active

/obj/item/armor_module/module/helmet_iff/proc/update_iff_trait(mob/living/wearer)
	if(!wearer)
		return
	if(active && ishuman(wearer))
		var/mob/living/carbon/human/human_wearer = wearer
		if(human_wearer.get_item_by_slot(SLOT_HEAD) == parent)
			ADD_TRAIT(wearer, TRAIT_HELMET_IFF, REF(src))
			return
	REMOVE_TRAIT(wearer, TRAIT_HELMET_IFF, REF(src))

/obj/item/armor_module/module/helmet_iff/proc/remove_iff_trait()
	if(isliving(parent?.loc))
		REMOVE_TRAIT(parent.loc, TRAIT_HELMET_IFF, REF(src))
