/*
 * Portable generators that power nearby machines (the mobile_power component) had a broken
 * handler for "a machine was bolted or unbolted". Global signals pass the signal subsystem as the
 * first argument, and the handler didn't expect it: it read the subsystem as the machine and the
 * machine as the bolted state. So every time any machine was bolted or unbolted while one of these
 * generators existed, it threw a runtime error, and generators never started powering machines
 * bolted down near them after they were set up.
 *
 * This replaces the handler with one that takes the arguments in the right order.
 */

/datum/component/mobile_power/glob_anchor_changed(datum/source, obj/machinery/machine, anchorstate)
	SIGNAL_HANDLER
	if(!anchorstate || !istype(machine))
		return
	var/obj/machinery/power/port_gen/generator = parent
	if(generator.z != machine.z)
		return
	if(get_dist(generator, machine) > size)
		return
	if(machine in machines_to_power)
		return
	LAZYADD(machines_to_power, machine)
	RegisterSignal(machine, COMSIG_OBJ_SETANCHORED, PROC_REF(obj_anchor_changed))
	if(active)
		RegisterSignal(machine, COMSIG_MACHINERY_POWERED, PROC_REF(powered))
		RegisterSignal(machine, COMSIG_MACHINERY_USE_POWER, PROC_REF(use_power))

#if defined(UNIT_TESTS)
/// Bolting or unbolting a machine doesn't break portable generators.
/datum/unit_test/mobile_power_anchor_signal

/datum/unit_test/mobile_power_anchor_signal/Run()
	var/obj/machinery/power/port_gen/generator = allocate(/obj/machinery/power/port_gen/pacman/mobile_power)
	var/datum/component/mobile_power/power = generator.GetComponent(/datum/component/mobile_power)
	TEST_ASSERT(power, "The mobile generator has no mobile_power component")
	var/obj/machinery/researchcomp/console = allocate(/obj/machinery/researchcomp, locate(run_loc_floor_bottom_left.x + 1, run_loc_floor_bottom_left.y, run_loc_floor_bottom_left.z))
	console.setAnchored(FALSE)
	console.setAnchored(TRUE)
	TEST_ASSERT(console in power.machines_to_power, "A machine bolted down next to the generator isn't powered by it")
#endif
