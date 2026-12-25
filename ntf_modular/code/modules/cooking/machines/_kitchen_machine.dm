/// Shared behaviour of the kitchen machines: they can be unbolted with a wrench and taken apart with a crowbar
/obj/machinery/kitchen_machine
	name = "kitchen machine"
	icon = 'ntf_modular/icons/obj/machines/kitchen.dmi'
	density = TRUE
	anchored = TRUE
	layer = BELOW_OBJ_LAYER
	use_power = IDLE_POWER_USE
	idle_power_usage = 5
	active_power_usage = 500
	coverage = 20
	allow_pass_flags = PASS_LOW_STRUCTURE|PASSABLE|PASS_WALKOVER

/obj/machinery/kitchen_machine/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(
		COMSIG_OBJ_TRY_ALLOW_THROUGH = PROC_REF(can_climb_over),
		COMSIG_FIND_FOOTSTEP_SOUND = TYPE_PROC_REF(/atom/movable, footstep_override),
		COMSIG_TURF_CHECK_COVERED = TYPE_PROC_REF(/atom/movable, turf_cover_check),
	)
	AddElement(/datum/element/connect_loc, connections)
	AddComponent(/datum/component/climbable)

/obj/machinery/kitchen_machine/wrench_act(mob/living/user, obj/item/tool)
	balloon_alert(user, "[anchored ? "un" : ""]securing...")
	tool.play_tool_sound(src, 50)
	if(!do_after(user, 2 SECONDS, TRUE, src, BUSY_ICON_BUILD) || QDELETED(src))
		return TRUE
	setAnchored(!anchored)
	balloon_alert(user, "[anchored ? "" : "un"]secured")
	return TRUE

/obj/machinery/kitchen_machine/crowbar_act(mob/living/user, obj/item/tool)
	if(atom_flags & NODECONSTRUCT)
		return FALSE
	balloon_alert(user, "taking apart...")
	if(!do_after(user, 4 SECONDS, TRUE, src, BUSY_ICON_BUILD) || QDELETED(src))
		return TRUE
	default_deconstruction_crowbar(tool, TRUE)
	return TRUE

/obj/machinery/kitchen_machine/on_deconstruction()
	. = ..()
	if(!length(component_parts))
		new /obj/item/stack/sheet/metal(loc, 5)

/// Working and has power
/obj/machinery/kitchen_machine/proc/has_power()
	return !(machine_stat & (BROKEN|NOPOWER))
