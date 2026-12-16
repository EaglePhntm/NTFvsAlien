/*
 * A proper day for SSdaylight.
 *
 * - The round starts in the early morning, in the dark (round_start_time_of_day, 04:00 by default).
 * - The light follows a list of keyframes through the day: early morning, dawn, morning, afternoon,
 *   late afternoon, twilight and night, with in-between steps (sunrise glow, golden hour, sunset,
 *   blue hour) so the colour moves the way a real sky does instead of sliding straight from one
 *   phase to the next.
 * - The light is re-aimed every few seconds and animated in between, so it changes smoothly rather
 *   than jumping every few minutes.
 * - The clock is its own: it can be set, paused and sped up or slowed down without jumps.
 * - Players on the ground get a line in chat when the time of day changes, and everyone sees the
 *   colony time in the Status tab.
 *
 * Admins: Admin > Fun > "Time of Day" does all of it from one menu.
 *
 * This file only overrides procs of NTF's SSdaylight (ssdaylight.dm), which is left as it is.
 */

/// One point of the day's light. Between two keyframes the light blends from one to the other.
/datum/daylight_keyframe
	/// Time of day, deciseconds after midnight.
	var/time = 0
	/// The phase this keyframe starts, or null if it's an in-between step of the phase before it.
	var/phase
	var/color = "#ffffff"
	/// 0 (black) to 1 (full daylight).
	var/intensity = 1
	/// Said to players on the ground when this phase starts. Only for keyframes that start a phase.
	var/message

/datum/daylight_keyframe/New(hours, phase, color, intensity, message)
	time = hours HOURS
	src.phase = phase
	src.color = color
	src.intensity = intensity
	src.message = message

/datum/controller/subsystem/daylight
	/// How many real minutes a whole 24-hour day takes. Change it in-round with the Time of Day menu.
	daylight_cycle = 120
	/// The time of day the round starts at.
	var/round_start_time_of_day = 4 HOURS
	/// The time of day at clock_anchor.
	var/clock_time = 4 HOURS
	/// world.time when clock_time was last set.
	var/clock_anchor = 0
	/// TRUE once the round has started and the clock is running.
	var/clock_started = FALSE
	/// Set by an admin: time stands still.
	var/clock_paused = FALSE
	/// /datum/daylight_keyframe, sorted by time.
	var/list/light_keyframes
	/// How often the light is re-aimed. It's animated smoothly in between.
	var/light_update_interval = 5 SECONDS
	/// world.time the light is re-aimed next.
	var/next_light_update = 0
	/// The phase players were last told about.
	var/last_announced_phase
	/// Whether outdoor turfs were last set lit (TRUE) or unlit. Saves redoing every turf on every light step.
	var/areas_lit_state

/datum/controller/subsystem/daylight/Initialize()
	build_keyframes()
	clock_time = round_start_time_of_day
	clock_anchor = world.time
	. = ..()
	last_announced_phase = phase_at(time_of_day())
	RegisterSignal(SSdcs, COMSIG_GLOB_MOB_GET_STATUS_TAB_ITEMS, PROC_REF(add_status_tab_time))

