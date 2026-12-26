/*
 * Geological survey computers.
 *
 * Any human can start a survey: a deep one for a large deposit, or a shallow one for a few small ore
 * veins. A deep survey is announced to everyone, xenomorphs included, and marks the computer on the
 * minimap while it runs, as an active intel computer is. A shallow one is quiet. When it's done it
 * prints the coordinates, give or take a few tiles, and the survey arrays cool down before the next
 * one. Sites and past surveys stay on the screen; a faction only sees its own and its allies' sites.
 *
 * Damage works as on an intel computer: it's never destroyed, only disabled until someone welds it.
 * A survey stops if the computer is disabled or loses power, and falls back to half done, or to
 * nothing if it wasn't that far.
 *
 * No map needs one: requisitions sells a portable station (below). The fixed computer is there for
 * maps that want it.
 */

GLOBAL_LIST_EMPTY(geo_survey_computers)
/// Faction -> list(world.time its survey arrays are ready again, weakref to the station that used them)
GLOBAL_LIST_EMPTY(geo_array_cooldowns)
/// Whether this round's abandoned drills have been placed
GLOBAL_VAR_INIT(geo_drills_scattered, FALSE)

/obj/item/circuitboard/computer/geo_survey
	name = "circuit board (geological survey computer)"
	build_path = /obj/machinery/computer/geo_survey

/obj/machinery/computer/geo_survey
	name = "geological survey computer"
	desc = "A terminal wired into the colony's seismic survey arrays. It can sound out the ground for mineral deposits worth drilling."
	icon_state = "computer"
	screen_overlay = "miningcameras"
	broken_icon = "computer_broken"
	circuit = /obj/item/circuitboard/computer/geo_survey
	max_integrity = 500
	integrity_failure = 250
	interaction_flags = INTERACT_MACHINE_DEFAULT|INTERACT_POWERLOADER_PICKUP_ALLOWED
	resistance_flags = DROPSHIP_IMMUNE|XENO_DAMAGEABLE|PORTAL_IMMUNE|BANISH_IMMUNE|PLASMACUTTER_IMMUNE|CRUSHER_IMMUNE
	atom_flags = NODECONSTRUCT
	fragile = FALSE
	/// GEO_SURVEY_DEEP or GEO_SURVEY_SHALLOW while a survey runs, else null
	var/survey_type
	/// Deciseconds of survey done so far
	var/survey_progress = 0
	/// Deciseconds the current survey needs
	var/survey_needed = 0
	/// world.time of the last process() tick
	var/last_tick = 0
	/// Who started the current survey, for the log
	var/survey_starter
	/// Faction of whoever started the current survey
	var/survey_faction
	/// Survey type -> deciseconds kept from a survey that was cut short
	var/list/saved_progress = list()
	/// How far around itself this finds deposits. 0 is the whole ground level.
	var/survey_range = 0
	/// Whether this uses its faction's survey arrays, shared with the faction's other stations, rather than its own
	var/shared_arrays = FALSE
	/// world.time the arrays are ready again
	var/cooldown_until = 0
	/// Past surveys, newest last
	var/list/task_log = list()
	/// Set when the dropship is hijacked: no more surveys
	var/arrays_offline = FALSE
	/// The first computer in a round turns up this many abandoned basic drills
	var/scatter_drills = 3
	COOLDOWN_DECLARE(print_cooldown)
	COOLDOWN_DECLARE(announce_cooldown)

/obj/machinery/computer/geo_survey/Initialize(mapload)
	. = ..()
	GLOB.geo_survey_computers += src
	RegisterSignal(SSdcs, COMSIG_GLOB_DROPSHIP_HIJACKED, PROC_REF(on_hijack))
	if(mapload && scatter_drills)
		addtimer(CALLBACK(src, PROC_REF(scatter_mapped)), 10 SECONDS)

/obj/machinery/computer/geo_survey/Destroy(force)
	if(!force)
		set_disabled()
		return QDEL_HINT_LETMELIVE
	GLOB.geo_survey_computers -= src
	return ..()

/obj/machinery/computer/geo_survey/ex_act(severity)
	switch(severity)
		if(EXPLODE_DEVASTATE)
			set_disabled()
		if(EXPLODE_HEAVY)
			if(prob(50))
				set_disabled()
		if(EXPLODE_LIGHT)
			if(prob(25))
				set_disabled()
		if(EXPLODE_WEAK)
			if(prob(15))
				set_disabled()

