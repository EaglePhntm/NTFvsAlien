/*
 * One or more injured people crash-land in a small pod and call for help on the colony radio, once. After that they're on the job board.
 * Treat them until they're fully healthy and everyone who worked on them is paid. They then walk off.
 * Or, if they're a hostile faction's, put them on an export pad alive to sell them. Their faction is fined for it.
 * The pod leaves after a while, and takes along anyone nobody came for.
 */

#define PATIENT_PAY 400
/// Added to PATIENT_PAY for each extra condition they have.
#define COMPLICATION_PAY 100
#define PATIENT_DEPARTMENT_PAY 400
#define CAPTIVE_PRICE 800
#define CAPTIVE_FINE 300
/// How long the pod stays, and how long they wait for help.
#define POD_STAY (20 MINUTES)
/// They wait at least this long after someone last worked on them, so they never walk out on an operation.
#define PATIENT_PATIENCE (10 MINUTES)
#define MAX_POD_PATIENTS 3
/// The chance that they come down in the outerlands.
#define OUTER_PATIENT_CHANCE 35
/// How long the pod's shadow shows before it lands.
#define POD_WARNING (3 SECONDS)

/datum/map_template/shuttle/crash_pod
	shuttle_id = SHUTTLE_CRASH_POD
	name = "Crash Pod"

/area/shuttle/crash_pod
	name = "Crashed Pod"

/obj/docking_port/mobile/crash_pod
	name = "crashed pod"
	id = SHUTTLE_CRASH_POD
	dir = WEST
	dwidth = 2
	width = 5
	height = 4
	area_type = /area/shuttle/crash_pod

/obj/docking_port/stationary/crash_pod
	name = "pod crash site"
	id = "crash_pod_site"
	dir = WEST
	dwidth = 2
	width = 5
	height = 4

/// TRUE if a pod fits with its door here. It flattens plants, and needs room to walk out to the east.
/proc/can_crash_pod(turf/candidate)
	if(candidate.x <= 3 || candidate.x >= world.maxx || candidate.y <= 2 || candidate.y > world.maxy - 2)
		return FALSE
	for(var/turf/spot AS in block(candidate.x - 3, candidate.y - 2, candidate.z, candidate.x + 1, candidate.y + 2))
		var/area/spot_area = spot.loc
		if(spot_area.ceiling >= CEILING_METAL || !is_free_job_turf(spot, crush_plants = spot.x <= candidate.x) || (locate(/mob/living) in spot))
			return FALSE
	return TRUE

/// Lands a pod with injured people in it. Returns the landing, or null if there was nowhere to land.
/proc/crash_land_patients(amount = pickweight(list("1" = 70, "2" = 22, "3" = 8)))
	var/obj/docking_port/mobile/pod = SSshuttle.load_template_to_transit(SSmapping.shuttle_templates[SHUTTLE_CRASH_POD])
	if(!pod)
		return null
	var/turf/site
	var/list/landing_ground = length(SScolony_jobs.outer_turfs) && prob(OUTER_PATIENT_CHANCE) ? SScolony_jobs.outer_turfs : SScolony_jobs.ground_turfs
	for(var/i in 1 to 5)
		var/turf/target = SScolony_jobs.find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_crash_pod)), landing_ground, attempts = 3000, thorough = TRUE)
		if(!target)
			break
		for(var/turf/spot AS in block(target.x - 3, target.y - 2, target.z, target.x, target.y + 2))
			QDEL_IN(new /obj/effect/abstract/ripple(spot, POD_WARNING), POD_WARNING)
		sleep(POD_WARNING)
		if(can_crash_pod(target)) // Nobody walked into its shadow.
			site = target
			break
	if(!site)
		pod.jumpToNullSpace()
		return null
	var/obj/docking_port/stationary/crash_pod/dock = new(site)
	var/place = get_area_name(site) // The pod brings its own area with it.
	if(pod.initiate_docking(dock) != DOCKING_SUCCESS)
		pod.jumpToNullSpace()
		qdel(dock, TRUE)
		return null
	playsound(site, 'sound/effects/escape_pod_launch.ogg', 50, TRUE, 20)
	playsound(site, 'sound/effects/meteorimpact.ogg', 60, TRUE, 20)
	return new /datum/crash_landing(pod, dock, place, clamp(text2num("[amount]"), 1, MAX_POD_PATIENTS))

