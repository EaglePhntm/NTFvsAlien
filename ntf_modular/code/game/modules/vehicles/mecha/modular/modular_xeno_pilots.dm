/*
 * Xenomorph pilots. Any xeno can climb into a modular exosuit (drag yourself onto it, like anyone
 * else) and work it from the same HUD as a human pilot. The exception is the hivemind, which is only a
 * projection of its core: it returns there as soon as it isn't standing on weeds. If there's a free
 * seat, it doesn't matter who's in the others.
 *
 * - Their own abilities don't work from inside: their hands are at the controls. Slashing does, out of
 *   an open cockpit with HANDS on (modular_reach.dm).
 * - Resisting on harm intent tears the exosuit apart from inside instead of climbing out. If its frame
 *   breaks with a xeno in it, however that happens, it bursts and its parts go flying.
 * - In open and glass cockpits they're drawn shrunk to fit the seat.
 * - The hive's own structures treat an exosuit one of its xenos drives as part of the hive.
 */

/// First column of the xeno's ability buttons while driving: clear of the hardpoint buttons.
#define MECH_XENO_BUTTON_COLUMN 5
/// Ability buttons on a full row, as laid out by get_button_screen_loc().
#define ACTION_BUTTONS_PER_ROW 13
/// Damage a xeno does to the exosuit from inside with each swipe, compared to an ordinary slash.
#define MECH_XENO_TEAR_MULT 1.5
/// Least damage a flung part does to whoever it hits.
#define MECH_BURST_PART_DAMAGE 25

/obj/vehicle/sealed/mecha/modular/can_pilot(mob/pilot)
	return isxeno(pilot) || ..()

/// Why `xeno` can't climb in, or null if it can.
/obj/vehicle/sealed/mecha/modular/proc/get_xeno_entry_problem(mob/living/carbon/xenomorph/xeno)
	if(isxenohivemind(xeno))
		return "This form is only an extension of our core. It can't leave the weeds to sit in a machine."
	if(xeno.status_flags & INCORPOREAL)
		return "We can't climb into [src] like this. We need to be on the ground and solid."
	if(HAS_TRAIT(xeno, TRAIT_BURROWED) || HAS_TRAIT(xeno, TRAIT_IMMOBILE))
		return "We can't climb into [src] while we can't move."
	if(xeno.handcuffed)
		return "We can't climb into [src] while restrained."
	if(xeno.eaten_mob)
		return "There's no room in [src] for us and who we're carrying."
	return null

/obj/vehicle/sealed/mecha/modular/mob_try_enter(mob/entering_mob, mob/user, loc_override = FALSE)
	if(isxeno(entering_mob))
		var/problem = get_xeno_entry_problem(entering_mob)
		if(problem)
			to_chat(entering_mob, span_warning(problem))
			return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/enter_checks(mob/entering_mob, loc_override = FALSE)
	if(isxeno(entering_mob) && get_xeno_entry_problem(entering_mob))
		return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	if(!isxeno(M))
		return
	// Even if it's already inside: getting in calls this twice, and each time the base mech sets its own.
	RegisterSignal(M, COMSIG_LIVING_DO_RESIST, PROC_REF(on_xeno_resist), TRUE)
	if(!.)
		return
	// With an ability selected, every right or shift click would try to use it.
	var/mob/living/carbon/xenomorph/xeno = M
	xeno.selected_ability?.deselect()
	xeno.update_action_buttons()

// The base mech takes the side of whoever got in last. With mixed crews, it stays on its driver's.
/obj/vehicle/sealed/mecha/modular/moved_inside(mob/living/newoccupant, is_passenger = FALSE)
	. = ..()
	if(!. || is_driver(newoccupant))
		return
	for(var/mob/living/driver in return_drivers())
		if(driver.faction == faction)
			return
		faction = driver.faction
		// Some sides share a HUD, so it comes off all of them before going on the right one.
		for(var/side in GLOB.faction_to_data_hud)
			var/datum/atom_hud/old_hud = GLOB.huds[GLOB.faction_to_data_hud[side]]
			old_hud.remove_from_hud(src)
		var/datum/atom_hud/side_hud = GLOB.huds[GLOB.faction_to_data_hud[faction]]
		side_hud?.add_to_hud(src)
		return

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	. = ..()
	LAZYREMOVE(tearing_out, M)
	if(isxeno(M))
		M.update_action_buttons()

/*
 * HUD.
 */