/// The day's light. Change the colours, brightness and times here.
/datum/controller/subsystem/daylight/proc/build_keyframes()
	light_keyframes = list(
		new /datum/daylight_keyframe(0, null, "#0c1530", 0.06),
		new /datum/daylight_keyframe(4, "Early Morning", "#121c38", 0.07),
		new /datum/daylight_keyframe(5, null, "#2a2c4e", 0.14),
		new /datum/daylight_keyframe(5.75, "Dawn", "#6b4a6e", 0.28, "The sky to the east starts to pale. Dawn is coming."),
		new /datum/daylight_keyframe(6.25, null, "#e0866a", 0.5),
		new /datum/daylight_keyframe(6.75, "Morning", "#ffc98f", 0.72, "The sun rises over the colony."),
		new /datum/daylight_keyframe(8.5, null, "#fff0dc", 0.95),
		new /datum/daylight_keyframe(11, null, "#ffffff", 1),
		new /datum/daylight_keyframe(12, "Afternoon", "#ffffff", 1, "The sun is high overhead."),
		new /datum/daylight_keyframe(15, null, "#fff6e6", 0.98),
		new /datum/daylight_keyframe(16, "Late Afternoon", "#ffe7c2", 0.93, "The shadows lengthen as the afternoon wears on."),
		new /datum/daylight_keyframe(17.75, null, "#ffc27a", 0.75),
		new /datum/daylight_keyframe(18.5, null, "#ff8f5a", 0.52),
		new /datum/daylight_keyframe(19, "Twilight", "#b0607a", 0.34, "The sun sinks below the horizon. Twilight settles over the colony."),
		new /datum/daylight_keyframe(19.67, null, "#4a4278", 0.18),
		new /datum/daylight_keyframe(20.5, "Night", "#18224a", 0.09, "Night falls. It's dark out there."),
		new /datum/daylight_keyframe(23, null, "#0c1530", 0.06),
	)
	// SSdaylight's own phase list, rebuilt from the keyframes, so current_phase and next_phase still work.
	daylight_phases = list()
	for(var/datum/daylight_keyframe/keyframe AS in light_keyframes)
		if(!keyframe.phase)
			continue
		var/datum/daylight_phase/phase = new
		phase.name = keyframe.phase
		phase.color = keyframe.color
		phase.start_time = keyframe.time
		phase.target_intensity = keyframe.intensity
		daylight_phases += phase

// ---- The clock ----

/// The time of day, deciseconds after midnight.
/datum/controller/subsystem/daylight/proc/time_of_day()
	if(!clock_started || clock_paused)
		return clock_time
	return MODULUS(clock_time + (world.time - clock_anchor) * (1440 / daylight_cycle), 24 HOURS)

/// Starts the clock at round start.
/datum/controller/subsystem/daylight/proc/start_clock()
	clock_started = TRUE
	clock_anchor = world.time

/// Sets the time of day. The light follows over `transition` and no phase message is sent.
/datum/controller/subsystem/daylight/proc/set_time_of_day(new_time, transition = 5 SECONDS)
	clock_time = MODULUS(new_time, 24 HOURS)
	clock_anchor = world.time
	last_announced_phase = phase_at(clock_time)
	refresh_light(transition)

/datum/controller/subsystem/daylight/proc/set_clock_paused(paused)
	if(paused == clock_paused)
		return
	clock_time = time_of_day()
	clock_anchor = world.time
	clock_paused = paused

/// Changes how many real minutes a day takes, without moving the clock.
/datum/controller/subsystem/daylight/proc/set_day_length(minutes)
	minutes = max(minutes, 1)
	clock_time = time_of_day()
	clock_anchor = world.time
	daylight_cycle = minutes
	SSticker.station_time_rate_multiplier = 1440 / daylight_cycle

/// "05:42"
/datum/controller/subsystem/daylight/proc/time_text(time = time_of_day())
	var/minutes = round(MODULUS(time, 24 HOURS) / (1 MINUTES))
	return "[add_leading(num2text(round(minutes / 60)), 2, "0")]:[add_leading(num2text(minutes % 60), 2, "0")]"

/// Reads "HH:MM" (or "HH") into deciseconds after midnight, or null if it isn't a time.
/datum/controller/subsystem/daylight/proc/parse_time_text(text)
	var/list/parts = splittext(trim(text), ":")
	if(!length(parts) || length(parts) > 2)
		return null
	var/hours = text2num(parts[1])
	var/minutes = length(parts) == 2 ? text2num(parts[2]) : 0
	if(isnull(hours) || isnull(minutes) || hours < 0 || hours > 24 || minutes < 0 || minutes >= 60)
		return null
	return MODULUS(hours HOURS + minutes MINUTES, 24 HOURS)

// ---- The light ----

/// The keyframe at or before `time` (the last one of the day if `time` is before the first).
/datum/controller/subsystem/daylight/proc/keyframe_index_at(time)
	. = length(light_keyframes)
	for(var/i in 1 to length(light_keyframes))
		var/datum/daylight_keyframe/keyframe = light_keyframes[i]
		if(keyframe.time > time)
			break
		. = i

