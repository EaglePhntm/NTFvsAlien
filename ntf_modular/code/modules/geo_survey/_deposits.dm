/*
 * Mineral deposits found by the geological survey computer, and what drilling them yields.
 *
 * A survey (survey_computer.dm) places an invisible deposit on a random open ground turf and reports
 * its coordinates, give or take GEO_SURVEY_COORD_ERROR tiles. A deposit drill (deposit_drill.dm)
 * scans for the exact tile, locks on and drills it out into a crate of assayed ores, maybe an
 * artifact, and for large deposits a points disk. The deposit then leaves a spent borehole.
 *
 * Only ores that came out of a drill carry an assay and are worth anything when sold, so the ores
 * already mapped around the colony don't turn into free points.
 */

GLOBAL_LIST_EMPTY(geo_deposits)
/// Mined veins, as list(x, y, z, world.time), to keep new veins from regrowing on the same spot.
GLOBAL_LIST_EMPTY(geo_depleted_veins)
/// Every site surveys have charted this round: list(x, y, z)
GLOBAL_LIST_EMPTY(geo_past_sites)

/// Supply points per assayed ore when sold raw. Dropship points are half that.
GLOBAL_LIST_INIT(geo_ore_values, list(
	/obj/item/ore/glass = 2,
	/obj/item/ore/coal = 2,
	/obj/item/ore/iron = 4,
	/obj/item/ore/silver = 8,
	/obj/item/ore/phoron = 10,
	/obj/item/ore/gold = 12,
	/obj/item/ore/uranium = 12,
	/obj/item/ore/osmium = 16,
	/obj/item/ore/hydrogen = 20,
	/obj/item/ore/diamond = 24,
))

/// What a large deposit is made of (pickweight).
GLOBAL_LIST_INIT(geo_major_ore_weights, list(
	/obj/item/ore/iron = 30,
	/obj/item/ore/coal = 20,
	/obj/item/ore/silver = 12,
	/obj/item/ore/phoron = 12,
	/obj/item/ore/gold = 8,
	/obj/item/ore/osmium = 8,
	/obj/item/ore/uranium = 6,
	/obj/item/ore/diamond = 3,
	/obj/item/ore/hydrogen = 1,
))

/// What a small vein is made of: mostly basic ores.
GLOBAL_LIST_INIT(geo_vein_ore_weights, list(
	/obj/item/ore/iron = 40,
	/obj/item/ore/coal = 30,
	/obj/item/ore/glass = 20,
	/obj/item/ore/silver = 7,
	/obj/item/ore/gold = 3,
))

/obj/effect/geo_deposit
	name = "mineral deposit"
	desc = "A pocket of ore deep under the surface."
	icon = 'icons/obj/mining.dmi'
	icon_state = "boulder1"
	invisibility = INVISIBILITY_MAXIMUM
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	resistance_flags = RESIST_ALL
	/// DEPOSIT_MAJOR or DEPOSIT_VEIN
	var/deposit_type = DEPOSIT_MAJOR
	/// 1 poor, 2 moderate, 3 rich
	var/grade = 1
	/// The coordinates the survey computer reports (not quite exact)
	var/reported_x
	var/reported_y
	/// Short id shown on the computer and the printout
	var/site_id
	/// The drill working this deposit, if any
	var/obj/machinery/deposit_drill/drill
	/// world.time the deposit was found
	var/found_at
	/// How much of it has been drilled out, 0 to 1. Kept if a drill stops partway.
	var/drill_fraction = 0
	/// The faction whose survey found it. Null if nobody's did: then every faction can see it.
	var/found_by
	/// Whether everyone was last told that this is being drilled
	var/announced_drilling = FALSE
	/// Keeps a drill that's stopped and started over and over from flooding everyone with announcements
	COOLDOWN_DECLARE(announce_cooldown)