/// The modular exosuit this xeno is driving, or null.
/mob/living/carbon/xenomorph/proc/get_driven_exosuit()
	var/obj/vehicle/sealed/mecha/modular/mech = loc
	return istype(mech) && mech.is_driver(src) ? mech : null

// Xenos have rows of ability buttons, right where the hardpoint buttons go. Move them over.
/mob/living/carbon/xenomorph/update_action_buttons(reload_screen)
	. = ..()
	if(!hud_used || !get_driven_exosuit())
		return
	var/list/buttons = list()
	for(var/datum/action/action as anything in actions)
		if(action.button?.screen_loc)
			buttons += action.button
	if(hud_used.hide_actions_toggle?.screen_loc)
		buttons += hud_used.hide_actions_toggle
	var/per_row = ACTION_BUTTONS_PER_ROW - MECH_XENO_BUTTON_COLUMN
	for(var/i in 1 to length(buttons))
		var/atom/movable/screen/action_button/button = buttons[i]
		button.screen_loc = button.get_button_screen_loc(round((i - 1) / per_row) * ACTION_BUTTONS_PER_ROW + MECH_XENO_BUTTON_COLUMN + (i - 1) % per_row + 1)

// Xenos have their night vision button where the damage diagram goes, so it moves down for them.
/obj/vehicle/sealed/mecha/modular/show_hud(mob/viewer)
	. = ..()
	if(!hud_elements || !viewer.client)
		return
	hud_health.screen_loc = isxeno(viewer) ? "EAST-1:28,CENTER-4:9" : initial(hud_health.screen_loc)
	hud_power.screen_loc = isxeno(viewer) ? "EAST-1:24,CENTER-5:23" : initial(hud_power.screen_loc)

/*
 * Drawing them in open and glass cockpits.
 */

/// How big a seated pilot can be drawn: the size of a person's sprite.
#define MECH_XENO_DRAWN_SIZE 32
/// Low-slung ones are seated high enough for their back to reach this, to be seen over the crawler's armour.
#define MECH_XENO_SEATED_TOP 26
/// Room around the xeno's own sprite for overlays that stick out of it.
#define MECH_XENO_DRAWN_MARGIN 32

/// Where the drawn part of a xeno sprite is, by icon and state: list(for each facing, list(left, bottom, right, top)).
GLOBAL_LIST_EMPTY(modular_mech_xeno_bounds)

/proc/modular_mech_get_xeno_bounds(icon_file, icon_state)
	var/key = "[icon_file]-[icon_state]"
	. = GLOB.modular_mech_xeno_bounds[key]
	if(.)
		return
	. = new /list(8)
	for(var/facing in GLOB.cardinals)
		var/icon/sprite = icon(icon_file, icon_state, facing, 1)
		var/left = INFINITY
		var/bottom = INFINITY
		var/right = 0
		var/top = 0
		for(var/x in 1 to sprite.Width())
			for(var/y in 1 to sprite.Height())
				if(!sprite.GetPixel(x, y))
					continue
				left = min(left, x)
				bottom = min(bottom, y)
				right = max(right, x)
				top = max(top, y)
		.[facing] = right ? list(left, bottom, right, top) : list(1, 1, 1, 1)
	GLOB.modular_mech_xeno_bounds[key] = .

