/obj/vehicle/sealed/mecha/modular
	name = "exosuit"
	desc = "A powerful machine piloted from a cockpit, but worn like a suit of armour."
	icon = 'ntf_modular/icons/mecha/modular/mech_parts.dmi'
	icon_state = "backbone"
	base_icon_state = "backbone"
	// The pilot and painted parts each form their own render group.
	appearance_flags = TILE_BOUND|PIXEL_SCALE|LONG_GLIDE
	layer = ABOVE_ALL_MOB_LAYER
	pixel_x = -8
	max_integrity = 300
	force = 0
	move_delay = 0.6 SECONDS
	// Maintenance is permitted until the pilot turns it off, so a fresh exosuit can be worked on.
	mecha_flags = ADDING_ACCESS_POSSIBLE | ADDING_MAINT_ACCESS_POSSIBLE | CANSTRAFE | IS_ENCLOSED | HAS_LIGHTS
	soft_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 100)
	/// Armour with no parts fitted: none.
	var/list/base_armor = list(MELEE = 0, BULLET = 0, LASER = 0, ENERGY = 0, BOMB = 0, BIO = 0, FIRE = 100, ACID = 100)
	wreckage = null
	// No damage multiplier for the side a hit comes from: chest hits from behind go through half the
	// chassis's armour instead (see take_damage()). Arms, legs and sensors are the same all round.
	facing_modifiers = list(VEHICLE_FRONT_ARMOUR = 1, VEHICLE_SIDE_ARMOUR = 1, VEHICLE_BACK_ARMOUR = 1)
	// Damage is modelled by the parts instead.
	possible_int_damage = NONE
	// No access locks: the maintenance panel takes a screwdriver.
	internals_req_access = list()
	operation_req_access = list()
	// Any equipment can be mounted; hardpoints decide where.
	mech_type = ALL

	var/obj/item/mech_part/chassis/body
	/// Arm on each side. A pair is in both.
	var/obj/item/mech_part/arms/left_arm
	var/obj/item/mech_part/arms/right_arm
	/// Leg on each side. A pair (or quadlegs, tracks) is in both.
	var/obj/item/mech_part/legs/left_leg
	var/obj/item/mech_part/legs/right_leg
	var/obj/item/mech_part/sensors/head

	/// Part typepaths built on Initialize. Used by premade exosuits. Arm and leg types get one on
	/// each side (quadlegs and tracks, being two-in-one, just one).
	var/body_type
	var/arms_type
	var/legs_type
	var/head_type

	/// Delay for turning on the spot. Set from the legs.
	var/turn_delay = 0.6 SECONDS
	/// Body zone of the hit being processed, so damage can go to the right part.
	var/pending_hit_zone
	/// Hand hardpoint whose arm punches, while a pilot's click is processed. Null otherwise.
	var/punching_hand
	/// The chassis whose frame obj_integrity currently mirrors.
	var/obj/item/mech_part/chassis/frame_body

/obj/vehicle/sealed/mecha/modular/Initialize(mapload)
	if(body_type)
		install_part(new body_type(src), prebuild = TRUE)
	if(arms_type)
		install_limb_pair(arms_type)
	if(legs_type)
		install_limb_pair(legs_type)
	if(head_type)
		install_part(new head_type(src), prebuild = TRUE)
	. = ..()
	refresh_parts()
	install_initial_systems()

/obj/vehicle/sealed/mecha/modular/Destroy()
	// The cell belongs to the chassis. Don't let the parent delete it.
	cell = null
	scanmod = null
	for(var/obj/item/mech_part/part as anything in get_parts())
		part.owner = null
		qdel(part)
	body = null
	left_arm = null
	right_arm = null
	left_leg = null
	right_leg = null
	head = null
	return ..()

// The parent makes new stock parts for map-spawned mechs. Ours come from the mech parts instead.
/obj/vehicle/sealed/mecha/modular/add_cell(obj/item/cell/C)
	if(C && body && !body.cell)
		C.forceMove(body)
		body.update_components()
	cell = body?.cell

