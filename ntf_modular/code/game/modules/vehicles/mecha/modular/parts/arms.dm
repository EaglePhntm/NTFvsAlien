/**
 * Exosuit arms. Give a hand hardpoint, punch damage and tool speed.
 * Arms come one at a time and are ambidextrous: each goes on whichever side it's fitted to (the
 * side the fitter aims at, or a prompt) and gives that side's hand. An exosuit can have two arms
 * (they needn't match), one, or none.
 */
/obj/item/mech_part/arms
	part_armor = list(MELEE = 20, BULLET = 15, LASER = 10, ENERGY = 10, BOMB = 10)
	name = "exosuit arm"
	icon_state = "loader_arms"
	pixel_y = -12
	w_class = WEIGHT_CLASS_BULKY
	paired = FALSE
	on_mech_icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	power_use = 5
	/// Damage dealt by the exosuit's punches with this arm.
	var/melee_damage = 20
	/// Delay in deciseconds between arm actions (punches, tool use).
	var/action_delay = 15
	/// Sprite prefix in mech_parts_extra.dmi, drawn as "[single_state]_left" or "_right".
	var/single_state = "loader_arms"

/obj/item/mech_part/arms/get_hardpoints()
	if(paired)
		return list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND)
	switch(side)
		if(MECH_SIDE_LEFT)
			return list(HARDPOINT_LEFT_HAND)
		if(MECH_SIDE_RIGHT)
			return list(HARDPOINT_RIGHT_HAND)
	return list()

// A loose arm (no side yet) is drawn as a left arm.
/obj/item/mech_part/arms/get_mech_state()
	if(single_state)
		return "[single_state]_[side || MECH_SIDE_LEFT]"
	return ..()

/// TRUE if the arm can be used: not wrecked.
/obj/item/mech_part/arms/proc/is_functional()
	return !is_wrecked()

/// Delay in deciseconds between this arm's actions.
/obj/item/mech_part/arms/proc/get_action_delay()
	return max(2, action_delay)

/// TRUE if this arm works and holds the exosuit's `hardpoint` hand.
/obj/item/mech_part/arms/proc/covers_side(hardpoint)
	return is_functional() && (hardpoint in get_hardpoints())


/**
 * Manipulators built into a chassis (see /obj/item/mech_part/chassis/var/integrated_arms_type).
 * One part for both hands. Drawn as part of the chassis sprite, and can't be taken off; they come
 * and go with the chassis.
 */
/obj/item/mech_part/arms/integrated
	name = "integrated manipulators"
	paired = TRUE
	integrated = TRUE
	single_state = null
	power_use = 0 // Built into the chassis, which powers them.

/obj/item/mech_part/arms/integrated/get_mech_image(state_suffix = "", painted = TRUE, broken = FALSE)
	return null

/obj/item/mech_part/arms/integrated/crawler
	part_armor = list(MELEE = 75, BULLET = 70, LASER = 70, ENERGY = 15, BOMB = 45)
	name = "crawler claws"
	gender = PLURAL
	exosuit_desc_string = "a pair of built-in claws"
	desc = "The crawler chassis's own heavy claws."
	icon_state = "heavy_arms"
	power_use = POWER_USAGE_MED
	action_delay = 15
	melee_damage = 35
	max_damage = 150

/obj/item/mech_part/arms/powerloader
	part_armor = list(MELEE = 50, BULLET = 10, LASER = 10, ENERGY = 10, BOMB = 15)
	name = "exosuit arm"
	exosuit_desc_string = "a heavy-duty industrial lifter"
	desc = "A heavy-duty industrial manipulator that lets you poke untold dangers from the relative safety of your cockpit. Fits either side of an exosuit."
	action_delay = 15
	melee_damage = 20
	max_damage = 75
	power_use = POWER_USAGE_MED
	single_state = "loader_arms"

/obj/item/mech_part/arms/light
	part_armor = list(MELEE = 40, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 10)
	name = "light arm"
	exosuit_desc_string = "a lightweight, segmented manipulator"
	desc = "As flexible as it is fragile, this manipulator can follow a pilot's movements in close to real time. Fits either side of an exosuit."
	icon_state = "light_arms"
	action_delay = 10
	melee_damage = 30 // make it do less structural
	max_damage = 50
	power_use = POWER_USAGE_LOW
	single_state = "light_arms"

/obj/item/mech_part/arms/heavy
	part_armor = list(MELEE = 80, BULLET = 70, LASER = 50, ENERGY = 20, BOMB = 50)
	name = "heavy arm"
	exosuit_desc_string = "a super-heavy reinforced manipulator"
	desc = "Built to keep working long after anything else would have fallen apart. It can take a beating, and it can give one. Fits either side of an exosuit."
	icon_state = "heavy_arms"
	action_delay = 20
	melee_damage = 30
	max_damage = 150
	power_use = POWER_USAGE_MED
	single_state = "heavy_arms"

/obj/item/mech_part/arms/combat
	part_armor = list(MELEE = 75, BULLET = 50, LASER = 40, ENERGY = 10, BOMB = 30)
	name = "combat arm"
	exosuit_desc_string = "a flexible, advanced manipulator"
	desc = "A fast, precise manipulator built to keep a weapon on target. Fits either side of an exosuit."
	icon_state = "combat_arms"
	action_delay = 10
	melee_damage = 20
	max_damage = 100
	power_use = POWER_USAGE_MED
	single_state = "combat_arm"
