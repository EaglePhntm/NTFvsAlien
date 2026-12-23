// Make the module global registries available before map atoms initialize. This matters for
// vendors that build their product records during Initialize, before the job subsystem may run.
/datum/controller/subsystem/atoms/Initialize()
	initialize_nsfw_data()
	initialize_nsfw_resin_build_menu()
	. = ..()
	return .
