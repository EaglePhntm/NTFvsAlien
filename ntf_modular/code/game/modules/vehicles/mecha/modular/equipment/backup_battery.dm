/**
 * # Backup battery
 *
 * A spare power cell for a shoulder. The exosuit runs on its own cell first, and draws on this one
 * once that's down to the level picked in its settings, empty or missing. Clicking the battery on the
 * HUD switches over to it, or back, at any time. Chargers fill the exosuit's own cell first, then this one.
 * Comes with a high-capacity cell; any other power cell fits. The cell comes out by using the
 * battery in hand (or with a screwdriver), or with a crowbar while it's on an exosuit.
 */
/obj/item/mecha_parts/mecha_equipment/backup_battery
	name = "exosuit backup battery"
	desc = "A shoulder-mounted housing for a second power cell. Takes over when the exosuit's own cell runs low, or when it's switched on."
	icon = 'ntf_modular/icons/mecha/modular/mech_equipment.dmi'
	icon_state = "mech_battery"
	mech_overlay_state = "mech_battery"
	equipment_slot = MECHA_UTILITY
	modular_hardpoints = list(HARDPOINT_LEFT_SHOULDER, HARDPOINT_RIGHT_SHOULDER)
	/// The cell inside, or null.
	var/obj/item/cell/cell = /obj/item/cell/high

/obj/item/mecha_parts/mecha_equipment/backup_battery/Initialize(mapload)
	. = ..()
	if(cell)
		cell = new cell(src)

/obj/item/mecha_parts/mecha_equipment/backup_battery/Destroy()
	. = ..()
	QDEL_NULL(cell)

/obj/item/mecha_parts/mecha_equipment/backup_battery/can_attach(obj/vehicle/sealed/mecha/M, attach_right = FALSE)
	// Only modular exosuits know how to draw on it.
	return FALSE

/obj/item/mecha_parts/mecha_equipment/backup_battery/examine(mob/user)
	. = ..()
	if(cell)
		. += span_notice("It holds [cell.name], charged to [round(cell.percent())]%. Use it in hand to take the cell out.")
	else
		. += span_warning("It has no power cell.")

// However the cell leaves (taken out, blown up), it's gone.
/obj/item/mecha_parts/mecha_equipment/backup_battery/Exited(atom/movable/gone, direction)
	. = ..()
	if(gone != cell)
		return
	cell = null
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_hud()

/// Puts a cell in from a user's hand. Returns TRUE on success.
/obj/item/mecha_parts/mecha_equipment/backup_battery/proc/install_cell(obj/item/cell/new_cell, mob/user)
	if(cell)
		to_chat(user, span_warning("[src] already has [cell] installed."))
		return FALSE
	if(user && !user.transferItemToLoc(new_cell, src))
		return FALSE
	if(!user)
		new_cell.forceMove(src)
	cell = new_cell
	user?.visible_message(span_notice("[user] installs [new_cell] in [src]."), span_notice("You install [new_cell] in [src]."))
	playsound(chassis || src, 'sound/machines/click.ogg', 30, TRUE)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.update_hud()
	return TRUE

/// Takes the cell out, into a user's hands. Only while it's off the exosuit.
/obj/item/mecha_parts/mecha_equipment/backup_battery/proc/remove_cell(mob/user)
	if(!cell)
		to_chat(user, span_warning("There's no power cell in [src]."))
		return
	var/obj/item/cell/removed = cell
	removed.forceMove(drop_location())
	removed.update_appearance()
	user.put_in_hands(removed)
	user.visible_message(span_notice("[user] removes [removed] from [src]."), span_notice("You remove [removed] from [src]."))
	playsound(src, 'sound/machines/click.ogg', 30, TRUE)

/obj/item/mecha_parts/mecha_equipment/backup_battery/attack_self(mob/user)
	. = ..()
	if(.)
		return
	remove_cell(user)

/obj/item/mecha_parts/mecha_equipment/backup_battery/screwdriver_act(mob/living/user, obj/item/tool)
	. = TRUE
	tool.play_tool_sound(src)
	remove_cell(user)

/obj/item/mecha_parts/mecha_equipment/backup_battery/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/cell))
		install_cell(I, user)
		return TRUE
	return ..()

// Nothing to aim: it's switched over to from its HUD button.
/obj/item/mecha_parts/mecha_equipment/backup_battery/action(mob/source, atom/target, list/modifiers)
	return FALSE

/obj/item/mecha_parts/mecha_equipment/backup_battery/can_hud_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/backup_battery/hud_instant_toggle()
	return TRUE

/obj/item/mecha_parts/mecha_equipment/backup_battery/hud_toggle(mob/user)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	if(istype(mech))
		mech.toggle_backup_battery(src, user)

/obj/item/mecha_parts/mecha_equipment/backup_battery/detach(atom/moveto)
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	. = ..()
	if(istype(mech) && mech.chosen_battery == src)
		mech.chosen_battery = null
		mech.update_backup_power()

/obj/item/mecha_parts/mecha_equipment/backup_battery/get_hud_state_text()
	if(!cell)
		return "NO CELL"
	var/obj/vehicle/sealed/mecha/modular/mech = chassis
	return istype(mech) && mech.get_battery_in_use() == src ? "ON" : "[round(cell.percent())]%"

/obj/item/mecha_parts/mecha_equipment/backup_battery/get_hud_status_value()
	return cell?.maxcharge ? cell.charge / cell.maxcharge : 0

/*
 * How the exosuit shares its power between its own cell and its backup batteries.
 */

