/*
 * Exosuit settings, from the SETTINGS button on the pilot HUD. They're stored on the exosuit, so
 * they stay with it from pilot to pilot.
 *
 * - Melee arm: which arm punches (by mouse button, left only, right only, the strongest, or
 *   taking turns).
 * - Hotkeys: a key for reloading or arming a hand, switching the spotlights or energy shield,
 *   power, hatch, locks, sensors or ejecting. Nothing that aims or fires shoulder weapons.
 * - Auto-reload: weapons reload from the ammo cache shortly after they run dry (needs power).
 * - Auto hatch: the hatch shuts shortly after a pilot climbs in, once there's power.
 * - Close hatch on entry, safe hands on exit, low-power alarm, and smashing through obstacles.
 * - Backup battery (if fitted): main cell charge where it takes over.
 * - Guns: full auto (default) or bursts.
 * - Legs (tracks, wheels and quadlegs only): free or locked in place.
 * - Trailer: hitches on a cargo trolley next to it, or lets go of the one it's pulling.
 * - Rename. Not undone by defaults.
 * - Spotlight: colour (colour picker), hue (turned in steps) and brightness (also sets reach).
 */

/// Low-power alarm thresholds to cycle through, in percent. 0 is off.
#define MECH_LOW_POWER_STEPS list(0, 10, 25, 50)
/// Main cell charge steps for the backup batteries to take over at, in percent.
#define MECH_BACKUP_TAKEOVER_STEPS list(0, 10, 25, 50, 75)
/// Time from a weapon running empty to auto-reload loading it.
#define MECH_AUTO_RELOAD_DELAY (1.5 SECONDS)
/// Time from climbing in (or powering up) to auto hatch shutting the hatch.
#define MECH_AUTO_HATCH_DELAY (1.5 SECONDS)
/// Spotlight brightness levels to cycle through, in percent.
#define MECH_SPOTLIGHT_BRIGHTNESS_STEPS list(50, 75, 100, 150, 200)
/// How far one hue step turns the spotlight's colour, in degrees.
#define MECH_SPOTLIGHT_HUE_STEP 30
/// Reach of the spotlight at 100% brightness, in tiles. Brighter reaches further.
#define MECH_SPOTLIGHT_BASE_RANGE 8
/// Extra power per second for every 100% of brightness over 100%.
#define MECH_SPOTLIGHT_EXTRA_DRAIN 2

/// Hotkey actions: id -> name shown in the menu.
GLOBAL_LIST_INIT(modular_mech_hotkey_actions, list(
	"reload_left" = "reload left hand",
	"reload_right" = "reload right hand",
	"arm_left" = "arm/safe left hand",
	"arm_right" = "arm/safe right hand",
	"spotlight" = "spotlights",
	"shield" = "energy shield",
	"binoculars" = "binoculars",
	"power" = "power",
	"hatch" = "hatch",
	"hatch_lock" = "hatch lock",
	"hardpoint_lock" = "hardpoint lock",
	"hands" = "own hands",
	"sensors" = "sensors",
	"eject" = "eject",
))

/obj/vehicle/sealed/mecha/modular
	/// Which arm punches. One of MECH_MELEE_MODES.
	var/melee_arm_mode = MECH_MELEE_BUTTON
	/// Hand that threw the last punch, for MECH_MELEE_ALTERNATE.
	var/last_punch_hand = HARDPOINT_RIGHT_HAND
	/// Key -> hotkey action id (see modular_mech_hotkey_actions).
	var/list/hotkeys = list()
	/// Weapons reload from the ammo cache shortly after they run empty. Needs power.
	var/auto_reload = FALSE
	/// Weapons auto-reload is in the middle of reloading.
	var/list/auto_reloading
	/// Shut the hatch shortly after a pilot climbs in (or after power-up). Needs power.
	var/auto_close_hatch = FALSE
	/// Hands go back to safe when the pilot climbs out.
	var/safe_hands_on_exit = TRUE
	/// Hands that were armed when they were safed on exit, armed again for the next pilot.
	var/list/hands_armed_at_exit
	/// Warn the pilot when the cell drops below this percentage. 0 is off.
	var/low_power_alarm = 25
	/// TRUE once the low-power alarm has gone off, until the cell is back above the threshold.
	var/low_power_warned = FALSE
	/// Pilot -> hotkey action id, while waiting for that pilot to press the key to bind.
	var/list/hotkey_capture
	/// Spotlight colour, before the hue shift.
	var/spotlight_color = "#FFFFFF"
	/// Degrees the spotlight colour's hue is turned (-180 to 180). Pale colours get a light tint.
	var/spotlight_hue = 0
	/// Spotlight brightness in percent. Brighter reaches further and drains more power.
	var/spotlight_brightness = 100
	/// Guns fire full auto. Off, they fire in bursts (see set_full_auto()).
	var/burst_weapons_full_auto = TRUE