/obj/effect/geo_deposit/Initialize(mapload, deposit_type = DEPOSIT_MAJOR, found_by)
	. = ..()
	src.deposit_type = deposit_type
	src.found_by = found_by
	grade = text2num(pickweight(list("1" = 40, "2" = 40, "3" = 20)))
	reported_x = clamp(x + rand(-GEO_SURVEY_COORD_ERROR, GEO_SURVEY_COORD_ERROR), 1, world.maxx)
	reported_y = clamp(y + rand(-GEO_SURVEY_COORD_ERROR, GEO_SURVEY_COORD_ERROR), 1, world.maxy)
	site_id = "[deposit_type == DEPOSIT_MAJOR ? "D" : "V"]-[rand(100, 999)]"
	found_at = world.time
	GLOB.geo_deposits += src

/obj/effect/geo_deposit/Destroy()
	GLOB.geo_deposits -= src
	if(drill?.target_deposit == src)
		drill.target_deposit = null
	drill = null
	return ..()

/obj/effect/geo_deposit/proc/grade_name()
	switch(grade)
		if(1)
			return "poor"
		if(2)
			return "moderate"
		if(3)
			return "rich"
	return "unknown"

/obj/effect/geo_deposit/proc/type_name()
	return deposit_type == DEPOSIT_MAJOR ? "large deposit" : "ore vein"

/// Whether this faction's survey computers list this deposit: its own finds and its allies'. No faction means everything.
/obj/effect/geo_deposit/proc/charted_for(faction)
	return !found_by || !faction || found_by == faction || factions_are_mutually_allied(found_by, faction)

/// Text for the coordinates the survey reports.
/obj/effect/geo_deposit/proc/reported_coords()
	return "LONGITUDE [reported_x], LATITUDE [reported_y]"

/// Rolls the ores this deposit yields for the given drill: an assoc list of ore type -> count.
/obj/effect/geo_deposit/proc/roll_ores(obj/machinery/deposit_drill/working_drill)
	var/count
	var/list/weights
	if(deposit_type == DEPOSIT_MAJOR)
		count = 20 + grade * 10
		weights = GLOB.geo_major_ore_weights
	else
		count = 8 + grade * 3 + rand(0, 4)
		weights = GLOB.geo_vein_ore_weights
	count = round(count * (working_drill ? working_drill.yield_multiplier : 1))
	var/list/result = list()
	for(var/i in 1 to count)
		var/ore_type = pickweight(weights)
		result[ore_type] += 1
	return result

/// Supply and dropship points on the disk a large deposit yields.
/obj/effect/geo_deposit/proc/disk_rewards()
	return list(150 + grade * 75, 100 + grade * 50)

/// Drills the deposit out: drops the haul next to the drill and leaves a spent borehole.
/obj/effect/geo_deposit/proc/extract(obj/machinery/deposit_drill/working_drill, faction)
	var/turf/drill_turf = get_turf(working_drill)
	var/turf/drop_turf = drill_turf
	// Cardinals first, then diagonals: never under the drill's sprite if there's any room.
	for(var/direction in GLOB.cardinals + GLOB.diagonals)
		var/turf/candidate = get_step(drill_turf, direction)
		if(!candidate || candidate.density || isspaceturf(candidate))
			continue
		var/blocked = FALSE
		for(var/atom/movable/thing in candidate)
			if(thing.density)
				blocked = TRUE
				break
		if(!blocked)
			drop_turf = candidate
			break

	var/obj/structure/closet/crate/ore_haul/crate = new(drop_turf)
	crate.name = "ore haul crate ([site_id])"
	var/list/ores = roll_ores(working_drill)
	for(var/ore_type in ores)
		for(var/i in 1 to ores[ore_type])
			var/obj/item/ore/ore = new ore_type(crate)
			ore.assay(site_id)

	var/artifact_chance = working_drill ? working_drill.artifact_chance : 0
	if(deposit_type != DEPOSIT_MAJOR)
		artifact_chance /= 3
	var/obj/item/research_product/geo_artifact/artifact
	if(prob(artifact_chance))
		artifact = new(crate)

	var/obj/item/disk/intel_disk/geo_survey/disk
	if(deposit_type == DEPOSIT_MAJOR)
		var/list/rewards = disk_rewards()
		disk = new(drop_turf, rewards[1], rewards[2], faction || "Unknown", get_area(drill_turf), 0, "[grade_name()] [type_name()] [site_id]")

	if(deposit_type == DEPOSIT_VEIN)
		GLOB.geo_depleted_veins += list(list(x, y, z, world.time))
	new /obj/effect/geo_spent_borehole(drill_turf, site_id)
	qdel(src)
	return list(crate, disk, artifact)

