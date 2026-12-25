/datum/seed
	/// Icon file of the seed packet, for plants that are not in our original icon file
	var/packet_icon_file
	/// Icon file of the growing plant, for plants that are not in our original icon file
	var/plant_icon_file
	/// Icon states used with plant_icon_file
	var/plant_grow_state
	var/plant_harvest_state
	var/plant_dead_state

/**
 * What a tray shows for this plant
 *
 * * phase - "grow", "harvest" or "dead"
 * * stage - how far along it is, only used while growing
 */
/datum/seed/proc/get_plant_overlay(phase, stage)
	if(!plant_icon_file)
		return "[plant_icon]-[phase][stage]"
	var/mutable_appearance/plant
	switch(phase)
		if("dead")
			plant = mutable_appearance(plant_icon_file, plant_dead_state)
		if("harvest")
			plant = mutable_appearance(plant_icon_file, plant_harvest_state)
		else
			plant = mutable_appearance(plant_icon_file, "[plant_grow_state][stage]")
	return plant

/datum/seed/diverge(modified)
	var/datum/seed/new_seed = ..()
	if(!new_seed)
		return
	new_seed.packet_icon_file = packet_icon_file
	new_seed.plant_icon_file = plant_icon_file
	new_seed.plant_grow_state = plant_grow_state
	new_seed.plant_harvest_state = plant_harvest_state
	new_seed.plant_dead_state = plant_dead_state
	return new_seed