/// Modular exosuits don't use scanning modules.
/obj/vehicle/sealed/mecha/modular/add_scanmod(obj/item/stock_parts/scanning_module/sm)
	if(sm)
		qdel(sm)
	scanmod = null

/// Modular exosuits don't use capacitors.
/obj/vehicle/sealed/mecha/modular/add_capacitor(obj/item/stock_parts/capacitor/cap)
	if(cap)
		qdel(cap)
	capacitor = null

/obj/vehicle/sealed/mecha/modular/update_part_values()
	normal_step_energy_drain = 0
	for(var/obj/item/mech_part/legs/leg as anything in get_leg_parts())
		normal_step_energy_drain += leg.power_use
	step_energy_drain = normal_step_energy_drain

/// Premades: fits a prebuilt arm or leg of `part_type` on each side (one part for quadlegs and tracks).
/obj/vehicle/sealed/mecha/modular/proc/install_limb_pair(part_type)
	var/obj/item/mech_part/first = new part_type(src)
	install_part(first, prebuild = TRUE, side = MECH_SIDE_LEFT)
	if(!first.paired)
		install_part(new part_type(src), prebuild = TRUE, side = MECH_SIDE_RIGHT)

/// All installed parts.
/obj/vehicle/sealed/mecha/modular/proc/get_parts()
	. = list()
	if(body)
		. += body
	. += get_arm_parts()
	. += get_leg_parts()
	if(head)
		. += head

/// Fitted arm parts, left first. A pair is listed once.
/obj/vehicle/sealed/mecha/modular/proc/get_arm_parts()
	. = list()
	if(left_arm)
		. += left_arm
	if(right_arm && right_arm != left_arm)
		. += right_arm

/// Fitted leg parts, left first. A pair is listed once.
/obj/vehicle/sealed/mecha/modular/proc/get_leg_parts()
	. = list()
	if(left_leg)
		. += left_leg
	if(right_leg && right_leg != left_leg)
		. += right_leg

/// The arm holding a hand hardpoint, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_arm_for_hand(hardpoint)
	switch(hardpoint)
		if(HARDPOINT_LEFT_HAND)
			return left_arm
		if(HARDPOINT_RIGHT_HAND)
			return right_arm
	return null

/// TRUE if any fitted arm works.
/obj/vehicle/sealed/mecha/modular/proc/has_working_arm()
	for(var/obj/item/mech_part/arms/arm as anything in get_arm_parts())
		if(arm.is_functional())
			return TRUE
	return FALSE

/// How many sides (0-2) have a working leg under them.
/obj/vehicle/sealed/mecha/modular/proc/get_working_leg_sides()
	. = 0
	if(left_leg?.is_functional())
		.++
	if(right_leg?.is_functional())
		.++

/// The part on `side` of slot type `part_type` (arms or legs).
/obj/vehicle/sealed/mecha/modular/proc/get_limb(part_type, side)
	if(ispath(part_type, /obj/item/mech_part/arms))
		return side == MECH_SIDE_LEFT ? left_arm : right_arm
	if(ispath(part_type, /obj/item/mech_part/legs))
		return side == MECH_SIDE_LEFT ? left_leg : right_leg
	return null

/// Sides `part` (an arm or leg) could go on. A pair needs both sides free and returns both.
/obj/vehicle/sealed/mecha/modular/proc/get_free_sides_for(obj/item/mech_part/part)
	. = list()
	for(var/side in list(MECH_SIDE_LEFT, MECH_SIDE_RIGHT))
		if(!get_limb(part.type, side))
			. += side
	if(part.paired && length(.) < 2)
		return list()

/// The part that gives `hardpoint`, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_part_for_hardpoint(hardpoint)
	for(var/obj/item/mech_part/part as anything in get_parts())
		if(hardpoint in part.get_hardpoints())
			return part
	return null

/**
 * Puts a part on the mech. Returns FALSE if its slot is taken.
 * Single arms and legs go on `side` (MECH_SIDE_*), or the first free side if it's null.
 */
