/*
 * The R&D registry: every design, tech node and experiment, built once from their subtypes.
 *
 * Nobody arranges the tech tree by hand. Each node lists the nodes it needs (`prereq_ids`), and the
 * registry works out the layout from that:
 * - A node's column (`depth`) is one more than the deepest node it needs, so a node always sits to
 *   the right of everything it needs. Nodes that need nothing are in column 0.
 * - Inside a column, nodes are ordered by the average row of the nodes they need (so they sit near
 *   their parents), then by tech group, then by name.
 * Missing prerequisites, designs or experiments, and prerequisite loops, are reported in `problems`
 * (and as runtime errors) instead of breaking the tree.
 */

GLOBAL_DATUM(rnd_registry, /datum/rnd_registry)
/// Techwebs by faction name.
GLOBAL_LIST_EMPTY(rnd_techwebs)

/// The registry, built the first time anything asks for it.
/proc/get_rnd_registry()
	RETURN_TYPE(/datum/rnd_registry)
	if(!GLOB.rnd_registry)
		GLOB.rnd_registry = new /datum/rnd_registry
	return GLOB.rnd_registry

/// A faction's techweb, made the first time it's needed. Null for no faction.
/proc/get_rnd_techweb(faction)
	RETURN_TYPE(/datum/rnd_techweb)
	if(!faction)
		return null
	var/datum/rnd_techweb/web = GLOB.rnd_techwebs[faction]
	if(!web)
		web = new /datum/rnd_techweb(faction)
		GLOB.rnd_techwebs[faction] = web
	return web

/// Colours of the tech groups in the UI. A group not listed here gets grey.
GLOBAL_LIST_INIT(rnd_group_colors, list(
	"Basics" = "#8a9199",
	"Engineering" = "#d89b2b",
	"Power" = "#e0d046",
	"Materials" = "#b46be0",
	"Biotech" = "#4fbf6a",
	"Xenobiology" = "#c2457a",
	"Optics" = "#3fb6c9",
	"Weapons" = "#d6503c",
	"Exosuits" = "#5a7fd6",
))

/datum/rnd_registry
	/// Design id -> design.
	var/list/designs = list()
	/// Node id -> node.
	var/list/nodes = list()
	/// Experiment id -> experiment.
	var/list/experiments = list()
	/// Node ids in layout order (by column, then row).
	var/list/node_order = list()
	/// Number of nodes in each column (index 1 is column 0).
	var/list/column_sizes = list()
	/// Everything wrong with the definitions, as text. Empty when all is well.
	var/list/problems = list()
	/// Public id -> real id, for the hidden techs' "unknown_N" ids.
	var/list/real_ids = list()
	/// Design ids only hidden techs unlock. Kept off players' screens until revealed.
	var/list/hidden_design_ids = list()
	/// The UI's static data, built once.
	var/list/ui_static_cache

/datum/rnd_registry/New()
	load_designs()
	load_experiments()
	load_nodes()
	check_nodes()
	layout_nodes(nodes)
	assign_public_ids()
	for(var/problem in problems)
		stack_trace("R&D: [problem]")

/datum/rnd_registry/proc/load_designs()
	for(var/path in subtypesof(/datum/rnd_design))
		var/datum/rnd_design/design = path
		if(!initial(design.id))
			continue
		design = new path
		if(designs[design.id])
			problems += "Two designs use the id \"[design.id]\"."
			continue
		if(!design.resolve_build_path())
			if(!design.optional)
				problems += "Design \"[design.id]\" builds \"[design.build_path]\", which doesn't exist."
			continue
		designs[design.id] = design

/datum/rnd_registry/proc/load_experiments()
	for(var/path in subtypesof(/datum/rnd_experiment))
		var/datum/rnd_experiment/experiment = path
		if(!initial(experiment.id))
			continue
		experiment = new path
		if(experiments[experiment.id])
			problems += "Two experiments use the id \"[experiment.id]\"."
			continue
		if(!experiment.setup())
			if(!experiment.optional)
				problems += "Experiment \"[experiment.id]\" has nothing it can scan."
			continue
		experiments[experiment.id] = experiment

/datum/rnd_registry/proc/load_nodes()
	var/list/hidden_pool = list()
	for(var/path in subtypesof(/datum/rnd_node))
		var/datum/rnd_node/node = path
		if(!initial(node.id))
			continue
		node = new path
		if(nodes[node.id] || hidden_pool[node.id])
			problems += "Two tech nodes use the id \"[node.id]\"."
			continue
		if(node.hidden)
			hidden_pool[node.id] = node
			continue
		nodes[node.id] = node
	for(var/id in hidden_pool)
		var/datum/rnd_node/node = hidden_pool[id]
		for(var/design_id in node.design_ids)
			hidden_design_ids[design_id] = TRUE
	// This round's hidden techs, and what reveals them.
	var/list/hidden_ids = shuffle(hidden_pool.Copy())
	for(var/i in 1 to min(RND_HIDDEN_PER_ROUND, length(hidden_ids)))
		var/datum/rnd_node/node = hidden_pool[hidden_ids[i]]
		roll_hidden_node(node)
		nodes[node.id] = node
	// A design a normal tech also unlocks isn't secret.
	for(var/id in nodes)
		var/datum/rnd_node/node = nodes[id]
		if(node.hidden)
			continue
		for(var/design_id in node.design_ids)
			hidden_design_ids -= design_id

