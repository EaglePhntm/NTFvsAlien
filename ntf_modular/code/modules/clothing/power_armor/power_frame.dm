/*
 * Power armor: the powered frame systems of NTF's exoskeletons.
 *
 * Every exoskeleton (the XM-02 frame, FleckTex WY-01, CrashCore MT/P, NT powered, G0-0N and the
 * Jaeger Mk.II family) carries a /datum/power_frame. The frame:
 * - needs a power cell (one comes fitted) and drains it while worn,
 * - gives a little armor of its own on top of whatever plating is fitted,
 * - catches its wearer when something tries to knock them over, which costs power and leaves the gyros
 *   recovering, during which anything can topple it. Bigger attackers cost more of both, and big
 *   xenos can't be stopped at all (catch_strike()),
 * - stops aggressive grabs while powered, except by big xenos, Warriors from the side or behind, or
 *   any xeno once the wearer is down,
 * - is very hard to get up in while a xeno is dragging it, and can't get up with one standing on top
 *   (power_frame_effects.dm, power_frame_hooks.dm),
 * - can't be handcuffed while its wearer stands, but without power it's easy to shove over and cuff,
 * - has a standard independent shoulder lamp, alarms, a HUD integrity doll, and trips on bad footing
 *   when its legs are damaged.
 *
 * Its handling is set at a baseline and changed by what's fitted: the heavier the plating (the
 * suit's slowdown), the slower it gets up, the clumsier it is on bad footing and the more power it uses.
 *
 * Body sections (torso, arms, legs) take their plating from the jaeger chest, arm and leg plates
 * (the Jaeger Mk.II comes with its own fitted). Plating soaks hits up to a damage threshold and wears down
 * as it does; damaged plating can malfunction and broken plating protects less. See power_frame_sections.dm.
 *
 * It goes on and off like any armor, with a POWER_ARMOR_SEAL_TIME delay. Double-clicking a frame or
 * dragging yourself onto it puts it on too.
 */
/datum/power_frame
	/// The exoskeleton this is the frame of.
	var/obj/item/clothing/suit/modular/suit
	/// Who is wearing it.
	var/mob/living/carbon/human/wearer
	var/obj/item/cell/cell
	/// Body sections by name.
	var/list/sections = list()
	var/panel_open = FALSE

	/// world.time an EMP's effects run out.
	var/emp_until = 0
	var/emp_timer
	var/was_powered = FALSE
	var/last_wearer_move = 0
	var/step_count = 0
	/// How hard the last hit on the wearer tries to knock them over (POWER_ARMOR_STRIKE_*).
	var/hit_strength
	/// ref() of the attacker, only to tell attackers in the same tick apart.
	var/hit_ref
	var/hit_kind
	var/hit_time = -1
	/// world.time the gyros have recovered from the last strike they caught.
	var/recover_until = 0
	/// Who or what they last caught the wearer from, and when.
	var/caught_striker
	var/caught_time = -1
	/// Keeps the wearer trembling while the gyros recover.
	var/tremble_timer
	/// Last movement penalty applied to this wearer.
	var/applied_slowdown = 0
	/// Read the projectile at impact, after any piercing falloff.
	var/atom/movable/projectile/pending_projectile
	/// Explosion wear is applied once per section, independently of random limb wounds.
	var/resolving_blast = FALSE
	/// Alarm key -> world.time it may sound again.
	var/list/alarm_cooldowns = list()
	var/atom/movable/screen/power_armor_doll/hud_doll
	/// Set while the frame throws its own wearer over, so stability control doesn't stop it.
	var/falling = FALSE
	/// Whether the wearer is face down in water.
	var/drowning = FALSE
	/// Whether a xeno's grip is keeping the wearer down.
	var/dragged_down = FALSE
	/// Whether a xeno standing on the wearer is keeping them down.
	var/stood_on = FALSE
	/// The turf being watched for xenos stepping on and off a downed wearer.
	var/turf/watched_turf
	/// Seconds spent struggling against a grip.
	var/drag_struggles = 0
	/// The timer that keeps the wearer struggling after one press of resist.
	var/struggle_timer
	/// Whether the xeno holding the wearer got them with a lunge.
	var/held_by_lunge = FALSE
#ifdef UNIT_TESTS
	var/last_alarm
	var/last_trip_cause
#endif

