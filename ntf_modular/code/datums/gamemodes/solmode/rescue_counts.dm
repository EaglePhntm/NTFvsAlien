/*
 * Keeps the stranded colonists (rescue_survivor.dm) out of everything that counts people.
 * They're never in the lists of living humans, so whatever goes by those doesn't see them. They do have to be in GLOB.humans_by_zlevel,
 * because xenos, turrets and sentries find their targets there. So they step out of that one while something counts who is in it.
 */

/// Every stranded colonist, dead or alive.
GLOBAL_LIST_EMPTY_TYPED(rescue_survivors, /mob/living/carbon/human/rescue_survivor)

/// Takes the stranded colonists out of GLOB.humans_by_zlevel. Returns who was taken out of which level, for return_rescue_survivors().
/proc/hide_rescue_survivors()
	. = list()
	for(var/mob/living/carbon/human/rescue_survivor/survivor AS in GLOB.rescue_survivors)
		for(var/level in GLOB.humans_by_zlevel)
			if(!(survivor in GLOB.humans_by_zlevel[level]))
				continue
			.[survivor] = level
			LAZYREMOVE(GLOB.humans_by_zlevel[level], survivor)
			break

/// Puts them back.
/proc/return_rescue_survivors(list/hidden)
	for(var/mob/living/carbon/human/rescue_survivor/survivor AS in hidden)
		if(!QDELETED(survivor) && survivor.stat != DEAD)
			LAZYOR(GLOB.humans_by_zlevel[hidden[survivor]], survivor)

/// How many of them are in GLOB.humans_by_zlevel for this level.
/proc/count_rescue_survivors(z_level)
	. = 0
	for(var/mob/living/carbon/human/rescue_survivor/survivor AS in GLOB.rescue_survivors)
		if(survivor in GLOB.humans_by_zlevel["[z_level]"])
			.++

/// Win conditions, evolution slots and the living marine counts.
/datum/game_mode/count_humans_and_xenos(list/z_levels, count_flags)
	var/list/hidden = hide_rescue_survivors()
	. = ..()
	return_rescue_survivors(hidden)

/datum/game_mode/infestation/announce_bioscans(show_locations = TRUE, delta = 2, ai_operator = FALSE, announce_humans = TRUE, announce_xenos = TRUE, send_fax = FALSE)
	if(ai_operator) // It waits for a while, and only tells the AI about xenos.
		return ..()
	var/list/hidden = hide_rescue_survivors()
	. = ..()
	return_rescue_survivors(hidden)

/// The larvae that silos make go by the number of humans.
/datum/controller/subsystem/silo/fire(resumed = 0)
	var/list/hidden = hide_rescue_survivors()
	. = ..()
	return_rescue_survivors(hidden)

/// Corrupted generators only make psy points while there are enough humans around.
/obj/machinery/power/geothermal/process()
	if(!corrupted || !length(GLOB.rescue_survivors))
		return ..()
	var/list/hidden = hide_rescue_survivors()
	. = ..()
	return_rescue_survivors(hidden)
