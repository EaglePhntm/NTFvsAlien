// The base skill datum no longer knows about the adult sex skill. Preserve it
// across copies and make sure each spawned job gets the sex skill value that
// its role's skill type defines.
/datum/skills/Copy()
	var/datum/skills/new_skills = ..()
	if(new_skills)
		new_skills.sex = sex
		// The base Copy() predates chemistry and does not clone it; keep it here
		// so module-side copies (job spawn, skill editing) do not reset base skills.
		new_skills.chemistry = chemistry
	return new_skills

/mob/living/apply_assigned_role_to_spawn(assigned_role, dt, player, assigned_squad, admin_action = FALSE)
	. = ..()
	if(!assigned_role || !skills)
		return
	var/datum/job/job = assigned_role
	var/client/player_client = player
	var/datum/skills/skill_type = job.return_skills_type(player_client?.prefs)
	if(!skill_type)
		return
	var/datum/skills/new_skills = skills.Copy()
	if(!new_skills)
		return
	new_skills.sex = initial(skill_type.sex)
	set_skills(new_skills)
	if(ishuman(src))
		var/mob/living/carbon/human/human_mob = src
		human_mob.base_skills = new_skills.Copy()
		if(human_mob.base_skills)
			human_mob.base_skills.sex = new_skills.sex