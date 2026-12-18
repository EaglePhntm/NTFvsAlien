#define FACTION_RELATION_KEY(A, B) (A < B ? "[A]|[B]" : "[B]|[A]")

/proc/get_faction_relation(faction_a, faction_b)
	//convert xeno hives to factions
	if(faction_a in GLOB.hives)
		faction_a = GLOB.hives_to_factions[faction_a]
	else if(faction_b in GLOB.hives)
		faction_b = GLOB.hives_to_factions[faction_b]

	if(!faction_a || !faction_b)
		return FACTION_RELATION_HOSTILE
	if(faction_a == faction_b)
		return FACTION_RELATION_ALLIED

	var/key = FACTION_RELATION_KEY(faction_a, faction_b)
	var/override = GLOB.faction_relations[key]
	if(override)
		return override
	return get_default_faction_relation(faction_a, faction_b)

/proc/get_default_faction_relation(faction_a, faction_b)
	// Preserve legacy starting relationships.
	var/static/list/ntc_allies = list(
		FACTION_TERRAGOV,
		FACTION_SPECFORCE,
		FACTION_NANOTRASEN,
		FACTION_ERP,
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
	switch(SSmapping.configs[GROUND_MAP].map_owner_short)
		if("NTC")
			ntc_allies += FACTION_ICC
		if("SOM")
			//defaults hostile
		if("XENO")
			//defaults hostile
		if("CLF")
			//defaults hostile
		else
			ntc_neutrals += FACTION_ICC

	if(faction_a == FACTION_SPATIAL_AGENT || faction_b == FACTION_SPATIAL_AGENT)
		return FACTION_RELATION_ALLIED
	if((faction_a in ntc_allies) && (faction_b in ntc_allies))
		return FACTION_RELATION_ALLIED
	if((faction_a in ntc_neutrals) && (faction_b in ntc_neutrals))
		return FACTION_RELATION_NEUTRAL
	if((faction_a == FACTION_CLF || faction_a == FACTION_XENO_NORMAL) && (faction_b == FACTION_CLF || faction_b == FACTION_XENO_NORMAL))
		return FACTION_RELATION_ALLIED
	return FACTION_RELATION_HOSTILE

/proc/set_faction_relation(faction_a, faction_b, relation)
	if(!faction_a || !faction_b || faction_a == faction_b)
		return FALSE
	if(!(relation in list(FACTION_RELATION_HOSTILE, FACTION_RELATION_NEUTRAL, FACTION_RELATION_ALLIED)))
		return FALSE
	GLOB.faction_relations[FACTION_RELATION_KEY(faction_a, faction_b)] = relation
	return TRUE

/proc/factions_are_allied(faction_a, faction_b)
	return get_faction_relation(faction_a, faction_b) == FACTION_RELATION_ALLIED

//Neutral counts as hostile for targeting/IFF.
/proc/factions_are_hostile(faction_a, faction_b)
	return get_faction_relation(faction_a, faction_b) != FACTION_RELATION_ALLIED

#undef FACTION_RELATION_KEY