/obj/vehicle/sealed/mecha/modular/proc/install_part(obj/item/mech_part/part, prebuild = FALSE, side)
	if(istype(part, /obj/item/mech_part/chassis))
		if(body)
			return FALSE
		body = part
	else if(istype(part, /obj/item/mech_part/sensors))
		if(head || (body && !body.allows_sensors))
			return FALSE
		head = part
	else if(istype(part, /obj/item/mech_part/arms) || istype(part, /obj/item/mech_part/legs))
		if(istype(part, /obj/item/mech_part/arms) && body && !body.allows_arms && !part.integrated)
			return FALSE
		var/list/free = get_free_sides_for(part)
		if(!length(free))
			return FALSE
		var/is_arm = istype(part, /obj/item/mech_part/arms)
		if(part.paired)
			part.side = null
			if(is_arm)
				left_arm = part
				right_arm = part
			else
				left_leg = part
				right_leg = part
		else
			side = side || free[1]
			if(!(side in free))
				return FALSE
			part.side = side
			if(is_arm)
				if(side == MECH_SIDE_LEFT)
					left_arm = part
				else
					right_arm = part
			else
				if(side == MECH_SIDE_LEFT)
					left_leg = part
				else
					right_leg = part
	else
		return FALSE
	if(prebuild)
		part.prebuild()
	part.forceMove(src)
	part.owner = src
	// A chassis with manipulators built in comes with them.
	if(part == body && body.integrated_arms_type && !left_arm && !right_arm)
		install_part(new body.integrated_arms_type(src), prebuild = TRUE)
	return TRUE

/// Software classes the exosuit can run: from the control modules in its sensors and its chassis,
/// plus any the chassis has built in.
/obj/vehicle/sealed/mecha/modular/proc/get_software()
	. = list()
	if(head)
		. |= head.get_software()
	if(body)
		. |= body.get_software()
		if(body.integrated_software && !body.is_wrecked())
			. |= body.integrated_software

/// Takes a part off the mech and puts it at `drop_to`. Returns the part.
/obj/vehicle/sealed/mecha/modular/proc/remove_part(obj/item/mech_part/part, atom/drop_to)
	if(!(part in get_parts()))
		return null
	// The chassis takes its frame's state with it.
	if(part == body)
		body.frame_integrity = obj_integrity
	clear_part_ref(part)
	part.owner = null
	part.side = null
	part.update_item_icon()
	part.forceMove(drop_to || drop_location())
	refresh_parts()
	return part

/obj/vehicle/sealed/mecha/modular/proc/clear_part_ref(obj/item/mech_part/part)
	if(part == body)
		body = null
	if(part == left_arm)
		left_arm = null
	if(part == right_arm)
		right_arm = null
	if(part == left_leg)
		left_leg = null
	if(part == right_leg)
		right_leg = null
	if(part == head)
		head = null

/// Called by a part that is being deleted while installed.
/obj/vehicle/sealed/mecha/modular/proc/part_destroyed(obj/item/mech_part/part)
	clear_part_ref(part)
	if(!QDELING(src))
		refresh_parts()

/// TRUE if parts and their sub-parts can be worked on (maintenance panel open).
/obj/vehicle/sealed/mecha/modular/proc/parts_accessible()
	return construction_state == MECHA_OPEN_HATCH

/// TRUE if it has what it needs to be piloted: a chassis. Legs, arms and sensors are optional.
/obj/vehicle/sealed/mecha/modular/proc/is_complete()
	return !!body

/**
 * Recalculates all stats from the installed parts.
 * Called whenever a part or sub-part changes.
 */