/// Rolls what reveals a hidden tech this round.
/datum/rnd_registry/proc/roll_hidden_node(datum/rnd_node/node)
	var/list/sources = node.possible_sources.Copy()
	for(var/kind in sources.Copy())
		if(!GLOB.rnd_artifact_kinds[kind])
			problems += "Hidden tech \"[node.id]\" can be revealed by \"[kind]\", which isn't an artifact kind."
			sources -= kind
	if(!length(sources))
		problems += "Hidden tech \"[node.id]\" has nothing that can reveal it."
		sources = list(RND_ARTIFACT_INTEL)
	node.insight_sources = list()
	for(var/i in 1 to min(length(sources), rand(1, 2)))
		node.insight_sources += pick_n_take(sources)
	node.reveal_insight = rand(node.reveal_min, node.reveal_max)

/// Hidden techs get "unknown_N" ids on players' screens, so even their ids don't give them away.
/datum/rnd_registry/proc/assign_public_ids()
	var/count = 0
	for(var/id in node_order)
		var/datum/rnd_node/node = nodes[id]
		if(node.hidden)
			node.public_id = "unknown_[++count]"
			real_ids[node.public_id] = id
		else
			node.public_id = id

/// The real id for an id from a player's screen, or null.
/datum/rnd_registry/proc/real_id(public_id)
	if(!istext(public_id))
		return null
	if(real_ids[public_id])
		return real_ids[public_id]
	var/datum/rnd_node/node = nodes[public_id]
	if(!node || node.hidden)
		return null // Hidden techs are only known by their public ids.
	return public_id

/// A node's full entry for players' screens.
/datum/rnd_registry/proc/node_ui_entry(datum/rnd_node/node)
	var/list/prereqs = list()
	for(var/prereq_id in node.prereq_ids)
		var/datum/rnd_node/prereq = nodes[prereq_id]
		prereqs += prereq.public_id
	var/list/unlocks = list()
	for(var/unlock_id in node.unlock_ids)
		var/datum/rnd_node/unlock = nodes[unlock_id]
		unlocks += unlock.public_id
	return list(
		"id" = node.public_id,
		"name" = node.name,
		"desc" = node.desc,
		"group" = node.group,
		"cost" = node.cost,
		"prereqs" = prereqs,
		"unlocks" = unlocks,
		"designs" = node.design_ids,
		"experiments" = node.experiment_ids,
		"depth" = node.depth,
		"row" = node.row,
		"hidden" = node.hidden,
		"icon" = node.ui_icon,
	)

/// What players see of a hidden tech before it's revealed: its place in the tree, nothing else.
/datum/rnd_registry/proc/node_ui_placeholder(datum/rnd_node/node)
	var/list/entry = node_ui_entry(node)
	entry["name"] = "Unknown"
	entry["desc"] = ""
	entry["group"] = "Unknown"
	entry["cost"] = 0
	entry["icon"] = ""
	entry["designs"] = list()
	entry["experiments"] = list()
	return entry

/// Drops references to things that don't exist and fills in each node's list of the nodes it unlocks.
/datum/rnd_registry/proc/check_nodes()
	for(var/id in nodes)
		var/datum/rnd_node/node = nodes[id]
		for(var/prereq_id in node.prereq_ids.Copy())
			if(!nodes[prereq_id])
				problems += "Tech node \"[id]\" needs \"[prereq_id]\", which doesn't exist."
				node.prereq_ids -= prereq_id
		for(var/design_id in node.design_ids.Copy())
			if(designs[design_id])
				continue
			node.design_ids -= design_id
			if(!is_optional_design(design_id))
				problems += "Tech node \"[id]\" unlocks design \"[design_id]\", which doesn't exist."
		for(var/experiment_id in node.experiment_ids.Copy())
			if(experiments[experiment_id])
				continue
			node.experiment_ids -= experiment_id
			if(!is_optional_experiment(experiment_id))
				problems += "Tech node \"[id]\" needs experiment \"[experiment_id]\", which doesn't exist."
	for(var/id in nodes)
		var/datum/rnd_node/node = nodes[id]
		for(var/prereq_id in node.prereq_ids)
			var/datum/rnd_node/prereq = nodes[prereq_id]
			if(prereq.hidden && !node.hidden)
				problems += "Tech node \"[id]\" needs the hidden tech \"[prereq_id]\"; only hidden techs may."
			prereq.unlock_ids |= id

