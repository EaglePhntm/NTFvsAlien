// Repair work that turns up around the ground map. Only what's made here pays, and only once.

#define POTHOLE_PAY 60
#define FAULT_PAY 50
#define LIGHT_PAY 20

/datum/controller/subsystem/colony_jobs/proc/make_maintenance_work()
	if(prob(35) && length(potholes) < MAX_POTHOLES)
		var/turf/road = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_pothole)), road_turfs)
		if(road)
			new /obj/structure/pothole(road)
	if(prob(35) && length(faults) < MAX_FAULTS)
		make_fault()
	if(prob(35) && length(broken_lights) < MAX_JOB_LIGHTS)
		break_light()

/// TRUE for people with any engineering or construction training. Anyone else is slower at repairs and paid half.
/proc/is_trained_repairer(mob/living/user)
	return user.skills.getRating(SKILL_CONSTRUCTION) >= SKILL_CONSTRUCTION_METAL || user.skills.getRating(SKILL_ENGINEER) >= SKILL_ENGINEER_METAL

/proc/repair_time(mob/living/user, base_time)
	return is_trained_repairer(user) ? base_time : base_time * 2.5

/proc/pay_repair(mob/living/user, amount, purpose)
	return pay_colony_job(user, is_trained_repairer(user) ? amount : amount / 2, purpose)

// ---- Potholes ----

/proc/is_road_turf(turf/checked)
	return istype(checked, /turf/open/urban/street) || istype(checked, /turf/open/floor/plating/ground/desertdam/asphalt)

/proc/can_have_pothole(turf/candidate)
	if((locate(/mob/living) in candidate) || (locate(/obj/structure) in candidate))
		return FALSE
	return can_open_mine(get_mine_turf(candidate))

/// A hole in the road. Anyone who runs over it falls into the mine. Fill it with a shovel.
/obj/structure/pothole
	name = "pothole"
	desc = "The road has caved in here. Walk, don't run. It can be filled in with a shovel."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "pothole"
	anchored = TRUE
	density = FALSE
	layer = LOW_OBJ_LAYER
	resistance_flags = RESIST_ALL
	/// The way back up from the mine.
	var/obj/structure/pothole_rubble/rubble

/obj/structure/pothole/Initialize(mapload)
	. = ..()
	if(!is_road_turf(loc))
		name = "sinkhole"
		desc = "The ground has caved in here. Walk, don't run. It can be filled in with a shovel."
	SScolony_jobs.potholes += src
	var/turf/below = get_mine_turf(loc)
	if(can_open_mine(below))
		open_mine_around(below)
		rubble = new(below, src)
	var/static/list/connections = list(COMSIG_ATOM_ENTERED = PROC_REF(on_entered))
	AddElement(/datum/element/connect_loc, connections)
	post_colony_job(src, capitalize(name), JOB_REPAIR, "Fill it in with a shovel. Walk near it, don't run.", POTHOLE_PAY)
	addtimer(CALLBACK(SScolony_jobs, TYPE_PROC_REF(/datum/controller/subsystem/colony_jobs, send_drone), src), 2 SECONDS)

/obj/structure/pothole/Destroy()
	SScolony_jobs.potholes -= src
	QDEL_NULL(rubble)
	return ..()

/obj/structure/pothole/proc/on_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	var/mob/living/faller = arrived
	if(!istype(faller) || !rubble || faller.throwing || faller.buckled || faller.mob_size >= MOB_SIZE_BIG)
		return
	if(faller.m_intent == MOVE_INTENT_WALK && !faller.lying_angle)
		return
	INVOKE_ASYNC(src, PROC_REF(drop_mob), faller)

/obj/structure/pothole/proc/drop_mob(mob/living/faller)
	if(QDELETED(src) || QDELETED(faller) || faller.loc != loc)
		return
	faller.visible_message(span_danger("[faller] falls into [src]!"), span_userdanger("The ground gives way and you fall into the dark!"))
	faller.forceMove(rubble.loc)
	faller.Paralyze(3 SECONDS)
	faller.apply_damage(15, BRUTE, blocked = 0, updating_health = TRUE)
	playsound(faller, 'sound/effects/meteorimpact.ogg', 25, TRUE)

/obj/structure/pothole/attackby(obj/item/I, mob/living/user, params)
	if(!istype(I, /obj/item/tool/shovel))
		return ..()
	var/obj/item/tool/shovel/shovel = I
	if(shovel.folded || user.do_actions)
		return TRUE
	balloon_alert(user, "filling...")
	playsound(src, SFX_RUSTLE, 25, TRUE)
	if(!do_after(user, repair_time(user, 8 SECONDS), NONE, src, BUSY_ICON_BUILD) || QDELETED(src))
		return TRUE
	user.visible_message(span_notice("[user] fills in [src]."))
	pay_repair(user, POTHOLE_PAY, "filling in a [name]")
	qdel(src)
	return TRUE

