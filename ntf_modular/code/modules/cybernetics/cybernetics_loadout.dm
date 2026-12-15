/*
 * Cybernetics in the character loadout (listed under "Other"). An entry whose item is a cybernetic
 * implanter isn't handed over: its implant is installed at spawn. Each costs 3 of the 5 points.
 */

/datum/gear/cybernetic_meson
	display_name = "Cybernetic: meson optics"
	path = /obj/item/implanter/cybernetic/meson_eyes
	cost = 3
	slot = SLOT_R_HAND

/datum/gear/cybernetic_night
	display_name = "Cybernetic: low-light optics"
	path = /obj/item/implanter/cybernetic/night_eyes
	cost = 3
	slot = SLOT_R_HAND

/datum/gear/cybernetic_welding
	display_name = "Cybernetic: flash-hardened optics"
	path = /obj/item/implanter/cybernetic/welding_eyes
	cost = 3
	slot = SLOT_R_HAND

/datum/gear/cybernetic_legs
	display_name = "Cybernetic: leg actuators"
	path = /obj/item/implanter/cybernetic/legs
	cost = 3
	slot = SLOT_R_HAND

/datum/gear/cybernetic_knuckles
	display_name = "Cybernetic: knuckle plating"
	path = /obj/item/implanter/cybernetic/knuckles
	cost = 3
	slot = SLOT_R_HAND

/datum/gear/cybernetic_pry_arm
	display_name = "Cybernetic: hydraulic pry arm"
	path = /obj/item/implanter/cybernetic/pry_arm
	cost = 3
	slot = SLOT_R_HAND

/datum/gear/cybernetic_heart
	display_name = "Cybernetic: trauma response pump"
	path = /obj/item/implanter/cybernetic/heart
	cost = 3
	slot = SLOT_R_HAND

/// Installs the loadout's cybernetics, then lets the normal code hand out the rest.
/mob/living/carbon/human/equip_preference_gear(client/C)
	var/list/chosen = C?.prefs?.gear
	var/list/cybernetics = list()
	for(var/name in chosen)
		var/datum/gear/entry = GLOB.gear_datums[name]
		if(ispath(entry?.path, /obj/item/implanter/cybernetic))
			cybernetics += name
	if(!length(cybernetics))
		return ..()
	C.prefs.gear = chosen - cybernetics
	. = ..()
	C.prefs.gear = chosen
	for(var/name in cybernetics)
		var/datum/gear/entry = GLOB.gear_datums[name]
		install_loadout_cybernetic(entry.path)

/// Installs an implanter's cybernetic. If it doesn't fit, the implanter goes in the backpack instead.
/mob/living/carbon/human/proc/install_loadout_cybernetic(implanter_type)
	var/obj/item/implanter/implanter = new implanter_type(src)
	var/obj/item/implant/cybernetic/implant = implanter.imp
	if(implant.install_into(src))
		implanter.imp = null
		qdel(implanter)
		return TRUE
	if(!equip_to_slot_if_possible(implanter, SLOT_IN_BACKPACK, warning = FALSE))
		put_in_hands(implanter) // Drops it at their feet if their hands are full.
	return FALSE
