/// Tells everybody about something that happens at an objective, so that both sides can go there. The hives are pointed towards it.
/proc/announce_objective(message, hive_message, title, atom/place, should_play_sound = TRUE)
	minor_announce(message, title = title, should_play_sound = should_play_sound)
	for(var/hivenumber in GLOB.hive_datums)
		xeno_message(hive_message, size = 3, hivenumber = hivenumber, target = place, report_distance = !!place)

/// How hives and humans call a side.
/proc/objective_side_name(faction)
	if(faction == FACTION_XENO_NORMAL)
		return "the hive"
	return GLOB.faction_to_acronym[faction] || faction || "nobody"