/obj/vehicle/sealed/mecha/modular/proc/refresh_parts()
	// The cell lives in the chassis.
	cell = body?.cell
	update_part_values()

	// Integrity is the chassis's frame. It's kept on the chassis when it comes off (remove_part()).
	if(body != frame_body)
		frame_body = body
		if(body)
			max_integrity = body.mech_health
			obj_integrity = clamp(isnull(body.frame_integrity) ? body.mech_health : body.frame_integrity, 1, max_integrity)

	// Armour. The exosuit has none of its own: every hit goes through the armour of the part it
	// lands on (see take_damage() in modular_damage.dm). soft_armor only matters to code that
	// reads it without a hit, so it shows the chassis's.
	soft_armor = body ? get_hit_armor(body) : getArmor(arglist(base_armor))

	// Cockpit.
	if(body)
		enclosed = body.is_enclosed()
		max_occupants = max(1, length(body.pilot_positions) + body.passenger_seats)
	if(enclosed)
		mecha_flags |= IS_ENCLOSED
	else
		mecha_flags &= ~IS_ENCLOSED

	refresh_movement()
	if(legs_locked && !can_lock_legs())
		set_legs_locked(FALSE)

	// Arms: the strongest working arm punches.
	force = 0
	for(var/obj/item/mech_part/arms/arm as anything in get_arm_parts())
		if(arm.is_functional() && arm.melee_damage > force)
			force = arm.melee_damage
			melee_cooldown = arm.get_action_delay()

	refresh_hardpoints()
	update_name_and_desc()
	update_all_pilot_vision()
	update_appearance()
	update_hud()
	hud_set_mecha_health()
	hud_set_mecha_battery()
	if(power != MECH_POWER_OFF && body && !is_wired())
		power_down("Wiring failure! No power!")

/// Recalculates speed from the legs and the weight of the mounted equipment.
/// Mismatched legs go at the pace of the slower one; one working leg can only hop.
/obj/vehicle/sealed/mecha/modular/proc/refresh_movement()
	var/list/leg_parts = get_leg_parts()
	allow_diagonal_movement = length(leg_parts) > 0
	if(length(leg_parts))
		move_delay = 0
		turn_delay = 0
		for(var/obj/item/mech_part/legs/leg as anything in leg_parts)
			move_delay = max(move_delay, leg.get_move_delay())
			turn_delay = max(turn_delay, leg.get_turn_delay())
			if(!leg.allow_diagonal)
				allow_diagonal_movement = FALSE
		var/obj/item/mech_part/legs/first_leg = leg_parts[1]
		stepsound = first_leg.step_sound
		turnsound = first_leg.turn_sound
		if(get_working_leg_sides() < 2)
			move_delay *= 3
			turn_delay *= 1.5
			allow_diagonal_movement = FALSE
	// Heavy equipment slows it down, as on any NTF mech, unless every leg shrugs off the load.
	var/load_slows = !length(leg_parts)
	for(var/obj/item/mech_part/legs/leg as anything in leg_parts)
		if(!leg.ignores_load)
			load_slows = TRUE
	if(!load_slows)
		return
	for(var/obj/item/mecha_parts/mecha_equipment/equip as anything in flat_equipment)
		move_delay += equip.slowdown

/obj/vehicle/sealed/mecha/modular/proc/update_name_and_desc()
	if(name != initial(name))
		return // Renamed, or a premade with its own name.
	if(!body)
		desc = "The skeleton of an exosuit."
		return
	desc = initial(desc)

/// Called by a part when its damage state changes.
/obj/vehicle/sealed/mecha/modular/proc/part_state_changed(obj/item/mech_part/part, previous_state)
	if(part.damage_state > previous_state && LAZYLEN(occupants))
		if(part.is_wrecked())
			SEND_SOUND(occupants, sound('sound/machines/warning-buzzer.ogg', volume = 50))
	if(part.is_wrecked() && previous_state != MECH_PART_WRECKED && part != body)
		drop_part_equipment(part)
	refresh_parts()

/// A wrecked arm, leg or sensor pod can't hold on to its equipment: it all falls off.
/obj/vehicle/sealed/mecha/modular/proc/drop_part_equipment(obj/item/mech_part/part)
	for(var/hardpoint in part.get_hardpoints())
		var/obj/item/mecha_parts/mecha_equipment/equip = hardpoints[hardpoint]
		if(!equip)
			continue
		equip.detach(drop_location())

/// TRUE if pilots can see out: working, powered sensors, or else a view straight out of the cockpit
/// (an open hatch, glass, or no enclosure at all), whatever state the sensors are in.
/obj/vehicle/sealed/mecha/modular/proc/pilot_can_see()
	if(head?.is_functional() && power == MECH_POWER_ON)
		return TRUE
	return !hatch_closed || !body || body.transparent_cabin || !body.is_enclosed()

