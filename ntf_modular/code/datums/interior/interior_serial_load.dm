/*
 * Fix: dozens of "We started maploading while we were already maploading. You doing something odd?"
 * stack traces at round start.
 *
 * Every vehicle with an interior (tanks, the transport truck, ...) loads its interior map one tick after
 * it's created, from /datum/interior/proc/init_map(). At round start that's several at once. Map loading
 * pauses itself (CHECK_TICK) to spread the work over ticks, so the loads interleave. Each time one
 * resumes while another is part-way through, SSatoms.set_tracked_initalized() logs that stack trace (51
 * of them in one local round). The loads still finish, but they're all running at once and the log is
 * flooded.
 *
 * This makes interiors load one at a time: each waits until the previous interior's map has finished
 * loading.
 */
GLOBAL_VAR_INIT(interior_map_loading, FALSE)

/datum/interior/init_map()
	while(GLOB.interior_map_loading)
		stoplag()
	if(QDELETED(src) || QDELETED(container))
		return
	GLOB.interior_map_loading = TRUE
	try
		..()
	catch(var/exception/error)
		GLOB.interior_map_loading = FALSE
		throw error
	GLOB.interior_map_loading = FALSE
