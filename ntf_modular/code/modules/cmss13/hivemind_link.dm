/// Whether the hivemind carries speech: it takes a living ruler, or else a hive core.
/datum/hive_status/proc/can_speak_hivemind()
	if(living_xeno_ruler)
		return TRUE
	if(!is_cm_hive_allowed()) // There are no cores to fall back on.
		return TRUE
	for(var/obj/structure/xeno/cm/pylon/core/core in GLOB.xeno_structures_by_hive[hivenumber])
		return TRUE
	return FALSE