/datum/power_frame/New(obj/item/clothing/suit/modular/new_suit)
	. = ..()
	suit = new_suit
	suit.wires = new /datum/wires/power_frame(suit)
	cell = new /obj/item/cell/high(suit)
	RegisterSignal(suit, COMSIG_ATOM_EXITED, PROC_REF(on_cell_exit))
	set_enabled(TRUE)
	sections[POWER_ARMOR_TORSO] = new /datum/power_section(src, POWER_ARMOR_TORSO, CHEST|GROIN, ATTACHMENT_SLOT_CHESTPLATE)
	sections[POWER_ARMOR_ARMS] = new /datum/power_section(src, POWER_ARMOR_ARMS, ARMS|HANDS, ATTACHMENT_SLOT_SHOULDER)
	sections[POWER_ARMOR_LEGS] = new /datum/power_section(src, POWER_ARMOR_LEGS, LEGS|FEET, ATTACHMENT_SLOT_KNEE)
	RegisterSignal(suit, COMSIG_ITEM_SECONDARY_COLOR, PROC_REF(paintable_plates))
	RegisterSignals(suit, list(COMSIG_ATTACHMENT_ATTACHED_TO_ITEM, COMSIG_ATTACHMENT_DETACHED_FROM_ITEM), PROC_REF(on_attachments_changed))
	refresh_sections()

/datum/power_frame/Destroy()
	if(wearer)
		detach()
	UnregisterSignal(suit, list(COMSIG_ITEM_SECONDARY_COLOR, COMSIG_ATOM_EXITED, COMSIG_ATTACHMENT_ATTACHED_TO_ITEM, COMSIG_ATTACHMENT_DETACHED_FROM_ITEM))
	QDEL_LIST_ASSOC_VAL(sections)
	if(cell?.loc == suit)
		qdel(cell)
	cell = null
	if(suit?.wires)
		QDEL_NULL(suit.wires)
	deltimer(emp_timer)
	suit = null
	return ..()

/// Keep the same cell, wiring and plates. Only the powered frame modifies clothing stats.
/datum/power_frame/proc/set_enabled(enabled)
	if(wearer || (suit.power && suit.power_frame == enabled))
		return
	suit.power_frame = enabled
	suit.equip_delay_self = enabled ? POWER_ARMOR_SEAL_TIME : initial(suit.equip_delay_self)
	suit.unequip_delay_self = enabled ? POWER_ARMOR_SEAL_TIME : initial(suit.unequip_delay_self)
	var/rating = enabled ? POWER_ARMOR_FRAME_RATING : -POWER_ARMOR_FRAME_RATING
	suit.soft_armor = suit.soft_armor.modifyRating(rating, rating, rating, rating, rating, fire = rating, acid = rating)
	if(enabled)
		suit.heat_protection_flags |= suit.armor_protection_flags
	else
		suit.heat_protection_flags = initial(suit.heat_protection_flags)
		panel_open = FALSE
		deltimer(emp_timer)
		emp_timer = null
		emp_until = 0

// Handling, from a baseline plus what's fitted. The weight is the suit's slowdown, plates included.

/datum/power_frame/proc/get_weight()
	return max(0, suit.slowdown)

/// Seconds of struggling it takes to break a xeno's grip while down.
/datum/power_frame/proc/drag_resists_needed()
	if(held_by_lunge)
		return POWER_ARMOR_LUNGE_RESISTS
	. = POWER_ARMOR_DRAG_RESISTS + 4 * get_weight()
	if(wearer?.pulledby)
		. += 2 * wearer.pulledby.grab_state
	if(!gyros_work())
		. *= 1.5
	return round(., 1)

/// How much longer knockdowns that land last: it's slow to get up in a frame.
/datum/power_frame/proc/getup_multiplier()
	return 1.25 + get_weight()

/datum/power_frame/proc/trip_multiplier()
	return 0.75 + get_weight()

/// Charge used per second while worn.
/datum/power_frame/proc/idle_drain()
	return 0.4 + 0.6 * get_weight()

/// Charge used per step.
/datum/power_frame/proc/step_drain()
	return 0.3 + 0.5 * get_weight()

/// Extra slowdown with no power: the servos fight you.
/datum/power_frame/proc/unpowered_slowdown()
	return 0.5 + 1.5 * get_weight()

// Wearing.

/datum/power_frame/proc/attach(mob/living/carbon/human/user)
	if(wearer == user)
		return
	if(wearer)
		detach()
	wearer = user
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		section.apply_penalty()
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_wearer_moved))
	RegisterSignal(user, MOB_GET_DO_AFTER_COEFFICIENT, PROC_REF(on_do_after_coefficient))
	RegisterSignal(user, COMSIG_LIVING_SET_LYING_ANGLE, PROC_REF(on_lying_changed))
	RegisterSignal(user, COMSIG_MOB_LOGIN, PROC_REF(show_hud))
	last_wearer_move = world.time
	was_powered = is_powered()
	alarm_cooldowns = list()
	show_hud()
	if(is_emped())
		user.overlay_fullscreen("power_armor_emp", /atom/movable/screen/fullscreen/flash/noise)
	update_effects()
	update_held_down()
	start_trembling() // Taking it off and on again doesn't steady it.
	START_PROCESSING(SSobj, src)
	if(alarm_enabled(WIRE_PA_POWER))
		playsound(user, was_powered ? 'sound/mecha/nominal.ogg' : 'sound/mecha/lowpower.ogg', 20, FALSE)