/*
 * Melee arm.
 */

/// The hand whose arm a click punches with, following melee_arm_mode.
/obj/vehicle/sealed/mecha/modular/proc/get_punching_hand(list/modifiers)
	var/clicked = LAZYACCESS(modifiers, RIGHT_CLICK) ? HARDPOINT_RIGHT_HAND : HARDPOINT_LEFT_HAND
	switch(melee_arm_mode)
		if(MECH_MELEE_LEFT)
			return HARDPOINT_LEFT_HAND
		if(MECH_MELEE_RIGHT)
			return HARDPOINT_RIGHT_HAND
		if(MECH_MELEE_STRONGEST)
			var/best_hand = clicked
			var/best_damage = -1
			for(var/hand in list(HARDPOINT_LEFT_HAND, HARDPOINT_RIGHT_HAND))
				var/obj/item/mech_part/arms/arm = get_arm_for_hand(hand)
				if(arm?.is_functional() && arm.melee_damage > best_damage)
					best_hand = hand
					best_damage = arm.melee_damage
			return best_hand
		if(MECH_MELEE_ALTERNATE)
			var/next_hand = last_punch_hand == HARDPOINT_LEFT_HAND ? HARDPOINT_RIGHT_HAND : HARDPOINT_LEFT_HAND
			var/obj/item/mech_part/arms/next_arm = get_arm_for_hand(next_hand)
			if(!next_arm?.is_functional())
				next_hand = last_punch_hand
			return next_hand
	return clicked

/// Remembers which hand punched, for MECH_MELEE_ALTERNATE.
/obj/vehicle/sealed/mecha/modular/proc/note_punch(hand)
	last_punch_hand = hand

/*
 * Hotkeys.
 */

/obj/vehicle/sealed/mecha/modular/add_occupant(mob/M, control_flags)
	. = ..()
	if(!.)
		return
	RegisterSignal(M, COMSIG_MOB_KEYDOWN, PROC_REF(on_pilot_key_down), override = TRUE)
	schedule_auto_close(M)
	// Hands safed when the last pilot climbed out are armed again, as they were left.
	if(length(hands_armed_at_exit) && LAZYLEN(occupants) == 1)
		for(var/hardpoint in hands_armed_at_exit)
			if(hardpoints[hardpoint] && !armed_hands[hardpoint])
				set_hand_armed(hardpoint, TRUE)
	hands_armed_at_exit = null

/obj/vehicle/sealed/mecha/modular/remove_occupant(mob/M)
	UnregisterSignal(M, COMSIG_MOB_KEYDOWN)
	LAZYREMOVE(hotkey_capture, M)
	. = ..()
	if(safe_hands_on_exit && !LAZYLEN(occupants) && length(armed_hands))
		hands_armed_at_exit = armed_hands.Copy()
		armed_hands = list()
		update_hud()

/**
 * With auto hatch on, shuts the hatch on `pilot` after a short delay. It's powered: climbing into
 * a powered-down exosuit, it closes once the exosuit has finished powering up.
 */
/obj/vehicle/sealed/mecha/modular/proc/schedule_auto_close(mob/pilot)
	if(!auto_close_hatch || hatch_closed || power != MECH_POWER_ON)
		return
	addtimer(CALLBACK(src, PROC_REF(auto_close_on_entry), pilot), MECH_AUTO_HATCH_DELAY, TIMER_UNIQUE | TIMER_OVERRIDE)

/obj/vehicle/sealed/mecha/modular/proc/auto_close_on_entry(mob/pilot)
	if(QDELETED(src) || !(pilot in occupants) || hatch_closed || !auto_close_hatch || power != MECH_POWER_ON)
		return
	set_hatch(TRUE, pilot)