/// The light at a time of day: list("color", "intensity"), before weather.
/datum/controller/subsystem/daylight/proc/light_at(time)
	var/index = keyframe_index_at(time)
	var/datum/daylight_keyframe/start_key = light_keyframes[index]
	var/datum/daylight_keyframe/end_key = light_keyframes[index % length(light_keyframes) + 1]
	var/span = end_key.time - start_key.time
	if(span <= 0)
		span += 24 HOURS
	var/elapsed = time - start_key.time
	if(elapsed < 0)
		elapsed += 24 HOURS
	var/mix = clamp(elapsed / span, 0, 1)
	return list("color" = color_interpolate(start_key.color, end_key.color, mix), "intensity" = clamp(LERP(start_key.intensity, end_key.intensity, mix), 0, 1))

/// The name of the phase at a time of day.
/datum/controller/subsystem/daylight/proc/phase_at(time)
	var/index = keyframe_index_at(time)
	for(var/step in 0 to length(light_keyframes) - 1)
		var/datum/daylight_keyframe/keyframe = light_keyframes[MODULUS(index - 1 - step, length(light_keyframes)) + 1]
		if(keyframe.phase)
			return keyframe.phase

/datum/controller/subsystem/daylight/proc/phase_keyframe(phase_name)
	for(var/datum/daylight_keyframe/keyframe AS in light_keyframes)
		if(keyframe.phase == phase_name)
			return keyframe

/// Aims the light at what it should be right now, over `transition`.
/datum/controller/subsystem/daylight/proc/refresh_light(transition = light_update_interval)
	if(manual_time >= 0 || cycle_locked)
		return
	var/list/state = get_phase_light_state()
	set_target(state["intensity"], state["color"], transition)
	next_light_update = world.time + transition

// ---- SSdaylight's own procs, now driven by the clock above ----

/datum/controller/subsystem/daylight/get_cycle_progress()
	return time_of_day() / (24 HOURS)

/datum/controller/subsystem/daylight/resolve_phase()
	var/current_name = phase_at(time_of_day())
	for(var/i in 1 to length(daylight_phases))
		var/datum/daylight_phase/phase = daylight_phases[i]
		if(phase.name == current_name)
			current_phase = phase
			next_phase = daylight_phases[i % length(daylight_phases) + 1]
			return

/datum/controller/subsystem/daylight/get_phase_progress()
	resolve_phase()
	if(!current_phase || !next_phase)
		return 0
	var/duration = next_phase.start_time - current_phase.start_time
	if(duration <= 0)
		duration += 24 HOURS
	var/elapsed = time_of_day() - current_phase.start_time
	if(elapsed < 0)
		elapsed += 24 HOURS
	return clamp(elapsed / duration, 0, 1)

/datum/controller/subsystem/daylight/get_phase_light_state()
	resolve_phase()
	return light_at(time_of_day())

/datum/controller/subsystem/daylight/get_manual_light_color(value)
	return color_interpolate("#18224a", "#ffffff", clamp(value, 0, 1))

/// A long transition (weather, admin, flash) isn't cut short by the next regular light step.
/datum/controller/subsystem/daylight/set_target(intensity, color, transition_time)
	. = ..()
	if(transition_time > light_update_interval)
		next_light_update = max(next_light_update, world.time + transition_time)

/// Setting every outdoor turf only matters when the light goes from on to off or back, not on every step.
/datum/controller/subsystem/daylight/update_all_areas()
	var/lit = current_intensity > 0
	if(lit == areas_lit_state)
		return
	areas_lit_state = lit
	return ..()

/datum/controller/subsystem/daylight/fire(resumed)
	if(!clock_started)
		start_clock()
	// Step the bookkept light toward its target. The light on screen is animated separately (update_wash).
	if(transition_steps > 0)
		var/fraction = 1 - (transition_steps - 1) / TRANSITION_STEPS
		update_current(LERP(start_intensity, target_intensity, fraction), color_interpolate(start_color, target_color, fraction))
		transition_steps--
	check_phase_change()
	// A flash, or the old "Set Daylight Time" verb, holds the light.
	if(falshing || manual_time >= 0 || cycle_locked)
		return
	if(world.time < next_light_update)
		return
	// Weather eases its own dimming in and out (SScolony_weather), so every step here is a small one.
	var/list/state = get_phase_light_state()
	set_target(state["intensity"], state["color"], light_update_interval)
	next_light_update = world.time + light_update_interval

