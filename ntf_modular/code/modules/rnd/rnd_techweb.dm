/*
 * A faction's research: points, researched nodes, known designs and experiment progress.
 *
 * The data lives here, not in any one server: servers make points and keep the web "online". If
 * every server loses power or is destroyed the faction keeps what it has learned, but can't
 * research anything, and its lathes can't print, until a server is running again.
 */
/datum/rnd_techweb
	var/faction
	var/points = RND_STARTING_POINTS
	/// Node id -> TRUE.
	var/list/researched = list()
	/// Design id -> TRUE.
	var/list/designs = list()
	/// Experiment id -> list of keys of the things scanned for it.
	var/list/experiment_progress = list()
	/// Experiment id -> TRUE.
	var/list/completed_experiments = list()
	/// Types scanned so far ("[type]" -> TRUE), for discovery points.
	var/list/scanned_types = list()
	/// Types deconstructed so far ("[type]" -> TRUE): an item kind's points come once.
	var/list/deconstructed_types = list()
	/// Hidden tech id -> TRUE once revealed.
	var/list/revealed = list()
	/// Hidden tech id -> insight gathered toward revealing it.
	var/list/insight = list()
	/// Servers that belong to this web.
	var/list/obj/machinery/rnd/server/servers = list()
	/// Recent events, newest first.
	var/list/research_log = list()
	var/total_points_earned = 0

/datum/rnd_techweb/New(faction)
	src.faction = faction
	var/datum/rnd_registry/registry = get_rnd_registry()
	for(var/id in registry.nodes)
		var/datum/rnd_node/node = registry.nodes[id]
		if(node.starting)
			unlock_node(node)

/// TRUE if at least one of its servers is running.
/datum/rnd_techweb/proc/is_online()
	for(var/obj/machinery/rnd/server/server AS in servers)
		if(server.is_generating())
			return TRUE
	return FALSE

/// Points per second all its servers make together.
/datum/rnd_techweb/proc/point_rate()
	var/list/rates = list()
	for(var/obj/machinery/rnd/server/server AS in servers)
		if(server.is_generating())
			rates += RND_SERVER_POINTS_PER_SECOND * server.points_multiplier
	if(!length(rates))
		return 0
	var/total = 0
	for(var/i in 1 to length(rates))
		total += i == 1 ? rates[i] : rates[i] / 2
	return total

/datum/rnd_techweb/proc/add_points(amount)
	points += amount
	total_points_earned += amount

/// Adds to the log the UIs show. `text` can hold names players typed.
/datum/rnd_techweb/proc/log_event(text)
	research_log.Insert(1, "[worldtime2text()]: [rnd_plain_text(text)]")
	if(length(research_log) > 30)
		research_log.Cut(31)

/datum/rnd_techweb/proc/node_state(id)
	if(!istext(id))
		return RND_NODE_LOCKED
	if(researched[id])
		return RND_NODE_RESEARCHED
	var/datum/rnd_node/node = get_rnd_registry().nodes[id]
	if(!node || (node.hidden && !revealed[id]))
		return RND_NODE_LOCKED
	for(var/prereq_id in node.prereq_ids)
		if(!researched[prereq_id])
			return RND_NODE_LOCKED
	return RND_NODE_AVAILABLE

/// Everything stopping a node from being researched right now, as text. Empty if it can be.
/datum/rnd_techweb/proc/research_blockers(id)
	. = list()
	var/datum/rnd_registry/registry = get_rnd_registry()
	var/datum/rnd_node/node = istext(id) ? registry.nodes[id] : null
	if(!node)
		. += "That research doesn't exist."
		return
	if(researched[id])
		. += "Already researched."
		return
	if(node.hidden && !revealed[id])
		. += "Unknown. Deconstruct artifacts in a destructive analyzer to reveal it."
		return
	if(!is_online())
		. += "No R&D server is running."
	for(var/prereq_id in node.prereq_ids)
		if(!researched[prereq_id])
			var/datum/rnd_node/prereq = registry.nodes[prereq_id]
			. += "Needs [prereq.name]."
	for(var/experiment_id in node.experiment_ids)
		if(!completed_experiments[experiment_id])
			var/datum/rnd_experiment/experiment = registry.experiments[experiment_id]
			. += "Needs the experiment \"[experiment.name]\"."
	if(points < node.cost)
		. += "Needs [node.cost - round(points)] more points."

