// Restore the sex skill values removed from the base role skill datums.
// These values and their original notes are adult-module content.
/datum/skills/combat_medic
	sex = SKILL_SEX_TRAINED //Healslut

/datum/skills/combat_medic/pmc
	sex = SKILL_SEX_EXPERT

/datum/skills/doctor
	sex = SKILL_SEX_EXPERT

/datum/skills/researcher
	sex = SKILL_SEX_EXPERT

/datum/skills/cmo
	sex = SKILL_SEX_MASTER

/datum/skills/synthetic
	sex = SKILL_SEX_MASTER

/datum/skills/early_synthetic
	sex = SKILL_SEX_MASTER

/datum/skills/so
	sex = SKILL_SEX_TRAINED

/datum/skills/icc_admn
	sex = SKILL_SEX_TRAINED

/datum/skills/specialist/vanguard
	sex = SKILL_SEX_TRAINED

/datum/skills/specialist_vsdescort
	// Original flavour: "Fucked up mix of slut and AC specialist skills."
	sex = SKILL_SEX_TRAINED // Healslut/Corporate fuckdoll.

/datum/skills/spatial_agent
	sex = SKILL_SEX_MASTER // I mean, they have max in everything, might as well, right?

/datum/skills/sectoid
	sex = SKILL_SEX_MASTER // Grey Alien with a 'probing' gimmick? Uh, yeah, they'll probe you in more than one way.

/datum/skills/doctor/ripperdoc
	sex = SKILL_SEX_TRAINED // If they're good at messing with the guts inside and outside of you, they shouldn't have any issues with messing with them in other ways.

/datum/skills/ceo
	sex = SKILL_SEX_EXPERT

/datum/skills/nm_ceo
	sex = SKILL_SEX_EXPERT

/datum/skills/civilian/mo
	sex = SKILL_SEX_EXPERT //Master at work

/datum/skills/getList()
	var/list/skill_list = ..()
	skill_list[SKILL_SEX] = sex
	return skill_list