/obj/vehicle/sealed/mecha/modular/proc/on_pilot_key_down(mob/living/source, key, client/user)
	SIGNAL_HANDLER
	INVOKE_ASYNC(src, PROC_REF(handle_hotkey), source, key)

/**
 * A pilot pressed `key`. While binding a hotkey, the key gets bound; otherwise it runs whatever
 * action is bound to it. Returns TRUE if the key did something.
 */
/obj/vehicle/sealed/mecha/modular/proc/handle_hotkey(mob/living/pilot, key)
	if(!(pilot in occupants))
		return FALSE
	var/capturing = LAZYACCESS(hotkey_capture, pilot)
	if(capturing)
		return capture_hotkey(pilot, key, capturing)
	var/action = hotkeys[normalize_hotkey(key)]
	if(!action || !(pilot in return_controllers_with_flag(VEHICLE_CONTROL_SETTINGS)) || pilot.incapacitated(TRUE))
		return FALSE
	run_hotkey_action(action, pilot)
	return TRUE

/// Key names as BYOND sends them, with single letters upper-cased so "r" and "R" match.
/proc/normalize_hotkey(key)
	return length(key) == 1 ? uppertext(key) : key

/// Starts waiting for `pilot` to press the key for `action`.
/obj/vehicle/sealed/mecha/modular/proc/start_hotkey_capture(mob/living/pilot, action)
	LAZYSET(hotkey_capture, pilot, action)
	to_chat(pilot, "[icon2html(src, pilot)][span_notice("Press the key for <b>[GLOB.modular_mech_hotkey_actions[action]]</b>. Escape cancels, Backspace clears it.")]")
	addtimer(CALLBACK(src, PROC_REF(end_hotkey_capture), pilot, action), 10 SECONDS)

/obj/vehicle/sealed/mecha/modular/proc/end_hotkey_capture(mob/living/pilot, action)
	if(LAZYACCESS(hotkey_capture, pilot) != action)
		return
	LAZYREMOVE(hotkey_capture, pilot)
	to_chat(pilot, "[icon2html(src, pilot)][span_warning("No key pressed. Hotkey not changed.")]")

/// Binds `key` to `action`, replacing whatever it was bound to. Returns TRUE if it was bound.
/obj/vehicle/sealed/mecha/modular/proc/capture_hotkey(mob/living/pilot, key, action)
	if(key in list("Shift", "Ctrl", "Alt"))
		return FALSE // Wait for a real key.
	LAZYREMOVE(hotkey_capture, pilot)
	var/action_name = GLOB.modular_mech_hotkey_actions[action]
	if(key == "Escape")
		to_chat(pilot, "[icon2html(src, pilot)][span_notice("Hotkey not changed.")]")
		return FALSE
	if(key == "Back" || key == "Delete")
		clear_hotkey(action)
		to_chat(pilot, "[icon2html(src, pilot)][span_notice("Cleared the hotkey for [action_name].")]")
		return TRUE
	return bind_hotkey(key, action, pilot)

/// Binds `key` to `action` (one key per action). Movement keys are refused. Returns TRUE on success.
/obj/vehicle/sealed/mecha/modular/proc/bind_hotkey(key, action, mob/living/pilot)
	key = normalize_hotkey(key)
	if(!(action in GLOB.modular_mech_hotkey_actions) || !key)
		return FALSE
	if(pilot?.client?.movement_keys[key])
		to_chat(pilot, "[icon2html(src, pilot)][span_warning("[key] moves the exosuit. Pick another key.")]")
		return FALSE
	clear_hotkey(action)
	hotkeys[key] = action
	if(pilot)
		var/list/also_bound = pilot.client?.prefs?.key_bindings?[key]
		to_chat(pilot, "[icon2html(src, pilot)][span_notice("[key] now works the [GLOB.modular_mech_hotkey_actions[action]].")]")
		if(length(also_bound))
			to_chat(pilot, span_warning("[key] is also bound to [english_list(also_bound)] in your keybindings, which will still happen too."))
	return TRUE

/obj/vehicle/sealed/mecha/modular/proc/clear_hotkey(action)
	for(var/key in hotkeys.Copy())
		if(hotkeys[key] == action)
			hotkeys -= key

/// The key bound to `action`, or null.
/obj/vehicle/sealed/mecha/modular/proc/get_hotkey(action)
	for(var/key in hotkeys)
		if(hotkeys[key] == action)
			return key
	return null