/// Researches a node if nothing blocks it. TRUE on success.
/datum/rnd_techweb/proc/research_node(id, mob/user)
	if(length(research_blockers(id)))
		return FALSE
	var/datum/rnd_node/node = get_rnd_registry().nodes[id]
	points -= node.cost
	unlock_node(node)
	log_event("[node.name] researched[user ? " by [user.real_name]" : ""].")
	if(user)
		log_game("[key_name(user)] researched [node.name] for [faction] at [AREACOORD(user)].")
	return TRUE

/// Marks a node researched and learns its designs. Doesn't check or charge anything.
/datum/rnd_techweb/proc/unlock_node(datum/rnd_node/node)
	if(node.hidden)
		revealed[node.id] = TRUE
	researched[node.id] = TRUE
	for(var/design_id in node.design_ids)
		designs[design_id] = TRUE

/**
 * Scans something for every unfinished experiment it counts toward, and gives discovery points the
 * first time a kind of thing is scanned. Returns a list of what happened, as plain text: encode it for chat.
 */
/datum/rnd_techweb/proc/scan_target(atom/target)
	. = list()
	var/target_name = rnd_plain_text(target.name)
	var/datum/rnd_registry/registry = get_rnd_registry()
	for(var/experiment_id in registry.experiments)
		if(completed_experiments[experiment_id])
			continue
		var/datum/rnd_experiment/experiment = registry.experiments[experiment_id]
		var/key = experiment.scan_key(target)
		if(!key)
			continue
		var/list/progress = experiment_progress[experiment_id]
		if(!progress)
			progress = list()
			experiment_progress[experiment_id] = progress
		if(key in progress)
			. += "[experiment.name]: already counted."
			continue
		progress += key
		if(length(progress) < experiment.required)
			. += "[experiment.name]: [length(progress)] of [experiment.required]."
			continue
		completed_experiments[experiment_id] = TRUE
		add_points(experiment.point_reward)
		. += "[experiment.name] finished! +[experiment.point_reward] points."
		log_event("Experiment \"[experiment.name]\" finished.")
	var/type_key = "[target.type]"
	if(!scanned_types[type_key])
		scanned_types[type_key] = TRUE
		var/value = discovery_value(target)
		add_points(value)
		. += "New discovery: [target_name]. +[value] points."
	if(!length(.))
		. += "Nothing new learned from [target_name]."

/**
 * Takes an item apart for research: its points the first time its kind is deconstructed, and
 * insight toward this round's hidden techs if it's an artifact. Doesn't delete the item.
 * Returns what happened, as plain text: encode it for chat.
 */
/datum/rnd_techweb/proc/deconstruct_item(obj/item/item)
	. = list()
	var/item_name = rnd_plain_text(item.name)
	var/list/value = rnd_item_value(item)
	if(!value)
		. += "[item_name] has no research value."
		return
	var/type_key = "[item.type]"
	if(!deconstructed_types[type_key])
		deconstructed_types[type_key] = TRUE
		add_points(value[1])
		. += "New data from [item_name]: +[value[1]] points."
	else
		. += "Nothing new in [item_name]."
	var/kind = value[2]
	var/amount = value[3]
	if(!kind || !amount)
		return
	var/datum/rnd_registry/registry = get_rnd_registry()
	var/fed = FALSE
	for(var/id in registry.nodes)
		var/datum/rnd_node/node = registry.nodes[id]
		if(!node.hidden || revealed[id] || !(kind in node.insight_sources))
			continue
		fed = TRUE
		insight[id] += amount
		if(insight[id] < node.reveal_insight)
			. += "Insight into an unknown technology: [insight[id]] of [node.reveal_insight]."
			continue
		revealed[id] = TRUE
		. += "Breakthrough! Revealed: [node.name]."
		log_event("Breakthrough: [node.name] revealed.")
	if(!fed)
		. += "Its [GLOB.rnd_artifact_kinds[kind]] data leads nowhere this time."

