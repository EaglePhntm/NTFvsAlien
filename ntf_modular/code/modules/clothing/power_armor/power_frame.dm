/*
 * Power armor: the powered frame systems of NTF's exoskeletons.
 *
 * Every exoskeleton (the XM-02 frame, FleckTex WY-01, CrashCore MT/P, NT powered, G0-0N and the
 * Jaeger Mk.II family) carries a /datum/power_frame. The frame:
 * - needs a power cell (one comes fitted) and drains it while worn,
 * - gives a little armor of its own on top of whatever plating is fitted,
 * - keeps its wearer upright against knockdowns from the front and stops aggressive grabs while
 *   powered (power_frame_effects.dm, power_frame_hooks.dm),
 * - has a shoulder lamp that needs power, alarms, a HUD integrity doll, and trips on bad footing
 *   when its legs are damaged.
 *
 * Its handling is set at a baseline and changed by what's fitted: the heavier the plating (the
 * suit's slowdown), the steadier it stands, the slower it gets up, the clumsier it is on bad footing
 * and the more power it uses.
 *
 * Body sections (torso, arms, legs) take their plating from the jaeger chest, arm and leg plates, or
 * have it built in on the Jaeger Mk.II. Plating soaks hits up to a damage threshold and wears down
 * as it does; damaged plating protects less and misbehaves. See power_frame_sections.dm.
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
	/// Armor the bare frame gives the limbs it covers.
	var/datum/armor/frame_armor
	var/panel_open = FALSE

	/// world.time an EMP's effects run out.
	var/emp_until = 0
	var/emp_timer
	var/was_powered = FALSE
	var/last_wearer_move = 0
	var/step_count = 0
	/// Re-entrancy guard for knockdowns re-applied with a longer duration.
	var/reapplying_knockdown = FALSE
	/// What last hit the wearer, for working out where knockdowns come from.
	var/atom/hit_source
	var/hit_dir = 0
	var/hit_kind
	var/hit_time = -1
	/// Armor type of the projectile hitting right now, for the damage threshold.
	var/pending_armor_type
	/// Alarm key -> world.time it may sound again.
	var/list/alarm_cooldowns = list()
	/// The last alarm message, for tests.
	var/last_alarm
	var/atom/movable/screen/power_armor_doll/hud_doll
	/// Set while the frame throws its own wearer over, so stability control doesn't stop it.
	var/falling = FALSE
	/// Whether the wearer is face down in water.
	var/drowning = FALSE
	/// What the wearer last tripped on, for tests.
	var/last_trip_cause

/datum/power_frame/New(obj/item/clothing/suit/modular/new_suit)
	. = ..()
	suit = new_suit
	frame_armor = getArmor(melee = 5, bullet = 10, laser = 10, energy = 5, bomb = 5, bio = 0, fire = 5, acid = 5)
	suit.equip_delay_self = POWER_ARMOR_SEAL_TIME
	suit.unequip_delay_self = POWER_ARMOR_SEAL_TIME
	if(!suit.light_range)
		suit.set_light_range(5)
	suit.wires = new /datum/wires/power_frame(suit)
	cell = new /obj/item/cell/high(suit)
	var/datum/armor/built_in = suit.power_integrated ? suit.soft_armor : null
	sections[POWER_ARMOR_TORSO] = new /datum/power_section(src, POWER_ARMOR_TORSO, CHEST|GROIN, ATTACHMENT_SLOT_CHESTPLATE, built_in, 1)
	sections[POWER_ARMOR_ARMS] = new /datum/power_section(src, POWER_ARMOR_ARMS, ARMS|HANDS, ATTACHMENT_SLOT_SHOULDER, built_in, 0.4)
	sections[POWER_ARMOR_LEGS] = new /datum/power_section(src, POWER_ARMOR_LEGS, LEGS|FEET, ATTACHMENT_SLOT_KNEE, built_in, 0.4)
	RegisterSignals(suit, list(COMSIG_ATTACHMENT_ATTACHED_TO_ITEM, COMSIG_ATTACHMENT_DETACHED_FROM_ITEM), PROC_REF(on_attachments_changed))
	refresh_sections()

/datum/power_frame/Destroy()
	if(wearer)
		detach()
	UnregisterSignal(suit, list(COMSIG_ATTACHMENT_ATTACHED_TO_ITEM, COMSIG_ATTACHMENT_DETACHED_FROM_ITEM))
	QDEL_LIST_ASSOC_VAL(sections)
	if(cell?.loc == suit)
		qdel(cell)
	cell = null
	if(suit?.wires)
		QDEL_NULL(suit.wires)
	deltimer(emp_timer)
	hit_source = null
	suit = null
	return ..()

/datum/power_frame/proc/get_weight()
	return max(0, suit.slowdown)

/datum/power_frame/proc/side_knockdown_chance()
	return clamp(round(25 - 25 * get_weight()), 5, 25)

/datum/power_frame/proc/back_knockdown_chance()
	return clamp(round(50 - 40 * get_weight()), 15, 50)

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

/// Charge used per second while the lamp is on.
/datum/power_frame/proc/light_drain()
	return 1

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
	for(var/datum/limb/limb AS in user.limbs)
		if(limb.body_part & suit.armor_protection_flags)
			limb.add_limb_soft_armor(frame_armor)
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		section.apply_penalty(user)
	RegisterSignal(user, COMSIG_LIVING_STATUS_KNOCKDOWN, PROC_REF(on_knockdown))
	RegisterSignal(user, COMSIG_LIVING_STATUS_PARALYZE, PROC_REF(on_paralyze))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(on_wearer_moved))
	RegisterSignal(user, MOB_GET_DO_AFTER_COEFFICIENT, PROC_REF(on_do_after_coefficient))
	RegisterSignal(user, COMSIG_LIVING_SET_LYING_ANGLE, PROC_REF(on_lying_changed))
	RegisterSignal(user, COMSIG_MOB_LOGIN, PROC_REF(show_hud))
	last_wearer_move = world.time
	was_powered = is_powered()
	alarm_cooldowns = list()
	show_hud()
	update_effects()
	START_PROCESSING(SSobj, src)
	playsound(user, was_powered ? 'sound/mecha/nominal.ogg' : 'sound/mecha/lowpower.ogg', 20, FALSE)

/datum/power_frame/proc/detach()
	if(!wearer)
		return
	var/mob/living/carbon/human/user = wearer
	STOP_PROCESSING(SSobj, src)
	UnregisterSignal(user, list(COMSIG_LIVING_STATUS_KNOCKDOWN, COMSIG_LIVING_STATUS_PARALYZE, COMSIG_MOVABLE_MOVED, MOB_GET_DO_AFTER_COEFFICIENT, COMSIG_LIVING_SET_LYING_ANGLE, COMSIG_MOB_LOGIN))
	for(var/datum/limb/limb AS in user.limbs)
		if(limb.body_part & suit.armor_protection_flags)
			limb.remove_limb_soft_armor(frame_armor)
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		section.remove_penalty()
	hide_hud(user)
	force_light_off()
	user.remove_movespeed_modifier(MOVESPEED_ID_POWER_ARMOR)
	user.clear_fullscreen("power_armor_emp", 0)
	wearer = null
	hit_source = null
	drowning = FALSE

// Power.

/datum/power_frame/proc/is_powered()
	return cell && cell.charge > 0

/datum/power_frame/proc/is_emped()
	return world.time < emp_until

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
	if(suit.light_on)
		use_power(light_drain() * seconds_per_tick)
	check_power_state()
	hud_doll?.refresh()
	process_section_effects(seconds_per_tick)
	check_drowning()
	check_alarms()

/datum/power_frame/proc/check_power_state()
	var/powered = is_powered()
	if(powered == was_powered)
		return
	was_powered = powered
	if(wearer)
		if(powered)
			to_chat(wearer, span_notice("[suit] hums back to life."))
			playsound(wearer, 'sound/mecha/powerup.ogg', 30, FALSE)
		else
			to_chat(wearer, span_danger("[suit] loses power! The servos lock up and every step is a struggle."))
			playsound(wearer, 'sound/mecha/lowpower.ogg', 40, FALSE)
	if(!powered)
		force_light_off()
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
	check_power_state()
	return TRUE

/datum/power_frame/proc/eject_cell(mob/user)
	if(!cell)
		suit.balloon_alert(user, "no cell")
		return FALSE
	user.put_in_hands(cell)
	to_chat(user, span_notice("You pull [cell] out of [suit]."))
	cell = null
	check_power_state()
	return TRUE

// Shoulder lamp: the suit's own light, which needs power here.

/datum/power_frame/proc/force_light_off()
	if(!suit.light_on)
		return
	suit.set_light_on(FALSE)
	suit.armor_features_flags &= ~ARMOR_LAMP_ON
	suit.update_icon()
	wearer?.update_inv_wear_suit()
	update_light_action()

/datum/power_frame/proc/update_light_action()
	var/datum/action/item_action/toggle/suit_toggle/light/light_action = locate() in suit.actions
	light_action?.set_toggle(suit.light_on)

// Plating.

/datum/power_frame/proc/on_attachments_changed(datum/source, obj/item/attachment, mob/user)
	SIGNAL_HANDLER
	refresh_sections()

/// Re-reads which plates are fitted.
/datum/power_frame/proc/refresh_sections()
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		section.refresh()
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
		playsound(wearer, 'sound/mecha/critdestr.ogg', 40, FALSE)
	else if(section.is_damaged() && !was_damaged)
		to_chat(wearer, span_danger("Your [section.name] plating is badly damaged."))
		playsound(wearer, 'sound/mecha/internaldmgalarm.ogg', 30, FALSE)
	update_effects()

/datum/power_frame/proc/nanopaste_repair(obj/item/stack/nanopaste/paste, mob/user)
	var/datum/power_section/section = section_for_zone(user.zone_selected)
	if(!section)
		suit.balloon_alert(user, "nothing to repair")
		return FALSE
	if(!do_after(user, 2 SECONDS, NONE, suit, BUSY_ICON_FRIENDLY))
		return FALSE
	if(wearer || !section.needs_repair() || !paste.use(1))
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

/// Alt-click: take the cell out. When holding the frame, the attachment menu also offers it.
/datum/power_frame/proc/handle_altclick(mob/user)
	if(!ishuman(user) || !user.Adjacent(suit))
		return FALSE
	if(wearer && wearer != user)
		return FALSE
	if(!wearer && suit.loc == user)
		INVOKE_ASYNC(src, PROC_REF(strip_attachments), user)
		return TRUE
	eject_cell(user)
	return TRUE

/// Every removable attachment: "name" -> list(handler, attachment, data).
/datum/power_frame/proc/get_removable_attachments()
	. = list()
	var/datum/component/attachment_handler/handler = suit.GetComponent(/datum/component/attachment_handler)
	if(!handler)
		return
	for(var/key in handler.slots)
		var/obj/item/attachment = handler.slots[key]
		if(!attachment)
			continue
		var/list/data = handler.attachment_data_by_slot[key]
		if(!CHECK_BITFIELD(data[FLAGS_ATTACH_FEATURES], ATTACH_REMOVABLE))
			continue
		.["[attachment.name]"] = list(handler, attachment, data)

/// Held frame Alt-click: take off an attachment, or the cell.
/datum/power_frame/proc/strip_attachments(mob/user)
	var/list/choices = get_removable_attachments()
	if(cell)
		choices["[cell.name] (power cell)"] = cell
	if(!length(choices))
		suit.balloon_alert(user, "nothing to remove")
		return
	var/choice = length(choices) == 1 ? choices[1] : tgui_input_list(user, "Remove what?", suit.name, choices)
	if(!choice || wearer || suit.loc != user)
		return
	var/picked = choices[choice]
	if(picked == cell)
		eject_cell(user)
		return
	var/list/entry = picked
	var/datum/component/attachment_handler/handler = entry[1]
	var/obj/item/attachment = entry[2]
	var/list/data = entry[3]
	if(!do_after(user, data[DETACH_DELAY], NONE, suit, BUSY_ICON_GENERIC))
		return
	if(wearer || handler.slots[data[SLOT]] != attachment)
		return
	handler.finish_detach(attachment, data, user)
	user.visible_message(span_notice("[user] takes [attachment] off [suit]."), span_notice("You take [attachment] off [suit]."))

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
		. += span_notice("Double-click it or drag yourself onto it to put it on. Click it with a cell to fit one; Alt-click to take the cell out. Screwdriver: alarm wiring. Nanopaste: repair plating in place.")