/// A drilled-out deposit.
/obj/effect/geo_spent_borehole
	name = "spent borehole"
	desc = "A capped, drilled-out borehole. Whatever ore was down there is gone."
	icon = 'icons/obj/mining.dmi'
	icon_state = "boulder2"
	anchored = TRUE
	layer = LOW_OBJ_LAYER
	mouse_opacity = MOUSE_OPACITY_ICON
	resistance_flags = RESIST_ALL
	alpha = 160

/obj/effect/geo_spent_borehole/Initialize(mapload, site_id)
	. = ..()
	if(site_id)
		desc += " The cap reads \"[site_id]\"."
	QDEL_IN(src, GEO_BOREHOLE_LIFETIME)

/*
 * Deposit placement
 */

/// Whether a deposit could be placed on this turf.
/proc/geo_valid_deposit_turf(turf/candidate, deposit_type)
	if(!candidate || candidate.density || !isopenturf(candidate))
		return FALSE
	if(isspaceturf(candidate) || istype(candidate, /turf/open/liquid))
		return FALSE
	var/area/candidate_area = candidate.loc
	if(!candidate_area || istype(candidate_area, /area/shuttle))
		return FALSE
	if(candidate_area.area_flags & (MARINE_BASE|NEAR_FOB|NO_CONSTRUCTION))
		return FALSE
	for(var/atom/movable/thing in candidate)
		if(thing.density)
			return FALSE
	for(var/obj/effect/geo_deposit/other in GLOB.geo_deposits)
		if(other.z == candidate.z && get_dist(other, candidate) < GEO_DEPOSIT_SPACING)
			return FALSE
	if(locate(/obj/effect/geo_spent_borehole) in candidate)
		return FALSE
	if(deposit_type == DEPOSIT_VEIN)
		for(var/list/spent in GLOB.geo_depleted_veins)
			if(world.time > spent[4] + GEO_VEIN_REGROWTH_TIME)
				continue
			if(spent[3] == candidate.z && max(abs(spent[1] - candidate.x), abs(spent[2] - candidate.y)) < GEO_VEIN_REGROWTH_RANGE)
				return FALSE
	return TRUE

/// How far a turf is from the nearest site charted earlier in the round, up to GEO_SURVEY_SPREAD.
/proc/geo_spread_score(turf/candidate)
	. = GEO_SURVEY_SPREAD
	for(var/list/site AS in GLOB.geo_past_sites)
		if(site[3] == candidate.z)
			. = min(., max(abs(site[1] - candidate.x), abs(site[2] - candidate.y)))

/// Picks a random turf for a new deposit on z level `z_level`, away from earlier sites, or null if none was found.
/// With a `center` and `range`, only looks that many tiles around it, and no closer than `min_distance` if there's room.
/proc/geo_find_deposit_turf(z_level, deposit_type, turf/center, range = 0, min_distance = 0)
	var/min_x = 5
	var/min_y = 5
	var/max_x = world.maxx - 5
	var/max_y = world.maxy - 5
	if(center && range)
		min_x = max(min_x, center.x - range)
		min_y = max(min_y, center.y - range)
		max_x = min(max_x, center.x + range)
		max_y = min(max_y, center.y + range)
	if(center?.z != z_level)
		min_distance = 0
	while(TRUE)
		var/turf/best
		var/best_score = -1
		var/compared = 0
		for(var/attempt in 1 to 500)
			var/turf/candidate = locate(rand(min_x, max_x), rand(min_y, max_y), z_level)
			if(min_distance && get_dist(candidate, center) < min_distance)
				continue
			if(!geo_valid_deposit_turf(candidate, deposit_type))
				continue
			var/score = geo_spread_score(candidate)
			if(score > best_score)
				best = candidate
				best_score = score
			if(score >= GEO_SURVEY_SPREAD || ++compared >= GEO_SURVEY_CANDIDATES)
				break
		if(best || !min_distance)
			return best
		min_distance = round(min_distance / 2) // walled in: look closer