/// Does a hotkey action. Hands only: shoulder weapons can't be worked from hotkeys.
/obj/vehicle/sealed/mecha/modular/proc/run_hotkey_action(action, mob/living/pilot)
	switch(action)
		if("reload_left")
			reload_hand(HARDPOINT_LEFT_HAND, pilot)
		if("reload_right")
			reload_hand(HARDPOINT_RIGHT_HAND, pilot)
		if("arm_left")
			set_hand_armed(HARDPOINT_LEFT_HAND, !armed_hands[HARDPOINT_LEFT_HAND], pilot)
		if("arm_right")
			set_hand_armed(HARDPOINT_RIGHT_HAND, !armed_hands[HARDPOINT_RIGHT_HAND], pilot)
		if("spotlight")
			var/found = FALSE
			for(var/obj/item/mecha_parts/mecha_equipment/spotlight/light in flat_equipment)
				found = TRUE
				if(can_use_equipment(pilot, light))
					light.hud_toggle(pilot)
			if(!found)
				balloon_alert(pilot, "no spotlight!")
		if("shield")
			var/obj/item/mecha_parts/mecha_equipment/shield_generator/generator = locate() in flat_equipment
			if(!generator)
				balloon_alert(pilot, "no energy shield!")
			else if(can_use_equipment(pilot, generator))
				generator.hud_toggle(pilot)
		if("binoculars")
			var/obj/item/mecha_parts/mecha_equipment/binoculars/binoculars = locate() in flat_equipment
			if(!binoculars)
				to_chat(pilot, "[icon2html(src, pilot)][span_warning("No binoculars fitted.")]")
			else if(can_use_equipment(pilot, binoculars))
				binoculars.hud_toggle(pilot)
		if("power")
			if(power == MECH_POWER_OFF)
				power_up(pilot)
			else if(power == MECH_POWER_ON)
				power_down("Powering down.")
		if("hatch")
			set_hatch(!hatch_closed, pilot)
		if("hatch_lock")
			set_hatch_lock(!hatch_locked, pilot)
		if("hardpoint_lock")
			set_hardpoints_locked(!hardpoints_locked, pilot)
		if("hands")
			set_reaching_out(!reaching_out, pilot)
		if("sensors")
			toggle_sensors(pilot)
		if("eject")
			INVOKE_ASYNC(src, TYPE_PROC_REF(/atom/movable, resisted_against), pilot)
	update_hud()

/// Reloads the ballistic weapon in a hand from the ammo cache. Returns TRUE if it reloaded.
/obj/vehicle/sealed/mecha/modular/proc/reload_hand(hand, mob/living/pilot)
	var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/gun = hardpoints[hand]
	if(!istype(gun))
		if(pilot)
			balloon_alert(pilot, "nothing to reload!")
		return FALSE
	if(!can_use_equipment(pilot, gun))
		return FALSE
	if(gun.projectiles >= initial(gun.projectiles))
		if(pilot)
			balloon_alert(pilot, "already loaded")
		return FALSE
	if(!gun.rearm())
		if(pilot)
			balloon_alert(pilot, "no spare ammo!")
		return FALSE
	if(pilot)
		balloon_alert(pilot, "[hand] reloaded")
	playsound(src, 'sound/mecha/mag_bullet_insert.ogg', 50, TRUE)
	return TRUE

/*
 * Auto-reload and the low-power alarm.
 */

/**
 * With auto-reload on and the power up, starts reloading any empty ballistic weapon. The reload
 * lands after a short delay (see finish_auto_reload()). Called after each pilot click and on
 * every process tick.
 */
/obj/vehicle/sealed/mecha/modular/proc/auto_reload_weapons()
	if(!auto_reload || power != MECH_POWER_ON)
		return
	for(var/hardpoint in hardpoints)
		var/obj/item/mecha_parts/mecha_equipment/weapon/ballistic/gun = hardpoints[hardpoint]
		if(!istype(gun) || gun.projectiles > 0 || (gun in auto_reloading))
			continue
		LAZYADD(auto_reloading, gun)
		playsound(src, 'sound/weapons/guns/interact/cocked.ogg', 30, TRUE)
		addtimer(CALLBACK(src, PROC_REF(finish_auto_reload), gun), MECH_AUTO_RELOAD_DELAY)