/datum/power_frame/proc/detach()
	if(!wearer)
		return
	var/mob/living/carbon/human/user = wearer
	STOP_PROCESSING(SSobj, src)
	UnregisterSignal(user, list(COMSIG_MOVABLE_MOVED, MOB_GET_DO_AFTER_COEFFICIENT, COMSIG_LIVING_SET_LYING_ANGLE, COMSIG_MOB_LOGIN))
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		section.remove_penalty()
	hide_hud(user)
	stop_trembling()
	watch_turf(null)
	dragged_down = FALSE
	stood_on = FALSE
	REMOVE_TRAIT(user, TRAIT_FLOORED, POWER_ARMOR_HELD_TRAIT)
	user.remove_movespeed_modifier(MOVESPEED_ID_POWER_ARMOR)
	user.clear_fullscreen("power_armor_emp", 0)
	wearer = null
	hit_time = -1
	applied_slowdown = 0
	drowning = FALSE

// Power.

/datum/power_frame/proc/is_powered()
	return suit.power_frame && cell && cell.charge > 0

/datum/power_frame/proc/is_emped()
	return world.time < emp_until

/// Whether the servos and gyros have power and aren't scrambled.
/datum/power_frame/proc/gyros_work()
	return is_powered() && !is_emped()

/datum/power_frame/proc/use_power(amount)
	if(!cell || amount <= 0)
		return
	cell.use(min(amount, cell.charge))

/datum/power_frame/process(seconds_per_tick)
	if(!wearer)
		return PROCESS_KILL
	var/datum/power_section/torso = sections[POWER_ARMOR_TORSO]
	// Damaged torso plating leaks power.
	use_power(idle_drain() * (2 - torso.integrity_fraction()) * seconds_per_tick)
	check_power_state()
	update_held_down() // In case the xeno on top fell over or died there.
	hud_doll?.refresh(FALSE)
	process_section_effects(seconds_per_tick)
	check_drowning()
	check_alarms()

/datum/power_frame/proc/check_power_state(cell_changed = FALSE)
	var/powered = is_powered()
	if(powered == was_powered)
		// An empty cell and an empty socket have different HUD labels.
		if(cell_changed)
			hud_doll?.refresh(FALSE)
		return
	was_powered = powered
	if(wearer)
		if(powered)
			to_chat(wearer, span_notice("[suit] hums back to life."))
			if(alarm_enabled(WIRE_PA_POWER))
				playsound(wearer, 'sound/mecha/powerup.ogg', 30, FALSE)
		else
			to_chat(wearer, span_danger("[suit] loses power! The servos lock up and every step is a struggle."))
			if(alarm_enabled(WIRE_PA_POWER))
				playsound(wearer, 'sound/mecha/lowpower.ogg', 40, FALSE)
	update_effects()

/datum/power_frame/proc/insert_cell(obj/item/cell/new_cell, mob/user)
	if(wearer && wearer != user)
		return FALSE
	if(cell)
		suit.balloon_alert(user, "already has a cell")
		return FALSE
	if(!user.transferItemToLoc(new_cell, suit))
		return FALSE
	cell = new_cell
	playsound(suit, 'sound/machines/click.ogg', 25, TRUE)
	to_chat(user, span_notice("You slot [new_cell] into [suit]."))
	check_power_state(TRUE)
	return TRUE

/datum/power_frame/proc/eject_cell(mob/user)
	if(!cell)
		suit.balloon_alert(user, "no cell")
		return FALSE
	var/obj/item/cell/removed = cell
	user.put_in_hands(removed)
	if(removed.loc == suit)
		return FALSE
	to_chat(user, span_notice("You pull [removed] out of [suit]."))
	return TRUE

/// A destroyed or externally moved cell must stop powering the frame too.
/datum/power_frame/proc/on_cell_exit(datum/source, atom/movable/leaving)
	SIGNAL_HANDLER
	if(leaving != cell)
		return
	cell = null
	check_power_state(TRUE)

// Plating.

/datum/power_frame/proc/on_attachments_changed(datum/source, obj/item/attachment, mob/user)
	SIGNAL_HANDLER
	refresh_sections()

/// Offer fitted plates in the normal right-click facepaint menu.
/datum/power_frame/proc/paintable_plates(datum/source, mob/user, list/secondaries)
	SIGNAL_HANDLER
	for(var/key in sections)
		var/datum/power_section/section = sections[key]
		if(section.plate?.colorable_allowed && !section.plate.secondary_color)
			secondaries |= section.plate