/obj/machinery/computer/geo_survey/obj_break(damage_flag)
	obj_integrity = max_integrity
	. = ..()
	set_disabled()

/obj/machinery/computer/geo_survey/do_acid_melt()
	visible_message(span_xenodanger("[src] is disabled by the acid!"))
	playsound(src, SFX_ACID_HIT, 25)
	set_disabled()

// An EMP breaks computers for good, and this one can't be rebuilt. Disable it instead, so a welder fixes it.
/obj/machinery/computer/geo_survey/set_broken()
	set_disabled()

/// Scatters drills for a mapped computer, unless the map has its own.
/obj/machinery/computer/geo_survey/proc/scatter_mapped()
	if(!length(GLOB.deposit_drills))
		scatter_basic_drills()

/// Once a round: leaves a few abandoned basic drills within reach of the survey, and logs about where they are.
/obj/machinery/computer/geo_survey/proc/scatter_basic_drills()
	if(GLOB.geo_drills_scattered || !scatter_drills)
		return
	GLOB.geo_drills_scattered = TRUE
	var/z_level = survey_z()
	var/list/places = list()
	for(var/i in 1 to scatter_drills)
		for(var/attempt in 1 to 10)
			var/turf/spot = geo_find_deposit_turf(z_level, DEPOSIT_MAJOR, get_turf(src), survey_range)
			if(!spot)
				break
			if(player_near(spot)) // don't have one appear in front of someone
				continue
			new /obj/machinery/deposit_drill(spot)
			places += "LONGITUDE [spot.x], LATITUDE [spot.y]"
			break
	if(!length(places))
		return
	task_log += list(list(
		"time" = stationTimestamp("hh:mm"),
		"type" = "Equipment records",
		"by" = "the last survey crew",
		"result" = "Deposit drills left behind at [jointext(places, "; ")].",
	))
	say("Old crew records found: [length(places)] abandoned deposit drill\s nearby. See the survey log.")

/obj/machinery/computer/geo_survey/proc/player_near(turf/spot)
	for(var/mob/player AS in GLOB.player_list)
		if(player.z == spot.z && !isobserver(player) && get_dist(player, spot) <= 12)
			return TRUE
	return FALSE

/// The z level surveys look at: this one if it's a ground level, else the first ground level.
/obj/machinery/computer/geo_survey/proc/survey_z()
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(ground_levels) || (z in ground_levels))
		return z
	return ground_levels[1]

/obj/machinery/computer/geo_survey/proc/is_working()
	return !(machine_stat & (NOPOWER|BROKEN|DISABLED))

/obj/machinery/computer/geo_survey/proc/on_cooldown(faction)
	return cooldown_left(faction) > 0

/// Time until the arrays are ready. A faction's portable stations share one set of arrays, so buying more doesn't get more surveys.
/obj/machinery/computer/geo_survey/proc/cooldown_left(faction)
	var/ready_at = cooldown_until
	var/list/shared = shared_arrays && faction && GLOB.geo_array_cooldowns[faction]
	if(shared && shared[2] != WEAKREF(src))
		ready_at = max(ready_at, shared[1])
	return max(ready_at - world.time, 0)

/// Another station running a survey on this faction's arrays, if any.
/obj/machinery/computer/geo_survey/proc/other_running(faction)
	if(!shared_arrays || !faction)
		return null
	for(var/obj/machinery/computer/geo_survey/other AS in GLOB.geo_survey_computers)
		if(other != src && other.shared_arrays && other.survey_type && other.survey_faction == faction)
			return other
	return null

/// Why a survey can't start right now, or null if it can.
/obj/machinery/computer/geo_survey/proc/survey_blocker(faction)
	if(arrays_offline)
		return "The survey arrays are offline."
	if(!is_working())
		return "[src] isn't working."
	if(survey_type)
		return "A survey is already running."
	if(!isturf(loc))
		return "[src] has to be set down first."
	if(other_running(faction))
		return "Your survey arrays are busy with a survey from another station."
	if(on_cooldown(faction))
		return "The survey arrays are cooling down."
	return null

