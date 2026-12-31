/**
 * Resin walls that sisters push around, together with the ones they touch.
 * Ported from CM-SS13, code/game/turfs/walls/wall_types.dm (AGPL v3).
 */
/// Most walls that move as one
#define MAX_SHIFTING_WALLS 7

/obj/structure/xeno/movable_wall
	name = "shifting resin wall"
	desc = "A resin wall that can shift about."
	icon = 'ntf_modular/icons/cmss13/joined_resin.dmi'
	icon_state = "resin-0"
	base_icon_state = "resin"
	max_integrity = 200
	density = TRUE
	opacity = TRUE
	anchored = TRUE
	xeno_structure_flags = IGNORE_WEED_REMOVAL
	COOLDOWN_DECLARE(push_cooldown)

/obj/structure/xeno/movable_wall/Initialize(mapload, _hivenumber)
	. = ..()
	update_joins(TRUE)

/obj/structure/xeno/movable_wall/Destroy()
	var/turf/old_turf = loc
	. = ..()
	for(var/obj/structure/xeno/movable_wall/neighbour in range(1, old_turf))
		neighbour.update_joins()

/// Picks the sprite that joins up with the shifting walls around us
/obj/structure/xeno/movable_wall/proc/update_joins(update_neighbours = FALSE)
	var/static/list/direction_bits = list("[NORTH]" = 1, "[SOUTH]" = 2, "[EAST]" = 4, "[WEST]" = 8, "[NORTHEAST]" = 16, "[SOUTHEAST]" = 32, "[SOUTHWEST]" = 64, "[NORTHWEST]" = 128)
	var/junction = 0
	for(var/direction in GLOB.cardinals)
		if(joined_wall_in(direction))
			junction |= direction_bits["[direction]"]
	for(var/direction in GLOB.diagonals)
		// A corner only counts if both of its sides are joined, same as smoothing does.
		if((junction & NSCOMPONENT(direction)) && (junction & EWCOMPONENT(direction)) && joined_wall_in(direction))
			junction |= direction_bits["[direction]"]
	icon_state = "[base_icon_state]-[junction]"
	if(!update_neighbours)
		return
	for(var/obj/structure/xeno/movable_wall/neighbour in orange(1, src))
		neighbour.update_joins()

/obj/structure/xeno/movable_wall/proc/joined_wall_in(direction)
	var/obj/structure/xeno/movable_wall/neighbour = locate() in get_step(src, direction)
	return neighbour?.hivenumber == hivenumber ? neighbour : null

/// Returns all walls that move together with this one
/obj/structure/xeno/movable_wall/proc/get_group()
	. = list(src)
	for(var/i = 1, i <= length(.) && length(.) < MAX_SHIFTING_WALLS, i++)
		var/obj/structure/xeno/movable_wall/wall = .[i]
		for(var/direction in GLOB.cardinals)
			var/obj/structure/xeno/movable_wall/neighbour = wall.joined_wall_in(direction)
			if(neighbour && length(.) < MAX_SHIFTING_WALLS)
				. |= neighbour

/obj/structure/xeno/movable_wall/Bumped(atom/movable/bumper)
	. = ..()
	if(!isxeno(bumper) || !issamexenohive(bumper) || bumper.throwing || !COOLDOWN_FINISHED(src, push_cooldown))
		return
	var/push_direction = get_dir(bumper, src)
	if(ISDIAGONALDIR(push_direction))
		return
	shift(push_direction)

/// Moves the whole group one step. Returns TRUE if it did.
/obj/structure/xeno/movable_wall/proc/shift(push_direction)
	var/list/group = get_group()
	var/on_weeds = FALSE
	for(var/obj/structure/xeno/movable_wall/wall AS in group)
		var/turf/next_turf = get_step(wall, push_direction)
		if(!next_turf || next_turf.density)
			return FALSE
		if(locate(/obj/alien/weeds) in next_turf)
			on_weeds = TRUE
		for(var/atom/movable/obstacle in next_turf)
			if(obstacle in group)
				continue
			if(isliving(obstacle))
				var/mob/living/pushed = obstacle
				if(pushed.stat != DEAD && !step(pushed, push_direction))
					return FALSE
				continue
			if(obstacle.density)
				return FALSE
	if(!on_weeds)
		return FALSE
	var/list/old_neighbours = list()
	for(var/obj/structure/xeno/movable_wall/wall AS in group)
		for(var/obj/structure/xeno/movable_wall/neighbour in orange(1, wall))
			old_neighbours |= neighbour
	for(var/obj/structure/xeno/movable_wall/wall AS in group)
		wall.forceMove(get_step(wall, push_direction))
		COOLDOWN_START(wall, push_cooldown, 0.4 SECONDS)
	for(var/obj/structure/xeno/movable_wall/wall AS in group | old_neighbours)
		wall.update_joins(TRUE)
	return TRUE

/obj/structure/xeno/movable_wall/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if(!issamexenohive(xeno_attacker) || (xeno_attacker.status_flags & INCORPOREAL))
		return ..()
	if(xeno_attacker.a_intent == INTENT_HELP || !do_after(xeno_attacker, 1 SECONDS, NONE, src, BUSY_ICON_GENERIC))
		return
	xeno_attacker.do_attack_animation(src, ATTACK_EFFECT_CLAW)
	playsound(src, SFX_ALIEN_RESIN_BREAK, 25)
	deconstruct(TRUE)

/obj/structure/xeno/movable_wall/thick
	name = "shifting thick resin wall"
	icon = 'ntf_modular/icons/cmss13/joined_thickresin.dmi'
	icon_state = "thickresin-0"
	base_icon_state = "thickresin"
	max_integrity = 300

/obj/structure/xeno/movable_wall/membrane
	name = "shifting resin membrane"
	icon = 'ntf_modular/icons/cmss13/joined_membrane.dmi'
	icon_state = "membrane-0"
	base_icon_state = "membrane"
	max_integrity = 120
	opacity = FALSE
	allow_pass_flags = PASS_GLASS

/obj/structure/xeno/movable_wall/membrane/thick
	name = "shifting thick resin membrane"
	icon = 'ntf_modular/icons/cmss13/joined_thickmembrane.dmi'
	icon_state = "thickmembrane-0"
	base_icon_state = "thickmembrane"
	max_integrity = 240

#undef MAX_SHIFTING_WALLS
