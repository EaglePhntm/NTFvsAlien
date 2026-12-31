/*
 * Xenomorph acid on the floor. It eats itself up within seconds, so it never piles up like other liquids do.
 * Acid sprays and spit keep their own damage and duration, and only leave harmless dregs when they run out.
 * The blood of castes with acid blood still burns a little while it fizzles.
 */

/// How long acid lies on the floor before it has fizzled away.
#define XENO_ACID_FIZZLE_TIME (6 SECONDS)
/// How much stepping in fresh acid blood burns. A real acid spray does 14.
#define XENO_ACID_BLOOD_DAMAGE 4
/// The most acid puddles there can be at once.
#define XENO_ACID_LIMIT 300

GLOBAL_LIST_EMPTY(xeno_acid_puddles)

/obj/effect/decal/cleanable/puddle/xeno_acid
	name = "fizzling acid"
	desc = "It hisses and bubbles as it eats itself up."
	color = "#9CD12B"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	/// How much it burns whoever steps in it.
	var/burn_damage = 0

/obj/effect/decal/cleanable/puddle/xeno_acid/Initialize(mapload, new_burn_damage = 0)
	. = ..()
	GLOB.xeno_acid_puddles += src
	var/static/list/connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_cross),
	)
	AddElement(/datum/element/connect_loc, connections)
	burn_damage = new_burn_damage
	fizzle()
	update_appearance(UPDATE_ICON)
	update_neighbours(loc)

/obj/effect/decal/cleanable/puddle/xeno_acid/Destroy()
	GLOB.xeno_acid_puddles -= src
	return ..()

/// Starts fading away, or starts over if more acid was added.
/obj/effect/decal/cleanable/puddle/xeno_acid/proc/fizzle()
	alpha = initial(alpha)
	animate(src, alpha = 0, time = XENO_ACID_FIZZLE_TIME, easing = QUAD_EASING|EASE_IN)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(qdel), src), XENO_ACID_FIZZLE_TIME, TIMER_UNIQUE|TIMER_OVERRIDE)

/obj/effect/decal/cleanable/puddle/xeno_acid/proc/on_cross(datum/source, atom/movable/crosser, oldloc, oldlocs)
	SIGNAL_HANDLER
	if(!burn_damage || !ishuman(crosser) || crosser.throwing || CHECK_MULTIPLE_BITFIELDS(crosser.pass_flags, HOVERING))
		return
	var/mob/living/carbon/human/victim = crosser
	if(victim.stat == DEAD || victim.buckled || HAS_TRAIT(victim, TRAIT_HAULED))
		return
	// Shared with acid sprays, so that standing in both doesn't burn twice.
	if(TIMER_COOLDOWN_RUNNING(victim, COOLDOWN_ACID))
		return
	TIMER_COOLDOWN_START(victim, COOLDOWN_ACID, 1 SECONDS)
	to_chat(victim, span_danger("[src] stings your feet!"))
	INVOKE_ASYNC(victim, TYPE_PROC_REF(/mob/living, apply_damage), burn_damage, BURN, pick(BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT), ACID)

/// Leaves acid on this tile that soon fizzles away.
/turf/proc/leave_fizzling_acid(burn_damage = 0)
	if(!can_hold_puddle())
		return
	var/obj/effect/decal/cleanable/puddle/xeno_acid/acid = locate() in src
	if(acid)
		acid.burn_damage = max(acid.burn_damage, burn_damage)
		acid.fizzle()
		return
	if(length(GLOB.xeno_acid_puddles) >= XENO_ACID_LIMIT)
		return
	new /obj/effect/decal/cleanable/puddle/xeno_acid(src, burn_damage)
	if(prob(25))
		playsound(src, pick('sound/effects/lightfizz.ogg', 'sound/effects/lightfizz2.ogg', 'sound/effects/lightfizz3.ogg'), 15, TRUE, SHORT_SOUND_RANGE)

// ---- Where it comes from ----

/obj/effect/xenomorph/spray/Destroy()
	var/turf/floor = loc
	. = ..()
	if(isturf(floor))
		floor.leave_fizzling_acid()

/mob/living/carbon/xenomorph/add_splatter_floor(turf/T, small_drip, b_color)
	. = ..()
	T ||= get_turf(src)
	if(T?.can_bloody && (xeno_caste.caste_flags & CASTE_ACID_BLOOD))
		T.leave_fizzling_acid(XENO_ACID_BLOOD_DAMAGE)

/mob/living/carbon/xenomorph/spawn_gibs()
	. = ..()
	var/turf/center = get_turf(src)
	if(!center)
		return
	var/burn_damage = (xeno_caste.caste_flags & CASTE_ACID_BLOOD) ? XENO_ACID_BLOOD_DAMAGE : 0
	center.leave_fizzling_acid(burn_damage)
	for(var/direction in CARDINAL_DIRS)
		var/turf/next = get_step(center, direction)
		if(next && prob(70) && !LinkBlocked(center, next, PASS_LOW_STRUCTURE))
			next.leave_fizzling_acid(burn_damage)

#undef XENO_ACID_FIZZLE_TIME
#undef XENO_ACID_BLOOD_DAMAGE
#undef XENO_ACID_LIMIT
