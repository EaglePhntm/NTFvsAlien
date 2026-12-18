/*
 * Frame alarms: spoken out loud by the suit, so everyone nearby hears them.
 *
 * The supply alarms watch the backpack mounted on the wearer's back (one level of pouches deep).
 * Each alarm has a wire in the suit's wiring panel: cut it to silence that alarm, pulse it to test
 * it. Unpowered frames are silent.
 */

/// Seconds between repeats of each alarm.
GLOBAL_LIST_INIT(power_armor_alarm_cooldowns, list(
	WIRE_PA_AMMO = 45 SECONDS,
	WIRE_PA_MEDS = 45 SECONDS,
	WIRE_PA_POWER = 30 SECONDS,
	WIRE_PA_HEALTH = 20 SECONDS,
	WIRE_PA_IDLE = 30 SECONDS,
	WIRE_PA_POSTURE = 15 SECONDS,
	WIRE_PA_DIAGNOSTICS = 25 SECONDS,
))

/datum/power_frame/proc/alarm_enabled(alarm)
	return !suit.wires.is_cut(WIRE_PA_ANNOUNCEMENTS) && !suit.wires.is_cut(alarm)

/// Sounds `alarm` with `message` unless it's cut, unpowered or on cooldown. Returns TRUE if it sounded.
/datum/power_frame/proc/sound_alarm(alarm, message, force = FALSE)
	if(!alarm_enabled(alarm) || !is_powered())
		return FALSE
	if(!force && world.time < alarm_cooldowns[alarm])
		return FALSE
	if(!force)
		alarm_cooldowns[alarm] = world.time + GLOB.power_armor_alarm_cooldowns[alarm]
#ifdef UNIT_TESTS
	last_alarm = message
#endif
	playsound(wearer || suit, 'sound/machines/triple_beep.ogg', 40, FALSE, 3)
	if(is_emped())
		message = stars(message, 40)
	suit.say(message)
	return TRUE

/datum/power_frame/proc/alarm_ready(alarm)
	return world.time >= alarm_cooldowns[alarm] && alarm_enabled(alarm)

/datum/power_frame/proc/check_alarms()
	if(!wearer || !is_powered())
		return
	if(alarm_ready(WIRE_PA_AMMO) || alarm_ready(WIRE_PA_MEDS))
		var/list/stock = count_backpack_stock(TRUE)
		if(!stock["mounted"])
			sound_alarm(WIRE_PA_AMMO, "WARNING: No storage mounted. No ammunition or medical supplies carried.")
		else if(stock["empty"])
			sound_alarm(WIRE_PA_AMMO, "WARNING: Storage empty. No ammunition or medical supplies carried.")
		else
			if(stock["ammo"] < POWER_ARMOR_LOW_AMMO)
				sound_alarm(WIRE_PA_AMMO, stock["ammo"] ? "WARNING: Ammunition reserves low." : "WARNING: Ammunition reserves depleted.")
			if(stock["meds"] < POWER_ARMOR_LOW_MEDS)
				sound_alarm(WIRE_PA_MEDS, stock["meds"] ? "WARNING: Medical supplies low." : "WARNING: No medical supplies carried.")
	if(cell && cell.charge < cell.maxcharge * POWER_ARMOR_LOW_POWER)
		sound_alarm(WIRE_PA_POWER, "WARNING: Power cell at [round(cell.percent())] percent.")
	if(wearer.stat == DEAD)
		sound_alarm(WIRE_PA_HEALTH, "ALERT: No life signs detected from wearer.")
	else if(wearer.stat == UNCONSCIOUS || wearer.health < wearer.maxHealth * 0.5)
		sound_alarm(WIRE_PA_HEALTH, wearer.stat == CONSCIOUS ? "WARNING: Wearer vitals critical." : "ALERT: Wearer unconscious. Medical attention required.")
	if(world.time - last_wearer_move > POWER_ARMOR_IDLE_TIME)
		sound_alarm(WIRE_PA_IDLE, "NOTICE: No wearer movement for [round((world.time - last_wearer_move) / (1 SECONDS))] seconds.")
	if(wearer.lying_angle && !drowning)
		sound_alarm(WIRE_PA_POSTURE, "WARNING: Frame horizontal. Wearer down.")
	if(!alarm_ready(WIRE_PA_DIAGNOSTICS))
		return
	var/list/damaged
	for(var/name in sections)
		var/datum/power_section/section = sections[name]
		if(section.is_broken())
			LAZYADD(damaged, "[name] plating failure")
		else if(section.is_damaged())
			LAZYADD(damaged, "[name] plating integrity [round(section.integrity_fraction() * 100)] percent")
	if(length(damaged))
		sound_alarm(WIRE_PA_DIAGNOSTICS, "DIAGNOSTICS: [capitalize(english_list(damaged))].")

/// Counts loaded ammo and medical items in the wearer's backpack, one level of nested storage deep.
/datum/power_frame/proc/count_backpack_stock(stop_when_stocked = FALSE)
	. = list("ammo" = 0, "meds" = 0, "empty" = TRUE, "mounted" = FALSE)
	var/obj/item/storage/backpack = wearer?.back
	if(!istype(backpack))
		return
	.["mounted"] = TRUE
	for(var/obj/item/thing in backpack)
		.["empty"] = FALSE
		count_supply(thing, .)
		if(istype(thing, /obj/item/storage))
			for(var/obj/item/inner in thing)
				count_supply(inner, .)
		if(stop_when_stocked && .["ammo"] >= POWER_ARMOR_LOW_AMMO && .["meds"] >= POWER_ARMOR_LOW_MEDS)
			return

/datum/power_frame/proc/count_supply(obj/item/thing, list/stock)
	if(istype(thing, /obj/item/ammo_magazine))
		var/obj/item/ammo_magazine/magazine = thing
		if(magazine.current_rounds > 0)
			stock["ammo"]++
	else if(istype(thing, /obj/item/cell/lasgun))
		var/obj/item/cell/lasgun/lasgun_cell = thing
		if(lasgun_cell.charge > 0)
			stock["ammo"]++
	else if(istype(thing, /obj/item/reagent_containers/hypospray) || istype(thing, /obj/item/reagent_containers/pill) || istype(thing, /obj/item/stack/medical))
		stock["meds"]++

/datum/wires/power_frame/New(atom/holder)
	wires = list(
		WIRE_PA_ANNOUNCEMENTS,
		WIRE_PA_AMMO,
		WIRE_PA_MEDS,
		WIRE_PA_POWER,
		WIRE_PA_HEALTH,
		WIRE_PA_IDLE,
		WIRE_PA_POSTURE,
		WIRE_PA_DIAGNOSTICS,
	)
	add_duds(1)
	return ..()

/datum/wires/power_frame/interactable(mob/user)
	var/obj/item/clothing/suit/modular/suit = holder
	return suit.power?.panel_open && !suit.power.wearer

/datum/wires/power_frame/get_status()
	var/obj/item/clothing/suit/modular/suit = holder
	. = list()
	. += "The status display reads: [suit.power?.is_powered() ? "POWERED" : "NO POWER"]."
	. += "Announcements [is_cut(WIRE_PA_ANNOUNCEMENTS) ? "OFF" : "ON"] ([get_color_of_wire(WIRE_PA_ANNOUNCEMENTS)] wire)."

/datum/wires/power_frame/on_pulse(wire, user)
	var/obj/item/clothing/suit/modular/suit = holder
	if(!is_dud(wire))
		suit.power?.sound_alarm(wire, "TEST: [wire].", TRUE)
