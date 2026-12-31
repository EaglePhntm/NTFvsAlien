/**
 * Keeps what CM-SS13's hives brought with them out of Nuclear War, where it would distract from the round.
 * Only the looks of the hive stay, as those are the same in every mode.
 */

/// Whether hives can use CM-SS13's structures, resin, fruits, ovipositor and comms towers in this mode
/proc/is_cm_hive_allowed()
	return !istype(SSticker.mode, /datum/game_mode/infestation/nuclear_war)

/// The menus and castes are shared by every mode and may have been filled before this one was picked
/datum/game_mode/infestation/nuclear_war/pre_setup()
	for(var/path in GLOB.cm_resin_structures)
		GLOB.resin_images_list -= GLOB.cm_resin_structures[path][1]
	for(var/obj/structure/xeno/plant/fruit_type AS in GLOB.cm_fruits)
		GLOB.plant_type_list -= fruit_type
		GLOB.plant_images_list -= initial(fruit_type.name)
	for(var/caste_type in GLOB.xeno_caste_datums)
		for(var/upgrade in GLOB.xeno_caste_datums[caste_type])
			var/datum/xeno_caste/caste = GLOB.xeno_caste_datums[caste_type][upgrade]
			if(caste?.actions)
				caste.actions -= list(/datum/action/ability/xeno_action/grow_ovipositor, /datum/action/ability/xeno_action/detach_ovipositor)
	return ..()

/obj/effect/landmark/static_comms
	/// Whether the tower is there in Nuclear War too
	var/in_nuclear_war = TRUE

/obj/effect/landmark/static_comms/spawn_tower()
	if(!in_nuclear_war && !is_cm_hive_allowed())
		qdel(src)
		return
	return ..()
