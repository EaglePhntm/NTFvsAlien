// Hollowed out melons of tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.

// ---- Scooping ----

/// Scoops the pulp out of a melon. The rind that is left can be worn
/obj/item/reagent_containers/food/snacks/grown/proc/scoop_out(mob/user, mush_type, obj/item/helmet_type, obj/item/suit_type)
	var/datum/seed/seed = get_plant_seed()
	var/potency = seed?.potency || 0
	var/pulp_count = 1 + round(potency / 25)
	user.balloon_alert(user, "scooped out [pulp_count] pulp")
	for(var/i in 1 to pulp_count)
		new mush_type(user.drop_location())
	var/obj/item/clothing/rind_type = prob((potency - 50) * 2) ? suit_type : helmet_type
	if(seed?.get_gene_datum(/datum/plant_gene/trait/fire_resistance))
		rind_type = text2path("[rind_type]/fire_resist")
	var/obj/item/clothing/rind = new rind_type(user.drop_location())
	to_chat(user, span_notice("You hollow [src] out into \a [rind]."))
	user.temporarilyRemoveItemFromInventory(src)
	user.put_in_hands(rind)
	qdel(src)

/// Can this scoop out a melon?
/proc/is_melon_scoop(obj/item/tool)
	return istype(tool, /obj/item/tool/kitchen/utensil/spoon) || istype(tool, /obj/item/tool/kitchen/utensil/pspoon)

/obj/item/reagent_containers/food/snacks/grown/watermelon/attackby(obj/item/I, mob/user, params)
	if(!is_melon_scoop(I))
		return ..()
	scoop_out(user, /obj/item/food/watermelonmush, /obj/item/clothing/head/helmet/melon/watermelon, /obj/item/clothing/suit/armor/melon/watermelon)
	return TRUE

/obj/item/food/grown/holymelon/attackby(obj/item/I, mob/user, params)
	if(!is_melon_scoop(I))
		return ..()
	scoop_out(user, /obj/item/food/holymelonmush, /obj/item/clothing/head/helmet/melon/holymelon, /obj/item/clothing/suit/armor/melon/holymelon)
	return TRUE

/obj/item/food/grown/barrelmelon/attackby(obj/item/I, mob/user, params)
	if(!is_melon_scoop(I))
		return ..()
	scoop_out(user, /obj/item/food/barrelmelonmush, /obj/item/clothing/head/helmet/melon/barrelmelon, /obj/item/clothing/suit/armor/melon/barrelmelon)
	return TRUE

// ---- Helmets ----

/obj/item/clothing/head/helmet/melon
	icon = 'ntf_modular/icons/obj/melon_armor_helmet.dmi'
	worn_icon_list = list(
		slot_head_str = 'ntf_modular/icons/mob/clothing/melon_helmet.dmi',
		slot_l_hand_str = 'ntf_modular/icons/mob/inhands/melon_left.dmi',
		slot_r_hand_str = 'ntf_modular/icons/mob/inhands/melon_right.dmi',
	)
	inv_hide_flags = HIDEEARS
	max_integrity = 15

/obj/item/clothing/head/helmet/melon/equipped(mob/user, slot)
	. = ..()
	if(slot == SLOT_HEAD)
		RegisterSignal(user, COMSIG_HUMAN_DAMAGE_TAKEN, PROC_REF(wear_down))

/obj/item/clothing/head/helmet/melon/unequipped(mob/unequipper, slot)
	. = ..()
	UnregisterSignal(unequipper, COMSIG_HUMAN_DAMAGE_TAKEN)

/// Every hit breaks a bit off
/obj/item/clothing/head/helmet/melon/proc/wear_down(mob/living/carbon/human/wearer, damage)
	SIGNAL_HANDLER
	if(damage <= 0)
		return
	if(obj_integrity <= 1)
		wearer.visible_message(span_warning("[wearer]'s [name] falls apart!"), span_warning("Your [name] falls apart!"))
	take_damage(1, effects = FALSE)

/obj/item/clothing/head/helmet/melon/watermelon
	name = "watermelon helmet"
	desc = "A helmet cut out from a watermelon. Might take a few hits, but don't expect it to withstand much."
	icon_state = "watermelon"
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 0, ACID = 25)

/obj/item/clothing/head/helmet/melon/watermelon/fire_resist
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 15, ACID = 30)

/obj/item/clothing/head/helmet/melon/holymelon
	name = "holymelon helmet"
	desc = "A helmet from a hollowed out holymelon. Might take a few hits, but don't expect it to withstand much."
	icon_state = "holymelon"
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 0, ACID = 25)

/obj/item/clothing/head/helmet/melon/holymelon/fire_resist
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 15, ACID = 30)

/obj/item/clothing/head/helmet/melon/barrelmelon
	name = "barrelmelon helmet"
	desc = "A helmet made from a hollowed out barrelmelon. As sturdy as actual wood, though its rigid structure makes it break quicker."
	icon_state = "barrelmelon"
	soft_armor = list(MELEE = 25, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 0, FIRE = 0, ACID = 35)
	max_integrity = 10

/obj/item/clothing/head/helmet/melon/barrelmelon/fire_resist
	soft_armor = list(MELEE = 25, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 0, FIRE = 20, ACID = 40)