/// A crashed pod and the people who came down in it.
/datum/crash_landing
	var/obj/docking_port/mobile/pod
	var/obj/docking_port/stationary/dock
	var/list/mob/living/carbon/human/crash_patient/patients = list()
	/// The name of the area they came down in.
	var/place
	var/leaves_at

/datum/crash_landing/New(new_pod, new_dock, new_place, amount)
	pod = new_pod
	dock = new_dock
	place = new_place
	leaves_at = world.time + POD_STAY
	SScolony_jobs.crash_landings += src
	var/list/floors = list()
	for(var/turf/open/inside in pod.return_turfs())
		if(!locate(/obj/machinery/door) in inside)
			floors += inside
	var/faction = pickweight(list(FACTION_NEUTRAL = 2, FACTION_TERRAGOV = 1, FACTION_SOM = 1))
	for(var/i in 1 to amount)
		var/mob/living/carbon/human/crash_patient/patient = new(length(floors) ? pick_n_take(floors) : dock.loc)
		patients += patient
		patient.set_up(src, faction)
	post_colony_job(dock, "Injured in a crashed pod", JOB_PATIENT, "[amount == 1 ? "One person needs" : "[amount] people need"] treatment or surgery until they're fully healthy. Pays [PATIENT_PAY]c for each, and more for complicated cases.", PATIENT_PAY, leaves_at, TRUE)
	call_for_help()
	addtimer(CALLBACK(src, PROC_REF(check_pod)), 30 SECONDS)

/datum/crash_landing/Destroy()
	SScolony_jobs.crash_landings -= src
	if(dock)
		close_colony_job(dock)
	for(var/mob/living/carbon/human/crash_patient/patient AS in patients)
		patient.landing = null
	patients = null
	pod = null
	dock = null
	return ..()

/// Whoever is still waiting for help calls for it on the colony radio.
/datum/crash_landing/proc/call_for_help()
	var/list/waiting = list()
	for(var/mob/living/carbon/human/crash_patient/patient AS in patients)
		if(!length(patient.helpers) && patient.stat != DEAD)
			waiting += patient
	if(!length(waiting) || QDELETED(dock))
		return
	var/mob/living/carbon/human/crash_patient/patient = waiting[1]
	var/whose = patient.faction == FACTION_NEUTRAL ? "the colony" : patient.faction
	var/others = length(waiting) > 1 ? ", with [length(waiting) - 1] more of us aboard" : ""
	colony_radio(patient.real_name, "Mayday, this is [patient.real_name], [patient.patient_job] for [whose][others]. [patient.personality.distress] We're down at [place] ([dock.x], [dock.y]) and need treatment. There's pay for it. The pod takes off again in [DisplayTimeText(leaves_at - world.time)].", dock.loc)
	log_game("[length(waiting)] crash patient\s ([patient.faction]) called for help from [AREACOORD(dock)].")

/// Leaves once the time is up and nobody but patients who gave up is aboard.
/datum/crash_landing/proc/check_pod()
	if(QDELETED(pod))
		qdel(src)
		return
	if(world.time >= leaves_at)
		var/list/passengers = list()
		for(var/mob/living/carbon/human/crash_patient/patient AS in patients)
			if(!patient.leaving && patient.can_give_up() && pod.shuttle_areas[get_area(patient)])
				passengers += patient
		if(shuttle_leaves_for_good(pod, passengers))
			qdel(src)
			return
	if(!has_open_cases())
		close_colony_job(dock)
	addtimer(CALLBACK(src, PROC_REF(check_pod)), 30 SECONDS)

/// Whether anyone who came with this pod still needs treatment.
/datum/crash_landing/proc/has_open_cases()
	for(var/mob/living/carbon/human/crash_patient/patient AS in patients)
		if(!patient.leaving && patient.stat != DEAD)
			return TRUE
	return FALSE

/mob/living/carbon/human/crash_patient
	is_colony_npc = TRUE
	var/datum/crash_landing/landing
	var/leaving = FALSE
	/// Who has worked on them: human -> number of times.
	var/list/helpers = list()
	var/gives_up_at
	var/check_timer
	/// What treating them is worth.
	var/pay = PATIENT_PAY

