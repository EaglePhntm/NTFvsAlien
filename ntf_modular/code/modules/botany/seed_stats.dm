/**
 * Plant genetics, ported from tgstation (https://github.com/tgstation/tgstation), commit c945d4c9f27.
 *
 * tgstation keeps genes on the seed packet. Ours are on /datum/seed, which every packet, tray and fruit
 * of the same line shares. So anything that changes a plant first has to call make_unique().
 */
/datum/seed
	/// Traits this plant has. Starts as a list of paths, New() makes datums out of them
	var/list/genes
	/// How likely this is to change by itself, from 0 to 100
	var/instability = 5
	/// How many weeds show up at once
	var/weed_rate = 1
	/// Chance that weeds show up, per growth cycle
	var/weed_chance = 5
	/// The trait that a graft of this plant passes on
	var/graft_gene = /datum/plant_gene/trait/repeated_harvest

/datum/seed/New()
	. = ..()
	var/list/starting_genes = genes
	genes = list()
	for(var/gene_type in starting_genes)
		var/datum/plant_gene/trait/gene = new gene_type
		genes += gene
		if(istype(gene, /datum/plant_gene/trait/glow) || istype(gene, /datum/plant_gene/trait/carnivory))
			gene.on_added(src)
	instability = min(instability, MAX_STARTING_INSTABILITY)
	sync_genes()

/// Some traits already were part of our plants before there were genes, this keeps the two together
/datum/seed/proc/sync_genes()
	sync_gene(harvest_repeat, /datum/plant_gene/trait/repeated_harvest)
	sync_gene(biolum, /datum/plant_gene/trait/glow)
	sync_gene(carnivorous, /datum/plant_gene/trait/carnivory)

/datum/seed/proc/sync_gene(wanted, gene_type)
	var/datum/plant_gene/trait/gene = get_gene_datum(gene_type)
	if(wanted && !gene)
		genes += new gene_type
	else if(!wanted && gene)
		genes -= gene

/// The trait of this type, or null
/datum/seed/proc/get_gene_datum(gene_type)
	return locate(gene_type) in genes

/datum/seed/diverge(modified)
	var/datum/seed/new_seed = ..()
	if(!new_seed)
		return
	new_seed.genes = list()
	for(var/datum/plant_gene/trait/gene AS in genes)
		new_seed.genes += gene.copy()
	new_seed.instability = instability
	new_seed.weed_rate = weed_rate
	new_seed.weed_chance = weed_chance
	new_seed.graft_gene = graft_gene
	new_seed.flower_colour = flower_colour
	return new_seed

/// Is anything else using this datum?
/datum/seed/proc/is_unique()
	return isnull(GLOB.seed_types[name])

/**
 * Returns a version of this plant that is safe to change, or null if it can't be changed at all.
 * With modified set it also gets a name that shows somebody has been working on it.
 */
/datum/seed/proc/make_unique(modified = FALSE)
	if(immutable > 0)
		return
	if(is_unique())
		return src
	var/datum/seed/new_seed = diverge(modified)
	if(!modified) // Drifting a little does not make it another plant
		new_seed.seed_name = seed_name
		new_seed.display_name = display_name
	return new_seed

/// Gives a new line of plants its place on the list, after which it must not be changed anymore
/datum/seed/proc/register_line()
	if(!is_unique())
		return
	uid = length(GLOB.seed_types) + 1
	name = "[uid]"
	GLOB.seed_types[name] = src

/datum/seed/proc/get_stat(stat)
	switch(stat)
		if(PLANT_STAT_POTENCY)
			return potency
		if(PLANT_STAT_YIELD)
			return yield
		if(PLANT_STAT_PRODUCTION)
			return production
		if(PLANT_STAT_ENDURANCE)
			return endurance
		if(PLANT_STAT_LIFESPAN)
			return lifespan
		if(PLANT_STAT_WEED_RATE)
			return weed_rate
		if(PLANT_STAT_WEED_CHANCE)
			return weed_chance
		if(PLANT_STAT_INSTABILITY)
			return instability

