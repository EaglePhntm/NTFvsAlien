// Only compiled into unit test builds.
#if defined(UNIT_TESTS)

/**
 * Scripted playthrough of the whole deposit-mining loop, with real mobs going through the same
 * entry points a player's clicks use: ClickOn (empty hand, held tools, ctrl-click to pull), stepping
 * with Move(), the survey screen's links (Topic), dragging a crate onto the refinery, a powerloader's
 * clamp, a xenomorph's slashes.
 *
 * The bot reads the printout and the drill's scan reports as text, the way a player would, and
 * moves the drill by them. Checks are soft: every step is logged to tests.log as "GEO PLAYTHROUGH:"
 * and a failed check doesn't stop the run, so one run shows everything that breaks.
 *
 * Known gaps (no client in unit tests): the survey screen and locator prompts can't open, so the
 * screen's links are followed through Topic() and the locator is loaded at the computer. Long
 * waits (survey, drilling) are shortened by advancing their progress, then left to finish on their own.
 */
/datum/unit_test/geo_survey_playthrough
	var/list/problems = list()
	var/mob/living/carbon/human/engineer
	/// Bottom left of the dig field built east of the test room
	var/turf/field

/datum/unit_test/geo_survey_playthrough/proc/say(text)
	log_test("GEO PLAYTHROUGH: [text]")

/datum/unit_test/geo_survey_playthrough/proc/check(condition, text)
	if(condition)
		say("  ok: [text]")
		return TRUE
	say("  PROBLEM: [text]")
	problems += text
	return FALSE

/// A click, as a player makes it: with whatever is in the active hand.
/datum/unit_test/geo_survey_playthrough/proc/click(mob/living/clicker, atom/target, params = "")
	clicker.next_click = 0
	clicker.next_move = 0
	clicker.ClickOn(target, get_turf(target), params)

/// Puts `item` in the clicker's active hand, dropping whatever else is held.
/datum/unit_test/geo_survey_playthrough/proc/hold(mob/living/carbon/human/holder, obj/item/item)
	if(holder.get_active_held_item() == item)
		return
	holder.drop_all_held_items()
	holder.put_in_active_hand(item)

/datum/unit_test/geo_survey_playthrough/proc/empty_hands(mob/living/carbon/human/holder)
	holder.drop_all_held_items()

/// Waits up to `timeout` for `condition` to return TRUE. Returns whether it did.
/datum/unit_test/geo_survey_playthrough/proc/wait_until(datum/callback/condition, timeout = 10 SECONDS)
	var/end = world.time + timeout
	while(world.time < end)
		if(condition.Invoke())
			return TRUE
		sleep(1)
	return condition.Invoke()

/datum/unit_test/geo_survey_playthrough/proc/drill_idle(obj/machinery/deposit_drill/drill)
	return drill.drill_state != DRILL_STATE_SCANNING

/datum/unit_test/geo_survey_playthrough/proc/drill_not_drilling(obj/machinery/deposit_drill/drill)
	return QDELETED(drill) || drill.drill_state != DRILL_STATE_DRILLING

/datum/unit_test/geo_survey_playthrough/proc/survey_done(obj/machinery/computer/geo_survey/computer)
	return !computer.survey_type

/datum/unit_test/geo_survey_playthrough/proc/refinery_done(obj/machinery/ore_refinery/refinery)
	return !length(refinery.queue)

/// Walks `walker` to `destination` one step at a time.
/datum/unit_test/geo_survey_playthrough/proc/walk_to_turf(mob/living/walker, turf/destination)
	for(var/i in 1 to 40)
		if(get_turf(walker) == destination)
			return TRUE
		var/turf/next = get_step_towards(walker, destination)
		if(!walker.Move(next, get_dir(walker, next)))
			// Sidestep whatever's in the way.
			var/stepped = FALSE
			for(var/side in list(turn(get_dir(walker, destination), 45), turn(get_dir(walker, destination), -45), turn(get_dir(walker, destination), 90), turn(get_dir(walker, destination), -90)))
				if(walker.Move(get_step(walker, side), side))
					stepped = TRUE
					break
			if(!stepped)
				return FALSE
	return get_turf(walker) == destination

/**
 * Drags `thing` to `destination` the way a player does: ctrl-click it to start pulling, stand on
 * the side it should move towards, and walk. Returns TRUE if it got there.
 */
