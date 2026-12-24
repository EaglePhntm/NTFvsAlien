/*
 * Someone injured crash-lands in a small pod.
 * Treat them until they're fully healthy and everyone who worked on them is paid. They then walk off, and the pod leaves.
 * Or, if they're a hostile faction's, put them on an export pad alive to sell them. Their faction is fined for it.
 */

#define PATIENT_PAY 400
#define PATIENT_DEPARTMENT_PAY 400
#define CAPTIVE_PRICE 800
#define CAPTIVE_FINE 300
#define PATIENT_GIVES_UP (20 MINUTES)
/// They wait at least this long after someone last worked on them, so they never walk out on an operation.
#define PATIENT_PATIENCE (10 MINUTES)
/// The clear space the pod needs, out from its middle.
#define POD_CLEARANCE 3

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

/proc/can_crash_pod(turf/candidate)
	var/area/candidate_area = candidate.loc
	if(candidate_area.ceiling >= CEILING_METAL)
		return FALSE
	for(var/turf/nearby AS in RANGE_TURFS(POD_CLEARANCE, candidate))
		if(!is_free_job_turf(nearby) || (locate(/mob/living) in nearby))
			return FALSE
	return TRUE

/// Lands a pod with an injured person in it. Returns them, or null if there was nowhere to land.
/proc/crash_land_patient()
	var/turf/site = SScolony_jobs.find_ground_turf(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(can_crash_pod)), attempts = 3000)
	if(!site)
		return null
	var/obj/docking_port/mobile/pod = SSshuttle.load_template_to_transit(SSmapping.shuttle_templates[SHUTTLE_CRASH_POD])
	if(!pod)
		return null
	var/obj/docking_port/stationary/crash_pod/dock = new(site)
	if(pod.initiate_docking(dock) != DOCKING_SUCCESS)
		pod.jumpToNullSpace()
		qdel(dock, TRUE)
		return null
	var/turf/floor = site
	for(var/turf/open/inside in pod.return_turfs())
		if(!locate(/obj/machinery/door) in inside)
			floor = inside
			break
	playsound(site, 'sound/effects/escape_pod_launch.ogg', 50, TRUE, 20)
	playsound(site, 'sound/effects/meteorimpact.ogg', 60, TRUE, 20)
	var/mob/living/carbon/human/crash_patient/patient = new(floor)
	patient.set_up(pod, dock)
	return patient

/mob/living/carbon/human/crash_patient
	var/obj/docking_port/mobile/pod
	var/obj/docking_port/stationary/dock
	/// Who has worked on them: human -> number of times.
	var/list/helpers = list()
	var/leaving = FALSE
	var/gives_up_at
	var/check_timer

/mob/living/carbon/human/crash_patient/proc/set_up(new_pod, new_dock)
	pod = new_pod
	dock = new_dock
	gives_up_at = world.time + PATIENT_GIVES_UP
	SScolony_jobs.patient = src
	randomize_appearance()
	var/list/outfits = list(
		FACTION_NEUTRAL = /datum/outfit/job/civindep/civilian,
		FACTION_TERRAGOV = /datum/outfit/job/marine/standard,
		FACTION_SOM = /datum/outfit/job/som/militia/standard,
	)
	faction = pickweight(list(FACTION_NEUTRAL = 2, FACTION_TERRAGOV = 1, FACTION_SOM = 1))
	equipOutfit(outfits[faction])
	injure()
	check_timer = addtimer(CALLBACK(src, PROC_REF(check_up)), 10 SECONDS, TIMER_STOPPABLE|TIMER_LOOP)
	var/who = faction == FACTION_NEUTRAL ? "a civilian" : "one of [faction]'s people"
	priority_announce("Mayday, mayday! This is [real_name], [who]. My pod's gone down at [get_area_name(dock)] ([dock.x], [dock.y]). I'm badly hurt and need surgery. Whoever gets me back on my feet will be paid.", "Distress Call", "Emergency channel", sound = 'sound/misc/notice1.ogg')
	mark_colony_job(dock, "medical")
	log_game("[real_name] ([faction]) crash-landed at [AREACOORD(dock)].")

/mob/living/carbon/human/crash_patient/proc/injure()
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

/mob/living/carbon/human/crash_patient/Destroy()
	deltimer(check_timer)
	if(SScolony_jobs.patient == src)
		SScolony_jobs.patient = null
	if(pod)
		// The pod outlives them, until nobody is in it.
		new /datum/pod_departure(pod, dock)
		pod = null
		dock = null
	helpers = null
	return ..()

/mob/living/carbon/human/crash_patient/attackby(obj/item/I, mob/living/user, params)
	if(user.ckey && user.a_intent != INTENT_HARM && !leaving)
		helpers[user]++
		gives_up_at = max(gives_up_at, world.time + PATIENT_PATIENCE)
	return ..()