/// Blinds or unblinds a pilot depending on the sensors, power and hatch.
/obj/vehicle/sealed/mecha/modular/proc/update_pilot_vision(mob/living/pilot)
	var/can_see = pilot_can_see()
	if(!can_see)
		pilot.overlay_fullscreen("modular_mech_blind", /atom/movable/screen/fullscreen/blind)
	else
		pilot.clear_fullscreen("modular_mech_blind", 0)
	pilot.update_sight()

/obj/vehicle/sealed/mecha/modular/proc/update_all_pilot_vision()
	for(var/mob/living/occupant in occupants)
		update_pilot_vision(occupant)
	update_pilot_lights()

// Lamps on a pilot's gear light up the exosuit's surroundings, unless they're shut in.
/obj/vehicle/sealed/mecha/modular/shows_light_of(mob/inside)
	return (inside in occupants) && (!hatch_closed || !body || body.transparent_cabin || !body.is_enclosed())

/// Moves the lights of everyone inside, and of `leaving`, to the exosuit or back to their owners.
/obj/vehicle/sealed/mecha/modular/proc/update_pilot_lights(mob/leaving)
	var/list/lights = list()
	for(var/light in affected_movable_lights)
		lights |= light
	for(var/mob/occupant as anything in LAZYCOPY(occupants) | leaving)
		for(var/light in occupant?.affected_movable_lights)
			lights |= light
	for(var/datum/component/overlay_lighting/light as anything in lights)
		light.check_holder()
		light.make_luminosity_update()

/obj/vehicle/sealed/mecha/modular/Exited(atom/movable/gone, direction)
	. = ..()
	if(ismob(gone))
		update_pilot_lights(gone)

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	if(.)
		update_pilot_vision(M)
	update_pilot_lights()

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	M.clear_fullscreen("modular_mech_blind", 0)
	. = ..()
	update_pilot_lights(M)

/obj/vehicle/sealed/mecha/modular/mob_try_enter(mob/entering_mob, mob/user, loc_override = FALSE)
	if(!is_complete())
		to_chat(entering_mob, span_warning("[src] has no cockpit to climb into."))
		return FALSE
	return ..()

/*
 * No tgui panel and no malfunctions.
 */

/obj/vehicle/sealed/mecha/modular/ui_interact(mob/user, datum/tgui/ui)
	return

/obj/vehicle/sealed/mecha/modular/set_internal_damage(int_dam_flag)
	return

/// A screwdriver locks or unlocks the maintenance panel, after a short delay. No access needed.
/obj/vehicle/sealed/mecha/modular/screwdriver_act(mob/living/user, obj/item/tool)
	if(user in occupants)
		return ..()
	. = TRUE
	if(construction_state != MECHA_LOCKED && construction_state != MECHA_SECURE_BOLTS)
		to_chat(user, span_warning("Close [src]'s maintenance panel first."))
		return
	var/unlocking = construction_state == MECHA_LOCKED
	user.visible_message(span_notice("[user] starts [unlocking ? "unlocking" : "locking"] [src]'s maintenance panel."), span_notice("You start [unlocking ? "unlocking" : "locking"] [src]'s maintenance panel."))
	if(!tool.use_tool(src, user, MECH_MAINT_LOCK_TIME, volume = 50) || construction_state != (unlocking ? MECHA_LOCKED : MECHA_SECURE_BOLTS))
		return
	toggle_maintenance_lock(user)

/// Locks or unlocks the maintenance panel (the screwdriver's job). Returns TRUE if it changed.
/obj/vehicle/sealed/mecha/modular/proc/toggle_maintenance_lock(mob/user)
	switch(construction_state)
		if(MECHA_LOCKED)
			construction_state = MECHA_SECURE_BOLTS
			to_chat(user, span_notice("You unlock [src]'s maintenance panel. Unbolt it with a wrench."))
		if(MECHA_SECURE_BOLTS)
			construction_state = MECHA_LOCKED
			to_chat(user, span_notice("You lock [src]'s maintenance panel."))
		else
			to_chat(user, span_warning("Close [src]'s maintenance panel first."))
			return FALSE
	return TRUE

