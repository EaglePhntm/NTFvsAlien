/*
 * Deposit drills.
 *
 * Drag one (or carry it with a powerloader or a mech's clamp) to the coordinates a survey printed,
 * then use it to scan. The basic model has to be wrenched down first and only gives a rough bearing;
 * better models bolt themselves down and give an exact offset. Scan on the deposit's tile and the
 * drill locks on, bolts down and starts drilling: the ground shakes nearby (and very slightly further
 * out for a large deposit), and for a large deposit everyone, xenomorphs included, hears roughly where.
 * When it finishes it drops a crate of assayed ore (and maybe an artifact), plus a points disk for a
 * large deposit, and the site is left as a spent borehole.
 *
 * Drilling progress is kept on the deposit: if a drill is wrenched loose, wrecked or replaced, the
 * next drill on the site carries on where it stopped.
 */

GLOBAL_LIST_EMPTY(deposit_drills)

/obj/machinery/deposit_drill
	name = "\improper DR-1 \"Mole\" deposit drill"
	desc = "A battered, low-grade deposit drill on skids. It has to be wrenched down by hand before it can scan, and its sensors only give a rough bearing."
	icon = 'icons/obj/mining_drill.dmi'
	icon_state = "mining_drill_"
	density = TRUE
	anchored = FALSE
	layer = ABOVE_MOB_LAYER
	coverage = 30
	use_power = NO_POWER_USE
	wrenchable = FALSE
	max_integrity = 400
	integrity_failure = 120
	soft_armor = list(MELEE = 30, BULLET = 50, LASER = 50, ENERGY = 50, BOMB = 30, BIO = 100, FIRE = 50, ACID = 30)
	resistance_flags = XENO_DAMAGEABLE|DROPSHIP_IMMUNE
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	allow_pass_flags = PASS_AIR
	/// Suffix of this model's icon states in mining_drill.dmi
	var/skin = ""
	/// Bolts itself down to scan and drill, and unbolts when done
	var/auto_anchor = FALSE
	/// Gives an exact offset to the deposit rather than a rough bearing
	var/precise_scan = FALSE
	/// How long a scan takes
	var/scan_time = 6 SECONDS
	/// How far a scan reaches, in tiles
	var/scan_range = 10
	/// How long it takes to drill out a large deposit
	var/drill_time_major = 6 MINUTES
	/// How long it takes to drill out an ore vein
	var/drill_time_vein = 2 MINUTES
	/// Multiplier on the ore a deposit yields
	var/yield_multiplier = 1
	/// Percent chance to turn up an artifact on a large deposit (a third of that on a vein)
	var/artifact_chance = 3
	/// DRILL_STATE_*
	var/drill_state = DRILL_STATE_IDLE
	/// The deposit being drilled
	var/obj/effect/geo_deposit/target_deposit
	/// world.time of the last process() tick
	var/last_tick = 0
	/// world.time of the next screen shake
	var/next_shake = 0
	/// What the last scan found, as told to the scanner
	var/last_scan_report

/obj/machinery/deposit_drill/Initialize(mapload)
	. = ..()
	GLOB.deposit_drills += src
	update_icon()

/obj/machinery/deposit_drill/Destroy()
	stop_drilling(silent = TRUE)
	GLOB.deposit_drills -= src
	return ..()

// It runs on its own engine: no area power needed.
/obj/machinery/deposit_drill/power_change()
	machine_stat &= ~NOPOWER

/obj/machinery/deposit_drill/is_operational()
	return !(machine_stat & (BROKEN|DISABLED))

/obj/machinery/deposit_drill/update_icon_state()
	. = ..()
	if(machine_stat & BROKEN)
		icon_state = "mining_drill_error_[skin]"
	else if(drill_state == DRILL_STATE_DRILLING)
		icon_state = "mining_drill_active_[skin]"
	else if(anchored || drill_state == DRILL_STATE_SCANNING)
		icon_state = "mining_drill_braced_[skin]"
	else
		icon_state = "mining_drill_[skin]"

/obj/machinery/deposit_drill/update_icon()
	. = ..()
	if(drill_state == DRILL_STATE_DRILLING)
		set_light(4, 2, LIGHT_COLOR_ORANGE)
	else
		set_light(0)