/// As modular_mech_flatten(), but shrunk to a person's size. `peeking`: held up so its head is where a
/// person's would be, for cockpits that only show the top of the pilot.
/proc/modular_mech_flatten_xeno(mob/living/carbon/xenomorph/xeno, peeking)
	var/list/frames = new /list(8)
	var/state = modular_mech_drawn_state(xeno.icon, xeno.icon_state)
	if(isnull(state))
		for(var/facing in GLOB.cardinals)
			frames[facing] = icon('icons/blanks/32x32.dmi', "nothing")
		return frames
	var/icon/whole = icon(xeno.icon, state, SOUTH, 1)
	for(var/facing in GLOB.cardinals)
		var/icon/canvas = icon('icons/blanks/32x32.dmi', "nothing")
		canvas.Scale(whole.Width() + MECH_XENO_DRAWN_MARGIN * 2, whole.Height() + MECH_XENO_DRAWN_MARGIN * 2)
		frames[facing] = canvas
	modular_mech_flatten_into(frames, xeno.appearance, null, MECH_XENO_DRAWN_MARGIN - xeno.pixel_x, MECH_XENO_DRAWN_MARGIN - xeno.pixel_y, xeno.plane)
	// The same scale from every side, so it doesn't change size as it turns.
	var/list/bounds = modular_mech_get_xeno_bounds(xeno.icon, state)
	var/biggest = 1
	for(var/facing in GLOB.cardinals)
		var/list/edges = bounds[facing]
		biggest = max(biggest, edges[3] - edges[1] + 1, edges[4] - edges[2] + 1)
	var/scale = min(1, MECH_XENO_DRAWN_SIZE / biggest)
	for(var/facing in GLOB.cardinals)
		var/list/edges = bounds[facing]
		var/icon/drawn = frames[facing]
		drawn.Crop(edges[1] + MECH_XENO_DRAWN_MARGIN, edges[2] + MECH_XENO_DRAWN_MARGIN, edges[3] + MECH_XENO_DRAWN_MARGIN, edges[4] + MECH_XENO_DRAWN_MARGIN)
		if(scale < 1)
			drawn.Scale(max(1, round(drawn.Width() * scale)), max(1, round(drawn.Height() * scale)))
		var/icon/seated = icon('icons/blanks/32x32.dmi', "nothing")
		var/raised = peeking ? MECH_XENO_DRAWN_SIZE - drawn.Height() : max(0, MECH_XENO_SEATED_TOP - drawn.Height())
		seated.Blend(drawn, ICON_OVERLAY, round((MECH_XENO_DRAWN_SIZE - drawn.Width()) / 2) + 1, raised + 1)
		frames[facing] = seated
	return frames

/*
 * Sensors. As for humans (see _core_hooks.dm), but a xeno's own sight isn't worked out afresh on
 * every update, so what the sensors added is taken off again here.
 */

/mob/living/carbon/xenomorph
	/// Looking through an exosuit's sensors.
	var/using_mech_sensors = FALSE
	/// Sight flags the sensors gave that the xeno didn't have.
	var/mech_sensor_sight = NONE

/mob/living/carbon/xenomorph/update_sight()
	. = ..()
	var/obj/vehicle/sealed/mecha/modular/mech = loc
	var/looking = client && istype(mech) && mech.sees_through_sensors(src)
	if(!looking && !using_mech_sensors)
		return
	if(mech_sensor_sight)
		set_sight(sight & ~mech_sensor_sight)
		mech_sensor_sight = NONE
	lighting_color_cutoffs = list(lighting_cutoff_red, lighting_cutoff_green, lighting_cutoff_blue)
	using_mech_sensors = looking
	if(looking)
		mech_sensor_sight = mech.head.vision_flags & ~sight
		mech.head.apply_vision(src)
		return
	clear_fullscreen("modular_mech_lens", 0.3 SECONDS)
	clear_fullscreen("modular_mech_static", 0.3 SECONDS)
	set_light_tint(null)
	sync_lighting_plane_cutoff()

/*
 * Xenos working the exosuit from outside, and from inside with HANDS on.
 */

// No clawing at the exosuit they're sitting in.
/obj/vehicle/sealed/mecha/modular/can_xeno_grab(mob/living/carbon/xenomorph/xeno)
	return !(xeno in occupants) && ..()

/obj/vehicle/sealed/mecha/modular/CtrlClick(mob/user)
	if(isxeno(user) && (user in occupants))
		return
	return ..()

/obj/vehicle/sealed/mecha/modular/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount = xeno_attacker.xeno_caste.melee_damage * xeno_attacker.xeno_melee_damage_modifier, damage_type = BRUTE, armor_type = MELEE, effects = TRUE, armor_penetration = xeno_attacker.xeno_caste.melee_ap, isrightclick = FALSE)
	if((xeno_attacker in occupants) || try_xeno_hatch(xeno_attacker))
		return FALSE
	return ..()

/obj/vehicle/sealed/mecha/modular/attack_larva(mob/living/carbon/xenomorph/larva/larva)
	if((larva in occupants) || try_xeno_hatch(larva))
		return
	return ..()

/// On help intent, a xeno opens and shuts the hatch of an exosuit that's empty or its hive's own, as a
/// person's empty hand does. Returns TRUE if that's what the click was for.
/obj/vehicle/sealed/mecha/modular/proc/try_xeno_hatch(mob/living/carbon/xenomorph/xeno)
	if(xeno.a_intent != INTENT_HELP || is_out_of_reach(xeno) || xeno.handcuffed || (xeno.status_flags & INCORPOREAL) || isxenohivemind(xeno))
		return FALSE
	for(var/mob/living/occupant in occupants)
		if(!xeno.issamexenohive(occupant))
			return FALSE
	set_hatch(!hatch_closed, xeno)
	return TRUE

