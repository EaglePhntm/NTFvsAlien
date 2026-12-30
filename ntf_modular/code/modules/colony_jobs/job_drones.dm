/*
 * Small unmanned ground vehicles that Colony Works sends to its bigger repair jobs. One waits next to the job, lights it up and says what it needs.
 * It has no tools of its own, so the repair, and the pay, are left to whoever turns up.
 * The ones that collect things are in courier_drones.dm.
 * Under the open sky they come down in a pod. Anywhere else they teleport in. They leave the same way.
 */

/// Drones out at once.
#define MAX_JOB_DRONES 4
/// How long the pod's shadow shows before it lands.
#define DRONE_POD_WARNING (3 SECONDS)
#define DRONE_POD_FALL (0.6 SECONDS)

/datum/controller/subsystem/colony_jobs
	var/list/job_drones = list()

/// Sends a drone to stand next to a job, if there's one to spare and room for it.
/datum/controller/subsystem/colony_jobs/proc/send_drone(obj/structure/job)
	if(QDELETED(job) || length(job_drones) >= MAX_JOB_DRONES)
		return
	var/turf/spot = find_drone_spot(job)
	if(!spot)
		return
	new /obj/structure/job_drone(null, job, spot)

/// A free turf next to the job that a drone can stand on without being in the way of a mob, a door or a ladder.
/proc/find_drone_spot(obj/structure/job)
	var/turf/job_turf = get_turf(job)
	var/list/spots = list()
	for(var/turf/spot AS in RANGE_TURFS(1, job_turf))
		if(spot == job_turf || !is_free_job_turf(spot) || !job_turf.Adjacent(spot))
			continue
		if((locate(/mob/living) in spot) || (locate(/obj/machinery) in spot))
			continue
		var/blocked = FALSE
		for(var/obj/structure/thing in spot)
			if(!istype(thing, /obj/structure/flora)) // Grass and bushes are fine.
				blocked = TRUE
				break
		if(!blocked)
			spots += spot
	return length(spots) ? pick(spots) : null

/obj/structure/job_drone
	name = "utility UGV"
	desc = "A small unmanned ground vehicle with a claw arm, sent by Colony Works. It drives itself."
	icon = 'icons/obj/unmanned_vehicles.dmi'
	icon_state = "light_uv"
	color = list(2,0,0, 0,1.65,0, 0,0,0.6) // Hazard yellow, bright enough for the dark sprite.
	anchored = TRUE
	density = FALSE
	max_integrity = 100
	/// What it's waiting for someone to repair.
	var/obj/structure/job
	/// Whether it came down in a pod, and leaves in one.
	var/uses_pod = FALSE
	var/leaving = FALSE

/obj/structure/job_drone/Initialize(mapload, obj/structure/new_job, turf/spot)
	. = ..()
	SScolony_jobs.job_drones += src
	name = "[initial(name)] [rand(100, 999)]"
	icon_state = pick("light_uv", "medium_uv") // On wheels or on tracks.
	update_appearance(UPDATE_OVERLAYS)
	job = new_job
	if(!spot || !is_needed())
		return INITIALIZE_HINT_QDEL
	if(job)
		RegisterSignal(job, COMSIG_QDELETING, PROC_REF(job_done))
	var/area/spot_area = spot.loc
	uses_pod = spot_area.outside && spot_area.ceiling == CEILING_NONE
	if(uses_pod)
		new /obj/effect/temp_visual/drone_pod(spot)
	addtimer(CALLBACK(src, PROC_REF(arrive), spot), uses_pod ? DRONE_POD_WARNING + DRONE_POD_FALL : 1 SECONDS)

/obj/structure/job_drone/Destroy()
	SScolony_jobs.job_drones -= src
	job = null
	return ..()

/obj/structure/job_drone/update_overlays()
	. = ..()
	. += mutable_appearance(icon, "claw", appearance_flags = RESET_COLOR|KEEP_APART)

/obj/structure/job_drone/deconstruct(disassembled = TRUE, mob/living/blame_mob)
	if(loc)
		new /obj/effect/decal/cleanable/blood/gibs/robot(loc)
		do_sparks(3, TRUE, src)
	return ..()

