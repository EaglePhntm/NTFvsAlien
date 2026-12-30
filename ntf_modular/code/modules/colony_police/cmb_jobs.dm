// The Colonial Marshals: the colony's police, working for the Colonial Militia.

#define CMB_ACCESS list(ACCESS_ICC_PREP, ACCESS_ICC_SECURITY, ACCESS_ICC_CARGO, ACCESS_ICC_TADPOLE, ACCESS_MARINE_BRIG, ACCESS_MARINE_MEDBAY, ACCESS_CIVILIAN_PUBLIC, ACCESS_CIVILIAN_SECURITY, ACCESS_CIVILIAN_MEDICAL, ACCESS_CIVILIAN_RESEARCH, ACCESS_CIVILIAN_ENGINEERING, ACCESS_CIVILIAN_LOGISTICS)

/// How many tiles police have to be able to reach from where they start.
#define MIN_STATION_SIZE 200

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

/datum/skills/cmb/paramedic
	name = "CMB Paramedic"
	police = SKILL_POLICE_DEFAULT
	medical = SKILL_MEDICAL_COMPETENT
	surgery = SKILL_SURGERY_AMATEUR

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
Your <b>wanted list tablet</b> shows who is wanted. Use it on someone to open their record, where you can also fine them.
Your <b>taser</b> fires prongs on a wire. Hold down fire to shock whoever they stick in, and let go once they collapse, or you'll damage their heart. Alt-click it to pull the prongs back.
A <b>forensic scanner</b> finds fingerprints, fibers and blood, and matches them to the records.
After a crime, search the scene, match the evidence to a record, mark that person as wanted, then bring them in.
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
		for(var/i in 1 to min(length(spots) * 2, 50))
			spot = pick(spots)
			if(spot && can_police_leave(spot))
				return spot
	for(var/z in SSmapping.levels_by_trait(ZTRAIT_GROUND))
		for(var/i in 1 to 300)
			spot = locate(rand(1, world.maxx), rand(1, world.maxy), z)
			if(is_free_job_turf(spot) && can_police_leave(spot))
				return spot
	return null // Goes to where everyone else arrives.

/proc/pick_police_spawn(list/turfs)
	if(!length(turfs))
		return null
	// A Crash mode landing spot can cover the whole station, so use those if there's nowhere else in it.
	for(var/avoid_landing_spots in list(TRUE, FALSE))
		for(var/i in 1 to 100)
			var/turf/candidate = pick(turfs)
			if(avoid_landing_spots ? !is_free_job_turf(candidate) : is_blocked_turf(candidate))
				continue
			if(!(locate(/mob/living) in candidate) && can_police_leave(candidate))
				return candidate
	return null

/// Whether police can walk out of here. FALSE in cells, behind shutters and in corners that are blocked off.
/proc/can_police_leave(turf/start)
	var/list/reached = list()
	reached[start] = TRUE
	var/index = 0
	while(index < length(reached))
		var/turf/here = reached[++index]
		for(var/direction in GLOB.cardinals)
			var/turf/next = get_step(here, direction)
			if(!next || next.density || reached[next] || is_blocked_for_police(here, next, direction))
				continue
			reached[next] = TRUE
			if(length(reached) >= MIN_STATION_SIZE)
				return TRUE
	return FALSE

/proc/is_blocked_for_police(turf/here, turf/next, direction)
	var/static/list/access = CMB_ACCESS
	for(var/obj/thing in here)
		if(thing.density && (thing.atom_flags & ON_BORDER) && thing.dir == direction && !istype(thing, /obj/machinery/door))
			return TRUE
	for(var/obj/thing in next)
		if(!thing.density || !thing.anchored || (thing.allow_pass_flags & PASS_LOW_STRUCTURE) || istype(thing, /obj/machinery/door/firedoor))
			continue
		if(istype(thing, /obj/machinery/door) && !istype(thing, /obj/machinery/door/poddoor))
			var/obj/machinery/door/airlock/airlock = thing
			if(istype(airlock) && (airlock.locked || airlock.welded))
				return TRUE
			if(length(thing.req_access) && length(thing.req_access - access) || length(thing.req_one_access) && !length(thing.req_one_access & access))
				return TRUE
		else if(!(thing.atom_flags & ON_BORDER) || thing.dir == REVERSE_DIR(direction))
			return TRUE
	return FALSE

