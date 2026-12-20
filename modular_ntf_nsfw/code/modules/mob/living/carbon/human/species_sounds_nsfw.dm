// Species-specific adult vocal lists. The base species no longer carry these fields.

/datum/species
	var/list/burstscreams = list()
	//stupid erp panel shit
	var/list/groans = list()
	var/list/chokes = list()
	var/list/sexymoanhvys = list()
	var/list/sexymoanlights = list()

/datum/species/human
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/lizard
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/moth
	burstscreams = list("neuter" = list('sound/voice/moth_scream.ogg'))

/datum/species/skeleton
	burstscreams = list("neuter" = list('sound/voice/moth_scream.ogg'))

/datum/species/resurgentis
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/akula
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/anthro
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/aquatic
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/insectoid
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/skrell
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/humanoid
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/podperson
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/mushperson
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/xenohybrid
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/tajaran
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/vulpkanin
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/teshari
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)

/datum/species/vox
	chokes = list(FEMALE = NTF_NSFW_CHOKE_SOUNDS)
	groans = list(FEMALE = NTF_NSFW_GROAN_SOUNDS)
	sexymoanlights = list(FEMALE = NTF_NSFW_SEXYMOANLIGHT_SOUNDS)
	sexymoanhvys = list(FEMALE = NTF_NSFW_SEXYMOANHVY_SOUNDS)
	burstscreams = list(MALE = NTF_NSFW_MALE_PREBURST_SOUNDS, FEMALE = NTF_NSFW_FEMALE_PREBURST_SOUNDS)