/**
 * Puts a sub-part from a user's hand into the right mech part: cells and wiring into the chassis, software
 * into the sensors (or the chassis). Capacitors, scanning modules and manipulators are refused.
 * Returns TRUE if the item was a sub-part (handled, even if refused).
 */
/obj/vehicle/sealed/mecha/modular/proc/try_install_subpart_from(obj/item/thing, mob/user)
	var/obj/item/mech_part/target
	if(istype(thing, /obj/item/stock_parts/capacitor) || istype(thing, /obj/item/stock_parts/scanning_module) || istype(thing, /obj/item/stock_parts/manipulator))
		// Otherwise the base mech would take capacitors and scanning modules.
		to_chat(user, span_warning("[src] doesn't use [thing.name]s."))
		return TRUE
	if(istype(thing, /obj/item/cell))
		target = body
		// Main slot first, then an empty backup battery.
		if(!body || body.cell)
			for(var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery in flat_equipment)
				if(battery.cell)
					continue
				if(!parts_accessible())
					break
				battery.install_cell(thing, user)
				return TRUE
	else if(istype(thing, /obj/item/mech_wiring_harness))
		target = body
	else if(istype(thing, /obj/item/mech_software_module))
		// Sensors first; the chassis takes one too (the only place on exosuits without sensors).
		if(head && !head.software)
			target = head
		else if(body && !body.software)
			target = body
		else
			target = head || body
	else if(istype(thing, /obj/item/mech_software_board))
		if(!parts_accessible())
			to_chat(user, span_warning("Open [src]'s maintenance panel first."))
			return TRUE
		// Into whichever control module has a free slot: the sensors' first, then the chassis's. One that
		// already runs the software is passed over, so a second copy goes in the other as a backup.
		var/list/modules = list()
		if(head?.software)
			modules += head.software
		if(body?.software)
			modules += body.software
		if(!length(modules))
			to_chat(user, span_warning("[src] has no control module to load [thing] into."))
			return TRUE
		var/obj/item/mech_software_module/module = modules[1]
		for(var/obj/item/mech_software_module/candidate as anything in modules)
			if(length(candidate.get_boards()) < candidate.max_boards)
				module = candidate
				break
		var/obj/item/mech_software_board/board = thing
		for(var/obj/item/mech_software_module/candidate as anything in modules)
			if(length(candidate.get_boards()) < candidate.max_boards && length(board.contains_software - candidate.installed_software))
				module = candidate
				break
		module.install_board(thing, user)
		return TRUE
	else
		return FALSE
	if(!parts_accessible())
		to_chat(user, span_warning("Open [src]'s maintenance panel first."))
		return TRUE
	if(!target)
		to_chat(user, span_warning("[src] has nowhere to fit [thing]."))
		return TRUE
	target.try_install_subpart(thing, user)
	return TRUE

/// Sub-parts that can be pulled out of a built exosuit with a crowbar. Label -> item.
/obj/vehicle/sealed/mecha/modular/proc/get_removable_subparts()
	. = list()
	if(head?.software)
		.["[head.software.name] (sensors)"] = head.software
	if(body?.software)
		.["[body.software.name] (chassis)"] = body.software
	// So a flat cell can be swapped without stripping the exosuit down to its chassis.
	if(body?.cell)
		.["[body.cell.name] (chassis)"] = body.cell
	if(body?.harness)
		.["[body.harness.name] (chassis)"] = body.harness
	for(var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery in flat_equipment)
		if(battery.cell)
			.["[battery.cell.name] (backup battery, [battery.mounted_hardpoint])"] = battery.cell

/// The base mech's examine lines for its integrity. Modular exosuits describe their chassis's frame instead.
GLOBAL_LIST_INIT(modular_mech_base_integrity_lines, list("It's fully intact.", "It's slightly damaged.", "It's badly damaged.", "It's heavily damaged.", "It's falling apart."))

/obj/vehicle/sealed/mecha/modular/proc/get_damage_examine()
	var/percent = 100 * obj_integrity / max_integrity
	var/state = MECH_PART_WRECKED
	if(percent >= 85)
		state = MECH_PART_UNDAMAGED
	else if(percent >= 50)
		state = MECH_PART_DAMAGED
	else if(percent >= 25)
		state = MECH_PART_DAMAGED_BAD
	return "Its chassis frame is [mech_damage_colour(state, list("intact", "damaged", "badly damaged", "falling apart")[state])]."