/// TRUE if a design id belongs to an optional design that was left out because its item doesn't exist here.
/datum/rnd_registry/proc/is_optional_design(design_id)
	for(var/path in subtypesof(/datum/rnd_design))
		var/datum/rnd_design/design = path
		if(initial(design.id) == design_id)
			return initial(design.optional)
	return FALSE

/datum/rnd_registry/proc/is_optional_experiment(experiment_id)
	for(var/path in subtypesof(/datum/rnd_experiment))
		var/datum/rnd_experiment/experiment = path
		if(initial(experiment.id) == experiment_id)
			return initial(experiment.optional)
	return FALSE

/**
 * Sets `depth` and `row` on every node in `node_map` (id -> node) and fills `node_order` and
 * `column_sizes`. Works on any set of nodes, so the unit tests can lay out a made-up tree.
 */
/datum/rnd_registry/proc/layout_nodes(list/node_map)
	var/list/depths = list()
	for(var/id in node_map)
		find_depth(id, node_map, depths, list())
	var/list/columns = list()
	for(var/id in node_map)
		var/datum/rnd_node/node = node_map[id]
		node.depth = depths[id]
		while(length(columns) < node.depth + 1)
			columns += list(list())
		var/list/column = columns[node.depth + 1]
		column += node
	var/list/group_names = GLOB.rnd_group_colors
	node_order = list()
	column_sizes = list()
	for(var/list/column AS in columns)
		for(var/datum/rnd_node/node AS in column)
			if(!length(node.prereq_ids))
				var/group_index = group_names.Find(node.group)
				node.sort_weight = group_index ? group_index : length(group_names) + 1
				continue
			var/row_total = 0
			var/counted = 0
			for(var/prereq_id in node.prereq_ids)
				var/datum/rnd_node/prereq = node_map[prereq_id]
				if(!prereq)
					continue
				row_total += prereq.row
				counted++
			node.sort_weight = counted ? row_total / counted : 0
		sort_column(column)
		for(var/i in 1 to length(column))
			var/datum/rnd_node/node = column[i]
			node.row = i - 1
			node_order += node.id
		column_sizes += length(column)

/// Depth of a node: 0 with no prerequisites, else one more than its deepest prerequisite.
/datum/rnd_registry/proc/find_depth(id, list/node_map, list/depths, list/visiting)
	if(!isnull(depths[id]))
		return depths[id]
	if(visiting[id])
		problems += "Tech node \"[id]\" is part of a prerequisite loop."
		return -1
	var/datum/rnd_node/node = node_map[id]
	if(!node)
		return -1
	visiting[id] = TRUE
	var/deepest = -1
	for(var/prereq_id in node.prereq_ids)
		deepest = max(deepest, find_depth(prereq_id, node_map, depths, visiting))
	visiting -= id
	depths[id] = deepest + 1
	return deepest + 1

/// Insertion sort: by weight, then group, then name. Columns are small.
/datum/rnd_registry/proc/sort_column(list/column)
	for(var/i in 2 to length(column))
		var/datum/rnd_node/current = column[i]
		var/j = i - 1
		while(j >= 1 && node_sorts_after(column[j], current))
			column[j + 1] = column[j]
			j--
		column[j + 1] = current

/datum/rnd_registry/proc/node_sorts_after(datum/rnd_node/first, datum/rnd_node/second)
	if(first.sort_weight != second.sort_weight)
		return first.sort_weight > second.sort_weight
	if(first.group != second.group)
		return sorttext(first.group, second.group) < 0
	return sorttext(first.name, second.name) < 0

/// Data every R&D UI shares: the tree (hidden techs as placeholders), the designs and the experiments.
/datum/rnd_registry/proc/ui_static()
	if(ui_static_cache)
		return ui_static_cache
	var/list/node_data = list()
	for(var/id in node_order)
		var/datum/rnd_node/node = nodes[id]
		node_data += list(node.hidden ? node_ui_placeholder(node) : node_ui_entry(node))
	var/list/design_data = list()
	for(var/id in designs)
		if(hidden_design_ids[id])
			continue
		var/datum/rnd_design/design = designs[id]
		design_data[id] = design.ui_entry()
	var/list/experiment_data = list()
	for(var/id in experiments)
		var/datum/rnd_experiment/experiment = experiments[id]
		experiment_data[id] = list(
			"id" = experiment.id,
			"name" = experiment.name,
			"desc" = experiment.desc,
			"required" = experiment.required,
			"reward" = experiment.point_reward,
		)
	var/list/groups = list()
	for(var/id in node_order)
		var/datum/rnd_node/node = nodes[id]
		if(!node.hidden && !groups[node.group])
			groups[node.group] = GLOB.rnd_group_colors[node.group] || "#8a9199"
	ui_static_cache = list(
		"nodes" = node_data,
		"designs" = design_data,
		"experiments" = experiment_data,
		"groups" = groups,
	)
	return ui_static_cache