/obj/structure/pothole_rubble
	name = "collapsed road"
	desc = "A slope of broken asphalt under a hole in the ceiling. You could climb out."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "rubble"
	anchored = TRUE
	density = FALSE
	resistance_flags = RESIST_ALL
	var/obj/structure/pothole/hole

/obj/structure/pothole_rubble/Initialize(mapload, obj/structure/pothole/new_hole)
	. = ..()
	hole = new_hole

/obj/structure/pothole_rubble/Destroy()
	hole = null
	return ..()

/obj/structure/pothole_rubble/proc/climb_out(mob/living/user)
	if(user.do_actions || !do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_GENERIC) || !hole)
		return
	// Step out beside the hole, not back into it.
	var/turf/exit = hole.loc
	for(var/turf/nearby AS in RANGE_TURFS(1, hole))
		if(nearby != hole.loc && is_free_job_turf(nearby) && !(locate(/obj/structure/pothole) in nearby))
			exit = nearby
			break
	user.forceMove(exit)
	user.visible_message(span_notice("[user] climbs out of [hole]."))

/obj/structure/pothole_rubble/interact(mob/living/user)
	climb_out(user)

/obj/structure/pothole_rubble/attack_alien(mob/living/carbon/xenomorph/xeno_attacker, damage_amount, damage_type, armor_type, effects, armor_penetration, isrightclick)
	climb_out(xeno_attacker)

// ---- Faults ----

/// Something broken that takes one tool, or some material, to fix.
/obj/structure/maintenance_fault
	name = "fault"
	icon = 'ntf_modular/icons/misc.dmi'
	anchored = TRUE
	density = FALSE
	resistance_flags = RESIST_ALL
	layer = ABOVE_OBJ_LAYER
	/// Tool behaviour that fixes it. If it has none, it takes material instead.
	var/fix_tool
	var/obj/item/stack/fix_material
	var/material_needed = 0
	/// What to call that much of it.
	var/material_name
	/// Whether Colony Works sends a drone to wait here.
	var/sends_drone = TRUE
	var/pay = FAULT_PAY
	var/repair_name = "a repair"
	var/job_category = JOB_REPAIR

/// What the job board says about it.
/obj/structure/maintenance_fault/proc/get_job_details()
	return "It needs [fix_tool ? "a [fix_tool]" : "[material_needed] [material_name]"]."

/obj/structure/maintenance_fault/Initialize(mapload)
	. = ..()
	if(z == SScolony_jobs.mine_z)
		SScolony_jobs.mine_faults += src
	else if(is_mainship_level(z))
		SScolony_jobs.ship_work += src
	else
		SScolony_jobs.faults += src
	post_colony_job(src, capitalize(name), job_category, get_job_details(), pay)
	if(sends_drone)
		addtimer(CALLBACK(SScolony_jobs, TYPE_PROC_REF(/datum/controller/subsystem/colony_jobs, send_drone), src), 2 SECONDS)

/obj/structure/maintenance_fault/Destroy()
	SScolony_jobs.faults -= src
	SScolony_jobs.mine_faults -= src
	SScolony_jobs.ship_work -= src
	return ..()

/obj/structure/maintenance_fault/attackby(obj/item/I, mob/living/user, params)
	var/obj/item/stack/material = I
	if(fix_tool ? I.tool_behaviour != fix_tool : !istype(material, fix_material))
		return ..()
	if(user.do_actions)
		return TRUE
	if(!fix_tool && material.get_amount() < material_needed)
		balloon_alert(user, "need [material_needed]")
		return TRUE
	balloon_alert(user, "repairing...")
	if(fix_tool)
		I.play_tool_sound(src)
	if(!do_after(user, repair_time(user, 6 SECONDS), NONE, src, BUSY_ICON_BUILD) || QDELETED(src))
		return TRUE
	if(!fix_tool && !material.use(material_needed))
		return TRUE
	user.visible_message(span_notice("[user] repairs [src]."))
	on_fixed()
	pay_repair(user, pay, repair_name)
	qdel(src)
	return TRUE

/obj/structure/maintenance_fault/proc/on_fixed()
	return

/obj/structure/maintenance_fault/leak
	name = "leaking pipe"
	desc = "Steam hisses out of a loose joint. A wrench would tighten it."
	icon_state = "leaky_pipe"
	alpha = 140
	fix_tool = TOOL_WRENCH
	repair_name = "fixing a leaking pipe"

