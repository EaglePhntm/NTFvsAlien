/obj/item/clothing/under/marine/sneaking
	name = "NTF Infiltration Uniform"
	desc = "An extremely expensive sneaking suit created by an Ninetails Corporation for high risk stealth missions, made with several layers of a nano-fiber that, while light, molds to the wearer's body shape and hardens protecting them. Only provided rarely to most successful Senior Operatives or higher. This uniform allows you to walk quietly and crawl through vents with ALT-CLICK. To change the variant of the suit, ALT-RIGHTCLICK on it."
	icon = 'ntf_modular/icons/obj/clothing/uniforms/uniforms.dmi'
	icon_state = "sneak"
	armor_protection_flags = CHEST|GROIN|LEGS|ARMS|HANDS|FEET
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 10, BIO = 15, FIRE = 15, ACID = 15)
	var/variant = 1
	worn_icon_list = list(slot_w_uniform_str = 'ntf_modular/icons/mob/clothing/uniforms/marine_uniforms.dmi')
	has_sensor = 2
	adjustment_variants = list()

/obj/item/clothing/under/marine/sneaking/equipped(mob/user, i_clothing)
	. = ..()
	ADD_TRAIT(user, TRAIT_CAN_VENTCRAWL, ARMOR_TRAIT)
	ADD_TRAIT(user, TRAIT_LIGHT_STEP, ARMOR_TRAIT)

/obj/item/clothing/under/marine/sneaking/unequipped(mob/unequipper, i_clothing)
	. = ..()
	REMOVE_TRAIT(unequipper, TRAIT_CAN_VENTCRAWL, ARMOR_TRAIT)
	REMOVE_TRAIT(unequipper, TRAIT_LIGHT_STEP, ARMOR_TRAIT)

/obj/item/clothing/under/marine/sneaking/AltRightClick(mob/user)
	. = ..()
	icon = 'ntf_modular/icons/obj/clothing/uniforms/uniforms.dmi'
	worn_icon_list = list(slot_w_uniform_str = 'ntf_modular/icons/mob/clothing/uniforms/marine_uniforms.dmi')
	variant ++
	if(variant == 7)
		variant = 1
	if(variant == 2 || variant == 3)
		variant = 4
	if(variant == 6)
		variant = 1
	switch(variant)
		if(1)
			name = "NTF Infiltration Uniform"
			desc = "An extremely expensive sneaking suit created by an Ninetails Corporation for high risk stealth missions, made with several layers of a nano-fiber that, while light, molds to the wearer's body shape and hardens protecting them. Only provided rarely to most successful Senior Operatives or higher. This uniform allows you to walk quietly and crawl through vents with ALT-CLICK. To change the variant of the suit, ALT-CLICK on it."
			icon_state = "sneak"
		if(4)
			name = "executive suit"
			desc = "An extremely expensive looking formal uniform that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
			icon_state = "sneak_suit"
		if(5)
			name = "executive suit"
			desc = "An extremely expensive looking formal uniform with a short, side split skirt that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
			icon_state = "sneak_suitskirt"
	update_icon()
	update_clothing_icon()

/obj/item/clothing/under/marine/sneaking/armoredsuit
	name = "executive suit"
	desc = "An extremely expensive looking formal uniform with a short, side split skirt that seems to have toughened, kevlar or maybe another material fabric... Reminds you of john wick's suit but nowhere near as bulletproof."
	soft_armor = list(MELEE = 10, BULLET = 20, LASER = 10, ENERGY = 10, BOMB = 10, BIO = 15, FIRE = 15, ACID = 15)
	icon_state = "sneak_suitskirt"
