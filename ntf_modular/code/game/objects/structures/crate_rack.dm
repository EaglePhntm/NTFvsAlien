/*
 * Crate racks, after Shiptest's crate shelves. A rack on castors that stacks crates four high. It can be
 * dragged or towed about, but it sways as it goes, and a loaded one can go over: everything on it comes
 * down on whoever's next to it, and the crates burst open.
 *
 * The spilling is shared with cargo trailers (code/modules/vehicles/cargo_train.dm).
 */

/// How far up each shelf sits, in pixels.
#define CRATE_RACK_SHELF_HEIGHT 10
/// Time to load or unload a crate by hand.
#define CRATE_RACK_USE_TIME (1 SECONDS)
/// Time to stand a fallen rack back up.
#define CRATE_RACK_RIGHT_TIME (5 SECONDS)

/// Scatters `things` from `where`. Stacks may split. Everything thrown does at least a little damage.
/proc/spill_things(list/things, turf/where, reach = 3, speed = 4)
	if(!where)
		return
	var/thrown = 0
	for(var/atom/movable/thing as anything in things)
		if(QDELETED(thing) || iseffect(thing))
			continue
		thing.forceMove(where)
		if(isliving(thing))
			var/mob/living/passenger = thing
			passenger.apply_damage(rand(5, 15), BRUTE, updating_health = TRUE)
			passenger.Knockdown(3 SECONDS)
		if(thing.anchored || ++thrown > SPILL_MAX_THROWN)
			continue
		var/obj/item/stack/stack = thing
		if(istype(stack) && stack.get_amount() > 1 && prob(SPILL_SPLIT_CHANCE))
			var/share = rand(1, stack.get_amount() - 1)
			if(stack.use(share))
				var/obj/item/stack/other_half = new stack.type(where, share)
				hurl(other_half, get_spill_target(where, reach), reach, speed, SPILLED_ITEM_DAMAGE)
		hurl(thing, get_spill_target(where, reach), reach, speed, SPILLED_ITEM_DAMAGE)

/// Somewhere within `reach` of `where`, but not the same tile.
/proc/get_spill_target(turf/where, reach)
	var/turf/target = where
	for(var/i in 1 to 5)
		target = locate(clamp(where.x + rand(-reach, reach), 1, world.maxx), clamp(where.y + rand(-reach, reach), 1, world.maxy), where.z)
		if(target != where)
			return target
	return get_step(where, pick(GLOB.alldirs)) || where

/// Bursts open, locked or welded or not, and throws what's in it around.
/obj/structure/closet/proc/crash_open()
	if(opened || QDELETED(src))
		return
	var/turf/here = get_turf(src)
	if(!here)
		return
	var/list/stuff = contents.Copy()
	bust_open()
	if(!opened)
		break_open()
	visible_message(span_warning("[src] bursts open!"))
	playsound(src, 'sound/effects/metal_crash.ogg', 50, TRUE)
	spill_things(stuff, here)

/// Falls on `where` from a height, in the way of `crusher`: hurts and pins whoever's there.
/proc/crush_people(turf/where, atom/movable/crusher, damage)
	for(var/mob/living/victim in where)
		if(victim.status_flags & (INCORPOREAL|GODMODE))
			continue
		victim.visible_message(span_danger("[crusher] crashes down onto [victim]!"), span_userdanger("[crusher] crashes down onto you!"))
		playsound(victim, 'sound/effects/bone_break1.ogg', 50, TRUE)
		victim.take_overall_damage(damage, BRUTE, MELEE, FALSE, FALSE, TRUE, 0, 3)
		if(QDELETED(victim))
			continue
		if(victim.mob_size < MOB_SIZE_BIG)
			victim.Paralyze(2 SECONDS)
			victim.Knockdown(4 SECONDS)
	for(var/obj/vehicle/sealed/mecha/modular/mech in where)
		mech.take_damage(damage, BRUTE, MELEE)
		if(!QDELETED(mech))
			mech.take_impact(crusher, 5, get_dir(mech, crusher))

