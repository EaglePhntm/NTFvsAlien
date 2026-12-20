// The sex skill field was removed from the base perk type; restore it here.
/datum/perk/skill_mod
	var/sex
// Adult campaign perk restored from the original base perk definition.
/datum/perk/skill_mod/sex
	name = "Morale Upkeep Training"
	desc = "Additional sex education, additional anatomy knowledge and advanced \"tactics\" implanted directly into the memory, along with additional sensory modifications allow for enchansed experience during sexual intercourse, both for you and your partner."
	ui_icon = "stamina_1"
	sex = 1
	all_jobs = TRUE
	unlock_cost = 300

/datum/perk/skill_mod/sex/apply_perk(mob/living/carbon/owner)
	if(!owner?.skills)
		return
	var/datum/skills/new_skills = owner.skills.Copy()
	new_skills.sex += sex
	owner.set_skills(new_skills)

/datum/perk/skill_mod/sex/remove_perk(mob/living/carbon/owner)
	if(!owner?.skills)
		return
	var/datum/skills/new_skills = owner.skills.Copy()
	new_skills.sex = max(0, new_skills.sex - sex)
	owner.set_skills(new_skills)