/// Every floor in the map's marshal or police offices. The security offices if there aren't any.
/proc/find_police_offices()
	var/static/regex/not_offices = regex("cell|prison(?!.*(security|warden))|maint|armou?ry|vault|maximum|restroom|shower|garage|bridge", "i")
	var/static/regex/not_a_station = regex("/ruins/|/(asteroid)?caves/|/recreation/|/mainship/|nuclear", "i")
	var/static/regex/police_names = regex("marshal|police", "i")
	var/static/regex/security_names = regex("security|brig", "i")
	var/list/ground_levels = SSmapping.levels_by_trait(ZTRAIT_GROUND)
	var/list/police = list()
	var/list/security = list()
	for(var/area/office as anything in GLOB.areas)
		var/description = "[office.type] [office.name]"
		if((office.area_flags & (MARINE_BASE|NEAR_FOB)) || istype(office, /area/shuttle) || not_offices.Find(office.name) || not_a_station.Find(description))
			continue
		var/list/found
		if(police_names.Find(description))
			found = police
		else if(security_names.Find(description))
			found = security
		else
			continue
		for(var/z in ground_levels)
			for(var/turf/open/floor in office.get_turfs_by_zlevel(z))
				if(!floor.density && !isspaceturf(floor))
					found += floor
	return length(police) ? police : security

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

