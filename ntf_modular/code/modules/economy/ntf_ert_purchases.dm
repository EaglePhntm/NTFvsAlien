// Modular Purchasable Emergency Response Teams (ERTs)
// Factions can purchase ERTs using their Command or Security department funds via the Communications Console.
// If an ERT fails to launch, gets denied, or doesn't receive enough candidates, money is automatically refunded.

/datum/purchasable_ert
	var/id = ""
	var/name = ""
	var/desc = ""
	var/call_type
	var/cost = 30000
	var/team_size = "3-5 members"
	var/list/allowed_factions = null // null means all canon human factions

/proc/initialize_purchasable_erts()
	var/static/list/datum/purchasable_ert/ert_registry
	if(ert_registry)
		return ert_registry
	ert_registry = list()

	var/datum/purchasable_ert/P

	P = new()
	P.id = "trauma"
	P.name = "Trauma Response Team"
	P.desc = "Rapid medical response team equipped with advanced trauma kits, defibrillators, and combat resuscitation supplies."
	P.call_type = /datum/emergency_call/trauma_team
	P.cost = 30000
	P.team_size = "1-4 medics"
	ert_registry[P.id] = P

	P = new()
	P.id = "sniper"
	P.name = "Precision Marksman Team"
	P.desc = "Elite long-range sniper unit equipped with precision scoped and anti-materiel rifles for overwatch."
	P.call_type = /datum/emergency_call/sniper_team
	P.cost = 35000
	P.team_size = "1-3 snipers"
	ert_registry[P.id] = P

	P = new()
	P.id = "recon"
	P.name = "Tactical Recon Fireteam"
	P.desc = "Versatile combat squad equipped with breaching explosives, tactical carbines, and drone support."
	P.call_type = /datum/emergency_call/recon_team
	P.cost = 45000
	P.team_size = "2-5 operatives"
	ert_registry[P.id] = P

	P = new()
	P.id = "freelancer"
	P.name = "Freelancer Mercenary Squad"
	P.desc = "Full mercenary squad providing heavy frontline weapons, medic, and veteran support."
	P.call_type = /datum/emergency_call/freelancers
	P.cost = 50000
	P.team_size = "5-15 mercenaries"
	ert_registry[P.id] = P

	P = new()
	P.id = "specforce"
	P.name = "System Special Forces Unit"
	P.desc = "Well-trained local system response force with heavy breachers and drone support."
	P.call_type = /datum/emergency_call/special_forces
	P.cost = 60000
	P.team_size = "5-15 operatives"
	ert_registry[P.id] = P

	P = new()
	P.id = "pmc"
	P.name = "ArcherCorp Asset Protection Squad"
	P.desc = "Heavy ArcherCorp contractor squad armed with smartguns and heavy tactical armor. (NTC / Archercorp only)"
	P.call_type = /datum/emergency_call/pmc
	P.cost = 70000
	P.team_size = "5-15 contractors"
	P.allowed_factions = list(FACTION_TERRAGOV, FACTION_NANOTRASEN)
	ert_registry[P.id] = P

	P = new()
	P.id = "retired"
	P.name = "Retired NTF Veteran Squad"
	P.desc = "Augmented NTF veterans with extensive experience and heavy cybernetics. (NTC only)"
	P.call_type = /datum/emergency_call/retired
	P.cost = 40000
	P.team_size = "5-15 veterans"
	P.allowed_factions = list(FACTION_TERRAGOV)
	ert_registry[P.id] = P

	P = new()
	P.id = "som_breachers"
	P.name = "Sons of Mars Breacher Squad"
	P.desc = "Elite 5th Special Assault Force breaching squad for aggressive ship boarding. (SOM / Colonial Militia only)"
	P.call_type = /datum/emergency_call/som_breachers
	P.cost = 65000
	P.team_size = "5-15 breachers"
	P.allowed_factions = list(FACTION_SOM, FACTION_ICC)
	ert_registry[P.id] = P

	P = new()
	P.id = "vsd"
	P.name = "Kurogane Operative Team"
	P.desc = "Kurogane Neuro-Kinetics heavy contractors with specialized ballistic armor. (Kurogane only)"
	P.call_type = /datum/emergency_call/vsd
	P.cost = 70000
	P.team_size = "5-15 operatives"
	P.allowed_factions = list(FACTION_VSD)
	ert_registry[P.id] = P

	P = new()
	P.id = "clf"
	P.name = "Cult Cell Resistance Squad"
	P.desc = "Heavy Cult cell armed with anti-corporate specialist weaponry. (Cult of Evolution only)"
	P.call_type = /datum/emergency_call/clf
	P.cost = 50000
	P.team_size = "5-15 fighters"
	P.allowed_factions = list(FACTION_CLF)
	ert_registry[P.id] = P

	return ert_registry

/proc/is_purchasable_ert_eligible_faction(faction)
	if(!faction)
		return FALSE
	if(faction in GLOB.noncanon_factions)
		return FALSE
	if(faction == FACTION_NEUTRAL || faction == FACTION_FREELANCERS)
		return FALSE
	if(faction in GLOB.xenomorph_hive_factions)
		return FALSE
	if(findtext(faction, "Hive"))
		return FALSE
	return TRUE

