/*
 * Work for the colonists and other non-combat roles that aren't medics, miners or engineers.
 * - Messes to clean up (maids), broken service robots (roboticists), strange readings (scientists) and patrols (guards), indoors.
 * - Old ruins to dig up (archaeologists) and neglected graves to look after (chaplains), outdoors.
 * - Drones that collect meals, medicine and other goods, or ask for music and surveys (courier_drones.dm).
 * Anyone can do any of it, except patrols.
 */

#define MAX_CHORES 5
#define MESS_PAY 25
#define ROBOT_PAY 100
#define READING_PAY 80
#define PATROL_PAY 40
#define DIG_PAY 80
#define GRAVE_PAY 60

/datum/controller/subsystem/colony_jobs
	var/list/chores = list()

/// TRUE for an indoor floor that nothing is standing on. Some maps only give their rooms a ceiling, and never say that they're indoors.
/proc/can_have_indoor_job(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(!istype(candidate, /turf/open/floor) || istype(candidate, /turf/open/floor/plating/ground) || candidate_area.ceiling >= CEILING_UNDERGROUND)
		return FALSE
	if(candidate_area.outside && candidate_area.ceiling == CEILING_NONE)
		return FALSE
	return !(locate(/obj/structure) in candidate) && !(locate(/obj/machinery) in candidate) && !(locate(/mob/living) in candidate)

/datum/controller/subsystem/colony_jobs/proc/find_indoor_turf()
	return find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_indoor_job)), attempts = 1500)

/datum/controller/subsystem/colony_jobs/proc/make_civilian_work()
	make_courier_work()
	if(prob(45) && length(chores) < MAX_CHORES)
		var/turf/spot = find_indoor_turf()
		if(spot)
			var/chore_type = pickweight(list(
				/obj/structure/maintenance_fault/chore/mess = 4,
				/obj/structure/maintenance_fault/chore/robot = 2,
				/obj/structure/maintenance_fault/chore/reading = 2,
				/obj/structure/maintenance_fault/chore/checkpoint = 2,
			))
			new chore_type(spot)
	if(prob(15) && !(locate(/obj/structure/maintenance_fault/chore/dig_site) in chores))
		var/turf/spot = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_dig_site)))
		if(spot)
			new /obj/structure/maintenance_fault/chore/dig_site(spot)
	if(prob(15) && !(locate(/obj/structure/maintenance_fault/chore/grave) in chores))
		var/turf/spot = find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_have_dig_site)))
		if(spot)
			new /obj/structure/maintenance_fault/chore/grave(spot)

/// TRUE for bare ground under the open sky.
/proc/can_have_dig_site(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(!istype(candidate, /turf/open/ground) && !istype(candidate, /turf/open/floor/plating/ground))
		return FALSE
	if(istype(candidate, /turf/open/floor/plating/ground/desertdam/asphalt) || candidate_area.ceiling >= CEILING_METAL)
		return FALSE
	return !(locate(/obj/structure) in candidate) && !(locate(/mob/living) in candidate)

/// Says something, walks away (from something, if given) and disappears.
/mob/living/proc/leave_colony(line, atom/away_from)
	buckled?.unbuckle_mob(src, TRUE)
	set_resting(FALSE)
	say(line)
	for(var/i in 1 to 12)
		sleep(0.6 SECONDS)
		if(QDELETED(src) || stat == DEAD)
			return
		step(src, (away_from && get_dir(away_from, src)) || pick(GLOB.cardinals))
	animate(src, alpha = 0, time = 2 SECONDS)
	QDEL_IN(src, 2 SECONDS)

// ---- Chores ----

/obj/structure/maintenance_fault/chore
	sends_drone = FALSE
	job_category = JOB_CHORE
	/// If set, any of these will do instead of a tool or material.
	var/list/fix_items

/obj/structure/maintenance_fault/chore/get_job_details()
	return desc

/obj/structure/maintenance_fault/chore/Initialize(mapload)
	. = ..()
	if(src in SScolony_jobs.faults)
		SScolony_jobs.faults -= src
		SScolony_jobs.chores += src

/obj/structure/maintenance_fault/chore/Destroy()
	SScolony_jobs.chores -= src
	return ..()

/// Does the job and pays for it, whoever they are.
/obj/structure/maintenance_fault/chore/proc/finish(mob/living/user)
	user.visible_message(span_notice("[user] finishes with [src]."))
	pay_colony_job(user, pay, repair_name)
	qdel(src)

/obj/structure/maintenance_fault/chore/attackby(obj/item/I, mob/living/user, params)
	if(!length(fix_items))
		return ..()
	for(var/item_type in fix_items)
		if(!istype(I, item_type))
			continue
		if(!user.do_actions && do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD) && !QDELETED(src))
			finish(user)
		return TRUE
	return ..()