/datum/job/icc/security/paramedic
	title = CMB_PARAMEDIC
	paygrade = "CMBP"
	comm_title = "CMBP"
	total_positions = 2
	skills_type = /datum/skills/cmb/paramedic
	outfit = /datum/outfit/job/icc_security/paramedic
	html_description = {"
		<b>Difficulty</b>: Medium<br /><br />
		<b>You answer to the</b> CMB Marshal<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Secret of Life, Insurgency<br /><br /><br />
		<b>Duty</b>: Go out with the deputies, patch up whoever gets hurt, and bring the bad cases to a hospital. Prisoners are your patients too.
	"}

/datum/job/icc/security/paramedic/get_spawn_message_information(mob/M)
	. = ..()
	. += "You're the marshals' <b>paramedic</b>. Unfold your <b>roller bed</b> to move people who can't walk, and use your <b>defibrillator</b> on those whose heart has stopped, such as after too long on a taser. You can do simple surgery, but a doctor is better at it."

/datum/job/icc/security/prison_guard
	title = PRISON_GUARD
	paygrade = "CMBG"
	comm_title = "CMBG"
	total_positions = 3
	outfit = /datum/outfit/job/icc_security/prison_guard
	html_description = {"
		<b>Difficulty</b>: Easy<br /><br />
		<b>You answer to the</b> CMB Marshal<br /><br />
		<b>Unlock Requirement</b>: Starting Role<br /><br />
		<b>Gamemode Availability</b>: Secret of Life, Insurgency<br /><br /><br />
		<b>Duty</b>: Watch over the colony's prisoners. Search them, feed them, keep them from breaking out, and let them go when their time is up.
	"}

/datum/job/icc/security/prison_guard/get_spawn_message_information(mob/M)
	. = ..()
	. += "You're a <b>prison guard</b>. Stay with the prisoners while the deputies are out. Take what they carry when they come in, set their record to <b>Incarcerated</b>, and to <b>Released</b> when you let them go."

/datum/job/icc/security/marshal/New()
	. = ..()
	GLOB.paygrade_overrides["CMBM"] = list("MRSHL", "Marshal")

/datum/job/icc/security/investigator/New()
	. = ..()
	GLOB.paygrade_overrides["CMBI"] = list("INV", "Investigator")

/datum/job/icc/security/deputy/New()
	. = ..()
	GLOB.paygrade_overrides["CMBD"] = list("DEP", "Deputy")

/datum/job/icc/security/paramedic/New()
	. = ..()
	GLOB.paygrade_overrides["CMBP"] = list("MEDIC", "Paramedic")

/datum/job/icc/security/prison_guard/New()
	. = ..()
	GLOB.paygrade_overrides["CMBG"] = list("GUARD", "Guard")

// The badges in their own icon file, on top of what the usual job badges draw.
/mob/living/carbon/human/hud_set_job(faction)
	. = ..()
	if(!istype(job, /datum/job/icc/security) && !istype(job, /datum/job/ufc_observer))
		return
	var/image/holder = hud_list[GLOB.faction_to_squad_hud[faction || src.faction]]
	holder?.overlays += image('ntf_modular/icons/colony_police.dmi', src, job.comm_title)

/obj/effect/landmark/start/job/cmb_marshal
	icon_state = "MP"
	job = /datum/job/icc/security/marshal

/obj/effect/landmark/start/job/cmb_investigator
	icon_state = "MP"
	job = /datum/job/icc/security/investigator

/obj/effect/landmark/start/job/cmb_deputy
	icon_state = "MP"
	job = /datum/job/icc/security/deputy

/obj/effect/landmark/start/job/cmb_paramedic
	icon_state = "MP"
	job = /datum/job/icc/security/paramedic

/obj/effect/landmark/start/job/prison_guard
	icon_state = "MP"
	job = /datum/job/icc/security/prison_guard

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

/obj/item/clothing/suit/storage/fr_jacket/lined
	name = "lined first responder jacket"
	desc = "A high-visibility jacket worn by medical first responders. The lining keeps out the cold."
	cold_protection_flags = CHEST|GROIN|ARMS|LEGS
	min_cold_protection_temperature = ICE_PLANET_MIN_COLD_PROTECTION_TEMPERATURE

/obj/item/clothing/suit/armor/vest/security/lined
	name = "lined guard vest"
	desc = "An armored vest over a thick lining. Prison yards get cold."
	cold_protection_flags = CHEST|GROIN|ARMS|LEGS
	min_cold_protection_temperature = ICE_PLANET_MIN_COLD_PROTECTION_TEMPERATURE

/obj/item/weapon/gun/shotgun/double/marine/beanbag
	default_ammo_type = /datum/ammo/bullet/shotgun/beanbag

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
		/obj/item/weapon/baton = 1,
		/obj/item/reagent_containers/spray/pepper = 1,
		/obj/item/flash = 1,
	)

/datum/outfit/job/icc_security/deputy
	head = /obj/item/clothing/head/soft/
	suit_store = /obj/item/storage/holster/belt/pistol/g22

	backpack_contents = list(
		/obj/item/book/manual/marine_law = 1,
		/obj/item/evidencebag = 2,
		/obj/item/stack/medical/heal_pack/gauze = 1,
		/obj/item/tool/crowbar = 1,
		/obj/item/tool/taperoll/police = 1,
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
		/obj/item/clothing/tie/armband = 1,
	)

/datum/outfit/job/icc_security/investigator
	name = "CMB Investigator"
	jobtype = /datum/job/icc/security/investigator

	w_uniform = /obj/item/clothing/under/rank/det
	wear_suit = /obj/item/clothing/suit/storage/det_suit/lined
	head = /obj/item/clothing/head/det_hat
	suit_store = /obj/item/weapon/gun/revolver/cmb
	back = /obj/item/storage/backpack/security

	backpack_contents = list(
		/obj/item/storage/box/forensics = 1,
		/obj/item/evidence_board = 1,
		/obj/item/ammo_magazine/revolver/cmb = 3,
		/obj/item/camera = 1,
		/obj/item/clothing/tie/armband = 1,
	)

	suit_contents = list(
		/obj/item/taperecorder = 1,
		/obj/item/tool/crowbar = 1,
	)

/datum/outfit/job/icc_security/paramedic
	name = "CMB Paramedic"
	jobtype = /datum/job/icc/security/paramedic

	wear_suit = /obj/item/clothing/suit/storage/fr_jacket/lined
	suit_store = /obj/item/healthanalyzer
	head = /obj/item/clothing/head/nursehat
	gloves = /obj/item/clothing/gloves/latex
	glasses = /obj/item/clothing/glasses/hud/medglasses
	belt = /obj/item/storage/belt/lifesaver/full
	belt_contents = null // The deputy's police gear doesn't fit in a medical belt.

	backpack_contents = list(
		/obj/item/defibrillator = 1,
		/obj/item/roller = 1,
		/obj/item/weapon/gun/energy/taser = 1,
		/obj/item/restraints/handcuffs = 1,
		/obj/item/tool/crowbar = 1,
	)

/datum/outfit/job/icc_security/prison_guard
	name = "CMB Prison Guard"
	jobtype = /datum/job/icc/security/prison_guard

	w_uniform = /obj/item/clothing/under/rank/warden
	wear_suit = /obj/item/clothing/suit/armor/vest/security/lined
	suit_store = /obj/item/weapon/gun/shotgun/double/marine/beanbag
	head = /obj/item/clothing/head/soft/sec

	backpack_contents = list(
		/obj/item/ammo_magazine/handful/beanbag = 4,
		/obj/item/restraints/handcuffs = 2,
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
#undef MIN_STATION_SIZE