/proc/can_faction_buy_ert(faction, datum/purchasable_ert/ert)
	if(!is_purchasable_ert_eligible_faction(faction) || !istype(ert))
		return FALSE
	if(islist(ert.allowed_factions) && !(faction in ert.allowed_factions))
		return FALSE
	return TRUE

/proc/get_purchasable_erts_for_faction(faction)
	var/list/purchasables = list()
	if(!is_purchasable_ert_eligible_faction(faction))
		return purchasables
	var/list/registry = initialize_purchasable_erts()
	for(var/id in registry)
		var/datum/purchasable_ert/ert = registry[id]
		if(can_faction_buy_ert(faction, ert))
			purchasables += ert
	return purchasables

/proc/get_purchasable_ert_by_id(id)
	var/list/registry = initialize_purchasable_erts()
	return registry[id]

// ---------------------------------------------------------------------
// New ERT Datums
// ---------------------------------------------------------------------

// 1. Trauma Response Team
/datum/emergency_call/trauma_team
	name = "Trauma Response Team"
	mob_min = 1
	mob_max = 4
	dispatch_message = "A heavy trauma response shuttle has arrived in orbit to render emergency medical aid."
	shuttle_id = SHUTTLE_DISTRESS
	base_probability = 0
	medics = 0
	max_medics = 4

/datum/emergency_call/trauma_team/create_member(datum/mind/M)
	. = ..()
	if(!.)
		return

	var/mob/original = M.current
	var/mob/living/carbon/human/H = .

	M.transfer_to(H, TRUE)
	H.fully_replace_character_name(M.name, H.real_name)

	if(original)
		qdel(original)

	if(!leader)
		leader = H
		var/datum/job/J = SSjob.GetJobType(/datum/job/terragov/medical/professor)
		if(!J)
			J = SSjob.GetJobType(/datum/job/freelancer/medic)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are the Trauma Response Team Lead! Direct your paramedics, render emergency surgery and triage, and save lives!")]</p>")
		return

	var/datum/job/J = SSjob.GetJobType(/datum/job/terragov/squad/corpsman)
	if(!J)
		J = SSjob.GetJobType(/datum/job/freelancer/medic)
	H.apply_assigned_role_to_spawn(J)
	to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are a Trauma Response Paramedic! Treat casualties, stabilize critical patients, and keep your squad standing!")]</p>")

// 2. Precision Marksman Team
/datum/emergency_call/sniper_team
	name = "Precision Marksman Team"
	mob_min = 1
	mob_max = 3
	dispatch_message = "An orbital marksman transport has docked to provide long-range precision fire support."
	shuttle_id = SHUTTLE_DISTRESS
	base_probability = 0

/datum/emergency_call/sniper_team/create_member(datum/mind/M)
	. = ..()
	if(!.)
		return

	var/mob/original = M.current
	var/mob/living/carbon/human/H = .

	M.transfer_to(H, TRUE)
	H.fully_replace_character_name(M.name, H.real_name)

	if(original)
		qdel(original)

	if(!leader)
		leader = H
		var/datum/job/J = SSjob.GetJobType(/datum/job/pmc/squad/leader)
		if(!J)
			J = SSjob.GetJobType(/datum/job/freelancer/leader)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are the Precision Marksman Team Leader! Designate targets, command overwatch, and eliminate high-value threats.")]</p>")
		return

	var/datum/job/J = SSjob.GetJobType(/datum/job/pmc/squad/sniper)
	if(!J)
		J = SSjob.GetJobType(/datum/job/freelancer/medic)
	H.apply_assigned_role_to_spawn(J)
	to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are a Precision Sniper! Provide long-range fire support and neutralize key targets from afar.")]</p>")

// 3. Tactical Recon Fireteam
/datum/emergency_call/recon_team
	name = "Tactical Recon Fireteam"
	mob_min = 2
	mob_max = 5
	dispatch_message = "A tactical recon shuttle has landed nearby to support combat operations."
	shuttle_id = SHUTTLE_DISTRESS
	base_probability = 0
	var/max_specialists = 1

/datum/emergency_call/recon_team/create_member(datum/mind/M)
	. = ..()
	if(!.)
		return

	var/mob/original = M.current
	var/mob/living/carbon/human/H = .

	M.transfer_to(H, TRUE)
	H.fully_replace_character_name(M.name, H.real_name)

	if(original)
		qdel(original)

	if(!leader)
		leader = H
		var/datum/job/J = SSjob.GetJobType(/datum/job/special_forces/leader)
		if(!J)
			J = SSjob.GetJobType(/datum/job/freelancer/leader)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are the Recon Fireteam Leader! Lead your squad in scouting, breaching, and tactical assault.")]</p>")
		return

	if(max_specialists > 0)
		var/datum/job/J = SSjob.GetJobType(/datum/job/special_forces/drone_operator)
		if(!J)
			J = SSjob.GetJobType(/datum/job/freelancer/specialist)
		H.apply_assigned_role_to_spawn(J)
		to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are the Recon Specialist! Provide drone recon and heavy breach support.")]</p>")
		max_specialists--
		return

	var/datum/job/J = SSjob.GetJobType(/datum/job/special_forces/breacher)
	if(!J)
		J = SSjob.GetJobType(/datum/job/freelancer/standard)
	H.apply_assigned_role_to_spawn(J)
	to_chat(H, "<p style='font-size:1.5em'>[span_notice("You are a Recon Operative! Clear rooms, eliminate hostile forces, and secure objectives.")]</p>")