/mob/living/carbon/human/crash_patient/proc/set_up(datum/crash_landing/new_landing, new_faction)
	landing = new_landing
	gives_up_at = world.time + POD_STAY
	become_someone(new_faction)
	injure()
	check_timer = addtimer(CALLBACK(src, PROC_REF(check_up)), 10 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)

/mob/living/carbon/human/crash_patient/proc/injure(complicated = prob(40))
	var/list/zones = list(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_CHEST)
	for(var/i in 1 to 2)
		var/datum/limb/broken = get_limb(pick_n_take(zones))
		broken.fracture()
	var/datum/limb/bleeding = get_limb(pick(zones))
	bleeding.add_internal_bleeding()
	var/datum/internal_organ/organ = get_organ_slot(pick(ORGAN_SLOT_LIVER, ORGAN_SLOT_LUNGS, ORGAN_SLOT_KIDNEYS))
	organ?.take_damage(20, TRUE)
	adjustBruteLoss(35)
	adjustFireLoss(15)
	set_resting(TRUE)
	if(complicated)
		add_complication(pickweight(list("shrapnel" = 30, "infection" = 25, "head injury" = 20, "poisoning" = 20, "embryo" = 5)))

/// Gives them something else to deal with, and makes treating them pay more.
/mob/living/carbon/human/crash_patient/proc/add_complication(complication)
	pay += COMPLICATION_PAY
	switch(complication)
		if("shrapnel")
			for(var/i in 1 to 3)
				var/obj/item/shard/shrapnel/shrapnel = new(loc)
				shrapnel.embed_into(src, pick(BODY_ZONE_CHEST, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG), TRUE)
		if("infection")
			var/datum/limb/infected = get_limb(pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
			infected.germ_level = INFECTION_LEVEL_TWO
		if("head injury")
			var/datum/limb/head = get_limb(BODY_ZONE_HEAD)
			head.fracture()
			var/datum/internal_organ/eyes = get_organ_slot(ORGAN_SLOT_EYES)
			eyes?.take_damage(15, TRUE)
			adjustBrainLoss(30)
		if("poisoning")
			adjustToxLoss(25)
			reagents.add_reagent(/datum/reagent/toxin, 15)
		if("embryo")
			new /obj/item/alien_embryo(src)
	log_game("Crash patient [real_name] has a complication: [complication].")

/mob/living/carbon/human/crash_patient/Destroy()
	deltimer(check_timer)
	for(var/obj/item/alien_embryo/embryo in src) // It updates their HUD on its way out, so it has to go first.
		qdel(embryo)
	if(landing)
		landing.patients -= src
		landing = null
	helpers = null
	return ..()

/// TRUE if nobody has worked on them lately and they've waited long enough.
/mob/living/carbon/human/crash_patient/proc/can_give_up()
	return world.time >= gives_up_at

/mob/living/carbon/human/crash_patient/attackby(obj/item/I, mob/living/user, params)
	if(user.ckey && user.a_intent != INTENT_HARM && !leaving)
		if(!length(helpers) && stat == CONSCIOUS)
			say(personality.helped)
		helpers[user]++
		gives_up_at = max(gives_up_at, world.time + PATIENT_PATIENCE)
	return ..()

/mob/living/carbon/human/crash_patient/proc/walk_off(line)
	leaving = TRUE
	INVOKE_ASYNC(src, TYPE_PROC_REF(/mob/living, leave_colony), line, landing?.dock)

/// TRUE once nothing is wrong with them any more.
/mob/living/carbon/human/crash_patient/proc/fully_healthy()
	if(stat != CONSCIOUS || getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() > 10)
		return FALSE
	for(var/datum/limb/limb AS in limbs)
		if((limb.limb_status & (LIMB_BROKEN|LIMB_NECROTIZED)) || limb.germ_level >= INFECTION_LEVEL_ONE || limb.surgery_open_stage || (locate(/datum/wound/internal_bleeding) in limb.wounds))
			return FALSE
	if(length(embedded_objects) || (locate(/obj/item/alien_embryo) in src))
		return FALSE
	for(var/datum/internal_organ/organ AS in internal_organs)
		if(organ.damage >= organ.min_bruised_damage)
			return FALSE
	return TRUE

/mob/living/carbon/human/crash_patient/proc/check_up()
	if(leaving)
		return
	if(stat == DEAD)
		if(landing)
			landing.patients -= src
			landing = null
		deltimer(check_timer)
		return
	// They hold on until someone gets to them, but don't get better on their own.
	if(getOxyLoss() > 20)
		setOxyLoss(20)
	if(getToxLoss() > 30)
		setToxLoss(30)
	if(get_blood_volume() < BLOOD_VOLUME_OKAY)
		set_blood_volume(BLOOD_VOLUME_OKAY)
	if(fully_healthy())
		leaving = TRUE // First, so that nobody can be paid twice.
		pay_helpers()
		walk_off(personality.healed)
	else if(can_give_up() && !landing?.pod?.shuttle_areas[get_area(src)]) // The pod takes them if they're still in it.
		walk_off(personality.gave_up)

/mob/living/carbon/human/crash_patient/proc/pay_helpers()
	var/total = 0
	var/list/paid_factions = list()
	for(var/mob/living/carbon/human/helper in helpers)
		if(!QDELETED(helper))
			total += helpers[helper]
	if(!total)
		// Healed by a machine or by drugs in the air, so pay whoever is with them.
		for(var/mob/living/carbon/human/carer in view(7, src))
			if(carer.ckey && carer.stat == CONSCIOUS && carer != src)
				helpers[carer] = 1
				total++
		if(!total)
			return
	for(var/mob/living/carbon/human/helper in helpers)
		if(QDELETED(helper))
			continue
		pay_colony_job(helper, round(pay * helpers[helper] / total), "treating [real_name]")
		paid_factions |= helper.faction
	for(var/helper_faction in paid_factions)
		deposit_to_account(get_department_fund(helper_faction, "Medical"), round(PATIENT_DEPARTMENT_PAY / length(paid_factions)), "Colony Administration", "Treatment of [real_name]", "Colony Works")

/mob/living/carbon/human/crash_patient/get_export_value()
	return list(50, 0) // As a corpse. sell_captive() handles selling them alive.

/// Sells them alive. Returns TRUE if they were sold.
/mob/living/carbon/human/crash_patient/proc/sell_captive(mob/living/user)
	if(stat == DEAD || leaving || !ishuman(user))
		return FALSE
	var/buyers_want_them = faction == FACTION_NEUTRAL ? (GLOB.faction_to_alignement[user.faction] == ALIGNEMENT_HOSTILE) : can_sell_human_body(src, user.faction)
	if(!buyers_want_them)
		return FALSE
	var/credited = SSpoints.add_supply_points(user.faction, CAPTIVE_PRICE, FALSE, TRUE)
	SSpoints.export_history += new /datum/export_report(credited, "[real_name] (captive)", user.faction, 0)
	if(transfer_between_accounts(get_requisitions_fund(user.faction), get_or_create_account(user), CAPTIVE_PRICE * SELLER_SHARE, "Seller's share for [real_name]", "Export Pad"))
		to_chat(user, span_notice("(N-UI) Transaction: You've been paid [CAPTIVE_PRICE * SELLER_SHARE]c: Seller share."))
		user.playsound_local(user, 'sound/effects/perk_unlock.ogg', 60)

	var/datum/money_account/fined = get_department_fund(faction, COMMAND_DEPARTMENT)
	if(fined)
		withdraw_from_account(fined, min(CAPTIVE_FINE, fined.money), "Insurance", "Fine for the capture of [real_name]", "[faction] High Command")
	colony_radio("Emergency Dispatch", "[real_name] of [faction] has been captured and sold by [user.faction].[fined ? " [faction] has been fined for failing to protect them." : ""]")
	log_game("[key_name(user)] sold the crash patient [real_name] ([faction]).")
	qdel(src)
	return TRUE

#undef PATIENT_PAY
#undef COMPLICATION_PAY
#undef PATIENT_DEPARTMENT_PAY
#undef CAPTIVE_PRICE
#undef CAPTIVE_FINE
#undef POD_STAY
#undef MAX_POD_PATIENTS
#undef POD_WARNING
#undef OUTER_PATIENT_CHANCE
#undef PATIENT_PATIENCE
#undef SELLER_SHARE