/obj/machinery/deposit_drill/examine(mob/user)
	. = ..()
	if(machine_stat & BROKEN)
		. += span_warning("It's wrecked. Weld it back together to get it working.")
	else if(obj_integrity < max_integrity)
		. += span_warning("It's damaged. A welder would patch it up.")
	switch(drill_state)
		if(DRILL_STATE_DRILLING)
			if(target_deposit)
				. += span_notice("It's drilling site [target_deposit.site_id] for [faction || "nobody in particular"]: [round(target_deposit.drill_fraction * 100)]% done, about [DisplayTimeText(time_left(), 1)] left.")
			. += span_notice("Its bolts can be forced loose with a wrench, stopping the drill. The site keeps its progress.")
		if(DRILL_STATE_SCANNING)
			. += span_notice("It's scanning.")
		else
			if(auto_anchor)
				. += span_notice("Use it to scan for a deposit; it bolts itself down while it works.")
			else
				. += span_notice("Wrench it down, then use it to scan for a deposit. Unwrench it to move it again.")
	. += span_notice("Scan reach: [scan_range] tiles[precise_scan ? ", exact offsets" : ", rough bearing"]. Drilling time: [DisplayTimeText(drill_time_major)] for a large deposit, [DisplayTimeText(drill_time_vein)] for a vein. Yield: [round(yield_multiplier * 100)]%. Artifact chance: [artifact_chance]%.")

/obj/machinery/deposit_drill/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!ishuman(user))
		return
	if(machine_stat & BROKEN)
		balloon_alert(user, "wrecked")
		to_chat(user, span_warning("[src] is wrecked. Weld it back together before it can scan or drill."))
		return TRUE
	switch(drill_state)
		if(DRILL_STATE_DRILLING)
			to_chat(user, span_notice("[src] is drilling site [target_deposit?.site_id]: [round(target_deposit?.drill_fraction * 100)]% done, about [DisplayTimeText(time_left(), 1)] left."))
			return TRUE
		if(DRILL_STATE_SCANNING)
			balloon_alert(user, "already scanning")
			return TRUE
	try_scan(user)
	return TRUE

/obj/machinery/deposit_drill/interact(mob/user)
	return FALSE // all handled in attack_hand

/obj/machinery/deposit_drill/proc/try_scan(mob/living/user)
	if(!isturf(loc))
		return
	var/bolted_for_scan = FALSE
	if(!anchored)
		if(!auto_anchor)
			to_chat(user, span_warning("[src] has to be wrenched down before it can scan."))
			balloon_alert(user, "wrench it down first")
			return
		bolted_for_scan = TRUE
		setAnchored(TRUE)
		playsound(src, 'sound/machines/hydraulics_2.ogg', 40, TRUE)
		visible_message(span_notice("[src] drives its bolts into the ground."))
	drill_state = DRILL_STATE_SCANNING
	update_icon()
	playsound(src, 'sound/machines/twobeep.ogg', 30, FALSE)
	user.visible_message(span_notice("[user] starts a deposit scan on [src]."), span_notice("You start a deposit scan on [src]."))
	var/scanned = do_after(user, scan_time, NONE, src, BUSY_ICON_GENERIC)
	if(QDELETED(src))
		return
	drill_state = DRILL_STATE_IDLE
	if(!scanned || (machine_stat & BROKEN))
		if(bolted_for_scan)
			release_bolts()
		update_icon()
		return

	var/obj/effect/geo_deposit/nearest
	var/nearest_dist = INFINITY
	for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
		if(deposit.z != z)
			continue
		var/dist = get_dist(src, deposit)
		if(dist <= scan_range && dist < nearest_dist)
			nearest = deposit
			nearest_dist = dist

	if(!nearest)
		playsound(src, 'sound/machines/buzz-two.ogg', 25, FALSE)
		report_scan(user, "No deposit signal within [scan_range] meters.")
	else if(nearest.drill && nearest.drill != src)
		playsound(src, 'sound/machines/buzz-two.ogg', 25, FALSE)
		report_scan(user, "Signal is masked: another drill is already working site [nearest.site_id].")
	else if(nearest_dist == 0)
		lock_on(nearest, user)
		return
	else
		playsound(src, 'sound/machines/ping.ogg', 25, FALSE)
		report_scan(user, "[nearest.deposit_type == DEPOSIT_MAJOR ? "Strong" : "Faint"] deposit signal: [bearing_text(nearest)].")
	if(bolted_for_scan)
		release_bolts()
	update_icon()