/obj/machinery/computer/geo_survey/proc/start_survey(new_type, mob/user)
	var/blocker = survey_blocker(user?.faction)
	if(blocker)
		to_chat(user, span_warning(blocker))
		return FALSE
	survey_type = new_type
	survey_progress = saved_progress[new_type] || 0
	saved_progress -= new_type
	survey_faction = user?.faction
	survey_needed = new_type == GEO_SURVEY_DEEP ? GEO_SURVEY_DEEP_TIME : GEO_SURVEY_SHALLOW_TIME
	survey_starter = user ? "[user.real_name || user.name] ([user.faction])" : "remote"
	last_tick = world.time
	start_processing()
	playsound(src, 'sound/machines/twobeep.ogg', 25, FALSE)
	visible_message(span_notice("[src] hums as the survey arrays spin up."))
	log_game("[key_name(user)] started a [new_type] geological survey at [AREACOORD(src)]")
	update_minimap_icon()
	if(survey_type == GEO_SURVEY_DEEP && COOLDOWN_FINISHED(src, announce_cooldown))
		COOLDOWN_START(src, announce_cooldown, GEO_SURVEY_ANNOUNCE_COOLDOWN)
		announce_survey()
	return TRUE

/// Marks the computer on everyone's minimap while a deep survey runs.
/obj/machinery/computer/geo_survey/proc/update_minimap_icon()
	SSminimaps.remove_marker(src)
	if(survey_type == GEO_SURVEY_DEEP)
		SSminimaps.add_marker(src, MINIMAP_FLAG_ALL, image('ntf_modular/icons/UI_icons/map_blips_survey.dmi', null, "survey_on", MINIMAP_BLIPS_LAYER))

/// Tells every faction and hive that a deep survey is running here.
/obj/machinery/computer/geo_survey/proc/announce_survey()
	var/area/survey_area = get_area(src)
	var/where = "\the [survey_area?.name || "colony"]"
	var/time_left = DisplayTimeText(survey_needed - survey_progress, 1)
	minor_announce("Seismic survey pulses detected at [where]. A large mineral deposit will be charted in about [time_left] unless the survey is stopped. Watch out for hostile forces, this is now a likely conflict zone.", title = "Survey Division")
	for(var/hivenumber in GLOB.hive_datums)
		GLOB.hive_datums[hivenumber].xeno_message("We feel pulses through the ground at [where]. The talls are searching for something buried there.", size = 3)

/obj/machinery/computer/geo_survey/process()
	if(!survey_type)
		stop_processing()
		return
	var/elapsed = world.time - last_tick
	last_tick = world.time
	if(!is_working())
		interrupt_survey()
		return
	survey_progress += elapsed
	if(survey_progress >= survey_needed)
		finish_survey()

/// Stops the survey, keeping half of it if it got that far.
/obj/machinery/computer/geo_survey/proc/interrupt_survey()
	if(!survey_type)
		return
	if(survey_progress >= survey_needed / 2)
		saved_progress[survey_type] = survey_needed / 2
	survey_type = null
	survey_progress = 0
	stop_processing()
	update_minimap_icon()
	visible_message(span_warning("[src] shuts down. The survey it was running stops."))

/obj/machinery/computer/geo_survey/proc/finish_survey()
	var/finished_type = survey_type
	survey_type = null
	stop_processing()
	update_minimap_icon()
	var/z_level = survey_z()
	var/list/obj/effect/geo_deposit/found = list()
	var/list/lost_sites = list()
	var/deposit_type = finished_type == GEO_SURVEY_DEEP ? DEPOSIT_MAJOR : DEPOSIT_VEIN
	var/max_sites = finished_type == GEO_SURVEY_DEEP ? GEO_SURVEY_MAX_MAJOR : GEO_SURVEY_MAX_VEINS
	for(var/i in 1 to (finished_type == GEO_SURVEY_DEEP ? 1 : GEO_SURVEY_VEINS_PER_SCAN))
		// Past the cap, the oldest untouched site's signal fades to make room, so a site nobody
		// can reach (walled over, say) never blocks surveys for good.
		if(geo_count_deposits(deposit_type, survey_faction) >= max_sites)
			var/lost = geo_retire_oldest_deposit(deposit_type, survey_faction)
			if(!lost)
				break
			lost_sites += lost
		var/turf/spot = geo_find_deposit_turf(z_level, deposit_type, get_turf(src), survey_range, GEO_SURVEY_MIN_DISTANCE)
		if(spot)
			found += new /obj/effect/geo_deposit(spot, deposit_type, survey_faction)
	// Only now, so the veins of one survey can still be near each other
	for(var/obj/effect/geo_deposit/deposit AS in found)
		GLOB.geo_past_sites += list(list(deposit.x, deposit.y, deposit.z))
	cooldown_until = world.time + (finished_type == GEO_SURVEY_DEEP ? GEO_SURVEY_DEEP_COOLDOWN : GEO_SURVEY_SHALLOW_COOLDOWN)
	if(shared_arrays && survey_faction)
		GLOB.geo_array_cooldowns[survey_faction] = list(cooldown_until, WEAKREF(src))

	var/list/found_text = list()
	for(var/obj/effect/geo_deposit/deposit in found)
		found_text += "[deposit.site_id] ([deposit.grade_name()] [deposit.type_name()]) near [deposit.reported_coords()]"
	task_log += list(list(
		"time" = stationTimestamp("hh:mm"),
		"type" = finished_type == GEO_SURVEY_DEEP ? "Deep survey" : "Shallow survey",
		"by" = survey_starter,
		"result" = "[length(found_text) ? jointext(found_text, "; ") : "No deposits found."][length(lost_sites) ? " Signal lost from older site(s): [jointext(lost_sites, ", ")]." : ""]",
	))

	if(length(found))
		playsound(src, 'sound/machines/ping.ogg', 35, FALSE)
		say("Survey complete. [length(found)] site\s charted. Printing coordinates.")
		for(var/obj/effect/geo_deposit/deposit in found)
			print_site(deposit)
	else
		playsound(src, 'sound/machines/buzz-two.ogg', 25, FALSE)
		say("Survey complete. No deposits worth drilling were found.")
	updateUsrDialog()

