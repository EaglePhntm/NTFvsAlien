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
 * loading. They also wait for shuttles, which wait for interiors in load_template_to_transit().
 *
 * Don't put this in a try block. It would catch that stack trace too and stop the load halfway, and then
 * Master.map_loading stays on: no shuttle, interior or other map can be loaded for the rest of the round.
 */
GLOBAL_VAR_INIT(interior_map_loading, FALSE)

/datum/interior/init_map()
	while(GLOB.interior_map_loading || SSshuttle.loading_shuttle)
		stoplag()
	if(QDELETED(src) || QDELETED(container))
		return
	GLOB.interior_map_loading = TRUE
	..() // If this runs into an error, it still returns here.
	GLOB.interior_map_loading = FALSE