/datum/unit_test/geo_survey_playthrough/proc/drag_to(mob/living/carbon/human/dragger, atom/movable/thing, turf/destination)
	empty_hands(dragger)
	for(var/i in 1 to 30)
		if(get_turf(thing) == destination)
			dragger.stop_pulling()
			return TRUE
		var/direction = get_dir(thing, destination)
		var/turf/ahead = get_step(thing, direction)
		if(get_turf(dragger) != ahead)
			dragger.stop_pulling()
			if(!walk_to_turf(dragger, ahead))
				say("  couldn't get to [ahead.x],[ahead.y] to drag [thing]")
				return FALSE
		if(dragger.pulling != thing)
			click(dragger, thing, "ctrl=1")
			if(dragger.pulling != thing)
				say("  ctrl-click didn't start pulling [thing] (anchored [thing.anchored])")
				return FALSE
		var/turf/before = get_turf(thing)
		dragger.Move(get_step(dragger, direction), direction)
		if(get_turf(thing) == before)
			say("  [thing] didn't follow when pulled from [before.x],[before.y] [dir2text(direction)]")
			return FALSE
	dragger.stop_pulling()
	return get_turf(thing) == destination

/// Scans with `drill` by clicking it with an empty hand; waits for the scan to end. Returns the report.
/datum/unit_test/geo_survey_playthrough/proc/scan(mob/living/carbon/human/user, obj/machinery/deposit_drill/drill)
	empty_hands(user)
	drill.last_scan_report = null
	click(user, drill)
	if(drill.drill_state == DRILL_STATE_SCANNING)
		wait_until(CALLBACK(src, PROC_REF(drill_idle), drill), drill.scan_time + 3 SECONDS)
	return drill.last_scan_report

/**
 * Reads a scan report the way a player would and works out where to put the drill next.
 * "about 4 meters to the northeast" or "3 meters east, 1 meter north".
 */
/datum/unit_test/geo_survey_playthrough/proc/target_from_report(obj/machinery/deposit_drill/drill, report)
	var/regex/rough = regex(@"about (\d+) meters? to the (\w+)")
	if(rough.Find(report))
		var/distance = text2num(rough.group[1])
		var/direction = text2dir(rough.group[2])
		var/turf/target = get_turf(drill)
		for(var/i in 1 to distance)
			target = get_step(target, direction)
		return target
	var/dx = 0
	var/dy = 0
	var/regex/offset = regex(@"(\d+) meters? (east|west|north|south)", "g")
	while(offset.Find(report))
		var/amount = text2num(offset.group[1])
		switch(offset.group[2])
			if("east")
				dx += amount
			if("west")
				dx -= amount
			if("north")
				dy += amount
			if("south")
				dy -= amount
	if(!dx && !dy)
		return null
	return locate(drill.x + dx, drill.y + dy, drill.z)

/**
 * Finds the exact tile with `drill` and gets it drilling, as a player would: (wrench down,) scan,
 * read the report, (unwrench,) drag it there, repeat. Returns how many scans it took, or 0 if it
 * never locked on.
 */
/datum/unit_test/geo_survey_playthrough/proc/dig_in(mob/living/carbon/human/user, obj/machinery/deposit_drill/drill, obj/item/tool/wrench/wrench)
	for(var/scans in 1 to 6)
		if(!drill.auto_anchor && !drill.anchored)
			hold(user, wrench)
			click(user, drill)
			wait_until(CALLBACK(drill, TYPE_PROC_REF(/atom/movable, is_anchored_check)), 4 SECONDS)
			if(!drill.anchored)
				say("  couldn't wrench [drill] down")
				return 0
		var/report = scan(user, drill)
		say("  scan [scans]: [report || "(no report)"]")
		if(drill.drill_state == DRILL_STATE_DRILLING)
			check(findtext(report, "Deposit locked"), "the scanner was told the drill locked on")
			return scans
		var/turf/next = target_from_report(drill, report)
		if(!next)
			return 0
		if(drill.anchored)
			if(drill.auto_anchor)
				say("  [drill] is still bolted after a scan that didn't lock on")
				return 0
			hold(user, wrench)
			click(user, drill)
			wait_until(CALLBACK(drill, TYPE_PROC_REF(/atom/movable, is_unanchored_check)), 4 SECONDS)
		if(!drag_to(user, drill, next))
			return 0
	return 0

/atom/movable/proc/is_anchored_check()
	return anchored

