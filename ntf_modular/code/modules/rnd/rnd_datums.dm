// R&D datums. Subtypes without an id are abstract and get skipped.

/**
 * A tech node. Example:
 *
 *	/datum/rnd_node/engineering_3
 *		id = "engineering_3"
 *		name = "Engineering Design Mk III"
 *		group = "Engineering"
 *		cost = 6000
 *		prereq_ids = list("engineering_2", "phoron_2")
 *		design_ids = list("welder_experimental")
 *
 * Its position in the tree comes from `prereq_ids`.
 */
/datum/rnd_node
	var/id
	var/name = "Unnamed research"
	var/desc = ""
	/// Group used for its UI tab and colour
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
	/// Icon name from the science sheet, see eris.scss
	var/ui_icon = "rd"

	/// Randomly picked each round and shown as "Unknown" until revealed with artifacts. Only hidden techs can require hidden techs.
	var/hidden = FALSE
	/// Artifact kinds that can reveal it, 1 or 2 are picked each round
	var/list/possible_sources = list()
	/// Min and max insight needed to reveal it
	var/reveal_min = 3
	var/reveal_max = 6

	// Filled in by the registry.
	/// Artifact kinds that reveal it this round
	var/list/insight_sources = list()
	/// Insight needed to reveal it this round
	var/reveal_insight = 0
	/// Column in the tree.
	var/depth = 0
	/// Row inside its column.
	var/row = 0
	/// Ids of the nodes that need this one.
	var/list/unlock_ids = list()
	/// Used while ordering a column.
	var/sort_weight = 0
	/// Id sent to the UI, "unknown_N" for hidden techs
	var/public_id

/// Something a lathe can print. `materials` is material -> units.
/datum/rnd_design
	var/id
	/// Defaults to the name of what it builds.
	var/name
	var/desc
	/// Which machines can print it.
	var/build_type = RND_BUILD_PROTOLATHE
	var/list/materials = list()
	/// Type it builds, can be text if the type might not exist (see `optional`)
	var/build_path
	/// Section of the lathe's list.
	var/category = "Misc"
	var/build_time = 5 SECONDS
	/// Skip without an error if `build_path` doesn't exist
	var/optional = FALSE
	/// Spritesheet name, hashed so it doesn't give away hidden designs
	var/icon_key

/// Resolves `build_path` and fills in the name and desc. FALSE if the type doesn't exist.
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
	// These show up as junk characters in the UI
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

/// Things to scan before a node can be researched. Each `scan_key()` counts once.
/datum/rnd_experiment
	var/id
	var/name = "Unnamed experiment"
	var/desc = ""
	/// How many different things must be scanned.
	var/required = 1
	/// Research points given when it's finished.
	var/point_reward = 0
	/// Skip without an error if its targets don't exist
	var/optional = FALSE

/// Called when the registry loads it. FALSE to leave it out.
/datum/rnd_experiment/proc/setup()
	return TRUE

/// Unique key for a scanned target, null if it doesn't count
/datum/rnd_experiment/proc/scan_key(atom/target)
	return null

/// Scan objects of certain types. With `unique_types` each type counts once, otherwise each object does.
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

/// Converts a xeno tier to a number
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
