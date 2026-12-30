/*
 * Cybernetics are bought here rather than taken in the loadout. They are deliberately
 * expensive: each one is permanent, and each one costs its owner maximum humanity for
 * as long as it is installed. See [/datum/humanity].
 */

/datum/supply_packs/medical/cyber_welding_eyes
	name = "Cybernetic implanter: flash-hardened optics"
	contains = list(/obj/item/implanter/cybernetic/welding_eyes)
	cost = 900

/datum/supply_packs/medical/cyber_meson_eyes
	name = "Cybernetic implanter: meson optics"
	contains = list(/obj/item/implanter/cybernetic/meson_eyes)
	cost = 1100

/datum/supply_packs/medical/cyber_night_eyes
	name = "Cybernetic implanter: low-light optics"
	contains = list(/obj/item/implanter/cybernetic/night_eyes)
	cost = 1100

/datum/supply_packs/medical/cyber_pry_arm
	name = "Cybernetic implanter: hydraulic arm circuit"
	contains = list(/obj/item/implanter/cybernetic/pry_arm)
	cost = 1400

/datum/supply_packs/medical/cyber_legs
	name = "Cybernetic implanter: leg actuators"
	contains = list(/obj/item/implanter/cybernetic/legs)
	cost = 1600

/datum/supply_packs/medical/cyber_knuckles
	name = "Cybernetic implanter: subdermal knuckle frame"
	contains = list(/obj/item/implanter/cybernetic/knuckles)
	cost = 1900

/datum/supply_packs/medical/cyber_heart
	name = "Cybernetic implanter: auxiliary heart pump"
	contains = list(/obj/item/implanter/cybernetic/heart)
	cost = 2400

/datum/supply_packs/medical/chem_therapy_couch
	name = "Chemical therapy couch"
	notes = "Restores a patient's humanity. Bolt it down with a wrench wherever Medical wants it. Patients pay per course unless Medical staff charge it to their department."
	contains = list(/obj/machinery/chem_therapy)
	cost = 2000
	access = ACCESS_MARINE_MEDBAY