/// TRUE once nothing is wrong with them any more.
/mob/living/carbon/human/crash_patient/proc/fully_healthy()
	if(stat != CONSCIOUS || getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() > 10)
		return FALSE
	for(var/datum/limb/limb AS in limbs)
		if((limb.limb_status & LIMB_BROKEN) || limb.surgery_open_stage || (locate(/datum/wound/internal_bleeding) in limb.wounds))
			return FALSE
	for(var/datum/internal_organ/organ AS in internal_organs)
		if(organ.damage >= organ.min_bruised_damage)
			return FALSE
	return TRUE

/mob/living/carbon/human/crash_patient/proc/check_up()
	if(leaving)
		return
	if(stat == DEAD)
		if(SScolony_jobs.patient == src)
			SScolony_jobs.patient = null
		if(pod)
			new /datum/pod_departure(pod, dock)
			pod = null
			dock = null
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
		pay_helpers()
		INVOKE_ASYNC(src, PROC_REF(walk_off), "Good as new. Thank you, I'll find my own way from here.")
	else if(world.time > gives_up_at)
		INVOKE_ASYNC(src, PROC_REF(walk_off), "Nobody's coming... I'll have to manage on my own.")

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
		pay_colony_job(helper, round(PATIENT_PAY * helpers[helper] / total), "treating [real_name]")
		paid_factions |= helper.faction
	for(var/helper_faction in paid_factions)
		deposit_to_account(get_department_fund(helper_faction, "Medical"), round(PATIENT_DEPARTMENT_PAY / length(paid_factions)), "Colony Administration", "Treatment of [real_name]", "Colony Works")

/// Gets up, walks away and disappears.
/mob/living/carbon/human/crash_patient/proc/walk_off(line)
	leaving = TRUE
	buckled?.unbuckle_mob(src, TRUE)
	set_resting(FALSE)
	say(line)
	for(var/i in 1 to 12)
		sleep(0.6 SECONDS)
		if(QDELETED(src) || stat == DEAD)
			return
		step(src, get_dir(dock || src, src) || pick(GLOB.cardinals))
	animate(src, alpha = 0, time = 2 SECONDS)
	QDEL_IN(src, 2 SECONDS)

/mob/living/carbon/human/crash_patient/get_export_value()
	return list(50, 0) // As a corpse. sell_captive() handles selling them alive.

/// Sells them alive. Returns TRUE if they were sold.
/mob/living/carbon/human/crash_patient/proc/sell_captive(mob/living/user)
	if(stat == DEAD || leaving || !ishuman(user))
		return FALSE
	var/buyers_want_them = faction == FACTION_NEUTRAL ? (GLOB.faction_to_alignement[user.faction] == ALIGNEMENT_HOSTILE) : can_sell_human_body(src, user.faction)
	if(!buyers_want_them)
		return FALSE
	SSpoints.add_supply_points(user.faction, CAPTIVE_PRICE)
	SSpoints.export_history += new /datum/export_report(CAPTIVE_PRICE, "[real_name] (captive)", user.faction, 0)
	transfer_between_accounts(get_requisitions_fund(user.faction), get_or_create_account(user), CAPTIVE_PRICE * SELLER_SHARE, "Seller's share for [real_name]", "Export Pad")
	to_chat(user, span_notice("(N-UI) Transaction: You've been paid [CAPTIVE_PRICE * SELLER_SHARE]c: Seller share."))
	user.playsound_local(user, 'sound/effects/perk_unlock.ogg', 60)

	var/datum/money_account/fined = get_department_fund(faction, COMMAND_DEPARTMENT)
	if(fined)
		withdraw_from_account(fined, min(CAPTIVE_FINE, fined.money), "Insurance", "Fine for the capture of [real_name]", "[faction] High Command")
	priority_announce("[real_name] of [faction] has been captured and sold by [user.faction].", "Distress Call Lost", "Emergency channel")
	log_game("[key_name(user)] sold the crash patient [real_name] ([faction]).")
	qdel(src)
	return TRUE

/// Waits until a pod is empty, then has it leave.
/datum/pod_departure
	var/obj/docking_port/mobile/pod
	var/obj/docking_port/stationary/dock

/datum/pod_departure/New(new_pod, new_dock)
	pod = new_pod
	dock = new_dock
	addtimer(CALLBACK(src, PROC_REF(try_leave)), 30 SECONDS)

/datum/pod_departure/proc/try_leave()
	if(!QDELETED(pod))
		for(var/turf/inside AS in pod.return_turfs())
			for(var/mob/living/occupant in inside.GetAllContents())
				addtimer(CALLBACK(src, PROC_REF(try_leave)), 30 SECONDS)
				return
		playsound(pod.loc, 'sound/effects/escape_pod_launch.ogg', 50, TRUE, 20)
		pod.jumpToNullSpace()
	if(!QDELETED(dock))
		qdel(dock, TRUE)
	qdel(src)

#undef PATIENT_PAY
#undef PATIENT_DEPARTMENT_PAY
#undef CAPTIVE_PRICE
#undef CAPTIVE_FINE
#undef PATIENT_GIVES_UP
#undef PATIENT_PATIENCE
#undef POD_CLEARANCE
#undef SELLER_SHARE