/obj/structure/maintenance_fault/chore/mess
	name = "filthy mess"
	desc = "A mop, soap, a rag or space cleaner would shift it."
	icon = 'icons/effects/blood.dmi'
	icon_state = "vomit_1"
	layer = LOW_OBJ_LAYER
	pay = MESS_PAY
	repair_name = "cleaning up a mess"
	fix_items = list(/obj/item/tool/mop, /obj/item/tool/soap, /obj/item/reagent_containers/glass/rag, /obj/item/reagent_containers/spray/cleaner)

/obj/structure/maintenance_fault/chore/mess/Initialize(mapload)
	. = ..()
	icon_state = "vomit_[rand(1, 4)]"

/obj/structure/maintenance_fault/chore/robot
	name = "broken service robot"
	desc = "It twitches and beeps, but goes nowhere."
	icon = 'icons/obj/aibots.dmi'
	icon_state = "cleanbot0"
	pay = ROBOT_PAY
	repair_name = "repairing a service robot"
	/// What's left to do, in order.
	var/list/steps = list(TOOL_SCREWDRIVER, TOOL_WIRECUTTER, TOOL_MULTITOOL, TOOL_WRENCH)

/obj/structure/maintenance_fault/chore/robot/get_job_details()
	return "It needs a [english_list(steps)], in that order."

/obj/structure/maintenance_fault/chore/robot/examine(mob/user)
	. = ..()
	switch(steps[1])
		if(TOOL_SCREWDRIVER)
			. += span_notice("Its panel needs unscrewing.")
		if(TOOL_WIRECUTTER)
			. += span_notice("The burnt wires need cutting out.")
		if(TOOL_MULTITOOL)
			. += span_notice("Its controller needs resetting with a multitool.")
		if(TOOL_WRENCH)
			. += span_notice("Its wheels need tightening with a wrench.")

/obj/structure/maintenance_fault/chore/robot/attackby(obj/item/I, mob/living/user, params)
	if(I.tool_behaviour != steps[1])
		return ..()
	if(user.do_actions)
		return TRUE
	I.play_tool_sound(src)
	if(!do_after(user, repair_time(user, 3 SECONDS), NONE, src, BUSY_ICON_BUILD) || QDELETED(src))
		return TRUE
	steps.Cut(1, 2)
	if(length(steps))
		balloon_alert(user, "[length(steps)] step\s left")
		return TRUE
	playsound(src, 'sound/machines/ping.ogg', 25)
	finish(user)
	return TRUE

/obj/structure/maintenance_fault/chore/reading
	name = "strange reading"
	desc = "The air shimmers here. A multitool, a health analyzer or a motion detector could record it."
	icon = 'icons/effects/effects.dmi'
	icon_state = "shieldsparkles"
	alpha = 160
	pay = READING_PAY
	repair_name = "studying a strange reading"