/obj/vehicle/sealed/mecha/modular/examine(mob/user)
	. = ..()
	. -= GLOB.modular_mech_base_integrity_lines
	. += get_damage_examine()
	if(!body)
		. += span_warning("It has no chassis.")
	for(var/obj/item/mech_part/part as anything in get_parts())
		. += "It has [part.get_exosuit_desc()], which [part.p_are()] [mech_damage_colour(part.damage_state, part.get_damage_string())]."
		var/list/part_missing = part.get_missing_parts()
		if(length(part_missing))
			. += span_warning("Its [part.side ? "[part.side] " : ""][part.name] [part.p_are()] missing [english_list(part_missing)].")
	for(var/missing in get_missing_part_names())
		. += findtext(missing, "leg") ? span_warning("It has no [missing].") : span_notice("It has no [missing].")
	if(hardpoints_locked)
		. += span_notice("Its hardpoint clamps are locked.")
	else if(length(flat_equipment))
		. += span_notice("Its equipment could be unbolted with a wrench.")
	if(parts_accessible())
		. += span_notice("The maintenance panel is open. Parts can be removed with a crowbar (right-click) or installed by hand.")
	if(construction_state != MECHA_LOCKED)
		. += span_warning("Its equipment and arms won't work until the panel is shut. [get_maintenance_steps()]")

/// What's left to do, from outside, to shut the maintenance panel so the exosuit can be used.
/obj/vehicle/sealed/mecha/modular/proc/get_maintenance_steps()
	switch(construction_state)
		if(MECHA_OPEN_HATCH)
			return "From outside: close the panel with a crowbar, tighten its bolts with a wrench, then lock it with a screwdriver."
		if(MECHA_LOOSE_BOLTS)
			return "From outside: tighten the panel's bolts with a wrench, then lock it with a screwdriver."
		if(MECHA_SECURE_BOLTS)
			return "From outside: lock the panel with a screwdriver."
	return ""

/obj/vehicle/sealed/mecha/modular/proc/get_missing_part_names()
	. = list()
	if(!body)
		. += "chassis"
	if(!body || body.allows_arms)
		if(!left_arm && !right_arm)
			. += "arms"
		else if(!left_arm || !right_arm)
			. += left_arm ? "right arm" : "left arm"
	if(!left_leg && !right_leg)
		. += "legs"
	else if(!left_leg || !right_leg)
		. += left_leg ? "right leg" : "left leg"
	if(!head && (!body || body.allows_sensors))
		. += "sensors"

/// Diagnostic readout for all parts.
/obj/vehicle/sealed/mecha/modular/proc/get_diagnostics()
	. = list("Chassis frame: [round(100 * obj_integrity / max_integrity)]%")
	for(var/obj/item/mech_part/part as anything in get_parts())
		. += part.get_diagnostics()
	var/obj/item/on_back = hardpoints[HARDPOINT_BACK]
	if(on_back)
		. += "[capitalize(on_back.name)]: [on_back.get_component_status()]"
	for(var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery in flat_equipment)
		. += "Backup battery ([battery.mounted_hardpoint]): [battery.cell ? "[battery.cell.name] ([round(battery.cell.percent())]%)" : "no power cell"]"

/obj/vehicle/sealed/mecha/modular/can_use_hands(mob/living/user)
	// During a click, only the arm on the clicked button's side counts (see on_mouseclick()).
	var/obj/item/mech_part/arms/clicked_arm = punching_hand && get_arm_for_hand(punching_hand)
	if(punching_hand ? clicked_arm?.is_functional() : has_working_arm())
		return TRUE
	if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
		to_chat(user, span_warning("Error: Effector unit is not responding!"))
		TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
	return FALSE