/// Where printouts come out: at the user's feet, else on a free tile next to the computer (in front first), so they never hide on the computer itself.
/obj/machinery/computer/geo_survey/proc/print_spot(mob/user)
	if(user && get_dist(user, src) <= 1)
		return get_turf(user)
	for(var/direction in list(dir) + GLOB.alldirs)
		var/turf/spot = get_step(src, direction)
		if(!spot || spot.density)
			continue
		var/blocked = FALSE
		for(var/atom/movable/thing in spot)
			if(thing.density)
				blocked = TRUE
				break
		if(!blocked)
			return spot
	return get_turf(src)

/// Prints a sheet with a site's coordinates.
/obj/machinery/computer/geo_survey/proc/print_site(obj/effect/geo_deposit/deposit, mob/user)
	var/obj/item/paper/printout = new(print_spot(user))
	printout.name = "survey printout ([deposit.site_id])"
	printout.info = {"<center><b>GEOLOGICAL SURVEY</b></center><hr>
		<b>Site:</b> [deposit.site_id]<br>
		<b>Type:</b> [deposit.type_name()]<br>
		<b>Estimated grade:</b> [deposit.grade_name()]<br>
		<b>Coordinates:</b> [deposit.reported_coords()] (within [GEO_SURVEY_COORD_ERROR] tiles)<br>
		<b>Charted:</b> [stationTimestamp("hh:mm", deposit.found_at)]<br><br>
		<i>Bring a deposit drill to the coordinates. Its scan points to the exact spot.
		[deposit.deposit_type == DEPOSIT_MAJOR ? "Drilling a large deposit is loud: everyone, xenomorphs included, will hear roughly where it is." : "Veins are small and quiet to drill."]</i>"}
	printout.update_icon()
	playsound(src, 'sound/machines/twobeep.ogg', 20, FALSE)
	return printout

/obj/machinery/computer/geo_survey/proc/on_hijack()
	SIGNAL_HANDLER
	arrays_offline = TRUE
	survey_type = null
	stop_processing()
	update_minimap_icon()

// A cargo loader can carry it while it's loose and idle. The parent refuses if it's bolted down.
/obj/machinery/computer/geo_survey/attack_powerloader(mob/living/user, obj/item/powerloader_clamp/attached_clamp)
	if(survey_type && !attached_clamp?.loaded)
		to_chat(user, span_warning("[src] is running a survey."))
		return TRUE
	return ..()

/obj/machinery/computer/geo_survey/attackby(obj/item/I, mob/user, params)
	// Computers open their screen when clicked with an item, which would keep a claw from picking this up
	if(!anchored && istype(I, /obj/item/powerloader_clamp) && user.a_intent != INTENT_HARM)
		return FALSE
	if(istype(I, /obj/item/survey_locator))
		var/obj/item/survey_locator/locator = I
		var/obj/effect/geo_deposit/newest
		for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
			if(!deposit.charted_for(user.faction))
				continue
			if(!newest || deposit.found_at > newest.found_at)
				newest = deposit
		if(!newest)
			to_chat(user, span_warning("[src] has no charted sites to load."))
			return TRUE
		locator.set_target(newest.reported_x, newest.reported_y, newest.site_id, user)
		return TRUE
	return ..()

/obj/machinery/computer/geo_survey/examine(mob/user)
	. = ..()
	if(survey_type)
		. += span_notice("A survey is running: [round(100 * survey_progress / survey_needed)]% done.")
	else if(on_cooldown())
		. += span_notice("The survey arrays are cooling down for another [DisplayTimeText(cooldown_until - world.time, 1)].")
	. += span_notice("Use a survey locator on it to load the coordinates of the newest charted site.")

/obj/machinery/computer/geo_survey/interact(mob/user)
	. = ..()
	if(.)
		return
	if(!user.client || (!ishuman(user) && !isobserver(user) && !issilicon(user)))
		return
	var/datum/browser/popup = new(user, "geo_survey", "<div align='center'>Geological Survey</div>", 620, 520)
	popup.set_content(screen_html(ishuman(user) ? user.faction : null))
	popup.open()
	return TRUE

/// The computer's screen, as someone of this faction sees it. No faction shows every site.
/obj/machinery/computer/geo_survey/proc/screen_html(faction)
	var/list/dat = list()
	dat += "<h2>Geological Survey</h2>"
	if(arrays_offline)
		dat += "<span class='bad'>Survey arrays offline.</span><br>"
	else if(survey_type)
		var/time_left = max(survey_needed - survey_progress, 0)
		dat += "<b>Status:</b> [survey_type == GEO_SURVEY_DEEP ? "Deep" : "Shallow"] survey running, [round(100 * survey_progress / survey_needed)]% done, about [DisplayTimeText(time_left, 1)] left<br>"
	else if(other_running(faction))
		dat += "<b>Status:</b> No current tasks. Survey arrays busy with a survey from another station.<br>"
	else if(on_cooldown(faction))
		dat += "<b>Status:</b> No current tasks. Survey arrays cooling down: ready in [DisplayTimeText(cooldown_left(faction), 1)].<br>"
	else
		dat += "<b>Status:</b> No current tasks. Survey arrays ready.<br>"

	if(!survey_type && !arrays_offline)
		dat += "<br><a href='byond://?src=[REF(src)];survey=[GEO_SURVEY_DEEP]'>Start deep survey</a> "
		dat += "Finds one large deposit. <b>Everyone is told where this computer is.</b> Takes [DisplayTimeText(GEO_SURVEY_DEEP_TIME)], then [DisplayTimeText(GEO_SURVEY_DEEP_COOLDOWN)] of cooldown.<br>"
		dat += "<a href='byond://?src=[REF(src)];survey=[GEO_SURVEY_SHALLOW]'>Start shallow survey</a> "
		dat += "Finds up to [GEO_SURVEY_VEINS_PER_SCAN] small ore veins, quietly. Takes [DisplayTimeText(GEO_SURVEY_SHALLOW_TIME)], then [DisplayTimeText(GEO_SURVEY_SHALLOW_COOLDOWN)] of cooldown.<br>"
		for(var/kept_type in saved_progress)
			dat += "<i>A [kept_type] survey was cut short. It will carry on from half done.</i><br>"
		if(survey_range)
			dat += "<i>Finds deposits up to [survey_range] tiles from here.</i><br>"

	dat += "<h3>Charted sites</h3>"
	var/list/obj/effect/geo_deposit/charted = list()
	for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
		if(deposit.charted_for(faction))
			charted += deposit
	if(!length(charted))
		dat += "<i>None.</i><br>"
	else
		dat += "<table border='1' cellpadding='3' style='border-collapse: collapse;'><tr><th>Site</th><th>Type</th><th>Grade</th><th>Coordinates (&plusmn;[GEO_SURVEY_COORD_ERROR])</th><th>Status</th><th></th></tr>"
		for(var/obj/effect/geo_deposit/deposit AS in charted)
			var/status = "Undisturbed"
			if(deposit.drill)
				status = "Being drilled[deposit.drill.faction ? " by [deposit.drill.faction]" : ""]"
			dat += "<tr><td>[deposit.site_id]</td><td>[deposit.type_name()]</td><td>[deposit.grade_name()]</td><td>[deposit.reported_coords()]</td><td>[status]</td>"
			dat += "<td><a href='byond://?src=[REF(src)];print=[REF(deposit)]'>Print</a></td></tr>"
		dat += "</table>"

	dat += "<h3>Survey log</h3>"
	if(!length(task_log))
		dat += "<i>No surveys run yet.</i><br>"
	else
		for(var/i in length(task_log) to 1 step -1)
			var/list/entry = task_log[i]
			dat += "<b>[entry["time"]]</b> [entry["type"]] by [entry["by"]]: [entry["result"]]<br>"

	dat += "<br><a href='byond://?src=[REF(src)];refresh=1'>Refresh</a>"
	return jointext(dat, "")

/obj/machinery/computer/geo_survey/Topic(href, href_list)
	. = ..()
	if(.)
		return
	if(!ishuman(usr))
		return
	if(href_list["survey"])
		var/requested = href_list["survey"]
		if(requested == GEO_SURVEY_DEEP || requested == GEO_SURVEY_SHALLOW)
			start_survey(requested, usr)
	else if(href_list["print"])
		var/obj/effect/geo_deposit/deposit = locate(href_list["print"]) in GLOB.geo_deposits
		if(deposit?.charted_for(usr.faction))
			if(COOLDOWN_FINISHED(src, print_cooldown))
				COOLDOWN_START(src, print_cooldown, GEO_PRINT_COOLDOWN)
				print_site(deposit, usr)
			else
				to_chat(usr, span_warning("[src] is still printing."))
	interact(usr)

/*
 * Portable survey station: bought from requisitions, so surveys work on every map. Wrenched down on
 * the ground, away from the landing pads, it surveys the area around it on its own power. The first
 * one set up in a round also turns up a few drills that an earlier crew left behind.
 */

/obj/machinery/computer/geo_survey/portable
	name = "portable survey station"
	desc = "A field terminal with its own power cell and a coil of geophone cable. Wrenched down on open ground, away from the noise of the landing pads, it can sound out the area for mineral deposits worth drilling."
	icon_state = "terminal"
	screen_overlay = "terminal1"
	broken_icon = "terminal_broken"
	circuit = null
	anchored = FALSE
	use_power = NO_POWER_USE
	survey_range = GEO_STATION_RANGE
	shared_arrays = TRUE

// Damage never deletes it (see the parent), but selling it or cleaning it up should.
/obj/machinery/computer/geo_survey/portable/Destroy(force)
	return ..(TRUE)

/obj/machinery/computer/geo_survey/portable/is_working()
	return anchored && ..()

/// Why it can't be set up here, or null if it can.
/obj/machinery/computer/geo_survey/portable/proc/placement_problem()
	var/turf/here = loc
	if(!isopenturf(here) || !is_ground_level(here.z) || istype(here.loc, /area/shuttle))
		return "It has to stand on the ground, planetside."
	for(var/obj/docking_port/stationary/marine_dropship/pad in SSshuttle.stationary)
		if(pad.z == here.z && get_dist(pad, here) < GEO_STATION_LZ_DISTANCE)
			return "The landing pad is too noisy. Move it at least [GEO_STATION_LZ_DISTANCE] tiles away."
	return null

/obj/machinery/computer/geo_survey/portable/wrench_act(mob/living/user, obj/item/I)
	if(!user.Adjacent(src) || !isturf(loc))
		return TRUE
	var/was_anchored = anchored
	if(!was_anchored)
		var/problem = placement_problem()
		if(problem)
			balloon_alert(user, "can't set up here")
			to_chat(user, span_warning(problem))
			return TRUE
	user.visible_message(span_notice("[user] starts [was_anchored ? "packing up" : "setting up"] [src]."), span_notice("You start [was_anchored ? "packing up" : "setting up"] [src]."))
	if(!I.use_tool(src, user, 4 SECONDS, volume = 50) || anchored != was_anchored || (!was_anchored && placement_problem()))
		return TRUE
	setAnchored(!was_anchored)
	balloon_alert_to_viewers("[anchored ? "set up" : "packed up"]")
	if(anchored)
		scatter_basic_drills()
	else
		interrupt_survey()
	return TRUE

/obj/machinery/computer/geo_survey/portable/interact(mob/user)
	if(!anchored)
		balloon_alert(user, "wrench it down first")
		return TRUE
	return ..()

/obj/machinery/computer/geo_survey/portable/examine(mob/user)
	. = ..()
	if(anchored)
		. += span_notice("It's set up, and finds deposits up to [survey_range] tiles away. Unwrench it to move it.")
	else
		. += span_notice("Wrench it down on the ground, at least [GEO_STATION_LZ_DISTANCE] tiles from a landing pad, to use it. It can be dragged or carried by a powerloader.")