/// Tells the scanner what the scan found (in chat, so it can be read back) and says it aloud for anyone nearby.
/obj/machinery/deposit_drill/proc/report_scan(mob/user, report)
	last_scan_report = report
	say(report)
	if(user)
		to_chat(user, span_notice("[icon2html(src, user)] [src]: [report]"))
		balloon_alert(user, "scan done")

/// Where the deposit is from here, as this model's sensors tell it.
/obj/machinery/deposit_drill/proc/bearing_text(obj/effect/geo_deposit/deposit)
	var/dx = deposit.x - x
	var/dy = deposit.y - y
	if(!precise_scan)
		return "about [get_dist(src, deposit)] meter\s to the [lowertext(dir2text(get_dir(src, deposit)))]"
	var/list/parts = list()
	if(dx)
		parts += "[abs(dx)] meter\s [dx > 0 ? "east" : "west"]"
	if(dy)
		parts += "[abs(dy)] meter\s [dy > 0 ? "north" : "south"]"
	return jointext(parts, ", ")

/obj/machinery/deposit_drill/proc/release_bolts()
	if(!auto_anchor || !anchored)
		return
	setAnchored(FALSE)
	playsound(src, 'sound/machines/hydraulics_1.ogg', 40, TRUE)

/obj/machinery/deposit_drill/proc/lock_on(obj/effect/geo_deposit/deposit, mob/living/user)
	target_deposit = deposit
	deposit.drill = src
	faction = user?.faction
	setAnchored(TRUE)
	drill_state = DRILL_STATE_DRILLING
	last_tick = world.time
	next_shake = world.time
	start_processing()
	update_icon()
	playsound(src, 'sound/machines/hydraulics_2.ogg', 50, TRUE)
	playsound(src, 'sound/effects/drill.ogg', 60, TRUE)
	visible_message(span_warning("[src] locks onto site [deposit.site_id], clamps itself to the ground and roars to life!"))
	report_scan(user, "Deposit locked. Drilling site [deposit.site_id]. Estimated time: [DisplayTimeText(time_left(), 1)].")
	log_game("[key_name(user)] started drilling [deposit.deposit_type] deposit [deposit.site_id] for [faction] at [AREACOORD(src)]")
	try_announce_start()

/// Tells everyone that a large deposit is being drilled, unless they already know or were told moments ago.
/obj/machinery/deposit_drill/proc/try_announce_start()
	if(target_deposit?.deposit_type != DEPOSIT_MAJOR || target_deposit.announced_drilling)
		return
	if(!COOLDOWN_FINISHED(target_deposit, announce_cooldown))
		return // process() tries again
	COOLDOWN_START(target_deposit, announce_cooldown, DEPOSIT_DRILL_ANNOUNCE_COOLDOWN)
	target_deposit.announced_drilling = TRUE
	announce_drilling(TRUE)

/// Tells everyone that drilling was cut short, if they'd been told that it started.
/obj/machinery/deposit_drill/proc/try_announce_interrupted()
	if(QDELETED(target_deposit) || !target_deposit.announced_drilling)
		return
	target_deposit.announced_drilling = FALSE
	var/area/drill_area = get_area(src)
	var/where = "\the [drill_area?.name || "colony"]"
	minor_announce("The deep drilling around [where] was cut short. The deposit is still in the ground.", title = "Survey Division")
	for(var/hivenumber in GLOB.hive_datums)
		GLOB.hive_datums[hivenumber].xeno_message("The trembling around [where] was cut short. The talls have not dug anything up.", size = 3)

/// Time left on the current deposit at this drill's speed.
/obj/machinery/deposit_drill/proc/time_left()
	if(!target_deposit)
		return 0
	return max(0, (1 - target_deposit.drill_fraction) * drill_time_for(target_deposit))

/obj/machinery/deposit_drill/proc/drill_time_for(obj/effect/geo_deposit/deposit)
	return deposit.deposit_type == DEPOSIT_MAJOR ? drill_time_major : drill_time_vein

