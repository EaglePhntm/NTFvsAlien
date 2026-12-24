/*
 * The police know something is going on, but not always who.
 * An unknown suspect gets a file of their own that only describes them. A named one has it written on their real file.
 */
/datum/antagonist/colony/proc/make_records()
	if(security_record)
		return
	if(wanted == ANTAG_WANTED_NAMED)
		accuse_by_name()
		return
	var/id = add_leading("[num2hex(rand(1, 1.6777215E7), 2)]", 6, "0")
	var/alias = "[suspect_name] #[rand(100, 999)]"

	general_record = new
	general_record.fields = list(
		"id" = id, "name" = alias, "rank" = "Unknown", "real_rank" = "Unknown", "squad" = null,
		"age" = "Unknown", "sex" = "Unknown", "species" = "Unknown", "citizenship" = "Unknown",
		"blood_type" = "Unknown", "religion" = "Unknown", "fingerprint" = "Unknown", "ethnicity" = "Unknown",
		"p_stat" = "Active", "m_stat" = "Unknown", "photo_front" = null, "photo_side" = null,
		"notes" = "Suspect file. Nobody knows who this is.",
		"suspect" = TRUE,
	)
	GLOB.datacore.general += general_record

	security_record = CreateSecurityRecord(alias, id)
	security_record.fields["criminal"] = "*Arrest*"
	security_record.fields["ma_crim"] = crime
	security_record.fields["wanted_reason"] = crime
	security_record.fields["ma_crim_d"] = crime_details
	security_record.fields["notes"] = "Identity unknown. Witnesses describe [describe_suspect()]."

/// What witnesses remember. True, but never enough to be certain.
/datum/antagonist/colony/proc/describe_suspect()
	var/mob/living/carbon/human/suspect = owner.current
	if(!istype(suspect))
		return "a shape in the dark"
	var/list/facts = list()
	facts += suspect.h_style && suspect.h_style != "Bald" ? "[hair_shade(suspect)] hair" : "a bald head"
	facts += "a [suspect.gender == FEMALE ? "woman's" : suspect.gender == MALE ? "man's" : "strange"] voice"
	if(suspect.blood_type)
		facts += "blood type [suspect.blood_type] at the scene"
	var/decade = FLOOR(suspect.age, 10)
	facts += "an age between [decade] and [decade + 9]"
	if(suspect.shoes)
		facts += "prints from [strip_improper(suspect.shoes.name)]"
	var/list/told = list()
	for(var/i in 1 to 3)
		told += pick_n_take(facts)
	return english_list(told)

/proc/hair_shade(mob/living/carbon/human/person)
	var/brightness = (person.r_hair + person.g_hair + person.b_hair) / 3
	if(brightness < 70)
		return "dark"
	return brightness > 170 ? "light" : "medium-toned"

/// Somebody worked out who it is.
/datum/antagonist/colony/proc/reveal_identity()
	if(wanted == ANTAG_WANTED_NAMED)
		return
	clear_records()
	wanted = ANTAG_WANTED_NAMED
	accuse_by_name()

/datum/antagonist/colony/proc/accuse_by_name()
	var/mob/living/carbon/human/suspect = owner.current
	for(var/datum/data/record/file AS in GLOB.datacore.security)
		if(file.fields["name"] == suspect.real_name)
			security_record = file
			break
	if(!security_record)
		var/datum/data/record/person = CreateGeneralRecord()
		person.fields["name"] = suspect.real_name
		person.fields["rank"] = suspect.cover_title || suspect.job?.title
		security_record = CreateSecurityRecord(suspect.real_name, person.fields["id"])
	security_record.fields["criminal"] = "*Arrest*"
	security_record.fields["ma_crim"] = crime
	security_record.fields["wanted_reason"] = crime
	security_record.fields["ma_crim_d"] = crime_details
	suspect.sec_hud_set_security_status()

/// Adds a line to whatever file they have.
/datum/antagonist/colony/proc/add_to_record(text)
	if(security_record)
		security_record.fields["notes"] += "<br>[worldtime2text()]: [text]"

/// Takes the suspect's file away again, or clears the real one.
/datum/antagonist/colony/proc/clear_records()
	if(general_record)
		GLOB.datacore.general -= general_record
		GLOB.datacore.security -= security_record
		QDEL_NULL(general_record)
		QDEL_NULL(security_record)
		return
	if(!security_record)
		return
	security_record.fields["criminal"] = "None"
	security_record.fields["ma_crim"] = "None"
	security_record.fields["wanted_reason"] = null
	security_record.fields["ma_crim_d"] = "No major crime convictions."
	security_record = null
	var/mob/living/carbon/human/suspect = owner?.current
	if(istype(suspect))
		suspect.sec_hud_set_security_status()

/// Whether they were caught: their file says so, or they are in cuffs in a cell.
/datum/antagonist/colony/proc/is_arrested()
	var/mob/living/carbon/human/suspect = owner.current
	if(!istype(suspect))
		return FALSE
	for(var/datum/data/record/file AS in GLOB.datacore.security)
		if(file.fields["name"] == suspect.real_name && file.fields["criminal"] == "Incarcerated")
			return TRUE
	return FALSE