/// Loads a weapon that auto-reload started on, if it's still mounted, empty and powered.
/obj/vehicle/sealed/mecha/modular/proc/finish_auto_reload(obj/item/mecha_parts/mecha_equipment/weapon/ballistic/gun)
	LAZYREMOVE(auto_reloading, gun)
	if(QDELETED(src) || QDELETED(gun) || gun.chassis != src || !auto_reload || power != MECH_POWER_ON || gun.projectiles > 0)
		return
	if(!gun.rearm())
		return
	to_chat(occupants, "[icon2html(src, occupants)][span_notice("[capitalize(gun.mounted_hardpoint || gun.name)] reloaded automatically.")]")
	playsound(src, 'sound/mecha/mag_bullet_insert.ogg', 50, TRUE)
	update_hud()

/obj/vehicle/sealed/mecha/modular/process(delta_time)
	. = ..()
	check_low_power()
	// The base mech already pays for its light; a turned-up spotlight costs extra.
	if((mecha_flags & LIGHTS_ON) && spotlight_brightness > 100)
		use_power(MECH_SPOTLIGHT_EXTRA_DRAIN * (spotlight_brightness - 100) / 100 * delta_time)
	// Catches weapons emptied by bursts that finished after the click.
	auto_reload_weapons()

/obj/vehicle/sealed/mecha/modular/proc/check_low_power()
	if(!low_power_alarm || !cell || power != MECH_POWER_ON)
		return
	var/percent = cell.percent()
	if(percent >= low_power_alarm)
		low_power_warned = FALSE
		return
	if(low_power_warned)
		return
	low_power_warned = TRUE
	to_chat(occupants, "[icon2html(src, occupants)][span_userdanger("Warning: power cell below [low_power_alarm]%!")]")
	SEND_SOUND(occupants, sound('sound/machines/warning-buzzer.ogg', volume = 50))

/*
 * Spotlight colour, hue and brightness. The spotlights light the exosuit's own light, so these
 * set that light.
 */

/// The spotlight's colour after the hue shift.
/obj/vehicle/sealed/mecha/modular/proc/get_spotlight_color()
	if(!spotlight_hue)
		return spotlight_color
	var/list/hsv = rgb2num(spotlight_color, COLORSPACE_HSV)
	// White and greys have no hue to turn: give them a light tint so the hue setting shows.
	hsv[2] = max(hsv[2], 25)
	hsv[1] = (hsv[1] + spotlight_hue + 360) % 360
	return rgb(hsv[1], hsv[2], hsv[3], space = COLORSPACE_HSV)

/// Applies the spotlight settings to the exosuit's light.
/obj/vehicle/sealed/mecha/modular/proc/apply_spotlight_settings()
	set_light_color(get_spotlight_color())
	set_light_power(spotlight_brightness / 100)
	set_light_range(clamp(round(MECH_SPOTLIGHT_BASE_RANGE * sqrt(spotlight_brightness / 100)), 3, 12))
	for(var/obj/item/mecha_parts/mecha_equipment/spotlight/light in flat_equipment)
		light.update_beam()

/// Asks for a new spotlight colour with the colour picker. Returns TRUE if it changed.
/obj/vehicle/sealed/mecha/modular/proc/pick_spotlight_color(mob/living/user)
	var/new_color = input(user, "Choose the spotlight colour", "Spotlight colour", spotlight_color) as color|null
	if(!new_color || !(user in occupants))
		return FALSE
	set_spotlight_color(new_color)
	return TRUE

/obj/vehicle/sealed/mecha/modular/proc/set_spotlight_color(new_color)
	spotlight_color = sanitize_hexcolor(new_color, 6, TRUE, spotlight_color)
	apply_spotlight_settings()

/// Turns the hue `steps` hue steps (negative to turn back), wrapping at +-180 degrees.
/obj/vehicle/sealed/mecha/modular/proc/shift_spotlight_hue(steps)
	spotlight_hue += steps * MECH_SPOTLIGHT_HUE_STEP
	if(spotlight_hue > 180)
		spotlight_hue -= 360
	else if(spotlight_hue <= -180)
		spotlight_hue += 360
	apply_spotlight_settings()

