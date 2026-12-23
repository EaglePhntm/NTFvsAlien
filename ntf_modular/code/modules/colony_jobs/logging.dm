// Trees that grow on open grass.

/// The map never has more job trees than this.
#define MAX_JOB_TREES 40

/datum/controller/subsystem/colony_jobs
	var/list/trees = list()

/// TRUE for grass with no structures, walls or people in the 3x3 around it.
/proc/can_grow_tree(turf/candidate)
	if(!istype(candidate, /turf/open/ground/grass) || istype(candidate, /turf/open/ground/grass/beach))
		return FALSE
	for(var/turf/nearby AS in RANGE_TURFS(1, candidate))
		if(nearby.density || (locate(/obj/structure) in nearby) || (locate(/obj/machinery) in nearby) || (locate(/mob/living) in nearby))
			return FALSE
	return TRUE

/datum/controller/subsystem/colony_jobs/proc/grow_trees(amount)
	for(var/i in 1 to min(amount, MAX_JOB_TREES - length(trees)))
		var/turf/spot = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_grow_tree)), grass_turfs)
		if(!spot)
			return
		var/obj/structure/flora/tree/jungle/small/tree = new(spot)
		tree.name = "tree"
		tree.desc = "A young tree. Chop it down and sell the logs at an export pad."
		trees += tree
		RegisterSignal(tree, COMSIG_QDELETING, PROC_REF(tree_removed))
		CHECK_TICK

/datum/controller/subsystem/colony_jobs/proc/tree_removed(datum/source)
	SIGNAL_HANDLER
	trees -= source

/obj/item/grown/log/get_export_value()
	return list(LOG_VALUE, 0)

#undef MAX_JOB_TREES