/// Removes the oldest deposit of a type found by this faction that nobody has started drilling. Returns its site id, or null if there's none.
/proc/geo_retire_oldest_deposit(deposit_type, faction)
	var/obj/effect/geo_deposit/oldest
	for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
		if(deposit.deposit_type != deposit_type || deposit.drill || deposit.drill_fraction > 0)
			continue
		if(deposit.found_by && deposit.found_by != faction)
			continue
		if(!oldest || deposit.found_at < oldest.found_at)
			oldest = deposit
	if(!oldest)
		return null
	. = oldest.site_id
	qdel(oldest)

/// Counts deposits of a type found by this faction that haven't been drilled out yet.
/proc/geo_count_deposits(deposit_type, faction)
	. = 0
	for(var/obj/effect/geo_deposit/deposit in GLOB.geo_deposits)
		if(deposit.deposit_type == deposit_type && (!deposit.found_by || deposit.found_by == faction))
			.++

/*
 * Ores
 */

/obj/item/ore
	/// Supply points this ore sells for. Only ores that came out of a deposit drill have one.
	var/assay_value = 0
	/// The deposit it came from, if any.
	var/assay_site

/// Tags this ore with an assay from the given deposit, giving it a sale value.
/obj/item/ore/proc/assay(site_id)
	assay_value = GLOB.geo_ore_values[type] || 0
	assay_site = site_id

/obj/item/ore/get_export_value()
	if(!assay_value)
		return list(0, 0)
	return list(assay_value, round(assay_value / 2))

/obj/item/ore/supply_export(faction_selling, mob/user)
	. = ..()
	if(.)
		GLOB.round_statistics.points_from_mining += assay_value

/obj/item/ore/examine(mob/user)
	. = ..()
	if(assay_value)
		. += span_notice("An assay tag from site [assay_site] values it at [assay_value] supply points raw, or [round(assay_value * GEO_REFINE_MULTIPLIER)] once refined.")

/// The crate a deposit drill fills. Sells whole, contents and all, from an export pad or the requisitions elevator.
/obj/structure/closet/crate/ore_haul
	name = "ore haul crate"
	desc = "A heavy crate of freshly drilled, assayed ore. Sell it whole at a logistics export pad or on the requisitions elevator, or refine the ore first for a better price."
	storage_capacity = 200 // the biggest haul is 80 ores, which count for 2 each: it has to fit back in

/obj/structure/closet/crate/ore_haul/supply_export(faction_selling, mob/user)
	. = list()
	for(var/atom/movable/thing in contents)
		var/list/reports = thing.supply_export(faction_selling, user)
		if(islist(reports))
			. += reports
		qdel(thing)
	if(!length(.))
		. += new /datum/export_report(0, name, faction_selling, 0)

/obj/structure/closet/crate/ore_haul/examine(mob/user)
	. = ..()
	var/total = 0
	for(var/obj/item/ore/ore in contents)
		total += ore.assay_value
	if(total)
		. += span_notice("Its manifest values the ore inside at [total] supply points raw.")

