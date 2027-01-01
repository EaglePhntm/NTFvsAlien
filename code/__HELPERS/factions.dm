#define FACTION_RELATION_KEY(VIEWER, TARGET) "[VIEWER]|[TARGET]"

///Returns how viewer_faction's IFF recognizes target_faction. Does not imply the reverse.
/proc/get_faction_relation(viewer_faction, target_faction)
	//convert xeno hives to factions
	if(viewer_faction in GLOB.hives)
		viewer_faction = GLOB.hives_to_factions[viewer_faction]
	if(target_faction in GLOB.hives)
		target_faction = GLOB.hives_to_factions[target_faction]

	if(!viewer_faction || !target_faction)
		return FACTION_RELATION_HOSTILE
	if(viewer_faction == target_faction)
		return FACTION_RELATION_ALLIED

	var/key = FACTION_RELATION_KEY(viewer_faction, target_faction)
	var/override = GLOB.faction_relations[key]
	if(override)
		return override
	return get_default_faction_relation(viewer_faction, target_faction)

/proc/get_default_faction_relation(faction_a, faction_b)
	// Preserve legacy starting relationships.
	var/static/list/ntc_allies = list(
		FACTION_TERRAGOV,
		FACTION_SPECFORCE,
		FACTION_NANOTRASEN,
		FACTION_PRANKSTERS,
		FACTION_DEATHSQUAD,
		FACTION_XENO_CORRUPTED,
		FACTION_MOTHELLIAN
	)
	//put corrupted to neutral after research update.
	var/static/list/ntc_neutrals = list(
		FACTION_VSD,
		FACTION_FREELANCERS,
		FACTION_NEUTRAL
	)
	// |= and not +=: these lists are static, so += made them longer (and every check slower) on each call.
	switch(SSmapping.configs[GROUND_MAP].map_owner_short)
		if("NTC")
			ntc_allies |= FACTION_ICC
		else
			ntc_neutrals |= FACTION_ICC

	if(faction_a == FACTION_SPATIAL_AGENT || faction_b == FACTION_SPATIAL_AGENT)
		return FACTION_RELATION_ALLIED
	if((faction_a in ntc_allies) && (faction_b in ntc_allies))
		return FACTION_RELATION_ALLIED
	if((faction_a == FACTION_TERRAGOV) && (faction_b in ntc_neutrals) || (faction_b == FACTION_TERRAGOV) && (faction_a in ntc_neutrals))
		return FACTION_RELATION_NEUTRAL
	if((faction_a == FACTION_CLF || faction_a == FACTION_XENO_NORMAL) && (faction_b == FACTION_CLF || faction_b == FACTION_XENO_NORMAL))
		return FACTION_RELATION_ALLIED
	if((faction_a == FACTION_SOM || faction_a == FACTION_VSD) && (faction_b == FACTION_VSD || faction_b == FACTION_SOM))
		return FACTION_RELATION_NEUTRAL
	return FACTION_RELATION_HOSTILE

///Sets how viewer_faction's IFF recognizes target_faction. Does not affect the reverse relation.
/proc/set_faction_relation(viewer_faction, target_faction, relation)
	//convert xeno hives to factions
	if(viewer_faction in GLOB.hives)
		viewer_faction = GLOB.hives_to_factions[viewer_faction]
	if(target_faction in GLOB.hives)
		target_faction = GLOB.hives_to_factions[target_faction]

	if(!viewer_faction || !target_faction || viewer_faction == target_faction)
		return FALSE
	if(!(relation in list(FACTION_RELATION_HOSTILE, FACTION_RELATION_NEUTRAL, FACTION_RELATION_ALLIED)))
		return FALSE
	GLOB.faction_relations[FACTION_RELATION_KEY(viewer_faction, target_faction)] = relation
	return TRUE

///Factions shown by the relationship editors, excluding the editor's own faction and hidden factions.
/proc/get_faction_relation_targets(exclude_faction)
	var/list/known_factions = list()
	for(var/other_faction in GLOB.faction_to_alignement)
		known_factions += other_faction
	for(var/other_faction in GLOB.faction_to_acronym)
		if(!(other_faction in known_factions))
			known_factions += other_faction

	var/list/targets = list()
	for(var/other_faction in known_factions)
		if(other_faction == exclude_faction || (other_faction in GLOB.noncanon_factions))
			continue
		targets += other_faction
	return targets

///True when viewer_faction's IFF recognizes target_faction as allied.
/proc/factions_are_allied(viewer_faction, target_faction)
	return get_faction_relation(viewer_faction, target_faction) == FACTION_RELATION_ALLIED

///Neutral counts as hostile for targeting/IFF.
/proc/factions_are_hostile(viewer_faction, target_faction)
	return get_faction_relation(viewer_faction, target_faction) != FACTION_RELATION_ALLIED

///True only when both factions recognize each other as allied. Use for mutual cooperation, not IFF/targeting.
/proc/factions_are_mutually_allied(faction_a, faction_b)
	return factions_are_allied(faction_a, faction_b) && factions_are_allied(faction_b, faction_a)

#undef FACTION_RELATION_KEY