/obj/vehicle/sealed/mecha/modular/vehicle_move(mob/living/user, direction, forcerotate = FALSE)
	if(!get_working_leg_sides())
		if(!TIMER_COOLDOWN_RUNNING(src, COOLDOWN_MECHA_MESSAGE))
			to_chat(occupants, span_warning("Error: propulsion unit is not responding!"))
			TIMER_COOLDOWN_START(src, COOLDOWN_MECHA_MESSAGE, 2 SECONDS)
		return FALSE
	if(check_legs_locked(user))
		return FALSE
	var/atom/old_loc = loc
	var/old_dir = dir
	pivot_step = uses_pivot_turn()
	// The base mech won't move without its scanning module and capacitor slots filled. Modular
	// exosuits have neither: the exosuit fills them itself for the move only.
	scanmod = src
	capacitor = src
	// The parent needs a cell to move, so use a backup if there's no main one.
	if(!cell)
		var/list/backups = get_power_cells()
		if(length(backups))
			cell = backups[1]
	. = ..()
	scanmod = null
	capacitor = null
	cell = body?.cell
	// Turning on the spot uses the legs' turn delay instead of the step delay.
	if(loc == old_loc && dir != old_dir)
		COOLDOWN_START(src, cooldown_vehicle_move, turn_delay)

/// Pivot turning steps in the new direction as the mech turns.
/obj/vehicle/sealed/mecha/modular/proc/uses_pivot_turn()
	return (isnull(pivot_turn_choice) || pivot_turn_choice) && can_pivot_turn()

/// Only compatible leg assemblies can combine a turn and a step.
/obj/vehicle/sealed/mecha/modular/proc/can_pivot_turn()
	var/list/leg_parts = get_leg_parts()
	if(!length(leg_parts))
		return FALSE
	for(var/obj/item/mech_part/legs/leg as anything in leg_parts)
		if(!leg.pivot_turn || !leg.is_functional())
			return FALSE
	return TRUE

/obj/vehicle/sealed/mecha/modular/multitool_act(mob/living/user, obj/item/tool)
	. = TRUE
	to_chat(user, boxed_message("<b>[src] diagnostics</b>\n[jointext(get_diagnostics(), "\n")]"))

/// Wraps `text` in the colour for a MECH_PART_* damage state: green, yellow, orange, red.
/proc/mech_damage_colour(damage_state, text)
	var/colour = "#ff3333"
	switch(damage_state)
		if(MECH_PART_UNDAMAGED)
			colour = "#33cc33"
		if(MECH_PART_DAMAGED)
			colour = "#cccc00"
		if(MECH_PART_DAMAGED_BAD)
			colour = "#ff8800"
	return "<span style='color:[colour]'><b>[text]</b></span>"

/**
 * Radial menu (no tgui) for picking one of `choices`: either label -> value, or a plain list of
 * atoms or text. Atoms show as their icon; text shows as a labelled box, or as its image in `icons`
 * (label -> image) with the label as the tooltip. `radius` widens the ring, for when it's crowded.
 * Returns the picked value, or null.
 */
/proc/modular_mech_pick(mob/user, atom/anchor, list/choices, list/icons, radius)
	if(!length(choices))
		return null
	var/list/radial = list()
	var/list/values = list()
	for(var/key in choices)
		var/value = choices[key]
		if(isnull(value))
			value = key
		var/label = isatom(key) ? "[key:name]" : "[key]"
		var/base_label = label
		var/count = 1
		while(radial[label])
			count++
			label = "[base_label] ([count])"
		var/image/option
		if(isatom(value))
			var/atom/thing = value
			option = image(thing.icon, thing.icon_state)
		else if(icons?[key])
			option = icons[key]
		else
			// Text options show their label (a couple of short lines; the tooltip has it in full).
			option = image('ntf_modular/icons/mecha/modular/mech_hud.dmi', "hardpoint")
			option.maptext = MAPTEXT("<span style='font-size:6px;text-align:center'>[uppertext(base_label)]</span>")
			option.maptext_width = 40
			option.maptext_x = -4
			option.maptext_height = 28
			option.maptext_y = 2
		radial[label] = option
		values[label] = value
	var/picked = show_radial_menu(user, anchor, radial, radius = radius, require_near = TRUE, tooltips = TRUE)
	return picked ? values[picked] : null