/*
 * Tearing their way out.
 */

/obj/vehicle/sealed/mecha/modular
	/// Xenos inside that are tearing their way out.
	var/list/tearing_out

/// On harm intent, resisting tears the exosuit apart. Otherwise it climbs out, as the EJECT button does.
/obj/vehicle/sealed/mecha/modular/proc/on_xeno_resist(mob/living/carbon/xenomorph/xeno)
	SIGNAL_HANDLER
	if(LAZYFIND(tearing_out, xeno))
		LAZYREMOVE(tearing_out, xeno)
		to_chat(xeno, span_notice("We stop tearing at [src]."))
		return
	if(xeno.a_intent == INTENT_HARM && xeno.xeno_caste.melee_damage > 0)
		INVOKE_ASYNC(src, PROC_REF(tear_out), xeno)
		return
	INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, resisted_against), xeno)

/obj/vehicle/sealed/mecha/modular/resisted_against(mob/living/user)
	LAZYREMOVE(tearing_out, user)
	return ..()

/// `xeno` claws at the chassis from inside, where there's no armour, until its frame breaks or it stops.
/obj/vehicle/sealed/mecha/modular/proc/tear_out(mob/living/carbon/xenomorph/xeno)
	if(flying)
		to_chat(xeno, span_warning("Not while it's in the air!"))
		return
	LAZYADD(tearing_out, xeno)
	if(is_driver(xeno))
		is_currently_ejecting = TRUE
	playsound(src, 'sound/voice/alien/roar1.ogg', 50, TRUE)
	visible_message(span_danger("[src] lurches as [xeno] starts tearing it apart from the inside!"), blind_message = span_hear("You hear metal being torn apart."))
	to_chat(xeno, span_danger("We start tearing our way out of [src]! Resist again to stop. EJECT climbs out without breaking it, and with the hatch open, so does leaving harm intent."))
	log_message("Being torn apart from inside by [key_name(xeno)].", LOG_MECHA)
	log_combat(xeno, src, "started tearing out of")
	while(do_after(xeno, xeno.xeno_caste.attack_delay, NONE, null, BUSY_ICON_HOSTILE, extra_checks = CALLBACK(src, PROC_REF(can_keep_tearing), xeno), ignore_turf_checks = TRUE))
		tear_from_inside(xeno)
	if(QDELETED(src))
		return
	// The way's open and it has calmed down: straight out, with no climbing.
	if(can_slip_out(xeno))
		to_chat(xeno, span_notice("We slip out through the open [body?.hatch_descriptor || "hatch"]."))
		is_currently_ejecting = FALSE
		mob_exit(xeno, TRUE)
		return
	LAZYREMOVE(tearing_out, xeno)
	if(!xeno.do_actions) // Not if EJECT is what stopped it.
		is_currently_ejecting = FALSE

/obj/vehicle/sealed/mecha/modular/proc/can_keep_tearing(mob/living/carbon/xenomorph/xeno)
	return !QDELETED(src) && LAZYFIND(tearing_out, xeno) && (xeno in occupants) && !flying && !can_slip_out(xeno)

/// TRUE if `xeno` is tearing its way out, but the hatch is open and it's no longer on harm intent.
/obj/vehicle/sealed/mecha/modular/proc/can_slip_out(mob/living/carbon/xenomorph/xeno)
	return LAZYFIND(tearing_out, xeno) && (xeno in occupants) && !xeno.incapacitated(TRUE) && !hatch_closed && xeno.a_intent != INTENT_HARM && !flying && !cockpit_is_pinned()

/// One swipe at the chassis from inside.
/obj/vehicle/sealed/mecha/modular/proc/tear_from_inside(mob/living/carbon/xenomorph/xeno)
	var/half = max_integrity / 2
	var/was_over_half = obj_integrity > half
	playsound(src, SFX_ALIEN_CLAW_METAL, 50, TRUE)
	Shake(3, 2, 0.3 SECONDS)
	pending_hit_zone = BODY_ZONE_CHEST
	take_damage(xeno.xeno_caste.melee_damage * xeno.xeno_melee_damage_modifier * MECH_XENO_TEAR_MULT, BRUTE, null, FALSE)
	pending_hit_zone = null
	if(!QDELETED(src) && was_over_half && obj_integrity <= half)
		playsound(src, 'sound/effects/metal_creaking.ogg', 60, TRUE)
		visible_message(span_danger("Claws punch out through [src]'s hull!"))