/obj/vehicle/sealed/mecha/modular
	/// Charge left in its own cell, in percent, at which the backup batteries take over. 0 is once it's empty.
	var/backup_takeover = 0
	/// The backup battery the pilot switched over to, till they switch back or it's empty.
	var/obj/item/mecha_parts/mecha_equipment/backup_battery/chosen_battery
	/// The pilot switched back to its own cell, though that's low enough for the backups to take over.
	var/stay_on_main_cell = FALSE
	/// TRUE while it's drawing on its backup batteries.
	var/on_backup_power = FALSE
	/// Between announcements that the backup batteries took over.
	COOLDOWN_DECLARE(backup_power_warning)

/// Every cell that can power the exosuit: its own, then its backups. Chargers fill them in this order.
/obj/vehicle/sealed/mecha/modular/proc/get_power_cells()
	. = list()
	if(cell)
		. += cell
	for(var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery in flat_equipment)
		if(battery.cell)
			. |= battery.cell

/// The backup battery it's drawing on, or null while it's on its own cell.
/obj/vehicle/sealed/mecha/modular/proc/get_battery_in_use()
	if(chosen_battery?.cell?.charge)
		return chosen_battery
	// Not `cell`: with none of its own, that's a backup's while it takes a step.
	var/obj/item/cell/main = body?.cell
	if(main?.charge && (stay_on_main_cell || main.percent() > backup_takeover))
		return null
	for(var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery in flat_equipment)
		if(battery.cell?.charge)
			return battery

/// Switches over to `battery`, or back to its own cell if it's already drawing on that. Returns TRUE if it switched.
/obj/vehicle/sealed/mecha/modular/proc/toggle_backup_battery(obj/item/mecha_parts/mecha_equipment/backup_battery/battery, mob/user)
	var/switching_back = get_battery_in_use() == battery
	var/obj/item/cell/source = switching_back ? body?.cell : battery.cell
	if(!source?.charge)
		if(user)
			balloon_alert(user, "[switching_back ? "main" : "backup"] cell [source ? "empty" : "missing"]!")
		return FALSE
	chosen_battery = switching_back ? null : battery
	stay_on_main_cell = switching_back
	update_backup_power()
	if(user)
		balloon_alert(user, "on [switching_back ? "main cell" : "backup battery"]")
	playsound(src, 'sound/machines/click.ogg', 30, TRUE)
	log_message("Switched to its [switching_back ? "main cell" : "backup battery"][user ? " by [key_name(user)]" : ""].", LOG_MECHA)
	update_hud()
	return TRUE

/// Keeps track of which cell it's on as they run down and fill up, and tells the crew when that changes by itself.
/obj/vehicle/sealed/mecha/modular/proc/update_backup_power()
	var/obj/item/cell/main = body?.cell
	if(chosen_battery && !chosen_battery.cell?.charge)
		chosen_battery = null
		if(main?.charge)
			to_chat(occupants, "[icon2html(src, occupants)][span_warning("Backup battery empty. Switching back to the main power cell.")]")
	if(!main?.charge || main.percent() > backup_takeover)
		stay_on_main_cell = FALSE
	var/on_backup = !!get_battery_in_use()
	if(on_backup == on_backup_power)
		return
	on_backup_power = on_backup
	update_hud()
	if(!on_backup || chosen_battery || !COOLDOWN_FINISHED(src, backup_power_warning))
		return
	COOLDOWN_START(src, backup_power_warning, 30 SECONDS)
	to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("Warning: main power cell [main?.charge ? "down to [round(main.percent())]%" : "empty"]. Running on backup power!")]")
	SEND_SOUND(occupants, sound('sound/machines/warning-buzzer.ogg', volume = 50))

// Null without any cell, as on any exosuit.
/obj/vehicle/sealed/mecha/modular/get_charge()
	. = null
	for(var/obj/item/cell/source as anything in get_power_cells())
		. += source.charge

/// Charge left in all its cells, 0-1.
/obj/vehicle/sealed/mecha/modular/proc/get_charge_fraction()
	var/total = 0
	for(var/obj/item/cell/source as anything in get_power_cells())
		total += source.maxcharge
	return total ? get_charge() / total : 0

/// Takes `amount` from the cell in use, then from the others. Takes nothing if they can't cover it.
/obj/vehicle/sealed/mecha/modular/use_power(amount)
	if(!get_charge() || get_charge() < amount)
		return FALSE
	var/list/sources = get_power_cells()
	var/obj/item/mecha_parts/mecha_equipment/backup_battery/battery = get_battery_in_use()
	if(battery)
		sources = list(battery.cell) | sources
	for(var/obj/item/cell/source as anything in sources)
		var/share = min(amount, source.charge)
		if(share <= 0 || !source.use(share))
			if(QDELETED(src)) // A rigged cell just blew up.
				return FALSE
			continue
		amount -= share
		if(amount <= 0)
			break
	update_backup_power()
	return amount <= 0

/obj/vehicle/sealed/mecha/modular/get_recharge_room()
	. = 0
	for(var/obj/item/cell/source as anything in get_power_cells())
		. += max(source.maxcharge - source.charge, 0)

/obj/vehicle/sealed/mecha/modular/give_power(amount)
	var/list/sources = get_power_cells()
	if(!length(sources))
		return FALSE
	for(var/obj/item/cell/source as anything in sources)
		var/share = min(amount, source.maxcharge - source.charge)
		if(share > 0)
			amount -= source.give(share)
	return TRUE