/// Points for scanning a kind of thing for the first time.
/datum/rnd_techweb/proc/discovery_value(atom/target)
	if(isxeno(target))
		var/mob/living/carbon/xenomorph/xeno = target
		return 100 + 100 * rnd_xeno_tier_number(xeno.tier)
	if(ishuman(target))
		return 50
	return RND_DISCOVERY_POINTS

/// Copies everything known onto a disk, replacing what was on it.
/datum/rnd_techweb/proc/copy_to_disk(obj/item/disk/rnd_data/disk)
	disk.stored_revealed = revealed.Copy()
	disk.stored_nodes = researched.Copy()
	disk.stored_designs = designs.Copy()
	disk.source_faction = faction

/// Learns everything on a disk this web doesn't know yet. Returns list(new nodes, new designs).
/datum/rnd_techweb/proc/load_from_disk(obj/item/disk/rnd_data/disk)
	var/datum/rnd_registry/registry = get_rnd_registry()
	var/new_nodes = 0
	var/new_designs = 0
	for(var/id in disk.stored_revealed)
		var/datum/rnd_node/hidden_node = registry.nodes[id]
		if(hidden_node?.hidden && !revealed[id])
			revealed[id] = TRUE
			new_nodes++
	for(var/id in disk.stored_nodes)
		var/datum/rnd_node/node = registry.nodes[id]
		if(!node || researched[id])
			continue
		for(var/design_id in node.design_ids)
			if(!designs[design_id])
				new_designs++
		unlock_node(node)
		new_nodes++
	for(var/id in disk.stored_designs)
		if(designs[id] || !registry.designs[id])
			continue
		designs[id] = TRUE
		new_designs++
	if(new_nodes || new_designs)
		log_event("Loaded [new_nodes] research node\s and [new_designs] design\s from a disk[disk.source_faction ? " made by [disk.source_faction]" : ""].")
	return list(new_nodes, new_designs)

/// The web's changing data for the UIs. Kept small: screens work out node states and blockers themselves.
/datum/rnd_techweb/proc/get_ui_data()
	var/datum/rnd_registry/registry = get_rnd_registry()
	var/list/researched_ids = list()
	var/list/revealed_nodes = list()
	var/list/insight_data = list()
	var/list/extra_designs = list()
	for(var/id in registry.node_order)
		var/datum/rnd_node/node = registry.nodes[id]
		if(researched[id])
			researched_ids += node.public_id
		if(!node.hidden)
			continue
		if(revealed[id])
			revealed_nodes[node.public_id] = registry.node_ui_entry(node)
			for(var/design_id in node.design_ids)
				var/datum/rnd_design/design = registry.designs[design_id]
				if(design && registry.hidden_design_ids[design_id])
					extra_designs[design_id] = design.ui_entry()
			continue
		var/list/source_names = list()
		for(var/kind in node.insight_sources)
			source_names += GLOB.rnd_artifact_kinds[kind]
		insight_data[node.public_id] = list(
			"have" = insight[id] || 0,
			"need" = node.reveal_insight,
			"sources" = source_names,
		)
	var/list/known = list()
	for(var/id in designs)
		if(registry.hidden_design_ids[id] && !extra_designs[id])
			var/datum/rnd_design/design = registry.designs[id]
			if(design)
				extra_designs[id] = design.ui_entry() // Learned from a disk.
		known += id
	var/list/progress = list()
	for(var/id in experiment_progress)
		progress[id] = length(experiment_progress[id])
	var/list/completed = list()
	for(var/id in completed_experiments)
		completed += id
	return list(
		"faction" = faction,
		"points" = round(points),
		"rate" = round(point_rate() * 60),
		"online" = is_online(),
		"researched" = researched_ids,
		"known_designs" = known,
		"experiment_progress" = progress,
		"completed_experiments" = completed,
		"revealed" = revealed_nodes,
		"insight" = insight_data,
		"extra_designs" = extra_designs,
		"log" = research_log,
	)
