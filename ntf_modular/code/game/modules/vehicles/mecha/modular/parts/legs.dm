/**
 * Exosuit legs. Set speed, turning and footstep sounds.
 * Ordinary legs come one at a time and go on whichever side they're fitted to, so an exosuit has
 * a left and a right leg (they needn't match). Quadlegs, tracks and wheels are one stiff two-in-one unit
 * that fills both sides. One working leg can only hop (slow and unsteady); with none the exosuit
 * sits where it is. Legs are optional.
 */
/obj/item/mech_part/legs
	part_armor = list(MELEE = 50, BULLET = 15, LASER = 10, ENERGY = 10, BOMB = 15)
	name = "exosuit leg"
	paired = FALSE
	icon_state = "loader_legs"
	pixel_y = 12
	power_use = 10
	/// Delay between steps, in deciseconds.
	var/move_delay = 7.5
	/// Delay for turning on the spot, in deciseconds.
	var/turn_delay = 7.5
	/// Most damage taken from falling down a z-level. 0 means falls are harmless.
	var/max_fall_damage = 90
	/// Can move diagonally.
	var/allow_diagonal = FALSE
	/// Percent chance to stay upright when something tries to topple the exosuit, before width.
	var/stability = 40
	/// How wide the legs stand, 1-3. Wider legs hold up a wider chassis. See MECH_STABILITY_PER_WIDTH.
	var/footprint = 2
	/// Damaged legs can stumble and topple the exosuit. Off for legs that can't trip, like tracks.
	var/trips_when_damaged = TRUE
	/// How much grip the legs get when hauling on a towline: pulling power and footing, per unit of mass.
	var/tow_traction = 1
	/// Braced wide enough that being dragged by a towline doesn't knock the exosuit over.
	var/tow_braced = FALSE
	/// Can be locked in place from the settings menu, to hold firm against a towline.
	var/can_lock = FALSE
	/// Heavy equipment doesn't slow these legs down (tracks).
	var/ignores_load = FALSE
	/// Supports stepping in the new direction on the same step it turns.
	var/pivot_turn = FALSE
	var/step_sound = 'sound/mecha/mechstep.ogg'
	var/turn_sound = 'sound/mecha/mechturn.ogg'

/// TRUE if the legs can move the exosuit at all.
/obj/item/mech_part/legs/proc/is_functional()
	return !is_wrecked()

/// Step delay in deciseconds, including damage.
/obj/item/mech_part/legs/proc/get_move_delay()
	. = move_delay
	if(damage_state >= MECH_PART_DAMAGED_BAD)
		. *= 2
	else if(damage_state == MECH_PART_DAMAGED)
		. *= 1.25
	. = max(1, .)

/// Turn delay in deciseconds, including damage.
/obj/item/mech_part/legs/proc/get_turn_delay()
	. = turn_delay
	if(damage_state >= MECH_PART_DAMAGED_BAD)
		. *= 2
	. = max(1, .)

// A single leg is the pair's sprite with the other side cut away.
/obj/item/mech_part/legs/get_mech_image(state_suffix = "", painted = TRUE, broken = FALSE)
	if(paired || !side || state_suffix)
		return ..()
	var/state = get_mech_state()
	var/icon_file = on_mech_icon
	if(broken || is_wrecked())
		var/broken_state = get_broken_state()
		if(broken_state)
			state = broken_state
			icon_file = MECH_PARTS_EXTRA_ICON
	if(!modular_mech_overlay_exists(icon_file, state))
		return null
	return get_modular_mech_half_image(state, icon_file, side, painted ? color : null, painted ? decal : null, "[icon_state]_mask")

/obj/item/mech_part/legs/powerloader
	part_armor = list(MELEE = 50, BULLET = 15, LASER = 15, ENERGY = 10, BOMB = 10)
	name = "exosuit leg"
	exosuit_desc_string = "a reinforced hydraulic leg"
	desc = "Wide-set and stable, but not particularly fast. Fits either side of an exosuit."
	power_use = POWER_USAGE_MED
	max_damage = 75
	move_delay = 4.5
	turn_delay = 4.5
	power_use = POWER_USAGE_LOW
	step_sound = 'sound/mecha/powerloader_step.ogg'
	turn_sound = 'sound/mecha/powerloader_turn2.ogg'
	stability = 55
	footprint = 3