/// Moves to the next brightness level, wrapping round.
/obj/vehicle/sealed/mecha/modular/proc/cycle_spotlight_brightness()
	var/list/steps = MECH_SPOTLIGHT_BRIGHTNESS_STEPS
	spotlight_brightness = steps[(steps.Find(spotlight_brightness) % length(steps)) + 1]
	apply_spotlight_settings()

/// Spotlight submenu. Stays open until closed, so the light can be tuned while watching it.
/obj/vehicle/sealed/mecha/modular/proc/open_spotlight_menu(mob/living/user)
	while(user in occupants)
		var/list/choices = list(
			"colour: [spotlight_color]" = "colour",
			"hue +[MECH_SPOTLIGHT_HUE_STEP]°" = "hue_up",
			"hue -[MECH_SPOTLIGHT_HUE_STEP]°" = "hue_down",
			"brightness: [spotlight_brightness]%" = "brightness",
			"reset light" = "reset",
		)
		var/picked = modular_mech_pick(user, src, choices)
		if(!picked || !(user in occupants) || user.incapacitated(TRUE))
			return
		switch(picked)
			if("colour")
				pick_spotlight_color(user)
			if("hue_up")
				shift_spotlight_hue(1)
			if("hue_down")
				shift_spotlight_hue(-1)
			if("brightness")
				cycle_spotlight_brightness()
			if("reset")
				reset_spotlight_settings()
		balloon_alert(user, "light: [get_spotlight_color()], hue [spotlight_hue > 0 ? "+" : ""][spotlight_hue]°, [spotlight_brightness]%")

/obj/vehicle/sealed/mecha/modular/proc/reset_spotlight_settings()
	spotlight_color = initial(spotlight_color)
	spotlight_hue = initial(spotlight_hue)
	spotlight_brightness = initial(spotlight_brightness)
	apply_spotlight_settings()

/*
 * The settings menu.
 */

/// Opens the settings menu (a radial, no tgui). Stays open until closed or the pilot leaves.
/obj/vehicle/sealed/mecha/modular/proc/open_settings_menu(mob/living/user)
	if(close_hud_menu(user))
		return
	while(user in occupants)
		// Short labels: they're printed on small radial buttons.
		var/list/choices = list(
			"melee: [melee_arm_mode]" = "melee",
			"hotkeys" = "hotkeys",
			"auto reload: [auto_reload ? "on" : "off"]" = "auto_reload",
			"auto hatch: [auto_close_hatch ? "on" : "off"]" = "auto_close",
			"safe on exit: [safe_hands_on_exit ? "on" : "off"]" = "safe_exit",
			"low power: [low_power_alarm ? "[low_power_alarm]%" : "off"]" = "low_power",
			"smash: [bumpsmash ? "on" : "off"]" = "bumpsmash",
			"auto crawl: [auto_crawl ? "on" : "off"]" = "auto_crawl",
			"pivot turn: [uses_pivot_turn() ? "on" : "off"]" = "pivot_turn",
			"guns: [burst_weapons_full_auto ? "full auto" : "bursts"]" = "burst_mode",
			"spotlight" = "spotlight",
			"rename" = "rename",
			"defaults" = "defaults",
		)
		if(legs_locked || can_lock_legs())
			choices["legs: [legs_locked ? "locked" : "free"]"] = "leg_lock"
		if(locate(/obj/item/mecha_parts/mecha_equipment/backup_battery) in flat_equipment)
			choices["backup at: [backup_takeover ? "[backup_takeover]%" : "empty"]"] = "backup_takeover"
		var/obj/vehicle/train/cargo/trolley/trailer = hitched_trailer || get_trailer_in_reach()
		if(trailer)
			choices[hitched_trailer ? "unhitch trailer" : "hitch trailer"] = "trailer"
		var/picked = modular_mech_pick(user, src, choices)
		if(!picked || !(user in occupants) || user.incapacitated(TRUE))
			return
		switch(picked)
			if("trailer")
				if(hitched_trailer)
					unhitch_trailer(user)
				else if(!QDELETED(trailer))
					hitch_trailer(trailer, user)
			if("melee")
				var/list/modes = MECH_MELEE_MODES
				melee_arm_mode = modes[(modes.Find(melee_arm_mode) % length(modes)) + 1]
				balloon_alert(user, "melee: [melee_arm_mode]")
			if("hotkeys")
				if(open_hotkey_menu(user))
					return // Waiting for a key press.
			if("auto_reload")
				auto_reload = !auto_reload
			if("auto_close")
				auto_close_hatch = !auto_close_hatch
				schedule_auto_close(user)
			if("safe_exit")
				safe_hands_on_exit = !safe_hands_on_exit
			if("low_power")
				var/list/steps = MECH_LOW_POWER_STEPS
				low_power_alarm = steps[(steps.Find(low_power_alarm) % length(steps)) + 1]
				low_power_warned = FALSE
			if("backup_takeover")
				cycle_backup_takeover()
			if("bumpsmash")
				bumpsmash = !bumpsmash
			if("auto_crawl")
				auto_crawl = !auto_crawl
			if("pivot_turn")
				pivot_turn_choice = !uses_pivot_turn()
			if("burst_mode")
				set_burst_weapons_full_auto(!burst_weapons_full_auto)
				balloon_alert(user, "guns: [burst_weapons_full_auto ? "full auto" : "bursts"]")
			if("leg_lock")
				set_legs_locked(!legs_locked, user)
			if("spotlight")
				open_spotlight_menu(user)
				return
			if("rename")
				rename_exosuit(user)
			if("defaults")
				reset_settings()
				balloon_alert(user, "settings reset")
		playsound(src, 'sound/machines/click.ogg', 30, TRUE)

