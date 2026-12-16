/*
 * The three things the R&D registry is built from. Make a subtype with an `id` to add one; subtypes
 * without an id are treated as abstract and skipped.
 */

/**
 * A tech node: a piece of research. To add one:
 *
 *	/datum/rnd_node/engineering_3
 *		id = "engineering_3"
 *		name = "Engineering Design Mk III"
 *		group = "Engineering"
 *		cost = 6000
 *		prereq_ids = list("engineering_2", "phoron_2")
 *		design_ids = list("welder_experimental")
 *
 * Its place in the tree is worked out from `prereq_ids`; nothing else is needed.
 */
/datum/rnd_node
	var/id
	var/name = "Unnamed research"
	var/desc = ""
	/// Tech group: the colour and filter it gets in the UI.
	var/group = "Basics"
	/// Research points it costs.
	var/cost = 0
	/// Ids of the nodes that must be researched first.
	var/list/prereq_ids = list()
	/// Ids of the designs it unlocks.
	var/list/design_ids = list()
	/// Ids of the experiments that must be finished first.
	var/list/experiment_ids = list()
	/// Researched from the start.
	var/starting = FALSE
	/// Its picture in the tree: an icon name from the R&D console's science sheet (see eris.scss).
	var/ui_icon = "rd"

	/**
	 * A hidden tech: rolled into the tree on some rounds only, and shown as "Unknown" until revealed
	 * by deconstructing artifacts in the destructive analyzer. Nothing about it reaches players'
	 * screens until their faction reveals it. Only hidden techs may need hidden techs.
	 */
	var/hidden = FALSE
	/// Artifact kinds (RND_ARTIFACT_*) that can reveal it; 1 or 2 are picked each round.
	var/list/possible_sources = list()
	/// Range the insight needed to reveal it is rolled from each round.
	var/reveal_min = 3
	var/reveal_max = 6

	// Filled in by the registry.
	/// This round's artifact kinds that reveal it (hidden techs only).
	var/list/insight_sources = list()
	/// This round's insight needed to reveal it (hidden techs only).
	var/reveal_insight = 0
	/// The id players' screens use. The real id for normal techs, "unknown_N" for hidden ones.
	/// Column in the tree.
	var/depth = 0
	/// Row inside its column.
	var/row = 0
	/// Ids of the nodes that need this one.
	var/list/unlock_ids = list()
	/// Used while ordering a column.
	var/sort_weight = 0
	var/public_id

/**
 * A design: something a lathe can print once it's known.
 * `materials` is material -> units (RND_SHEET_UNITS per sheet).
 */
/datum/rnd_design
	var/id
	/// Defaults to the name of what it builds.
	var/name
	var/desc
	/// Which machines can print it.
	var/build_type = RND_BUILD_PROTOLATHE
	var/list/materials = list()
	/// The type it builds. Can be text, so a design can name a type that may not exist in this codebase (see `optional`).
	var/build_path
	/// Section of the lathe's list.
	var/category = "Misc"
	var/build_time = 5 SECONDS
	/// If `build_path` doesn't exist here, leave the design out quietly instead of reporting it.
	var/optional = FALSE
	/// Its picture's name in the design spritesheet. Hashed, so the sheet doesn't name hidden techs' designs.
	var/icon_key

/// Turns a text `build_path` into a type and fills in the name. FALSE if what it builds doesn't exist.
/datum/rnd_design/proc/resolve_build_path()
	if(istext(build_path))
		build_path = text2path(build_path)
	if(!ispath(build_path, /atom/movable))
		return FALSE
	var/atom/movable/built = build_path
	if(!name)
		name = initial(built.name)
	if(!desc)
		desc = initial(built.desc)
	// Item names can carry BYOND's \improper and \proper markers, which show up as junk in the UI.
	name = strip_improper(name)
	desc = strip_improper(desc)
	icon_key = "d[copytext(md5("[id]"), 1, 11)]"
	return TRUE

/datum/rnd_design/proc/ui_entry()
	var/list/machines = list()
	if(build_type & RND_BUILD_PROTOLATHE)
		machines += "Protolathe"
	if(build_type & RND_BUILD_IMPRINTER)
		machines += "Circuit Imprinter"
	if(build_type & RND_BUILD_MECHFAB)
		machines += "Exosuit Fabricator"
	return list(
		"id" = id,
		"name" = capitalize(name),
		"category" = category,
		"machines" = machines,
		"materials" = materials,
		"time" = build_time / 10,
		"icon" = icon_key,
	)

/**
 * An experiment: something to scan with the research scanner before a node can be researched.
 * Each scanned thing counts once; `scan_key()` decides what counts as "the same thing".
 */
/datum/rnd_experiment
	var/id
	var/name = "Unnamed experiment"
	var/desc = ""
	/// How many different things must be scanned.
	var/required = 1
	/// Research points given when it's finished.
	var/point_reward = 0
	/// If what it scans doesn't exist here, leave it out quietly (nodes that need it then don't).
	var/optional = FALSE

/// Called once when the registry loads it. FALSE if it can't be done in this codebase.
/datum/rnd_experiment/proc/setup()
	return TRUE

/// A key for the scanned thing if it counts toward this experiment, else null.
/datum/rnd_experiment/proc/scan_key(atom/target)
	return null

/**
 * Scan things of some types. With `unique_types`, each kind counts once ("scan 4 different tools");
 * without, each object counts once ("scan 3 power cells").
 * `target_types` may hold text paths; ones that don't exist are dropped.
 */
/datum/rnd_experiment/typed
	var/list/target_types = list()
	var/unique_types = TRUE
	/// Types (and subtypes) that never count.
	var/list/excluded_types = list()
	var/list/target_typecache
	var/list/excluded_typecache

/datum/rnd_experiment/typed/setup()
	var/list/resolved = list()
	for(var/type in target_types)
		var/path = istext(type) ? text2path(type) : type
		if(ispath(path))
			resolved += path
	if(!length(resolved))
		return FALSE
	target_typecache = typecacheof(resolved)
	excluded_typecache = typecacheof(excluded_types)
	return TRUE

/datum/rnd_experiment/typed/scan_key(atom/target)
	if(!is_type_in_typecache(target, target_typecache) || is_type_in_typecache(target, excluded_typecache))
		return null
	return unique_types ? "[target.type]" : REF(target)

/// Scan dead xenomorphs of at least some tier.
/datum/rnd_experiment/xeno_corpse
	var/min_tier = 0

/datum/rnd_experiment/xeno_corpse/scan_key(atom/target)
	if(!isxeno(target))
		return null
	var/mob/living/carbon/xenomorph/xeno = target
	if(xeno.stat != DEAD)
		return null
	if(rnd_xeno_tier_number(xeno.tier) < min_tier)
		return null
	return REF(xeno)

/// Scan different people, alive or dead.
/datum/rnd_experiment/human_body/scan_key(atom/target)
	if(!ishuman(target))
		return null
	return REF(target)

/// Xenomorph tiers as numbers (they're text in this codebase). Unknown tiers count as 0.
/proc/rnd_xeno_tier_number(tier)
	switch(tier)
		if(XENO_TIER_ONE)
			return 1
		if(XENO_TIER_TWO)
			return 2
		if(XENO_TIER_THREE)
			return 3
		if(XENO_TIER_FOUR)
			return 4
	return 0
