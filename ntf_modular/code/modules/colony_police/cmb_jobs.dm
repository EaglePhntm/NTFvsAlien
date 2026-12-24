// The Colonial Marshals: the colony's police, working for the Colonial Militia.

#define CMB_ACCESS list(ACCESS_ICC_PREP, ACCESS_ICC_SECURITY, ACCESS_ICC_CARGO, ACCESS_ICC_TADPOLE, ACCESS_MARINE_BRIG, ACCESS_MARINE_MEDBAY, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_SECURITY, ACCESS_CIVILIAN_MEDICAL, ACCESS_CIVILIAN_RESEARCH, ACCESS_CIVILIAN_ENGINEERING, ACCESS_CIVILIAN_LOGISTICS)

/datum/skills/cmb
	name = "CMB Deputy"
	unarmed = SKILL_UNARMED_MP
	melee_weapons = SKILL_MELEE_TRAINED
	combat = SKILL_COMBAT_DEFAULT
	pistols = SKILL_PISTOLS_TRAINED
	police = SKILL_POLICE_MP
	engineer = SKILL_ENGINEER_ENGI //to hack airlocks so they're never stuck in a room.
	medical = SKILL_MEDICAL_NOVICE

/datum/skills/cmb/investigator
	name = "CMB Investigator"
	medical = SKILL_MEDICAL_PRACTICED

/datum/skills/cmb/marshal
	name = "CMB Marshal"
	leadership = SKILL_LEAD_TRAINED

/datum/job/icc/security
	supervisors = "the CMB Marshal and the CM Commander"
	access = CMB_ACCESS
	minimal_access = CMB_ACCESS
	skills_type = /datum/skills/cmb
	display_order = JOB_DISPLAY_ORDER_SECURITY_OFFICER
	selection_color = "#ffeeee"
	job_flags = JOB_FLAG_LATEJOINABLE|JOB_FLAG_ROUNDSTARTJOINABLE|JOB_FLAG_ALLOWS_PREFS_GEAR|JOB_FLAG_PROVIDES_BANK_ACCOUNT|JOB_FLAG_ADDTOMANIFEST|JOB_FLAG_PROVIDES_SQUAD_HUD|JOB_FLAG_CAN_SEE_ORDERS|JOB_FLAG_OVERRIDELATEJOINSPAWN
	jobworth = list(
		/datum/job/xenomorph = LARVA_POINTS_REGULAR,
		/datum/job/som/squad/veteran = VETERAN_POINTS_REGULAR,
	)

