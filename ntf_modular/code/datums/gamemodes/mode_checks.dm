// Questions about the round that is being played.

/// Whether this faction takes part in the current game mode.
/proc/mode_has_faction(faction)
	return SSticker.mode && ((faction in SSticker.mode.factions) || (faction in SSticker.mode.human_factions))

/proc/mode_has_clf()
	return mode_has_faction(FACTION_CLF)

/proc/mode_has_cult()
	return mode_has_faction(FACTION_CULT)

/// Whether the round makes antagonists out of ordinary players.
/proc/mode_has_antagonists()
	return !!(SSticker.mode?.round_type_flags2 & MODE_2_ANTAGS)

/// The faction that runs the colony, from "map_owner" in the map's json. The militia, if the owner isn't a faction in the game.
/proc/get_governing_faction()
	var/owner = SSmapping.configs?[GROUND_MAP]?.map_owner
	return (owner in GLOB.faction_to_acronym) ? owner : FACTION_ICC
