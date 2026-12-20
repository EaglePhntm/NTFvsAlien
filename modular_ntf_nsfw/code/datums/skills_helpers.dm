// Preserve the adult sex skill when the base skill-rating helpers build a new
// skills datum. The base helpers intentionally no longer know about the sex
// skill, so each override calls the original helper with the base arguments and
// then copies the returned ratings while restoring the existing sex rating.
// Module code may pass an optional trailing `sex` argument to edit it.

/datum/skills/modifyRating(unarmed, melee_weapons,\
combat, pistols, shotguns, rifles, smgs, heavy_weapons, smartgun,\
engineer, construction, leadership, medical, surgery, pilot, police, powerloader, large_vehicle, mech, stamina, chemistry, sex)
	var/old_sex = src.sex
	var/datum/skills/new_skills = ..(unarmed, melee_weapons, combat, pistols, shotguns, rifles, smgs, heavy_weapons, smartgun, engineer, construction, leadership, medical, surgery, pilot, police, powerloader, large_vehicle, mech, stamina, chemistry)
	if(!new_skills)
		return null
	new_skills = new_skills.Copy()
	new_skills.sex = isnull(sex) ? old_sex : sex
	return new_skills

/datum/skills/modifyAllRatings(difference, sex)
	var/old_sex = src.sex
	var/datum/skills/new_skills = ..(difference)
	if(!new_skills)
		return null
	new_skills = new_skills.Copy()
	new_skills.sex = isnull(sex) ? old_sex : sex
	return new_skills

/datum/skills/setRating(unarmed, melee_weapons,\
combat, pistols, shotguns, rifles, smgs, heavy_weapons, smartgun,\
engineer, construction, leadership, medical, surgery, pilot, police, powerloader, large_vehicle, mech, stamina, chemistry, sex)
	var/old_sex = src.sex
	var/datum/skills/new_skills = ..(unarmed, melee_weapons, combat, pistols, shotguns, rifles, smgs, heavy_weapons, smartgun, engineer, construction, leadership, medical, surgery, pilot, police, powerloader, large_vehicle, mech, stamina, chemistry)
	if(!new_skills)
		return null
	new_skills = new_skills.Copy()
	new_skills.sex = isnull(sex) ? old_sex : sex
	return new_skills