/// Tells every faction and hive roughly where a large deposit is being drilled.
/obj/machinery/deposit_drill/proc/announce_drilling(starting)
	var/rough_x = round(x + rand(-6, 6), 10)
	var/rough_y = round(y + rand(-6, 6), 10)
	var/area/drill_area = get_area(src)
	var/where = "somewhere around \the [drill_area?.name || "colony"] (near LONGITUDE [rough_x], LATITUDE [rough_y])"
	if(starting)
		minor_announce("Seismic sensors report heavy deep drilling [where]. A large mineral deposit will be brought up in about [DisplayTimeText(time_left(), 1)].", title = "Survey Division")
		for(var/hivenumber in GLOB.hive_datums)
			GLOB.hive_datums[hivenumber].xeno_message("The ground trembles. The talls are boring deep into the earth [where]. Whatever they dig up could be ours.", size = 3)
	else
		minor_announce("The deep drilling [where] has stopped. A large mineral deposit has been brought to the surface.", title = "Survey Division")
		for(var/hivenumber in GLOB.hive_datums)
			GLOB.hive_datums[hivenumber].xeno_message("The trembling [where] has stopped. The talls have dug something up.", size = 3)

/obj/machinery/deposit_drill/process()
	if(drill_state != DRILL_STATE_DRILLING)
		stop_processing()
		return
	if(QDELETED(target_deposit) || get_turf(target_deposit) != get_turf(src) || (machine_stat & BROKEN))
		stop_drilling()
		return
	var/elapsed = world.time - last_tick
	last_tick = world.time
	target_deposit.drill_fraction += elapsed / drill_time_for(target_deposit)
	try_announce_start()
	if(world.time >= next_shake)
		next_shake = world.time + DEPOSIT_DRILL_SHAKE_INTERVAL
		shake_surroundings()
	if(target_deposit.drill_fraction >= 1)
		finish_drilling()

/// Rattles the screens of people nearby, and very slightly further out for a large deposit.
/obj/machinery/deposit_drill/proc/shake_surroundings()
	var/major = target_deposit?.deposit_type == DEPOSIT_MAJOR
	var/far_range = major ? DEPOSIT_DRILL_SHAKE_FAR : DEPOSIT_DRILL_SHAKE_NEAR
	playsound(src, 'sound/effects/drill.ogg', major ? 50 : 35, TRUE)
	if(major && prob(30))
		playsound(src, pick('sound/effects/rocksfalling1.ogg', 'sound/effects/rocksfalling2.ogg'), 40, TRUE, 10)
	for(var/mob/listener AS in GLOB.player_list)
		if(listener.z != z || !listener.client)
			continue
		var/dist = get_dist(listener, src)
		if(dist <= DEPOSIT_DRILL_SHAKE_NEAR)
			shake_camera(listener, 3, major ? 0.25 : 0.12)
		else if(dist <= far_range)
			shake_camera(listener, 2, 0.05)

/obj/machinery/deposit_drill/proc/finish_drilling()
	var/obj/effect/geo_deposit/deposit = target_deposit
	var/was_major = deposit.deposit_type == DEPOSIT_MAJOR
	var/site = deposit.site_id
	target_deposit = null
	deposit.drill = null
	drill_state = DRILL_STATE_IDLE
	stop_processing()
	var/list/haul = deposit.extract(src, faction)
	playsound(src, 'sound/machines/ding.ogg', 40, FALSE)
	playsound(src, 'sound/machines/hydraulics_1.ogg', 40, TRUE)
	visible_message(span_notice("[src] winds down and hauls up its load from site [site]."))
	say("Drilling complete. Ore haul ready[haul[2] ? ", survey disk printed" : ""][haul[3] ? ". Unidentified artifact recovered" : ""].")
	log_game("Deposit drill finished [site] for [faction] at [AREACOORD(src)]")
	if(was_major)
		announce_drilling(FALSE)
	release_bolts()
	update_icon()

/// Stops drilling, leaving the deposit's progress where it is.
/obj/machinery/deposit_drill/proc/stop_drilling(silent = FALSE)
	if(drill_state != DRILL_STATE_DRILLING)
		return
	if(target_deposit?.drill == src)
		target_deposit.drill = null
	try_announce_interrupted()
	target_deposit = null
	drill_state = DRILL_STATE_IDLE
	stop_processing()
	if(QDELETED(src))
		return
	if(!silent)
		playsound(src, 'sound/machines/buzz-two.ogg', 30, FALSE)
		visible_message(span_warning("[src] grinds to a halt."))
	update_icon()