/obj/structure/crate_rack
	name = "crate rack"
	desc = "A tall steel rack on castors, for stacking crates. Top-heavy when it's loaded."
	icon = 'ntf_modular/icons/obj/structures/crate_rack.dmi'
	icon_state = "shelf_base"
	density = TRUE
	anchored = FALSE
	max_integrity = 200
	layer = BELOW_OBJ_LAYER
	hit_sound = 'sound/effects/metalhit.ogg'
	resistance_flags = XENO_DAMAGEABLE
	coverage = 40
	/// Crates on it, bottom shelf first.
	var/list/obj/structure/closet/crate/crates = list()
	/// It's fallen over.
	var/toppled = FALSE

/obj/structure/crate_rack/Initialize(mapload)
	. = ..()
	update_appearance()
	if(mapload)
		return INITIALIZE_HINT_LATELOAD

/obj/structure/crate_rack/LateInitialize()
	. = ..()
	for(var/obj/structure/closet/crate/crate in loc)
		load_crate(crate)

/obj/structure/crate_rack/Destroy()
	var/turf/here = get_turf(src)
	for(var/obj/structure/closet/crate/crate as anything in crates)
		if(here && !QDELETED(crate))
			crate.forceMove(here)
	crates.Cut()
	return ..()

/obj/structure/crate_rack/examine(mob/user)
	. = ..()
	if(toppled)
		. += span_warning("It has fallen over. You could stand it back up with your hands.")
		return
	if(length(crates))
		. += span_notice("It's holding [english_list(crates)]. Click it with an empty hand to take one down.")
	if(length(crates) < CRATE_RACK_CAPACITY)
		. += span_notice("Drag a crate onto it to load it.")
	. += span_notice("It's [anchored ? "bolted to the floor" : "free to roll"]. A wrench changes that.")

/obj/structure/crate_rack/get_physical_weight()
	. = 800
	for(var/obj/structure/closet/crate/crate as anything in crates)
		. += crate.get_physical_weight()

/obj/structure/crate_rack/update_icon_state()
	. = ..()
	icon_state = toppled ? "shelf_wreck" : "shelf_base"

/obj/structure/crate_rack/update_overlays()
	. = ..()
	if(toppled)
		return
	for(var/shelf in 1 to CRATE_RACK_CAPACITY - 1)
		var/mutable_appearance/tier = mutable_appearance(icon, "shelf_stack", ABOVE_MOB_LAYER + 0.02 * shelf)
		tier.pixel_z = CRATE_RACK_SHELF_HEIGHT * shelf
		. += tier
	var/shelf = 0
	for(var/obj/structure/closet/crate/crate as anything in crates)
		var/mutable_appearance/look = new(crate)
		look.pixel_x = 0
		look.pixel_y = 0
		look.pixel_z = CRATE_RACK_SHELF_HEIGHT * shelf + 1
		look.layer = ABOVE_MOB_LAYER + 0.02 * shelf + 0.01
		look.mouse_opacity = MOUSE_OPACITY_ICON
		. += look
		shelf++

/// Puts `crate` on the next free shelf. Returns TRUE if there was room.
/obj/structure/crate_rack/proc/load_crate(obj/structure/closet/crate/crate)
	if(toppled || length(crates) >= CRATE_RACK_CAPACITY || !istype(crate) || crate.anchored || LAZYLEN(crate.buckled_mobs))
		return FALSE
	if(crate.opened && !crate.close())
		return FALSE
	crate.pulledby?.stop_pulling()
	crate.forceMove(src)
	crates += crate
	update_appearance()
	return TRUE

/// Takes `crate` down onto `where`.
/obj/structure/crate_rack/proc/unload_crate(obj/structure/closet/crate/crate, turf/where)
	if(!(crate in crates) || !where || where.density)
		return FALSE
	crate.forceMove(where)
	return TRUE

/obj/structure/crate_rack/Exited(atom/movable/gone, direction)
	. = ..()
	if(!(gone in crates))
		return
	crates -= gone
	if(!QDELING(src))
		update_appearance()