/obj/vehicle/sealed/mecha/modular/obj_destruction(damage_amount, damage_type, damage_flag, mob/living/blame_mob)
	var/xeno_inside = FALSE
	for(var/mob/living/carbon/xenomorph/xeno in occupants)
		if(xeno.stat != DEAD)
			xeno_inside = TRUE
	var/turf/here = loc
	if(!xeno_inside || !isturf(here))
		return ..()
	var/list/broke_out = LAZYCOPY(tearing_out)
	var/list/old_wrecks = list()
	for(var/obj/structure/mecha_wreckage/modular/wreck in here)
		old_wrecks += wreck
	. = ..()
	for(var/obj/structure/mecha_wreckage/modular/wreck in here)
		if(!(wreck in old_wrecks))
			wreck.burst_apart()
	// Whoever tore it open lands on their feet.
	for(var/mob/living/carbon/xenomorph/xeno as anything in broke_out)
		xeno.SetParalyzed(0)

/// Flings everything in the wreck in all directions.
/obj/structure/mecha_wreckage/modular/proc/burst_apart()
	var/turf/here = get_turf(src)
	visible_message(span_userdanger("[src] bursts apart, and pieces of it go flying!"), blind_message = span_hear("You hear metal being ripped to pieces!"))
	playsound(here, 'sound/effects/bang.ogg', 80, TRUE)
	playsound(here, 'sound/effects/metal_crash.ogg', 80, TRUE)
	for(var/mob/living/viewer in viewers(5, here))
		shake_camera(viewer, 3, 1)
	var/list/pieces = shuffle(crowbar_salvage)
	crowbar_salvage.Cut()
	for(var/obj/item/piece as anything in pieces)
		piece.forceMove(here)
	qdel(src)
	new /obj/effect/decal/cleanable/blood/oil(here)
	var/list/directions = shuffle(GLOB.alldirs)
	for(var/i in 1 to length(pieces))
		var/obj/item/piece = pieces[i]
		var/direction = directions[(i - 1) % length(directions) + 1]
		var/reach = istype(piece, /obj/item/mech_part/chassis) ? 2 : rand(3, 6)
		if(i <= length(directions))
			splatter_oil(here, direction, rand(1, 3))
		hurl(piece, get_ranged_target_turf(here, direction, reach), reach, 5, MECH_BURST_PART_DAMAGE)

/// A trail of oil on up to `length` tiles from `here`, as far as the first wall.
/obj/structure/mecha_wreckage/modular/proc/splatter_oil(turf/here, direction, length)
	var/turf/spot = here
	for(var/i in 1 to length)
		spot = get_step(spot, direction)
		if(!spot || spot.density)
			return
		new /obj/effect/decal/cleanable/blood/oil/streak(spot)

// Pheromones carry from inside an exosuit, but a xeno only pays for them standing on a turf.
/mob/living/carbon/xenomorph/handle_living_plasma_updates(seconds_per_tick)
	. = ..()
	if(!current_aura || !istype(loc, /obj/vehicle/sealed/mecha/modular))
		return
	var/cost = pheromone_cost * seconds_per_tick * XENO_PER_SECOND_LIFE_MOD
	if(plasma_stored >= cost)
		use_plasma(cost)
		return
	QDEL_NULL(current_aura)
	balloon_alert(src, "no plasma, emitting stopped!")
	if(hive?.living_xeno_ruler == src)
		hive.update_leader_pheromones()

/*
 * The hive's own structures: traps, acid wells, sticky resin and alarms all ask this.
 */

/obj/vehicle/sealed/mecha/modular/get_xeno_hivenumber()
	for(var/mob/living/carbon/xenomorph/pilot in return_drivers())
		return pilot.get_xeno_hivenumber()
	return ..()

// Resin doors open for the pilot, as other doors do.
/obj/vehicle/sealed/mecha/modular/Bump(atom/obstacle)
	var/obj/structure/mineral_door/resin/door = obstacle
	if(istype(door) && !door.open && door.issamexenohive(src))
		for(var/mob/living/carbon/xenomorph/pilot in return_drivers())
			door.try_toggle_state(pilot)
		return
	return ..()

#undef MECH_XENO_BUTTON_COLUMN
#undef ACTION_BUTTONS_PER_ROW
#undef MECH_XENO_TEAR_MULT
#undef MECH_BURST_PART_DAMAGE
#undef MECH_XENO_DRAWN_SIZE
#undef MECH_XENO_SEATED_TOP
#undef MECH_XENO_DRAWN_MARGIN