/// Tells players on the ground when the time of day moves into a new phase.
/datum/controller/subsystem/daylight/proc/check_phase_change()
	var/phase_name = phase_at(time_of_day())
	if(phase_name == last_announced_phase)
		return
	var/old_phase = last_announced_phase
	last_announced_phase = phase_name
	switch(phase_name)
		if("Morning")
			SEND_SIGNAL(src, COMSIG_DAYLIGHT_DAY_START)
		if("Night")
			SEND_SIGNAL(src, COMSIG_DAYLIGHT_NIGHT_START)
		if("Early Morning")
			SEND_SIGNAL(src, COMSIG_DAYLIGHT_NEW_DAY)
	log_game("Time of day: [phase_name] at [time_text()] (was [old_phase]).")
	var/datum/daylight_keyframe/keyframe = phase_keyframe(phase_name)
	if(!keyframe?.message)
		return
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	for(var/mob/listener AS in GLOB.player_list)
		var/turf/listener_turf = get_turf(listener)
		if(listener_turf && (listener_turf.z in ground_levels))
			to_chat(listener, span_notice(keyframe.message))

/datum/controller/subsystem/daylight/proc/add_status_tab_time(datum/source, mob/viewer, list/items)
	SIGNAL_HANDLER
	if(!initialized || !length(SSmapping.levels_by_trait(ZTRAIT_GROUND)))
		return
	items += "Colony time: [time_text()] ([phase_at(time_of_day())])"

// ---- Admin menu ----

ADMIN_VERB(daylight_time_of_day, R_ADMIN, "Time of Day", "Set the time of day, pause the clock, or change how long a day lasts", ADMIN_CATEGORY_FUN)
	var/datum/controller/subsystem/daylight/daylight = SSdaylight
	if(!daylight.initialized)
		to_chat(user, span_warning("The day/night cycle hasn't started yet."))
		return
	var/held = daylight.manual_time >= 0 || daylight.cycle_locked
	var/status = "It's [daylight.time_text()], [daylight.phase_at(daylight.time_of_day())]. A day lasts [daylight.daylight_cycle] minutes. "
	status += daylight.clock_paused ? "The clock is paused." : "The clock is running."
	if(held)
		status += " The light is held by the old daylight verbs."
	var/list/options = list(
		"Jump to a time of day",
		"Set the exact time",
		daylight.clock_paused ? "Resume the clock" : "Pause the clock",
		"Change how long a day lasts",
	)
	if(held)
		options += "Hand the light back to the clock"
	var/choice = tgui_input_list(user, status, "Time of Day", options)
	if(!choice)
		return
	var/log_text
	switch(choice)
		if("Jump to a time of day")
			var/list/phases = list()
			for(var/datum/daylight_keyframe/keyframe AS in daylight.light_keyframes)
				if(keyframe.phase)
					phases["[keyframe.phase] ([daylight.time_text(keyframe.time)])"] = keyframe
			var/picked = tgui_input_list(user, "Jump to the start of which time of day?", "Time of Day", phases)
			if(!picked)
				return
			var/datum/daylight_keyframe/target = phases[picked]
			daylight.set_time_of_day(target.time)
			log_text = "set the time of day to [picked]"
		if("Set the exact time")
			var/typed = tgui_input_text(user, "Time of day, 24-hour clock (HH:MM). Dawn is 05:45, night 20:30.", "Time of Day", daylight.time_text(), 5)
			if(isnull(typed))
				return
			var/new_time = daylight.parse_time_text(typed)
			if(isnull(new_time))
				to_chat(user, span_warning("\"[typed]\" isn't a time. Use HH:MM, like 06:30."))
				return
			daylight.set_time_of_day(new_time)
			log_text = "set the time of day to [daylight.time_text(new_time)]"
		if("Pause the clock")
			daylight.set_clock_paused(TRUE)
			log_text = "paused the day/night clock at [daylight.time_text()]"
		if("Resume the clock")
			daylight.set_clock_paused(FALSE)
			log_text = "resumed the day/night clock at [daylight.time_text()]"
		if("Change how long a day lasts")
			var/minutes = tgui_input_number(user, "How many real minutes should a whole 24-hour day take? (Now [daylight.daylight_cycle].)", "Time of Day", daylight.daylight_cycle, 1440, 5)
			if(!minutes)
				return
			daylight.set_day_length(minutes)
			log_text = "set the length of a day to [minutes] minutes"
		if("Hand the light back to the clock")
			daylight.manual_time = -1
			daylight.time_locked = FALSE
			daylight.cycle_locked = FALSE
			daylight.refresh_light(5 SECONDS)
			log_text = "handed the daylight back to the clock"
	message_admins("[key_name_admin(user)] [log_text].")
	log_admin("[key_name(user)] [log_text].")