/datum/power_frame/proc/refresh_sections()
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		section.refresh()
	if(wearer)
		for(var/key in sections)
			var/datum/power_section/section = sections[key]
			section.apply_penalty()
	update_effects()

/// The section that covers `limb`, if any.
/datum/power_frame/proc/section_for_limb(datum/limb/limb)
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		if(section.covered_parts & limb.body_part)
			return section

/// Which section the user is aiming at, or the most damaged one if that's fine.
/datum/power_frame/proc/section_for_zone(zone)
	var/name
	switch(zone)
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND)
			name = POWER_ARMOR_ARMS
		if(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_PRECISE_L_FOOT, BODY_ZONE_PRECISE_R_FOOT)
			name = POWER_ARMOR_LEGS
		else
			name = POWER_ARMOR_TORSO
	var/datum/power_section/aimed = sections[name]
	if(aimed.needs_repair())
		return aimed
	var/datum/power_section/worst
	for(var/other_name in sections)
		var/datum/power_section/other = sections[other_name]
		if(!other.needs_repair())
			continue
		if(!worst || other.integrity_fraction() < worst.integrity_fraction())
			worst = other
	return worst

/datum/power_frame/proc/on_section_damaged(datum/power_section/section, was_damaged)
	if(!wearer)
		return
	if(section.is_broken())
		to_chat(wearer, span_userdanger("Your [section.name] plating is wrecked!"))
		if(alarm_enabled(WIRE_PA_DIAGNOSTICS))
			playsound(wearer, 'sound/mecha/critdestr.ogg', 40, FALSE)
	else if(section.is_damaged() && !was_damaged)
		to_chat(wearer, span_danger("Your [section.name] plating is badly damaged."))
		if(alarm_enabled(WIRE_PA_DIAGNOSTICS))
			playsound(wearer, 'sound/mecha/internaldmgalarm.ogg', 30, FALSE)
	if(section.name == POWER_ARMOR_LEGS)
		update_effects()
	else
		hud_doll?.refresh()

/datum/power_frame/proc/nanopaste_repair(obj/item/stack/nanopaste/paste, mob/user)
	var/datum/power_section/section = section_for_zone(user.zone_selected)
	if(!section)
		suit.balloon_alert(user, "nothing to repair")
		return FALSE
	var/obj/item/armor_module/armor/original_plate = section.plate
	if(!do_after(user, 2 SECONDS, TRUE, suit, BUSY_ICON_FRIENDLY))
		return FALSE
	if(wearer || QDELETED(section) || section.plate != original_plate || !section.needs_repair() || QDELETED(paste) || !paste.use(1))
		return FALSE
	section.repair(section.max_integrity * 0.3)
	user.visible_message(span_notice("[user] works nanopaste into [suit]'s [section.name] plating."), span_notice("You work nanopaste into the [section.name] plating. It's at [round(section.integrity_fraction() * 100)]%."))
	return TRUE

// Interaction, called from the suit (power_frame_suit.dm).

/// Returns TRUE if it handled `I`.
/datum/power_frame/proc/handle_attackby(obj/item/I, mob/user)
	if(istype(I, /obj/item/cell))
		insert_cell(I, user)
		return TRUE
	if(wearer)
		return FALSE
	if(isscrewdriver(I))
		panel_open = !panel_open
		playsound(suit, 'sound/items/screwdriver.ogg', 25, TRUE)
		suit.balloon_alert(user, panel_open ? "wiring panel opened" : "wiring panel closed")
		return TRUE
	if(panel_open && (iswirecutter(I) || ismultitool(I)))
		suit.wires.interact(user)
		return TRUE
	if(istype(I, /obj/item/stack/nanopaste))
		INVOKE_ASYNC(src, PROC_REF(nanopaste_repair), I, user)
		return TRUE
	return FALSE

/datum/power_frame/proc/examine_lines(mob/user)
	. = list()
	. += cell ? span_notice("Power cell: [round(cell.percent())]%.") : span_warning("It has no power cell.")
	for(var/name in POWER_ARMOR_SECTIONS)
		var/datum/power_section/section = sections[name]
		if(!section.has_plating())
			. += span_notice("[capitalize(name)]: bare frame.")
		else if(section.is_broken())
			. += span_warning("[capitalize(name)] plating: wrecked.")
		else
			. += span_notice("[capitalize(name)] plating: [round(section.integrity_fraction() * 100)]%.")
	if(panel_open)
		. += span_notice("Its alarm wiring panel is open.")
	if(!wearer)
		. += span_notice("Double-click it or drag yourself onto it to put it on. Fit a cell by clicking with it. Alt-click on the ground or while wearing it to eject the cell. Hold it with one hand free and Alt-click to strip attachments. Use a screwdriver for alarm wiring or nanopaste for repairs.")