// ---- Armor ----

/obj/item/clothing/suit/armor/melon
	icon = 'ntf_modular/icons/obj/melon_armor_suit.dmi'
	worn_icon_list = list(slot_wear_suit_str = 'ntf_modular/icons/mob/clothing/melon_suit.dmi')
	armor_protection_flags = CHEST|GROIN|LEGS|FEET|ARMS|HANDS
	max_integrity = 15

/obj/item/clothing/suit/armor/melon/equipped(mob/user, slot)
	. = ..()
	if(slot == SLOT_WEAR_SUIT)
		RegisterSignal(user, COMSIG_HUMAN_DAMAGE_TAKEN, PROC_REF(wear_down))

/obj/item/clothing/suit/armor/melon/unequipped(mob/unequipper, slot)
	. = ..()
	UnregisterSignal(unequipper, COMSIG_HUMAN_DAMAGE_TAKEN)

/// Every hit breaks a bit off
/obj/item/clothing/suit/armor/melon/proc/wear_down(mob/living/carbon/human/wearer, damage)
	SIGNAL_HANDLER
	if(damage <= 0)
		return
	if(obj_integrity <= 1)
		wearer.visible_message(span_warning("[wearer]'s [name] falls apart!"), span_warning("Your [name] falls apart!"))
	take_damage(1, effects = FALSE)

/obj/item/clothing/suit/armor/melon/watermelon
	name = "watermelon armor"
	desc = "An armor, made from watermelons. Probably won't take too many hits, but at least it looks serious... As serious as worn watermelon can be."
	icon_state = "watermelon"
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 0, ACID = 25)

/obj/item/clothing/suit/armor/melon/watermelon/fire_resist
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 15, ACID = 30)

/obj/item/clothing/suit/armor/melon/holymelon
	name = "holymelon armor"
	desc = "An armor, made from holymelons. Inspires you to go on some sort of crusade... Perhaps spreading spinach to children?"
	icon_state = "holymelon"
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 0, ACID = 25)

/obj/item/clothing/suit/armor/melon/holymelon/fire_resist
	soft_armor = list(MELEE = 15, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 0, FIRE = 15, ACID = 30)

/obj/item/clothing/suit/armor/melon/barrelmelon
	name = "barrelmelon armor"
	desc = "An armor, made from barrelmelons. Reeks of ale, inspiring to courageous deeds. Or, perhaps, a bar brawl."
	icon_state = "barrelmelon"
	soft_armor = list(MELEE = 25, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 0, FIRE = 0, ACID = 35)
	max_integrity = 10

/obj/item/clothing/suit/armor/melon/barrelmelon/fire_resist
	soft_armor = list(MELEE = 25, BULLET = 20, LASER = 20, ENERGY = 15, BOMB = 10, BIO = 0, FIRE = 20, ACID = 40)

// ---- Recipes ----

/datum/crafting_recipe/watermelon_armor
	name = "Watermelon Armor"
	result = /obj/item/clothing/suit/armor/melon/watermelon
	reqs = list(/obj/item/clothing/head/helmet/melon/watermelon = 3, /obj/item/stack/sheet/durathread = 1)
	time = 4 SECONDS
	category = CAT_CLOTHING

/datum/crafting_recipe/watermelon_armor/fire_resist
	name = "Watermelon Armor (fireproof)"
	result = /obj/item/clothing/suit/armor/melon/watermelon/fire_resist
	reqs = list(/obj/item/clothing/head/helmet/melon/watermelon/fire_resist = 3, /obj/item/stack/sheet/durathread = 1)
	time = 4 SECONDS
	category = CAT_CLOTHING

/datum/crafting_recipe/holymelon_armor
	name = "Holymelon Armor"
	result = /obj/item/clothing/suit/armor/melon/holymelon
	reqs = list(/obj/item/clothing/head/helmet/melon/holymelon = 3, /obj/item/stack/sheet/durathread = 1)
	time = 4 SECONDS
	category = CAT_CLOTHING

/datum/crafting_recipe/holymelon_armor/fire_resist
	name = "Holymelon Armor (fireproof)"
	result = /obj/item/clothing/suit/armor/melon/holymelon/fire_resist
	reqs = list(/obj/item/clothing/head/helmet/melon/holymelon/fire_resist = 3, /obj/item/stack/sheet/durathread = 1)
	time = 4 SECONDS
	category = CAT_CLOTHING

/datum/crafting_recipe/barrelmelon_armor
	name = "Barrelmelon Armor"
	result = /obj/item/clothing/suit/armor/melon/barrelmelon
	reqs = list(/obj/item/clothing/head/helmet/melon/barrelmelon = 3, /obj/item/stack/sheet/durathread = 1)
	time = 4 SECONDS
	category = CAT_CLOTHING

/datum/crafting_recipe/barrelmelon_armor/fire_resist
	name = "Barrelmelon Armor (fireproof)"
	result = /obj/item/clothing/suit/armor/melon/barrelmelon/fire_resist
	reqs = list(/obj/item/clothing/head/helmet/melon/barrelmelon/fire_resist = 3, /obj/item/stack/sheet/durathread = 1)
	time = 4 SECONDS
	category = CAT_CLOTHING