/// Hotkey list: pick an action, then press its key. Returns TRUE if it's now waiting for a key.
/obj/vehicle/sealed/mecha/modular/proc/open_hotkey_menu(mob/living/user)
	var/list/choices = list()
	for(var/action in GLOB.modular_mech_hotkey_actions)
		var/key = get_hotkey(action)
		choices["[GLOB.modular_mech_hotkey_actions[action]]: [key || "-"]"] = action
	choices["clear all"] = "clear_all"
	var/picked = modular_mech_pick(user, src, choices)
	if(!picked || !(user in occupants))
		return FALSE
	if(picked == "clear_all")
		hotkeys = list()
		balloon_alert(user, "hotkeys cleared")
		return FALSE
	start_hotkey_capture(user, picked)
	return TRUE

/// Sets whether guns fire full auto or in bursts, and switches the mounted ones over.
/obj/vehicle/sealed/mecha/modular/proc/set_burst_weapons_full_auto(full_auto)
	burst_weapons_full_auto = full_auto
	for(var/obj/item/mecha_parts/mecha_equipment/weapon/gun in flat_equipment)
		gun.set_full_auto(full_auto)

/// Moves to the next backup takeover step, wrapping round.
/obj/vehicle/sealed/mecha/modular/proc/cycle_backup_takeover()
	var/list/steps = MECH_BACKUP_TAKEOVER_STEPS
	set_backup_takeover(steps[(steps.Find(backup_takeover) % length(steps)) + 1])

/obj/vehicle/sealed/mecha/modular/proc/set_backup_takeover(percent)
	backup_takeover = percent
	stay_on_main_cell = FALSE
	update_backup_power()

/// Puts every setting back as it was when the exosuit was built.
/obj/vehicle/sealed/mecha/modular/proc/reset_settings()
	melee_arm_mode = initial(melee_arm_mode)
	hotkeys = list()
	auto_reload = initial(auto_reload)
	auto_close_hatch = initial(auto_close_hatch)
	safe_hands_on_exit = initial(safe_hands_on_exit)
	auto_crawl = initial(auto_crawl)
	pivot_turn_choice = null
	set_legs_locked(FALSE)
	low_power_alarm = initial(low_power_alarm)
	low_power_warned = FALSE
	set_backup_takeover(initial(backup_takeover))
	bumpsmash = initial(bumpsmash)
	set_burst_weapons_full_auto(initial(burst_weapons_full_auto))
	reset_spotlight_settings()

#undef MECH_LOW_POWER_STEPS
#undef MECH_BACKUP_TAKEOVER_STEPS
#undef MECH_AUTO_RELOAD_DELAY
#undef MECH_AUTO_HATCH_DELAY
#undef MECH_SPOTLIGHT_BRIGHTNESS_STEPS
#undef MECH_SPOTLIGHT_HUE_STEP
#undef MECH_SPOTLIGHT_BASE_RANGE
#undef MECH_SPOTLIGHT_EXTRA_DRAIN