/obj/item/mech_part/legs/light
	part_armor = list(MELEE = 40, BULLET = 5, LASER = 5, ENERGY = 5, BOMB = 0)
	name = "light leg"
	exosuit_desc_string = "a flexible electromechanic leg"
	desc = "Built from lightweight, flexible polymers. It can take a long fall without damage, as long as the exosuit lands on its feet. Fits either side of an exosuit."
	icon_state = "light_legs"
	move_delay = 1.5
	turn_delay = 3
	max_damage = 25
	power_use = POWER_USAGE_TINY
	max_fall_damage = 0
	turn_sound = 'sound/mecha/mechmove01.ogg'
	stability = 20
	jump_agility = 4
	pivot_turn = TRUE
	footprint = 1

/obj/item/mech_part/legs/heavy
	part_armor = list(MELEE = 80, BULLET = 70, LASER = 50, ENERGY = 15, BOMB = 50)
	name = "heavy leg"
	exosuit_desc_string = "a heavy hydraulic leg"
	desc = "An oversized actuator struggles to move this armoured leg. Fits either side of an exosuit."
	icon_state = "heavy_legs"
	move_delay = 7.5
	turn_delay = 6
	max_damage = 100
	power_use = POWER_USAGE_MED
	stability = 60
	footprint = 2

/obj/item/mech_part/legs/combat
	part_armor = list(MELEE = 75, BULLET = 50, LASER = 40, ENERGY = 10, BOMB = 30)
	name = "combat leg"
	exosuit_desc_string = "a sleek hydraulic leg"
	desc = "A fast, sure-footed leg for front-line exosuits. Fits either side of an exosuit."
	icon_state = "combat_legs"
	move_delay = 4.5
	turn_delay = 3
	max_damage = 75
	power_use = POWER_USAGE_MED
	turn_sound = 'sound/mecha/mechmove03.ogg'
	stability = 40
	jump_agility = 3
	footprint = 2

/*
 * Two-in-one: a single stiff unit that fills both sides. Hit, wrecked and shot off as one.
 */

/obj/item/mech_part/legs/spider
	part_armor = list(MELEE = 50, BULLET = 50, LASER = 50, ENERGY = 10, BOMB = 30)
	name = "quadlegs"
	gender = PLURAL
	exosuit_desc_string = "hydraulic quadlegs"
	desc = "Four hydraulic legs on one rigid frame. More leg per leg than anything else on the market. Takes up both sides of an exosuit."
	icon_state = "spiderlegs"
	paired = TRUE
	max_damage = 100
	move_delay = 4.5
	turn_delay = 1.5
	power_use = POWER_USAGE_LOW
	allow_diagonal = TRUE
	turn_sound = 'sound/mecha/mechmove03.ogg'
	stability = 70
	jump_agility = 3
	pivot_turn = TRUE
	crawls = TRUE
	footprint = 3
	tow_traction = 1.5
	tow_braced = TRUE
	can_lock = TRUE

/obj/item/mech_part/legs/tracks
	part_armor = list(MELEE = 90, BULLET = 70, LASER = 60, ENERGY = 15, BOMB = 50)
	name = "tracks"
	gender = PLURAL
	exosuit_desc_string = "armored tracks"
	desc = "A classic brought back. These armoured tracks shrug off most damage and keep top speed under any load. Watch out for corners. Takes up both sides of an exosuit."
	icon_state = "tracks"
	paired = TRUE
	max_damage = 200
	move_delay = 1.5
	turn_delay = 7.5
	power_use = POWER_USAGE_MED
	step_sound = 'sound/mecha/engine.ogg'
	turn_sound = 'sound/mecha/mechmove04.ogg'
	stability = 75
	footprint = 3
	trips_when_damaged = FALSE
	tow_traction = 2
	tow_braced = TRUE
	can_lock = TRUE
	ignores_load = TRUE

/obj/item/mech_part/legs/wheels
	part_armor = list(MELEE = 60, BULLET = 40, LASER = 35, ENERGY = 10, BOMB = 30)
	name = "wheels"
	gender = PLURAL
	exosuit_desc_string = "a wheeled truck base"
	desc = "The bottom half of a truck, more or less. Quicker, nimbler and easier on the cell than tracks, and set wide enough to be hard to tip, but the tyres don't take much punishment or grip the ground as well. Takes up both sides of an exosuit."
	icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	icon_state = "wheels"
	on_mech_icon = 'ntf_modular/icons/mecha/modular/mech_parts_extra.dmi'
	pixel_x = -8
	pixel_y = 0
	paired = TRUE
	max_damage = 110
	move_delay = 1
	turn_delay = 2
	power_use = POWER_USAGE_LOW
	step_sound = 'sound/mecha/engine.ogg'
	turn_sound = 'sound/mecha/mechmove04.ogg'
	stability = 80
	footprint = 3
	trips_when_damaged = FALSE
	pivot_turn = TRUE
	tow_traction = 1.2
	tow_braced = TRUE
	can_lock = TRUE
	ignores_load = TRUE
