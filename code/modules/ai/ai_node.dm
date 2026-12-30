//The node with a physical presence on the map; mainly exists as a actual object to be able to be highlighted easily for easy debugging and viewing purposes
//It also holds the datum ai_node, containing getter procs and handle info like weights

/obj/effect/ai_node //A effect that has a ai_node datum in it, used by AIs to pathfind over long distances as well as knowing what's happening at it
	name = "AI Node"
	icon = 'icons/effects/landmarks_static.dmi'
	icon_state = "ai_node" //Pure white 'X' with word "AI" beneath
	anchored = TRUE //No pulling those nodes yo
	atom_flags = SHUTTLE_IMMUNE
	#ifdef TESTING
	invisibility = 0
	#else
	invisibility = INVISIBILITY_ABSTRACT
	#endif
	/// static id counter for all nodes
	var/static/id_counter = 0
	/// A unique id for this node
	var/unique_id
	///Assoc list of adjacent landmark nodes by dir
	var/list/adjacent_nodes = list()
	///Which cell of GLOB.ai_nodes_by_cell we are listed in
	var/cell_key

	///List of weights for scoring stuff happening here; ultilizes "identifiers" to differentiate different kinds of AI types looking at the same node.
	var/list/weights = list(
		IDENTIFIER_XENO = list(NODE_LAST_VISITED = 0),
		IDENTIFIER_ZOMBIE = list(NODE_LAST_VISITED = 0),
		IDENTIFIER_HUMAN = list(NODE_LAST_VISITED = 0),
		)

/obj/effect/ai_node/Initialize(mapload)
	..()
	GLOB.all_nodes += src
	unique_id = id_counter++
	update_cell()
	return INITIALIZE_HINT_LATELOAD

/obj/effect/ai_node/LateInitialize()
	make_adjacents()

/obj/effect/ai_node/Moved(atom/old_loc, movement_dir, forced = FALSE, list/old_locs)
	. = ..()
	if(cell_key)
		update_cell()

///Lists us in the cell we are standing in, so nearby nodes can be found without looking through all of them
/obj/effect/ai_node/proc/update_cell()
	leave_cell()
	cell_key = AI_NODE_CELL_KEY(AI_NODE_CELL(x), AI_NODE_CELL(y), z)
	LAZYADD(GLOB.ai_nodes_by_cell[cell_key], src)

///Takes us off the list of the cell we were in
/obj/effect/ai_node/proc/leave_cell()
	if(!cell_key)
		return
	GLOB.ai_nodes_by_cell[cell_key] -= src
	cell_key = null

///Returns every ai node on center's level that is within MAX_NODE_RANGE of it, and some that are a bit further. Unordered.
/proc/get_ai_nodes_near(atom/center)
	. = list()
	var/cell_x = AI_NODE_CELL(center.x)
	var/cell_y = AI_NODE_CELL(center.y)
	var/center_z = center.z
	for(var/checked_x in cell_x - 1 to cell_x + 1)
		for(var/checked_y in cell_y - 1 to cell_y + 1)
			var/list/nodes = GLOB.ai_nodes_by_cell[AI_NODE_CELL_KEY(checked_x, checked_y, center_z)]
			if(length(nodes))
				. += nodes

/proc/cmp_ai_node_id(obj/effect/ai_node/a, obj/effect/ai_node/b)
	return a.unique_id - b.unique_id

/// Serialize nodes information
/obj/effect/ai_node/proc/serialize()
	. = list()
	.["unique_id"] = unique_id
	.["x"] = x
	.["y"] = y
	.["z"] = z
	.["connected_nodes_id"] = list()
	for(var/key in adjacent_nodes)
		var/obj/effect/ai_node/connected_node = adjacent_nodes[key]
		.["connected_nodes_id"] += connected_node.unique_id

///Adds to the specific weight of a specific identifier of this node
/obj/effect/ai_node/proc/increment_weight(identifier, name, amount)
	weights[identifier][name] += amount

///Sets the specific weight of a specific identifier of this node
/obj/effect/ai_node/proc/set_weight(identifier, name, amount)
	weights[identifier][name] = amount