/obj/structure/crate_rack/MouseDrop_T(atom/movable/dropping, mob/user)
	. = ..()
	if(!istype(dropping, /obj/structure/closet/crate) || !can_be_worked_by(user) || !user.Adjacent(dropping))
		return
	if(toppled || length(crates) >= CRATE_RACK_CAPACITY)
		to_chat(user, span_warning("[src] [toppled ? "has fallen over" : "is full"]."))
		return
	if(do_after(user, CRATE_RACK_USE_TIME, NONE, dropping, BUSY_ICON_GENERIC) && Adjacent(dropping) && load_crate(dropping))
		user.visible_message(span_notice("[user] loads [dropping] onto [src]."), span_notice("You load [dropping] onto [src]."))
		playsound(src, 'sound/effects/metalhit.ogg', 25, TRUE)

/obj/structure/crate_rack/proc/can_be_worked_by(mob/living/user)
	return isliving(user) && !user.incapacitated() && !isxeno(user) && Adjacent(user)

/obj/structure/crate_rack/attack_hand(mob/living/user)
	. = ..()
	if(. || !can_be_worked_by(user))
		return
	if(toppled)
		user.visible_message(span_notice("[user] starts standing [src] back up."), span_notice("You start standing [src] back up."))
		if(do_after(user, CRATE_RACK_RIGHT_TIME, NONE, src, BUSY_ICON_GENERIC))
			set_toppled(FALSE)
		return TRUE
	if(!length(crates))
		return
	var/obj/structure/closet/crate/picked = length(crates) == 1 ? crates[1] : modular_mech_pick(user, src, crates.Copy())
	if(!picked || !can_be_worked_by(user) || !do_after(user, CRATE_RACK_USE_TIME, NONE, src, BUSY_ICON_GENERIC))
		return TRUE
	if(unload_crate(picked, get_turf(user)))
		user.visible_message(span_notice("[user] takes [picked] down from [src]."), span_notice("You take [picked] down from [src]."))
	return TRUE

/obj/structure/crate_rack/wrench_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(toppled || !tool.use_tool(src, user, 2 SECONDS, volume = 50))
		return
	anchored = !anchored
	user.visible_message(span_notice("[user] [anchored ? "bolts [src] to the floor" : "unbolts [src]"]."), span_notice("You [anchored ? "bolt [src] to the floor" : "unbolt [src], so it can roll"]."))

/obj/structure/crate_rack/welder_act(mob/living/user, obj/item/tool)
	. = TRUE
	if(length(crates))
		to_chat(user, span_warning("Unload [src] first."))
		return
	if(!tool.use_tool(src, user, 4 SECONDS, 2, 50) || length(crates))
		return
	deconstruct(TRUE)

/obj/structure/crate_rack/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	if(length(crates))
		spill_crates(pick(GLOB.cardinals))
	new /obj/item/stack/sheet/metal(drop_location(), disassembled ? 5 : 2)
	return ..()

// An exosuit's clamp can load and unload it.
/obj/structure/crate_rack/accept_from_clamp(atom/movable/thing)
	return load_crate(thing)

/obj/structure/crate_rack/get_clamp_cargo()
	return length(crates) ? crates[length(crates)] : null

/*
 * Swaying and falling.
 */

/obj/structure/crate_rack/Moved(atom/old_loc, movement_dir, forced, list/old_locs)
	var/turned = movement_dir && last_move && last_move != movement_dir
	. = ..()
	if(toppled || !length(crates) || !isturf(loc) || !isturf(old_loc) || get_dist(old_loc, loc) != 1)
		return
	wobble()
	var/chance = CRATE_RACK_TIP_CHANCE * length(crates)
	// Swinging round corners is what does it. Someone walking it along by hand can steady it.
	if(turned)
		chance *= 3
	if(ishuman(pulledby))
		chance *= 0.5
	if(prob(chance))
		tip_over(movement_dir ? turn(movement_dir, pick(90, -90)) : null)

/// Sways from side to side.
/obj/structure/crate_rack/proc/wobble(strength = 1)
	var/lean = (2 + length(crates)) * strength * pick(-1, 1)
	animate(src, transform = matrix().Turn(lean), time = 0.15 SECONDS, easing = SINE_EASING, flags = ANIMATION_END_NOW)
	animate(transform = matrix().Turn(-lean), time = 0.3 SECONDS, easing = SINE_EASING)
	animate(transform = matrix(), time = 0.15 SECONDS, easing = SINE_EASING)

// Heavy things knock it over.
/obj/structure/crate_rack/hitby(atom/movable/AM, speed = 5)
	. = ..()
	take_knock(AM.get_physical_weight() * speed / 5, AM.dir)