/datum/job/icc/security/get_spawn_message_information(mob/M)
	. = ..()
	. += separator_hr("[span_role_header("<b>Policing the colony</b>")]")
	. += {"You are the colony's police. Investigate crimes, and arrest people instead of shooting them where you can.
Your <b>wanted list tablet</b> shows who is wanted, and edits security records. Use it on someone to open their record.
Your <b>taser</b> fires prongs on wires. Hold down fire while they're stuck in someone to wear them out, and alt-click it to pull them back. Holding it for too long sets people on fire.
A <b>forensic scanner</b> finds fingerprints, fibers and blood, and matches them against the records.
Talk to the other marshals with <b>[RADIO_TOKEN_CMB]</b> on your headset."}

/datum/job/icc/security/after_spawn(mob/living/new_mob, mob/M, latejoin = FALSE)
	. = ..()
	if(!ishuman(new_mob) || !SSmapping.configs[GROUND_MAP].environment_traits[MAP_COLD])
		return
	var/mob/living/carbon/human/marshal = new_mob
	if(marshal.head)
		qdel(marshal.head)
	marshal.equip_to_slot_or_del(new /obj/item/clothing/head/ushanka(marshal), SLOT_HEAD)

/// Starts them at the colony's police station. Few maps have a spot marked for them, so this finds one.
/datum/job/icc/security/return_spawn_turf()
	if(length(GLOB.spawns_by_job[type]))
		return pick(GLOB.spawns_by_job[type])
	var/static/list/offices
	if(!offices)
		offices = find_police_offices()
		// Some maps bolt the station's doors, which would shut in whoever starts there.
		for(var/turf/floor as anything in offices)
			for(var/obj/machinery/door/airlock/door in floor)
				door.unlock(TRUE)
	var/turf/spot = pick_police_spawn(offices)
	if(spot)
		return spot
	// No station. Start with the other colonists, or with the militia if there aren't any on the ground.
	var/list/colonist_spots = list()
	for(var/turf/colonist_spot as anything in GLOB.spawns_by_job[/datum/job/survivor] + GLOB.latejoinsurvivor)
		if(colonist_spot && is_ground_level(colonist_spot.z))
			colonist_spots += colonist_spot
	for(var/list/spots in list(colonist_spots, GLOB.spawns_by_job[/datum/job/icc_squad/standard], GLOB.spawns_by_job[/datum/job/survivor], GLOB.latejoinsurvivor))
		if(length(spots))
			return pick(spots)
	for(var/z in SSmapping.levels_by_trait(ZTRAIT_GROUND))
		for(var/i in 1 to 300)
			spot = locate(rand(1, world.maxx), rand(1, world.maxy), z)
			if(is_free_job_turf(spot))
				return spot
	return null // Goes to where everyone else arrives.

/proc/pick_police_spawn(list/turfs)
	if(!length(turfs))
		return null
	for(var/i in 1 to 100)
		var/turf/candidate = pick(turfs)
		if(is_free_job_turf(candidate) && !(locate(/mob/living) in candidate))
			return candidate
	return null

/// Every floor in the map's marshal or police offices. Without any, the security offices, preferably not next to a landing zone.
/proc/find_police_offices()
	var/static/regex/not_offices = regex("cell|prison|maint|armou?ry|vault|maximum|restroom|shower|garage", "i")
	var/static/regex/not_a_station = regex("/ruins/|/(asteroid)?caves/|/recreation/", "i")
	var/static/regex/police_names = regex("marshal|police", "i")
	var/static/regex/security_names = regex("security|brig(?!e)", "i")
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	var/list/police = list()
	var/list/security = list()
	var/list/near_landing_zone = list()
	for(var/area/office as anything in GLOB.areas)
		var/description = "[office.type] [office.name]"
		if((office.area_flags & MARINE_BASE) || istype(office, /area/shuttle) || not_offices.Find(office.name) || not_a_station.Find(description))
			continue
		var/list/found
		if(!police_names.Find(description) && !security_names.Find(description))
			continue
		if(office.area_flags & NEAR_FOB)
			found = near_landing_zone
		else
			found = police_names.Find(description) ? police : security
		for(var/z in ground_levels)
			for(var/turf/open/floor in office.get_turfs_by_zlevel(z))
				if(!floor.density && !isspaceturf(floor))
					found += floor
	for(var/list/offices in list(police, security, near_landing_zone))
		if(length(offices))
			return offices
	return list()

/datum/job/icc/security/marshal
	title = CMB_MARSHAL
	paygrade = "CMBM"
	comm_title = "CMBM"
	supervisors = "the CM Commander"
	total_positions = 1
	skills_type = /datum/skills/cmb/marshal
	outfit = /datum/outfit/job/icc_security/marshal
	exp_requirements = XP_REQ_INTERMEDIATE
	exp_type = EXP_TYPE_REGULAR_ALL
	html_description = {"
		<b>Difficulty</b>: Medium<br /><br />
		<b>You answer to the</b> CM Commander<br /><br />
		<b>Unlock Requirement</b>: 3 hours of playing as any human role<br /><br />
		<b>Gamemode Availability</b>: Secret of Life<br /><br /><br />
		<b>Duty</b>: Run the colony's police. Decide who is wanted, send your deputies after them, and manage the security budget.
	"}

/datum/job/icc/security/investigator
	title = CMB_INVESTIGATOR
	paygrade = "CMBI"
	comm_title = "CMBI"
	total_positions = 2
	skills_type = /datum/skills/cmb/investigator
	outfit = /datum/outfit/job/icc_security/investigator
	html_description = {"
		<b>Difficulty</b>: Medium<br /><br />
		<b>You answer to the</b> CMB Marshal<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Secret of Life<br /><br /><br />
		<b>Duty</b>: Search crime scenes for fingerprints, fibers and blood, match them to the colony's records, and work out who did it. Your trained tongue also tells you exactly what's in a drink.
	"}

/datum/job/icc/security/investigator/after_spawn(mob/living/new_mob, mob/M, latejoin = FALSE)
	. = ..()
	ADD_TRAIT(new_mob, TRAIT_DETECTIVES_TASTE, INNATE_TRAIT)

/mob/living/taste(datum/reagents/from)
	var/can_taste = !TIMER_COOLDOWN_RUNNING(src, COOLDOWN_TASTE)
	. = ..()
	if(!can_taste || !HAS_TRAIT(src, TRAIT_DETECTIVES_TASTE))
		return
	var/list/tasted = list()
	for(var/datum/reagent/reagent as anything in from.reagent_list)
		tasted += "[round(reagent.volume, 0.1)] units of [reagent.name]"
	if(length(tasted))
		to_chat(src, span_notice("Your trained tongue makes out [english_list(tasted)]."))

/datum/job/icc/security/deputy
	title = CMB_DEPUTY
	paygrade = "CMBD"
	comm_title = "CMBD"
	total_positions = 4
	outfit = /datum/outfit/job/icc_security/deputy
	html_description = {"
		<b>Difficulty</b>: Easy<br /><br />
		<b>You answer to the</b> CMB Marshal<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Secret of Life<br /><br /><br />
		<b>Duty</b>: Patrol the colony, keep the peace, and arrest anyone on the wanted list.
	"}

/datum/job/icc/security/marshal/New()
	. = ..()
	GLOB.paygrade_overrides["CMBM"] = list("MRSHL", "Marshal")

/datum/job/icc/security/investigator/New()
	. = ..()
	GLOB.paygrade_overrides["CMBI"] = list("INV", "Investigator")

/datum/job/icc/security/deputy/New()
	. = ..()
	GLOB.paygrade_overrides["CMBD"] = list("DEP", "Deputy")

// The badges in their own icon file, on top of what the usual job badges draw.
/mob/living/carbon/human/hud_set_job(faction)
	. = ..()
	if(!istype(job, /datum/job/icc/security))
		return
	var/image/holder = hud_list[GLOB.faction_to_squad_hud[faction || src.faction]]
	holder?.overlays += image('ntf_modular/icons/mob/hud/colony_police.dmi', src, job.comm_title)

/obj/effect/landmark/start/job/cmb_marshal
	icon_state = "MP"
	job = /datum/job/icc/security/marshal

/obj/effect/landmark/start/job/cmb_investigator
	icon_state = "MP"
	job = /datum/job/icc/security/investigator

/obj/effect/landmark/start/job/cmb_deputy
	icon_state = "MP"
	job = /datum/job/icc/security/deputy

// What they wear.

/obj/item/clothing/suit/storage/CMB/lined
	name = "lined CMB jacket"
	desc = "A green jacket worn by the Colonial Marshals. The lining keeps out the cold."
	cold_protection_flags = CHEST|GROIN|ARMS|LEGS
	min_cold_protection_temperature = ICE_PLANET_MIN_COLD_PROTECTION_TEMPERATURE

/obj/item/clothing/suit/storage/det_suit/lined
	name = "lined coat"
	desc = "A heavy trenchcoat with a warm lining. Someone who wears this means serious business."
	cold_protection_flags = CHEST|GROIN|ARMS|LEGS
	min_cold_protection_temperature = ICE_PLANET_MIN_COLD_PROTECTION_TEMPERATURE

/datum/outfit/job/icc_security
	name = "CMB Deputy"
	jobtype = /datum/job/icc/security/deputy

	id = /obj/item/card/id
	ears = /obj/item/radio/headset/mainship/marine/icc/cmb
	w_uniform = /obj/item/clothing/under/CM_uniform
	wear_suit = /obj/item/clothing/suit/storage/CMB/lined
	shoes = /obj/item/clothing/shoes/marine/full
	gloves = /obj/item/clothing/gloves/black
	glasses = /obj/item/clothing/glasses/sunglasses/sechud
	belt = /obj/item/storage/belt/security
	back = /obj/item/storage/backpack/satchel/sec
	l_pocket = /obj/item/wanted_tablet
	r_pocket = /obj/item/flashlight

	belt_contents = list(
		/obj/item/weapon/gun/energy/taser = 1,
		/obj/item/cell/lasgun/taser = 2,
		/obj/item/restraints/handcuffs = 2,
		/obj/item/flash = 1,
		/obj/item/tool/taperoll/police = 1,
	)

/datum/outfit/job/icc_security/deputy
	head = /obj/item/clothing/head/soft/sec
	suit_store = /obj/item/storage/holster/belt/pistol/m4a3/full

	backpack_contents = list(
		/obj/item/book/manual/marine_law = 1,
		/obj/item/weapon/telebaton = 1,
		/obj/item/evidencebag = 2,
		/obj/item/stack/medical/heal_pack/gauze = 1,
		/obj/item/tool/crowbar = 1,
	)

/datum/outfit/job/icc_security/marshal
	name = "CMB Marshal"
	jobtype = /datum/job/icc/security/marshal

	id = /obj/item/card/id/silver
	head = /obj/item/clothing/head/slouch
	suit_store = /obj/item/storage/holster/belt/m44/full

	backpack_contents = list(
		/obj/item/book/manual/marine_law = 1,
		/obj/item/storage/box/forensics = 1,
		/obj/item/weapon/telebaton = 1,
		/obj/item/stack/medical/heal_pack/gauze = 1,
		/obj/item/tool/crowbar = 1,
	)

/datum/outfit/job/icc_security/investigator
	name = "CMB Investigator"
	jobtype = /datum/job/icc/security/investigator

	w_uniform = /obj/item/clothing/under/rank/det
	wear_suit = /obj/item/clothing/suit/storage/det_suit/lined
	head = /obj/item/clothing/head/det_hat
	suit_store = /obj/item/weapon/gun/pistol/m1911

	backpack_contents = list(
		/obj/item/storage/box/forensics = 1,
		/obj/item/evidence_board = 1,
		/obj/item/ammo_magazine/pistol/m1911 = 2,
		/obj/item/camera = 1,
	)

	suit_contents = list(
		/obj/item/taperecorder = 1,
		/obj/item/tool/crowbar = 1,
	)

/obj/item/encryptionkey/cmb
	name = "\improper CMB encryption key"
	channels = list(RADIO_CHANNEL_CMB = TRUE, RADIO_CHANNEL_ICC = TRUE)
	independent = TRUE

/obj/item/radio/headset/mainship/marine/icc/cmb
	name = "\improper CMB headset"
	icon_state = "sec_headset"
	keyslot = /obj/item/encryptionkey/cmb

#undef CMB_ACCESS
