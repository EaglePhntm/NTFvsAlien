/*
 * Geological survey computer.
 *
 * Mapped in (usually one per map). Any human can start a survey from it: a deep survey for a large
 * deposit, or a shallow one for a few small ore veins. A survey takes minutes, needs power and a
 * working computer (it pauses otherwise and carries on once fixed), and doesn't tell anyone where
 * the computer is. When it's done it prints the coordinates, give or take a few tiles, and the
 * survey arrays cool down before the next one. Known sites and past surveys stay on the screen.
 */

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
	interaction_flags = INTERACT_MACHINE_DEFAULT
	resistance_flags = DROPSHIP_IMMUNE|UNACIDABLE|PORTAL_IMMUNE|BANISH_IMMUNE|PLASMACUTTER_IMMUNE|CRUSHER_IMMUNE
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
	/// world.time the arrays are ready again
	var/cooldown_until = 0
	/// Past surveys, newest last
	var/list/task_log = list()
	/// Set when the dropship is hijacked: no more surveys
	var/arrays_offline = FALSE
	/// On mapload, if no deposit drills are mapped, scatter this many basic drills around the ground level
	var/scatter_drills = 3

/obj/machinery/computer/geo_survey/Initialize(mapload)
	. = ..()
	RegisterSignal(SSdcs, COMSIG_GLOB_DROPSHIP_HIJACKED, PROC_REF(on_hijack))
	if(mapload && scatter_drills)
		addtimer(CALLBACK(src, PROC_REF(scatter_basic_drills)), 10 SECONDS)

/obj/machinery/computer/geo_survey/Destroy(force)
	if(!force)
		set_disabled()
		return QDEL_HINT_LETMELIVE
	return ..()

/obj/machinery/computer/geo_survey/ex_act(severity)
	if(severity == EXPLODE_NONE)
		return
	if(severity <= EXPLODE_HEAVY || prob(25))
		set_disabled()

/obj/machinery/computer/geo_survey/obj_break(damage_flag)
	obj_integrity = max_integrity
	. = ..()
	set_disabled()

/// Puts a few basic drills on the ground level if the map didn't place any.
/obj/machinery/computer/geo_survey/proc/scatter_basic_drills()
	var/static/scattered = FALSE
	if(scattered || length(GLOB.deposit_drills))
		return
	scattered = TRUE
	var/z_level = survey_z()
	for(var/i in 1 to scatter_drills)
		var/turf/spot = geo_find_deposit_turf(z_level, DEPOSIT_MAJOR)
		if(spot)
			new /obj/machinery/deposit_drill(spot)

/// The z level surveys look at: this one if it's a ground level, else the first ground level.
/obj/machinery/computer/geo_survey/proc/survey_z()
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	if(!length(ground_levels) || (z in ground_levels))
		return z
	return ground_levels[1]

/obj/machinery/computer/geo_survey/proc/is_working()
	return !(machine_stat & (NOPOWER|BROKEN|DISABLED))

/obj/machinery/computer/geo_survey/proc/on_cooldown()
	return world.time < cooldown_until

/// Why a survey of this type can't start right now, or null if it can.
/obj/machinery/computer/geo_survey/proc/survey_blocker(new_type)
	if(arrays_offline)
		return "The survey arrays are offline."
	if(survey_type)
		return "A survey is already running."
	if(on_cooldown())
		return "The survey arrays are cooling down."
	return null

/obj/machinery/computer/geo_survey/proc/start_survey(new_type, mob/user)
	var/blocker = survey_blocker(new_type)
	if(blocker)
		to_chat(user, span_warning(blocker))
		return FALSE
	survey_type = new_type
	survey_progress = 0
	survey_needed = new_type == GEO_SURVEY_DEEP ? GEO_SURVEY_DEEP_TIME : GEO_SURVEY_SHALLOW_TIME
	survey_starter = user ? "[user.real_name || user.name] ([user.faction])" : "remote"
	last_tick = world.time
	start_processing()
	playsound(src, 'sound/machines/twobeep.ogg', 25, FALSE)
	visible_message(span_notice("[src] hums as the survey arrays spin up."))
	log_game("[key_name(user)] started a [new_type] geological survey at [AREACOORD(src)]")
	return TRUE