/// Sets a stat to this, as far as the limits allow it
/datum/seed/proc/set_stat(stat, value)
	switch(stat)
		if(PLANT_STAT_POTENCY)
			potency = clamp(value, 1, max(potency, MAX_PLANT_POTENCY))
		if(PLANT_STAT_YIELD)
			if(yield <= 0) // Doesn't bear fruit
				return
			yield = clamp(value, 1, get_max_yield())
		if(PLANT_STAT_PRODUCTION)
			production = clamp(value, 1, max(production, MAX_PLANT_PRODUCTION))
		if(PLANT_STAT_ENDURANCE)
			endurance = clamp(value, MIN_PLANT_ENDURANCE, max(endurance, MAX_PLANT_ENDURANCE))
		if(PLANT_STAT_LIFESPAN)
			lifespan = clamp(value, 10, max(lifespan, MAX_PLANT_LIFESPAN))
		if(PLANT_STAT_WEED_RATE)
			weed_rate = clamp(value, 0, MAX_PLANT_WEEDRATE)
		if(PLANT_STAT_WEED_CHANCE)
			weed_chance = clamp(value, 0, MAX_PLANT_WEEDCHANCE)
		if(PLANT_STAT_INSTABILITY)
			instability = clamp(value, 0, MAX_PLANT_INSTABILITY)

/datum/seed/proc/adjust_stat(stat, amount)
	if(amount)
		set_stat(stat, get_stat(stat) + amount)

/// Some traits make for smaller harvests
/datum/seed/proc/get_max_yield()
	for(var/datum/plant_gene/trait/gene AS in genes)
		if(gene.halves_yield)
			return round(MAX_PLANT_YIELD / 2)
	return max(yield, MAX_PLANT_YIELD)

/// Shakes up the stats of this plant
/datum/seed/proc/mutate_stats(strength = 1)
	adjust_stat(PLANT_STAT_LIFESPAN, rand(-2, 2) * strength)
	adjust_stat(PLANT_STAT_ENDURANCE, rand(-5, 5) * strength)
	adjust_stat(PLANT_STAT_PRODUCTION, rand(-1, 1) * strength)
	adjust_stat(PLANT_STAT_YIELD, rand(-2, 2) * strength)
	adjust_stat(PLANT_STAT_POTENCY, rand(-25, 25) * strength)
	adjust_stat(PLANT_STAT_WEED_RATE, rand(-2, 2) * strength)
	adjust_stat(PLANT_STAT_WEED_CHANCE, rand(-5, 5) * strength)

/// Gives this plant a trait or chemical that it didn't have before. Returns the name of it
/datum/seed/proc/mutate_trait()
	var/datum/plant_gene/new_gene
	if(prob(50))
		var/list/possible_traits = list()
		for(var/gene_type in subtypesof(/datum/plant_gene/trait))
			var/datum/plant_gene/trait/gene = gene_type
			if(initial(gene.mutability_flags) & PLANT_GENE_MUTATABLE)
				possible_traits += gene_type
		var/picked_trait = pick(possible_traits)
		new_gene = new picked_trait
	else
		var/datum/plant_gene/reagent/chemical = new
		chemical.set_reagent(pick(
			/datum/reagent/consumable/capsaicin,
			/datum/reagent/consumable/frostoil,
			/datum/reagent/consumable/honey,
			/datum/reagent/consumable/nutriment,
			/datum/reagent/consumable/nutriment/vitamin,
			/datum/reagent/consumable/sugar,
			/datum/reagent/cryptobiolin,
			/datum/reagent/impedrezene,
			/datum/reagent/medicine/alkysine,
			/datum/reagent/medicine/bicaridine,
			/datum/reagent/medicine/dermaline,
			/datum/reagent/medicine/dexalin,
			/datum/reagent/medicine/dylovene,
			/datum/reagent/medicine/hyronalin,
			/datum/reagent/medicine/inaprovaline,
			/datum/reagent/medicine/kelotane,
			/datum/reagent/medicine/ryetalyn,
			/datum/reagent/medicine/tramadol,
			/datum/reagent/potassium,
			/datum/reagent/radium,
			/datum/reagent/space_drugs,
			/datum/reagent/toxin,
			/datum/reagent/toxin/mindbreaker,
			/datum/reagent/toxin/sleeptoxin,
		), list(1, rand(8, 25)))
		new_gene = chemical
	if(new_gene.add_to(src))
		return new_gene.get_name()