/atom/movable/proc/is_unanchored_check()
	return !anchored

/// Lays a plain floor field east of the test room (the rest of the test z is empty) and opens the room's east wall onto it.
/datum/unit_test/geo_survey_playthrough/proc/build_field(turf/room_corner)
	var/turf/wall_gap = locate(room_corner.x + 5, room_corner.y, room_corner.z)
	var/area/room_area = get_area(room_corner) // powered, breathable, gravity: outside the room is space
	for(var/turf/spot in block(locate(room_corner.x + 5, room_corner.y - 1, room_corner.z), locate(min(room_corner.x + 26, world.maxx - 1), min(room_corner.y + 16, world.maxy - 1), room_corner.z)))
		if(spot.x == room_corner.x + 5 && (spot.y < room_corner.y || spot.y > room_corner.y + 4))
			continue // keep the wall above and below the gap
		spot.ChangeTurf(/turf/open/floor/plating)
		var/area/old_area = spot.loc
		spot.change_area(old_area, room_area)
	field = locate(room_corner.x + 7, room_corner.y, room_corner.z)
	return wall_gap

/datum/unit_test/geo_survey_playthrough/Run()
	var/turf/start = run_loc_floor_bottom_left
	build_field(start)
	for(var/obj/effect/geo_deposit/stray in GLOB.geo_deposits)
		qdel(stray)
	GLOB.geo_depleted_veins.Cut()

	engineer = allocate(/mob/living/carbon/human, locate(start.x + 2, start.y + 3, start.z))
	engineer.faction = FACTION_TERRAGOV
	usr = engineer
	var/obj/item/tool/wrench/wrench = allocate(/obj/item/tool/wrench, start)
	var/obj/item/tool/weldingtool/largetank/welder = allocate(/obj/item/tool/weldingtool/largetank, start)
	var/obj/item/survey_locator/locator = allocate(/obj/item/survey_locator, start)

	say("1. Run a survey at the computer and pick up the printout")
	var/obj/machinery/computer/geo_survey/computer = new(locate(start.x + 2, start.y + 4, start.z))
	computer.scatter_drills = 0
	empty_hands(engineer)
	click(engineer, computer) // opens the screen (no client here, so nothing shows)
	computer.Topic("src=[REF(computer)];survey=[GEO_SURVEY_DEEP]", list("src" = REF(computer), "survey" = GEO_SURVEY_DEEP))
	check(computer.survey_type == GEO_SURVEY_DEEP, "the deep survey link started a survey")
	check(findtext(computer.screen_html(), "% done"), "the screen shows survey progress")
	computer.survey_progress = computer.survey_needed - 1 SECONDS
	check(wait_until(CALLBACK(src, PROC_REF(survey_done), computer), 10 SECONDS), "the survey finished on its own")
	var/obj/effect/geo_deposit/charted = length(GLOB.geo_deposits) ? GLOB.geo_deposits[length(GLOB.geo_deposits)] : null
	check(charted, "the survey charted a deposit")
	var/obj/item/paper/printout
	for(var/obj/item/paper/paper in range(1, computer))
		printout = paper
	if(check(printout && isturf(printout.loc) && !printout.loc.density && !(locate(/obj/machinery/computer) in printout.loc), "the printout came out on a free tile next to the computer"))
		click(engineer, printout)
		check(engineer.is_holding(printout), "the engineer picked up the printout")
		var/regex/coords = regex(@"LONGITUDE (\d+), LATITUDE (\d+)")
		if(check(coords.Find(printout.info), "the printout has readable coordinates"))
			var/printed_x = text2num(coords.group[1])
			var/printed_y = text2num(coords.group[2])
			check(charted && abs(printed_x - charted.x) <= GEO_SURVEY_COORD_ERROR && abs(printed_y - charted.y) <= GEO_SURVEY_COORD_ERROR, "the printed coordinates are within [GEO_SURVEY_COORD_ERROR] tiles of the deposit")
	check(findtext(computer.screen_html(), "No current tasks"), "the idle screen says there are no current tasks")
	check(findtext(computer.screen_html(), "cooling down"), "the idle screen shows the cooldown")
	computer.Topic("src=[REF(computer)];survey=[GEO_SURVEY_SHALLOW]", list("src" = REF(computer), "survey" = GEO_SURVEY_SHALLOW))
	check(!computer.survey_type, "no survey starts during the cooldown")
	if(charted)
		computer.Topic("src=[REF(computer)];print=[REF(charted)]", list("src" = REF(computer), "print" = REF(charted)))
		var/papers = 0
		for(var/obj/item/paper/paper in get_turf(engineer))
			papers++
		check(papers >= 1, "the Print link reprints a site")

	say("2. Load the locator at the computer")
	hold(engineer, locator)
	click(engineer, computer)
	check(charted && locator.target_x == charted.reported_x && locator.target_y == charted.reported_y, "using the locator on the computer loaded the newest site")
	check(findtext(locator.readout(), "Target"), "the locator's readout gives a bearing: [locator.readout()]")
	for(var/obj/effect/geo_deposit/stray in GLOB.geo_deposits)
		qdel(stray)

	say("3. Drag a basic drill to a vein and dig in by hand")
	var/obj/effect/geo_deposit/vein = new(locate(field.x + 9, field.y + 6, field.z), DEPOSIT_VEIN)
	var/turf/vein_turf = get_turf(vein)
	var/obj/machinery/deposit_drill/basic = allocate(/obj/machinery/deposit_drill, locate(field.x + 1, field.y + 1, field.z))
	walk_to_turf(engineer, locate(field.x, field.y + 1, field.z))
	empty_hands(engineer)
	click(engineer, basic)
	check(basic.drill_state == DRILL_STATE_IDLE && !basic.anchored, "an unwrenched basic drill refuses to scan")
	var/turf/reported = locate(vein.reported_x, vein.reported_y, vein.z)
	check(drag_to(engineer, basic, reported), "the engineer dragged the drill to the reported coordinates")
	var/scans = dig_in(engineer, basic, wrench)
	check(scans, "the basic drill found and locked onto the vein")
	check(scans && scans <= 4, "it took [scans] scan(s) (should be a handful at most)")
	check(basic.drill_state == DRILL_STATE_DRILLING && basic.faction == FACTION_TERRAGOV, "the drill is drilling for the engineer's faction")

	say("4. A rival forces the drill loose; the engineer gets it going again")
	var/mob/living/carbon/human/rival = allocate(/mob/living/carbon/human, get_step(basic, SOUTH))
	rival.faction = FACTION_SOM
	var/obj/item/tool/wrench/rival_wrench = allocate(/obj/item/tool/wrench, get_turf(rival))
	sleep(2 SECONDS)
	var/progress = vein.drill_fraction
	check(progress > 0, "drilling progressed ([round(progress * 100, 0.1)]%)")
	hold(rival, rival_wrench)
	click(rival, basic)
	wait_until(CALLBACK(src, PROC_REF(drill_not_drilling), basic), 13 SECONDS)
	check(basic.drill_state == DRILL_STATE_IDLE && !basic.anchored, "the rival's wrench stopped the drill and unbolted it")
	check(!QDELETED(vein) && vein.drill_fraction >= progress, "the vein kept its progress")
	qdel(rival)
	scans = dig_in(engineer, basic, wrench)
	check(basic.drill_state == DRILL_STATE_DRILLING, "the engineer got it drilling again ([scans] scan(s))")

	say("5. A xenomorph wrecks the drill; the engineer welds it back up")
	var/mob/living/carbon/xenomorph/runner/xeno = allocate(/mob/living/carbon/xenomorph/runner, get_step(basic, EAST))
	for(var/i in 1 to 80)
		if(basic.machine_stat & BROKEN)
			break
		click(xeno, basic)
	check(basic.machine_stat & BROKEN, "slashing broke the drill ([basic.obj_integrity]/[basic.max_integrity])")
	check(!QDELETED(basic) && basic.drill_state == DRILL_STATE_IDLE, "a broken drill stops drilling (and isn't destroyed outright)")
	qdel(xeno)
	hold(engineer, welder)
	if(!welder.isOn())
		welder.attack_self(engineer)
	for(var/i in 1 to 3)
		if(!(basic.machine_stat & BROKEN))
			break
		click(engineer, basic)
		sleep(9 SECONDS)
	check(!(basic.machine_stat & BROKEN), "welding fixed the drill ([basic.obj_integrity]/[basic.max_integrity])")
	if(welder.isOn())
		welder.attack_self(engineer)
	scans = dig_in(engineer, basic, wrench)
	check(basic.drill_state == DRILL_STATE_DRILLING, "it locked back on after the repair")
	vein.drill_fraction = max(vein.drill_fraction, 0.97)
	check(wait_until(CALLBACK(src, PROC_REF(drill_not_drilling), basic), 15 SECONDS), "the drill finished the vein on its own")
	check(QDELETED(vein), "the vein is gone")
	check(locate(/obj/effect/geo_spent_borehole) in vein_turf, "a spent borehole marks the site")
	var/obj/structure/closet/crate/ore_haul/vein_crate = locate() in range(1, vein_turf)
	check(vein_crate && get_turf(vein_crate) != vein_turf, "an ore crate came out next to the drill, not under it")

	say("6. Refine the ore and sell it on an export pad")
	var/obj/machinery/ore_refinery/refinery = allocate(/obj/machinery/ore_refinery, locate(start.x + 4, start.y + 4, start.z))
	refinery.refine_time = 2 // keep the test short
	var/obj/machinery/exportpad/pad = allocate(/obj/machinery/exportpad, locate(start.x + 1, start.y + 1, start.z))
	pad.anchored = TRUE
	if(vein_crate)
		allocated += vein_crate
		var/ore_in_crate = 0
		for(var/obj/item/ore/ore in vein_crate)
			ore_in_crate++
		check(drag_to(engineer, vein_crate, get_step(refinery, SOUTH)), "the engineer dragged the crate to the refinery")
		walk_to_turf(engineer, get_step(refinery, SOUTHWEST))
		refinery.MouseDrop_T(vein_crate, engineer)
		check(length(refinery.queue) == ore_in_crate, "dragging the crate onto the refinery loaded all [ore_in_crate] ores ([length(refinery.queue)] queued)")
		check(wait_until(CALLBACK(src, PROC_REF(refinery_done), refinery), 20 SECONDS), "the refinery worked through the ore")
		empty_hands(engineer)
		click(engineer, refinery)
		var/list/obj/item/research_product/refined_ingots/bundles = list()
		for(var/obj/item/research_product/refined_ingots/ingots in get_turf(engineer))
			bundles += ingots
			allocated += ingots
		check(length(bundles), "taking the ingots out of the refinery put [length(bundles)] bundle(s) at the engineer's feet")
		var/points_before = SSpoints.supply_points[FACTION_TERRAGOV] || 0
		for(var/obj/item/research_product/refined_ingots/ingots AS in bundles)
			ingots.forceMove(get_turf(pad))
		// A handful of loose ore spilled on the pad as well.
		for(var/i in 1 to 3)
			var/obj/item/ore/iron/spilled = new(get_turf(pad))
			spilled.assay("TEST")
		walk_to_turf(engineer, get_turf(pad))
		empty_hands(engineer)
		click(engineer, pad)
		var/points_after = SSpoints.supply_points[FACTION_TERRAGOV] || 0
		check(points_after > points_before, "the export pad sold the ingots and the spilled ore ([points_before] -> [points_after] supply points)")
		check(!(locate(/obj/item/ore) in get_turf(pad)), "no loose ore was left on the pad")

	say("7. Carry an advanced drill with a powerloader to a large deposit")
	var/obj/effect/geo_deposit/major = new(locate(field.x + 14, field.y + 10, field.z), DEPOSIT_MAJOR)
	var/turf/major_turf = get_turf(major)
	var/obj/machinery/deposit_drill/advanced/advanced = allocate(/obj/machinery/deposit_drill/advanced, locate(field.x + 4, field.y + 9, field.z))
	var/obj/vehicle/ridden/powerloader/loader = allocate(/obj/vehicle/ridden/powerloader, locate(field.x + 3, field.y + 8, field.z))
	walk_to_turf(engineer, get_turf(loader))
	empty_hands(engineer)
	loader.buckle_mob(engineer, check_loc = FALSE)
	var/obj/item/powerloader_clamp/clamp = engineer.get_active_held_item()
	if(!istype(clamp))
		clamp = engineer.get_inactive_held_item()
	if(check(istype(clamp), "the engineer got the powerloader's clamps"))
		engineer.put_in_active_hand(clamp)
		if(engineer.get_active_held_item() != clamp)
			engineer.swap_hand()
		click(engineer, advanced)
		check(clamp.loaded == advanced, "the clamp picked up the drill")
		for(var/i in 1 to 6)
			step(loader, EAST)
		var/turf/drop_spot = get_step(loader, EAST)
		click(engineer, drop_spot)
		check(get_turf(advanced) == drop_spot, "the clamp set the drill down (at [advanced.x],[advanced.y])")
		click(engineer, loader)
		check(engineer.buckled != loader, "clicking the loader with its own clamp got the engineer out")
	empty_hands(engineer)
	var/turf/next_to_drill = get_step(advanced, SOUTH)
	walk_to_turf(engineer, next_to_drill)
	var/first_report = scan(engineer, advanced)
	check(first_report && findtext(first_report, "meter"), "the advanced drill's scan gave an offset: [first_report]")
	check(!advanced.anchored, "the advanced drill unbolted itself after a scan that didn't lock on")
	var/turf/exact = target_from_report(advanced, first_report)
	check(exact == major_turf, "the advanced drill's offset points exactly at the deposit")
	if(exact)
		drag_to(engineer, advanced, exact)
	scans = dig_in(engineer, advanced, wrench)
	check(advanced.drill_state == DRILL_STATE_DRILLING && advanced.anchored, "the advanced drill bolted itself down and started on the large deposit")
	major.drill_fraction = 0.99
	check(wait_until(CALLBACK(src, PROC_REF(drill_not_drilling), advanced), 15 SECONDS), "the large deposit was drilled out")
	check(!advanced.anchored, "the advanced drill unbolted itself when done")
	var/obj/item/disk/intel_disk/geo_survey/disk = locate() in range(1, major_turf)
	check(disk, "a survey disk came out")
	var/obj/structure/closet/crate/ore_haul/major_crate = locate() in range(1, major_turf)
	check(major_crate, "an ore crate came out")
	if(major_crate)
		allocated += major_crate
	if(disk)
		allocated += disk
		empty_hands(engineer)
		walk_to_turf(engineer, get_turf(disk))
		click(engineer, disk)
		check(engineer.is_holding(disk), "the engineer picked up the disk")
		walk_to_turf(engineer, get_turf(pad))
		var/points_before = SSpoints.supply_points[FACTION_TERRAGOV] || 0
		hold(engineer, disk)
		click(engineer, pad)
		var/points_after = SSpoints.supply_points[FACTION_TERRAGOV] || 0
		check(points_after >= points_before + disk.supply_reward || QDELETED(disk), "using the disk on the export pad sold it ([points_before] -> [points_after])")

	say("8. A walled-over site doesn't block surveys for good")
	for(var/obj/effect/geo_deposit/stray in GLOB.geo_deposits)
		qdel(stray)
	var/list/obj/effect/geo_deposit/walled = list()
	for(var/i in 1 to GEO_SURVEY_MAX_MAJOR)
		var/turf/wall_spot = locate(field.x + 2 + i * 3, field.y + 14, field.z)
		walled += new /obj/effect/geo_deposit(wall_spot, DEPOSIT_MAJOR)
		wall_spot.ChangeTurf(/turf/closed/wall)
	computer.cooldown_until = 0
	walk_to_turf(engineer, locate(start.x + 2, start.y + 3, start.z))
	computer.Topic("src=[REF(computer)];survey=[GEO_SURVEY_DEEP]", list("src" = REF(computer), "survey" = GEO_SURVEY_DEEP))
	check(computer.survey_type == GEO_SURVEY_DEEP, "a deep survey still starts with the large-deposit cap full")
	computer.survey_progress = computer.survey_needed
	wait_until(CALLBACK(src, PROC_REF(survey_done), computer), 10 SECONDS)
	var/retired = 0
	for(var/obj/effect/geo_deposit/old_site AS in walled)
		if(QDELETED(old_site))
			retired++
	check(retired >= 1, "the survey dropped the oldest unreachable site to make room ([retired] dropped)")
	check(findtext(computer.screen_html(), "Signal lost"), "the survey log says which site was dropped")

	for(var/obj/effect/geo_deposit/stray in GLOB.geo_deposits)
		qdel(stray)
	for(var/obj/effect/geo_spent_borehole/hole in world)
		qdel(hole)
	for(var/obj/item/paper/paper in world)
		if(findtext(paper.name, "survey printout"))
			qdel(paper)
	GLOB.geo_depleted_veins.Cut()
	qdel(computer, TRUE)
	usr = null
	say("Done. [length(problems)] problem(s).")
	for(var/problem in problems)
		Fail("Playthrough: [problem]")

#endif
