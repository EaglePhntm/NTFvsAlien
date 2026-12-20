// Make the module global registries available before map atoms initialize. This matters for
// vendors that build their product records during Initialize, before the job subsystem may run.
/datum/controller/subsystem/atoms/Initialize()
	initialize_nsfw_data()
	. = ..()
	// Admin_Level is compiled into the world instead of being loaded from a map file.
	nsfw_inject_compiled_admin_level()
	return .