/obj/structure/job_drone/examine(mob/user)
	. = ..()
	if(job)
		. += span_notice("Its screen reads: \"[job_line()]\"")

/obj/structure/job_drone/interact(mob/living/user)
	if(job && !leaving)
		say(job_line())
	return TRUE

/// FALSE once there's nothing to wait for.
/obj/structure/job_drone/proc/is_needed()
	return !QDELETED(job)

/obj/structure/job_drone/proc/arrive(turf/spot)
	if(!is_needed())
		qdel(src)
		return
	forceMove(spot)
	setDir(job ? get_cardinal_dir(src, job) : SOUTH)
	set_light(3, 1, LIGHT_COLOR_YELLOW)
	if(!uses_pod)
		do_sparks(3, TRUE, src)
	say(job_line())

/// What the job needs, in the drone's words.
/obj/structure/job_drone/proc/job_line()
	var/obj/structure/maintenance_fault/fault = job
	var/needs = "a shovel"
	if(istype(fault))
		needs = fault.fix_tool ? "a [fault.fix_tool]" : "[fault.material_needed] [fault.material_name]"
	return "Assigned to [job.name]. It needs [needs]. This unit can't use tools, so whoever repairs it gets paid."

/obj/structure/job_drone/proc/job_done()
	SIGNAL_HANDLER
	job = null
	if(leaving || QDELETED(src))
		return
	leaving = TRUE
	if(!loc) // It hasn't arrived yet.
		qdel(src)
		return
	addtimer(CALLBACK(src, PROC_REF(leave)), 3 SECONDS)

/obj/structure/job_drone/proc/leave(line = "Job closed. Unit departing.")
	say(line)
	if(uses_pod)
		new /obj/effect/temp_visual/drone_pod/leaving(loc)
	else
		do_sparks(3, TRUE, src)
	animate(src, alpha = 0, time = 0.5 SECONDS)
	QDEL_IN(src, 0.5 SECONDS)

/// The pod a drone comes down in. It's only for show, and doesn't hurt anyone.
/obj/effect/temp_visual/drone_pod
	name = "drone pod"
	icon = 'icons/obj/supplypods.dmi'
	icon_state = "supplypod_falling"
	layer = ABOVE_ALL_MOB_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	pixel_x = -16
	pixel_z = 300
	alpha = 0
	randomdir = FALSE
	duration = DRONE_POD_WARNING + DRONE_POD_FALL + 1 SECONDS

/obj/effect/temp_visual/drone_pod/Initialize(mapload)
	. = ..()
	move_pod()

/obj/effect/temp_visual/drone_pod/proc/move_pod()
	var/obj/effect/abstract/ripple/shadow = new(loc, DRONE_POD_WARNING)
	QDEL_IN(shadow, DRONE_POD_WARNING + DRONE_POD_FALL)
	addtimer(CALLBACK(src, PROC_REF(land)), DRONE_POD_WARNING)

/obj/effect/temp_visual/drone_pod/proc/land()
	alpha = 255
	animate(src, pixel_z = 0, time = DRONE_POD_FALL, easing = QUAD_EASING|EASE_IN)
	animate(alpha = 0, time = 0.6 SECONDS)
	addtimer(CALLBACK(src, PROC_REF(thud)), DRONE_POD_FALL)

/obj/effect/temp_visual/drone_pod/proc/thud()
	playsound(src, 'sound/effects/meteorimpact.ogg', 20, TRUE)

/obj/effect/temp_visual/drone_pod/leaving
	pixel_z = 0
	alpha = 255
	duration = 1.5 SECONDS

/obj/effect/temp_visual/drone_pod/leaving/move_pod()
	playsound(src, 'sound/effects/escape_pod_launch.ogg', 20, TRUE)
	animate(src, pixel_z = 300, alpha = 0, time = 1.4 SECONDS, easing = QUAD_EASING|EASE_IN)

#undef MAX_JOB_DRONES
#undef DRONE_POD_WARNING
#undef DRONE_POD_FALL
