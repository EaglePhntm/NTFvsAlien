// Skills for the adult Emergency Response Pranksters event.

//ERP Pranksters
/datum/skills/prankster
	name = "ERP Prankster"
	sex = SKILL_SEX_TRAINED // You know, 'cause it's got ERP in the name?
	unarmed = SKILL_UNARMED_TRAINED
	melee_weapons = SKILL_MELEE_TRAINED
	combat = SKILL_COMBAT_TRAINED
	pistols = SKILL_PISTOLS_TRAINED
	shotguns = SKILL_SHOTGUNS_TRAINED
	rifles = SKILL_RIFLES_TRAINED
	smgs = SKILL_SMGS_TRAINED
	heavy_weapons = SKILL_HEAVY_WEAPONS_DEFAULT
	smartgun = SKILL_SMART_DEFAULT

/datum/skills/prankster/boobookisser
	name = "ERP Boo-boo Kisser"
	sex = SKILL_SEX_TRAINED // See datum/skills/prankster
	medical = SKILL_MEDICAL_PRACTICED
	surgery = SKILL_SURGERY_TRAINED
	chemistry = SKILL_CHEM_EXPERT //prank require chemistry

/datum/skills/prankster/piethrower
	name = "ERP Pie thrower"
	sex = SKILL_SEX_TRAINED // See datum/skills/prankster
	heavy_weapons = SKILL_HEAVY_WEAPONS_TRAINED

/datum/skills/prankster/masterprankster
	name = "ERP Master Prankster"
	sex = SKILL_SEX_TRAINED // See datum/skills/prankster
	construction = SKILL_CONSTRUCTION_PLASTEEL
	engineer = SKILL_ENGINEER_PLASTEEL
	leadership = SKILL_LEAD_EXPERT