/obj/machinery/deposit_drill/wrench_act(mob/living/user, obj/item/I)
	if(!user.Adjacent(src) || !isturf(loc))
		return TRUE
	if(drill_state == DRILL_STATE_SCANNING)
		balloon_alert(user, "scanning")
		return TRUE
	if(drill_state == DRILL_STATE_DRILLING)
		user.visible_message(span_warning("[user] starts forcing [src]'s bolts loose!"), span_warning("You start forcing [src]'s bolts loose."))
		if(!I.use_tool(src, user, 10 SECONDS, volume = 50) || drill_state != DRILL_STATE_DRILLING)
			return TRUE
		stop_drilling()
		setAnchored(FALSE)
		update_icon()
		user.visible_message(span_warning("[user] forces [src] loose from the ground!"), span_warning("You force [src] loose from the ground."))
		log_combat(user, src, "stopped drilling")
		return TRUE
	user.visible_message(span_notice("[user] starts [anchored ? "unbolting" : "bolting down"] [src]."), span_notice("You start [anchored ? "unbolting" : "bolting down"] [src]."))
	if(!I.use_tool(src, user, 2 SECONDS, volume = 50) || drill_state != DRILL_STATE_IDLE)
		return TRUE
	setAnchored(!anchored)
	update_icon()
	balloon_alert_to_viewers("[anchored ? "bolted down" : "unbolted"]")
	return TRUE

/obj/machinery/deposit_drill/welder_act(mob/living/user, obj/item/I)
	if(obj_integrity >= max_integrity)
		balloon_alert(user, "not damaged")
		return TRUE
	var/obj/item/tool/weldingtool/welder = I
	if(!welder.isOn())
		return TRUE
	user.visible_message(span_notice("[user] starts welding [src]'s damage."), span_notice("You start welding [src]'s damage."))
	if(!I.use_tool(src, user, 8 SECONDS, 2, 25, null, BUSY_ICON_BUILD))
		return TRUE
	repair_damage(max_integrity * 0.5, user)
	if(obj_integrity > integrity_failure && (machine_stat & BROKEN))
		machine_stat &= ~BROKEN
	update_icon()
	user.visible_message(span_notice("[user] welds [src] back together."), span_notice("You weld [src] back together."))
	return TRUE

/obj/machinery/deposit_drill/obj_break(damage_flag)
	. = ..()
	machine_stat |= BROKEN
	stop_drilling()
	visible_message(span_danger("[src] shudders and sparks as its drive train breaks!"))
	update_icon()

/*
 * Better models: they bolt themselves down and read exact offsets.
 */

/obj/machinery/deposit_drill/advanced
	name = "\improper DR-4 \"Badger\" deposit drill"
	desc = "A modern deposit drill. It bolts itself down to scan and drill, reads exact offsets to a deposit, and drills quickly."
	skin = "high-efficiency drill"
	auto_anchor = TRUE
	precise_scan = TRUE
	scan_time = 3 SECONDS
	scan_range = 16
	drill_time_major = 4 MINUTES
	drill_time_vein = 75 SECONDS
	artifact_chance = 5

/obj/machinery/deposit_drill/heavy
	name = "\improper DR-6 \"Mammoth\" heavy deposit drill"
	desc = "An armoured, heavy-bore deposit drill. It bolts itself down, reads exact offsets and brings up a lot more ore than a standard drill."
	skin = "reinforced components"
	auto_anchor = TRUE
	precise_scan = TRUE
	scan_time = 4 SECONDS
	scan_range = 12
	drill_time_major = 5 MINUTES
	drill_time_vein = 90 SECONDS
	yield_multiplier = 1.6
	artifact_chance = 5
	max_integrity = 700
	integrity_failure = 200
	soft_armor = list(MELEE = 50, BULLET = 70, LASER = 70, ENERGY = 70, BOMB = 50, BIO = 100, FIRE = 70, ACID = 50)

/obj/machinery/deposit_drill/prospector
	name = "\improper DR-5 \"Magpie\" prospecting drill"
	desc = "A survey-grade core drill with a long-range sensor suite. It bolts itself down, reads exact offsets from far away, and takes careful cores that often turn up buried artifacts, at the cost of some ore."
	skin = "mining computer"
	auto_anchor = TRUE
	precise_scan = TRUE
	scan_time = 3 SECONDS
	scan_range = 20
	drill_time_major = 5 MINUTES
	drill_time_vein = 90 SECONDS
	yield_multiplier = 0.85
	artifact_chance = 25