/obj/machinery/computer/geo_survey/process()
	if(!survey_type)
		stop_processing()
		return
	var/elapsed = world.time - last_tick
	last_tick = world.time
	if(!is_working())
		return
	survey_progress += elapsed
	if(survey_progress >= survey_needed)
		finish_survey()

/obj/machinery/computer/geo_survey/proc/finish_survey()
	var/finished_type = survey_type
	survey_type = null
	stop_processing()
	var/z_level = survey_z()
	var/list/obj/effect/geo_deposit/found = list()
	var/list/lost_sites = list()
	var/deposit_type = finished_type == GEO_SURVEY_DEEP ? DEPOSIT_MAJOR : DEPOSIT_VEIN
	var/max_sites = finished_type == GEO_SURVEY_DEEP ? GEO_SURVEY_MAX_MAJOR : GEO_SURVEY_MAX_VEINS
	for(var/i in 1 to (finished_type == GEO_SURVEY_DEEP ? 1 : GEO_SURVEY_VEINS_PER_SCAN))
		// Past the cap, the oldest untouched site's signal fades to make room, so a site nobody
		// can reach (walled over, say) never blocks surveys for good.
		if(geo_count_deposits(deposit_type) >= max_sites)
			var/lost = geo_retire_oldest_deposit(deposit_type)
			if(!lost)
				break
			lost_sites += lost
		var/turf/spot = geo_find_deposit_turf(z_level, deposit_type)
		if(spot)
			found += new /obj/effect/geo_deposit(spot, deposit_type)
	cooldown_until = world.time + (finished_type == GEO_SURVEY_DEEP ? GEO_SURVEY_DEEP_COOLDOWN : GEO_SURVEY_SHALLOW_COOLDOWN)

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

/obj/machinery/computer/geo_survey/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/survey_locator))
		var/obj/item/survey_locator/locator = I
		var/obj/effect/geo_deposit/newest
		for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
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
	popup.set_content(screen_html())
	popup.open()
	return TRUE

/// The computer's screen.
/obj/machinery/computer/geo_survey/proc/screen_html()
	var/list/dat = list()
	dat += "<h2>Geological Survey</h2>"
	if(arrays_offline)
		dat += "<span class='bad'>Survey arrays offline.</span><br>"
	else if(survey_type)
		var/time_left = max(survey_needed - survey_progress, 0)
		dat += "<b>Status:</b> [survey_type == GEO_SURVEY_DEEP ? "Deep" : "Shallow"] survey running, [round(100 * survey_progress / survey_needed)]% done, about [DisplayTimeText(time_left, 1)] left"
		if(!is_working())
			dat += " <span class='bad'>(PAUSED: no power or damaged)</span>"
		dat += "<br>"
	else if(on_cooldown())
		dat += "<b>Status:</b> No current tasks. Survey arrays cooling down: ready in [DisplayTimeText(cooldown_until - world.time, 1)].<br>"
	else
		dat += "<b>Status:</b> No current tasks. Survey arrays ready.<br>"

	if(!survey_type && !arrays_offline)
		dat += "<br><a href='byond://?src=[REF(src)];survey=[GEO_SURVEY_DEEP]'>Start deep survey</a> "
		dat += "Finds one large deposit. Takes [DisplayTimeText(GEO_SURVEY_DEEP_TIME)], then [DisplayTimeText(GEO_SURVEY_DEEP_COOLDOWN)] of cooldown.<br>"
		dat += "<a href='byond://?src=[REF(src)];survey=[GEO_SURVEY_SHALLOW]'>Start shallow survey</a> "
		dat += "Finds up to [GEO_SURVEY_VEINS_PER_SCAN] small ore veins. Takes [DisplayTimeText(GEO_SURVEY_SHALLOW_TIME)], then [DisplayTimeText(GEO_SURVEY_SHALLOW_COOLDOWN)] of cooldown.<br>"

	dat += "<h3>Charted sites</h3>"
	if(!length(GLOB.geo_deposits))
		dat += "<i>None.</i><br>"
	else
		dat += "<table border='1' cellpadding='3' style='border-collapse: collapse;'><tr><th>Site</th><th>Type</th><th>Grade</th><th>Coordinates (&plusmn;[GEO_SURVEY_COORD_ERROR])</th><th>Status</th><th></th></tr>"
		for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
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
		if(deposit)
			print_site(deposit, usr)
	interact(usr)