/obj/structure/crate_rack/Bumped(atom/movable/AM)
	. = ..()
	if(isvehicle(AM))
		take_knock(AM.get_physical_weight() / 2, AM.dir)

/obj/structure/crate_rack/proc/take_knock(weight, knock_dir)
	if(toppled || QDELETED(src) || weight < 150)
		return
	wobble(1.5)
	if(prob(clamp(weight / get_physical_weight() * 50, 0, 90)))
		tip_over(knock_dir)

/obj/structure/crate_rack/ex_act(severity)
	. = ..()
	if(!QDELETED(src) && prob((EXPLODE_WEAK - severity) * 30))
		tip_over(pick(GLOB.cardinals))

/obj/structure/crate_rack/proc/set_toppled(new_state)
	toppled = new_state
	density = !toppled
	update_appearance()

/// Falls over towards `fall_dir`, with everything on it.
/obj/structure/crate_rack/proc/tip_over(fall_dir)
	if(toppled || !isturf(loc))
		return FALSE
	fall_dir ||= pick(GLOB.cardinals)
	if(ISDIAGONALDIR(fall_dir))
		fall_dir &= pick(NORTH|SOUTH, EAST|WEST)
	var/turf/falls_on = get_step(src, fall_dir)
	if(!falls_on || falls_on.density)
		fall_dir = REVERSE_DIR(fall_dir)
		falls_on = get_step(src, fall_dir)
	if(!falls_on || falls_on.density)
		return FALSE // Wedged between two walls.
	pulledby?.stop_pulling()
	anchored = FALSE
	visible_message(span_danger("[src] topples over!"), blind_message = span_hear("You hear a tremendous crash!"))
	playsound(src, 'sound/effects/bang.ogg', 70, TRUE)
	log_game("[src] fell over at [AREACOORD(src)] with [length(crates)] crates.")
	crush_people(falls_on, src, CRATE_RACK_CRUSH_DAMAGE + CRATE_RACK_CRUSH_PER_CRATE * length(crates))
	spill_crates(fall_dir)
	set_toppled(TRUE)
	forceMove(falls_on)
	return TRUE

/// Everything on it flies off towards `fall_dir` and bursts open.
/obj/structure/crate_rack/proc/spill_crates(fall_dir)
	var/turf/here = get_turf(src)
	var/height = 0
	for(var/obj/structure/closet/crate/crate as anything in crates.Copy())
		height++
		crate.forceMove(here)
		drop_crate(crate, fall_dir, height)

/// `crate` falls towards `fall_dir` from `height` crates up, and bursts open where it lands.
/proc/drop_crate(obj/structure/closet/crate/crate, fall_dir, height = 1)
	var/turf/here = get_turf(crate)
	var/turf/target = here
	// The higher it was, the further out it lands.
	for(var/i in 1 to clamp(height, 1, 3))
		target = get_step(target, i == 1 ? fall_dir : pick(fall_dir, turn(fall_dir, 45), turn(fall_dir, -45))) || target
	hurl(crate, target, height + 1, 4, 25 + 5 * height)
	addtimer(CALLBACK(crate, TYPE_PROC_REF(/obj/structure/closet, crash_open)), 0.4 SECONDS)

/// Puts `thing`, held by an exosuit's clamp, on or in this. Returns TRUE if it took it.
/obj/proc/accept_from_clamp(atom/movable/thing)
	return FALSE

/// What an exosuit's clamp would lift off this, or null.
/obj/proc/get_clamp_cargo()
	return null

/obj/item/stack/sheet/metal/get_main_recipes()
	. = ..()
	var/static/datum/stack_recipe/rack_recipe = new("crate rack", /obj/structure/crate_rack, 10, time = 8 SECONDS, crafting_flags = CRAFT_CHECK_DENSITY | CRAFT_ONE_PER_TURF | CRAFT_ON_SOLID_GROUND, skill_req = SKILL_CONSTRUCTION_METAL)
	. += rack_recipe

#undef CRATE_RACK_SHELF_HEIGHT
#undef CRATE_RACK_USE_TIME
#undef CRATE_RACK_RIGHT_TIME