/obj/effect/ai_node/Destroy()
	GLOB.all_nodes[unique_id + 1] = null
	leave_cell()
	//Remove our reference to self from nearby adjacent node's adjacent nodes
	for(var/obj/effect/ai_node/node AS in GLOB.all_nodes)
		if(!node || node.z != z)
			continue
		for(var/direction in node.adjacent_nodes)
			if(node.adjacent_nodes[direction] != src)
				continue
			node.make_adjacents()
			break
	adjacent_nodes.Cut()
	return ..()

/**
 * A proc that gets the "best" adjacent node in src based on score
 * The score is calculated by what weights are inside of the list/weight_modifiers
 * The highest number after multiplying each list/weight by the ones in the above parameter will be the node that's chosen; any nodes that have the same score won't override that node
 * Generally the number that the weight has before being multiplied by weight modifiers is the "user friendly" edition; NODE_LAST_VISITED represents in deciseconds the time before
 * the node has been visited by a particular thing, while something like NODE_ENEMY_COUNT represents the amount of enemies
 * Parameter call example
 * GetBestAdjNode(list(NODE_LAST_VISITED = -1), IDENTIFIER_XENO)
 * Returns an adjacent node that was last visited; when a AI chose to visit a node, it will set NODE_LAST_VISITED to world.time
 */
/obj/effect/ai_node/proc/get_best_adj_node(list/weight_modifiers, identifier)
	//No weight modifiers, return a adjacent random node
	if(!length(weight_modifiers) || !identifier)
		return adjacent_nodes[pick(adjacent_nodes)]

	var/obj/effect/ai_node/node_to_return
	var/current_best_node_score = -INFINITY
	var/current_score = 0
	for(var/direction in adjacent_nodes) //We keep a score for the nodes and see which one is best
		var/obj/effect/ai_node/node = adjacent_nodes[direction]
		if(QDELETED(node)) //TODO: This shouldn't be happening in the first place, but there seems to be some issue with adjacency logic that means it is happening sometimes when a node is deleted
			adjacent_nodes -= node
			continue
		current_score = 0
		for(var/weight in weight_modifiers)
			current_score += NODE_GET_VALUE_OF_WEIGHT(identifier, node, weight) * weight_modifiers[weight]

		if(current_score >= current_best_node_score)
			current_best_node_score = current_score
			node_to_return = node

	if(node_to_return)
		return node_to_return
	return adjacent_nodes[pick(adjacent_nodes)]

///Clears the adjacencies of src and repopulates it, it will consider nodes "adjacent" to src should it be less 15 turfs away
/obj/effect/ai_node/proc/make_adjacents(bypass_diagonal_check = FALSE)
	adjacent_nodes = list()
	//Oldest node first: when two nodes are as good as each other, the newer one is kept
	for(var/obj/effect/ai_node/node AS in sortTim(get_ai_nodes_near(src), GLOBAL_PROC_REF(cmp_ai_node_id)))
		if(node == src || get_dist(src, node) > MAX_NODE_RANGE || (!bypass_diagonal_check && !Adjacent(node) && ISDIAGONALDIR(get_dir(src, node))))
			continue
		if(get_dist(src, adjacent_nodes["[get_dir(src, node)]"]) < get_dist(src, node))
			continue
		if(!is_in_line_of_sight(get_turf(node)))
			continue
		adjacent_nodes["[get_dir(src, node)]"] = node
		node.adjacent_nodes["[get_dir(node, src)]"] = src

///Returns true if the turf in argument is in line of sight
/obj/effect/ai_node/proc/is_in_line_of_sight(turf/target_loc)
	var/turf/turf_to_check = get_turf(src)

	while(turf_to_check != target_loc)
		if(turf_to_check.density || !can_cross_lava_turf(turf_to_check))
			return FALSE
		turf_to_check = get_step(turf_to_check, get_dir(turf_to_check, target_loc))

	return TRUE

/obj/effect/ai_node/debug //A debug version of the AINode; makes it visible to allow for easy var editing
	icon_state = "x6" //Pure white 'X' with black borders
	color = "#ffffff"
	invisibility = 0