// ---- Unit test ----
// Only compiled into unit test builds. NTF's runner runs one focused test: build with
// -DDAYLIGHT_CYCLE_TEST_FOCUS to run this one.
#if defined(UNIT_TESTS)

#ifndef TEST_ASSERT
#define TEST_ASSERT(assertion, reason) if (!(assertion)) { return Fail("Assertion failed: [reason || "No reason"]", __FILE__, __LINE__) }
#endif

/datum/unit_test/daylight_cycle
#ifdef DAYLIGHT_CYCLE_TEST_FOCUS
	focus = TRUE
#endif

/datum/unit_test/daylight_cycle/Run()
	var/datum/controller/subsystem/daylight/daylight = SSdaylight
	var/old_time = daylight.time_of_day()
	var/old_paused = daylight.clock_paused
	var/old_length = daylight.daylight_cycle

	// Keyframes are in order and inside one day.
	var/last_time = -1
	for(var/datum/daylight_keyframe/keyframe AS in daylight.light_keyframes)
		TEST_ASSERT(keyframe.time > last_time && keyframe.time < 24 HOURS, "keyframe at [keyframe.time] is out of order")
		last_time = keyframe.time

	// The phases come in the right order through the day.
	var/list/expected = list("Early Morning", "Dawn", "Morning", "Afternoon", "Late Afternoon", "Twilight", "Night")
	var/list/seen = list()
	for(var/minute in 240 to 1439 step 5)
		var/name = daylight.phase_at(minute MINUTES)
		if(!length(seen) || seen[length(seen)] != name)
			seen += name
	TEST_ASSERT(seen.Join(",") == expected.Join(","), "phases ran [seen.Join(", ")]")
	TEST_ASSERT(daylight.phase_at(2 HOURS) == "Night", "02:00 is [daylight.phase_at(2 HOURS)], not Night")

	// Dark at round start, bright in the afternoon, and no jumps anywhere in the day, midnight included.
	TEST_ASSERT(daylight.light_at(daylight.round_start_time_of_day)["intensity"] < 0.15, "round start isn't dark")
	TEST_ASSERT(daylight.light_at(13 HOURS)["intensity"] >= 0.95, "the afternoon isn't bright")
	var/previous = daylight.light_at(0)["intensity"]
	for(var/minute in 1 to 1440)
		var/now = daylight.light_at(MODULUS(minute MINUTES, 24 HOURS))["intensity"]
		TEST_ASSERT(abs(now - previous) < 0.02, "the light jumps from [previous] to [now] at minute [minute]")
		previous = now

	// The clock: setting, parsing, pausing and changing the day length don't move the time.
	daylight.set_time_of_day(7 HOURS + 30 MINUTES)
	TEST_ASSERT(daylight.time_text() == "07:30", "set 07:30 but the clock reads [daylight.time_text()]")
	TEST_ASSERT(daylight.parse_time_text("18:45") == 18 HOURS + 45 MINUTES, "couldn't read 18:45")
	TEST_ASSERT(isnull(daylight.parse_time_text("25:00")) && isnull(daylight.parse_time_text("dawn")), "read a bad time")
	daylight.set_clock_paused(TRUE)
	daylight.clock_anchor -= 10 MINUTES
	TEST_ASSERT(daylight.time_text() == "07:30", "the paused clock moved to [daylight.time_text()]")
	daylight.set_clock_paused(FALSE)
	daylight.set_day_length(30)
	TEST_ASSERT(daylight.time_text() == "07:30", "changing the day length moved the clock to [daylight.time_text()]")
	TEST_ASSERT(daylight.get_phase_light_state()["intensity"] > 0.5, "07:30 isn't light")

	daylight.set_day_length(old_length)
	daylight.set_time_of_day(old_time)
	daylight.set_clock_paused(old_paused)

#endif
