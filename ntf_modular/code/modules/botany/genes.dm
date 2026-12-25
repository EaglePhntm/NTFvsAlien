/// Something that can be moved from one plant to another
/datum/plant_gene
	var/name
	/// What it does, shown by the plant analyzer
	var/description
	var/mutability_flags = PLANT_GENE_EXTRACTABLE

/datum/plant_gene/proc/get_name()
	return name

/datum/plant_gene/proc/copy()
	return new type

/// Would this fit on that plant?
/datum/plant_gene/proc/can_add(datum/seed/seed)
	return !(seed.immutable > 0)

/// Puts this gene on a plant, which has to be unique. Returns FALSE if it doesn't fit
/datum/plant_gene/proc/add_to(datum/seed/seed)
	return can_add(seed)

/// Takes this gene out of a plant, which has to be unique
/datum/plant_gene/proc/remove_from(datum/seed/seed)
	return

// ---- Stats ----

/// One of the numbers that make up a plant
/datum/plant_gene/core
	var/stat
	var/value

/datum/plant_gene/core/New(stat, value)
	src.stat = stat
	src.value = value
	name = stat

/datum/plant_gene/core/get_name()
	return "[name] [value]"

/datum/plant_gene/core/copy()
	return new type(stat, value)

/datum/plant_gene/core/add_to(datum/seed/seed)
	. = ..()
	if(.)
		seed.set_stat(stat, value)

// ---- Chemicals ----

/// A chemical that ends up in the fruit
/datum/plant_gene/reagent
	mutability_flags = PLANT_GENE_REMOVABLE|PLANT_GENE_EXTRACTABLE
	var/reagent_type
	/// How much, in the same form as /datum/seed/var/chems: a fixed amount, then how much potency gives one more unit
	var/list/amounts

/datum/plant_gene/reagent/proc/set_reagent(new_type, list/new_amounts)
	var/datum/reagent/chemical = new_type
	reagent_type = new_type
	amounts = new_amounts.Copy()
	name = initial(chemical.name)

/datum/plant_gene/reagent/get_name()
	return "[name] production[length(amounts) > 1 && amounts[2] ? " [round(100 / amounts[2], 0.1)]%" : ""]"

/datum/plant_gene/reagent/copy()
	var/datum/plant_gene/reagent/new_gene = new type
	new_gene.set_reagent(reagent_type, amounts)
	return new_gene

/// Potency needed per unit, less is better
/datum/plant_gene/reagent/proc/get_rate(list/rates)
	return length(rates) > 1 && rates[2] ? rates[2] : INFINITY

/datum/plant_gene/reagent/can_add(datum/seed/seed)
	. = ..()
	if(!.)
		return
	var/list/current = seed.chems?[reagent_type]
	return !current || get_rate(current) > get_rate(amounts)

/datum/plant_gene/reagent/add_to(datum/seed/seed)
	. = ..()
	if(!.)
		return
	if(!seed.chems)
		seed.chems = list()
	seed.chems[reagent_type] = amounts.Copy()

/datum/plant_gene/reagent/remove_from(datum/seed/seed)
	seed.chems -= reagent_type

/// The chemicals of this plant, as genes
/datum/seed/proc/get_reagent_genes()
	. = list()
	for(var/chemical in chems)
		var/datum/plant_gene/reagent/gene = new
		gene.set_reagent(chemical, chems[chemical])
		. += gene

/// The stats of this plant, as genes
/datum/seed/proc/get_core_genes()
	. = list()
	for(var/stat in list(PLANT_STAT_POTENCY, PLANT_STAT_YIELD, PLANT_STAT_PRODUCTION, PLANT_STAT_ENDURANCE, PLANT_STAT_LIFESPAN, PLANT_STAT_WEED_RATE, PLANT_STAT_WEED_CHANCE, PLANT_STAT_INSTABILITY))
		. += new /datum/plant_gene/core(stat, get_stat(stat))

// ---- Traits ----

/// Something special about a plant
/datum/plant_gene/trait
	mutability_flags = PLANT_GENE_NORMAL
	/// Strength of the effect, what it means is up to the trait
	var/rate = 0.05
	/// Traits that share an ID don't fit on the same plant
	var/trait_ids = NONE
	/// Does this cap the yield at half?
	var/halves_yield = FALSE
	/// Is the description shown when you look at the fruit?
	var/shown_on_examine = FALSE

/datum/plant_gene/trait/can_add(datum/seed/seed)
	. = ..()
	if(!.)
		return
	for(var/datum/plant_gene/trait/gene AS in seed.genes)
		if(gene.type == type || (gene.trait_ids & trait_ids))
			return FALSE

/datum/plant_gene/trait/add_to(datum/seed/seed)
	. = ..()
	if(!.)
		return
	seed.genes += src
	on_added(seed)
	if(halves_yield && seed.yield > 0)
		seed.yield = min(seed.yield, seed.get_max_yield())

/datum/plant_gene/trait/remove_from(datum/seed/seed)
	seed.genes -= src
	on_removed(seed)

/// Called when a plant gets this trait, not for plants that always had it
/datum/plant_gene/trait/proc/on_added(datum/seed/seed)
	return

/datum/plant_gene/trait/proc/on_removed(datum/seed/seed)
	return

/// Called for everything that is harvested from this plant
/datum/plant_gene/trait/proc/on_new_plant(obj/item/plant, datum/seed/seed)
	return

/// Called when somebody slips on it
/datum/plant_gene/trait/proc/on_slip(obj/item/plant, mob/living/target, datum/seed/seed)
	return

/// Called when it bursts open on something, just before it is gone
/datum/plant_gene/trait/proc/on_squash(obj/item/plant, atom/target, datum/seed/seed)
	return

/// Called when it hits something after being thrown, and doesn't burst open
/datum/plant_gene/trait/proc/on_impact(obj/item/plant, atom/target, datum/seed/seed)
	return

/// Called when somebody takes the first bite
/datum/plant_gene/trait/proc/on_eaten(obj/item/plant, mob/living/eater, datum/seed/seed)
	return

/// Called when somebody uses an item on it. Return TRUE if that did something
/datum/plant_gene/trait/proc/on_attackby(obj/item/plant, obj/item/tool, mob/user, datum/seed/seed)
	return

/// Called every growth cycle of the plant
/datum/plant_gene/trait/proc/on_grow(obj/machinery/hydroponics/tray, datum/seed/seed)
	return