/obj/structure/maintenance_fault/chore/reading/attackby(obj/item/I, mob/living/user, params)
	if(I.tool_behaviour != TOOL_MULTITOOL && !istype(I, /obj/item/healthanalyzer) && !istype(I, /obj/item/attachable/motiondetector))
		return ..()
	if(user.do_actions)
		return TRUE
	balloon_alert(user, "recording...")
	var/study_time = user.skills.getRating(SKILL_MEDICAL) >= SKILL_MEDICAL_PRACTICED || is_trained_repairer(user) ? 12 SECONDS : 25 SECONDS
	if(do_after(user, study_time, NONE, src, BUSY_ICON_GENERIC) && !QDELETED(src))
		finish(user)
	return TRUE

/obj/structure/maintenance_fault/chore/checkpoint
	name = "patrol checkpoint"
	desc = "Security and CMB check in here on their rounds. It takes police training."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "checkpoint"
	pay = PATROL_PAY
	repair_name = "patrolling the colony"

/obj/structure/maintenance_fault/chore/checkpoint/interact(mob/living/user)
	if(user.do_actions)
		return
	if(user.skills.getRating(SKILL_POLICE) < SKILL_POLICE_FLASH)
		balloon_alert(user, "police only")
		return
	if(do_after(user, 3 SECONDS, NONE, src, BUSY_ICON_GENERIC) && !QDELETED(src))
		finish(user)
	return TRUE

/obj/structure/maintenance_fault/chore/dig_site
	name = "dig site"
	desc = "Something old is buried here. It can be dug up with a shovel."
	icon = 'ntf_modular/icons/misc.dmi'
	icon_state = "dig_site"
	layer = LOW_OBJ_LAYER
	pay = DIG_PAY
	repair_name = "digging up a relic"
	var/layers_left = 3

/obj/structure/maintenance_fault/chore/dig_site/examine(mob/user)
	. = ..()
	. += span_notice("[layers_left] layer\s of soil to go.")

/obj/structure/maintenance_fault/chore/dig_site/attackby(obj/item/I, mob/living/user, params)
	var/obj/item/tool/shovel/shovel = I
	if(!istype(shovel))
		return ..()
	if(shovel.folded || user.do_actions)
		return TRUE
	while(layers_left)
		playsound(src, SFX_RUSTLE, 25, TRUE)
		if(!do_after(user, 5 SECONDS, NONE, src, BUSY_ICON_BUILD) || QDELETED(src))
			return TRUE
		layers_left--
		if(layers_left)
			balloon_alert(user, "[layers_left] layer\s left")
	finish(user)
	return TRUE

/// Chaplains know the words. Anybody else needs a holy book.
/obj/structure/maintenance_fault/chore/grave
	name = "neglected grave"
	desc = "Weeds have grown over it, and nobody has said a word here in years. A few from a chaplain, or out of a holy book, would do."
	icon = 'icons/obj/structures/prop/mainship.dmi'
	icon_state = "gravestone1"
	layer = OBJ_LAYER
	pay = GRAVE_PAY
	repair_name = "looking after a grave"
	fix_items = list(/obj/item/storage/bible)

/obj/structure/maintenance_fault/chore/grave/Initialize(mapload)
	. = ..()
	icon_state = "gravestone[rand(1, 3)]"

/obj/structure/maintenance_fault/chore/grave/interact(mob/living/user)
	if(user.do_actions)
		return
	if(!istype(user.job, /datum/job/survivor/chaplain))
		balloon_alert(user, "needs a holy book!")
		return
	user.visible_message(span_notice("[user] pulls the weeds from [src] and says a few words."))
	if(do_after(user, 8 SECONDS, NONE, src, BUSY_ICON_GENERIC) && !QDELETED(src))
		finish(user)
	return TRUE

#undef MAX_CHORES
#undef MESS_PAY
#undef ROBOT_PAY
#undef READING_PAY
#undef PATROL_PAY
#undef DIG_PAY
#undef GRAVE_PAY