// The export pad only sells a few kinds of loose item, and ore isn't one. So that ore tipped out of
// its crate can still be sold there, any loose assayed ore on the pad is boxed up when it's used.
// The same goes for sheets.
/obj/machinery/exportpad/attack_hand(mob/living/user)
	if(anchored && powered())
		var/turf/pad_turf = get_turf(src)
		var/obj/structure/closet/crate/ore_haul/bundle
		for(var/obj/item/ore/ore in pad_turf)
			if(!ore.assay_value)
				continue
			if(!bundle)
				bundle = new(pad_turf)
				bundle.name = "loose ore bundle"
			ore.forceMove(bundle)
		for(var/obj/item/stack/sheet/sheets in pad_turf)
			if(!sheets.get_export_value()[1])
				continue
			if(!bundle)
				bundle = new(pad_turf)
				bundle.name = "loose sheet bundle"
			sheets.forceMove(bundle)
	return ..()

/*
 * Artifacts
 */

/obj/item/research_product/geo_artifact
	name = "xenoarchaeological artifact"
	desc = "Something that was buried a very long time ago, and wasn't made by anyone you know. Collectors and research divisions pay handsomely for these."
	icon = 'icons/obj/mining.dmi'
	icon_state = "Green lump"
	w_class = WEIGHT_CLASS_SMALL
	export_points = 300

/obj/item/research_product/geo_artifact/Initialize(mapload)
	. = ..()
	name = pick("humming obelisk shard", "glassy alien lattice", "carved resonance stone", "fossilised alien device", "warm crystal idol", "inscribed metal tablet")
	export_points = rand(250, 500)
	color = pick("#9ff3c6", "#c9a0ff", "#ffd27f", "#8fd3ff", null)

/obj/item/research_product/geo_artifact/supply_export(faction_selling, mob/user)
	. = ..()
	// It was dug up, not researched.
	GLOB.round_statistics.points_from_research -= export_points
	GLOB.round_statistics.points_from_mining += export_points

/obj/item/research_product/geo_artifact/examine(mob/user)
	. = ..()
	. += span_notice("Dug up by a deposit drill. It would sell for about [export_points] points at a logistics export pad.")

/*
 * Survey disk: a points disk from a large deposit. It's an intel disk underneath, so it sells at
 * export pads and on the elevator, hives can claim it at a silo, it shows up on the minimap while
 * carried, and it expires after an hour like any other.
 */

/obj/item/disk/intel_disk/geo_survey
	name = "geological survey disk"
	desc = "Core-sample and assay data from a large mineral deposit."

/obj/item/disk/intel_disk/geo_survey/Initialize(mapload, supply_reward, dropship_reward, who_printed, where_printed, max_chain, site_text)
	. = ..()
	name = "\improper [who_printed] geological survey disk ([stationTimestamp("hh:mm", printed_at + duration)])"
	desc = "Core-sample and assay data from a [site_text] drilled by [who_printed] in \the [where_printed]. Mining concerns pay well for it, until the data goes stale at [stationTimestamp("hh:mm", printed_at + duration)]."

/obj/item/disk/intel_disk/geo_survey/supply_export(faction_selling, mob/user)
	var/list/points = get_export_value()
	if(!islist(points))
		return FALSE
	SSpoints.add_supply_points(faction_selling, points[1])
	SSpoints.add_dropship_points(faction_selling, points[2])
	GLOB.round_statistics.points_from_mining += points[1]
	if(user && SSticker.mode)
		var/datum/faction_stats/faction_stats = SSticker.mode.stat_list[user.faction]
		var/datum/individual_stats/the_stats = faction_stats?.get_player_stats(user)
		the_stats?.give_funds(round(dropship_reward / 2))
	minor_announce("Geological survey disk sold by [faction_selling]. [supply_reward] supply points and [dropship_reward] dropship points were acquired.", title = "Survey Division")
	for(var/hivenumber in GLOB.hive_datums)
		GLOB.hive_datums[hivenumber].xeno_message("The talls of [faction_selling] sold a mining disk for [supply_reward] supply points.", size = 3)
	return list(new /datum/export_report(points[1], name, faction_selling, points[2]))