/obj/structure/maintenance_fault/wiring
	name = "frayed wiring"
	desc = "The insulation has worn away and it's sparking. It needs new cable."
	icon_state = "electricity"
	fix_material = /obj/item/stack/cable_coil
	material_needed = 5
	material_name = "lengths of cable"
	repair_name = "replacing frayed wiring"

/obj/structure/maintenance_fault/apc
	name = "tripped breaker"
	desc = "The breaker in this APC has tripped, and the area has no power. A multitool would reset it."
	icon_state = "electricity"
	fix_tool = TOOL_MULTITOOL
	repair_name = "resetting an APC breaker"
	var/obj/machinery/power/apc/apc

/obj/structure/maintenance_fault/apc/Initialize(mapload, obj/machinery/power/apc/new_apc)
	. = ..()
	apc = new_apc
	pixel_x = apc.pixel_x
	pixel_y = apc.pixel_y
	RegisterSignal(apc, COMSIG_QDELETING, PROC_REF(apc_deleted))
	apc.operating = FALSE
	apc.update()
	apc.update_appearance()

/obj/structure/maintenance_fault/apc/Destroy()
	apc = null
	return ..()

/obj/structure/maintenance_fault/apc/proc/apc_deleted()
	SIGNAL_HANDLER
	qdel(src)

/obj/structure/maintenance_fault/apc/on_fixed()
	apc.operating = TRUE
	apc.update()
	apc.update_appearance()

/// The direction of a wall next to this turf, or 0.
/proc/adjacent_wall_dir(turf/candidate)
	for(var/direction in GLOB.cardinals)
		if(isclosedturf(get_step(candidate, direction)))
			return direction
	return 0

/// TRUE for an indoor floor with a wall next to it.
/proc/can_have_wall_fault(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(!istype(candidate, /turf/open/floor) || istype(candidate, /turf/open/floor/plating/ground) || (candidate_area.outside && candidate_area.ceiling == CEILING_NONE))
		return FALSE
	return !!adjacent_wall_dir(candidate) && !(locate(/obj/structure/maintenance_fault) in candidate)

/// Puts a leak or frayed wiring against the wall next to this turf.
/proc/make_wall_fault(turf/spot)
	var/fault_type = pick(/obj/structure/maintenance_fault/leak, /obj/structure/maintenance_fault/wiring)
	var/obj/structure/maintenance_fault/fault = new fault_type(spot)
	switch(adjacent_wall_dir(spot))
		if(NORTH)
			fault.pixel_y = 20
		if(SOUTH)
			fault.pixel_y = -20
		if(EAST)
			fault.pixel_x = 20
		if(WEST)
			fault.pixel_x = -20
	return fault

/datum/controller/subsystem/colony_jobs/proc/make_fault()
	if(prob(30))
		var/list/candidates = list()
		for(var/obj/machinery/power/apc/apc AS in GLOB.apcs_list)
			if(apc.z == ground_z && apc.operating && !(apc.machine_stat & (BROKEN|MAINT)) && !(apc.area?.area_flags & (MARINE_BASE|NEAR_FOB)))
				candidates += apc
		if(length(candidates))
			var/obj/machinery/power/apc/chosen = pick(candidates)
			new /obj/structure/maintenance_fault/apc(chosen.loc, chosen)
		return
	var/turf/spot = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_wall_fault)))
	if(spot)
		make_wall_fault(spot)

// ---- Lights ----

/datum/controller/subsystem/colony_jobs/proc/break_light()
	var/list/candidates = list()
	for(var/obj/machinery/light/light in GLOB.nightfall_toggleable_lights)
		if(light.z == ground_z && light.status == LIGHT_OK)
			candidates += light
	if(!length(candidates))
		return
	var/obj/machinery/light/chosen = pick(candidates)
	chosen.broken(TRUE)
	broken_lights += chosen
	var/obj/item/light_bulb/bulb = chosen.light_type
	post_colony_job(chosen, "Broken light", JOB_REPAIR, "It needs a new [initial(bulb.name)].", LIGHT_PAY)

/obj/machinery/light/Destroy()
	SScolony_jobs?.broken_lights -= src
	return ..()

/obj/machinery/light/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(status == LIGHT_OK && (src in SScolony_jobs.broken_lights))
		SScolony_jobs.broken_lights -= src
		close_colony_job(src)
		pay_repair(user, LIGHT_PAY, "replacing a broken light")

#undef POTHOLE_PAY
#undef FAULT_PAY
#undef LIGHT_PAY
